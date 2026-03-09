//
//  UserProfileStore.swift
//  PlotPlayer
//
//  按用户隔离：专注时长、经验、等级、连续天数等实时数据
//

import Foundation
import SwiftUI

/// 单次专注记录：用于学习时间线展示具体「几点到几点在做什么」
struct FocusSessionRecord: Identifiable, Codable, Equatable {
    var id: String
    var start: Date
    var end: Date
    var taskTitle: String?
    var success: Bool
    var realActionNote: String?
    var tags: [String]?
}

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
    var focusCoins: Int // 专注币（专注任务获得，用于愿望清单商店兑换）
    var focusSuccessCount: Int // 专注成功次数
    var focusFailureCount: Int // 专注失败次数
    /// 每日专注会话记录：dateString -> [FocusSessionRecord]
    var focusSessions: [String: [FocusSessionRecord]]
    /// 已解锁的成就 id 列表（只存已获得的）
    var unlockedAchievementIds: [String]

    enum CodingKeys: String, CodingKey {
        case totalFocusMinutes, experience, streakDays, lastActiveDate, dailyFocusMinutes
        case tasksCompletedToday, tasksCompletedDate, totalTasksCompleted, dailyTasksCompleted, focusCoins
        case focusSuccessCount, focusFailureCount, focusSessions, unlockedAchievementIds
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        totalFocusMinutes = try c.decode(Int.self, forKey: .totalFocusMinutes)
        experience = try c.decode(Int.self, forKey: .experience)
        streakDays = try c.decode(Int.self, forKey: .streakDays)
        lastActiveDate = try c.decodeIfPresent(String.self, forKey: .lastActiveDate)
        dailyFocusMinutes = try c.decode([String: Int].self, forKey: .dailyFocusMinutes)
        tasksCompletedToday = try c.decode(Int.self, forKey: .tasksCompletedToday)
        tasksCompletedDate = try c.decodeIfPresent(String.self, forKey: .tasksCompletedDate)
        totalTasksCompleted = try c.decode(Int.self, forKey: .totalTasksCompleted)
        dailyTasksCompleted = try c.decode([String: Int].self, forKey: .dailyTasksCompleted)
        focusCoins = try c.decodeIfPresent(Int.self, forKey: .focusCoins) ?? 0
        focusSuccessCount = try c.decodeIfPresent(Int.self, forKey: .focusSuccessCount) ?? 0
        focusFailureCount = try c.decodeIfPresent(Int.self, forKey: .focusFailureCount) ?? 0
        focusSessions = try c.decodeIfPresent([String: [FocusSessionRecord]].self, forKey: .focusSessions) ?? [:]
        unlockedAchievementIds = try c.decodeIfPresent([String].self, forKey: .unlockedAchievementIds) ?? []
    }

    init(
        totalFocusMinutes: Int,
        experience: Int,
        streakDays: Int,
        lastActiveDate: String?,
        dailyFocusMinutes: [String: Int],
        tasksCompletedToday: Int,
        tasksCompletedDate: String?,
        totalTasksCompleted: Int,
        dailyTasksCompleted: [String: Int],
        focusCoins: Int,
        focusSuccessCount: Int,
        focusFailureCount: Int,
        focusSessions: [String: [FocusSessionRecord]],
        unlockedAchievementIds: [String]
    ) {
        self.totalFocusMinutes = totalFocusMinutes
        self.experience = experience
        self.streakDays = streakDays
        self.lastActiveDate = lastActiveDate
        self.dailyFocusMinutes = dailyFocusMinutes
        self.tasksCompletedToday = tasksCompletedToday
        self.tasksCompletedDate = tasksCompletedDate
        self.totalTasksCompleted = totalTasksCompleted
        self.dailyTasksCompleted = dailyTasksCompleted
        self.focusCoins = focusCoins
        self.focusSuccessCount = focusSuccessCount
        self.focusFailureCount = focusFailureCount
        self.focusSessions = focusSessions
        self.unlockedAchievementIds = unlockedAchievementIds
    }

    func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(totalFocusMinutes, forKey: .totalFocusMinutes)
        try c.encode(experience, forKey: .experience)
        try c.encode(streakDays, forKey: .streakDays)
        try c.encodeIfPresent(lastActiveDate, forKey: .lastActiveDate)
        try c.encode(dailyFocusMinutes, forKey: .dailyFocusMinutes)
        try c.encode(tasksCompletedToday, forKey: .tasksCompletedToday)
        try c.encodeIfPresent(tasksCompletedDate, forKey: .tasksCompletedDate)
        try c.encode(totalTasksCompleted, forKey: .totalTasksCompleted)
        try c.encode(dailyTasksCompleted, forKey: .dailyTasksCompleted)
        try c.encode(focusCoins, forKey: .focusCoins)
        try c.encode(focusSuccessCount, forKey: .focusSuccessCount)
        try c.encode(focusFailureCount, forKey: .focusFailureCount)
        try c.encode(focusSessions, forKey: .focusSessions)
        try c.encode(unlockedAchievementIds, forKey: .unlockedAchievementIds)
    }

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
            dailyTasksCompleted: [:],
            focusCoins: 0,
            focusSuccessCount: 0,
            focusFailureCount: 0,
            focusSessions: [:],
            unlockedAchievementIds: []
        )
    }
}

@Observable
final class UserProfileStore {
    private let authManager: AuthManager
    private let baseKey = "user_profile_v1"
    private(set) var profile: UserProfileData = .empty
    /// 等级经验阈值（累计经验）：索引0对应Lv1起点，最后一个为Lv10起点
    private static let levelThresholds: [Int] = [
        0,      // Lv1
        500,    // Lv2
        2000,   // Lv3
        3000,   // Lv4
        5000,   // Lv5
        10000,  // Lv6
        20000,  // Lv7
        35000,  // Lv8
        45000,  // Lv9
        60000   // Lv10（满级）
    ]
    static let maxLevel: Int = 10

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

    /// 记录一次专注结束：分钟数、是否成功、获得经验与时间线
    func recordFocusSession(
        minutes: Int,
        success: Bool,
        rewardXP: Int,
        taskTitle: String?,
        realActionNote: String?,
        tags: [String]
    ) {
        guard authManager.currentUserId != nil else { return }
        var p = profile
        let today = Self.todayString()

        p.totalFocusMinutes += minutes
        if !p.dailyFocusMinutes.isEmpty {
            var filtered: [String: Int] = [:]
            var filteredSessions: [String: [FocusSessionRecord]] = [:]
            let calendar = Calendar.current
            let cutoff = calendar.date(byAdding: .day, value: -30, to: Date()) ?? Date()
            let cutoffFmt = DateFormatter()
            cutoffFmt.dateFormat = "yyyy-MM-dd"
            let cutoffStr = cutoffFmt.string(from: cutoff)
            for (k, v) in p.dailyFocusMinutes where k >= cutoffStr {
                filtered[k] = v
                filteredSessions[k] = p.focusSessions[k]
            }
            p.dailyFocusMinutes = filtered
            p.focusSessions = filteredSessions
        }
        p.dailyFocusMinutes[today] = (p.dailyFocusMinutes[today] ?? 0) + minutes

        // 记录本次专注会话时间线（简单按结束时间回推）
        let endTime = Date()
        let startTime = endTime.addingTimeInterval(TimeInterval(-max(1, minutes) * 60))
        var sessionsForToday = p.focusSessions[today] ?? []
        sessionsForToday.append(FocusSessionRecord(
            id: UUID().uuidString,
            start: startTime,
            end: endTime,
            taskTitle: taskTitle,
            success: success,
            realActionNote: realActionNote,
            tags: tags.isEmpty ? nil : tags
        ))
        // 按开始时间排序，方便展示
        sessionsForToday.sort { $0.start < $1.start }
        p.focusSessions[today] = sessionsForToday

        if success {
            p.experience += rewardXP
            p.focusCoins += max(1, minutes / 15) // 每 15 分钟至少 1 专注币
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
            p.focusSuccessCount += 1
        } else {
            p.focusFailureCount += 1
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

        // 检查是否有新成就解锁
        let (updatedProfile, _) = Self.checkAndUnlockAchievements(
            current: p,
            streakDays: p.streakDays,
            totalTasksCompleted: p.totalTasksCompleted,
            totalFocusMinutes: p.totalFocusMinutes,
            level: Self.levelFor(exp: p.experience)
        )
        profile = updatedProfile
        save(updatedProfile)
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
        Self.levelFor(exp: profile.experience)
    }

    /// 当前已解锁的成就列表（只返回 isUnlocked=true 的成就）
    var unlockedAchievements: [Achievement] {
        let ids = Set(profile.unlockedAchievementIds)
        return AchievementKind.allCases.compactMap { kind in
            // 下列成就不在前端展示：level_2（进阶学徒）、focus_30（专注半小时）、tasks_20（二十连击）
            if kind.rawValue == "level_2" || kind.rawValue == "focus_30" || kind.rawValue == "tasks_20" {
                return nil
            }
            guard ids.contains(kind.rawValue) else { return nil }
            let a = kind.toAchievement(
                streakDays: profile.streakDays,
                totalTasksCompleted: profile.totalTasksCompleted,
                totalFocusMinutes: profile.totalFocusMinutes,
                level: level,
                earlyBirdUnlocked: false
            )
            return a
        }
    }

    /// 给定等级对应的累计经验阈值（下限）
    func expThreshold(for level: Int) -> Int {
        let clamped = max(1, min(level, Self.levelThresholds.count))
        return Self.levelThresholds[clamped - 1]
    }

    /// 根据经验计算等级（工具方法，供内部计算与成就系统复用）
    private static func levelFor(exp: Int) -> Int {
        var lvl = 1
        for (index, threshold) in levelThresholds.enumerated() {
            if exp >= threshold {
                lvl = index + 1
            } else {
                break
            }
        }
        return min(lvl, maxLevel)
    }

    /// 基于当前数据检查成就解锁情况，返回更新后的 profile 以及本次新解锁的成就列表
    private static func checkAndUnlockAchievements(
        current: UserProfileData,
        streakDays: Int,
        totalTasksCompleted: Int,
        totalFocusMinutes: Int,
        level: Int
    ) -> (UserProfileData, [Achievement]) {
        let already = Set(current.unlockedAchievementIds)
        // 先收集所有符合条件但尚未解锁的成就
        let candidates: [Achievement] = AchievementKind.allCases.compactMap { kind in
            // 不再解锁 level_2（进阶学徒）、focus_30（专注半小时）、tasks_20（二十连击）
            if kind.rawValue == "level_2" || kind.rawValue == "focus_30" || kind.rawValue == "tasks_20" {
                return nil
            }
            let a = kind.toAchievement(
                streakDays: streakDays,
                totalTasksCompleted: totalTasksCompleted,
                totalFocusMinutes: totalFocusMinutes,
                level: level,
                earlyBirdUnlocked: false
            )
            guard a.isUnlocked, !already.contains(a.id) else { return nil }
            return a
        }
        // 单次专注最多解锁 3 个成就，避免一下子获得太多
        let maxPerSession = 3
        let newlyUnlocked = Array(candidates.prefix(maxPerSession))
        let updatedIds = current.unlockedAchievementIds + newlyUnlocked.map { $0.id }

        var updatedProfile = current
        updatedProfile.unlockedAchievementIds = updatedIds
        return (updatedProfile, newlyUnlocked)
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

    /// 专注币余额（用于愿望清单商店兑换）
    var focusCoins: Int {
        profile.focusCoins
    }

    /// 累计专注成功次数
    var focusSuccessCount: Int {
        profile.focusSuccessCount
    }

    /// 累计专注失败次数
    var focusFailureCount: Int {
        profile.focusFailureCount
    }

    /// 日均专注时长（分钟），按有专注记录的天数计算
    var averageDailyFocusMinutes: Int {
        let activeDays = profile.dailyFocusMinutes.values.filter { $0 > 0 }.count
        guard activeDays > 0 else { return 0 }
        return profile.totalFocusMinutes / activeDays
    }

    /// 扣除专注币（兑换愿望清单时调用），余额不足返回 false
    func spendCoins(_ amount: Int) -> Bool {
        guard amount > 0, profile.focusCoins >= amount else { return false }
        var p = profile
        p.focusCoins -= amount
        profile = p
        save(p)
        return true
    }

    /// 本周（近7天）完成任务数
    var weeklyTasksCompletedCount: Int {
        let calendar = Calendar.current
        let dayFmt = DateFormatter()
        dayFmt.dateFormat = "yyyy-MM-dd"
        return (0..<7).reduce(0) { sum, i in
            let d = calendar.date(byAdding: .day, value: -6 + i, to: Date()) ?? Date()
            let dayStr = dayFmt.string(from: d)
            return sum + (profile.dailyTasksCompleted[dayStr] ?? 0)
        }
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

    /// 学习时间线：近 30 天按日期倒序，每日专注分钟 + 完成任务数
    var learningTimelineData: [(dateLabel: String, date: Date, focusMinutes: Int, tasksCompleted: Int)] {
        let calendar = Calendar.current
        let fmt = DateFormatter()
        fmt.dateFormat = "M月d日"
        let dayFmt = DateFormatter()
        dayFmt.dateFormat = "yyyy-MM-dd"
        return (0..<30).map { i in
            let d = calendar.date(byAdding: .day, value: -29 + i, to: Date()) ?? Date()
            let dayStr = dayFmt.string(from: d)
            let mins = profile.dailyFocusMinutes[dayStr] ?? 0
            let count = profile.dailyTasksCompleted[dayStr] ?? 0
            return (fmt.string(from: d), d, mins, count)
        }.reversed()
    }

    /// 热力图用：近 N 天每日专注分钟（从旧到新，便于按周排成行）
    var dailyFocusMinutesOrdered: [(String, Int)] {
        let calendar = Calendar.current
        let fmt = DateFormatter()
        fmt.dateFormat = "yyyy-MM-dd"
        return (0..<35).map { i in
            let d = calendar.date(byAdding: .day, value: -34 + i, to: Date()) ?? Date()
            let dayStr = fmt.string(from: d)
            return (dayStr, profile.dailyFocusMinutes[dayStr] ?? 0)
        }
    }

    /// 学习时间线（按天）：近 30 天每天的专注会话详情
    var learningTimelineSessionsByDay: [(dateLabel: String, date: Date, sessions: [FocusSessionRecord])] {
        let calendar = Calendar.current
        let fmt = DateFormatter()
        fmt.dateFormat = "M月d日"
        let dayFmt = DateFormatter()
        dayFmt.dateFormat = "yyyy-MM-dd"
        return (0..<30).map { i in
            let d = calendar.date(byAdding: .day, value: -29 + i, to: Date()) ?? Date()
            let dayStr = dayFmt.string(from: d)
            let label = fmt.string(from: d)
            let sessions = (profile.focusSessions[dayStr] ?? []).sorted { $0.start < $1.start }
            return (label, d, sessions)
        }.reversed()
    }

    /// 指定日期的任务完成数
    func tasksCompleted(on date: Date) -> Int {
        let fmt = DateFormatter()
        fmt.dateFormat = "yyyy-MM-dd"
        let dateStr = fmt.string(from: date)
        return profile.dailyTasksCompleted[dateStr] ?? 0
    }

    /// 指定日期的专注分钟数
    func focusMinutes(on date: Date) -> Int {
        let fmt = DateFormatter()
        fmt.dateFormat = "yyyy-MM-dd"
        let dateStr = fmt.string(from: date)
        return profile.dailyFocusMinutes[dateStr] ?? 0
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
