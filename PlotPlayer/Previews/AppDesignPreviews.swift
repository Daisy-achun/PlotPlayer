//
//  AppDesignPreviews.swift
//  PlotPlayer
//
//  App效果图预览 - 包含所有关键界面的设计预览
//

import SwiftUI

// MARK: - 1. 仪表盘首页
struct DashboardPreview: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // 顶部用户信息
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("早上好，小明 👋")
                            .font(.title2.bold())
                        Text("今天是专注的好日子")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    Button {

                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                            .foregroundStyle(.blue)
                    }
                }
                .padding()

                // 当前目标卡片
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("🎯 当前目标")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            Text("雅思7分")
                                .font(.headline)
                        }
                        Spacer()
                        Text("65%")
                            .font(.title.bold())
                            .foregroundStyle(.blue)
                    }

                    ProgressView(value: 0.65)
                        .tint(.blue)

                    HStack(spacing: 16) {
                        Label("13/20 任务", systemImage: "checkmark.circle.fill")
                            .font(.caption)
                        Label("剩余7天", systemImage: "clock.fill")
                            .font(.caption)
                    }
                    .foregroundStyle(.secondary)
                }
                .padding()
                .background(.white)
                .cornerRadius(16)
                .shadow(color: .black.opacity(0.05), radius: 5, y: 2)
                .padding(.horizontal)

                // 即将解锁的奖励
                VStack(alignment: .leading, spacing: 12) {
                    Text("🏆 即将解锁")
                        .font(.headline)
                        .padding(.horizontal)

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 12) {
                            RewardPreviewCard(
                                title: "AirPods Pro",
                                progress: 0.8,
                                icon: "waveform",
                                color: .blue
                            )
                            RewardPreviewCard(
                                title: "周末旅行",
                                progress: 0.5,
                                icon: "airplane",
                                color: .green
                            )
                            RewardPreviewCard(
                                title: "美食大餐",
                                progress: 0.3,
                                icon: "fork.knife",
                                color: .orange
                            )
                        }
                        .padding(.horizontal)
                    }
                }

                // 今日专注时段
                VStack(alignment: .leading, spacing: 12) {
                    Text("📅 今日日程")
                        .font(.headline)
                        .padding(.horizontal)

                    VStack(spacing: 8) {
                        ScheduleSlotCard(
                            time: "09:00 - 09:25",
                            title: "听力练习",
                            status: .completed
                        )
                        ScheduleSlotCard(
                            time: "10:00 - 10:25",
                            title: "阅读理解",
                            status: .inProgress
                        )
                        ScheduleSlotCard(
                            time: "14:00 - 14:25",
                            title: "写作训练",
                            status: .pending
                        )
                        ScheduleSlotCard(
                            time: "16:00 - 16:25",
                            title: "口语练习",
                            status: .pending
                        )
                    }
                    .padding(.horizontal)
                }

                // 本周专注统计
                VStack(alignment: .leading, spacing: 12) {
                    Text("📊 本周统计")
                        .font(.headline)
                        .padding(.horizontal)

                    HStack(spacing: 12) {
                        StatCard(title: "专注时长", value: "6.5h", icon: "clock.fill", color: .blue)
                        StatCard(title: "完成任务", value: "12", icon: "checkmark.circle.fill", color: .green)
                        StatCard(title: "连续天数", value: "7天", icon: "flame.fill", color: .orange)
                    }
                    .padding(.horizontal)
                }
            }
        }
        .background(Color(UIColor.systemGroupedBackground))
    }
}

// MARK: - 2. 目标拆解结果展示
struct GoalDecompositionPreview: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // 顶部导航
                HStack {
                    Button {

                    } label: {
                        Image(systemName: "chevron.left")
                            .font(.title3)
                            .foregroundStyle(.primary)
                    }

                    VStack(alignment: .leading, spacing: 2) {
                        Text("体验校园爱情、甜宠日常")
                            .font(.headline)
                        Text("AI为你生成的专属故事宇宙")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }

                    Spacer()

                    Button {

                    } label: {
                        HStack(spacing: 4) {
                            Image(systemName: "arrow.clockwise")
                            Text("重新生成")
                                .font(.caption)
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(.blue.opacity(0.1))
                        .foregroundStyle(.blue)
                        .cornerRadius(16)
                    }
                }
                .padding()

                // 故事信息卡片
                VStack(alignment: .leading, spacing: 16) {
                    Text("《校园甜宠：双向暗恋成真》")
                        .font(.title2.bold())

                    HStack(spacing: 8) {
                        Text("#校园爱情")
                            .font(.caption)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 4)
                            .background(.blue.opacity(0.1))
                            .foregroundStyle(.blue)
                            .cornerRadius(12)
                        Text("#甜宠日常")
                            .font(.caption)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 4)
                            .background(.pink.opacity(0.1))
                            .foregroundStyle(.pink)
                            .cornerRadius(12)
                    }

                    infoRow(icon: "person.fill", title: "主角", value: "林晓月")
                    infoRow(icon: "location.fill", title: "场景", value: "大学校园")

                    VStack(alignment: .leading, spacing: 8) {
                        Text("故事简介")
                            .font(.subheadline.bold())
                        Text("大二学生林晓月暗恋同系的校草顾寒沉，却因为自卑一直不敢表白。在一次偶然的图书馆偶遇中...")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .lineLimit(3)
                    }
                }
                .padding()
                .background(.white)
                .cornerRadius(16)
                .shadow(color: .black.opacity(0.05), radius: 5, y: 2)
                .padding(.horizontal)

                // 故事进度
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Text("第一章 风暴前夕")
                            .font(.headline)
                        Spacer()
                        Text("1/6")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }

                    ProgressView(value: 0, total: 1)
                        .tint(.blue)

                    HStack(spacing: 8) {
                        Image(systemName: "target")
                            .foregroundStyle(.blue)
                        Text("图书馆偶遇")
                            .font(.subheadline)
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(.blue.opacity(0.1))
                    .cornerRadius(8)
                }
                .padding()
                .background(.white)
                .cornerRadius(16)
                .shadow(color: .black.opacity(0.05), radius: 5, y: 2)
                .padding(.horizontal)

                // 任务列表
                VStack(alignment: .leading, spacing: 16) {
                    Text("故事任务")
                        .font(.headline)
                        .padding(.horizontal)

                    TaskCardPreview(
                        title: "初次相遇",
                        chapter: "第一章",
                        status: "进行中",
                        isCurrent: true
                    )
                    TaskCardPreview(
                        title: "关系升温",
                        chapter: "第二章",
                        status: "待解锁",
                        isCurrent: false
                    )
                    TaskCardPreview(
                        title: "意外发现",
                        chapter: "第三章",
                        status: "待解锁",
                        isCurrent: false
                    )
                }
                .padding(.bottom)
            }
        }
        .background(Color(UIColor.systemGroupedBackground))
    }

    private func infoRow(icon: String, title: String, value: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.caption)
                .foregroundStyle(.secondary)
                .frame(width: 20)
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
            Spacer()
            Text(value)
                .font(.caption)
                .foregroundStyle(.primary)
        }
    }
}

// MARK: - 3. 奖励设置界面
struct RewardSetupPreview: View {
    @State private var selectedTab = 0
    @State private var rewardTitle = ""
    @State private var rewardCost = ""

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // 标题
                VStack(alignment: .leading, spacing: 8) {
                    Text("设置目标奖励")
                        .font(.title2.bold())
                    Text("为自己设定合适的奖励，让目标更有动力")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .padding()

                // 标签页
                Picker("", selection: $selectedTab) {
                    Text("最终奖励").tag(0)
                    Text("阶段奖励").tag(1)
                }
                .pickerStyle(.segmented)
                .padding(.horizontal)

                if selectedTab == 0 {
                    grandRewardSection
                } else {
                    milestoneRewardSection
                }

                Spacer()
                    .frame(height: 80)

                Button {

                } label: {
                    Text("保存奖励设置")
                        .font(.headline)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(.blue)
                        .cornerRadius(12)
                }
                .padding()
            }
        }
        .background(Color(UIColor.systemGroupedBackground))
    }

    private var grandRewardSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            // 奖励预览卡片
            VStack(spacing: 16) {
                Image(systemName: "gift.fill")
                    .font(.system(size: 60))
                    .foregroundStyle(.blue)

                Text("完成目标后的奖励")
                    .font(.headline)

                VStack(spacing: 12) {
                    HStack {
                        Text("奖励名称")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .frame(width: 80, alignment: .leading)
                        TextField("例如：AirPods Pro", text: $rewardTitle)
                            .textFieldStyle(.roundedBorder)
                    }

                    HStack {
                        Text("预估成本")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .frame(width: 80, alignment: .leading)
                        TextField("¥0", text: $rewardCost)
                            .textFieldStyle(.roundedBorder)
                            .keyboardType(.decimalPad)
                    }
                }
                .padding(.top)
            }
            .padding()
            .background(.white)
            .cornerRadius(16)
            .shadow(color: .black.opacity(0.05), radius: 5, y: 2)

            // 奖励类型选择
            VStack(alignment: .leading, spacing: 12) {
                Text("奖励类型")
                    .font(.headline)

                LazyVGrid(columns: [
                    GridItem(.flexible()),
                    GridItem(.flexible()),
                    GridItem(.flexible())
                ], spacing: 12) {
                    RewardTypeButton(icon: "shoppingbag", title: "物质", color: .blue)
                    RewardTypeButton(icon: "star.fill", title: "体验", color: .purple)
                    RewardTypeButton(icon: "gamecontroller", title: "数字", color: .green)
                    RewardTypeButton(icon: "trophy.fill", title: "成就", color: .orange)
                    RewardTypeButton(icon: "heart.fill", title: "自我", color: .pink)
                    RewardTypeButton(icon: "sparkles", title: "自定义", color: .gray)
                }
            }
            .padding()
            .background(.white)
            .cornerRadius(16)
        }
        .padding()
    }

    private var milestoneRewardSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("设置阶段性奖励")
                .font(.headline)

            VStack(spacing: 12) {
                MilestoneRewardRow(progress: "30%", reward: "一杯奶茶")
                MilestoneRewardRow(progress: "50%", reward: "看电影")
                MilestoneRewardRow(progress: "80%", reward: "购物")
                MilestoneRewardRow(progress: "100%", reward: "🎉 最终奖励")
            }
            .padding()
            .background(.white)
            .cornerRadius(16)
        }
        .padding()
    }
}

// MARK: - 4. 日程规划界面
struct SchedulePlannerPreview: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // 标题与操作
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("📅 日程规划")
                            .font(.title2.bold())
                        Text("2024年3月6日 星期三")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    Button {

                    } label: {
                        HStack(spacing: 4) {
                            Image(systemName: "wand.and.rays")
                            Text("智能生成")
                                .font(.caption)
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(.blue.opacity(0.1))
                        .foregroundStyle(.blue)
                        .cornerRadius(16)
                    }
                }
                .padding()

                // 日历条
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        DayCard(date: "3/4", weekday: "一", isSelected: false)
                        DayCard(date: "3/5", weekday: "二", isSelected: false)
                        DayCard(date: "3/6", weekday: "三", isSelected: true)
                        DayCard(date: "3/7", weekday: "四", isSelected: false)
                        DayCard(date: "3/8", weekday: "五", isSelected: false)
                        DayCard(date: "3/9", weekday: "六", isSelected: false)
                        DayCard(date: "3/10", weekday: "日", isSelected: false)
                    }
                    .padding(.horizontal)
                }

                // 时间轴
                VStack(alignment: .leading, spacing: 0) {
                    TimelineSlot(
                        time: "08:00",
                        content: "起床洗漱",
                        type: .routine
                    )
                    TimelineSlot(
                        time: "09:00",
                        content: "📚 雅思听力练习",
                        type: .focus
                    )
                    TimelineSlot(
                        time: "09:30",
                        content: "休息 💆",
                        type: .rest
                    )
                    TimelineSlot(
                        time: "10:00",
                        content: "📖 阅读理解训练",
                        type: .focus
                    )
                    TimelineSlot(
                        time: "10:30",
                        content: "休息 🚶",
                        type: .rest
                    )
                    TimelineSlot(
                        time: "11:00",
                        content: "✍️ 写作练习",
                        type: .focus
                    )
                    TimelineSlot(
                        time: "12:00",
                        content: "🍱 午餐休息",
                        type: .routine
                    )
                    TimelineSlot(
                        time: "14:00",
                        content: "🎯 口语练习",
                        type: .focus
                    )
                    TimelineSlot(
                        time: "14:30",
                        content: "休息 ☕",
                        type: .rest
                    )
                    TimelineSlot(
                        time: "15:00",
                        content: "📝 模拟测试",
                        type: .focus
                    )
                }
                .padding(.horizontal)

                // 底部统计
                HStack(spacing: 16) {
                    DailyStat(label: "专注时段", value: "5", color: .blue)
                    DailyStat(label: "总时长", value: "2.5h", color: .green)
                    DailyStat(label: "完成", value: "0/5", color: .orange)
                }
                .padding()
                .background(.white)
                .cornerRadius(16)
                .padding(.horizontal)
            }
        }
        .background(Color(UIColor.systemGroupedBackground))
    }
}

// MARK: - 5. 进度追踪界面
struct ProgressTrackingPreview: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // 标题
                VStack(alignment: .leading, spacing: 8) {
                    Text("📊 进度追踪")
                        .font(.title2.bold())
                    Text("雅思7分 - 目标进度")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .padding()

                // 总体进度卡片
                VStack(spacing: 16) {
                    ZStack {
                        Circle()
                            .stroke(.gray.opacity(0.2), lineWidth: 20)
                            .frame(width: 150, height: 150)

                        Circle()
                            .trim(from: 0, to: 0.65)
                            .stroke(
                                .blue,
                                style: StrokeStyle(lineWidth: 20, lineCap: .round)
                            )
                            .frame(width: 150, height: 150)
                            .rotationEffect(.degrees(-90))

                        VStack(spacing: 4) {
                            Text("65%")
                                .font(.title.bold())
                            Text("已完成")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }

                    HStack(spacing: 24) {
                        VStack(spacing: 4) {
                            Text("13/20")
                                .font(.title3.bold())
                            Text("完成任务")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        VStack(spacing: 4) {
                            Text("2/6")
                                .font(.title3.bold())
                            Text("完成阶段")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        VStack(spacing: 4) {
                            Text("7天")
                                .font(.title3.bold())
                            Text("预计剩余")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
                .padding()
                .background(.white)
                .cornerRadius(16)
                .shadow(color: .black.opacity(0.05), radius: 5, y: 2)
                .padding(.horizontal)

                // 里程碑进度
                VStack(alignment: .leading, spacing: 12) {
                    Text("里程碑进度")
                        .font(.headline)
                        .padding(.horizontal)

                    VStack(spacing: 0) {
                        MilestoneProgressItem(
                            title: "第一阶段：基础入门",
                            status: .completed
                        )
                        Divider()
                        MilestoneProgressItem(
                            title: "第二阶段：技能提升",
                            status: .inProgress
                        )
                        Divider()
                        MilestoneProgressItem(
                            title: "第三阶段：强化训练",
                            status: .locked
                        )
                        Divider()
                        MilestoneProgressItem(
                            title: "第四阶段：冲刺阶段",
                            status: .locked
                        )
                    }
                    .background(.white)
                    .cornerRadius(16)
                    .padding(.horizontal)
                }

                // 本周专注热力图
                VStack(alignment: .leading, spacing: 12) {
                    Text("本周专注记录")
                        .font(.headline)
                        .padding(.horizontal)

                    HStack(spacing: 8) {
                        ForEach(0..<7) { i in
                            HeatmapDay(
                                day: ["一", "二", "三", "四", "五", "六", "日"][i],
                                hours: [4, 5, 3, 6, 4, 0, 0][i]
                            )
                        }
                    }
                    .padding()
                    .background(.white)
                    .cornerRadius(16)
                    .padding(.horizontal)
                }

                // 奖励倒计时
                VStack(alignment: .leading, spacing: 12) {
                    Text("🎁 距离奖励解锁")
                        .font(.headline)
                        .padding(.horizontal)

                    VStack(spacing: 12) {
                        RewardCountdown(
                            title: "周末旅行",
                            current: 50,
                            target: 80,
                            unit: "个任务"
                        )
                        RewardCountdown(
                            title: "AirPods Pro",
                            current: 13,
                            target: 20,
                            unit: "个任务"
                        )
                    }
                    .padding(.horizontal)
                }
            }
        }
        .background(Color(UIColor.systemGroupedBackground))
    }
}

// MARK: - Supporting Views

struct RewardPreviewCard: View {
    let title: String
    let progress: Double
    let icon: String
    let color: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(color)
                .frame(width: 40, height: 40)
                .background(color.opacity(0.1))
                .cornerRadius(10)

            Text(title)
                .font(.caption)
                .foregroundStyle(.primary)

            ProgressView(value: progress)
                .tint(color)

            Text("\(Int(progress * 100))%")
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .frame(width: 100)
        .padding()
        .background(.white)
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.05), radius: 3, y: 2)
    }
}

struct ScheduleSlotCard: View {
    let time: String
    let title: String
    let status: SlotStatus

    enum SlotStatus {
        case completed, inProgress, pending
    }

    var body: some View {
        HStack(spacing: 12) {
            Text(time)
                .font(.caption)
                .foregroundStyle(.secondary)
                .frame(width: 100, alignment: .leading)

            Circle()
                .fill(statusColor)
                .frame(width: 8, height: 8)

            Text(title)
                .font(.subheadline)
                .strikethrough(status == .completed)
                .foregroundStyle(status == .completed ? .secondary : .primary)

            Spacer()

            if status == .completed {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundStyle(.green)
            } else if status == .inProgress {
                Text("进行中")
                    .font(.caption)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(.blue.opacity(0.1))
                    .foregroundStyle(.blue)
                    .cornerRadius(8)
            }
        }
        .padding()
        .background(.white)
        .cornerRadius(12)
    }

    var statusColor: Color {
        switch status {
        case .completed: return .green
        case .inProgress: return .blue
        case .pending: return .gray.opacity(0.3)
        }
    }
}

struct StatCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(color)
            Text(value)
                .font(.headline)
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(.white)
        .cornerRadius(12)
    }
}

struct TaskCardPreview: View {
    let title: String
    let chapter: String
    let status: String
    let isCurrent: Bool

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: isCurrent ? "play.circle.fill" : "lock.circle.fill")
                .font(.title2)
                .foregroundStyle(isCurrent ? .blue : .gray)

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.subheadline.bold())
                Text(chapter)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Text(status)
                .font(.caption)
                .padding(.horizontal, 10)
                .padding(.vertical, 4)
                .background(isCurrent ? .blue : .gray.opacity(0.2))
                .foregroundStyle(isCurrent ? .white : .secondary)
                .cornerRadius(8)
        }
        .padding()
        .background(.white)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(isCurrent ? .blue : .clear, lineWidth: 2)
        )
        .opacity(isCurrent ? 1.0 : 0.6)
    }
}

struct RewardTypeButton: View {
    let icon: String
    let title: String
    let color: Color

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(color)
            Text(title)
                .font(.caption)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(color.opacity(0.1))
        .cornerRadius(12)
    }
}

struct MilestoneRewardRow: View {
    let progress: String
    let reward: String

    var body: some View {
        HStack {
            Text(progress)
                .font(.caption)
                .foregroundStyle(.secondary)
                .frame(width: 40)
            Spacer()
            Text(reward)
                .font(.subheadline)
            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }
}

struct DayCard: View {
    let date: String
    let weekday: String
    let isSelected: Bool

    var body: some View {
        VStack(spacing: 6) {
            Text(weekday)
                .font(.caption2)
            Text(date)
                .font(.caption)
                .bold()
        }
        .frame(width: 50, height: 60)
        .background(isSelected ? .blue : .white)
        .foregroundStyle(isSelected ? .white : .primary)
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(.blue, lineWidth: isSelected ? 0 : 1)
        )
    }
}

struct TimelineSlot: View {
    let time: String
    let content: String
    let type: SlotType

    enum SlotType {
        case routine, focus, rest
    }

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Text(time)
                .font(.caption)
                .foregroundStyle(.secondary)
                .frame(width: 50, alignment: .leading)

            RoundedRectangle(cornerRadius: 2)
                .fill(typeColor)
                .frame(width: 3)
                .frame(height: 60)

            Text(content)
                .font(.subheadline)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding()
                .background(typeColor.opacity(0.1))
                .cornerRadius(8)
        }
        .padding(.vertical, 4)
    }

    var typeColor: Color {
        switch type {
        case .routine: return .gray
        case .focus: return .blue
        case .rest: return .green
        }
    }
}

struct DailyStat: View {
    let label: String
    let value: String
    let color: Color

    var body: some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.title3.bold())
                .foregroundStyle(color)
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}

struct MilestoneProgressItem: View {
    let title: String
    let status: MilestoneStatus

    enum MilestoneStatus {
        case completed, inProgress, locked
    }

    var body: some View {
        HStack {
            Image(systemName: statusIcon)
                .foregroundStyle(statusColor)
            Text(title)
                .font(.subheadline)
            Spacer()
            statusBadge
        }
        .padding()
    }

    var statusIcon: String {
        switch status {
        case .completed: return "checkmark.circle.fill"
        case .inProgress: return "circle.circle"
        case .locked: return "lock.fill"
        }
    }

    var statusColor: Color {
        switch status {
        case .completed: return .green
        case .inProgress: return .blue
        case .locked: return .gray
        }
    }

    @ViewBuilder
    var statusBadge: some View {
        switch status {
        case .completed:
            Text("已完成")
                .font(.caption)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(.green.opacity(0.1))
                .foregroundStyle(.green)
                .cornerRadius(8)
        case .inProgress:
            Text("进行中")
                .font(.caption)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(.blue.opacity(0.1))
                .foregroundStyle(.blue)
                .cornerRadius(8)
        case .locked:
            EmptyView()
        }
    }
}

struct HeatmapDay: View {
    let day: String
    let hours: Int

    var body: some View {
        VStack(spacing: 8) {
            Text(day)
                .font(.caption)
                .foregroundStyle(.secondary)
            RoundedRectangle(cornerRadius: 4)
                .fill(intensityColor)
                .frame(width: 30, height: 40)
            Text("\(hours)h")
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
    }

    var intensityColor: Color {
        switch hours {
        case 0: return .gray.opacity(0.1)
        case 1...2: return .blue.opacity(0.3)
        case 3...4: return .blue.opacity(0.6)
        default: return .blue
        }
    }
}

struct RewardCountdown: View {
    let title: String
    let current: Int
    let target: Int
    let unit: String

    var progress: Double {
        Double(current) / Double(target)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(title)
                    .font(.subheadline)
                Spacer()
                Text("\(current)/\(target) \(unit)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            ProgressView(value: progress)
                .tint(.orange)

            Text("还需完成 \(target - current) \(unit)")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding()
        .background(.white)
        .cornerRadius(12)
    }
}

// MARK: - Preview Container
struct AppDesignPreviews: PreviewProvider {
    static var previews: some View {
        Group {
            DashboardPreview()
                .previewDisplayName("仪表盘首页")

            GoalDecompositionPreview()
                .previewDisplayName("目标拆解")

            RewardSetupPreview()
                .previewDisplayName("奖励设置")

            SchedulePlannerPreview()
                .previewDisplayName("日程规划")

            ProgressTrackingPreview()
                .previewDisplayName("进度追踪")
        }
        .previewLayout(.sizeThatFits)
        .padding()
    }
}

// MARK: - 独立预览（用于Xcode实时预览）
#Preview("仪表盘首页") {
    DashboardPreview()
        .frame(width: 375, height: 812)
}

#Preview("目标拆解") {
    GoalDecompositionPreview()
        .frame(width: 375, height: 812)
}

#Preview("奖励设置") {
    RewardSetupPreview()
        .frame(width: 375, height: 812)
}

#Preview("日程规划") {
    SchedulePlannerPreview()
        .frame(width: 375, height: 812)
}

#Preview("进度追踪") {
    ProgressTrackingPreview()
        .frame(width: 375, height: 812)
}
