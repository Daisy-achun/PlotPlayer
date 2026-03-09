//
//  LearningTimelineView.swift
//  PlotPlayer
//
//  学习时间线：按日期倒序展示每日专注分钟、完成任务数
//

import SwiftUI

struct LearningTimelineView: View {
    @Environment(\.userProfileStore) private var userProfileStore
    @State private var currentWeekStart: Date = LearningTimelineView.mondayFor(Date())

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("按周查看每天的专注时间线（几点到几点在做什么）")
                    .font(.caption)
                    .foregroundStyle(AppTheme.secondaryText)

                weekHeaderBar
                daySummaryCard
                timelineList
            }
            .padding()
        }
        .background(AppTheme.background)
        .gesture(
            DragGesture(minimumDistance: 30)
                .onEnded { value in
                    if value.translation.width < -40 {
                        // 向左滑：下一周
                        currentWeekStart = Calendar.current.date(byAdding: .day, value: 7, to: currentWeekStart) ?? currentWeekStart
                    } else if value.translation.width > 40 {
                        // 向右滑：上一周
                        currentWeekStart = Calendar.current.date(byAdding: .day, value: -7, to: currentWeekStart) ?? currentWeekStart
                    }
                }
        )
        .navigationTitle("学习时间线")
        .navigationBarTitleDisplayMode(.inline)
    }

    // MARK: - 顶部周视图（周一~周日）

    private var weekHeaderBar: some View {
        let days = weekDays(for: currentWeekStart)
        let today = Calendar.current.startOfDay(for: Date())

        return HStack(spacing: 8) {
            ForEach(days, id: \.self) { day in
                let isToday = Calendar.current.isDate(day, inSameDayAs: today)
                VStack(spacing: 4) {
                    Text(weekdayShortLabel(for: day))
                        .font(.caption2)
                        .foregroundStyle(isToday ? AppTheme.primary : AppTheme.mutedText)
                    Text(dayNumber(for: day))
                        .font(.caption)
                        .foregroundStyle(isToday ? AppTheme.primaryText : AppTheme.secondaryText)
                        .frame(width: 26, height: 26)
                        .background(
                            Circle()
                                .fill(isToday ? AppTheme.primary.opacity(0.18) : Color.clear)
                        )
                    if isToday {
                        Circle()
                            .fill(AppTheme.primary)
                            .frame(width: 4, height: 4)
                    } else {
                        Circle()
                            .fill(Color.clear)
                            .frame(width: 4, height: 4)
                    }
                }
                .frame(maxWidth: .infinity)
            }
        }
        .padding(.vertical, 8)
        .padding(.horizontal, 12)
        .background(AppTheme.cardBackground)
        .overlay(RoundedRectangle(cornerRadius: AppTheme.radius).stroke(AppTheme.border, lineWidth: 1))
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.radius))
    }

    // MARK: - 当天汇总卡片（以今天为主）

    private var daySummaryCard: some View {
        let today = Date()
        let startOfToday = Calendar.current.startOfDay(for: today)
        let sessions = sessions(for: startOfToday)
        let totalMinutes = sessions.reduce(0) { $0 + Int($1.end.timeIntervalSince($1.start) / 60) }
        let (h, m) = (totalMinutes / 60, totalMinutes % 60)
        let summary = summaryText(for: sessions)

        return VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("\(dayTitleLabel(for: startOfToday)) · \(h)h \(m)min 专注")
                    .font(.subheadline.bold())
                    .foregroundStyle(AppTheme.primaryText)
                Spacer()
            }
            Text("小结：\(summary)")
                .font(.caption)
                .foregroundStyle(AppTheme.secondaryText)
        }
        .padding()
        .background(AppTheme.cardBackground)
        .overlay(RoundedRectangle(cornerRadius: AppTheme.radius).stroke(AppTheme.border, lineWidth: 1))
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.radius))
    }

    // MARK: - 时间线主体

    private var timelineList: some View {
        let days = weekDays(for: currentWeekStart).reversed()

        return VStack(alignment: .leading, spacing: 16) {
            ForEach(days, id: \.self) { day in
                let sessions = sessions(for: day)
                if !sessions.isEmpty {
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(dayTitleLabel(for: day))
                                    .font(.subheadline.bold())
                                    .foregroundStyle(AppTheme.primaryText)
                                Text(weekdayLabel(for: day))
                                    .font(.caption2)
                                    .foregroundStyle(AppTheme.mutedText)
                            }
                            Spacer()
                        }

                        VStack(alignment: .leading, spacing: 16) {
                            ForEach(Array(sessions.enumerated()), id: \.element.id) { index, session in
                                HStack(alignment: .top, spacing: 12) {
                                    ZStack {
                                        Rectangle()
                                            .fill(AppTheme.border)
                                            .frame(width: 1)
                                            .padding(.vertical, 4)
                                        Circle()
                                            .fill(session.success ? AppTheme.primary : AppTheme.border)
                                            .frame(width: 8, height: 8)
                                    }
                                    .frame(width: 16)

                                    VStack(alignment: .leading, spacing: 4) {
                                        HStack(spacing: 8) {
                                            Text("\(timeString(session.start)) ~ \(timeString(session.end))")
                                                .font(.caption)
                                                .foregroundStyle(AppTheme.secondaryText)
                                            let duration = Int(session.end.timeIntervalSince(session.start) / 60)
                                            Text("\(duration)m")
                                                .font(.caption2)
                                                .foregroundStyle(AppTheme.mutedText)
                                        }
                                        VStack(alignment: .leading, spacing: 4) {
                                            // 标题：以用户选择的标签为主（黑色），没有标签时回退到真实行动/任务标题
                                            let tagTitle = (session.tags ?? []).joined(separator: " · ")
                                            Text(tagTitle.isEmpty ? (session.realActionNote ?? session.taskTitle ?? "专注任务")
                                                                   : tagTitle)
                                                .font(.caption)
                                                .foregroundStyle(AppTheme.primaryText)

                                            // 剧情任务名称：灰色小字
                                            if let storyTitle = session.taskTitle {
                                                Text(storyTitle)
                                                    .font(.caption2)
                                                    .foregroundStyle(AppTheme.mutedText)
                                            }

                                            // 可选备注：使用真实行动备注，避免与任务标题重复
                                            if let note = session.realActionNote,
                                               !note.isEmpty,
                                               note != session.taskTitle {
                                                Text(note)
                                                    .font(.caption2)
                                                    .foregroundStyle(AppTheme.mutedText)
                                            }

                                            if !session.success {
                                                Text("本次未完成")
                                                    .font(.caption2)
                                                    .foregroundStyle(AppTheme.mutedText)
                                            }
                                        }
                                        .padding(10)
                                        .background(AppTheme.cardBackground)
                                        .overlay(RoundedRectangle(cornerRadius: AppTheme.radius).stroke(AppTheme.border, lineWidth: 1))
                                        .clipShape(RoundedRectangle(cornerRadius: AppTheme.radius))
                                    }
                                }

                                if index < sessions.count - 1 {
                                    let next = sessions[index + 1]
                                    let gap = Int(next.start.timeIntervalSince(session.end) / 60)
                                    if gap > 5 {
                                        Text("间隔 \(gap)m")
                                            .font(.caption2)
                                            .foregroundStyle(AppTheme.mutedText)
                                            .padding(.leading, 28)
                                    }
                                }
                            }
                        }
                    }
                    .padding()
                    .background(AppTheme.secondaryBackground.opacity(0.5))
                    .clipShape(RoundedRectangle(cornerRadius: AppTheme.radius))
                }
            }
        }
    }

    // MARK: - 辅助方法

    private func sessions(for day: Date) -> [FocusSessionRecord] {
        let fmt = DateFormatter()
        fmt.dateFormat = "yyyy-MM-dd"
        let dayStr = fmt.string(from: day)
        return (userProfileStore.profile.focusSessions[dayStr] ?? []).sorted { $0.start < $1.start }
    }

    private func timeString(_ date: Date) -> String {
        let f = DateFormatter()
        f.dateFormat = "HH:mm"
        return f.string(from: date)
    }

    private func weekdayLabel(for date: Date) -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "zh_CN")
        f.dateFormat = "EEEE"
        return f.string(from: date)
    }

    private func weekdayShortLabel(for date: Date) -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "zh_CN")
        f.dateFormat = "EE"
        return f.string(from: date)
    }

    private func dayNumber(for date: Date) -> String {
        let f = DateFormatter()
        f.dateFormat = "d"
        return f.string(from: date)
    }

    private func dayTitleLabel(for date: Date) -> String {
        let f = DateFormatter()
        f.dateFormat = "M月d日"
        let weekday = weekdayLabel(for: date)
        return "\(f.string(from: date)) \(weekday)"
    }

    private func summaryText(for sessions: [FocusSessionRecord]) -> String {
        guard !sessions.isEmpty else { return "今天还没有开始专注，可以先定一个小目标～" }
        let taskCount = sessions.filter { $0.success }.count
        var tagCounter: [String: Int] = [:]
        for s in sessions {
            for tag in s.tags ?? [] {
                tagCounter[tag, default: 0] += 1
            }
        }
        let sortedTags = tagCounter.sorted { $0.value > $1.value }.map { $0.key }
        if let first = sortedTags.first {
            return "完成 \(taskCount) 次专注，主要集中在 \(first)"
        } else {
            return "完成 \(taskCount) 次专注，任务类型比较分散"
        }
    }

    private func weekDays(for weekStart: Date) -> [Date] {
        let cal = Calendar.current
        return (0..<7).compactMap { cal.date(byAdding: .day, value: $0, to: weekStart) }
    }

    private static func mondayFor(_ date: Date) -> Date {
        let cal = Calendar.current
        let weekday = cal.component(.weekday, from: date)
        // 在中国地区，周一视为一周开始
        let distanceToMonday = (weekday + 5) % 7
        return cal.date(byAdding: .day, value: -distanceToMonday, to: cal.startOfDay(for: date)) ?? date
    }
}

#Preview {
    NavigationStack {
        LearningTimelineView()
            .environment(\.userProfileStore, UserProfileStore(authManager: AuthManager()))
    }
}
