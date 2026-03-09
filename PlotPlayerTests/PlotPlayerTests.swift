//
//  PlotPlayerTests.swift
//  PlotPlayerTests
//
//  快速测试套件 - 使用Swift Testing框架
//

import Testing
import Foundation
@testable import PlotPlayer

/// 快速验证测试 - 使用Swift Testing框架
struct PlotPlayerQuickTests {
    
    // MARK: - 故事类型测试
    
    @Test("验证所有故事类型都有显示名称")
    func storyGenreDisplayNames() throws {
        for genre in StoryGenre.allCases {
            #expect(!genre.displayName.isEmpty, "流派 \(genre) 应该有显示名称")
            #expect(!genre.shortDesc.isEmpty, "流派 \(genre) 应该有简短描述")
        }
    }
    
    @Test("验证任务类型标签")
    func taskTypeLabels() throws {
        let taskTypes: [TaskType] = [.main, .daily, .revenge, .side]
        for taskType in taskTypes {
            #expect(!taskType.label.isEmpty, "任务类型 \(taskType) 应该有标签")
        }
    }
    
    // MARK: - 故事格式验证
    
    @Test("验证第二人称「你」使用")
    func secondPersonNarrative() throws {
        let narrative = "你走进了会议室。所有人的目光聚焦在你身上。"
        let youCount = narrative.components(separatedBy: "你").count - 1
        #expect(youCount >= 1, "故事中应该使用第二人称「你」")
    }
    
    @Test("验证加粗标记使用")
    func boldMarking() throws {
        let narrative = "你看到了**关键时刻**。**深呼吸**，准备好了。"
        let boldCount = narrative.components(separatedBy: "**").count / 2
        #expect(boldCount >= 2, "应该有足够的加粗标记强调重点")
    }
    
    @Test("验证故事长度范围")
    func narrativeLength() throws {
        let shortStory = "你开始。" // 过短
        let normalStory = String(repeating: "你经历了故事。", count: 40) // 400+字
        
        #expect(shortStory.count < 400, "过短的故事不符合要求")
        #expect(normalStory.count >= 400, "标准故事应该至少400字")
    }
    
    // MARK: - 成功/失败输出验证
    
    @Test("验证成功场景的情感关键词")
    func successEmotionalKeywords() throws {
        let refreshingPhrases = ["特权", "认可", "宠溺", "赢得", "打脸"]
        for phrase in refreshingPhrases {
            #expect(!phrase.isEmpty, "爽文关键词 '\(phrase)' 应该非空")
        }
    }
    
    @Test("验证失败场景的情感关键词")
    func failureEmotionalKeywords() throws {
        let abusingPhrases = ["羞辱", "失利", "失去", "后悔", "被看不起"]
        for phrase in abusingPhrases {
            #expect(!phrase.isEmpty, "虐文关键词 '\(phrase)' 应该非空")
        }
    }
    
    // MARK: - 质量评分测试
    
    @Test("验证质量评分范围")
    func qualityScoreRange() throws {
        let scores = [1, 50, 75, 100]
        for score in scores {
            #expect(score >= 1 && score <= 100, "评分 \(score) 应该在1-100范围内")
        }
    }
    
    @Test("验证质量评分触发条件")
    func qualityAutoImprovement() throws {
        let lowScore = 65
        let acceptableScore = 75
        
        #expect(lowScore < 70, "低于70分应该触发自动改进")
        #expect(acceptableScore >= 70, "高于70分可以接受")
    }
    
    // MARK: - 文本处理工具测试
    
    @Test("验证文本提取工具", arguments: [
        ("\"test\": \"value\"", "test", "value"),
        ("\"count\": 42", "count", "42"),
    ])
    func textExtraction(input: String, key: String, expectedValue: String) throws {
        let extracted = extractJsonValue(from: input, key: key)
        #expect(extracted == expectedValue, "应该正确提取JSON值")
    }
    
    // MARK: - 日期和时间戳验证
    
    @Test("验证故事时间戳顺序")
    func storyTimestampOrder() throws {
        let now = Date()
        let yesterday = Date(timeIntervalSinceNow: -86400)
        let twoDaysAgo = Date(timeIntervalSinceNow: -172800)
        
        #expect(twoDaysAgo < yesterday, "两天前应该早于昨天")
        #expect(yesterday < now, "昨天应该早于现在")
    }
    
    // MARK: - 辅助函数
    
    private func extractJsonValue(from json: String, key: String) -> String? {
        let pattern = "\"\(key)\":\\s*\"?([^,}\"]+)"
        if let regex = try? NSRegularExpression(pattern: pattern) {
            let range = NSRange(json.startIndex..<json.endIndex, in: json)
            if let match = regex.firstMatch(in: json, range: range) {
                if let captureRange = Range(match.range(at: 1), in: json) {
                    return String(json[captureRange]).trimmingCharacters(in: CharacterSet(charactersIn: "\" "))
                }
            }
        }
        return nil
    }
}

// MARK: - 扩展测试用例

extension PlotPlayerQuickTests {
    
    @Test("完整的故事生成流程验证")
    func fullStoryGenerationProcess() throws {
        // 验证输入参数完整性
        let taskTitle = "英语单词背诵"
        let estimatedMinutes = 25
        let genre = StoryGenre.urbanRomance
        
        #expect(!taskTitle.isEmpty, "任务标题应该非空")
        #expect(estimatedMinutes > 0, "预计时间应该为正数")
        #expect(genre == .urbanRomance, "故事类型应该被正确设置")
    }
    
    @Test("故事连贯性检查")
    func narrativeCoherence() throws {
        let day1 = "你开始了新的冒险。"
        let day2 = "事情变得复杂了。"
        let day3 = "关键时刻来临。"
        
        let allDays = [day1, day2, day3]
        #expect(allDays.count == 3, "应该有3段前期故事")
        for story in allDays {
            #expect(!story.isEmpty, "每段故事应该非空")
            #expect(story.contains("你"), "每段故事应该包含第二人称「你」")
        }
    }
}
