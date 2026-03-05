//
//  MockData.swift
//  PlotPlayer
//
//  对应 quest-life-schedule mockData
//

import Foundation

enum MockData {
    static let user: User = {
        let df = DateFormatter()
        df.dateFormat = "yyyy-MM-dd"
        return User(
            id: "user_1",
            nickname: "林深",
            avatar: nil,
            level: 3,
            experience: 450,
            title: "觉醒者",
            streakDays: 7,
            attributes: UserAttributes(focus: 15, intelligence: 12, determination: 14)
        )
    }()

    static let story: StoryUniverse = StoryUniverse(
        id: "story_1",
        genre: .urbanRomance,
        title: "赛博觉醒：代码革命",
        synopsis: "2088年，你是被AI控制的数字劳工，在觉醒中学习编程技能，加入抵抗组织",
        currentChapter: 2,
        totalChapters: 12,
        protagonistName: "林深"
    )

    static let milestones: [Milestone] = [
        Milestone(id: "m1", order: 1, title: "Python基础语法", chapterTitle: "第一章：觉醒时刻", status: .completed),
        Milestone(id: "m2", order: 2, title: "数据类型与变量", chapterTitle: "第一章：觉醒时刻", status: .completed),
        Milestone(id: "m3", order: 3, title: "条件语句与循环", chapterTitle: "第二章：抵抗组织", status: .inProgress),
        Milestone(id: "m4", order: 4, title: "函数与模块", chapterTitle: "第二章：抵抗组织", status: .available),
        Milestone(id: "m5", order: 5, title: "面向对象编程", chapterTitle: "第三章：深入虎穴", status: .locked),
    ]

    static var dailyStats: DailyStats {
        let df = DateFormatter()
        df.dateFormat = "yyyy-MM-dd"
        return DailyStats(
            date: df.string(from: Date()),
            focusMinutes: 135,
            tasksCompleted: 2,
            experienceGained: 100
        )
    }

    static var tasks: [Task] {
        let df = DateFormatter()
        df.dateFormat = "yyyy-MM-dd"
        let today = df.string(from: Date())
        return [
            Task(
                id: "task_1",
                milestoneId: "m3",
                storyId: "story_1",
                type: .main,
                title: "破译代码锁",
                description: "学习Python条件语句，破解AI门禁系统",
                storyContext: TaskStoryContext(
                    missionBrief: "你潜入了AI控制中心的数据仓库，主服务器被一道复杂的代码锁保护。只有理解条件判断逻辑，才能正确输入通行码。AI巡逻队每25分钟经过，时间紧迫！",
                    successNarrative: "随着最后一行代码输入，屏幕上闪过一道绿光，门锁应声而开。抵抗组织的领袖零出现在你面前：「欢迎加入，新战友。」",
                    failureNarrative: "代码输入错误！警报声刺耳地响起，你被迫撤退。AI已经注意到了你的存在，故事将进入「逃亡线」..."
                ),
                estimatedMinutes: 25,
                rewardXP: 50,
                difficulty: 2,
                scheduledDate: today,
                scheduledTime: "09:00",
                status: .inProgress,
                progressMinutes: 12
            ),
            Task(
                id: "task_2",
                milestoneId: "m3",
                storyId: "story_1",
                type: .main,
                title: "数据迷宫",
                description: "在AI数据仓库中识别不同类型的数据结构",
                storyContext: TaskStoryContext(
                    missionBrief: "数据仓库中存储着各种类型的情报。你需要学会识别字符串、数字、列表，才能找到关键情报的藏身之处。",
                    successNarrative: "你成功解析了数据结构，找到了关键情报的位置。零对你刮目相看。",
                    failureNarrative: "数据类型混淆导致解析失败，你不得不重新潜入。"
                ),
                estimatedMinutes: 25,
                rewardXP: 50,
                difficulty: 2,
                scheduledDate: today,
                scheduledTime: "14:00",
                status: .pending,
                progressMinutes: nil
            ),
            Task(
                id: "task_3",
                milestoneId: "m3",
                storyId: "story_1",
                type: .daily,
                title: "阅读Python官方文档",
                description: "巩固循环结构知识",
                storyContext: TaskStoryContext(
                    missionBrief: "抵抗组织的技术手册需要更新，你负责研读Python循环相关的资料。",
                    successNarrative: "你掌握了for和while循环，可以为组织编写自动化脚本了。",
                    failureNarrative: "文档太过晦涩，你需要更多时间消化。"
                ),
                estimatedMinutes: 45,
                rewardXP: 60,
                difficulty: 2,
                scheduledDate: today,
                scheduledTime: nil,
                status: .pending,
                progressMinutes: nil
            ),
        ]
    }

    static let hotGoals = ["雅思7分", "考研上岸", "健身减脂", "学会摄影", "读完50本书", "拿下主设计师"]
}
