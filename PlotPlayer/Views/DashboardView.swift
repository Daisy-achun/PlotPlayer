//
//  DashboardView.swift
//  PlotPlayer
//
//  专注羊 - 首页仪表盘
//

import SwiftUI

/// 新建冒险导航步骤（用 path 控制，避免 isPresented 与 for 混用导致跳转异常）
enum CreateNavStep: Hashable {
    case entry
    case goalDecompose
    case experienceLife
    case startReading
}

struct DashboardView: View {
    @Environment(\.authManager) private var authManager
    @Environment(\.storyStore) private var store
    @Environment(\.userProfileStore) private var userProfileStore
    @State private var createPath = NavigationPath()
    @State private var focusTaskId: FocusNav?
    @State private var showTaskHistory = false
    private struct FocusNav: Identifiable, Hashable { let id: String }

    /// 当前登录用户昵称（注册时填写或编辑资料修改）
    private var displayNickname: String {
        guard let uid = authManager.currentUserId else { return "用户" }
        return UserDefaults.standard.string(forKey: "plot_nickname_\(uid)")
            ?? authManager.currentEmail?.split(separator: "@").first.map(String.init)
            ?? "用户"
    }
    private var tasks: [Task] { store.state.tasks }
    private var todayTasks: [Task] {
        let df = DateFormatter()
        df.dateFormat = "yyyy-MM-dd"
        let today = df.string(from: Date())
        return tasks.filter { $0.scheduledDate == today }
    }
    private var currentTask: Task? { todayTasks.first { $0.status == .inProgress } }
    private var pendingTasks: [Task] { todayTasks.filter { $0.status == .pending } }

    var body: some View {
        NavigationStack(path: $createPath) {
            List {
                Section {
                    pageTitleRow
                        .listRowInsets(EdgeInsets(top: 16, leading: 20, bottom: 8, trailing: 20))
                        .listRowBackground(Color.clear)
                        .listRowSeparator(.hidden)
                }
                Section {
                    heroCard
                        .listRowInsets(EdgeInsets(top: 8, leading: 20, bottom: 8, trailing: 20))
                        .listRowBackground(AppTheme.cardBackground)
                        .listRowSeparator(.hidden)
                }
                Section {
                    if let current = currentTask {
                        currentTaskCard(current)
                    } else {
                        quickStartCard
                    }
                }
                .listRowInsets(EdgeInsets(top: 8, leading: 20, bottom: 8, trailing: 20))
                .listRowBackground(AppTheme.cardBackground)
                .listRowSeparator(.hidden)
                Section {
                    todayFocusCard
                        .listRowInsets(EdgeInsets(top: 8, leading: 20, bottom: 8, trailing: 20))
                        .listRowBackground(AppTheme.cardBackground)
                        .listRowSeparator(.hidden)
                }
                Section {
                    weeklyFocusChartCard
                        .listRowInsets(EdgeInsets(top: 8, leading: 20, bottom: 8, trailing: 20))
                        .listRowBackground(AppTheme.cardBackground)
                        .listRowSeparator(.hidden)
                }
                Section {
                    taskStatsCard
                        .listRowInsets(EdgeInsets(top: 8, leading: 20, bottom: 8, trailing: 20))
                        .listRowBackground(AppTheme.cardBackground)
                        .listRowSeparator(.hidden)
                }
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
            .background(AppTheme.background)
            .safeAreaInset(edge: .bottom, spacing: 0) { Color.clear.frame(height: 24) }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        createPath.append(CreateNavStep.entry)
                    } label: {
                        Image(systemName: "plus.circle")
                        Text("新建冒险")
                    }
                    .foregroundStyle(AppTheme.primary)
                }
            }
            .navigationDestination(for: CreateNavStep.self) { step in
                switch step {
                case .entry:
                    CreateEntryView(path: $createPath)
                case .goalDecompose:
                    CreateView(path: $createPath)
                case .experienceLife:
                    ExperienceLifeView(path: $createPath)
                case .startReading:
                    StoryReadingView(embedInNavigationStack: false)
                }
            }
            .navigationDestination(item: $focusTaskId) { nav in
                FocusView(taskId: nav.id, fromReading: false) {
                    focusTaskId = nil
                }
            }
        }
    }

    /// 首页标题行：专注羊 + 日期（放在列表顶部，避免 toolbar 被截断为...）
    private var pageTitleRow: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("专注羊")
                .font(.title.bold())
                .foregroundStyle(AppTheme.primaryText)
            Text(dateLabel)
                .font(.subheadline)
                .foregroundStyle(AppTheme.secondaryText)
        }
    }

    private var dateLabel: String {
        let f = DateFormatter()
        f.dateFormat = "M月d日"
        return "\(f.string(from: Date())) · 觉醒第 \(userProfileStore.streakDays) 天"
    }

    private var heroCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 16) {
                ZStack {
                    Circle()
                        .fill(AppTheme.primary)
                        .frame(width: 56, height: 56)
                    Text("Lv.\(userProfileStore.level)")
                        .font(.caption.bold())
                        .foregroundStyle(AppTheme.accentInverse)
                }
                VStack(alignment: .leading, spacing: 4) {
                    Text("你好，\(displayNickname)")
                        .font(.title2.bold())
                        .foregroundStyle(AppTheme.primaryText)
                    if let title = userProfileStore.title {
                        Text(title)
                            .font(.subheadline)
                            .foregroundStyle(AppTheme.secondaryText)
                    }
                    Text("今天是觉醒的第 \(userProfileStore.streakDays) 天")
                        .font(.caption)
                        .foregroundStyle(AppTheme.mutedText)
                    if let current = currentTask {
                        Text("当前任务：\(current.title)")
                            .font(.caption)
                            .foregroundStyle(AppTheme.primaryText)
                    }
                }
                Spacer()
            }
            expBar
        }
        .padding()
        .background(AppTheme.cardBackground)
        .overlay(RoundedRectangle(cornerRadius: AppTheme.radius).stroke(AppTheme.border, lineWidth: 1))
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.radius))
    }

    private var expBar: some View {
        let exp = userProfileStore.experience
        let nextLevelExp = userProfileStore.level * 100
        let pct = min(1.0, Double(exp % 100) / 100)
        return VStack(alignment: .leading, spacing: 4) {
            GeometryReader { g in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(AppTheme.secondaryBackground)
                    RoundedRectangle(cornerRadius: 4)
                        .fill(AppTheme.primary)
                        .frame(width: g.size.width * CGFloat(pct))
                }
            }
            .frame(height: 8)
            Text("EXP: \(exp)/\(nextLevelExp)")
                .font(.caption2)
                .foregroundStyle(AppTheme.mutedText)
        }
    }

    private func currentTaskCard(_ task: Task) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("进行中的任务")
                    .font(.headline)
                    .foregroundStyle(AppTheme.primaryText)
                Spacer()
                Text("\(task.progressMinutes ?? 0)/\(task.estimatedMinutes) 分钟")
                    .font(.caption)
                    .foregroundStyle(AppTheme.secondaryText)
            }
            Text(task.title)
                .font(.title3.bold())
                .foregroundStyle(AppTheme.primaryText)
            Text(String(task.storyContext.missionBrief.prefix(60)) + "...")
                .font(.subheadline)
                .foregroundStyle(AppTheme.secondaryText)
                .lineLimit(2)
            Button {
                focusTaskId = FocusNav(id: task.id)
            } label: {
                Label("继续任务", systemImage: "bolt.fill")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .tint(AppTheme.primary)
        }
        .padding()
        .background(AppTheme.secondaryBackground)
        .overlay(RoundedRectangle(cornerRadius: AppTheme.radius).stroke(AppTheme.borderStrong, lineWidth: 1.5))
        .overlay(Rectangle().fill(AppTheme.primary).frame(width: 4).clipShape(RoundedRectangle(cornerRadius: AppTheme.radius)), alignment: .leading)
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.radius))
    }

    private var quickStartCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("今日第一个任务")
                .font(.headline)
                .foregroundStyle(AppTheme.primaryText)
            if let first = pendingTasks.first {
                Text(first.title)
                    .font(.title3.bold())
                    .foregroundStyle(AppTheme.primaryText)
                Text("\(first.estimatedMinutes) 分钟 · +\(first.rewardXP) EXP")
                    .font(.subheadline)
                    .foregroundStyle(AppTheme.secondaryText)
                Button {
                    focusTaskId = FocusNav(id: first.id)
                } label: {
                    Label("开始行动", systemImage: "bolt.fill")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .tint(AppTheme.primary)
            } else if tasks.isEmpty {
                Text("暂无任务，新建冒险开始你的故事")
                    .font(.subheadline)
                    .foregroundStyle(AppTheme.mutedText)
            } else {
                Text("今日任务已全部完成！")
                    .font(.subheadline)
                    .foregroundStyle(AppTheme.mutedText)
            }
        }
        .padding()
        .background(AppTheme.cardBackground)
        .overlay(RoundedRectangle(cornerRadius: AppTheme.radius).stroke(AppTheme.border, lineWidth: 1))
        .overlay(Rectangle().fill(AppTheme.primary).frame(width: 3).clipShape(RoundedRectangle(cornerRadius: AppTheme.radius)), alignment: .leading)
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.radius))
    }

    private var todayFocusCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("今日专注")
                .font(.headline)
                .foregroundStyle(AppTheme.primaryText)
            HStack(spacing: 12) {
                Text("\(userProfileStore.todayFocusMinutes / 60)小时\(userProfileStore.todayFocusMinutes % 60)分")
                    .font(.subheadline.bold())
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(AppTheme.secondaryBackground)
                    .foregroundStyle(AppTheme.primaryText)
                    .clipShape(Capsule())
                Text("连续\(userProfileStore.streakDays)天")
                    .font(.subheadline)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(AppTheme.secondaryBackground)
                    .foregroundStyle(AppTheme.primaryText)
                    .clipShape(Capsule())
            }
            Text("专注质量趋势")
                .font(.caption)
                .foregroundStyle(AppTheme.mutedText)
            FocusQualityChartView(data: focusQualityData)
                .frame(height: 120)
        }
        .padding()
        .background(AppTheme.cardBackground)
        .overlay(RoundedRectangle(cornerRadius: AppTheme.radius).stroke(AppTheme.border, lineWidth: 1))
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.radius))
    }

    private var focusQualityData: [FocusQualityPoint] { userProfileStore.focusQualityData }

    /// 周专注分钟数柱状图（近 7 天）
    private var weeklyFocusChartCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("本周专注时长")
                .font(.headline)
                .foregroundStyle(AppTheme.primaryText)
            Text("近 7 天每日专注分钟数")
                .font(.caption)
                .foregroundStyle(AppTheme.mutedText)
            WeeklyFocusBarChartView(data: userProfileStore.weeklyFocusData)
                .frame(height: 100)
        }
        .padding()
        .background(AppTheme.cardBackground)
        .overlay(RoundedRectangle(cornerRadius: AppTheme.radius).stroke(AppTheme.border, lineWidth: 1))
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.radius))
    }

    /// 任务与学习行为统计
    private var taskStatsCard: some View {
        Button {
            showTaskHistory = true
        } label: {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text("学习行为统计")
                        .font(.headline)
                        .foregroundStyle(AppTheme.primaryText)
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.caption)
                        .foregroundStyle(AppTheme.mutedText)
                }
                HStack(spacing: 16) {
                    statItem(title: "任务完成", value: "\(userProfileStore.totalTasksCompletedCount)", unit: "个")
                    statItem(title: "累计专注", value: "\(userProfileStore.experience)", unit: "EXP")
                    statItem(title: "连续天数", value: "\(userProfileStore.streakDays)", unit: "天")
                }
            }
            .padding()
            .background(AppTheme.cardBackground)
            .overlay(RoundedRectangle(cornerRadius: AppTheme.radius).stroke(AppTheme.border, lineWidth: 1))
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.radius))
        }
        .buttonStyle(.plain)
        .sheet(isPresented: $showTaskHistory) {
            TaskHistoryView()
        }
    }

    private func statItem(title: String, value: String, unit: String) -> some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.title2.bold())
                .foregroundStyle(AppTheme.primaryText)
            Text("\(title)\(unit)")
                .font(.caption2)
                .foregroundStyle(AppTheme.mutedText)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
        .background(AppTheme.secondaryBackground)
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }

}

struct DashboardView_Previews: PreviewProvider {
    static var previews: some View {
        DashboardView()
            .environment(\.storyStore, StoryStore(authManager: AuthManager()))
            .environment(\.authManager, AuthManager())
            .environment(\.userProfileStore, UserProfileStore(authManager: AuthManager()))
    }
}
