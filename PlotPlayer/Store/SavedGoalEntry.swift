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

    init(id: String, goalTitle: String, state: StoryState, createdAt: Date = Date(), isPinned: Bool = false, openingImageData: Data? = nil) {
        self.id = id
        self.goalTitle = goalTitle
        self.state = state
        self.createdAt = createdAt
        self.isPinned = isPinned
        self.openingImageData = openingImageData
    }

    enum CodingKeys: String, CodingKey {
        case id, goalTitle, state, createdAt, isPinned, openingImageData
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decode(String.self, forKey: .id)
        goalTitle = try c.decode(String.self, forKey: .goalTitle)
        state = try c.decode(StoryState.self, forKey: .state)
        createdAt = try c.decode(Date.self, forKey: .createdAt)
        isPinned = try c.decodeIfPresent(Bool.self, forKey: .isPinned) ?? false
        openingImageData = try c.decodeIfPresent(Data.self, forKey: .openingImageData)
    }

    func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(id, forKey: .id)
        try c.encode(goalTitle, forKey: .goalTitle)
        try c.encode(state, forKey: .state)
        try c.encode(createdAt, forKey: .createdAt)
        try c.encode(isPinned, forKey: .isPinned)
        try c.encodeIfPresent(openingImageData, forKey: .openingImageData)
    }
}
