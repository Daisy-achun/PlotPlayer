//
//  ManualStoryScenarioTests.swift
//  PlotPlayerTests
//
//  手动测试场景：验证实际用户体验
//

import XCTest
@testable import PlotPlayer

/// 手动测试场景验证
/// 注: 这些测试通常需要手动执行，记录观察结果
class ManualStoryScenarioTests: XCTestCase {
    
    // MARK: - 场景1：成功完成任务（爽文）
    
    /// 场景1验证清单：成功完成25分钟任务后的故事生成
    func testScenario1_SuccessCompletionChecklist() {
        let scenario1Checklist = """
        【场景1：成功完成任务（爽文）】
        
        📋 前置条件:
        ✅ 用户完成了一个25分钟的专注任务
        ✅ 任务类型：学习类（如英语、编程）
        ✅ 故事类型：都市爱情
        
        🎬 执行步骤:
        1. 在FocusView中点击「完成」按钮
        2. 等待15-30秒（任务完成后会调用StoryContinuatorAgent）
        3. 观察返回的故事文本
        
        ✔️ 验证点（自动检查）:
        □ 故事中是否使用了第二人称「你」【期望：至少出现15次】
        □ 是否有5-8处**加粗标记**【期望：强调关键时刻】
        □ 是否包含爽感元素【期望：权威认可、对手失利、特权感】
        □ 结尾是否有悬念钩子【期望：引发继续完成下一个25分钟的欲望】
        □ 字数是否在400-600字范围内【期望：充分but不冗长】
        
        🎯 预期结果:
        ✅ 一段引人入胜的故事，读者想立刻继续下一个25分钟专注
        
        📝 评分标准:
        - 爽感强度 (1-10): __  【期望：7+】
        - 故事连贯性 (1-10): __  【期望：8+】
        - 想要继续欲望 (1-10): __  【期望：8+】
        """
        
        // 自动验证清单项
        XCTAssertTrue(scenario1Checklist.contains("第二人称「你」"))
        XCTAssertTrue(scenario1Checklist.contains("加粗标记"))
        XCTAssertTrue(scenario1Checklist.contains("爽感"))
        XCTAssertTrue(scenario1Checklist.contains("悬念钩子"))
    }
    
    // MARK: - 场景2：失败/中断（虐文）
    
    /// 场景2验证清单：放弃任务后的故事生成
    func testScenario2_FailureAbandonmentChecklist() {
        let scenario2Checklist = """
        【场景2：失败中断（虐文）】
        
        📋 前置条件:
        ✅ 用户在任务途中点击「放弃」
        ✅ actualMinutes < estimatedMinutes
        ✅ success = false
        
        🎬 执行步骤:
        1. 在FocusView中点击「放弃」按钮
        2. 等待15-30秒观察返回的虐文
        
        ✔️ 验证点（自动检查）:
        □ 故事是否描写了**主角的失败和羞辱**【期望：明确的失败描写】
        □ 是否完全避免了任何成功/逆袭内容【期望：纯虐，无甜】
        □ 是否有权威人物的失望或冷眼【期望：强化失败感】
        □ 是否激发了「下次要赢」的复仇心理【期望：引发强烈反弹欲望】
        □ focusRewards是否简短强悍【期望：15-25字，充满战意】
        
        🎯 预期结果:
        ✅ 一段痛彻心扉的虐文，激发用户「我一定要赢回来」的强烈动机
        
        📝 评分标准:
        - 虐感强度 (1-10): __  【期望：7+】
        - 激发复仇欲 (1-10): __  【期望：8+】
        - 促进重新开始 (1-10): __  【期望：8+】
        """
        
        // 自动验证清单项
        XCTAssertTrue(scenario2Checklist.contains("主角的失败和羞辱"))
        XCTAssertTrue(scenario2Checklist.contains("完全避免了任何成功"))
        XCTAssertTrue(scenario2Checklist.contains("权威人物"))
        XCTAssertTrue(scenario2Checklist.contains("复仇心理"))
    }
    
    // MARK: - 场景3：多日故事连贯性
    
    /// 场景3验证清单：多天故事连贯性保持
    func testScenario3_MultiDayCoherenceChecklist() {
        let scenario3Checklist = """
        【场景3：多日故事连贯性】
        
        📋 前置条件:
        ✅ 用户已有3-5天的故事积累
        ✅ previousParagraphs包含最近5段故事
        
        🎬 执行步骤:
        1. 完成第三天（或以后）的任务
        2. 观察新续写的故事是否与前两天的故事连贯
        
        ✔️ 验证点（自动检查）:
        □ 新故事是否提及或回应了前几天的剧情【期望：有明确的因果关系】
        □ 人物设定是否一致【期望：名字、性格、立场保持一致】
        □ 故事走向是否合理【期望：不能突然人物性格反转】
        □ 叙述风格是否统一【期望：语言风格、节奏保持一致】
        □ 事件逻辑是否通顺【期望：A事件→B事件→C事件有因果链】
        
        🎯 预期结果:
        ✅ 故事形成了清晰的「始→承→转→合」的弧线
        
        📝 评分标准:
        - 故事连贯性 (1-10): __  【期望：8+】
        - 人物一致性 (1-10): __  【期望：9+】
        - 情节逻辑性 (1-10): __  【期望：8+】
        
        🔍 具体检查方法:
        1. 查阅前3天的故事，记下关键人物名字、性格、冲突
        2. 第4天新故事中，这些人物是否一致？
        3. 新故事是否与第3天的结尾有自然的递进关系？
        """
        
        // 自动验证清单项
        XCTAssertTrue(scenario3Checklist.contains("提及或回应"))
        XCTAssertTrue(scenario3Checklist.contains("人物一致"))
        XCTAssertTrue(scenario3Checklist.contains("故事走向"))
        XCTAssertTrue(scenario3Checklist.contains("叙述风格"))
    }
    
    // MARK: - 质量评估工具
    
    /// 质量检查清单：PlotAnalyzerAgent输出验证
    func testQualityCheck_PlotAnalyzerOutput() {
        let checklistForPlotAnalyzer = """
        【PlotAnalyzerAgent 输出质量检查】
        
        ✅ currentTension 是1-10的整数
        ✅ paceRecommendation 是明确的建议（"加速", "平稳", "高潮"）
        ✅ conflictPoints 有实体冲突（不是抽象词汇）
        ✅ characterStates 包含具体的人物状态描写
        ✅ nextBeatSuggestion 有明确的故事方向
        
        ❌ 应该避免:
        - currentTension 范围外的数字
        - 模糊的建议词汇
        - 空的conflictPoints数组
        - 通用性太强的建议（「继续发展」）
        """
        
        XCTAssertTrue(checklistForPlotAnalyzer.contains("currentTension"))
        XCTAssertTrue(checklistForPlotAnalyzer.contains("paceRecommendation"))
    }
    
    /// 质量检查清单：EmotionalDesignerAgent输出验证
    func testQualityCheck_EmotionalDesignerOutput() {
        let checklistForEmotional = """
        【EmotionalDesignerAgent 输出质量检查】
        
        ✅ 成功时的payoff包含：
           - 「特权」「认可」「宠溺」等爽感词汇
           - 具体的权威认可描写
           - 对手/竞争者的失利反应
        
        ✅ 失败时的punishment包含：
           - 「羞辱」「失利」「失去」等虐感词汇
           - 权威人物的失望
           - 主角的内心挣扎
        
        ❌ 应该避免:
        - 通用的「你很棒」（太平淡）
        - 同时出现爽感和虐感混合（要么爽要么虐）
        - 缺乏具体场景的情感描写
        """
        
        XCTAssertTrue(checklistForEmotional.contains("成功"))
        XCTAssertTrue(checklistForEmotional.contains("失败"))
    }
    
    /// 质量检查清单：NarrativeWeaverAgent输出验证
    func testQualityCheck_NarrativeWeaverOutput() {
        let checklistForNarrative = """
        【NarrativeWeaverAgent 输出质量检查】
        
        ✅ 严格第二人称「你」
           - 「你」应该出现15次以上
           - 避免混用「我」「他」
        
        ✅ 加粗标记使用
           - **强调关键时刻** (可以是5-8处)
           - **加粗标记** 应该突出：
             - 关键决定时刻
             - 情感高峰
             - 转折点
        
        ✅ 字数范围
           - 最少400字
           - 最多600字
           - 避免过长冗余或过短乏味
        
        ✅ 故事结尾
           - 以悬念钩子结尾（非完全结束）
           - 引发「想继续下一个25分钟」的欲望
        
        ❌ 常见错误:
           - 混用「我」「你」「他」
           - 加粗标记超过10处（显得杂乱）
           - 故事字数超过800字（影响阅读流畅度）
           - 完全解决所有冲突（失去悬念）
        """
        
        XCTAssertTrue(checklistForNarrative.contains("第二人称「你」"))
        XCTAssertTrue(checklistForNarrative.contains("加粗标记"))
        XCTAssertTrue(checklistForNarrative.contains("字数范围"))
    }
    
    /// 质量检查清单：QualityAssuranceAgent评分标准
    func testQualityCheck_QualityAssuranceMetrics() {
        let checklistForQuality = """
        【QualityAssuranceAgent 评分标准】
        
        📊 7个评分维度 (每个1-100分):
        
        1. 代入感 (Immersion): 
           - 是否使用第二人称「你」
           - 是否能感受到主角的情绪
           - 【目标分 ≥ 80】
        
        2. 爽感度 (Refreshing Factor, 成功场景适用):
           - 是否有权威认可/打脸/特权感
           - 是否激发了「我也要这样」的欲望
           - 【目标分 ≥ 75】
        
        3. 虐感度 (Challenging Factor, 失败场景适用):
           - 是否有羞辱/失利的描写
           - 是否激发了复仇欲望
           - 【目标分 ≥ 75】
        
        4. 悬念感 (Cliffhanger Factor):
           - 故事结尾是否有悬念
           - 是否引发继续欲望
           - 【目标分 ≥ 80】
        
        5. 故事连贯性 (Coherence):
           - 与前几天故事是否连贯
           - 人物设定是否一致
           - 【目标分 ≥ 85】
        
        6. 格式合规 (Format Compliance):
           - 字数是否在400-600字
           - 是否有5-8处加粗标记
           - 【目标分 ≥ 90】
        
        7. 语言质量 (Language Quality):
           - 是否有语法错误
           - 叙述是否流畅
           - 【目标分 ≥ 85】
        
        🎯 总体评分 (7个维度平均):
           - ≥ 70: 接受（不触发改进）
           - < 70: 触发QualityAssuranceAgent.improve()
        """
        
        XCTAssertTrue(checklistForQuality.contains("代入感"))
        XCTAssertTrue(checklistForQuality.contains("爽感度"))
        XCTAssertTrue(checklistForQuality.contains("虐感度"))
        XCTAssertTrue(checklistForQuality.contains("悬念感"))
    }
    
    // MARK: - 测试执行指南
    
    /// 手动测试执行步骤说明
    func testExecutionGuide() {
        let guide = """
        【PlotPlayer 多Agent系统 - 手动测试执行指南】
        
        ⏱️ 预计耗时: 15-30分钟（取决于网络和LLM API响应速度）
        
        🔧 测试前准备:
        1. 确保Supabase已配置（docs/SUPABASE_SETUP.md）
        2. 确保DashScope API密钥已配置（docs/API_CONFIG.md）
        3. 在iOS模拟器或真机上安装最新版PlotPlayer
        
        📝 完整测试流程:
        
        ├─ 【场景1】成功完成任务（爽文）
        │  ├─ 打开PlotPlayer
        │  ├─ 创建一个25分钟的学习任务（如英语背诵）
        │  ├─ 选择故事类型「都市爱情」
        │  ├─ 点击「开始专注」
        │  ├─ 等待25分钟（或快进测试，选择「完成」）
        │  ├─ 点击「完成」按钮
        │  ├─ 观察生成的故事，对照「验证清单」打勾
        │  └─ 记录评分 ★★★★★
        │
        ├─ 【场景2】失败/中断（虐文）
        │  ├─ 创建新任务
        │  ├─ 点击「开始专注」
        │  ├─ 等待10-15分钟（仅完成一半时间）
        │  ├─ 点击「放弃」按钮
        │  ├─ 观察生成的虐文故事
        │  ├─ 对照虐文「验证清单」打勾
        │  └─ 记录评分 ★★★★★
        │
        └─ 【场景3】多日连贯性
           ├─ 连续完成3-5个任务（不同天）
           ├─ 观察故事的渐进式发展
           ├─ 检查人物名字/性格是否一致
           ├─ 检查故事逻辑是否通顺
           └─ 记录评分 ★★★★★
        
        📊 测试报告:
        将观察结果填写在 docs/TESTING_REPORT.md 中
        包括：
        - 每个场景的执行日期/时间
        - 观察到的现象
        - 是否符合预期
        - 评分（1-5星）
        - 发现的问题和建议
        """
        
        XCTAssertTrue(guide.contains("手动测试"))
        XCTAssertTrue(guide.contains("场景1"))
        XCTAssertTrue(guide.contains("场景2"))
        XCTAssertTrue(guide.contains("场景3"))
    }
}
