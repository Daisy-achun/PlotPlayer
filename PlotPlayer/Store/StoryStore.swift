//
//  StoryStore.swift
//  PlotPlayer
//
//  全局故事状态与持久化（对应 StoryContext + localStorage）
//

import Foundation
import SwiftUI

@Observable
final class StoryStore {
    private let authManager: AuthManager
    private(set) var state: StoryState
    private(set) var savedGoals: [SavedGoalEntry]
    private(set) var activeGoalId: String?

    private func persistenceKey() -> String {
        guard let uid = authManager.currentUserId else { return "quest_story" }
        return "quest_story_\(uid)"
    }

    private func savedGoalsKey() -> String {
        guard let uid = authManager.currentUserId else { return "quest_saved_goals" }
        return "quest_saved_goals_\(uid)"
    }

    private func activeGoalIdKey() -> String {
        guard let uid = authManager.currentUserId else { return "quest_active_goal_id" }
        return "quest_active_goal_id_\(uid)"
    }

    init(authManager: AuthManager) {
        self.authManager = authManager
        let (saved, activeId) = Self.loadSavedGoals(savedGoalsKey: authManager.currentUserId.map { "quest_saved_goals_\($0)" } ?? "quest_saved_goals", activeGoalIdKey: authManager.currentUserId.map { "quest_active_goal_id_\($0)" } ?? "quest_active_goal_id")
        self.savedGoals = saved
        self.activeGoalId = activeId
        if let id = activeId, let entry = saved.first(where: { $0.id == id }) {
            self.state = entry.state
        } else if let uid = authManager.currentUserId,
                  let data = UserDefaults.standard.data(forKey: "quest_story_\(uid)"),
                  let decoded = try? JSONDecoder().decode(StoryState.self, from: data) {
            self.state = decoded
        } else {
            self.state = .default
        }
    }

    /// 切换用户后重新加载
    func reloadForCurrentUser() {
        let (saved, activeId) = Self.loadSavedGoals(savedGoalsKey: savedGoalsKey(), activeGoalIdKey: activeGoalIdKey())
        savedGoals = saved
        activeGoalId = activeId
        if let id = activeId, let entry = saved.first(where: { $0.id == id }) {
            state = entry.state
        } else if let data = UserDefaults.standard.data(forKey: persistenceKey()),
                  let decoded = try? JSONDecoder().decode(StoryState.self, from: data) {
            state = decoded
        } else {
            state = .default
        }
    }

    private static func loadSavedGoals(savedGoalsKey: String, activeGoalIdKey: String) -> ([SavedGoalEntry], String?) {
        let list: [SavedGoalEntry] = (try? JSONDecoder().decode([SavedGoalEntry].self, from: UserDefaults.standard.data(forKey: savedGoalsKey) ?? Data())) ?? []
        let id = UserDefaults.standard.string(forKey: activeGoalIdKey)
        return (list, id)
    }

    private func save() {
        if let id = activeGoalId, let idx = savedGoals.firstIndex(where: { $0.id == id }) {
            savedGoals[idx].state = state
        }
        if let data = try? JSONEncoder().encode(savedGoals) {
            UserDefaults.standard.set(data, forKey: savedGoalsKey())
        }
        UserDefaults.standard.set(activeGoalId, forKey: activeGoalIdKey())
        if state.story != nil, let data = try? JSONEncoder().encode(state) {
            UserDefaults.standard.set(data, forKey: persistenceKey())
        }
    }

    /// 切换当前故事到大目标 id
    func switchToGoal(id: String) {
        guard let entry = savedGoals.first(where: { $0.id == id }) else { return }
        state = entry.state
        activeGoalId = id
        save()
    }

    /// 删除某个大目标存档
    func removeGoal(id: String) {
        savedGoals.removeAll { $0.id == id }
        if activeGoalId == id {
            activeGoalId = savedGoals.first?.id
            state = savedGoals.first?.state ?? .default
        }
        save()
    }

    /// 置顶大目标（可多选，不限数量）
    func pinGoal(id: String) {
        guard let idx = savedGoals.firstIndex(where: { $0.id == id }) else { return }
        savedGoals[idx].isPinned = true
        save()
    }

    /// 保存开场配图（新建冒险生成后调用）
    func setOpeningImage(_ data: Data?, forGoalId id: String) {
        guard let idx = savedGoals.firstIndex(where: { $0.id == id }) else { return }
        savedGoals[idx].openingImageData = data
        save()
    }

    /// 取消置顶
    func unpinGoal(id: String) {
        guard let idx = savedGoals.firstIndex(where: { $0.id == id }) else { return }
        savedGoals[idx].isPinned = false
        save()
    }

    /// 当前选中的大目标存档（用于展示最终奖励等）
    var activeEntry: SavedGoalEntry? {
        guard let id = activeGoalId else { return nil }
        return savedGoals.first(where: { $0.id == id })
    }

    /// 展示用：置顶在前，其余按创建时间
    var sortedGoals: [SavedGoalEntry] {
        savedGoals.sorted { a, b in
            if a.isPinned != b.isPinned { return a.isPinned }
            return a.createdAt > b.createdAt
        }
    }

    func setGeneratedStory(_ generated: GeneratedStory, genre: StoryGenre, protagonistName: String = "你", isGoalDecomposition: Bool = true, finalReward: GoalReward? = nil) {
        let storyId = "story_\(Int(Date().timeIntervalSince1970 * 1000))"
        // 按章节标题去重统计真实章节数（多个阶段归属于同一章节）
        var chapterTitles: [String] = []
        for m in generated.milestones {
            if !m.chapterTitle.isEmpty, !chapterTitles.contains(m.chapterTitle) {
                chapterTitles.append(m.chapterTitle)
            }
        }
        let totalChapters = max(1, chapterTitles.count)
        let story = StoryUniverse(
            id: storyId,
            genre: genre,
            title: generated.title,
            synopsis: generated.synopsis,
            currentChapter: 1,
            totalChapters: totalChapters,
            protagonistName: protagonistName
        )

        let milestones: [Milestone] = generated.milestones.enumerated().map { i, m in
            // 修复：只有第一个里程碑可用，其他的都锁定
            // 里程碑会在完成前一个时解锁
            let status: MilestoneStatus = i == 0 ? .inProgress : .locked
            return Milestone(
                id: m.id,
                order: m.order,
                title: m.title,
                chapterTitle: m.chapterTitle,
                status: status,
                stageReward: nil
            )
        }

        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd"
        let today = dateFormatter.string(from: Date())

        var tasks: [Task] = []
        for m in generated.milestones {
            let variants: [TaskVariant] = (m.taskVariants?.count ?? 0) >= 3
                ? Array(m.taskVariants!.prefix(3))
                : [TaskVariant(
                    missionTitle: m.missionTitle ?? m.title,
                    missionBrief: m.missionBrief ?? "",
                    successNarrative: m.successNarrative ?? "",
                    failureNarrative: m.failureNarrative ?? "",
                    estimatedMinutes: m.estimatedMinutes ?? 25,
                    difficulty: m.difficulty ?? 2
                )]
            for (vIdx, t) in variants.enumerated() {
                let xp = 50 + (t.estimatedMinutes == 40 ? 30 : (t.estimatedMinutes == 25 ? 20 : 10))
                tasks.append(Task(
                    id: "task_\(m.id)_\(vIdx)_\(Int(Date().timeIntervalSince1970 * 1000))",
                    milestoneId: m.id,
                    storyId: storyId,
                    type: .main,
                    title: t.missionTitle,
                    description: m.title,
                    storyContext: TaskStoryContext(
                        missionBrief: t.missionBrief,
                        successNarrative: t.successNarrative,
                        failureNarrative: t.failureNarrative
                    ),
                    estimatedMinutes: t.estimatedMinutes,
                    rewardXP: xp,
                    difficulty: t.difficulty,
                    scheduledDate: today,
                    scheduledTime: nil,
                    status: .pending,
                    progressMinutes: nil
                ))
            }
        }

        var readingParagraphs: [ReadingParagraph] = []
        if let first = generated.milestones.first, !first.chapterTitle.isEmpty {
            readingParagraphs.append(ReadingParagraph(id: "p_ch0", content: first.chapterTitle, type: .chapterTitle, taskId: nil))
        }
        if !generated.storyBackground.isEmpty {
            readingParagraphs.append(ReadingParagraph(id: "p_bg", content: generated.storyBackground, type: .narrative, taskId: nil))
        }
        if !generated.protagonistIntro.isEmpty {
            readingParagraphs.append(ReadingParagraph(id: "p_intro", content: generated.protagonistIntro, type: .narrative, taskId: nil))
        }
        if !generated.openingNarrative.isEmpty {
            readingParagraphs.append(ReadingParagraph(id: "p_opening", content: generated.openingNarrative, type: .narrative, taskId: nil))
        }

        let newState = StoryState(
            generated: generated,
            story: story,
            milestones: milestones,
            tasks: tasks,
            readingParagraphs: readingParagraphs,
            currentTaskIndex: 0,
            taskSuccessCount: 0,
            taskFailureCount: 0,
            lastCompletedTaskId: nil
        )
        state = newState
        let goalTitle = generated.title
        let effectiveFinalReward = isGoalDecomposition ? finalReward : nil
        let entry = SavedGoalEntry(id: storyId, goalTitle: goalTitle, state: newState, openingImageData: nil, finalReward: effectiveFinalReward, isGoalDecomposition: isGoalDecomposition)
        if let idx = savedGoals.firstIndex(where: { $0.id == storyId }) {
            savedGoals[idx] = entry
        } else {
            savedGoals.append(entry)
        }
        activeGoalId = storyId
        save()
    }

    func appendReadingParagraph(_ content: String, type: ReadingParagraphType, taskId: String? = nil) {
        let p = ReadingParagraph(id: "p_\(Int(Date().timeIntervalSince1970 * 1000))", content: content, type: type, taskId: taskId)
        state.readingParagraphs.append(p)
        save()
    }

    func advanceTaskIndex() {
        let maxIdx = max(0, (state.milestones.count) - 1)
        let nextIndex = min(state.currentTaskIndex + 1, maxIdx)
        state.currentTaskIndex = nextIndex
        if var s = state.story {
            if state.milestones.isEmpty {
                s.currentChapter = 1
            } else {
                // 当前任务所在章节 = 从头到当前任务为止，不重复的章节标题数量
                var seen: [String] = []
                for i in 0...nextIndex {
                    let title = state.milestones[i].chapterTitle
                    if !title.isEmpty, !seen.contains(title) {
                        seen.append(title)
                    }
                }
                s.currentChapter = min(max(1, seen.count), s.totalChapters)
            }
            state.story = s
        }
        save()
    }

    func recordTaskOutcome(success: Bool) {
        if success { state.taskSuccessCount += 1 }
        else { state.taskFailureCount += 1 }
        save()
    }

    func completeTask(taskId: String) {
        state.tasks = state.tasks.map { t in
            var x = t
            if t.id == taskId { x.status = .completed }
            return x
        }
        if let task = state.tasks.first(where: { $0.id == taskId }),
           let idx = state.milestones.firstIndex(where: { $0.id == task.milestoneId }) {
            state.milestones[idx].status = .completed
            // 修复：解锁下一个里程碑
            let nextIdx = idx + 1
            if nextIdx < state.milestones.count {
                state.milestones[nextIdx].status = .inProgress
                // 再下一个里程碑设为可用（预解锁）
                let nextNextIdx = nextIdx + 1
                if nextNextIdx < state.milestones.count {
                    state.milestones[nextNextIdx].status = .available
                }
            }
        }
        save()
    }

    /// 标记任务失败（不推进里程碑）
    private func markTaskFailed(taskId: String) {
        state.tasks = state.tasks.map { t in
            var x = t
            if t.id == taskId { x.status = .failed }
            return x
        }
        save()
    }

    /// 创建挽回任务并加入任务列表
    private func createRedemptionTask(for milestoneId: String) {
        guard let gen = state.generated,
              let story = state.story,
              let m = gen.milestones.first(where: { $0.id == milestoneId }) else { return }
        let variant = StoryGeneratorService.redemptionTaskVariant(genre: story.genre, milestoneTitle: m.title)
        let redemption = Task(
            id: "redemption_\(milestoneId)_\(Int(Date().timeIntervalSince1970 * 1000))",
            milestoneId: milestoneId,
            storyId: story.id,
            type: .revenge,
            title: variant.missionTitle,
            description: m.title,
            storyContext: TaskStoryContext(
                missionBrief: variant.missionBrief,
                successNarrative: variant.successNarrative,
                failureNarrative: variant.failureNarrative
            ),
            estimatedMinutes: variant.estimatedMinutes,
            rewardXP: 50,
            difficulty: variant.difficulty,
            scheduledDate: nil,
            scheduledTime: nil,
            status: .pending,
            progressMinutes: nil
        )
        state.tasks.append(redemption)
        state.pendingRedemption = true
        save()
    }

    func clearStory() {
        state = .default
        activeGoalId = nil
        UserDefaults.standard.removeObject(forKey: persistenceKey())
        UserDefaults.standard.removeObject(forKey: activeGoalIdKey())
    }

    /// 清除全部用户数据（账号删除时调用，符合 App Store Guideline 5.1.1）
    /// - Parameter userId: 当前用户 id，用于清除该用户的昵称/头像/个人统计等按户存储的数据
    func clearAllUserData(userId: String? = nil) {
        savedGoals = []
        activeGoalId = nil
        state = .default
        if let uid = userId ?? authManager.currentUserId {
            UserDefaults.standard.removeObject(forKey: "quest_story_\(uid)")
            UserDefaults.standard.removeObject(forKey: "quest_saved_goals_\(uid)")
            UserDefaults.standard.removeObject(forKey: "quest_active_goal_id_\(uid)")
        }
        if let uid = userId {
            UserDefaults.standard.removeObject(forKey: "plot_nickname_\(uid)")
            UserDefaults.standard.removeObject(forKey: "plot_avatar_\(uid)")
            UserDefaults.standard.removeObject(forKey: "plot_avatar_image_\(uid)")
            UserProfileStore.clear(userId: uid)
        }
        UserDefaults.standard.removeObject(forKey: "plot_player_nickname")
        UserDefaults.standard.removeObject(forKey: "plot_player_avatar")
        UserDefaults.standard.removeObject(forKey: "plot_player_avatar_image")
    }

    /// 从专注页返回：记录结果、追加段落、推进章节。失败时不推进，创建挽回任务；挽回成功后再推进
    func processFocusReturn(taskId: String, outcome: Bool, narrative: String, focusRewards: String?) {
        recordTaskOutcome(success: outcome)
        let isRedemptionTask = state.tasks.first(where: { $0.id == taskId })?.type == .revenge

        if outcome {
            completeTask(taskId: taskId)
            if isRedemptionTask && state.pendingRedemption {
                state.pendingRedemption = false
                advanceTaskIndex()
            } else if !isRedemptionTask {
                advanceTaskIndex()
            }
        } else {
            if isRedemptionTask {
                // 挽回失败可重试：将任务重置为 pending
                state.tasks = state.tasks.map { t in
                    var x = t
                    if t.id == taskId { x.status = .pending }
                    return x
                }
                save()
            } else {
                markTaskFailed(taskId: taskId)
                if let gen = state.generated, state.currentTaskIndex < gen.milestones.count {
                    let currentMilestoneId = gen.milestones[state.currentTaskIndex].id
                    createRedemptionTask(for: currentMilestoneId)
                }
            }
        }

        let nextIdx = state.currentTaskIndex + (outcome ? 1 : 0)
        if let gen = state.generated, nextIdx < gen.milestones.count, outcome {
            let nextM = gen.milestones[nextIdx]
            // 修复：检查里程碑的章节标题是否与上一个不同，而不是按 tasksPerChapter 计算
            let prevChapterTitle = nextIdx > 0 ? gen.milestones[nextIdx - 1].chapterTitle : ""
            let isNewChapter = nextM.chapterTitle != prevChapterTitle && !nextM.chapterTitle.isEmpty

            #if DEBUG
            print("[StoryStore] 任务完成检查:")
            print("  当前任务索引: \(state.currentTaskIndex)")
            print("  下一任务索引: \(nextIdx)")
            print("  当前里程碑章节: \(prevChapterTitle)")
            print("  下一里程碑章节: \(nextM.chapterTitle)")
            print("  是否新章节: \(isNewChapter)")
            print("  里程碑总数: \(gen.milestones.count)")
            print("  所有里程碑章节:")
            for (i, m) in gen.milestones.enumerated() {
                print("    \(i): \(m.chapterTitle) - \(m.title)")
            }
            #endif

            if isNewChapter {
                appendReadingParagraph(nextM.chapterTitle, type: .chapterTitle, taskId: nil)
            }
        }
        appendReadingParagraph(narrative, type: .taskOutcome, taskId: taskId)
        if let rewards = focusRewards, !rewards.isEmpty {
            appendReadingParagraph(rewards, type: outcome ? .reward : .punishment, taskId: taskId)
        }
        state.lastCompletedTaskId = taskId
        save()
    }

    // MARK: - 奖励体系（Phase 1）

    /// 大目标是否已全部完成（每个里程碑至少有一个主线任务已完成）
    func isGoalComplete(goalId: String) -> Bool {
        guard let entry = savedGoals.first(where: { $0.id == goalId }) else { return false }
        let st = entry.state
        guard !st.milestones.isEmpty else { return false }
        return st.milestones.allSatisfy { m in
            st.tasks.contains(where: { $0.milestoneId == m.id && $0.type == .main && $0.status == .completed })
        }
    }

    /// 指定里程碑是否已完成（该里程碑下至少有一个主线任务已完成）
    func isMilestoneComplete(goalId: String, milestoneId: String) -> Bool {
        guard let entry = savedGoals.first(where: { $0.id == goalId }) else { return false }
        return entry.state.tasks.contains(where: { $0.milestoneId == milestoneId && $0.type == .main && $0.status == .completed })
    }

    /// 设定大目标的最终奖励（创建或编辑时调用）
    func setFinalReward(goalId: String, description: String?) {
        guard let idx = savedGoals.firstIndex(where: { $0.id == goalId }) else { return }
        var entry = savedGoals[idx]
        if let desc = description?.trimmingCharacters(in: .whitespacesAndNewlines), !desc.isEmpty {
            let existing = entry.finalReward
            entry.finalReward = GoalReward(
                description: desc,
                isClaimed: existing?.isClaimed ?? false,
                claimedAt: existing?.claimedAt
            )
        } else {
            entry.finalReward = nil
        }
        savedGoals[idx] = entry
        save()
    }

    /// 标记最终奖励已领取
    func claimFinalReward(goalId: String) {
        guard let idx = savedGoals.firstIndex(where: { $0.id == goalId }),
              var reward = savedGoals[idx].finalReward,
              !reward.isClaimed else { return }
        reward.isClaimed = true
        reward.claimedAt = Date()
        var entry = savedGoals[idx]
        entry.finalReward = reward
        savedGoals[idx] = entry
        save()
    }

    // MARK: - 图片：最终奖励 & 阶段奖励

    private func finalRewardImageKey(for goalId: String) -> String {
        "goal_final_reward_image_\(goalId)"
    }

    private func stageRewardImageKey(for goalId: String, milestoneId: String) -> String {
        "goal_\(goalId)_stage_reward_image_\(milestoneId)"
    }

    /// 为某个大目标的最终奖励设置/清除激励图片
    func setFinalRewardImage(goalId: String, data: Data?) {
        let key = finalRewardImageKey(for: goalId)
        let defaults = UserDefaults.standard
        if let d = data {
            defaults.set(d, forKey: key)
        } else {
            defaults.removeObject(forKey: key)
        }
    }

    /// 读取某个大目标最终奖励的图片（二进制）
    func finalRewardImageData(goalId: String) -> Data? {
        let key = finalRewardImageKey(for: goalId)
        return UserDefaults.standard.data(forKey: key)
    }

    /// 为某个阶段奖励设置/清除图片（预留扩展，目前 UI 仅使用文字）
    func setStageRewardImage(goalId: String, milestoneId: String, data: Data?) {
        let key = stageRewardImageKey(for: goalId, milestoneId: milestoneId)
        let defaults = UserDefaults.standard
        if let d = data {
            defaults.set(d, forKey: key)
        } else {
            defaults.removeObject(forKey: key)
        }
    }

    /// 读取阶段奖励图片（二进制）
    func stageRewardImageData(goalId: String, milestoneId: String) -> Data? {
        let key = stageRewardImageKey(for: goalId, milestoneId: milestoneId)
        return UserDefaults.standard.data(forKey: key)
    }

    /// 设定某里程碑的阶段奖励（编辑时调用）
    func setStageReward(goalId: String, milestoneId: String, description: String?) {
        guard let entryIdx = savedGoals.firstIndex(where: { $0.id == goalId }),
              let mIdx = savedGoals[entryIdx].state.milestones.firstIndex(where: { $0.id == milestoneId }) else { return }
        var entry = savedGoals[entryIdx]
        if let desc = description?.trimmingCharacters(in: .whitespacesAndNewlines), !desc.isEmpty {
            let existing = entry.state.milestones[mIdx].stageReward
            entry.state.milestones[mIdx].stageReward = StageReward(
                description: desc,
                isClaimed: existing?.isClaimed ?? false,
                claimedAt: existing?.claimedAt
            )
        } else {
            entry.state.milestones[mIdx].stageReward = nil
        }
        savedGoals[entryIdx] = entry
        if activeGoalId == goalId {
            state.milestones[mIdx] = entry.state.milestones[mIdx]
        }
        save()
    }

    /// 标记阶段奖励已领取
    func claimStageReward(goalId: String, milestoneId: String) {
        guard let entryIdx = savedGoals.firstIndex(where: { $0.id == goalId }),
              let mIdx = savedGoals[entryIdx].state.milestones.firstIndex(where: { $0.id == milestoneId }),
              var reward = savedGoals[entryIdx].state.milestones[mIdx].stageReward,
              !reward.isClaimed else { return }
        reward.isClaimed = true
        reward.claimedAt = Date()
        var entry = savedGoals[entryIdx]
        entry.state.milestones[mIdx].stageReward = reward
        savedGoals[entryIdx] = entry
        if activeGoalId == goalId {
            state.milestones[mIdx].stageReward = reward
        }
        save()
    }

    /// 设置任务的建议日期与提醒时间（Phase 4）
    func setTaskSchedule(goalId: String, taskId: String, date: String?, time: String?) {
        guard let entryIdx = savedGoals.firstIndex(where: { $0.id == goalId }),
              let taskIdx = savedGoals[entryIdx].state.tasks.firstIndex(where: { $0.id == taskId }) else { return }
        var entry = savedGoals[entryIdx]
        entry.state.tasks[taskIdx].scheduledDate = date
        entry.state.tasks[taskIdx].scheduledTime = time
        savedGoals[entryIdx] = entry
        if activeGoalId == goalId, let localIdx = state.tasks.firstIndex(where: { $0.id == taskId }) {
            state.tasks[localIdx].scheduledDate = date
            state.tasks[localIdx].scheduledTime = time
        }
        save()
    }

    /// 专注/任务完成时用于即时反馈：刚完成的任务所属里程碑若有未领取阶段奖励则返回描述；并返回距终极奖励还差几步（未完成里程碑数）
    func completionFeedbackFor(goalId: String, taskId: String) -> (stageRewardDescription: String?, stepsToFinalReward: Int?) {
        guard let entry = savedGoals.first(where: { $0.id == goalId }) else { return (nil, nil) }
        let st = entry.state
        guard let task = st.tasks.first(where: { $0.id == taskId }),
              let m = st.milestones.first(where: { $0.id == task.milestoneId }) else { return (nil, nil) }
        let stageDesc: String? = {
            let milestoneComplete = st.tasks.contains(where: { $0.milestoneId == task.milestoneId && $0.type == .main && $0.status == .completed })
            guard milestoneComplete, let sr = m.stageReward, !sr.isClaimed else { return nil }
            return sr.description
        }()
        let stepsToFinal = st.milestones.filter { ms in
            !st.tasks.contains(where: { $0.milestoneId == ms.id && $0.type == .main && $0.status == .completed })
        }.count
        return (stageDesc, stepsToFinal > 0 ? stepsToFinal : nil)
    }
}
