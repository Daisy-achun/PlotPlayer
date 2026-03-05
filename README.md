# PlotPlayer（专注羊）

由 **quest-life-schedule** 迁移的 iOS 原生应用，使用 Swift + SwiftUI 开发，可上架 App Store。

## 功能概览

- **首页（Dashboard）**：角色状态、今日任务、今日专注、快速开始/继续任务
- **新建冒险（Create）**：设定大目标 → 选择故事类型（都市爱情/武侠/魔法学院/历史穿越）→ 模板生成故事宇宙 → 开场预览 → 开始阅读
- **故事（Story Reading）**：阅读式推进剧情、章节段落、任务选项（10/25/40 分钟）、奖励/惩罚展示
- **任务中心（Tasks）**：按类型筛选、展开查看任务简报、进入专注
- **专注（Focus）**：准备 → 倒计时 → 成功/失败结算，支持提前完成与放弃确认；完成后可继续阅读或返回首页

## 技术说明

- **无网络依赖**：故事生成使用内置模板引擎（`StoryGeneratorService`），无需 API Key，适合直接上架。
- **本地持久化**：故事状态通过 `UserDefaults` 保存（与 Web 版 localStorage 行为一致）。
- **架构**：`StoryStore`（`@Observable`）全局状态，各页面通过 `@Environment(StoryStore.self)` 注入。

## 运行与上架

1. 用 Xcode 打开 `PlotPlayer.xcodeproj`。
2. 选择目标设备或模拟器，运行（⌘R）。
3. 上架 App Store：配置签名与证书 → Archive → Distribute App → App Store Connect。

## 项目结构

```
PlotPlayer/
├── PlotPlayerApp.swift      # 入口，注入 StoryStore
├── ContentView.swift        # Tab 导航（首页/故事/任务/新建）
├── Models/
│   └── StoryTypes.swift     # 类型定义（Task、StoryUniverse、GeneratedStory 等）
├── Store/
│   ├── StoryState.swift     # 可编码状态结构
│   └── StoryStore.swift     # 状态管理与持久化
├── Services/
│   └── StoryGeneratorService.swift  # 模板故事生成（无网络）
├── Data/
│   └── MockData.swift       # 模拟用户、任务、里程碑
└── Views/
    ├── Theme.swift          # 颜色与圆角
    ├── DashboardView.swift
    ├── CreateView.swift
    ├── StoryReadingView.swift
    ├── TasksView.swift
    └── FocusView.swift
```

## 后续可选扩展

- 在设置中配置 **Qwen/OpenAI API Key**，接入真实 AI 生成与续写（需自行处理密钥安全与隐私政策）。
- 接入 **文生图** 接口，为「开场」提供地点插画（参考 quest-life-schedule 的 `imageGenerator`）。
