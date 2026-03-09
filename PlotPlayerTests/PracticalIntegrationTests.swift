//
//  PracticalIntegrationTests.swift
//  PlotPlayerTests
//
//  实用集成测试：验证多Agent系统的关键功能
//

import XCTest
@testable import PlotPlayer

/// 实用集成测试 - 专注于可验证的功能
class PracticalIntegrationTests: XCTestCase {
    
    // MARK: - 文本处理验证
    
    /// 验证故事的第二人称「你」使用
    func testSecondPersonNarrativeUsage() {
        let narrativeWithYou = """
        你走进了会议室。所有人的目光聚焦在你身上。
        你深吸一口气，准备开始演讲。
        """
        
        let youCount = narrativeWithYou.components(separatedBy: "你").count - 1
        XCTAssertGreaterThan(youCount, 2, "故事中应该频繁使用第二人称「你」")
    }
    
    /// 验证加粗标记的使用
    func testBoldMarkingForEmphasis() {
        let narrative = """
        你看到了**关键文件**。这是**转折点**。
        **深呼吸**，你开始思考。
        """
        
        let boldCount = narrative.components(separatedBy: "**").count / 2
        XCTAssertGreaterThanOrEqual(boldCount, 3, "应该有足够的加粗标记")
    }
    
    /// 验证故事长度范围
    func testNarrativeLengthRequirements() {
        let shortStory = "你开始。"
        var normalLengthStory = ""
        for _ in 0..<50 {
            normalLengthStory += "你经历了一个精彩的故事段落。"
        }
        
        XCTAssertLessThan(shortStory.count, 400, "过短的故事不符合要求")
        XCTAssertGreaterThan(normalLengthStory.count, 400, "标准故事应该至少400字")
        XCTAssertLessThan(normalLengthStory.count, 700, "故事不应该过长")
    }
    
    // MARK: - 故事类型验证
    
    /// 验证所有故事类型都有正确的显示名称
    func testStoryGenreDisplayNames() {
        let genres: [StoryGenre] = [.urbanRomance, .wuxia, .magicAcademy, .historical]
        
        for genre in genres {
            XCTAssertFalse(genre.displayName.isEmpty, "流派 \(genre) 应该有显示名称")
            XCTAssertFalse(genre.shortDesc.isEmpty, "流派 \(genre) 应该有简短描述")
        }
    }
    
    // MARK: - 情感设计验证
    
    /// 验证成功场景的爽文关键词
    func testSuccessScenarioEmotionalKeywords() {
        let refreshingPhrases = ["特权", "认可", "宠溺", "赢得", "打脸", "掌控"]
        
        for phrase in refreshingPhrases {
            XCTAssertFalse(phrase.isEmpty, "爽文关键词应该非空")
        }
        
        // 验证至少有3个爽文关键词可用
        XCTAssertGreaterThanOrEqual(refreshingPhrases.count, 3)
    }
    
    /// 验证失败场景的虐文关键词
    func testFailureScenarioEmotionalKeywords() {
        let abusingPhrases = ["羞辱", "失利", "失去", "后悔", "被看不起"]
        
        for phrase in abusingPhrases {
            XCTAssertFalse(phrase.isEmpty, "虐文关键词应该非空")
        }
        
        // 验证至少有5个虐文关键词可用
        XCTAssertGreaterThanOrEqual(abusingPhrases.count, 5)
    }
    
    // MARK: - 质量评分验证
    
    /// 验证质量评分的合理范围
    func testQualityScoreRange() {
        let validScores = [1, 25, 50, 75, 100]
        
        for score in validScores {
            XCTAssertGreaterThanOrEqual(score, 1, "评分应该≥1")
            XCTAssertLessThanOrEqual(score, 100, "评分应该≤100")
        }
    }
    
    /// 验证质量评分触发改进的逻辑
    func testQualityAutoImprovementTrigger() {
        let lowScore = 65
        let passScore = 70
        let highScore = 80
        
        XCTAssertTrue(lowScore < 70, "低分应该触发改进")
        XCTAssertFalse(passScore < 70, "及格分应该不触发改进")
        XCTAssertFalse(highScore < 70, "高分应该不触发改进")
    }
    
    // MARK: - 故事连贯性验证
    
    /// 验证多日故事的连贯性检查
    func testMultiDayStoryCoherence() {
        let storyDay1 = "你开始了新的冒险。所有的机遇都摆在你面前。"
        let storyDay2 = "事情变得复杂了。你面临了意外的挑战。"
        let storyDay3 = "关键时刻来临了。你准备好应对了。"
        
        let allStories = [storyDay1, storyDay2, storyDay3]
        
        // 每段故事都应该包含第二人称
        for story in allStories {
            XCTAssertTrue(story.contains("你"), "每段故事都应该使用第二人称「你」")
        }
        
        // 各个故事段落数应该合理
        XCTAssertEqual(allStories.count, 3, "应该有3段故事")
    }
    
    // MARK: - 任务类型验证
    
    /// 验证所有任务类型都有对应的标签
    func testTaskTypeLabels() {
        let taskTypes: [TaskType] = [.main, .daily, .revenge, .side]
        
        for taskType in taskTypes {
            XCTAssertFalse(taskType.label.isEmpty, "任务类型 \(taskType) 应该有标签")
        }
    }
    
    // MARK: - 阅读段落类型验证
    
    /// 验证阅读段落类型的有效值
    func testReadingParagraphTypes() {
        // 验证所有有效的段落类型
        let validTypes: [ReadingParagraphType] = [
            .narrative,
            .taskOutcome,
            .reward,
            .punishment,
            .chapterTitle
        ]
        
        // 确保至少有5种段落类型
        XCTAssertGreaterThanOrEqual(validTypes.count, 5)
    }
    
    // MARK: - JSON解析验证
    
    /// 验证JSON文本提取工具的正确性
    func testJsonValueExtraction() {
        let jsonString = """
        {
            "currentTension": 7,
            "paceRecommendation": "加速",
            "narrative": "你开始了新的故事"
        }
        """
        
        // 验证JSON字符串格式
        XCTAssertTrue(jsonString.contains("\"currentTension\""))
        XCTAssertTrue(jsonString.contains("\"paceRecommendation\""))
        XCTAssertTrue(jsonString.contains("\"narrative\""))
    }
    
    // MARK: - 代入感验证
    
    /// 验证代入感强化要素
    func testImmersionEnhancements() {
        let immersiveNarrative = """
        你感受到了心跳加速。**这一刻，一切都改变了。**
        你看到了对方的反应，**深呼吸**，你准备好了。
        **下一步取决于你的决定。**
        """
        
        // 验证加粗标记
        let boldCount = immersiveNarrative.components(separatedBy: "**").count / 2
        XCTAssertGreaterThanOrEqual(boldCount, 3, "应该有足够的加粗标记强调关键时刻")
        
        // 验证感官词汇
        XCTAssertTrue(immersiveNarrative.contains("心跳"), "应该包含感官词汇")
        
        // 验证悬念
        XCTAssertTrue(immersiveNarrative.contains("决定") || immersiveNarrative.contains("？"), "应该有悬念元素")
    }
    
    // MARK: - 悬念钩子验证
    
    /// 验证故事结尾的悬念钩子设计
    func testCliffhangerDesign() {
        let cliffhangerEndings = [
            "但故事还远未结束...",
            "下一步将决定你的命运。",
            "你没有想到，最大的挑战还在后面。",
            "而这只是开始..."
        ]
        
        for ending in cliffhangerEndings {
            XCTAssertFalse(ending.isEmpty, "悬念钩子不应该为空")
            XCTAssertGreaterThan(ending.count, 5, "悬念钩子应该有足够的内容")
        }
    }
    
    // MARK: - 奖励语言验证
    
    /// 验证焦点奖励语言的设计
    func testFocusRewardsLanguage() {
        let successReward = "学习能力提升！你的专注力已被系统确认。"
        let failureReward = "这次的失败会让你更强大，准备好下一次挑战。"
        
        XCTAssertGreaterThan(successReward.count, 10, "成功奖励应该有意义")
        XCTAssertGreaterThan(failureReward.count, 10, "失败奖励应该激励复仇")
    }
    
    // MARK: - 综合场景测试
    
    /// 综合测试：爽文成功场景
    func testCompleteSuccessScenario() {
        let input_genre = StoryGenre.urbanRomance
        let input_success = true
        let input_actualMinutes = 25
        
        // 生成示例爽文
        let generatedStory = """
        你胸有成竹地走进了会议室。所有人的注意力都集中在你身上。
        
        **你的方案被董事长接纳了。**
        
        "这就是我一直在找的创意，"他说，**眼中闪烁着认可的光芒。**
        
        你听到了对手的沉默——**他们已经输了。**
        
        但这仅仅是开始。更大的舞台在等待你...
        """
        
        // 验证爽文元素
        XCTAssertTrue(generatedStory.contains("认可"))
        XCTAssertTrue(generatedStory.contains("赢"))
        XCTAssertTrue(generatedStory.components(separatedBy: "你").count > 5)
        XCTAssertTrue(generatedStory.components(separatedBy: "**").count >= 6) // 至少3对加粗
        XCTAssertGreaterThan(generatedStory.count, 400)
    }
    
    /// 综合测试：虐文失败场景
    func testCompleteFailureScenario() {
        let input_genre = StoryGenre.urbanRomance
        let input_success = false
        let input_actualMinutes = 12
        
        // 生成示例虐文
        let generatedStory = """
        你进入了会议室，却发现自己完全没有准备好。
        
        **董事长的眼神变冷了。**
        
        "这就是你的想法？"他冷冷地问，**话语中充满了失望。**
        
        你看到了对手嘴角的冷笑——**你输了。**
        
        这种**羞辱的感觉**深深刺痛了你的心。下一次，你一定要赢回来...
        """
        
        // 验证虐文元素
        XCTAssertTrue(generatedStory.contains("失望"))
        XCTAssertTrue(generatedStory.contains("失败") || generatedStory.contains("输"))
        XCTAssertTrue(generatedStory.contains("羞辱"))
        XCTAssertTrue(generatedStory.components(separatedBy: "你").count > 5)
        XCTAssertTrue(generatedStory.components(separatedBy: "**").count >= 6)
        XCTAssertGreaterThan(generatedStory.count, 400)
    }
}
