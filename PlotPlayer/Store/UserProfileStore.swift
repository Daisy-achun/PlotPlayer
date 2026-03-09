//
//  UserProfileStore.swift
//  PlotPlayer
//
//  按用户隔离：专注时长、经验、等级、连续天数等实时数据
//

import Foundation
import SwiftUI

struct UserProfileData: Codable {
    var totalFocusMinutes: Int
    var experience: Int
    var streakDays: Int
    var lastActiveDate: String? // yyyy-MM-dd
    var dailyFocusMinutes: [String: Int] // dateString -> minutes，近 30 天
    var tasksCompletedToday: Int
    var tasksCompletedDate: String? // 重置用
    var totalTasksCompleted: Int // 总任务完成数（所有觉醒天数）
    var dailyTasksCompleted: [String: Int] // dateString -> count，历史任务完成记录

    static var empty: UserProfileData {
        UserProfileData(
            totalFocusMinutes: 0,
            experience: 0,
            streakDays: 0,
            lastActiveDate: nil,
            dailyFocusMinutes: [:],
            tasksCompletedToday: 0,
            tasksCompletedDate: nil,
            totalTasksCompleted: 0,
            dailyTasksCompleted: [:]
        )
    }
}

@Observable
final class UserProfileStore {
    private let authManager: AuthManager
    private let baseKey = "user_profile_v1"
    private(set) var profile: UserProfileData = .empty

    init(authManager: AuthManager) {
        self.authManager = authManager
        reload()
    }

    private func storageKey() -> String? {
        guard let uid = authManager.currentUserId else { return nil }
        return "\(baseKey)_\(uid)"
    }

    /// 从 UserDefaults 重新加载（切换用户时调用）
    func reload() {
        guard let key = storageKey(),
              let data = UserDefaults.standard.data(forKey: key),
              let decoded = try? JSONDecoder().decode(UserProfileData.self, from: data) else {
            profile = .empty
            return
        }
        profile = decoded
    }

    private func save(_ p: UserProfileData) {
        guard let key = storageKey() else { return }
        if let data = try? JSONEncoder().encode(p) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }

    /// 今日日期字符串
    private static func todayString() -> String {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        return f.string(from: Date())
    }

    /// 记录一次专注结束：分钟数、是否成功、获得经验
    func recordFocusSession(minutes: Int, success: Bool, rewardXP: Int) {
        guard authManager.currentUserId != nil else { return }
        var p = profile
        let today = Self.todayString()

        p.totalFocusMinutes += minutes
        if !p.dailyFocusMinutes.isEmpty {
            var filtered: [String: Int] = [:]
            let calendar = Calendar.current
            let cutoff = calendar.date(byAdding: .day, value: -30, to: Date()) ?? Date()
            let cutoffFmt = DateFormatter()
            cutoffFmt.dateFormat = "yyyy-MM-dd"
            let cutoffStr = cutoffFmt.string(from: cutoff)
            for (k, v) in p.dailyFocusMinutes where k >= cutoffStr {
                filtered[k] = v
            }
            p.dailyFocusMinutes = filtered
        }
        p.dailyFocusMinutes[today] = (p.dailyFocusMinutes[today] ?? 0) + minutes

        if success {
            p.experience += rewardXP
            if p.tasksCompletedDate != today {
                p.tasksCompletedToday = 1
                p.tasksCompletedDate = today
            } else {
                p.tasksCompletedToday += 1
            }
            // 更新总任务完成数
            p.totalTasksCompleted += 1
            // 更新每日任务完成记录
            p.dailyTasksCompleted[today] = (p.dailyTasksCompleted[today] ?? 0) + 1
        }

        if let last = p.lastActiveDate {
            let calendar = Calendar.current
            let fmt = DateFormatter()
            fmt.dateFormat = "yyyy-MM-dd"
            guard fmt.date(from: last) != nil else {
                p.streakDays = 1
                p.lastActiveDate = today
                save(p)
                return
            }
            let yesterday = calendar.date(byAdding: .day, value: -1, to: Date()) ?? Date()
            let yesterdayStr = fmt.string(from: yesterday)
            if last == yesterdayStr {
                p.streakDays += 1
            } else if last != today {
                p.streakDays = 1
            }
        } else {
            p.streakDays = 1
        }
        p.lastActiveDate = today
        profile = p
        save(p)
    }

    // MARK: - 展示用

    var todayFocusMinutes: Int {
        profile.dailyFocusMinutes[Self.todayString()] ?? 0
    }

    var totalFocusMinutes: Int {
        profile.totalFocusMinutes
    }

    var experience: Int {
        profile.experience
    }

    var level: Int {
        max(1, 1 + profile.experience / 100)
    }

    var streakDays: Int {
        profile.streakDays
    }

    var weeklyFocusData: [(String, Int)] {
        let calendar = Calendar.current
        let fmt = DateFormatter()
        fmt.dateFormat = "M/d"
        let dayFmt = DateFormatter()
        dayFmt.dateFormat = "yyyy-MM-dd"
        return (0..<7).map { i in
            let d = calendar.date(byAdding: .day, value: -6 + i, to: Date()) ?? Date()
            let dayStr = dayFmt.string(from: d)
            let mins = profile.dailyFocusMinutes[dayStr] ?? 0
            return (fmt.string(from: d), mins)
        }
    }

    var tasksCompletedTodayCount: Int {
        guard profile.tasksCompletedDate == Self.todayString() else { return 0 }
        return profile.tasksCompletedToday
    }

    var totalTasksCompletedCount: Int {
        profile.totalTasksCompleted
    }

    /// 历史任务完成记录（近30天）
    var dailyTasksCompletedData: [(String, Int)] {
        let calendar = Calendar.current
        let fmt = DateFormatter()
        fmt.dateFormat = "M/d"
        let dayFmt = DateFormatter()
        dayFmt.dateFormat = "yyyy-MM-dd"
        return (0..<30).reversed().map { i in
            let d = calendar.date(byAdding: .day, value: -i, to: Date()) ?? Date()
            let dayStr = dayFmt.string(from: d)
            let count = profile.dailyTasksCompleted[dayStr] ?? 0
            return (fmt.string(from: d), count)
        }
    }

    /// 指定日期的任务完成数
    func tasksCompleted(on date: Date) -> Int {
        let fmt = DateFormatter()
        fmt.dateFormat = "yyyy-MM-dd"
        let dateStr = fmt.string(from: date)
        return profile.dailyTasksCompleted[dateStr] ?? 0
    }

    /// 专注质量数据（基于任务完成率计算）
    var focusQualityData: [FocusQualityPoint] {
        let calendar = Calendar.current
        return (0..<7).map { i in
            let d = calendar.date(byAdding: .day, value: -6 + i, to: Date()) ?? Date()
            let formatter = DateFormatter()
            formatter.dateFormat = "M/d"

            let dayFmt = DateFormatter()
            dayFmt.dateFormat = "yyyy-MM-dd"
            let dayStr = dayFmt.string(from: d)

            // 基于任务完成率计算质量分数：完成1个任务=10分，最高100分
            let tasksCompleted = profile.dailyTasksCompleted[dayStr] ?? 0
            let quality = min(100.0, Double(tasksCompleted) * 20.0) // 每个任务20分，最多100分

            return FocusQualityPoint(date: formatter.string(from: d), quality: quality)
        }
    }

    var title: String? {
        let lvl = level
        if lvl >= 3 { return "觉醒者" }
        if lvl >= 2 { return "修行者" }
        return nil
    }

    /// 清除指定用户的数据（删除账号时调用）
    static func clear(userId: String) {
        UserDefaults.standard.removeObject(forKey: "user_profile_v1_\(userId)")
    }
}
