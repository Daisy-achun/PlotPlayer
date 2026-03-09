//
//  MonthCalendarPreview.swift
//  PlotPlayer
//
//  首页用的月历简约预览（当前月份）
//

import SwiftUI

struct MonthCalendarPreview: View {
    @Environment(\.userProfileStore) private var userProfileStore

    private let calendar = Calendar.current
    private let baseDate: Date = Date()

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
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
                                cell(for: d)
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

    private func cell(for date: Date) -> some View {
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

