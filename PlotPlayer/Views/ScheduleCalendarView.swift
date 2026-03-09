//
//  ScheduleCalendarView.swift
//  PlotPlayer
//
//  日程增强：周视图 / 月视图，展示每日专注与任务完成
//

import SwiftUI

enum ScheduleCalendarMode: String, CaseIterable {
    case week = "周"
    case month = "月"
}

struct ScheduleCalendarView: View {
    @Environment(\.userProfileStore) private var userProfileStore
    @State private var mode: ScheduleCalendarMode = .week
    @State private var baseDate: Date = Date()

    private let calendar = Calendar.current
    private var dateFmt: DateFormatter {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        return f
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Picker("", selection: $mode) {
                ForEach(ScheduleCalendarMode.allCases, id: \.self) { Text($0.rawValue).tag($0) }
            }
            .pickerStyle(.segmented)

            if mode == .week {
                weekView
            } else {
                monthView
            }
        }
        .padding()
        .navigationTitle("日程")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button {
                    moveBaseDate(by: -1)
                } label: {
                    Image(systemName: "chevron.left")
                }
            }
            ToolbarItem(placement: .principal) {
                Text(monthYearLabel)
                    .font(.headline)
            }
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    moveBaseDate(by: 1)
                } label: {
                    Image(systemName: "chevron.right")
                }
            }
        }
    }

    private var monthYearLabel: String {
        let f = DateFormatter()
        f.dateFormat = "yyyy年M月"
        return f.string(from: baseDate)
    }

    private func moveBaseDate(by delta: Int) {
        if mode == .week {
            baseDate = calendar.date(byAdding: .weekOfYear, value: delta, to: baseDate) ?? baseDate
        } else {
            baseDate = calendar.date(byAdding: .month, value: delta, to: baseDate) ?? baseDate
        }
    }

    private var weekView: some View {
        let days = (0..<7).compactMap { calendar.date(byAdding: .day, value: $0, to: weekStart) }
        return VStack(alignment: .leading, spacing: 12) {
            Text(weekRangeLabel)
                .font(.subheadline)
                .foregroundStyle(AppTheme.mutedText)
            ForEach(days, id: \.self) { day in
                dayRow(day)
            }
        }
    }

    private var weekStart: Date {
        let comps = calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: baseDate)
        return calendar.date(from: comps) ?? baseDate
    }

    private var weekRangeLabel: String {
        let start = weekStart
        let end = calendar.date(byAdding: .day, value: 6, to: start) ?? start
        let f = DateFormatter()
        f.dateFormat = "M/d"
        return "\(f.string(from: start)) - \(f.string(from: end))"
    }

    private func dayRow(_ date: Date) -> some View {
        let mins = userProfileStore.focusMinutes(on: date)
        let tasks = userProfileStore.tasksCompleted(on: date)
        let f = DateFormatter()
        f.dateFormat = "M月d日"
        f.locale = Locale(identifier: "zh_CN")
        let weekday = calendar.component(.weekday, from: date)
        let wd = ["", "日", "一", "二", "三", "四", "五", "六"][weekday]
        return HStack(spacing: 12) {
            Text(f.string(from: date))
                .font(.subheadline.bold())
                .foregroundStyle(AppTheme.primaryText)
                .frame(width: 72, alignment: .leading)
            Text("周\(wd)")
                .font(.caption)
                .foregroundStyle(AppTheme.mutedText)
                .frame(width: 28, alignment: .leading)
            Spacer()
            Text("\(mins) 分钟")
                .font(.caption)
                .foregroundStyle(mins > 0 ? AppTheme.primary : AppTheme.mutedText)
            Text("\(tasks) 任务")
                .font(.caption)
                .foregroundStyle(tasks > 0 ? AppTheme.primary : AppTheme.mutedText)
        }
        .padding(.vertical, 8)
        .padding(.horizontal, 12)
        .background(AppTheme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.radius))
    }

    private var monthView: some View {
        let monthStart = calendar.date(from: calendar.dateComponents([.year, .month], from: baseDate)) ?? baseDate
        let range = calendar.range(of: .day, in: .month, for: monthStart) ?? 1..<1
        let firstWeekday = calendar.component(.weekday, from: monthStart)
        let padStart = firstWeekday - 1
        let total = padStart + range.count
        let rows = (total + 6) / 7

        return VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 0) {
                ForEach(["日", "一", "二", "三", "四", "五", "六"], id: \.self) { w in
                    Text(w)
                        .font(.caption2)
                        .foregroundStyle(AppTheme.mutedText)
                        .frame(maxWidth: .infinity)
                }
            }
            ForEach(0..<rows, id: \.self) { row in
                HStack(spacing: 4) {
                    ForEach(0..<7, id: \.self) { col in
                        let idx = row * 7 + col
                        if idx >= padStart, idx - padStart < range.count {
                            let day = idx - padStart + 1
                            if let d = calendar.date(byAdding: .day, value: day - 1, to: monthStart) {
                                monthDayCell(date: d)
                            } else {
                                Color.clear.frame(maxWidth: .infinity)
                            }
                        } else {
                            Color.clear.frame(maxWidth: .infinity)
                        }
                    }
                }
            }
        }
    }

    private func monthDayCell(date: Date) -> some View {
        let mins = userProfileStore.focusMinutes(on: date)
        let tasks = userProfileStore.tasksCompleted(on: date)
        let day = calendar.component(.day, from: date)
        let isToday = calendar.isDateInToday(date)
        return VStack(spacing: 2) {
            Text("\(day)")
                .font(.caption.bold())
                .foregroundStyle(isToday ? AppTheme.primary : AppTheme.primaryText)
            if mins > 0 || tasks > 0 {
                Text("\(mins)m")
                    .font(.caption2)
                    .foregroundStyle(AppTheme.mutedText)
                Text("\(tasks)✓")
                    .font(.caption2)
                    .foregroundStyle(AppTheme.mutedText)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 6)
        .background(isToday ? AppTheme.badgeMain : (mins > 0 || tasks > 0 ? AppTheme.secondaryBackground : Color.clear))
        .clipShape(RoundedRectangle(cornerRadius: 6))
    }
}

#Preview {
    NavigationStack {
        ScheduleCalendarView()
            .environment(\.userProfileStore, UserProfileStore(authManager: AuthManager()))
    }
}
