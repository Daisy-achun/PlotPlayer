//
//  Achievement.swift
//  PlotPlayer
//
//  成就定义与解锁条件（基于 UserProfileStore / StoryStore）
//

import Foundation
import UIKit

struct Achievement: Identifiable {
    let id: String
    let emoji: String
    let title: String
    let conditionDescription: String
    /// 是否已解锁（由外部根据数据计算）
    var isUnlocked: Bool

    /// 对应勋章图片的资源名（如果有），例如 badge_focus_1h
    var imageName: String? {
        switch id {
        case "first_task": return "badge_tasks_first"
        case "tasks_5": return "badge_tasks_5"
        case "tasks_10": return "badge_tasks_10"
        case "tasks_20": return "badge_tasks_20"
        case "tasks_30": return "badge_tasks_30"
        case "tasks_50": return "badge_tasks_50"
        case "tasks_75": return "badge_tasks_75"
        case "tasks_100": return "badge_tasks_100"
        case "tasks_150": return "badge_tasks_150"
        case "tasks_200": return "badge_tasks_200"

        case "streak_3": return "badge_streak_3d"
        case "streak_7": return "badge_streak_7d"
        case "streak_14": return "badge_streak_14d"
        case "streak_21": return "badge_streak_21d"
        case "streak_30": return "badge_streak_30d"
        case "streak_45": return "badge_streak_45d"
        case "streak_60": return "badge_streak_60d"
        case "streak_90": return "badge_streak_90d"
        case "streak_120": return "badge_streak_120d"
        case "streak_180": return "badge_streak_180d"

        case "focus_30": return "badge_focus_30m"
        case "focus_60": return "badge_focus_1h"
        case "focus_120": return "badge_focus_2h"
        case "focus_180": return "badge_focus_3h"
        case "focus_240": return "badge_focus_4h"
        case "focus_300": return "badge_focus_5h"
        case "focus_480": return "badge_focus_8h"
        case "focus_600": return "badge_focus_10h"
        case "focus_900": return "badge_focus_15h"
        case "focus_1200": return "badge_focus_20h"
        case "focus_1500": return "badge_focus_25h"
        case "focus_1800": return "badge_focus_30h"
        case "focus_2100": return "badge_focus_35h"
        case "focus_2400": return "badge_focus_40h"
        case "focus_2700": return "badge_focus_45h"
        case "focus_3000": return "badge_focus_50h"
        case "focus_3600": return "badge_focus_60h"
        case "focus_4200": return "badge_focus_70h"
        case "focus_4800": return "badge_focus_80h"

        case "level_2": return "badge_level_2"
        case "level_3": return "badge_level_3"
        case "level_4": return "badge_level_4"
        case "level_5": return "badge_level_5"
        case "level_6": return "badge_level_6"
        case "level_7": return "badge_level_7"
        case "level_8": return "badge_level_8"
        case "level_9": return "badge_level_9"
        case "level_10": return "badge_level_10"

        case "early_bird": return "badge_special_early_bird"
        case "night_owl": return "badge_special_night_owl"
        case "marathon_day": return "badge_special_marathon"
        case "comeback": return "badge_special_comeback"
        case "ultra_focus": return "badge_special_ultra_focus"

        default:
            return nil
        }
    }

    /// 资源是否真实存在（用于避免图片名配置错误时什么都不显示）
    var hasImageAsset: Bool {
        guard let name = imageName else { return false }
        return UIImage(named: name) != nil
    }
}

enum AchievementKind: String, CaseIterable {
    // 任务数量相关
    case firstTask = "first_task"
    case tasks5 = "tasks_5"
    case tasks10 = "tasks_10"
    case tasks20 = "tasks_20"
    case tasks30 = "tasks_30"
    case tasks50 = "tasks_50"
    case tasks75 = "tasks_75"
    case tasks100 = "tasks_100"
    case tasks150 = "tasks_150"
    case tasks200 = "tasks_200"

    // 连续天数相关
    case streak3 = "streak_3"
    case streak7 = "streak_7"
    case streak14 = "streak_14"
    case streak21 = "streak_21"
    case streak30 = "streak_30"
    case streak45 = "streak_45"
    case streak60 = "streak_60"
    case streak90 = "streak_90"
    case streak120 = "streak_120"
    case streak180 = "streak_180"

    // 累计专注时长（分钟）
    case focus30 = "focus_30"
    case focus60 = "focus_60"
    case focus120 = "focus_120"
    case focus180 = "focus_180"
    case focus240 = "focus_240"
    case focus300 = "focus_300"
    case focus480 = "focus_480"
    case focus600 = "focus_600"
    case focus900 = "focus_900"
    case focus1200 = "focus_1200"
    case focus1500 = "focus_1500"
    case focus1800 = "focus_1800"
    case focus2100 = "focus_2100"
    case focus2400 = "focus_2400"
    case focus2700 = "focus_2700"
    case focus3000 = "focus_3000"
    case focus3600 = "focus_3600"
    case focus4200 = "focus_4200"
    case focus4800 = "focus_4800"

    // 等级相关
    case level2 = "level_2"
    case level3 = "level_3"
    case level4 = "level_4"
    case level5 = "level_5"
    case level6 = "level_6"
    case level7 = "level_7"
    case level8 = "level_8"
    case level9 = "level_9"
    case level10 = "level_10"

    // 特殊成就
    case earlyBird = "early_bird"
    case nightOwl = "night_owl"
    case marathonDay = "marathon_day"
    case comeback = "comeback"
    case ultraFocus = "ultra_focus"

    func toAchievement(
        streakDays: Int,
        totalTasksCompleted: Int,
        totalFocusMinutes: Int,
        level: Int,
        earlyBirdUnlocked: Bool
    ) -> Achievement {
        let (unlocked, desc) = condition(streakDays: streakDays, totalTasksCompleted: totalTasksCompleted, totalFocusMinutes: totalFocusMinutes, level: level, earlyBirdUnlocked: earlyBirdUnlocked)
        return Achievement(
            id: rawValue,
            emoji: emoji,
            title: title,
            conditionDescription: desc,
            isUnlocked: unlocked
        )
    }

    private var emoji: String {
        switch self {
        case .firstTask: return "🎯"
        case .tasks5: return "🎯"
        case .tasks10: return "✅"
        case .tasks20: return "✅"
        case .tasks30: return "🏅"
        case .tasks50: return "🏆"
        case .tasks75: return "🏆"
        case .tasks100: return "🏆"
        case .tasks150: return "🏆"
        case .tasks200: return "🏆"

        case .streak3: return "🔥"
        case .streak7: return "🔥"
        case .streak14: return "🔥"
        case .streak21: return "🔥"
        case .streak30: return "🌙"
        case .streak45: return "🌙"
        case .streak60: return "🌙"
        case .streak90: return "🌟"
        case .streak120: return "🌟"
        case .streak180: return "🌟"

        case .focus30: return "⏱️"
        case .focus60: return "⏱️"
        case .focus120: return "⏱️"
        case .focus180: return "⏱️"
        case .focus240: return "📚"
        case .focus300: return "📚"
        case .focus480: return "📚"
        case .focus600: return "📚"
        case .focus900: return "📚"
        case .focus1200: return "📚"
        case .focus1500: return "📚"
        case .focus1800: return "📚"
        case .focus2100: return "📚"
        case .focus2400: return "📚"
        case .focus2700: return "📚"
        case .focus3000: return "📚"
        case .focus3600: return "📚"
        case .focus4200: return "📚"
        case .focus4800: return "📚"

        case .level2: return "📈"
        case .level3: return "📈"
        case .level4: return "📈"
        case .level5: return "📈"
        case .level6: return "📈"
        case .level7: return "🔱"
        case .level8: return "🔱"
        case .level9: return "👑"
        case .level10: return "👑"

        case .earlyBird: return "🐦"
        case .nightOwl: return "🌙"
        case .marathonDay: return "🏃‍♂️"
        case .comeback: return "🕊️"
        case .ultraFocus: return "🚀"
        }
    }

    private var title: String {
        switch self {
        // 任务数量
        case .firstTask: return "初试身手"
        case .tasks5: return "上路开局"
        case .tasks10: return "十连完成"
        case .tasks20: return "二十连击"
        case .tasks30: return "三十不凡"
        case .tasks50: return "任务达人"
        case .tasks75: return "高效玩家"
        case .tasks100: return "百战成名"
        case .tasks150: return "勤奋勇者"
        case .tasks200: return "任务狂人"

        // 连续天数
        case .streak3: return "连续3天"
        case .streak7: return "一周坚持"
        case .streak14: return "两周不间断"
        case .streak21: return "21天养成"
        case .streak30: return "月度坚持"
        case .streak45: return "45天修行者"
        case .streak60: return "60天毅力"
        case .streak90: return "90天传奇"
        case .streak120: return "120天长跑"
        case .streak180: return "半年觉醒者"

        // 累计专注时长
        case .focus30: return "专注半小时"
        case .focus60: return "专注1小时"
        case .focus120: return "专注2小时"
        case .focus180: return "专注3小时"
        case .focus240: return "专注4小时"
        case .focus300: return "累计5小时"
        case .focus480: return "累计8小时"
        case .focus600: return "累计10小时"
        case .focus900: return "累计15小时"
        case .focus1200: return "累计20小时"
        case .focus1500: return "累计25小时"
        case .focus1800: return "累计30小时"
        case .focus2100: return "累计35小时"
        case .focus2400: return "累计40小时"
        case .focus2700: return "累计45小时"
        case .focus3000: return "累计50小时"
        case .focus3600: return "累计60小时"
        case .focus4200: return "累计70小时"
        case .focus4800: return "累计80小时"

        // 等级
        case .level2: return "进阶学徒"
        case .level3: return "觉醒者"
        case .level4: return "稳健前行"
        case .level5: return "专注行者"
        case .level6: return "专注大师"
        case .level7: return "心流驾驭者"
        case .level8: return "时空旅者"
        case .level9: return "领域主宰"
        case .level10: return "满级传说"

        // 特殊
        case .earlyBird: return "早起鸟"
        case .nightOwl: return "夜行者"
        case .marathonDay: return "马拉松之日"
        case .comeback: return "东山再起"
        case .ultraFocus: return "超频专注"
        }
    }

    private func condition(
        streakDays: Int,
        totalTasksCompleted: Int,
        totalFocusMinutes: Int,
        level: Int,
        earlyBirdUnlocked: Bool
    ) -> (Bool, String) {
        switch self {
        // 任务数量相关
        case .firstTask:
            return (totalTasksCompleted >= 1, "完成 1 个任务")
        case .tasks5:
            return (totalTasksCompleted >= 5, "完成 5 个任务")
        case .tasks10:
            return (totalTasksCompleted >= 10, "完成 10 个任务")
        case .tasks20:
            return (totalTasksCompleted >= 20, "完成 20 个任务")
        case .tasks30:
            return (totalTasksCompleted >= 30, "完成 30 个任务")
        case .tasks50:
            return (totalTasksCompleted >= 50, "完成 50 个任务")
        case .tasks75:
            return (totalTasksCompleted >= 75, "完成 75 个任务")
        case .tasks100:
            return (totalTasksCompleted >= 100, "完成 100 个任务")
        case .tasks150:
            return (totalTasksCompleted >= 150, "完成 150 个任务")
        case .tasks200:
            return (totalTasksCompleted >= 200, "完成 200 个任务")

        // 连续天数相关
        case .streak3:
            return (streakDays >= 3, "连续 3 天觉醒")
        case .streak7:
            return (streakDays >= 7, "连续 7 天觉醒")
        case .streak14:
            return (streakDays >= 14, "连续 14 天觉醒")
        case .streak21:
            return (streakDays >= 21, "连续 21 天觉醒")
        case .streak30:
            return (streakDays >= 30, "连续 30 天觉醒")
        case .streak45:
            return (streakDays >= 45, "连续 45 天觉醒")
        case .streak60:
            return (streakDays >= 60, "连续 60 天觉醒")
        case .streak90:
            return (streakDays >= 90, "连续 90 天觉醒")
        case .streak120:
            return (streakDays >= 120, "连续 120 天觉醒")
        case .streak180:
            return (streakDays >= 180, "连续 180 天觉醒")

        // 累计专注时长（分钟）
        case .focus30:
            return (totalFocusMinutes >= 30, "累计专注 30 分钟")
        case .focus60:
            return (totalFocusMinutes >= 60, "累计专注 60 分钟")
        case .focus120:
            return (totalFocusMinutes >= 120, "累计专注 120 分钟")
        case .focus180:
            return (totalFocusMinutes >= 180, "累计专注 180 分钟")
        case .focus240:
            return (totalFocusMinutes >= 240, "累计专注 240 分钟")
        case .focus300:
            return (totalFocusMinutes >= 300, "累计专注 5 小时")
        case .focus480:
            return (totalFocusMinutes >= 480, "累计专注 8 小时")
        case .focus600:
            return (totalFocusMinutes >= 600, "累计专注 10 小时")
        case .focus900:
            return (totalFocusMinutes >= 900, "累计专注 15 小时")
        case .focus1200:
            return (totalFocusMinutes >= 1200, "累计专注 20 小时")
        case .focus1500:
            return (totalFocusMinutes >= 1500, "累计专注 25 小时")
        case .focus1800:
            return (totalFocusMinutes >= 1800, "累计专注 30 小时")
        case .focus2100:
            return (totalFocusMinutes >= 2100, "累计专注 35 小时")
        case .focus2400:
            return (totalFocusMinutes >= 2400, "累计专注 40 小时")
        case .focus2700:
            return (totalFocusMinutes >= 2700, "累计专注 45 小时")
        case .focus3000:
            return (totalFocusMinutes >= 3000, "累计专注 50 小时")
        case .focus3600:
            return (totalFocusMinutes >= 3600, "累计专注 60 小时")
        case .focus4200:
            return (totalFocusMinutes >= 4200, "累计专注 70 小时")
        case .focus4800:
            return (totalFocusMinutes >= 4800, "累计专注 80 小时")

        // 特殊成就
        case .earlyBird:
            return (earlyBirdUnlocked, "早上 6 点前完成一次专注")
        case .nightOwl:
            return (false, "深夜 23 点后完成一次专注")
        case .marathonDay:
            return (false, "单日专注满 6 小时")
        case .comeback:
            return (false, "失败后再次完成同一章节任务")
        case .ultraFocus:
            return (false, "连续 4 次专注成功且无失败")

        // 等级成就
        case .level2:
            return (level >= 2, "等级达到 2")
        case .level3:
            return (level >= 3, "等级达到 3")
        case .level4:
            return (level >= 4, "等级达到 4")
        case .level5:
            return (level >= 5, "等级达到 5")
        case .level6:
            return (level >= 6, "等级达到 6")
        case .level7:
            return (level >= 7, "等级达到 7")
        case .level8:
            return (level >= 8, "等级达到 8")
        case .level9:
            return (level >= 9, "等级达到 9")
        case .level10:
            return (level >= 10, "等级达到 10")
        }
    }
}
