//
//  TasksView.swift
//
//  任务中心：按小说故事列表呈现，每项以生成图为背景，点击进入该故事的待办任务
//

import SwiftUI
import UIKit

struct TasksView: View {
    @Environment(\.storyStore) private var store
    @State private var selectedGoalId: String?
    @State private var focusTaskId: TaskNav?
    @State private var editingStageRewardMilestoneId: String?
    @State private var stageRewardEditText = ""
    @State private var scheduleTaskId: String?
    @State private var scheduleDate: Date = Date()
    @State private var scheduleTime: String = "09:00"
    @State private var scheduleReminderEnabled = true
    private struct TaskNav: Identifiable, Hashable { let id: String }

    /// 选中故事的状态
    private var activeState: StoryState {
        if let id = selectedGoalId, let entry = store.savedGoals.first(where: { $0.id == id }) {
            return entry.state
        }
        return store.state
    }

    private var story: StoryUniverse? { activeState.story }
    private var genre: StoryGenre { story?.genre ?? .urbanRomance }
    private var tasks: [Task] { activeState.tasks }
    private var milestones: [Milestone] { activeState.milestones }

    /// 当前章节的 milestone ids（找到当前里程碑及其同章节的所有里程碑）
    private var currentChapterMilestoneIds: [String] {
        guard let gen = activeState.generated else { return [] }
        let idx = activeState.currentTaskIndex
        guard idx < gen.milestones.count else { return [] }

        let currentChapterTitle = gen.milestones[idx].chapterTitle
        return gen.milestones.enumerated()
            .filter { $0.element.chapterTitle == currentChapterTitle }
            .map { $0.element.id }
    }

    /// 主线任务·已完成（同 milestone 只显示一个，避免 10/25/40 分钟重复）
    private var mainTasksCompleted: [Task] {
        let completed = tasks.filter { $0.type == .main && $0.status == .completed }
        return Array(Dictionary(grouping: completed, by: { $0.milestoneId }).compactMapValues { $0.first }.values)
            .sorted { ($0.milestoneId, $0.id) < ($1.milestoneId, $1.id) }
    }

    /// 主线任务·待办（同 milestone 只显示一个，优先 25 分钟；该 milestone 已完成的则不显示待办）
    private var mainTasksPending: [Task] {
        guard !activeState.pendingRedemption else { return [] }
        let completedMilestoneIds = Set(tasks.filter { $0.type == .main && $0.status == .completed }.map { $0.milestoneId })
        let ids = Set(currentChapterMilestoneIds)
        let pending = tasks.filter {
            $0.type == .main && $0.status == .pending
                && ids.contains($0.milestoneId)
                && !completedMilestoneIds.contains($0.milestoneId)
        }
        let byMilestone = Dictionary(grouping: pending, by: { $0.milestoneId })
        return byMilestone.values.compactMap { group in
            group.first { $0.estimatedMinutes == 25 } ?? group.min { $0.estimatedMinutes < $1.estimatedMinutes }
        }.sorted { ($0.milestoneId, $0.id) < ($1.milestoneId, $1.id) }
    }

    /// 挽回任务·待办
    private var revengeTasksPending: [Task] {
        tasks.filter { $0.type == .revenge && $0.status == .pending }
    }

    /// 挽回任务·已完成
    private var revengeTasksCompleted: [Task] {
        tasks.filter { $0.type == .revenge && $0.status == .completed }
    }

    /// 当前章节标题
    private var currentChapterTitle: String {
        guard let gen = activeState.generated else { return "" }
        let idx = activeState.currentTaskIndex
        guard idx < gen.milestones.count else { return "" }
        return gen.milestones[idx].chapterTitle
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Group {
                    if store.savedGoals.isEmpty {
                        emptyState
                    } else if let id = selectedGoalId {
                        taskDetailView(goalId: id)
                    } else {
                        storyList
                    }
                }
                .background(AppTheme.background)
            }
            .navigationTitle(selectedGoalId == nil ? "任务中心" : "待办任务")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                if selectedGoalId != nil {
                    ToolbarItem(placement: .topBarLeading) {
                        Button("返回") {
                            selectedGoalId = nil
                        }
                    }
                }
            }
            .navigationDestination(item: $focusTaskId) { nav in
                FocusView(taskId: nav.id, fromReading: false) {
                    focusTaskId = nil
                }
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 24) {
            Image(systemName: "list.bullet.clipboard")
                .font(.system(size: 56))
                .foregroundStyle(AppTheme.mutedText)
            Text("暂无小说故事")
                .font(.headline)
                .foregroundStyle(AppTheme.primaryText)
            Text("新建冒险后，这里会显示每个故事的待办任务")
                .font(.subheadline)
                .foregroundStyle(AppTheme.secondaryText)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
            Text("去「首页」点击右上角「新建冒险」开始")
                .font(.caption)
                .foregroundStyle(AppTheme.mutedText)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding()
        .safeAreaInset(edge: .bottom, spacing: 0) { Color.clear.frame(height: 1) }
    }

    /// 小说故事列表：每项以生成图为背景，左滑置顶/右滑删除
    private var storyList: some View {
        List {
            ForEach(store.sortedGoals) { entry in
                Button {
                    store.switchToGoal(id: entry.id)
                    selectedGoalId = entry.id
                } label: {
                    storyCard(entry: entry)
                }
                .buttonStyle(.plain)
                .listRowInsets(EdgeInsets(top: 8, leading: 20, bottom: 8, trailing: 20))
                .listRowBackground(Color.clear)
                .listRowSeparator(.hidden)
                .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                    Button(role: .destructive) {
                        store.removeGoal(id: entry.id)
                        if selectedGoalId == entry.id { selectedGoalId = nil }
                    } label: {
                        Label("删除", systemImage: "trash")
                    }
                }
                .swipeActions(edge: .leading, allowsFullSwipe: true) {
                    Button {
                        if entry.isPinned {
                            store.unpinGoal(id: entry.id)
                        } else {
                            store.pinGoal(id: entry.id)
                        }
                    } label: {
                        Label(entry.isPinned ? "取消置顶" : "置顶", systemImage: "pin.fill")
                    }
                    .tint(.orange)
                }
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
    }

    /// 故事卡片：配图背景 + 底部深色渐变遮罩确保文字清晰，保留顶部图片可见
    private func storyCard(entry: SavedGoalEntry) -> some View {
        let title = entry.goalTitle.hasPrefix("《") ? entry.goalTitle : "《\(entry.goalTitle)》"
        let chapter = entry.state.story.map { "第 \($0.currentChapter) 章 / 共 \($0.totalChapters) 章" } ?? "—"
        return ZStack(alignment: .bottomLeading) {
            if let data = entry.openingImageData, let ui = UIImage(data: data) {
                Image(uiImage: ui)
                    .resizable()
                    .scaledToFill()
                    .frame(height: 140)
                    .clipped()
            } else {
                Rectangle()
                    .fill(AppTheme.secondaryBackground)
                    .frame(height: 140)
            }
            LinearGradient(
                colors: [
                    Color.clear,
                    Color.black.opacity(0.3),
                    Color.black.opacity(0.75),
                    Color.black.opacity(0.92)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            VStack(alignment: .leading, spacing: 6) {
                Text(title)
                    .font(.headline)
                    .foregroundStyle(.white)
                    .lineLimit(1)
                    .shadow(color: .black.opacity(0.5), radius: 2, x: 0, y: 1)
                Text(entry.state.generated?.location ?? "")
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.95))
                Text(chapter)
                    .font(.caption2)
                    .foregroundStyle(.white.opacity(0.88))
            }
            .padding()
        }
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.radius))
        .overlay(RoundedRectangle(cornerRadius: AppTheme.radius).stroke(AppTheme.border, lineWidth: 1))
    }

    /// 某故事的待办任务详情：主线/挽回区分，已完成与待办分开展示
    private func taskDetailView(goalId: String) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                if let s = story {
                    Text(s.title.hasPrefix("《") ? s.title : "《\(s.title)》")
                        .font(.subheadline.bold())
                        .foregroundStyle(AppTheme.secondaryText)
                }
                if !currentChapterTitle.isEmpty {
                    Text(currentChapterTitle)
                        .font(.caption)
                        .foregroundStyle(AppTheme.mutedText)
                }

                // 大目标最终奖励（仅目标拆解且已设置时展示）
                if let entry = store.savedGoals.first(where: { $0.id == goalId }), entry.isGoalDecomposition, let reward = entry.finalReward {
                    finalRewardSummaryCard(goalId: goalId, reward: reward, isComplete: store.isGoalComplete(goalId: goalId))
                }

                // 挽回任务（有则显示，称呼随故事类型：挽回/复仇/逆袭）
                let revengeLabel = genre.revengeTaskLabel
                if !revengeTasksPending.isEmpty || !revengeTasksCompleted.isEmpty {
                    VStack(alignment: .leading, spacing: 0) {
                        Text("\(revengeLabel)任务")
                            .font(.subheadline.bold())
                            .foregroundStyle(AppTheme.primaryText)
                            .padding()
                        VStack(alignment: .leading, spacing: 8) {
                            if !revengeTasksPending.isEmpty {
                                ForEach(revengeTasksPending) { task in
                                    taskRow(task: task, goalId: goalId)
                                }
                            }
                            if !revengeTasksCompleted.isEmpty {
                                ForEach(revengeTasksCompleted) { task in
                                    taskRow(task: task, goalId: goalId, isCompleted: true)
                                }
                            }
                        }
                        .padding(.horizontal)
                        .padding(.bottom, 12)
                    }
                    .background(AppTheme.cardBackground)
                    .overlay(RoundedRectangle(cornerRadius: AppTheme.radius).stroke(AppTheme.border, lineWidth: 1))
                    .clipShape(RoundedRectangle(cornerRadius: AppTheme.radius))
                }

                // 主线任务
                VStack(alignment: .leading, spacing: 0) {
                    Text("主线任务")
                        .font(.subheadline.bold())
                        .foregroundStyle(AppTheme.primaryText)
                        .padding()
                    VStack(alignment: .leading, spacing: 8) {
                        if !mainTasksPending.isEmpty {
                            Text("待办")
                                .font(.caption)
                                .foregroundStyle(AppTheme.mutedText)
                            ForEach(mainTasksPending) { task in
                                taskRow(task: task, goalId: goalId)
                            }
                        }
                        if !mainTasksCompleted.isEmpty {
                            Text("已完成")
                                .font(.caption)
                                .foregroundStyle(AppTheme.mutedText)
                            ForEach(mainTasksCompleted) { task in
                                taskRow(task: task, goalId: goalId, isCompleted: true)
                            }
                        }
                        if mainTasksPending.isEmpty && mainTasksCompleted.isEmpty {
                            Text("暂无任务")
                                .font(.caption)
                                .foregroundStyle(AppTheme.mutedText)
                                .padding(.vertical, 8)
                        }
                    }
                    .padding(.horizontal)
                    .padding(.bottom, 12)
                }
                .background(AppTheme.cardBackground)
                .overlay(RoundedRectangle(cornerRadius: AppTheme.radius).stroke(AppTheme.border, lineWidth: 1))
                .clipShape(RoundedRectangle(cornerRadius: AppTheme.radius))

                // 阶段奖励：仅目标拆解有；按章节展示（每章一个阶段奖励）
                if let entry = store.savedGoals.first(where: { $0.id == goalId }), entry.isGoalDecomposition {
                    stageRewardsSection(goalId: goalId)
                }

                // 建议日期与提醒（Phase 4）
                scheduleSection(goalId: goalId)
            }
            .padding()
            .padding(.bottom, 32)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) { Color.clear.frame(height: 32) }
        .sheet(isPresented: Binding(get: { scheduleTaskId != nil }, set: { if !$0 { scheduleTaskId = nil } })) {
            if let tid = scheduleTaskId, let t = tasks.first(where: { $0.id == tid }) {
                scheduleEditSheet(goalId: goalId, task: t)
                    .presentationDetents([.fraction(0.32)])
                    .presentationDragIndicator(.visible)
            }
        }
    }

    private func scheduleSection(goalId: String) -> some View {
        let pending = mainTasksPending + revengeTasksPending
        guard !pending.isEmpty else { return AnyView(EmptyView()) }
        return AnyView(
            VStack(alignment: .leading, spacing: 0) {
                Text("建议日期与提醒")
                    .font(.subheadline.bold())
                    .foregroundStyle(AppTheme.primaryText)
                    .padding()
                VStack(alignment: .leading, spacing: 8) {
                    ForEach(pending) { task in
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(task.title)
                                    .font(.subheadline)
                                    .foregroundStyle(AppTheme.primaryText)
                                    .lineLimit(1)
                                if let d = task.scheduledDate {
                                    Text("\(d)\(task.scheduledTime.map { " \($0)" } ?? "")")
                                        .font(.caption2)
                                        .foregroundStyle(AppTheme.mutedText)
                                } else {
                                    Text("未设置")
                                        .font(.caption2)
                                        .foregroundStyle(AppTheme.mutedText)
                                }
                            }
                            Spacer()
                            Button("设置") {
                                scheduleTaskId = task.id
                                let df = DateFormatter()
                                df.dateFormat = "yyyy-MM-dd"
                                scheduleDate = task.scheduledDate.flatMap { df.date(from: $0) } ?? Date()
                                scheduleTime = task.scheduledTime ?? "09:00"
                            }
                            .font(.caption)
                            .buttonStyle(.bordered)
                            .tint(AppTheme.primary)
                        }
                        .padding(.vertical, 4)
                    }
                }
                .padding(.horizontal)
                .padding(.bottom, 12)
            }
            .background(AppTheme.cardBackground)
            .overlay(RoundedRectangle(cornerRadius: AppTheme.radius).stroke(AppTheme.border, lineWidth: 1))
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.radius))
        )
    }

    private func scheduleEditSheet(goalId: String, task: Task) -> some View {
        let df = DateFormatter()
        df.dateFormat = "yyyy-MM-dd"
        return VStack(spacing: 16) {
            Capsule()
                .fill(Color.secondary.opacity(0.4))
                .frame(width: 40, height: 4)
                .padding(.top, 8)
            VStack(alignment: .leading, spacing: 4) {
                Text("建议日期与提醒")
                    .font(.headline)
                    .foregroundStyle(AppTheme.primaryText)
                Text("为任务安排一个合适的日期和提醒时间，帮助自己按节奏完成目标。")
                    .font(.caption2)
                    .foregroundStyle(AppTheme.mutedText)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal)

            HStack(spacing: 12) {
                Image(systemName: "calendar")
                    .font(.title3)
                    .foregroundStyle(AppTheme.primary)
                DatePicker("", selection: $scheduleDate, displayedComponents: .date)
                    .labelsHidden()
            }
            .padding(.horizontal)

            HStack(spacing: 12) {
                Image(systemName: "bell")
                    .font(.title3)
                    .foregroundStyle(AppTheme.primary)
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text("提醒时间")
                            .font(.subheadline)
                            .foregroundStyle(AppTheme.primaryText)
                        Spacer()
                        TextField("09:00", text: $scheduleTime)
                            .keyboardType(.numbersAndPunctuation)
                            .multilineTextAlignment(.trailing)
                            .textFieldStyle(.roundedBorder)
                            .frame(width: 80)
                    }
                    Toggle(isOn: $scheduleReminderEnabled) {
                        Text("在该时间发送本地提醒")
                            .font(.caption2)
                    }
                    .toggleStyle(SwitchToggleStyle(tint: AppTheme.primary))
                }
            }
            .padding(.horizontal)

            Spacer()

            HStack(spacing: 12) {
                Button {
                    scheduleTaskId = nil
                } label: {
                    Text("取消")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)

                Button {
                    let dateStr = df.string(from: scheduleDate)
                    let timeStr = scheduleTime.trimmingCharacters(in: .whitespaces).isEmpty ? nil : scheduleTime
                    store.setTaskSchedule(goalId: goalId, taskId: task.id, date: dateStr, time: timeStr)
                    if scheduleReminderEnabled {
                        TaskReminderService.requestAuthorization { granted in
                            if granted {
                                TaskReminderService.scheduleReminder(taskId: task.id, title: task.title, date: scheduleDate, time: timeStr)
                            }
                        }
                    } else {
                        TaskReminderService.cancelReminder(taskId: task.id)
                    }
                    scheduleTaskId = nil
                } label: {
                    Text("保存")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .tint(AppTheme.primary)
            }
            .padding(.horizontal)
            .padding(.bottom, 12)
        }
    }

    /// 按章节聚合：每章只展示一个阶段奖励（取该章第一个里程碑）
    private var chaptersWithFirstMilestone: [(chapterTitle: String, milestone: Milestone)] {
        var seen = Set<String>()
        return activeState.milestones.compactMap { m in
            guard !seen.contains(m.chapterTitle) else { return nil }
            seen.insert(m.chapterTitle)
            return (m.chapterTitle, m)
        }
    }

    private func stageRewardsSection(goalId: String) -> some View {
        ZStack {
            VStack(alignment: .leading, spacing: 0) {
            Text("阶段奖励（每章一个）")
                .font(.subheadline.bold())
                .foregroundStyle(AppTheme.primaryText)
                .padding()
            VStack(alignment: .leading, spacing: 12) {
                ForEach(chaptersWithFirstMilestone, id: \.milestone.id) { item in
                    let m = item.milestone
                    let isComplete = store.isMilestoneComplete(goalId: goalId, milestoneId: m.id)
                    let reward = m.stageReward
                    HStack(alignment: .top, spacing: 8) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(item.chapterTitle)
                                .font(.caption.bold())
                                .foregroundStyle(AppTheme.primaryText)
                            if let r = reward {
                                Text(r.description)
                                    .font(.caption)
                                    .foregroundStyle(AppTheme.secondaryText)
                                if r.isClaimed {
                                    Text("已领取")
                                        .font(.caption2)
                                        .foregroundStyle(AppTheme.mutedText)
                                } else if isComplete {
                                    Button("领取") {
                                        store.claimStageReward(goalId: goalId, milestoneId: m.id)
                                    }
                                    .font(.caption)
                                    .buttonStyle(.borderedProminent)
                                    .tint(AppTheme.primary)
                                }
                            } else {
                                Text("未设置")
                                    .font(.caption)
                                    .foregroundStyle(AppTheme.mutedText)
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        Button {
                            editingStageRewardMilestoneId = m.id
                            stageRewardEditText = reward?.description ?? ""
                        } label: {
                            Text(reward != nil ? "编辑" : "设置")
                                .font(.caption)
                        }
                        .buttonStyle(.bordered)
                        .tint(AppTheme.primary)
                    }
                    .padding(.vertical, 6)
                    .padding(.horizontal, 12)
                }
            }
            .padding(.horizontal)
            .padding(.bottom, 12)
            }
            .background(AppTheme.cardBackground)
            .overlay(RoundedRectangle(cornerRadius: AppTheme.radius).stroke(AppTheme.border, lineWidth: 1))
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.radius))

            if let editingId = editingStageRewardMilestoneId,
               let m = activeState.milestones.first(where: { $0.id == editingId }) {
                Color.black.opacity(0.25)
                    .ignoresSafeArea()
                    .onTapGesture {
                        withAnimation(.spring(response: 0.35, dampingFraction: 0.86)) {
                            editingStageRewardMilestoneId = nil
                        }
                    }
                VStack(spacing: 14) {
                    Capsule()
                        .fill(Color.secondary.opacity(0.35))
                        .frame(width: 32, height: 4)
                        .padding(.top, 6)
                    HStack(spacing: 8) {
                        Image(systemName: "gift.fill")
                            .font(.title3)
                            .foregroundStyle(.white)
                            .padding(8)
                            .background(LinearGradient(colors: [AppTheme.primary, AppTheme.primary.opacity(0.8)], startPoint: .topLeading, endPoint: .bottomTrailing))
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                        VStack(alignment: .leading, spacing: 4) {
                            Text("设置阶段奖励")
                                .font(.headline)
                                .foregroundStyle(AppTheme.primaryText)
                            Text(m.chapterTitle.isEmpty ? "为这一阶段准备一个小奖励，完成后给自己一点仪式感。" : m.chapterTitle)
                                .font(.caption2)
                                .foregroundStyle(AppTheme.mutedText)
                                .lineLimit(2)
                        }
                        Spacer()
                    }
                    .padding(.horizontal)
                    TextField("例如：休息 15 分钟、吃一块巧克力", text: $stageRewardEditText, axis: .vertical)
                        .lineLimit(2...4)
                        .padding(10)
                        .background(AppTheme.secondaryBackground)
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                        .padding(.horizontal)

                    HStack(spacing: 10) {
                        Button {
                            withAnimation(.spring(response: 0.35, dampingFraction: 0.86)) {
                                editingStageRewardMilestoneId = nil
                            }
                        } label: {
                            Text("取消")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.bordered)

                        Button {
                            let text = stageRewardEditText.trimmingCharacters(in: .whitespacesAndNewlines)
                            store.setStageReward(goalId: goalId, milestoneId: m.id, description: text.isEmpty ? nil : text)
                            withAnimation(.spring(response: 0.35, dampingFraction: 0.86)) {
                                editingStageRewardMilestoneId = nil
                            }
                        } label: {
                            Text("保存")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(AppTheme.primary)
                    }
                    .padding(.horizontal)
                    .padding(.bottom, 10)
                }
                .padding(.vertical, 14)
                .background(AppTheme.cardBackground)
                .clipShape(RoundedRectangle(cornerRadius: AppTheme.radiusLg))
                .shadow(color: .black.opacity(0.25), radius: 18, x: 0, y: 10)
                .padding(.horizontal, 32)
                .transition(.scale.combined(with: .opacity))
                .onAppear {
                    stageRewardEditText = m.stageReward?.description ?? ""
                }
            }
        }
    }

    /// 任务详情页中的「最终奖励」摘要卡
    private func finalRewardSummaryCard(goalId: String, reward: GoalReward, isComplete: Bool) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 6) {
                Image(systemName: "gift.fill")
                    .font(.caption)
                    .foregroundStyle(AppTheme.primary)
                Text("达成目标后的奖励")
                    .font(.subheadline.bold())
                    .foregroundStyle(AppTheme.primaryText)
            }
            if let data = store.finalRewardImageData(goalId: goalId), let ui = UIImage(data: data) {
                Image(uiImage: ui)
                    .resizable()
                    .scaledToFill()
                    .frame(height: 120)
                    .clipShape(RoundedRectangle(cornerRadius: AppTheme.radius))
                    .overlay(
                        RoundedRectangle(cornerRadius: AppTheme.radius)
                            .stroke(AppTheme.border.opacity(0.6), lineWidth: 0.5)
                    )
            }
            Text(reward.description)
                .font(.caption)
                .foregroundStyle(AppTheme.secondaryText)
            if reward.isClaimed {
                Text("已领取")
                    .font(.caption2)
                    .foregroundStyle(AppTheme.mutedText)
            } else if isComplete {
                Button("我领取了") {
                    store.claimFinalReward(goalId: goalId)
                }
                .font(.caption)
                .buttonStyle(.borderedProminent)
                .tint(AppTheme.primary)
            } else {
                Text("完成全部阶段后可领取")
                    .font(.caption2)
                    .foregroundStyle(AppTheme.mutedText)
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AppTheme.secondaryBackground)
        .overlay(RoundedRectangle(cornerRadius: AppTheme.radius).stroke(AppTheme.border, lineWidth: 1))
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.radius))
    }

    private func taskRow(task: Task, goalId: String, isCompleted: Bool = false) -> some View {
        HStack(alignment: .top) {
            Text(task.type.label(for: genre))
                .font(.caption2.bold())
                .padding(.horizontal, 6)
                .padding(.vertical, 4)
                .background(task.type == .main ? AppTheme.badgeMain : AppTheme.badgeDaily)
                .foregroundStyle(AppTheme.secondaryText)
                .clipShape(Capsule())
            VStack(alignment: .leading, spacing: 2) {
                Text(task.title)
                    .font(.subheadline)
                    .foregroundStyle(AppTheme.primaryText)
                Text("\(task.estimatedMinutes)分钟 · +\(task.rewardXP) EXP")
                    .font(.caption)
                    .foregroundStyle(AppTheme.mutedText)
            }
            Spacer()
            if isCompleted {
                Text("已完成")
                    .font(.caption)
                    .foregroundStyle(AppTheme.mutedText)
            } else {
                Button {
                    store.switchToGoal(id: goalId)
                    focusTaskId = TaskNav(id: task.id)
                } label: {
                    Label("开始", systemImage: "bolt.fill")
                        .font(.caption)
                }
                .buttonStyle(.borderedProminent)
                .tint(AppTheme.primary)
            }
        }
        .padding(.vertical, 6)
        .padding(.horizontal, 12)
    }
}

struct TasksView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationStack {
            TasksView()
                .environment(\.storyStore, StoryStore(authManager: AuthManager()))
        }
    }
}
