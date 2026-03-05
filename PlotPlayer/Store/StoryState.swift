//
//  StoryState.swift
//  PlotPlayer
//
//  故事状态：对应 quest-life-schedule StoryContext
//

import Foundation

struct StoryState: Codable {
    var generated: GeneratedStory?
    var story: StoryUniverse?
    var milestones: [Milestone]
    var tasks: [Task]
    var readingParagraphs: [ReadingParagraph]
    var currentTaskIndex: Int
    var taskSuccessCount: Int
    var taskFailureCount: Int
    /// 专注失败后需完成挽回任务才能继续
    var pendingRedemption: Bool
    /// 最后一次完成专注的任务 id，用于标记「刚续写」的段落；下一段生成后会被更新
    var lastCompletedTaskId: String?

    enum CodingKeys: String, CodingKey {
        case generated, story, milestones, tasks, readingParagraphs
        case currentTaskIndex, taskSuccessCount, taskFailureCount, pendingRedemption, lastCompletedTaskId
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        generated = try c.decodeIfPresent(GeneratedStory.self, forKey: .generated)
        story = try c.decodeIfPresent(StoryUniverse.self, forKey: .story)
        milestones = try c.decode([Milestone].self, forKey: .milestones)
        tasks = try c.decode([Task].self, forKey: .tasks)
        readingParagraphs = try c.decode([ReadingParagraph].self, forKey: .readingParagraphs)
        currentTaskIndex = try c.decode(Int.self, forKey: .currentTaskIndex)
        taskSuccessCount = try c.decode(Int.self, forKey: .taskSuccessCount)
        taskFailureCount = try c.decode(Int.self, forKey: .taskFailureCount)
        pendingRedemption = try c.decodeIfPresent(Bool.self, forKey: .pendingRedemption) ?? false
        lastCompletedTaskId = try c.decodeIfPresent(String.self, forKey: .lastCompletedTaskId)
    }

    func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encodeIfPresent(generated, forKey: .generated)
        try c.encodeIfPresent(story, forKey: .story)
        try c.encode(milestones, forKey: .milestones)
        try c.encode(tasks, forKey: .tasks)
        try c.encode(readingParagraphs, forKey: .readingParagraphs)
        try c.encode(currentTaskIndex, forKey: .currentTaskIndex)
        try c.encode(taskSuccessCount, forKey: .taskSuccessCount)
        try c.encode(taskFailureCount, forKey: .taskFailureCount)
        try c.encode(pendingRedemption, forKey: .pendingRedemption)
        try c.encodeIfPresent(lastCompletedTaskId, forKey: .lastCompletedTaskId)
    }

    init(generated: GeneratedStory?, story: StoryUniverse?, milestones: [Milestone], tasks: [Task], readingParagraphs: [ReadingParagraph], currentTaskIndex: Int, taskSuccessCount: Int, taskFailureCount: Int, pendingRedemption: Bool = false, lastCompletedTaskId: String? = nil) {
        self.generated = generated
        self.story = story
        self.milestones = milestones
        self.tasks = tasks
        self.readingParagraphs = readingParagraphs
        self.currentTaskIndex = currentTaskIndex
        self.taskSuccessCount = taskSuccessCount
        self.taskFailureCount = taskFailureCount
        self.pendingRedemption = pendingRedemption
        self.lastCompletedTaskId = lastCompletedTaskId
    }

    static let `default` = StoryState(
        generated: nil,
        story: nil,
        milestones: [],
        tasks: [],
        readingParagraphs: [],
        currentTaskIndex: 0,
        taskSuccessCount: 0,
        taskFailureCount: 0,
        pendingRedemption: false,
        lastCompletedTaskId: nil
    )
}
