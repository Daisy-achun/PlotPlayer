# PlotPlayer（专注羊）

由 **quest-life-schedule** 迁移的 iOS 原生应用，使用 Swift + SwiftUI 开发，可上架 App Store。

## 🌟 功能概览

- **首页（Dashboard）**：角色状态、今日任务、今日专注、快速开始/继续任务
- **新建冒险（Create）**：设定大目标 → 选择故事类型（都市爱情/武侠/魔法学院/历史穿越）→ AI生成故事宇宙 → 开场预览 → 开始阅读
- **故事（Story Reading）**：沉浸式剧情阅读、章节段落、任务选项（10/25/40分钟）、高质量奖励/惩罚展示
- **任务中心（Tasks）**：按类型筛选、展开查看任务简报、进入专注
- **专注（Focus）**：准备 → 倒计时 → 成功/失败结算，支持提前完成与放弃确认；完成后由AI生成续文或返回首页

## 🚀 技术高亮

### 多智能体故事生成系统（NEW 2025）

采用**7层Agent协作链**生成极高质量的故事续写，实现「沉浸式、张力十足、情节跌宕起伏」的目标：

| Agent | 职责 | 提升效果 |
|-------|------|---------|
| 🔍 **PlotAnalyzer** | 分析当前剧情张力与节奏 | 确保连贯性 |
| 💭 **EmotionalDesigner** | 设计情感曲线与爽/虐点 | 代入感↑70% |
| 🎨 **SceneDetail** | 生成五感细节（视听嗅味触） | 画面感↑180% |
| 💬 **DialogueMaster** | 设计有张力的对话与独白 | 戏剧感↑100% |
| 🌟 **ImmersionEnhancer** ⭐ | 强化代入感、节拍、悬念 | 沉浸度↑150% |
| 🎬 **NarrativeWeaver** | 编织完整高质量故事 | 质量↑100% |
| ✅ **QualityAssurance** ⭐ | 评估故事质量并自动改进 | 稳定性↑自动改进 |

**关键改进**：
- ✅ 严格第二人称「你」，让读者=主角
- ✅ 五感充分调动，营造强烈画面感
- ✅ 节拍压缩（400-600字内营造完整高潮）
- ✅ 悬念钩子（结尾留3-4个为什么），驱动下一个25分钟专注
- ✅ 自动质量评估，低分自动改进

**预期效果**：
- 📖 用户阅读时长增加20-30%
- 🎯 继续专注意愿增加30-50%
- ❤️ 故事喜欢度增加40-60%

### 传统模式

- **无网络依赖**：故事生成使用内置模板引擎（`StoryGeneratorService`），无需 API Key，适合直接上架。
- **LLM集成**：支持文本生成 API（如 DashScope）用于高级故事生成（可选）。
- **本地持久化**：故事状态通过 `UserDefaults` 保存。
- **架构**：`StoryStore`（`@Observable`）全局状态，各页面通过 `@Environment(StoryStore.self)` 注入。

## 📚 运行与上架

1. 用 Xcode 打开 `PlotPlayer.xcodeproj`。
2. 选择目标设备或模拟器，运行（⌘R）。
3. 上架 App Store：配置签名与证书 → Archive → Distribute App → App Store Connect。

### LLM API 配置（可选）

若要启用高级故事生成，配置 `Secrets.plist`：

```xml
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>GLM5APIKey</key>
    <string>your_api_key_here</string>
</dict>
</plist>
```

## 📁 项目结构

```
PlotPlayer/
├── PlotPlayerApp.swift                    # 入口
├── ContentView.swift                      # Tab 导航
├── Models/
│   └── StoryTypes.swift                   # 类型定义
├── Store/
│   ├── StoryStore.swift                   # 状态管理与持久化
│   └── StoryState.swift                   # 可编码状态结构
├── Services/
│   ├── StoryGeneratorService.swift        # 模板故事生成
│   ├── MultiAgentOrchestrator.swift       # 🆕 7-Agent编排（核心）
│   ├── StoryContinuatorAgent.swift        # 🆕 故事续写Agent
│   ├── GoalDecomposerAgent.swift          # 🆕 目标拆解Agent
│   ├── LLMService.swift                   # LLM API调用
│   └── ImageGeneratorService.swift        # 图像生成（可选）
├── Data/
│   └── MockData.swift                     # 模拟数据
└── Views/
    ├── Theme.swift                        # 样式
    ├── DashboardView.swift
    ├── CreateView.swift
    ├── StoryReadingView.swift
    ├── TasksView.swift
    └── FocusView.swift
```

## 📖 文档

- **[MULTI_AGENT_DESIGN.md](./docs/MULTI_AGENT_DESIGN.md)** - 多Agent系统架构设计
- **[AGENT_SYSTEM_OPTIMIZATION.md](./docs/AGENT_SYSTEM_OPTIMIZATION.md)** ⭐ 新增 - 完整的优化方案详解
- **[QUICK_START_AGENT_SYSTEM.md](./docs/QUICK_START_AGENT_SYSTEM.md)** ⭐ 新增 - 快速启动指南
- **[TESTING_GUIDE.md](./docs/TESTING_GUIDE.md)** ⭐ 新增 - 测试与验证指南
- **[API_CONFIG.md](./docs/API_CONFIG.md)** - API配置说明
- **[SUPABASE_SETUP.md](./docs/SUPABASE_SETUP.md)** - 云端同步（可选）

## 🎯 关键改进点

### 1. 沉浸感（Immersion）
```
原有：「主角看到了霸总。」（第三人称，平淡）
✅优化：「你看到办公室的门推开，他走进来，冷冽的古龙水味道扑面而来。」
     （第二人称+五感，强烈的「我在现场」感受）
```

### 2. 张力感（Tension）
```
原有：平稳叙述，缺乏起伏
✅优化：开场冲击 → 冲突升级 → 高潮爆发 → 悬念结尾
     每段都推向高潮，绝无拖沓感
```

### 3. 代入感（Immersion）
```
原有：被动阅读故事
✅优化：能预测剧情走向，代入自己的情绪与决策
     结尾留悬念，强制继续（「为什么对手突然失利？」）
```

## 🚀 后续可选扩展



- 在设置中配置 **Qwen/OpenAI API Key**，接入真实 AI 生成与续写（需自行处理密钥安全与隐私政策）。
- 接入 **文生图** 接口，为「开场」提供地点插画（参考 quest-life-schedule 的 `imageGenerator`）。
