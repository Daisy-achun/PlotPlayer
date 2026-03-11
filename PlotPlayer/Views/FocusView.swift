//
//  FocusView.swift
//  PlotPlayer
//
//  专注羊 - 专注页：准备 → 倒计时 → 成功/失败结算（小羊 IP）
//

import SwiftUI

enum FocusPhase {
    case ready
    case focusing
    case success
    case failed
}

struct FocusView: View {
    @Environment(\.storyStore) private var store
    @Environment(\.userProfileStore) private var userProfileStore
    @Environment(\.feedbackStore) private var feedbackStore
    @Environment(\.dismiss) private var dismiss
    let taskId: String
    let fromReading: Bool
    var onComplete: (() -> Void)?

    @State private var phase: FocusPhase = .ready
    @State private var secondsRemaining: Int = 0
    @State private var showAbandonConfirm = false
    @State private var focusRewards: String?
    @State private var agentNarrative: String?
    @State private var agentNarrativeSummary: String?
    @State private var agentRewards: String?
    @State private var isGeneratingContinuation = false
    @State private var typewriterLength: Int = 0
    @State private var typewriterTask: _Concurrency.Task<Void, Never>?
    @State private var usedFallbackNarrative = false
    private var willCallAgent: Bool { fromReading && LLMService.isConfigured }
    @State private var lastActualMinutes: Int = 0
    @State private var countdownTask: _Concurrency.Task<Void, Never>?
    @State private var graceSecondsRemaining: Int = 10  // 10 秒内取消无惩罚
    @State private var startButtonScale: CGFloat = 1.0
    @State private var successRewardScale: CGFloat = 0.0
    @State private var successRewardOpacity: Double = 0.0
    @State private var failureShake: Bool = false
    @State private var realActionText: String = ""
    @State private var selectedTags: Set<String> = []
    private let predefinedTags: [String] = ["写作", "阅读", "考试", "编程", "运动", "项目", "复盘"]

    private var focusTask: Task? {
        let tasks = store.state.tasks
        return tasks.first { $0.id == taskId } ?? tasks.first
    }
    private var totalSeconds: Int { (focusTask?.estimatedMinutes ?? 25) * 60 }
    private var progress: Double {
        guard totalSeconds > 0 else { return 0 }
        return 1 - Double(secondsRemaining) / Double(totalSeconds)
    }
    private var user: User { MockData.user }

    var body: some View {
        Group {
            if focusTask == nil {
                emptyTaskView
            } else {
                switch phase {
                case .ready: readyView
                case .focusing: focusingView
                case .success: resultView(success: true)
                case .failed: resultView(success: false)
                }
            }
        }
        .background(AppTheme.background)
        .navigationTitle("专注")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            if secondsRemaining == 0, let t = focusTask {
                secondsRemaining = t.estimatedMinutes * 60
            }
        }
    }

    private var emptyTaskView: some View {
        VStack(spacing: 16) {
            Text("任务不存在")
                .foregroundStyle(AppTheme.secondaryText)
            Button("返回") { onComplete?(); dismiss() }
                .buttonStyle(.bordered)
                .tint(AppTheme.primary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var readyView: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                if let t = focusTask {
                    // 小羊 IP 引导
                    VStack(spacing: 12) {
                        Image("SheepFocusing")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 64, height: 64)
                        Text("专注完成即可解锁剧情")
                            .font(.headline)
                            .foregroundStyle(AppTheme.primaryText)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)

                    Text(t.storyContext.missionBrief.split(separator: "。").first.map(String.init) ?? t.storyContext.missionBrief)
                        .font(.caption)
                        .foregroundStyle(AppTheme.mutedText)
                    Text(t.title)
                        .font(.title2.bold())
                        .foregroundStyle(AppTheme.primaryText)
                    HStack(spacing: 16) {
                        Text("预计 \(t.estimatedMinutes) 分钟")
                        Text("难度 \(String(repeating: "★", count: t.difficulty))")
                        Text("奖励 +\(t.rewardXP) EXP")
                    }
                    .font(.subheadline)
                    .foregroundStyle(AppTheme.secondaryText)
                    VStack(alignment: .leading, spacing: 8) {
                        Text(t.storyContext.missionBrief)
                            .font(.subheadline)
                            .foregroundStyle(AppTheme.secondaryText)
                        Label("专注完成即可解锁剧情，中断则任务失败", systemImage: "exclamationmark.triangle")
                            .font(.caption)
                            .foregroundStyle(AppTheme.secondaryText)
                    }
                    .padding()
                    .background(AppTheme.cardBackground)
                    .overlay(RoundedRectangle(cornerRadius: AppTheme.radius).stroke(AppTheme.border, lineWidth: 1))
                    .clipShape(RoundedRectangle(cornerRadius: AppTheme.radius))
                    // 真实待办 + 标签补充区域
                    VStack(alignment: .leading, spacing: 8) {
                        Text("这次你打算具体做什么？")
                            .font(.subheadline.bold())
                            .foregroundStyle(AppTheme.primaryText)
                        TextField("例如：学习编程 1 小时 / 完成第二章习题", text: $realActionText)
                            .textFieldStyle(.roundedBorder)
                        Text("给这次专注打个标签（可多选）")
                            .font(.caption)
                            .foregroundStyle(AppTheme.secondaryText)
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(predefinedTags, id: \.self) { tag in
                                    let isSelected = selectedTags.contains(tag)
                                    Text(tag)
                                        .font(.caption)
                                        .padding(.horizontal, 10)
                                        .padding(.vertical, 6)
                                        .background(isSelected ? AppTheme.primary : AppTheme.secondaryBackground)
                                        .foregroundStyle(isSelected ? AppTheme.accentInverse : AppTheme.primaryText)
                                        .clipShape(Capsule())
                                        .onTapGesture {
                                            if isSelected {
                                                selectedTags.remove(tag)
                                            } else {
                                                selectedTags.insert(tag)
                                            }
                                        }
                                }
                            }
                        }
                    }
                    .padding()
                    .background(AppTheme.cardBackground)
                    .overlay(RoundedRectangle(cornerRadius: AppTheme.radius).stroke(AppTheme.border, lineWidth: 1))
                    .clipShape(RoundedRectangle(cornerRadius: AppTheme.radius))
                    Button {
                        graceSecondsRemaining = 10
                        withAnimation(.interpolatingSpring(stiffness: 220, damping: 16)) {
                            startButtonScale = 0.95
                        }
                        withAnimation(.interpolatingSpring(stiffness: 180, damping: 14).delay(0.05)) {
                            startButtonScale = 1.05
                        }
                        withAnimation(.interpolatingSpring(stiffness: 160, damping: 18).delay(0.12)) {
                            startButtonScale = 1.0
                            phase = .focusing
                        }
                    } label: {
                        Text("开始行动")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(AppTheme.primary)
                    Button("返回") {
                        onComplete?()
                        dismiss()
                    }
                    .foregroundStyle(AppTheme.secondaryText)
                    .frame(maxWidth: .infinity)
                }
            }
            .padding()
        }
        .scaleEffect(startButtonScale)
    }

    private var focusingView: some View {
        VStack(spacing: 24) {
            // 小羊翻书视频 + 倒计时（视频加载失败时显示静态小羊）
            LoopingVideoPlayer(resourceName: "SheepFlipBook", fileExtension: "mp4", fallbackImage: "SheepFocusing")
                .frame(width: 120, height: 120)
                .clipShape(RoundedRectangle(cornerRadius: 12))
            ZStack {
                Circle()
                    .stroke(AppTheme.secondaryBackground, lineWidth: 8)
                    .frame(width: 180, height: 180)
                Circle()
                    .trim(from: 0, to: CGFloat(progress))
                    .stroke(AppTheme.primary, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                    .frame(width: 180, height: 180)
                    .rotationEffect(.degrees(-90))
                VStack(spacing: 4) {
                    Text(timeString(secondsRemaining))
                        .font(.system(size: 42, weight: .bold, design: .monospaced))
                        .foregroundStyle(AppTheme.primaryText)
                    Text("剩余")
                        .font(.caption)
                        .foregroundStyle(AppTheme.secondaryText)
                }
            }
            Text("保持专注即可解锁剧情，中断则任务失败")
                .font(.subheadline)
                .foregroundStyle(AppTheme.secondaryText)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            HStack(spacing: 16) {
                Button {
                    completeFocus(success: true)
                } label: {
                    Label("提前完成", systemImage: "checkmark")
                }
                .buttonStyle(.borderedProminent)
                .tint(AppTheme.primary)
                Button {
                    if graceSecondsRemaining > 0 {
                        onComplete?()
                        dismiss()
                    } else {
                        showAbandonConfirm = true
                    }
                } label: {
                    Text(graceSecondsRemaining > 0 ? "取消 (\(graceSecondsRemaining))" : "放弃任务")
                }
                .buttonStyle(.bordered)
                .tint(AppTheme.primary)
            }
            Text(graceSecondsRemaining > 0 ? "10s 内取消无惩罚" : "警告：中断将视为任务失败")
                .font(.caption2)
                .foregroundStyle(AppTheme.mutedText)
        }
        .padding()
        .onAppear {
            startTimer()
            startGraceCountdown()
        }
        .onDisappear {
            countdownTask?.cancel()
            countdownTask = nil
        }
        .alert("确认放弃？", isPresented: $showAbandonConfirm) {
            Button("坚持住！继续任务", role: .cancel) {
                showAbandonConfirm = false
            }
            Button("无奈放弃", role: .destructive) {
                showAbandonConfirm = false
                completeFocus(success: false)
            }
        } message: {
            Text("中断专注，任务将失败，无法解锁剧情")
        }
    }

    private func startGraceCountdown() {
        _Concurrency.Task { @MainActor in
            while graceSecondsRemaining > 0 {
                try? await _Concurrency.Task.sleep(nanoseconds: 1_000_000_000) // 1秒
                if _Concurrency.Task.isCancelled { return }
                graceSecondsRemaining = max(0, graceSecondsRemaining - 1)
            }
        }
    }

    @ViewBuilder
    private func resultView(success: Bool) -> some View {
        let t = focusTask!
        let templateNarrative = success ? t.storyContext.successNarrative : t.storyContext.failureNarrative
        let templateRewards = StoryGeneratorService.defaultFocusRewards(
            success: success,
            estimatedMinutes: t.estimatedMinutes,
            actualMinutes: lastActualMinutes,
            genre: store.state.story?.genre ?? .urbanRomance
        )
        let narrative = agentNarrative ?? templateNarrative
        let rewards = agentRewards ?? templateRewards
        let displaySummary = agentNarrativeSummary ?? narrativeSummary(narrative, maxChars: 100)
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // 小羊 IP 结算（专注成功/失败的视频）
                if success {
                    VStack(spacing: 12) {
                        ZStack(alignment: .topTrailing) {
                            // 专注成功：欢呼小羊视频，播放一次后停留在最后一帧
                            LoopingVideoView(name: "sheep_happy", shouldLoop: false)
                                .frame(height: 140)
                                .clipShape(RoundedRectangle(cornerRadius: 18))
                            Image(systemName: "checkmark.circle.fill")
                                .font(.system(size: 28))
                                .foregroundStyle(AppTheme.success)
                                .offset(x: 8, y: -8)
                        }
                        Text("太棒了！专注 \(lastActualMinutes) 分钟，解锁新剧情")
                            .font(.title2.bold())
                            .foregroundStyle(AppTheme.primaryText)
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                    .scaleEffect(successRewardScale)
                    .opacity(successRewardOpacity)
                    .onAppear {
                        successRewardScale = 0.8
                        successRewardOpacity = 0.0
                        withAnimation(.spring(response: 0.5, dampingFraction: 0.7, blendDuration: 0.1)) {
                            successRewardScale = 1.0
                            successRewardOpacity = 1.0
                        }
                    }
                } else {
                    HStack(spacing: 12) {
                        // 专注失败：悲伤小羊视频，播放一次后停留在最后一帧
                        LoopingVideoView(name: "sheep_sad", shouldLoop: false)
                            .frame(height: 120)
                            .clipShape(RoundedRectangle(cornerRadius: 18))
                        VStack(alignment: .leading, spacing: 4) {
                            HStack(spacing: 6) {
                                Image(systemName: "xmark.circle.fill")
                                    .font(.system(size: 32))
                                    .foregroundStyle(AppTheme.danger)
                                Text("任务失败")
                                    .font(.title3.bold())
                                    .foregroundStyle(AppTheme.danger)
                            }
                            Text("没关系，我们下次一起再试一次。")
                                .font(.caption)
                                .foregroundStyle(AppTheme.mutedText)
                        }
                    }
                    .offset(x: failureShake ? -6 : 0)
                    .onAppear {
                        failureShake = false
                        withAnimation(.linear(duration: 0.08).repeatCount(8, autoreverses: true)) {
                            failureShake = true
                        }
                    }
                }
                if isGeneratingContinuation || (willCallAgent && agentNarrative == nil) {
                    HStack(spacing: 8) {
                        ProgressView()
                            .scaleEffect(0.9)
                        Text("AI 正在续写剧情...")
                            .font(.subheadline)
                            .foregroundStyle(AppTheme.mutedText)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 20)
                } else {
                    if usedFallbackNarrative {
                        Text("AI 续写暂时不可用，本次展示的是离线剧情模板。")
                            .font(.caption2)
                            .foregroundStyle(AppTheme.mutedText)
                    }
                    Text(typewriterDisplayText(displaySummary))
                        .font(.subheadline)
                        .foregroundStyle(AppTheme.secondaryText)
                        .onAppear { startTypewriter(fullText: displaySummary) }
                        .onChange(of: agentNarrative) { _, newVal in
                            if newVal != nil {
                                let s = agentNarrativeSummary ?? narrativeSummary(narrative, maxChars: 100)
                                startTypewriter(fullText: s)
                            }
                        }
                }
                VStack(alignment: .leading, spacing: 8) {
                    Text(success ? "获得奖励" : "惩罚与挽回")
                        .font(.headline)
                        .foregroundStyle(AppTheme.primaryText)
                    Text(attributedRewards(rewards))
                        .font(.subheadline)
                        .foregroundStyle(AppTheme.secondaryText)
                    if success {
                        Text("+\(t.rewardXP) 经验值")
                            .foregroundStyle(AppTheme.primaryText)
                        Text("+\(max(1, lastActualMinutes / 15)) 专注币")
                            .foregroundStyle(AppTheme.primaryText)
                    }
                }
                .padding()
                .background(AppTheme.cardBackground)
                .overlay(RoundedRectangle(cornerRadius: AppTheme.radius).stroke(AppTheme.border, lineWidth: 1))
                .clipShape(RoundedRectangle(cornerRadius: AppTheme.radius))
                if fromReading {
                    Button {
                        store.processFocusReturn(taskId: taskId, outcome: success, narrative: narrative, focusRewards: rewards)
                        if success, let goalId = store.activeGoalId {
                            let (stageDesc, stepsToFinal) = store.completionFeedbackFor(goalId: goalId, taskId: taskId)
                            feedbackStore.showCompletionFeedback(xp: focusTask?.rewardXP ?? 0, stageReward: stageDesc, stepsToFinalReward: stepsToFinal)
                        } else if success {
                            feedbackStore.showCompletionFeedback(xp: focusTask?.rewardXP ?? 0, stageReward: nil, stepsToFinalReward: nil)
                        }
                        onComplete?()
                        dismiss()
                    } label: {
                        Text("继续阅读")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(AppTheme.primary)
                } else {
                    HStack(spacing: 12) {
                        Button {
                            store.processFocusReturn(taskId: taskId, outcome: success, narrative: narrative, focusRewards: rewards)
                            if success, let goalId = store.activeGoalId {
                                let (stageDesc, stepsToFinal) = store.completionFeedbackFor(goalId: goalId, taskId: taskId)
                                feedbackStore.showCompletionFeedback(xp: focusTask?.rewardXP ?? 0, stageReward: stageDesc, stepsToFinalReward: stepsToFinal)
                            } else if success {
                                feedbackStore.showCompletionFeedback(xp: focusTask?.rewardXP ?? 0, stageReward: nil, stepsToFinalReward: nil)
                            }
                            onComplete?()
                            dismiss()
                        } label: {
                            Text("返回首页")
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(AppTheme.primary)
                        Button {
                            store.processFocusReturn(taskId: taskId, outcome: success, narrative: narrative, focusRewards: rewards)
                            if success, let goalId = store.activeGoalId {
                                let (stageDesc, stepsToFinal) = store.completionFeedbackFor(goalId: goalId, taskId: taskId)
                                feedbackStore.showCompletionFeedback(xp: focusTask?.rewardXP ?? 0, stageReward: stageDesc, stepsToFinalReward: stepsToFinal)
                            } else if success {
                                feedbackStore.showCompletionFeedback(xp: focusTask?.rewardXP ?? 0, stageReward: nil, stepsToFinalReward: nil)
                            }
                            onComplete?()
                            dismiss()
                        } label: {
                            Text("去读故事")
                        }
                        .buttonStyle(.bordered)
                        .tint(AppTheme.primary)
                    }
                }
            }
            .padding()
        }
        .task(id: "\(success)-\(taskId)") {
            await triggerContinuationAgent(success: success)
        }
    }

    private func triggerContinuationAgent(success: Bool) async {
        guard let t = focusTask else { return }
        guard LLMService.isConfigured else { return }

        isGeneratingContinuation = true
        defer { isGeneratingContinuation = false }

        #if DEBUG
        print("[FocusView] 开始生成续写内容...")
        print("[FocusView] 任务: \(t.title), 结果: \(success ? "成功" : "失败")")
        #endif

        // 获取当前任务的章节信息
        let currentChapterTitle: String
        let currentChapterIndex: Int
        let currentTaskIndexInChapter: Int
        let isLastTaskInChapter: Bool
        let nextChapterTitle: String?

        if let gen = store.state.generated,
           let currentTaskIndex = store.state.tasks.firstIndex(where: { $0.id == t.id }),
           currentTaskIndex < gen.milestones.count {
            let currentMilestone = gen.milestones[currentTaskIndex]
            currentChapterTitle = currentMilestone.chapterTitle
            currentChapterIndex = currentTaskIndex

            // 按章节标题分组，计算当前任务在本章中的索引（不假设每章固定任务数）
            let sameChapterMilestones = gen.milestones.enumerated().filter { $0.element.chapterTitle == currentMilestone.chapterTitle }
            let indexInSameChapter = sameChapterMilestones.firstIndex(where: { $0.offset == currentTaskIndex }) ?? 0
            currentTaskIndexInChapter = indexInSameChapter
            let tasksInThisChapter = sameChapterMilestones.count
            isLastTaskInChapter = (indexInSameChapter == tasksInThisChapter - 1) || currentTaskIndex == gen.milestones.count - 1

            // 获取下一章的标题
            if currentTaskIndex + 1 < gen.milestones.count {
                let nextMilestone = gen.milestones[currentTaskIndex + 1]
                nextChapterTitle = nextMilestone.chapterTitle != currentMilestone.chapterTitle ? nextMilestone.chapterTitle : nil
            } else {
                nextChapterTitle = nil
            }
        } else {
            currentChapterTitle = "第一章"
            currentChapterIndex = 0
            currentTaskIndexInChapter = 0
            isLastTaskInChapter = false
            nextChapterTitle = nil
        }

        let input = StoryContinuatorInput(
            task: t,
            success: success,
            actualMinutes: max(1, lastActualMinutes),
            previousParagraphs: store.state.readingParagraphs,
            genre: store.state.story?.genre ?? .urbanRomance,
            tags: store.state.generated?.tags ?? [],
            currentChapterTitle: currentChapterTitle,
            currentChapterIndex: currentChapterIndex,
            currentTaskIndexInChapter: currentTaskIndexInChapter,
            isLastTaskInChapter: isLastTaskInChapter,
            nextChapterTitle: nextChapterTitle
        )

        let startTime = Date()
        if let output = await StoryContinuatorAgent.generate(input: input) {
            let duration = Date().timeIntervalSince(startTime)
            #if DEBUG
            print("[FocusView] 续写生成完成，耗时: \(Int(duration))秒")
            #endif
            await MainActor.run {
                agentNarrative = output.narrative
                agentNarrativeSummary = output.narrativeSummary
                agentRewards = output.focusRewards
                usedFallbackNarrative = output.isFallback
            }
        } else {
            #if DEBUG
            print("[FocusView] 续写生成失败，将使用本地模板")
            #endif
        }
    }

    private func attributedRewards(_ text: String) -> AttributedString {
        var result = AttributedString()
        let pattern = "\\*\\*(.+?)\\*\\*"
        guard let regex = try? NSRegularExpression(pattern: pattern) else {
            return AttributedString(text)
        }
        let ns = text as NSString
        let range = NSRange(location: 0, length: ns.length)
        let matches = regex.matches(in: text, range: range)
        var lastEnd = text.startIndex
        for m in matches {
            if m.numberOfRanges >= 2 {
                let full = m.range(at: 0)
                let inner = m.range(at: 1)
                guard let fullRange = Range(full, in: text), let innerRange = Range(inner, in: text) else { continue }
                result += AttributedString(String(text[lastEnd..<fullRange.lowerBound]))
                var bold = AttributedString(String(text[innerRange]))
                bold.font = .subheadline.bold()
                result += bold
                lastEnd = fullRange.upperBound
            }
        }
        result += AttributedString(String(text[lastEnd...]))
        return result
    }

    private func narrativeSummary(_ text: String, maxChars: Int) -> String {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.count <= maxChars { return trimmed }
        let end = trimmed.index(trimmed.startIndex, offsetBy: maxChars, limitedBy: trimmed.endIndex) ?? trimmed.endIndex
        return String(trimmed[..<end]).trimmingCharacters(in: .whitespacesAndNewlines) + "…"
    }

    private func typewriterDisplayText(_ full: String) -> String {
        let len = min(typewriterLength, full.count)
        let idx = full.index(full.startIndex, offsetBy: len, limitedBy: full.endIndex) ?? full.endIndex
        return String(full[..<idx])
    }

    private func startTypewriter(fullText: String) {
        typewriterTask?.cancel()
        typewriterLength = 0
        guard !fullText.isEmpty else { return }
        typewriterTask = _Concurrency.Task { @MainActor in
            for i in 1...fullText.count {
                if _Concurrency.Task.isCancelled { return }
                typewriterLength = i
                try? await _Concurrency.Task.sleep(nanoseconds: 20_000_000) // 0.02秒，快速打字效果
            }
        }
    }

    private func timeString(_ secs: Int) -> String {
        let m = secs / 60
        let s = secs % 60
        return String(format: "%02d:%02d", m, s)
    }

    private func startTimer() {
        countdownTask?.cancel()
        countdownTask = _Concurrency.Task { @MainActor in
            while secondsRemaining > 0 {
                try? await _Concurrency.Task.sleep(nanoseconds: 1_000_000_000) // 1秒
                if _Concurrency.Task.isCancelled { return }
                secondsRemaining -= 1
            }
            completeFocus(success: true)
        }
    }

    private func completeFocus(success: Bool) {
        countdownTask?.cancel()
        countdownTask = nil
        lastActualMinutes = max(1, (totalSeconds - secondsRemaining + 59) / 60)
        userProfileStore.recordFocusSession(
            minutes: lastActualMinutes,
            success: success,
            rewardXP: focusTask?.rewardXP ?? 0,
            taskTitle: focusTask?.title,
            realActionNote: realActionText.isEmpty ? nil : realActionText,
            tags: Array(selectedTags)
        )
        phase = success ? .success : .failed
    }
}

#Preview {
    NavigationStack {
        FocusView(taskId: "task_1", fromReading: false)
            .environment(\.storyStore, StoryStore(authManager: AuthManager()))
            .environment(\.authManager, AuthManager())
            .environment(\.userProfileStore, UserProfileStore(authManager: AuthManager()))
            .environment(\.feedbackStore, FeedbackStore())
    }
}
