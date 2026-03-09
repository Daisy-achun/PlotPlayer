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
    /// 用户为当前任务补充的「这次实际要做的事」
    var realActionNote: String? = nil
    /// 用户给任务打的专注标签（写作/阅读/运动等）
    var tags: [String] = []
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

// MARK: - Rewards (Phase 1: 奖励体系)
/// 大目标完成后的最终奖励（用户自定义）
struct GoalReward: Codable, Equatable {
    var description: String
    var isClaimed: Bool
    var claimedAt: Date?

    init(description: String, isClaimed: Bool = false, claimedAt: Date? = nil) {
        self.description = description
        self.isClaimed = isClaimed
        self.claimedAt = claimedAt
    }
}

/// 阶段（里程碑）完成后的阶段性奖励（用户自定义）
struct StageReward: Codable, Equatable {
    var description: String
    var isClaimed: Bool
    var claimedAt: Date?

    init(description: String, isClaimed: Bool = false, claimedAt: Date? = nil) {
        self.description = description
        self.isClaimed = isClaimed
        self.claimedAt = claimedAt
    }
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
    /// 阶段奖励（完成该里程碑后可领取）
    var stageReward: StageReward?

    init(id: String, order: Int, title: String, chapterTitle: String, status: MilestoneStatus, stageReward: StageReward? = nil) {
        self.id = id
        self.order = order
        self.title = title
        self.chapterTitle = chapterTitle
        self.status = status
        self.stageReward = stageReward
    }

    enum CodingKeys: String, CodingKey {
        case id, order, title, chapterTitle, status, stageReward
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decode(String.self, forKey: .id)
        order = try c.decode(Int.self, forKey: .order)
        title = try c.decode(String.self, forKey: .title)
        chapterTitle = try c.decode(String.self, forKey: .chapterTitle)
        status = try c.decode(MilestoneStatus.self, forKey: .status)
        stageReward = try c.decodeIfPresent(StageReward.self, forKey: .stageReward)
    }

    func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(id, forKey: .id)
        try c.encode(order, forKey: .order)
        try c.encode(title, forKey: .title)
        try c.encode(chapterTitle, forKey: .chapterTitle)
        try c.encode(status, forKey: .status)
        try c.encodeIfPresent(stageReward, forKey: .stageReward)
    }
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
    /// AI 推荐的完成大目标后的最终奖励（如：买一台 iPad）
    var recommendedFinalReward: String?
    /// AI 推荐的每章阶段奖励（章节标题 -> 奖励描述，如 "第一章 序幕" -> "一杯奶茶"）
    var recommendedChapterRewards: [String: String]?

    init(title: String, synopsis: String, location: String, storyBackground: String, protagonistIntro: String, openingNarrative: String, climax: String, milestones: [GeneratedMilestone], tags: [String] = [], recommendedFinalReward: String? = nil, recommendedChapterRewards: [String: String]? = nil) {
        self.title = title
        self.synopsis = synopsis
        self.location = location
        self.storyBackground = storyBackground
        self.protagonistIntro = protagonistIntro
        self.openingNarrative = openingNarrative
        self.climax = climax
        self.milestones = milestones
        self.tags = tags
        self.recommendedFinalReward = recommendedFinalReward
        self.recommendedChapterRewards = recommendedChapterRewards
    }
}
