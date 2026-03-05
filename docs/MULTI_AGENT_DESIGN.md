# PlotPlayer Multi-Agent 架构设计

> 为「专注羊」设计的三 Agent 协作体系：目标拆解、剧情续写、专注监控

---

## 一、整体架构图

```
┌─────────────────────────────────────────────────────────────────────────┐
│                        PlotPlayer Multi-Agent System                     │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│   ┌──────────────────┐   ┌──────────────────┐   ┌──────────────────┐  │
│   │  GoalDecomposer  │   │ StoryContinuator  │   │  FocusMonitor     │  │
│   │    目标拆解 Agent   │   │    剧情续写 Agent  │   │   专注监控 Agent   │  │
│   │                  │   │                  │   │                  │  │
│   │ • 大目标 → 里程碑  │   │ • 续写成功/失败    │   │ • 专注时长统计    │  │
│   │ • 里程碑 → 任务   │   │ • 章节过渡叙事    │   │ • 分心/中断检测   │  │
│   │ • 智能难度评估    │   │ • 奖励/惩罚文案    │   │ • 专注曲线分析   │  │
│   └────────┬─────────┘   └────────┬─────────┘   └────────┬─────────┘  │
│            │                      │                      │            │
│            └──────────────────────┼──────────────────────┘            │
│                                   │                                    │
│                          ┌────────▼────────┐                           │
│                          │  AgentOrchestrator │  ← 协调层，统一调度      │
│                          │  + Shared Context  │                           │
│                          └────────┬────────┘                           │
│                                   │                                    │
│                          ┌────────▼────────┐                           │
│                          │   StoryStore    │  ← 统一状态与持久化        │
│                          │  + FocusStats   │                           │
│                          └─────────────────┘                           │
└─────────────────────────────────────────────────────────────────────────┘
```

---

## 二、三大 Agent 详解

### 1. GoalDecomposer Agent（目标拆解 Agent）

**职责**：将用户输入的「大目标」拆解为可执行的故事里程碑与任务。

| 能力 | 描述 | 替换/增强现有 |
|------|------|----------------|
| 目标理解 | 解析用户输入，识别领域（编程/英语/健身等） | 增强 `StoryGeneratorService.detectGoalType` |
| 里程碑生成 | 将大目标拆成 6–8 个有递进关系的里程碑 | 替换 `goalMilestones` 字典 |
| 任务变体 | 为每个里程碑生成 10/25/40 分钟的任务变体 | 替换 `missionWrap` 模板 |
| 难度评估 | 根据用户历史与目标类型智能调整难度 | 新增 |

**输入**：
```swift
struct GoalDecomposerInput {
    let rawGoal: String           // 用户输入，如"3个月学会Python"
    let genre: StoryGenre
    let userLevel: Int?           // 可选，用于难度调整
}
```

**输出**：
```swift
struct GoalDecomposerOutput {
    let milestones: [GeneratedMilestone]
    let storyMeta: StoryMeta       // title, synopsis, background 等
}
```

**调用时机**：CreateView 中「AI 生成故事」时，替代 `StoryGeneratorService.generateStory()`。

---

### 2. StoryContinuator Agent（剧情续写 Agent）

**职责**：在用户完成专注任务后，续写成功/失败剧情、奖励/惩罚文案，以及章节过渡。

| 能力 | 描述 | 替换/增强现有 |
|------|------|----------------|
| 成功叙事 | 根据任务时长、难度、故事类型生成成功结局 | 替换 `urbanSuccess` 等模板 |
| 失败叙事 | 生成分心/中断后的惩罚剧情 | 替换 `urbanFailure` |
| 奖励/惩罚文案 | 生成「专注+10分钟」「好感度+10」等 | 替换 `defaultFocusRewards` |
| 章节过渡 | 任务完成后衔接下一章的开场叙述 | 增强 `processFocusReturn` 逻辑 |

**输入**：
```swift
struct StoryContinuatorInput {
    let task: Task
    let success: Bool
    let actualMinutes: Int?       // 实际专注时长（若提前完成）
    let previousParagraphs: [ReadingParagraph]  // 已有剧情，保证连贯
    let genre: StoryGenre
}
```

**输出**：
```swift
struct StoryContinuatorOutput {
    let narrative: String         // 成功/失败叙事
    let focusRewards: String      // 奖励或惩罚文案
    let nextChapterHook: String? // 可选，下一章引子
}
```

**调用时机**：FocusView 专注结束时（`completeFocus`），在 `processFocusReturn` 之前调用，用 Agent 输出替代模板文案。

---

### 3. FocusMonitor Agent（专注监控 Agent）

**职责**：监控用户专注过程，进行数据统计与分析，为游戏化与个性化提供依据。

| 能力 | 描述 | 替换/增强现有 |
|------|------|----------------|
| 专注 session 记录 | 记录每次专注的开始/结束、时长、结果 | 新增 `FocusSession` 模型 |
| 分心检测 | App 切换、后台、中断等行为（iOS 限制内可实现） | 增强 FocusView |
| 日/周/月统计 | 专注总时长、成功率、连续天数等 | 新增 `FocusStatsStore` |
| 专注曲线 | 不同时段专注效率分析 | 新增统计分析模块 |

**数据模型**：
```swift
struct FocusSession: Codable {
    let id: String
    let taskId: String
    let storyId: String
    let startedAt: Date
    let endedAt: Date
    let plannedMinutes: Int
    let actualMinutes: Int
    let success: Bool
    let interruptions: Int       // 用户点击「放弃」前的分心次数（可扩展）
}

struct FocusDailyStats: Codable {
    let date: String             // yyyy-MM-dd
    var totalMinutes: Int
    var successCount: Int
    var failCount: Int
    var streakDays: Int
}
```

**Agent 输出（统计/洞察）**：
```swift
struct FocusMonitorOutput {
    let todayMinutes: Int
    let weekTrend: [DailyFocusPoint]  // 最近 7 天
    let bestHour: Int?               // 专注效率最高时段
    let suggestion: String?           // 如"上午 9–11 点你专注力最高，建议安排难任务"
}
```

**调用时机**：
- 每次专注开始/结束时：写入 `FocusSession`
- Dashboard 加载时：汇总 `FocusDailyStats`，可选调用 Agent 生成洞察建议

---

## 三、Agent 编排层（AgentOrchestrator）

统一入口，负责：
- 选择调用哪个 Agent
- 共享上下文（当前故事、用户、任务）
- 降级策略：API 不可用时回退到模板

```swift
protocol AgentProtocol {
    associatedtype Input
    associatedtype Output
    func run(input: Input) async throws -> Output
}

final class AgentOrchestrator {
    let goalDecomposer: GoalDecomposerAgent
    let storyContinuator: StoryContinuatorAgent
    let focusMonitor: FocusMonitorAgent
    
    func decomposeGoal(_ input: GoalDecomposerInput) async -> GoalDecomposerOutput {
        do {
            return try await goalDecomposer.run(input: input)
        } catch {
            return StoryGeneratorService.fallbackGenerate(input)  // 模板降级
        }
    }
    
    func continueStory(_ input: StoryContinuatorInput) async -> StoryContinuatorOutput { ... }
    
    func getFocusInsights() async -> FocusMonitorOutput { ... }
}
```

---

## 四、实现路径建议

### 阶段一：数据层与 FocusMonitor（无 LLM）

1. 新增 `FocusSession`、`FocusDailyStats` 模型
2. 新建 `FocusStatsStore`，持久化到 UserDefaults
3. 在 `FocusView` 和 `StoryStore.recordTaskOutcome` 中写入 session
4. Dashboard 展示：今日专注、本周趋势、连续天数

### 阶段二：接入 LLM API

1. 定义 `LLMService` 协议，实现 Qwen/OpenAI 等
2. 实现 `GoalDecomposerAgent`：用 LLM 替代 `StoryGeneratorService` 的模板逻辑
3. 实现 `StoryContinuatorAgent`：用 LLM 替代 `defaultFocusRewards` 和叙事模板

### 阶段三：FocusMonitor Agent 增强

1. 利用 `FocusSession` 历史数据，调用 LLM 生成「专注洞察」建议
2. 可选：集成 Screen Time API 等（若需更细粒度分心检测，需评估隐私与审核）

---

## 五、与现有代码的集成点

| 现有模块 | 集成方式 |
|----------|----------|
| `CreateView.generateStory()` | 改为调用 `AgentOrchestrator.decomposeGoal()`，失败时回退 `StoryGeneratorService.generateStory()` |
| `StoryStore.processFocusReturn()` | 在追加 narrative 前调用 `AgentOrchestrator.continueStory()` |
| `FocusView.completeFocus()` | 在 `processFocusReturn` 前，将本次 session 写入 `FocusStatsStore` |
| `DashboardView` | 从 `FocusStatsStore` 读取统计数据，可选展示 Agent 洞察 |
| `StoryGeneratorService` | 保留为降级/离线模板，Agent 不可用时使用 |

---

## 六、技术选型建议

| 组件 | 建议 |
|------|------|
| LLM 调用 | 复用 `ImageGeneratorService` 的模式，新建 `LLMService`，从 Info.plist 读取 API Key |
| 异步 | Swift `async/await`，与现有 `AsyncTask` 一致 |
| 持久化 | `FocusSession` 用 UserDefaults；若数据量大可后续迁移 Core Data / SwiftData |
| 隐私 | 专注数据仅本地存储，不上传；若未来做云端同步需用户明确同意 |

---

## 七、已落地模块

- **StoryContinuator Agent**：已实现
  - `LLMService.swift`：DashScope 文本生成
  - `StoryContinuatorAgent.swift`：续写 prompt 与 JSON 解析
  - FocusView 集成：专注结束后异步调用，失败时回退模板
  - API Key：`Secrets.plist` 中配置 `GLM5APIKey`（智谱开放平台 open.bigmodel.cn）

## 八、下一步

1. 确认是否实现阶段一的代码（FocusSession + FocusStatsStore）  
2. 确认 LLM 提供商（Qwen/OpenAI/自建）及 API 形态  
3. 如有特定 prompt 风格（如更幽默、更严肃），可在 Agent 设计里单独标注  
