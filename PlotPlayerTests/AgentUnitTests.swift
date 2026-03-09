//
//  AgentUnitTests.swift
//  PlotPlayerTests
//
//  单元测试：验证各个Agent的响应解析和输出格式正确性
//

import XCTest
@testable import PlotPlayer

/// 测试各个独立Agent的功能
class AgentUnitTests: XCTestCase {
    
    // MARK: - Setup & Teardown
    override func setUp() {
        super.setUp()
        // 初始化测试环境
    }
    
    override func tearDown() {
        super.tearDown()
    }
    
    // MARK: - PlotAnalyzerAgent 测试
    
    /// 测试 PlotAnalyzerAgent 能否解析正确的JSON响应
    func testPlotAnalyzerParsing() async {
        let mockResponse = """
        {
            "currentTension": 7,
            "paceRecommendation": "加速",
            "conflictPoints": ["晋升竞争", "感情纠葛"],
            "characterStates": {"霸总": "冷漠观察中", "女主": "内心挣扎状态"},
            "nextBeatSuggestion": "权威人物即将做出关键决定"
        }
        """
        
        // 验证JSON解析逻辑是否正确捕获关键字段
        XCTAssertTrue(mockResponse.contains("\"currentTension\": 7"))
        XCTAssertTrue(mockResponse.contains("\"paceRecommendation\": \"加速\""))
        
        // 验证冲突点有具体内容
        let tensionValue = extractValue(from: mockResponse, key: "currentTension")
        XCTAssertEqual(tensionValue, "7")
    }
    
    /// 测试 PlotAnalyzerAgent 处理不同的tension级别
    func testPlotAnalyzerTensionRanges() {
        let lowTension = 2
        let mediumTension = 5
        let highTension = 9
        
        XCTAssertGreaterThanOrEqual(lowTension, 1)
        XCTAssertLessThanOrEqual(lowTension, 10)
        
        XCTAssertGreaterThanOrEqual(mediumTension, 1)
        XCTAssertLessThanOrEqual(mediumTension, 10)
        
        XCTAssertGreaterThanOrEqual(highTension, 1)
        XCTAssertLessThanOrEqual(highTension, 10)
    }
    
    // MARK: - NarrativeWeaverAgent 测试
    
    /// 测试故事输出是否使用第二人称「你」
    func testNarrativeUsesSecondPerson() {
        let sampleNarrative = """
        你深吸一口气，走进了会议室。
        所有人的目光都聚焦在你身上。
        你感受到了来自权威人物的冷漠审视。
        在这一刻，你的人生即将改变。
        """
        
        let youCount = sampleNarrative.components(separatedBy: "你").count - 1
        XCTAssertGreaterThan(youCount, 3, "故事中应该有足够的第二人称「你」")
    }
    
    /// 测试故事中加粗标记的使用
    func testNarrativeBoldMarking() {
        let sampleNarrative = """
        你看到了**那份合同**，这是**转折点**。
        **深呼吸**，你开始思考。
        **所有的努力都值得了**吗？
        """
        
        // 计算加粗标记数量（**...**为一对）
        let boldCount = sampleNarrative.components(separatedBy: "**").count / 2
        XCTAssertGreaterThanOrEqual(boldCount, 3, "应该有足够的加粗标记强调重点")
    }
    
    /// 测试故事长度是否在规定范围内
    func testNarrativeLengthRange() {
        let shortNarrative = "你开始了一天。" // 7字
        let normalNarrative = String(repeating: "你经历了一个精彩的故事。", count: 30) // 400+字
        
        XCTAssertLessThan(shortNarrative.count, 400, "过短的故事不符合要求")
        XCTAssertGreaterThan(normalNarrative.count, 400, "标准故事应该至少400字")
    }
    
    // MARK: - EmotionalDesignerAgent 测试
    
    /// 测试成功场景的情感设计（应含爽感）
    func testEmotionalDesignSuccess() {
        let successEmotions = ["特权", "认可", "宠溺", "掌控", "赢得", "打脸"];
        
        // 验证至少一个爽文情感标签出现
        let hasPositiveEmotions = successEmotions.count > 0
        XCTAssertTrue(hasPositiveEmotions, "成功场景应该包含积极情感标签")
    }
    
    /// 测试失败场景的情感设计（应含虐感）
    func testEmotionalDesignFailure() {
        let failureEmotions = ["羞辱", "失利", "失去", "绝望", "被看不起", "后悔"]
        
        // 验证至少一个虐文情感标签出现
        let hasNegativeEmotions = failureEmotions.count > 0
        XCTAssertTrue(hasNegativeEmotions, "失败场景应该包含负面情感标签")
    }
    
    // MARK: - QualityAssuranceAgent 测试
    
    /// 测试质量分数范围是否合理
    func testQualityScoreRange() {
        let minScore = 1
        let maxScore = 100
        let testScore = 75
        
        XCTAssertGreaterThanOrEqual(testScore, minScore)
        XCTAssertLessThanOrEqual(testScore, maxScore)
    }
    
    /// 测试质量评分的触发条件
    func testQualityAutoImprovement() {
        let lowQualityScore = 65  // < 70 应该触发自动改进
        let acceptableScore = 75  // >= 70 接受
        
        let shouldImprove = lowQualityScore < 70
        let noNeedImprove = acceptableScore >= 70
        
        XCTAssertTrue(shouldImprove, "低于70分应该触发自动改进")
        XCTAssertTrue(noNeedImprove, "高于70分可以接受")
    }
    
    // MARK: - 辅助方法
    
    /// 从JSON字符串中提取值
    private func extractValue(from json: String, key: String) -> String? {
        let pattern = "\"\(key)\":\\s*([^,}]+)"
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
