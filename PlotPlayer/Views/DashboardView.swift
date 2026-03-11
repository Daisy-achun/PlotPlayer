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
    @AppStorage("pp_hasSeenOnboarding") private var hasSeenOnboarding: Bool = false
    private struct FocusNav: Identifiable, Hashable { let id: String }

    /// 当前登录用户昵称（注册/引导页填写或编辑资料修改）
    private var displayNickname: String {
        guard let uid = authManager.currentUserId else { return "用户" }
        let nicknameKey = "plot_nickname_\(uid)"

        // 1. 优先使用已保存的账号昵称
        if let saved = UserDefaults.standard.string(forKey: nicknameKey),
           !saved.trimmingCharacters(in: .whitespaces).isEmpty {
            return saved
        }

        // 2. 其次使用登录引导页填写的昵称，并顺便同步到账号昵称
        if let onboardingName = UserDefaults.standard.string(forKey: "onboarding_nickname"),
           !onboardingName.trimmingCharacters(in: .whitespaces).isEmpty {
            UserDefaults.standard.set(onboardingName, forKey: nicknameKey)
            return onboardingName
        }

        // 3. 最后回退到邮箱前缀或默认「用户」
        return authManager.currentEmail?.split(separator: "@").first.map(String.init)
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
    /// 用于今日/本周视图：无排期时展示当前目标的前几项任务
    private var tasksForDisplay: [Task] {
        if !todayTasks.isEmpty { return todayTasks }
        return Array(store.state.tasks.prefix(5))
    }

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
                if !hasSeenOnboarding {
                    Section {
                        onboardingCard
                            .listRowInsets(EdgeInsets(top: 4, leading: 20, bottom: 4, trailing: 20))
                            .listRowBackground(Color.clear)
                            .listRowSeparator(.hidden)
                    }
                }
                Section {
                    newAdventureCard
                        .listRowInsets(EdgeInsets(top: 4, leading: 20, bottom: 4, trailing: 20))
                        .listRowBackground(Color.clear)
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
                    todayTimelineCard
                        .listRowInsets(EdgeInsets(top: 8, leading: 20, bottom: 8, trailing: 20))
                        .listRowBackground(AppTheme.cardBackground)
                        .listRowSeparator(.hidden)
                }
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
                Section {
                    monthSummaryCard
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

    /// 首页标题行：顶部标题 + 日期（放在列表顶部，避免 toolbar 被截断为...）
    private var pageTitleRow: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("你的故事宇宙")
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
        let lvl = userProfileStore.level
        let currentFloor = userProfileStore.expThreshold(for: lvl)
        let nextFloor: Int
        if lvl >= UserProfileStore.maxLevel {
            nextFloor = currentFloor
        } else {
            nextFloor = userProfileStore.expThreshold(for: lvl + 1)
        }
        let gainedInLevel = max(0, exp - currentFloor)
        let neededInLevel = max(1, nextFloor - currentFloor)
        let pct = lvl >= UserProfileStore.maxLevel ? 1.0 : min(1.0, Double(gainedInLevel) / Double(neededInLevel))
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
            if lvl >= UserProfileStore.maxLevel {
                Text("Lv.\(lvl) · EXP: \(exp)（已满级）")
                    .font(.caption2)
                    .foregroundStyle(AppTheme.mutedText)
            } else {
                Text("Lv.\(lvl) · EXP: \(exp)/\(nextFloor)")
                    .font(.caption2)
                    .foregroundStyle(AppTheme.mutedText)
            }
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

    /// 首页中的「新建冒险」大按钮卡片
    private var newAdventureCard: some View {
        Button {
            createPath.append(CreateNavStep.entry)
        } label: {
            HStack(spacing: 16) {
                ZStack {
                    RoundedRectangle(cornerRadius: 20)
                        .fill(
                            LinearGradient(
                                colors: [
                                    AppTheme.primary.opacity(0.95),
                                    AppTheme.primary.opacity(0.6)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 72, height: 72)
                    Image(systemName: "sparkles")
                        .font(.system(size: 30, weight: .semibold))
                        .foregroundStyle(.white)
                }
                VStack(alignment: .leading, spacing: 6) {
                    Text("新建冒险")
                        .font(.headline)
                        .foregroundStyle(AppTheme.primaryText)
                    Text("设定一个大目标，让故事替你记录每一步成长。")
                        .font(.caption)
                        .foregroundStyle(AppTheme.secondaryText)
                        .lineLimit(2)
                    Text("点击开始 · AI 生成专属剧情")
                        .font(.caption2)
                        .foregroundStyle(AppTheme.mutedText)
                }
                Spacer()
            }
            .padding()
            .background(AppTheme.cardBackground)
            .overlay(
                RoundedRectangle(cornerRadius: AppTheme.radius)
                    .stroke(AppTheme.border, lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.radius))
            .shadow(color: .black.opacity(0.06), radius: 10, x: 0, y: 6)
        }
        .buttonStyle(.plain)
    }

    /// 首次使用时的简短引导卡片
    private var onboardingCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("如何开始使用？")
                .font(.headline)
                .foregroundStyle(AppTheme.primaryText)
            Text("1. 点击下方「新建冒险」，填写你的大目标。")
                .font(.caption)
                .foregroundStyle(AppTheme.secondaryText)
            Text("2. 选择喜欢的故事标签，让 AI 帮你拆解目标。")
                .font(.caption)
                .foregroundStyle(AppTheme.secondaryText)
            Text("3. 在任务中心按步骤专注，每次专注都会推进剧情、获得奖励。")
                .font(.caption)
                .foregroundStyle(AppTheme.secondaryText)
            HStack {
                Spacer()
                Button {
                    hasSeenOnboarding = true
                } label: {
                    Text("我知道了")
                        .font(.caption)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                }
                .buttonStyle(.bordered)
                .tint(AppTheme.primary)
            }
        }
        .padding()
        .background(AppTheme.cardBackground)
        .overlay(
            RoundedRectangle(cornerRadius: AppTheme.radius)
                .stroke(AppTheme.border, lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.radius))
    }

    /// 今日学习时间线（简约预览），点击进入完整时间线
    private var todayTimelineCard: some View {
        NavigationLink {
            LearningTimelineView()
        } label: {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text("今日学习时间线")
                        .font(.headline)
                        .foregroundStyle(AppTheme.primaryText)
                    Spacer()
                    let totalMinutes = todaySessions.reduce(0) { $0 + Int($1.end.timeIntervalSince($1.start) / 60) }
                    Text(totalMinutes > 0 ? "\(totalMinutes / 60)h \(totalMinutes % 60)min" : "尚未开始")
                        .font(.caption)
                        .foregroundStyle(AppTheme.mutedText)
                }
                if todaySessions.isEmpty {
                    Text("今天还没有专注，可以先定一个 25 分钟小目标～")
                        .font(.subheadline)
                        .foregroundStyle(AppTheme.mutedText)
                        .padding(.vertical, 4)
                } else {
                    VStack(alignment: .leading, spacing: 8) {
                        ForEach(todaySessions.prefix(3)) { session in
                            HStack(spacing: 10) {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("\(timeString(session.start)) ~ \(timeString(session.end))")
                                        .font(.caption)
                                        .foregroundStyle(AppTheme.secondaryText)
                                    // 黑色主标题：优先使用用户选择的标签，其次是实际输入的行动名称，最后才是剧情任务名
                                    let tagTitle = (session.tags ?? []).joined(separator: " · ")
                                    Text(tagTitle.isEmpty ? (session.realActionNote ?? session.taskTitle ?? "专注任务")
                                                          : tagTitle)
                                        .font(.subheadline)
                                        .foregroundStyle(AppTheme.primaryText)
                                        .lineLimit(1)
                                }
                                Spacer()
                                let duration = Int(session.end.timeIntervalSince(session.start) / 60)
                                Text("\(duration)m")
                                    .font(.caption2)
                                    .foregroundStyle(AppTheme.mutedText)
                            }
                            .padding(.vertical, 2)
                        }
                        if todaySessions.count > 3 {
                            Text("查看更多时间线…")
                                .font(.caption)
                                .foregroundStyle(AppTheme.mutedText)
                        }
                    }
                }
            }
            .padding()
            .background(AppTheme.cardBackground)
            .overlay(RoundedRectangle(cornerRadius: AppTheme.radius).stroke(AppTheme.border, lineWidth: 1))
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.radius))
        }
        .buttonStyle(.plain)
    }

    private var todaySessions: [FocusSessionRecord] {
        let fmt = DateFormatter()
        fmt.dateFormat = "yyyy-MM-dd"
        let key = fmt.string(from: Date())
        return (userProfileStore.profile.focusSessions[key] ?? []).sorted { $0.start < $1.start }
    }

    private func timeString(_ date: Date) -> String {
        let f = DateFormatter()
        f.dateFormat = "HH:mm"
        return f.string(from: date)
    }

    // MARK: - 月视图预览卡片
    private var monthSummaryCard: some View {
        NavigationLink {
            ScheduleMonthView()
        } label: {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text("本月日程（月视图）")
                        .font(.headline)
                        .foregroundStyle(AppTheme.primaryText)
                    Spacer()
                    Text(monthLabel)
                        .font(.caption)
                        .foregroundStyle(AppTheme.mutedText)
                }
                // 在首页卡片中直接嵌入一份当月日历的简约预览
                MonthCalendarPreview()
                    .frame(height: 220)
            }
            .padding()
            .background(AppTheme.cardBackground)
            .overlay(RoundedRectangle(cornerRadius: AppTheme.radius).stroke(AppTheme.border, lineWidth: 1))
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.radius))
        }
        .buttonStyle(.plain)
    }

    private var monthLabel: String {
        let f = DateFormatter()
        f.dateFormat = "yyyy年M月"
        return f.string(from: Date())
    }

    private var monthTotalMinutes: Int {
        let cal = Calendar.current
        let today = Date()
        let comps = cal.dateComponents([.year, .month], from: today)
        let start = cal.date(from: comps) ?? today
        let range = cal.range(of: .day, in: .month, for: start) ?? 1..<1
        return range.reduce(0) { acc, day in
            let d = cal.date(byAdding: .day, value: day - 1, to: start) ?? start
            return acc + userProfileStore.focusMinutes(on: d)
        }
    }

    private var monthTotalTasks: Int {
        let cal = Calendar.current
        let today = Date()
        let comps = cal.dateComponents([.year, .month], from: today)
        let start = cal.date(from: comps) ?? today
        let range = cal.range(of: .day, in: .month, for: start) ?? 1..<1
        return range.reduce(0) { acc, day in
            let d = cal.date(byAdding: .day, value: day - 1, to: start) ?? start
            return acc + userProfileStore.tasksCompleted(on: d)
        }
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

    /// 周专注分钟数柱状图（近 7 天）+ 本周任务完成数
    private var weeklyFocusChartCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("本周专注")
                    .font(.headline)
                    .foregroundStyle(AppTheme.primaryText)
                Spacer()
                Text("本周完成 \(userProfileStore.weeklyTasksCompletedCount) 个任务")
                    .font(.caption)
                    .foregroundStyle(AppTheme.mutedText)
            }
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
                    statItem(title: "专注成功", value: "\(userProfileStore.focusSuccessCount)", unit: "次")
                    statItem(title: "专注失败", value: "\(userProfileStore.focusFailureCount)", unit: "次")
                }
                let avg = userProfileStore.averageDailyFocusMinutes
                let avgHours = avg / 60
                let avgMinutes = avg % 60
                Text("日均专注时长：\(avgHours)小时\(avgMinutes)分")
                    .font(.caption2)
                    .foregroundStyle(AppTheme.mutedText)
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

    /// 学习时间线入口（移动到首页）
    private var learningTimelineEntry: some View {
        NavigationLink {
            LearningTimelineView()
        } label: {
            HStack {
                Text("学习时间线")
                    .font(.headline)
                    .foregroundStyle(AppTheme.primaryText)
                Spacer()
                Text("按日查看专注与任务")
                    .font(.caption)
                    .foregroundStyle(AppTheme.mutedText)
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundStyle(AppTheme.mutedText)
            }
            .padding()
            .background(AppTheme.cardBackground)
            .overlay(RoundedRectangle(cornerRadius: AppTheme.radius).stroke(AppTheme.border, lineWidth: 1))
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.radius))
        }
        .buttonStyle(.plain)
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
