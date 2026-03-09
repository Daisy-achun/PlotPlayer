//
//  TaskHistoryView.swift
//  PlotPlayer
//
//  任务历史记录查看View
//

import SwiftUI

struct TaskHistoryView: View {
    @Environment(\.userProfileStore) private var userProfileStore
    @Environment(\.dismiss) private var dismiss

    @State private var selectedDate: Date = Date()

    var body: some View {
        NavigationStack {
            List {
                Section {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("选择日期查看任务完成情况")
                            .font(.caption)
                            .foregroundStyle(AppTheme.secondaryText)

                        DatePicker(
                            "选择日期",
                            selection: $selectedDate,
                            displayedComponents: .date
                        )
                        .datePickerStyle(.graphical)
                    }
                    .padding(.vertical, 8)
                }

                Section {
                    dailyTaskStatsCard(for: selectedDate)
                }

                Section {
                    Text("近30天任务完成记录")
                        .font(.headline)
                        .foregroundStyle(AppTheme.primaryText)

                    ForEach(userProfileStore.dailyTasksCompletedData.indices, id: \.self) { index in
                        let item = userProfileStore.dailyTasksCompletedData[index]
                        if item.1 > 0 {
                            HStack {
                                Text(item.0)
                                    .font(.subheadline)
                                    .foregroundStyle(AppTheme.secondaryText)
                                Spacer()
                                Text("\(item.1) 个任务")
                                    .font(.subheadline.bold())
                                    .foregroundStyle(item.1 > 0 ? AppTheme.primary : AppTheme.mutedText)
                            }
                            .padding(.vertical, 4)
                        }
                    }
                }
            }
            .listStyle(.insetGrouped)
            .scrollContentBackground(.hidden)
            .background(AppTheme.background)
            .navigationTitle("任务完成记录")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("完成") {
                        dismiss()
                    }
                    .foregroundStyle(AppTheme.primary)
                }
            }
        }
    }

    private func dailyTaskStatsCard(for date: Date) -> some View {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy年M月d日"
        let dateString = formatter.string(from: date)
        let weekdayFormatter = DateFormatter()
        weekdayFormatter.dateFormat = "EEEE"
        let weekday = weekdayFormatter.string(from: date)
        let cnWeekday = convertWeekdayToChinese(weekday)

        let tasksCompleted = userProfileStore.tasksCompleted(on: date)
        let focusMinutes = getFocusMinutes(for: date)

        return VStack(alignment: .leading, spacing: 16) {
            VStack(alignment: .leading, spacing: 4) {
                Text("\(dateString) (\(cnWeekday))")
                    .font(.headline)
                    .foregroundStyle(AppTheme.primaryText)
                Text(tasksCompleted > 0 ? "完成得不错！" : "这一天还没有完成任务记录")
                    .font(.caption)
                    .foregroundStyle(AppTheme.secondaryText)
            }

            HStack(spacing: 12) {
                VStack(spacing: 4) {
                    Text("\(tasksCompleted)")
                        .font(.title2.bold())
                        .foregroundStyle(tasksCompleted > 0 ? AppTheme.primary : AppTheme.mutedText)
                    Text("完成任务")
                        .font(.caption2)
                        .foregroundStyle(AppTheme.secondaryText)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 8)
                .background(AppTheme.secondaryBackground)
                .clipShape(RoundedRectangle(cornerRadius: 8))

                VStack(spacing: 4) {
                    Text("\(focusMinutes / 60 > 0 ? "\(focusMinutes / 60)h" : "")\(focusMinutes % 60)m")
                        .font(.title2.bold())
                        .foregroundStyle(focusMinutes > 0 ? AppTheme.primary : AppTheme.mutedText)
                    Text("专注时长")
                        .font(.caption2)
                        .foregroundStyle(AppTheme.secondaryText)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 8)
                .background(AppTheme.secondaryBackground)
                .clipShape(RoundedRectangle(cornerRadius: 8))
            }
        }
        .padding()
        .background(AppTheme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.radius))
    }

    private func getFocusMinutes(for date: Date) -> Int {
        let fmt = DateFormatter()
        fmt.dateFormat = "yyyy-MM-dd"
        let dateStr = fmt.string(from: date)
        return userProfileStore.profile.dailyFocusMinutes[dateStr] ?? 0
    }

    private func convertWeekdayToChinese(_ weekday: String) -> String {
        switch weekday {
        case "Monday": return "周一"
        case "Tuesday": return "周二"
        case "Wednesday": return "周三"
        case "Thursday": return "周四"
        case "Friday": return "周五"
        case "Saturday": return "周六"
        case "Sunday": return "周日"
        default: return weekday
        }
    }
}

#Preview {
    TaskHistoryView()
        .environment(\.userProfileStore, UserProfileStore(authManager: AuthManager()))
}
