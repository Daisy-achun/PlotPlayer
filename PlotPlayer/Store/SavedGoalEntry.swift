//
//  SavedGoalEntry.swift
//  PlotPlayer
//
//  单个大目标存档，用于大目标管理与切换故事
//

import Foundation

struct SavedGoalEntry: Codable, Identifiable {
    var id: String
    var goalTitle: String
    var state: StoryState
    var createdAt: Date
    var isPinned: Bool
    var openingImageData: Data?
    /// 大目标完成后的最终奖励（仅目标拆解可设置；体验人生无）
    var finalReward: GoalReward?
    /// 是否为目标拆解生成的冒险（仅此类才有阶段奖励与最终奖励）
    var isGoalDecomposition: Bool

    init(id: String, goalTitle: String, state: StoryState, createdAt: Date = Date(), isPinned: Bool = false, openingImageData: Data? = nil, finalReward: GoalReward? = nil, isGoalDecomposition: Bool = true) {
        self.id = id
        self.goalTitle = goalTitle
        self.state = state
        self.createdAt = createdAt
        self.isPinned = isPinned
        self.openingImageData = openingImageData
        self.finalReward = finalReward
        self.isGoalDecomposition = isGoalDecomposition
    }

    enum CodingKeys: String, CodingKey {
        case id, goalTitle, state, createdAt, isPinned, openingImageData, finalReward, isGoalDecomposition
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decode(String.self, forKey: .id)
        goalTitle = try c.decode(String.self, forKey: .goalTitle)
        state = try c.decode(StoryState.self, forKey: .state)
        createdAt = try c.decode(Date.self, forKey: .createdAt)
        isPinned = try c.decodeIfPresent(Bool.self, forKey: .isPinned) ?? false
        openingImageData = try c.decodeIfPresent(Data.self, forKey: .openingImageData)
        finalReward = try c.decodeIfPresent(GoalReward.self, forKey: .finalReward)
        isGoalDecomposition = try c.decodeIfPresent(Bool.self, forKey: .isGoalDecomposition) ?? true
    }

    func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(id, forKey: .id)
        try c.encode(goalTitle, forKey: .goalTitle)
        try c.encode(state, forKey: .state)
        try c.encode(createdAt, forKey: .createdAt)
        try c.encode(isPinned, forKey: .isPinned)
        try c.encodeIfPresent(openingImageData, forKey: .openingImageData)
        try c.encodeIfPresent(finalReward, forKey: .finalReward)
        try c.encode(isGoalDecomposition, forKey: .isGoalDecomposition)
    }
}
