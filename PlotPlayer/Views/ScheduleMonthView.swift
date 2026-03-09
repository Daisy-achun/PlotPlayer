//
//  ScheduleMonthView.swift
//  PlotPlayer
//
//  月视图：按月展示专注与任务完成的日历
//

import SwiftUI

struct ScheduleMonthView: View {
    @Environment(\.userProfileStore) private var userProfileStore
    @State private var baseDate: Date = Date()

    private let calendar = Calendar.current

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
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
                        if idx >= padStart, idx - padStart < daysInMonth {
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
        .padding()
        .navigationTitle("月视图")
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
                Text(monthLabel)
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

    private func moveBaseDate(by delta: Int) {
        baseDate = calendar.date(byAdding: .month, value: delta, to: baseDate) ?? baseDate
    }

    private var monthStart: Date {
        calendar.date(from: calendar.dateComponents([.year, .month], from: baseDate)) ?? baseDate
    }

    private var daysInMonth: Int {
        calendar.range(of: .day, in: .month, for: monthStart)?.count ?? 0
    }

    private var firstWeekday: Int {
        calendar.component(.weekday, from: monthStart)
    }

    private var padStart: Int {
        firstWeekday - 1
    }

    private var totalCells: Int {
        padStart + daysInMonth
    }

    private var rows: Int {
        (totalCells + 6) / 7
    }

    private var monthLabel: String {
        let f = DateFormatter()
        f.dateFormat = "yyyy年M月"
        return f.string(from: baseDate)
    }

    private func monthDayCell(date: Date) -> some View {
        let mins = userProfileStore.focusMinutes(on: date)
        let day = calendar.component(.day, from: date)
        let isToday = calendar.isDateInToday(date)
        let hasData = mins > 0

        let (bg, fg, detailFg): (Color, Color, Color) = {
            if isToday && hasData {
                return (Color.red, AppTheme.accentInverse, AppTheme.accentInverse.opacity(0.9))
            } else if hasData {
                return (Color.black, Color.white, Color.white.opacity(0.9))
            } else {
                return (AppTheme.secondaryBackground, AppTheme.mutedText, AppTheme.mutedText)
            }
        }()

        let h = mins / 60
        let m = mins % 60
        let detailText: String = {
            if mins == 0 { return "--" }
            if h == 0 { return "\(m)m" }
            return "\(h)h\(String(format: "%02d", m))m"
        }()

        return VStack(spacing: 2) {
            Text(String(format: "%02d", day))
                .font(.caption2.bold())
                .foregroundStyle(fg)
            Text(detailText)
                .font(.caption2)
                .foregroundStyle(detailFg)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 6)
        .background(bg)
        .clipShape(RoundedRectangle(cornerRadius: 6))
    }
}

