//
//  StoryTypes.swift
//  PlotPlayer
//
//  专注羊 - 日程规划核心类型定义（由 quest-life-schedule 迁移）
//

import Foundation

// MARK: - Story Genre
enum StoryGenre: String, Codable, CaseIterable {
    case urbanRomance = "urban_romance"
    case wuxia = "wuxia"
    case magicAcademy = "magic_academy"
    case historical = "historical"

    var displayName: String {
        switch self {
        case .urbanRomance: return "都市爱情"
        case .wuxia: return "武侠江湖"
        case .magicAcademy: return "魔法学院"
        case .historical: return "历史穿越"
        }
    }

    var shortDesc: String {
        switch self {
        case .urbanRomance: return "豪门霸总、逆袭打脸、爽文风格"
        case .wuxia: return "修炼武功，快意恩仇"
        case .magicAcademy: return "学习魔法拯救世界"
        case .historical: return "穿越到关键历史节点"
        }
    }
}

// MARK: - Task
enum TaskStatus: String, Codable {
    case pending
    case inProgress = "in_progress"
    case completed
    case failed
}

enum TaskType: String, Codable {
    case main
    case daily
    case revenge
    case side

    var label: String {
        switch self {
        case .main: return "主线"
        case .daily: return "日常"
        case .revenge: return "复仇"
        case .side: return "支线"
        }
    }

    /// 根据故事类型显示的任务类型名称（日常/复仇等随爽文类型变化）
    func label(for genre: StoryGenre) -> String {
        switch self {
        case .main: return "主线"
        case .daily: return genre.dailyTaskLabel
        case .revenge: return genre.revengeTaskLabel
        case .side: return "支线"
        }
    }
}

extension StoryGenre {
    /// 日常类任务名称（依故事类型）
    var dailyTaskLabel: String {
        switch self {
        case .urbanRomance: return "日常"
        case .wuxia: return "历练"
        case .magicAcademy: return "修行"
        case .historical: return "日常"
        }
    }
    /// 复仇/挽回类任务名称（依故事类型）
    var revengeTaskLabel: String {
        switch self {
        case .urbanRomance: return "挽回"
        case .wuxia: return "复仇"
        case .magicAcademy: return "复仇"
        case .historical: return "逆袭"
        }
    }
}

struct TaskStoryContext: Codable, Equatable {
    var missionBrief: String
    var successNarrative: String
    var failureNarrative: String
}

struct Task: Identifiable, Codable, Equatable {
    var id: String
    var milestoneId: String
    var storyId: String
    var type: TaskType
    var title: String
    var description: String
    var storyContext: TaskStoryContext
    var estimatedMinutes: Int
    var rewardXP: Int
    var difficulty: Int // 1-5
    var scheduledDate: String?
    var scheduledTime: String?
    var status: TaskStatus
    var progressMinutes: Int?
}

// MARK: - User & Stats
struct User: Codable {
    var id: String
    var nickname: String
    var avatar: String?
    var level: Int
    var experience: Int
    var title: String?
    var streakDays: Int
    var attributes: UserAttributes?
}

struct UserAttributes: Codable {
    var focus: Int
    var intelligence: Int
    var determination: Int
}

struct DailyStats: Codable {
    var date: String
    var focusMinutes: Int
    var tasksCompleted: Int
    var experienceGained: Int
}

// MARK: - Story Universe & Milestone
struct StoryUniverse: Codable {
    var id: String
    var genre: StoryGenre
    var title: String
    var synopsis: String
    var currentChapter: Int
    var totalChapters: Int
    var protagonistName: String
}

enum MilestoneStatus: String, Codable {
    case locked
    case available
    case inProgress = "in_progress"
    case completed
}

struct Milestone: Identifiable, Codable {
    var id: String
    var order: Int
    var title: String
    var chapterTitle: String
    var status: MilestoneStatus
}

// MARK: - Reading Paragraph
enum ReadingParagraphType: String, Codable {
    case narrative
    case taskOutcome = "task-outcome"
    case reward
    case punishment
    case chapterTitle = "chapter-title"
}

struct ReadingParagraph: Identifiable, Codable {
    var id: String
    var content: String
    var type: ReadingParagraphType
    var taskId: String?
}

// MARK: - Generated Story (from AI/template)
struct TaskVariant: Codable {
    var missionTitle: String
    var missionBrief: String
    var successNarrative: String
    var failureNarrative: String
    var estimatedMinutes: Int
    var difficulty: Int
}

struct GeneratedMilestone: Codable {
    var id: String
    var order: Int
    var title: String
    var chapterTitle: String
    var systemPrompt: String?
    var missionTitle: String?
    var missionBrief: String?
    var successNarrative: String?
    var failureNarrative: String?
    var estimatedMinutes: Int?
    var difficulty: Int?
    var taskVariants: [TaskVariant]?
}

struct GeneratedStory: Codable {
    var title: String
    var synopsis: String
    var location: String
    var storyBackground: String
    var protagonistIntro: String
    var openingNarrative: String
    var climax: String
    var milestones: [GeneratedMilestone]
    var tags: [String]  // 用户选择的故事标签，如"校园爱情"、"豪门霸总"等

    // 临时解决方案：为了向后兼容，添加一个初始化器
    init(title: String, synopsis: String, location: String, storyBackground: String, protagonistIntro: String, openingNarrative: String, climax: String, milestones: [GeneratedMilestone], tags: [String] = []) {
        self.title = title
        self.synopsis = synopsis
        self.location = location
        self.storyBackground = storyBackground
        self.protagonistIntro = protagonistIntro
        self.openingNarrative = openingNarrative
        self.climax = climax
        self.milestones = milestones
        self.tags = tags
    }
}
