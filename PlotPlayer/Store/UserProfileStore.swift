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

    static var empty: UserProfileData {
        UserProfileData(
            totalFocusMinutes: 0,
            experience: 0,
            streakDays: 0,
            lastActiveDate: nil,
            dailyFocusMinutes: [:],
            tasksCompletedToday: 0,
            tasksCompletedDate: nil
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
