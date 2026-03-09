//
//  StoryReadingView.swift
//  PlotPlayer
//
//  阅读式故事页 - 像读书一样推进剧情
//

import SwiftUI

struct StoryReadingView: View {
    /// 为 false 时由外部 NavigationStack 包裹（如从首页导航进入），避免双重导航栈
    var embedInNavigationStack: Bool = true
    @Environment(\.storyStore) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var focusTaskNav: TaskNav?
    @State private var showChapterToc = false
    @State private var showGoalPicker = false
    @State private var scrollTargetChapter: Int?
    private struct TaskNav: Identifiable, Hashable { let id: String }

    private var story: StoryUniverse? { store.state.story }
    private var generated: GeneratedStory? { store.state.generated }
    private var paragraphs: [ReadingParagraph] { store.state.readingParagraphs }
    private var currentIdx: Int { store.state.currentTaskIndex }
    private var tasks: [Task] { store.state.tasks }
    private var currentMilestone: GeneratedMilestone? {
        guard let g = generated, currentIdx < g.milestones.count else { return nil }
        return g.milestones[currentIdx]
    }
    private var currentTasks: [Task] {
        if store.state.pendingRedemption {
            return tasks.filter { $0.type == .revenge && $0.status == .pending }
        }
        guard let m = currentMilestone else { return [] }
        return tasks.filter { $0.milestoneId == m.id && $0.type == .main && $0.status == .pending }
    }
    private var hasMoreTasks: Bool {
        guard let g = generated else { return false }
        return store.state.pendingRedemption || currentIdx < g.milestones.count
    }

    private var mainContent: some View {
        Group {
            if story == nil || generated == nil {
                emptyView
            } else {
                readingContent
            }
        }
        .background(AppTheme.background)
        .navigationTitle("故事")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if story != nil && generated != nil {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        showChapterToc = true
                    } label: {
                        Image(systemName: "list.bullet")
                        Text("目录")
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showGoalPicker = true
                    } label: {
                        Image(systemName: "book.closed.fill")
                        Text("选择冒险")
                    }
                }
            }
        }
        .sheet(isPresented: $showGoalPicker) {
            GoalPickerSheet(
                goals: store.sortedGoals,
                currentGoalId: store.activeGoalId,
                onSelect: { id in
                    store.switchToGoal(id: id)
                    showGoalPicker = false
                },
                onDismiss: { showGoalPicker = false }
            )
        }
        .sheet(isPresented: $showChapterToc) {
            ChapterTocSheet(
                milestones: generated?.milestones ?? [],
                currentIdx: currentIdx,
                onSelectChapter: { idx in
                    showChapterToc = false
                    scrollToChapter(idx)
                }
            )
        }
        .navigationDestination(item: $focusTaskNav) { nav in
            FocusView(taskId: nav.id, fromReading: true) {
                focusTaskNav = nil
            }
        }
    }

    var body: some View {
        if embedInNavigationStack {
            NavigationStack { mainContent }
        } else {
            mainContent
        }
    }

    private var emptyView: some View {
        VStack(spacing: 28) {
            Image(systemName: "book.closed.fill")
                .font(.system(size: 64))
                .foregroundStyle(AppTheme.mutedText)
            Text("还没有故事")
                .font(.title2.bold())
                .foregroundStyle(AppTheme.primaryText)
            Text("去创建大目标，AI 会为你生成专属故事宇宙")
                .font(.subheadline)
                .foregroundStyle(AppTheme.secondaryText)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 24)
            Text("在首页点击「新建冒险」开始你的第一个故事")
                .font(.caption)
                .foregroundStyle(AppTheme.mutedText)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 24)
            NavigationLink(destination: CreateView(path: .constant(NavigationPath()), dismissOnStartReading: true)) {
                Label("新建冒险", systemImage: "plus.circle.fill")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .tint(AppTheme.primary)
            .padding(.horizontal, 32)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding()
        .safeAreaInset(edge: .bottom, spacing: 0) { Color.clear.frame(height: 1) }
    }

    private var readingContent: some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    if let g = generated, let s = story {
                        Text(g.location)
                            .font(.caption)
                            .foregroundStyle(AppTheme.mutedText)
                        Text(s.title.hasPrefix("《") ? s.title : "《\(s.title)》")
                            .font(.title2.bold())
                            .foregroundStyle(AppTheme.primaryText)
                    }
                    ForEach(Array(displayGroupsWithScroll.enumerated()), id: \.element.group.id) { idx, item in
                        groupViewWithId(item, prevIsNarrative: idx > 0 && isPrevNarrative(displayGroups, at: idx))
                    }
                    if hasMoreTasks && !currentTasks.isEmpty {
                        if store.state.pendingRedemption, let m = currentMilestone {
                            taskSection(milestone: m, isRedemption: true)
                        } else if let m = currentMilestone {
                            taskSection(milestone: m, isRedemption: false)
                        }
                    }
                    if !hasMoreTasks && !paragraphs.isEmpty {
                        VStack(spacing: 12) {
                            Text("—— 本章终 ——")
                                .font(.subheadline)
                                .foregroundStyle(AppTheme.mutedText)
                            Text(store.state.taskSuccessCount >= store.state.taskFailureCount ? "恭喜通关！主角一路高歌，新的冒险即将开启..." : "局势不利，但故事尚未终章。重整旗鼓，再来一战！")
                                .font(.caption)
                                .foregroundStyle(AppTheme.secondaryText)
                            if let goalId = store.activeGoalId, store.isGoalComplete(goalId: goalId), let entry = store.activeEntry, entry.isGoalDecomposition, let reward = entry.finalReward {
                                finalRewardCard(goalId: goalId, reward: reward)
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                    }
                }
                .padding()
                .padding(.bottom, 24)
            }
            .scrollIndicators(.visible)
            .safeAreaInset(edge: .bottom, spacing: 0) { Color.clear.frame(height: 32) }
            .onChange(of: scrollTargetChapter) { _, new in
                if let ch = new {
                    withAnimation(.easeInOut(duration: 0.3)) {
                        proxy.scrollTo("chapter-\(ch)", anchor: .top)
                    }
                    scrollTargetChapter = nil
                }
            }
        }
    }

    private func scrollToChapter(_ idx: Int) {
        scrollTargetChapter = idx
    }

    /// 带滚动 id 的分组（章节起始处有 id 以便定位）
    private var displayGroupsWithScroll: [(group: ParagraphGroup, scrollId: String?, isJustGenerated: Bool)] {
        var chapterIdx = 0
        return displayGroups.map { entry in
            var sid: String? = nil
            if case .single(let p) = entry.group, p.type == .chapterTitle {
                sid = "chapter-\(chapterIdx)"
                chapterIdx += 1
            }
            return (entry.group, sid, entry.isJustGenerated)
        }
    }

    @ViewBuilder
    private func groupViewWithId(_ item: (group: ParagraphGroup, scrollId: String?, isJustGenerated: Bool), prevIsNarrative: Bool) -> some View {
        let base = paragraphGroupView(item.group, prevIsNarrative: prevIsNarrative, isJustGenerated: item.isJustGenerated)
        if let id = item.scrollId {
            base.id(id)
        } else {
            base
        }
    }

    /// 将段落分组：连续 narrative/taskOutcome 合并；仅 lastCompletedTaskId 的段落加竖线，之前的不要
    private var displayGroups: [(group: ParagraphGroup, isJustGenerated: Bool)] {
        var groups: [(ParagraphGroup, Bool)] = []
        var narrativeBuffer: [ReadingParagraph] = []
        let lastTaskId = store.state.lastCompletedTaskId
        func flushBuffer(_ buf: [ReadingParagraph], isNew: Bool) {
            if !buf.isEmpty {
                groups.append((.narrativeBlock(buf), isNew))
            }
        }
        func flushNarrative() {
            guard !narrativeBuffer.isEmpty else { return }
            guard let tid = lastTaskId, let firstNewIdx = narrativeBuffer.firstIndex(where: { $0.taskId == tid }) else {
                groups.append((.narrativeBlock(narrativeBuffer), false))
                narrativeBuffer = []
                return
            }
            if firstNewIdx > 0 {
                flushBuffer(Array(narrativeBuffer[..<firstNewIdx]), isNew: false)
            }
            flushBuffer(Array(narrativeBuffer[firstNewIdx...]), isNew: true)
            narrativeBuffer = []
        }
        for p in paragraphs {
            switch p.type {
            case .chapterTitle:
                flushNarrative()
                groups.append((.single(p), false))
            case .reward, .punishment:
                flushNarrative()
                let isNew = lastTaskId != nil && p.taskId == lastTaskId
                groups.append((.single(p), isNew))
            case .narrative, .taskOutcome:
                narrativeBuffer.append(p)
            }
        }
        flushNarrative()
        return groups
    }

    private enum ParagraphGroup: Identifiable {
        case single(ReadingParagraph)
        case narrativeBlock([ReadingParagraph])
        var id: String {
            switch self {
            case .single(let p): return p.id
            case .narrativeBlock(let arr): return arr.map(\.id).joined(separator: "-")
            }
        }
    }

    private func isPrevNarrative(_ groups: [(group: ParagraphGroup, isJustGenerated: Bool)], at idx: Int) -> Bool {
        guard idx > 0 else { return false }
        if case .narrativeBlock = groups[idx - 1].group { return true }
        return false
    }

    @ViewBuilder
    private func paragraphGroupView(_ group: ParagraphGroup, prevIsNarrative: Bool, isJustGenerated: Bool = false) -> some View {
        let content = Group {
            switch group {
            case .single(let p):
                singleParagraphView(p, prevIsNarrative: prevIsNarrative)
            case .narrativeBlock(let arr):
                mergedNarrativeBlock(arr)
            }
        }
        if isJustGenerated {
            switch group {
            case .single(let p) where p.type == .reward || p.type == .punishment:
                content.padding(.vertical, 4)
            default:
                HStack(alignment: .top, spacing: 12) {
                    Rectangle()
                        .fill(Color.black)
                        .frame(width: 3)
                    content
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .padding(.leading, 0)
                .padding(.trailing, 16)
                .padding(.vertical, 8)
            }
        } else {
            content
                .padding(.vertical, 4)
        }
    }

    @ViewBuilder
    private func singleParagraphView(_ p: ReadingParagraph, prevIsNarrative: Bool) -> some View {
        switch p.type {
        case .chapterTitle:
            Text("【\(p.content)】")
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(AppTheme.primaryText)
        case .reward:
            continuationBlock {
                VStack(alignment: .leading, spacing: 8) {
                    Text("【奖励】")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(AppTheme.primaryText)
                    ForEach(rewardItems(p.content), id: \.self) { item in
                        Text(attributedRewardItem("• \(item)"))
                            .font(.subheadline)
                            .foregroundStyle(AppTheme.secondaryText)
                    }
                }
            }
            .background(AppTheme.secondaryBackground)
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.radius))
        case .punishment:
            continuationBlock {
                VStack(alignment: .leading, spacing: 8) {
                    Text("【惩罚】")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(AppTheme.primaryText)
                    ForEach(punishmentItems(p.content), id: \.self) { item in
                        Text(attributedRewardItem("• \(item)"))
                            .font(.subheadline)
                            .foregroundStyle(AppTheme.secondaryText)
                    }
                }
            }
            .background(AppTheme.secondaryBackground)
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.radius))
        default:
            EmptyView()
        }
    }

    /// 续写叙事块：无黑色竖线，模拟小说阅读排版
    private func mergedNarrativeBlock(_ items: [ReadingParagraph]) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            ForEach(items) { p in
                ForEach(paragraphs(from: p.content), id: \.self) { para in
                    Text(attributedNarrative(para))
                        .font(.system(size: 16, weight: .regular))
                        .lineSpacing(10)
                        .foregroundStyle(AppTheme.primaryText)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
        .padding(.vertical, 4)
    }

    /// 左侧黑色竖线：仅用于系统提示、奖励、惩罚，竖线靠最左与奖励对齐
    private func continuationBlock<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Rectangle()
                .fill(Color.black)
                .frame(width: 3)
            content()
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.leading, 0)
        .padding(.trailing, 16)
        .padding(.vertical, 12)
    }

    private func paragraphs(from text: String) -> [String] {
        text.components(separatedBy: "\n\n")
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
    }

    private func attributedNarrative(_ text: String) -> AttributedString {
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
                bold.font = .system(size: 15, weight: .bold)
                result += bold
                lastEnd = fullRange.upperBound
            }
        }
        result += AttributedString(String(text[lastEnd...]))
        return result
    }

    private func attributedRewardItem(_ text: String) -> AttributedString {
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

    private func rewardItems(_ content: String) -> [String] {
        let text = content
            .replacingOccurrences(of: "**(奖励)**", with: "")
            .replacingOccurrences(of: "**奖励**：", with: "")
            .replacingOccurrences(of: "奖励：", with: "")
            .trimmingCharacters(in: .whitespaces)
        return text.split(separator: "，").map { String($0).trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
    }

    private func punishmentItems(_ content: String) -> [String] {
        let text = content
            .replacingOccurrences(of: "**(惩罚)**", with: "")
            .replacingOccurrences(of: "**惩罚**：", with: "")
            .replacingOccurrences(of: "惩罚：", with: "")
            .trimmingCharacters(in: .whitespaces)
        var items: [String] = []
        if text.contains("挽回任务：") {
            let parts = text.split(separator: "挽回任务：", maxSplits: 1)
            items = parts[0].split(separator: "，").map { String($0).trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
            if parts.count > 1 {
                items.append("挽回任务：\(parts[1].trimmingCharacters(in: .whitespaces))")
            }
        } else {
            items = text.split(separator: "，").map { String($0).trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
        }
        return items
    }

    private func taskSection(milestone: GeneratedMilestone, isRedemption: Bool = false) -> some View {
        let genre = story?.genre ?? .urbanRomance
        let redemptionLabel = genre.revengeTaskLabel
        return VStack(alignment: .leading, spacing: 12) {
            if isRedemption {
                continuationBlock {
                    Text("【\(redemptionLabel)任务】上一战失利，必须完成此次专注才能继续剧情。")
                        .font(.subheadline)
                        .foregroundStyle(AppTheme.primaryText)
                }
                .background(AppTheme.cardBackground)
                .clipShape(RoundedRectangle(cornerRadius: AppTheme.radius))
                .padding(.leading, -16)
            } else if let prompt = milestone.systemPrompt, !prompt.isEmpty {
                continuationBlock {
                    Text("【系统提示】：\(prompt)")
                        .font(.subheadline)
                        .foregroundStyle(AppTheme.primaryText)
                }
                .background(AppTheme.cardBackground)
                .clipShape(RoundedRectangle(cornerRadius: AppTheme.radius))
                .padding(.leading, -16)
            }
            Text(isRedemption ? "此刻，\(redemptionLabel)的机会：" : plotContextLabel + "你面临以下选择：")
                .font(.subheadline)
                .foregroundStyle(AppTheme.secondaryText)
            ForEach(currentTasks) { task in
                Button {
                    focusTaskNav = TaskNav(id: task.id)
                } label: {
                    taskOptionCard(task)
                }
                .buttonStyle(.plain)
            }
        }
        .padding()
        .background(AppTheme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.radius))
    }

    /// 根据胜负与题材生成过渡语，不硬编码具体人名，保持与 AI 生成故事一致
    private var plotContextLabel: String {
        let genre = story?.genre ?? .urbanRomance
        if currentIdx == 0 { return "此时，" }
        let s = store.state.taskSuccessCount
        let f = store.state.taskFailureCount
        switch genre {
        case .urbanRomance:
            if s > f { return "上一战你赢了，对手脸色难看。此刻，" }
            if f > s { return "上一战失利，对方更嚣张了。此刻，" }
        case .wuxia:
            if s > f { return "上一役你技高一筹，敌手折服。此刻，" }
            if f > s { return "上一役落败，师门对你失望。此刻，" }
        case .magicAcademy:
            if s > f { return "上次咒语大成，教授刮目相看。此刻，" }
            if f > s { return "上次魔力反噬，室友为你担忧。此刻，" }
        case .historical:
            if s > f { return "上次考校惊艳，老者频频颔首。此刻，" }
            if f > s { return "上次考校失利，老者叹息连连。此刻，" }
        }
        return "战局胶着。此刻，"
    }

    private func taskOptionCard(_ task: Task) -> some View {
        let durLabel = task.estimatedMinutes == 10 ? "轻量" : (task.estimatedMinutes == 25 ? "标准" : "深入")
        return VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(task.title)
                    .font(.subheadline.bold())
                    .foregroundStyle(AppTheme.primaryText)
                Spacer()
                Text("\(task.estimatedMinutes) 分钟 · \(durLabel) · \(String(repeating: "★", count: task.difficulty))")
                    .font(.caption)
                    .foregroundStyle(AppTheme.secondaryText)
            }
            Text(task.storyContext.missionBrief)
                .font(.caption)
                .foregroundStyle(AppTheme.secondaryText)
            HStack {
                Image(systemName: "bolt.fill")
                    .font(.caption)
                Text("开始行动")
                    .font(.caption)
            }
            .foregroundStyle(AppTheme.primaryText)
        }
        .padding()
        .background(AppTheme.cardBackground)
        .overlay(RoundedRectangle(cornerRadius: 8).stroke(AppTheme.border, lineWidth: 1))
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }

    /// 大目标达成后的最终奖励卡片：展示奖励描述与「已领取」/「我领取了」按钮
    private func finalRewardCard(goalId: String, reward: GoalReward) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                Image(systemName: "gift.fill")
                    .foregroundStyle(AppTheme.primary)
                Text("达成目标 · 你的奖励")
                    .font(.subheadline.bold())
                    .foregroundStyle(AppTheme.primaryText)
            }
            Text(reward.description)
                .font(.body)
                .foregroundStyle(AppTheme.secondaryText)
            if reward.isClaimed {
                HStack(spacing: 6) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.caption)
                    Text("已领取")
                        .font(.caption)
                }
                .foregroundStyle(AppTheme.mutedText)
            } else {
                Button {
                    store.claimFinalReward(goalId: goalId)
                } label: {
                    Label("我领取了", systemImage: "checkmark.circle")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .tint(AppTheme.primary)
            }
        }
        .padding()
        .background(AppTheme.secondaryBackground)
        .overlay(RoundedRectangle(cornerRadius: AppTheme.radius).stroke(AppTheme.border, lineWidth: 1))
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.radius))
    }
}

/// 剧情目录 Sheet：按章显示，每章只显示一次（不重复初段/中段/末段）
struct ChapterTocSheet: View {
    let milestones: [GeneratedMilestone]
    let currentIdx: Int
    let onSelectChapter: (Int) -> Void
    @Environment(\.dismiss) private var dismiss

    /// 每章 3 个 milestone，取每章首个作为代表，去重章节标题
    private var uniqueChapters: [(startIdx: Int, title: String)] {
        var result: [(Int, String)] = []
        var lastTitle = ""
        for (idx, m) in milestones.enumerated() {
            if m.chapterTitle != lastTitle {
                lastTitle = m.chapterTitle
                result.append((idx, m.chapterTitle))
            }
        }
        return result
    }

    /// 仅当已续写到该章节（currentIdx >= 该章首 milestone）才可访问
    var body: some View {
        NavigationStack {
            List {
                ForEach(Array(uniqueChapters.enumerated()), id: \.element.startIdx) { _, ch in
                    let isLocked = currentIdx < ch.startIdx
                    let currentChapter = uniqueChapters.last { currentIdx >= $0.startIdx }
                    let isCurrent = currentChapter.map { $0.startIdx == ch.startIdx } ?? false
                    Button {
                        if !isLocked {
                            onSelectChapter(ch.startIdx)
                            dismiss()
                        }
                    } label: {
                        HStack {
                            Text(ch.title)
                                .font(.subheadline)
                                .foregroundStyle(isLocked ? AppTheme.mutedText : AppTheme.primaryText)
                            Spacer()
                            if isLocked {
                                Image(systemName: "lock.fill")
                                    .font(.caption)
                                    .foregroundStyle(AppTheme.mutedText)
                            } else if isCurrent {
                                Image(systemName: "book.fill")
                                    .font(.caption)
                                    .foregroundStyle(AppTheme.primary)
                            }
                        }
                    }
                    .disabled(isLocked)
                }
            }
            .navigationTitle("剧情目录")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("完成") { dismiss() }
                }
            }
        }
    }
}

/// 选择冒险 Sheet：在故事页切换不同已建立的冒险
struct GoalPickerSheet: View {
    let goals: [SavedGoalEntry]
    let currentGoalId: String?
    let onSelect: (String) -> Void
    let onDismiss: () -> Void
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                ForEach(goals) { entry in
                    let isCurrent = entry.id == currentGoalId
                    let title = entry.goalTitle.hasPrefix("《") ? entry.goalTitle : "《\(entry.goalTitle)》"
                    let chapter = entry.state.story.map { "第 \($0.currentChapter) 章 / 共 \($0.totalChapters) 章" } ?? "—"
                    Button {
                        onSelect(entry.id)
                        dismiss()
                    } label: {
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(title)
                                    .font(.subheadline.bold())
                                    .foregroundStyle(AppTheme.primaryText)
                                Text(entry.state.generated?.location ?? "")
                                    .font(.caption)
                                    .foregroundStyle(AppTheme.secondaryText)
                                Text(chapter)
                                    .font(.caption2)
                                    .foregroundStyle(AppTheme.mutedText)
                            }
                            Spacer()
                            if isCurrent {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundStyle(AppTheme.primary)
                            }
                        }
                        .padding(.vertical, 4)
                    }
                    .buttonStyle(.plain)
                }
            }
            .navigationTitle("选择冒险")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("完成") {
                        onDismiss()
                        dismiss()
                    }
                }
            }
        }
    }
}

struct StoryReadingView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationStack {
            StoryReadingView()
                .environment(\.storyStore, StoryStore(authManager: AuthManager()))
        }
    }
}
