//
//  AgentIntegrationTests.swift
//  PlotPlayerTests
//
//  集成测试：验证多Agent系统的基本交互
//

import XCTest
@testable import PlotPlayer

/// 集成测试：Agen系统的基本功能验证
class AgentIntegrationTests: XCTestCase {
    
    // MARK: - 基本功能验证
    
    /// 验证故事类型与描述的一致性
    func testStoryGenreConsistency() {
        for genre in StoryGenre.allCases {
            XCTAssertFalse(genre.displayName.isEmpty, "流派 \(genre) 应该有显示名称")
            XCTAssertFalse(genre.shortDesc.isEmpty, "流派 \(genre) 应该有短描述")
        }
    }
    
    /// 验证任务类型的标签完整性
    func testTaskTypeLabels() {
        let allTaskTypes: [TaskType] = [.main, .daily, .revenge, .side]
        
        for taskType in allTaskTypes {
            XCTAssertFalse(taskType.label.isEmpty)
        }
    }
    
    // MARK: - 输出验证
    
    /// 验证StoryContinuatorOutput结构的完整性
    func testStoryContinuatorOutput() {
        let output = StoryContinuatorOutput(
            narrative: "你开始了新的冒险。这是个令人期待的开始。",
            narrativeSummary: "故事开端",
            focusRewards: "继续加油！",
            nextChapterHook: "更多惊喜在等待..."
        )
        
        XCTAssertFalse(output.narrative.isEmpty)
        XCTAssertFalse(output.focusRewards.isEmpty)
        XCTAssertNotNil(output.narrativeSummary)
        XCTAssertNotNil(output.nextChapterHook)
    }
    
    // MARK: - 段落类型验证
    
    func testReadingParagraphTypes() {
        // 验证所有段落类型都有有效的rawValue
        XCTAssertEqual(ReadingParagraphType.narrative.rawValue, "narrative")
        XCTAssertEqual(ReadingParagraphType.taskOutcome.rawValue, "task-outcome")
        XCTAssertEqual(ReadingParagraphType.reward.rawValue, "reward")
        XCTAssertEqual(ReadingParagraphType.punishment.rawValue, "punishment")
        XCTAssertEqual(ReadingParagraphType.chapterTitle.rawValue, "chapter-title")
    }
}
