# PlotPlayer 多智能体系统 - 测试与验证指南

> **目标**：帮助你快速验证新的故事生成系统是否正常工作

---

## 🧪 单元测试建议

### 1. Agent可用性测试

创建单元测试验证每个Agent都能正确解析响应：

```swift
import XCTest

class AgentTests: XCTestCase {
    
    /// 测试PlotAnalyzerAgent能否正确解析JSON响应
    func testPlotAnalyzerParsing() async {
        let mockResponse = """
        {
            "currentTension": 7,
            "paceRecommendation": "加速",
            "conflictPoints": ["晋升竞争", "感情纠葛"],
            "characterStates": {"霸总": "冷漠测试中", "反派": "嫉妒状态"},
            "nextBeatSuggestion": "权威人物即将决策"
        }
        """
        
        // 验证JSON提取和解析
        let analysis = parsePlotAnalysis(mockResponse)
        XCTAssertNotNil(analysis)
        XCTAssertEqual(analysis?.currentTension, 7)
    }
    
    /// 测试NarrativeWeaverAgent生成的故事格式
    func testNarrativeWeaverOutput() async {
        let input = StoryContinuatorInput(
            task: mockTask,
            success: true,
            actualMinutes: 25,
            previousParagraphs: [],
            genre: .urbanRomance
        )
        
        // 调用实际Agent（需要LLM API）
        let output = await NarrativeWeaverAgent.weave(...)
        
        XCTAssertNotNil(output?.narrative)
        XCTAssertTrue(output!.narrative.contains("你"))  // 验证第二人称
        XCTAssertGreaterThan(output!.narrative.count, 400)  // 验证长度
    }
}
```

### 2. 集成测试

测试完整的7-Agent流程：

```swift
func testFullAgentOrchestration() async {
    let input = StoryContinuatorInput(
        task: Task(
            id: "test_task",
            title: "英语单词学习",
            storyContext: TaskStoryContext(
                missionBrief: "背诵50个商务英语词汇"
            ),
            estimatedMinutes: 25
        ),
        success: true,
        actualMinutes: 25,
        previousParagraphs: [
            ReadingParagraph(content: "你开始了新的一天...")
        ],
        genre: .urbanRomance
    )
    
    let output = await MultiAgentOrchestrator.generateStoryProgression(input: input)
    
    // 验证7个Agent都参与了流程
    XCTAssertNotNil(output)
    XCTAssertNotNil(output?.narrative)
    XCTAssertNotNil(output?.narrativeSummary)
    XCTAssertNotNil(output?.focusRewards)
    
    // 验证质量指标
    XCTAssertGreaterThan(output!.narrative.count, 400)
    XCTAssertLessThan(output!.narrative.count, 700)
    XCTAssertTrue(output!.narrative.contains("**"))  // 验证加粗标记
}
```

### 3. 降级机制测试

```swift
func testFallbackMechanism() async {
    // 模拟LLM API不可用
    mockLLMService.isConfigured = false
    
    let input = createTestInput()
    let output = await StoryContinuatorAgent.generate(input: input)
    
    // 即使高级流程失败，仍应返回降级方案
    XCTAssertNotNil(output)
}
```

---

## 🎯 手动测试场景

### 场景1：成功完成任务（爽文）

**前置条件**：
- 用户完成了一个25分钟的专注任务
- 任务类型：学习类（如英语、编程）
- 故事类型：都市爱情

**执行步骤**：
1. 在FocusView中点击「完成」按钮
2. 等待15-30秒任务完成后会调用StoryContinuatorAgent
3. 观察返回的故事文本

**验证点**：
- [ ] 故事中是否使用了第二人称「你」
- [ ] 是否有5-8处**加粗标记**
- [ ] 是否包含爽感（权威的认可、对手的失利等）
- [ ] 结尾是否有悬念钩子
- [ ] 字数是否在400-600字范围内

**预期结果**：
```
✅ 一段引人入胜的故事，读者想立刻继续下一个25分钟
```

---

### 场景2：失败中断（虐文）

**前置条件**：
- 用户在任务途中点击「放弃」
- actualMinutes < estimatedMinutes
- success = false

**执行步骤**：
1. 在FocusView中点击「放弃」按钮
2. 等待15-30秒观察返回的虐文

**验证点**：
- [ ] 故事是否描写了**主角的失败和羞辱**
- [ ] 是否完全避免了任何成功/逆袭内容
- [ ] 是否有权威人物的失望或冷眼
- [ ] 是否激发了「下次要赢」的复仇心理
- [ ] focusRewards是否简短强悍（15-25字）

**预期结果**：
```
✅ 一段痛彻心扉的虐文，激发用户「我一定要赢回来」的强烈动机
```

---

### 场景3：多日故事连贯性

**前置条件**：
- 用户已有3-5天的故事积累
- previousParagraphs包含最近5段故事

**执行步骤**：
1. 完成第三天的任务
2. 观察新续写的故事是否与前两天的故事连贯

**验证点**：
- [ ] 新故事是否提及或回应了前两天的剧情
- [ ] 人物设定是否一致（名字、性格、立场）
- [ ] 故事走向是否合理（不能突然人物性格反转）
- [ ] 叙述风格是否统一

**预期结果**：
```
✅ 故事形成了清晰的「始→承→转→合」的弧线
```

---

## 📊 质量检查清单

### 对每个Agent的输出进行抽查

#### PlotAnalyzerAgent 输出检查

```swift
let analysis = PlotAnalyzerOutput
// ✅ currentTension 是1-10的整数
XCTAssertGreaterThanOrEqual(analysis.currentTension, 1)
XCTAssertLessThanOrEqual(analysis.currentTension, 10)

// ✅ paceRecommendation 是明确的建议
XCTAssertTrue(["加速", "平稳", "高潮"].contains(analysis.paceRecommendation))

// ✅ conflictPoints 有实体冲突（不是抽象词汇）
for conflict in analysis.conflictPoints {
    XCTAssertGreaterThan(conflict.count, 3)  // 不能太抽象
}
```

#### EmotionalDesignerAgent 输出检查

```swift
let emotional = EmotionalDesignOutput
// ✅ 成功时有「特权」和「打脸」
if success {
    XCTAssertTrue(emotional.payoffOrPunishment.contains("特权") || 
                  emotional.payoffOrPunishment.contains("认可") ||
                  emotional.payoffOrPunishment.contains("宠溺"))
}

// ✅ 失败时有「痛感」和「失去」
if !success {
    XCTAssertTrue(emotional.payoffOrPunishment.contains("羞辱") ||
                  emotional.payoffOrPunishment.contains("失利") ||
                  emotional.payoffOrPunishment.contains("失去"))
}
```

#### NarrativeWeaverAgent 输出检查

```swift
let narrative = StoryContinuatorOutput
// ✅ 严格第二人称「你」
let youCount = narrative.narrative.components(separatedBy: "你").count - 1
XCTAssertGreaterThan(youCount, 10)  // 至少出现10次「你」

// ✅ 加粗标记标准
let boldCount = narrative.narrative.components(separatedBy: "**").count / 2
XCTAssertGreaterThanOrEqual(boldCount, 5)  // 至少5处加粗

// ✅ 字数在范围内
XCTAssertGreaterThan(narrative.narrative.count, 400)
XCTAssertLessThan(narrative.narrative.count, 700)
```

#### QualityAssuranceAgent 输出检查

```swift
let quality = QualityAssessmentOutput
// ✅ 总分合理（1-100）
XCTAssertGreaterThanOrEqual(quality.score, 1)
XCTAssertLessThanOrEqual(quality.score, 100)

// ✅ 若低于70分，应有改进建议
if quality.score < 70 {
    XCTAssertGreaterThan(quality.improvements.count, 0)
}

// ✅ 问题和改进建议应该是具体的
for issue in quality.issues {
    XCTAssertGreaterThan(issue.count, 5)  // 不能太短
}
```

---

## 📈 性能监控

### 响应时间基准

在测试中记录各Agent的耗时：

```swift
let startTime = Date()

let output = await MultiAgentOrchestrator.generateStoryProgression(input)

let duration = Date().timeIntervalSince(startTime)
print("⏱️ 总耗时: \(Int(duration))秒")
print("  - PlotAnalyzer: ~2秒")
print("  - EmotionalDesigner: ~2秒")
print("  - SceneDetail: ~2秒")
print("  - DialogueMaster: ~2秒")
print("  - ImmersionEnhancer: ~2秒")
print("  - NarrativeWeaver: ~3秒")
print("  - QualityAssurance: ~3秒")
print("  - 总计: ~17秒（网络延迟±10秒）")
```

**预期范围**：15-35秒（取决于LLM API响应速度）

### Token消耗估计

```swift
let totalTokens = 
    800 +    // PlotAnalyzer
    1000 +   // EmotionalDesigner
    1000 +   // SceneDetail
    1000 +   // DialogueMaster
    1200 +   // ImmersionEnhancer
    2500 +   // NarrativeWeaver
    2500     // QualityAssurance
= ~10000 tokens per story

// 成本：约0.1-0.2元/条故事（取决于模型定价）
```

---

## 🔍 常见问题排查

### Q: 某个Agent返回NULL怎么办？

**症状**：整个流程失败，返回nil

**原因**：
1. LLM API不可用
2. API返回的JSON格式不标准
3. 网络超时

**解决**：
```swift
// 查看错误日志
if let advancedOutput = await MultiAgentOrchestrator.generateStoryProgression(input) {
    print("✅ 高级流程成功")
} else {
    print("❌ 高级流程失败，已自动降级")
    // 自动使用fallbackContinuation
}
```

### Q: 故事质量分数很低（<60）怎么办？

**症状**：QualityAssuranceAgent返回低分

**原因**：
- Agent没有正确理解需求
- Prompt不清楚
- LLM本身的表现不稳定

**解决**：
1. 查看 `QualityAssessment.issues` 了解具体问题
2. 微调相应Agent的Prompt
3. 增加maxRetries进行改进

```swift
// 在QualityAssuranceAgent中
let quality = await QualityAssuranceAgent.evaluate(
    output: finalNarrative,
    input: input,
    maxRetries: 2  // 从1改为2，增加改进机会
)
```

### Q: 故事中缺少第二人称「你」怎么办？

**症状**：narrative中大量使用「主角」「他」等第三人称

**原因**：NarrativeWeaver的Prompt没有充分强调

**解决**：增强Prompt中的第二人称约束

```swift
// 在NarrativeWeaverAgent的buildSystemPrompt中
let personPrompt = """
【严格的第二人称约束】
✅ 正确：「你看到办公室的门推开了。」
❌ 错误：「办公室的门被推开了。」
❌ 错误：「主角看到开门了。」
❌ 错误：「他看到门开了。」

全文必须让读者感到「我就是故事的主角」。
没有「主角」「他」「女主」等词汇，只有「你」。
"""
```

### Q: 故事太长或太短怎么办？

**症状**：narrative < 300字 或 > 700字

**原因**：NarrativeWeaver没有遵守字数约束

**解决**：直接在Prompt中设定更强烈的约束

```swift
let prompt = """
字数要求：必须在 450-550 字之间。
不能更短也不能更长。
过短则显得平淡，过长则显得拖沓。
"""
```

---

## 📋 完整的测试清单

### 部署前必做

- [ ] 所有单元测试通过（Agent解析、集成测试）
- [ ] 手动测试场景1（成功爽文）通过
- [ ] 手动测试场景2（失败虐文）通过
- [ ] 手动测试场景3（多日连贯性）通过
- [ ] 质量检查清单全部验证
- [ ] 性能监控数据在预期范围内
- [ ] API成本评估已确认
- [ ] 错误处理和降级机制已验证

### 灰度发布建议

1. **第一阶段**（1%用户）：
   - 观察Agent流程是否稳定
   - 监控API调用成功率
   - 收集初步质量反馈

2. **第二阶段**（10%用户）：
   - 扩大样本量
   - 收集大量质量评分数据
   - 识别常见的低分Pattern

3. **第三阶段**（100%用户）：
   - 全量发布
   - 持续监控用户留存率和阅读时长
   - 定期优化Prompt

---

## 🎓 深度学习资源

如果想深入理解系统，推荐：

1. **代码审查**：
   - 逐行审查 `MultiAgentOrchestrator.swift` 的7个Agent
   - 理解JSON解析逻辑
   - 学习Prompt设计模式

2. **LLM知识**：
   - 学习Chain-of-Thought Prompting
   - 理解Temperature和MaxTokens的含义
   - 了解JSON Schema约束

3. **测试驱动开发**：
   - 用TDD方式为每个Agent编写测试
   - 使用Mock数据验证解析逻辑
   - 建立性能基准

---

**下一步**：选择一个测试场景开始验证！ 🚀

