//
//  TasksView.swift
//
//  任务中心：按小说故事列表呈现，每项以生成图为背景，点击进入该故事的待办任务
//

import SwiftUI

struct TasksView: View {
    @Environment(\.storyStore) private var store
    @State private var selectedGoalId: String?
    @State private var focusTaskId: TaskNav?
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

    private let tasksPerChapter = 3

    /// 当前章节的 milestone ids（每章 3 个）
    private var currentChapterMilestoneIds: [String] {
        guard let gen = activeState.generated else { return [] }
        let idx = activeState.currentTaskIndex
        let chapterStart = (idx / tasksPerChapter) * tasksPerChapter
        return (chapterStart..<min(chapterStart + tasksPerChapter, gen.milestones.count))
            .map { gen.milestones[$0].id }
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
        let chapterStartIdx = (idx / tasksPerChapter) * tasksPerChapter
        guard chapterStartIdx < gen.milestones.count else { return "" }
        return gen.milestones[chapterStartIdx].chapterTitle
    }

    var body: some View {
        NavigationStack {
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
        VStack(spacing: 16) {
            Text("暂无小说故事")
                .font(.subheadline)
                .foregroundStyle(AppTheme.secondaryText)
            Text("新建冒险后，这里会显示每个故事的待办任务")
                .font(.caption)
                .foregroundStyle(AppTheme.mutedText)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding()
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
            }
            .padding()
        }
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
