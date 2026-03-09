//
//  GoalDecompositionView.swift
//  PlotPlayer
//
//  目标拆解结果展示视图 - 展示AI生成的故事结构和任务列表
//

import SwiftUI

struct GoalDecompositionView: View {
    @Binding var path: NavigationPath
    let goal: String
    let tags: [String]
    let generatedStory: GeneratedStory
    let onRegenerate: () -> Void
    let onStartReading: () -> Void

    @State private var showFullStoryBackground = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // 顶部导航栏
                header

                // 故事信息卡片
                storyInfoCard

                // 故事进度区域
                storyProgressSection

                // 任务列表
                taskListSection
            }
            .padding()
        }
        .background(AppTheme.background)
        .navigationBarHidden(true)
        .sheet(isPresented: $showFullStoryBackground) {
            FullStoryBackgroundSheet(
                storyBackground: generatedStory.storyBackground,
                protagonistIntro: generatedStory.protagonistIntro
            )
        }
    }

    private var header: some View {
        HStack {
            Button {
                path.removeLast()
            } label: {
                Image(systemName: "chevron.left")
                    .font(.title3)
                    .foregroundStyle(AppTheme.primaryText)
            }

            VStack(alignment: .leading, spacing: 2) {
                Text("体验\(tags.joined(separator: "、"))")
                    .font(.headline)
                    .foregroundStyle(AppTheme.primaryText)
                Text("AI为你生成的专属故事宇宙")
                    .font(.caption)
                    .foregroundStyle(AppTheme.secondaryText)
            }

            Spacer()

            Button {
                onRegenerate()
            } label: {
                HStack(spacing: 4) {
                    Image(systemName: "arrow.clockwise")
                    Text("重新生成")
                        .font(.caption)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(AppTheme.secondaryBackground)
                .foregroundStyle(AppTheme.primary)
                .cornerRadius(16)
            }
        }
        .padding(.vertical, 8)
    }

    private var storyInfoCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            // 故事标题
            Text(generatedStory.title)
                .font(.title2.bold())
                .foregroundStyle(AppTheme.primaryText)

            // 标签
            FlowLayout(spacing: 8) {
                ForEach(tags, id: \.self) { tag in
                    Text("#\(tag)")
                        .font(.caption)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(AppTheme.primary.opacity(0.1))
                        .foregroundStyle(AppTheme.primary)
                        .cornerRadius(12)
                }
            }

            // 主要信息
            infoRow(icon: "person.fill", title: "主角", value: extractProtagonistName())
            infoRow(icon: "location.fill", title: "场景", value: generatedStory.location)

            // 故事简介
            VStack(alignment: .leading, spacing: 8) {
                Text("故事简介")
                    .font(.subheadline.bold())
                    .foregroundStyle(AppTheme.primaryText)

                Text(generatedStory.synopsis)
                    .font(.subheadline)
                    .foregroundStyle(AppTheme.secondaryText)
                    .lineLimit(3)

                Button {
                    showFullStoryBackground = true
                } label: {
                    Text("查看完整背景")
                        .font(.caption)
                        .foregroundStyle(AppTheme.primary)
                }
            }

            // 开场预览
            VStack(alignment: .leading, spacing: 8) {
                Text("开场预览")
                    .font(.subheadline.bold())
                    .foregroundStyle(AppTheme.primaryText)

                Text(generatedStory.openingNarrative)
                    .font(.subheadline)
                    .foregroundStyle(AppTheme.secondaryText)
                    .lineLimit(4)
                    .padding(12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(AppTheme.secondaryBackground.opacity(0.3))
                    .cornerRadius(8)
            }
        }
        .padding(16)
        .background(AppTheme.cardBackground)
        .overlay(
            RoundedRectangle(cornerRadius: AppTheme.radius)
                .stroke(AppTheme.border, lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.radius))
    }

    private var storyProgressSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            // 当前章节
            if let firstMilestone = generatedStory.milestones.first {
                HStack {
                    Text(firstMilestone.chapterTitle)
                        .font(.headline)
                        .foregroundStyle(AppTheme.primaryText)
                    Spacer()
                    Text("1/\(generatedStory.milestones.count)")
                        .font(.caption)
                        .foregroundStyle(AppTheme.secondaryText)
                }

                // 进度条
                ProgressView(value: 0, total: 1)
                    .tint(AppTheme.primary)

                // 当前任务
                if let missionTitle = firstMilestone.missionTitle {
                    HStack(spacing: 8) {
                        Image(systemName: "target")
                            .foregroundStyle(AppTheme.primary)
                        Text(missionTitle)
                            .font(.subheadline)
                            .foregroundStyle(AppTheme.primaryText)
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(AppTheme.primary.opacity(0.1))
                    .cornerRadius(8)
                }
            }
        }
        .padding(16)
        .background(AppTheme.cardBackground)
        .overlay(
            RoundedRectangle(cornerRadius: AppTheme.radius)
                .stroke(AppTheme.border, lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.radius))
    }

    private var taskListSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("故事任务")
                .font(.headline)
                .foregroundStyle(AppTheme.primaryText)

            ForEach(Array(generatedStory.milestones.enumerated()), id: \.element.id) { index, milestone in
                TaskCard(
                    milestone: milestone,
                    index: index,
                    isCurrent: index == 0
                )
            }
        }
    }

    private func infoRow(icon: String, title: String, value: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.caption)
                .foregroundStyle(AppTheme.secondaryText)
                .frame(width: 20)

            Text(title)
                .font(.caption)
                .foregroundStyle(AppTheme.secondaryText)

            Spacer()

            Text(value)
                .font(.caption)
                .foregroundStyle(AppTheme.primaryText)
        }
    }

    private func extractProtagonistName() -> String {
        // 从主角介绍中提取名字
        let intro = generatedStory.protagonistIntro
        if let range = intro.range(of: "你是") {
            let after = intro[range.upperBound...]
            if let nameEndIndex = after.firstIndex(where: { $0 == "，" || $0 == "。" || $0 == "," }) {
                let name = after[..<nameEndIndex].trimmingCharacters(in: .whitespaces)
                return name.isEmpty ? "主角" : String(name)
            }
        }
        return "主角"
    }
}

// MARK: - Task Card
struct TaskCard: View {
    let milestone: GeneratedMilestone
    let index: Int
    let isCurrent: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // 任务标题和状态
            HStack {
                Text(milestone.title)
                    .font(.subheadline.bold())
                    .foregroundStyle(isCurrent ? AppTheme.primary : AppTheme.secondaryText)

                Spacer()

                if isCurrent {
                    Text("进行中")
                        .font(.caption)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(AppTheme.primary)
                        .foregroundStyle(.white)
                        .cornerRadius(8)
                } else {
                    Text("待解锁")
                        .font(.caption)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(AppTheme.secondaryBackground)
                        .foregroundStyle(AppTheme.secondaryText)
                        .cornerRadius(8)
                }
            }

            // 章节标题
            Text(milestone.chapterTitle)
                .font(.caption)
                .foregroundStyle(AppTheme.secondaryText)

            // 任务描述
            if let brief = milestone.missionBrief {
                Text(brief)
                    .font(.caption)
                    .foregroundStyle(AppTheme.secondaryText)
                    .lineLimit(2)
            }

            // 系统提示
            if let systemPrompt = milestone.systemPrompt {
                HStack(spacing: 6) {
                    Image(systemName: "lightbulb.fill")
                        .font(.caption2)
                    Text(systemPrompt)
                        .font(.caption2)
                }
                .foregroundStyle(AppTheme.primary.opacity(0.8))
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(AppTheme.primary.opacity(0.08))
                .cornerRadius(6)
            }

            // 时间和难度
            HStack(spacing: 16) {
                if let minutes = milestone.estimatedMinutes {
                    Label("\(minutes)分钟", systemImage: "clock.fill")
                        .font(.caption)
                        .foregroundStyle(AppTheme.secondaryText)
                }

                if let difficulty = milestone.difficulty {
                    HStack(spacing: 4) {
                        ForEach(0..<3) { i in
                            Image(systemName: "star.fill")
                                .font(.caption2)
                                .foregroundStyle(i < difficulty ? AppTheme.primary : AppTheme.secondaryBackground)
                        }
                    }
                }

                Spacer()
            }
        }
        .padding(16)
        .background(
            isCurrent ? AppTheme.cardBackground : AppTheme.secondaryBackground.opacity(0.5)
        )
        .overlay(
            RoundedRectangle(cornerRadius: AppTheme.radius)
                .stroke(isCurrent ? AppTheme.primary : AppTheme.border, lineWidth: isCurrent ? 2 : 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.radius))
        .opacity(isCurrent ? 1.0 : 0.7)
    }
}

// MARK: - Full Story Background Sheet
struct FullStoryBackgroundSheet: View {
    @Environment(\.dismiss) private var dismiss
    let storyBackground: String
    let protagonistIntro: String

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // 故事背景
                    VStack(alignment: .leading, spacing: 12) {
                        Text("故事背景")
                            .font(.headline)
                            .foregroundStyle(AppTheme.primaryText)

                        Text(storyBackground)
                            .font(.body)
                            .foregroundStyle(AppTheme.secondaryText)
                    }

                    Divider()

                    // 主角介绍
                    VStack(alignment: .leading, spacing: 12) {
                        Text("主角介绍")
                            .font(.headline)
                            .foregroundStyle(AppTheme.primaryText)

                        Text(protagonistIntro)
                            .font(.body)
                            .foregroundStyle(AppTheme.secondaryText)
                    }
                }
                .padding()
            }
            .background(AppTheme.background)
            .navigationTitle("完整故事背景")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("完成") {
                        dismiss()
                    }
                }
            }
        }
    }
}

#Preview {
    NavigationStack {
        GoalDecompositionView(
            path: .constant(NavigationPath()),
            goal: "体验校园爱情、甜宠日常",
            tags: ["校园爱情", "甜宠日常"],
            generatedStory: GeneratedStory(
                title: "《校园甜宠：双向暗恋成真》",
                synopsis: "大二学生林晓月暗恋同系的校草顾寒沉，却因为自卑一直不敢表白。在一次偶然的图书馆偶遇中，她发现顾寒沉也在偷偷关注她...",
                location: "大学校园",
                storyBackground: "你是林晓月，一个普通的中文系大二学生。长相清秀，性格内向，在人群中总是容易被人忽略。但你有一个秘密——你暗恋着计算机系的校草顾寒沉。每天，你都会在图书馆找个角落，偷偷观察他...",
                protagonistIntro: "你是林晓月，中文系大二学生。长相清秀，性格内向，暗恋校草顾寒沉。",
                openingNarrative: "「同学，你的书掉了。」一个清亮的声音在你身后响起。你回过头，**阳光从他身后洒进来，给他的轮廓镀上了一层金边**。**你低下头，掩饰自己发烫的脸颊**。",
                climax: "在毕业晚会上，顾寒沉当众向你表白。",
                milestones: [
                    GeneratedMilestone(
                        id: "1",
                        order: 1,
                        title: "初次相遇",
                        chapterTitle: "第一章 风暴前夕",
                        systemPrompt: "明天的高数考试，今晚必须复习",
                        missionTitle: "图书馆偶遇",
                        missionBrief: "在图书馆学习时，偶然遇到顾寒沉，两人有了第一次真正的交流。",
                        successNarrative: nil,
                        failureNarrative: nil,
                        estimatedMinutes: 25,
                        difficulty: 2,
                        taskVariants: nil
                    ),
                    GeneratedMilestone(
                        id: "2",
                        order: 2,
                        title: "关系升温",
                        chapterTitle: "第二章 暗流涌动",
                        systemPrompt: "社团招新截止，今日需准备材料",
                        missionTitle: "社团活动",
                        missionBrief: "加入同一个社团后，你和顾寒沉的接触越来越多。",
                        successNarrative: nil,
                        failureNarrative: nil,
                        estimatedMinutes: 25,
                        difficulty: 3,
                        taskVariants: nil
                    )
                ],
                tags: ["校园爱情", "甜宠日常"]
            ),
            onRegenerate: {},
            onStartReading: {}
        )
    }
}
