//
//  CreateView.swift
//  PlotPlayer
//
//  新建冒险：设定大目标 → 选择故事类型 → 生成故事 → 开场
//

import SwiftUI
import PhotosUI

/// 目标拆解与体验人生共用的小说标签（纯剧情向）
private let createPresetTags = [
    "校园爱情", "暖系小狗", "豪门霸总", "甜宠日常",
    "仙侠修仙", "古风穿越", "大女主", "逆袭打脸",
    "娱乐圈", "青梅竹马", "暗恋成真", "先婚后爱",
    "悬疑推理", "末世生存", "魔法学院"
]

enum CreateStep {
    case goal
    case tags
    case generating
    case opening
}

struct CreateView: View {
    private typealias AsyncTask = _Concurrency.Task
    @Binding var path: NavigationPath
    /// 从故事页空状态进入时，开始阅读直接 dismiss 而非 path 导航
    var dismissOnStartReading: Bool = false
    @Environment(\.storyStore) private var store
    @Environment(\.switchToStoryTab) private var switchToStoryTab
    @Environment(\.dismiss) private var dismiss
    @State private var step: CreateStep = .goal
    @State private var goal = ""
    /// 完成此大目标后，用户给自己的最终奖励（可选）
    @State private var finalRewardDescription = ""
    /// 最终奖励的激励图片（可选）
    @State private var finalRewardImageData: Data?
    @State private var finalRewardPickerItem: PhotosPickerItem?
    @State private var selectedTags: Set<String> = []
    @State private var customTagInput = ""
    @State private var customTags: [String] = []
    @State private var progress: Double = 0
    @State private var generated: GeneratedStory?
    @State private var openingImageData: Data?
    @State private var openingImageLoading = false
    @State private var openingImageTried = false  // 是否已尝试过生成（用于显示重试）

    var body: some View {
        Group {
            if step == .opening {
                VStack(alignment: .leading, spacing: 0) {
                    header.padding(.horizontal).padding(.top).padding(.bottom, 16)
                    openingStep
                        .frame(maxHeight: .infinity)
                }
            } else {
                ScrollView {
                    VStack(alignment: .leading, spacing: 24) {
                        // 在标签选择和生成阶段不再重复显示“新建冒险 / 设定大目标”文案
                        if step == .goal {
                            header
                        }
                        switch step {
                        case .goal: goalStep
                        case .tags: tagsStep
                        case .generating: generatingStep
                        case .opening: EmptyView()
                        }
                    }
                    .padding()
                }
            }
        }
        .background(AppTheme.background)
        .navigationTitle("新建冒险")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("新建冒险")
                .font(.title2.bold())
                .foregroundStyle(AppTheme.primaryText)
            // 根据需求，去掉副标题文案，仅保留标题
        }
    }

    private var goalStep: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("你发现自己身处一个陌生的世界...")
                .foregroundStyle(AppTheme.secondaryText)
            Text("但你知道，只有完成一项重要的使命，才能找到回家的路。")
                .foregroundStyle(AppTheme.secondaryText)
            Text("你的使命是什么？")
                .font(.headline)
                .foregroundStyle(AppTheme.primaryText)
            TextField("雅思7分", text: $goal, axis: .vertical)
                .lineLimit(3...6)
                .textFieldStyle(.roundedBorder)
                .padding(.vertical, 4)
            Text("完成此目标后，奖励自己（可选）")
                .font(.subheadline.bold())
                .foregroundStyle(AppTheme.primaryText)
            TextField("例如：买一台 iPad、吃一顿大餐", text: $finalRewardDescription, axis: .vertical)
                .lineLimit(1...3)
                .textFieldStyle(.roundedBorder)
                .padding(.vertical, 4)
            HStack(alignment: .center, spacing: 12) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("奖励图片（可选）")
                        .font(.subheadline.bold())
                        .foregroundStyle(AppTheme.primaryText)
                    Text("给自己准备一张激励图片，会在任务中心提醒你坚持完成目标。")
                        .font(.caption2)
                        .foregroundStyle(AppTheme.mutedText)
                }
                Spacer(minLength: 0)
                PhotosPicker(selection: $finalRewardPickerItem, matching: .images) {
                    ZStack {
                        if let data = finalRewardImageData, let ui = UIImage(data: data) {
                            Image(uiImage: ui)
                                .resizable()
                                .scaledToFill()
                                .frame(width: 56, height: 56)
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                        } else {
                            VStack(spacing: 4) {
                                Image(systemName: "photo.badge.plus")
                                    .font(.system(size: 20, weight: .semibold))
                                Text("添加")
                                    .font(.caption2)
                            }
                            .frame(width: 56, height: 56)
                            .foregroundStyle(AppTheme.secondaryText)
                            .background(AppTheme.secondaryBackground)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                        }
                    }
                }
                .buttonStyle(.plain)
            }
            Text("热门目标：")
                .font(.caption)
                .foregroundStyle(AppTheme.mutedText)
            FlowLayout(spacing: 8) {
                ForEach(MockData.hotGoals, id: \.self) { g in
                    Button {
                        goal = goal.isEmpty ? g : "\(goal)、\(g)"
                    } label: {
                        Text(g)
                            .font(.caption)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(AppTheme.secondaryBackground)
                            .foregroundStyle(AppTheme.secondaryText)
                            .clipShape(Capsule())
                    }
                }
            }
            Button {
                if !goal.trimmingCharacters(in: .whitespaces).isEmpty {
                    step = .tags
                }
            } label: {
                Label("下一步", systemImage: "chevron.right")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .tint(AppTheme.primary)
            .disabled(goal.trimmingCharacters(in: .whitespaces).isEmpty)
        }
        .padding()
        .background(AppTheme.cardBackground)
        .overlay(RoundedRectangle(cornerRadius: AppTheme.radius).stroke(AppTheme.border, lineWidth: 1))
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.radius))
        .onChange(of: finalRewardPickerItem) { item in
            guard let item else { return }
            _Concurrency.Task {
                if let data = try? await item.loadTransferable(type: Data.self) {
                    await MainActor.run {
                        finalRewardImageData = data
                    }
                }
            }
        }
    }

    private var allTags: [String] {
        Array(selectedTags).sorted() + customTags
    }

    private var tagsStep: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("AI正在为你匹配最适合的故事宇宙...")
                .foregroundStyle(AppTheme.secondaryText)
            Text("选择你喜欢的故事标签（可多选，也可自定义）")
                .font(.headline)
                .foregroundStyle(AppTheme.primaryText)

            Text("热门标签")
                .font(.subheadline.bold())
                .foregroundStyle(AppTheme.primaryText)
            GlossyBubbleTagsView(tags: createPresetTags, selected: $selectedTags)

            VStack(alignment: .leading, spacing: 8) {
                Text("自定义标签")
                    .font(.subheadline.bold())
                    .foregroundStyle(AppTheme.primaryText)
                HStack(spacing: 8) {
                    TextField("如：仙侠、大女主成长", text: $customTagInput)
                        .textFieldStyle(.roundedBorder)
                        .onSubmit { addCustomTag() }
                    Button {
                        addCustomTag()
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                            .foregroundStyle(AppTheme.primary)
                    }
                    .disabled(customTagInput.trimmingCharacters(in: .whitespaces).isEmpty)
                }
                if !customTags.isEmpty {
                    FlowLayout(spacing: 8) {
                        ForEach(customTags, id: \.self) { t in
                            HStack(spacing: 4) {
                                Text(t)
                                    .font(.caption)
                                Button {
                                    customTags.removeAll { $0 == t }
                                } label: {
                                    Image(systemName: "xmark.circle.fill")
                                        .font(.caption)
                                }
                                .foregroundStyle(AppTheme.mutedText)
                            }
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(AppTheme.primary.opacity(0.2))
                            .foregroundStyle(AppTheme.primaryText)
                            .clipShape(Capsule())
                        }
                    }
                }
            }

            if !allTags.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    Text("已选 (\(allTags.count) 个)")
                        .font(.subheadline.bold())
                        .foregroundStyle(AppTheme.primaryText)
                    FlowLayout(spacing: 8) {
                        ForEach(allTags, id: \.self) { t in
                            HStack(spacing: 4) {
                                Text(t)
                                    .font(.caption)
                                Button {
                                    if customTags.contains(t) {
                                        customTags.removeAll { $0 == t }
                                    } else {
                                        selectedTags.remove(t)
                                    }
                                } label: {
                                    Image(systemName: "xmark.circle.fill")
                                        .font(.caption2)
                                }
                                .foregroundStyle(AppTheme.mutedText)
                            }
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(AppTheme.primary.opacity(0.15))
                            .foregroundStyle(AppTheme.primaryText)
                            .clipShape(Capsule())
                        }
                    }
                }
            }

            HStack(spacing: 12) {
                Button("上一步") {
                    step = .goal
                }
                .buttonStyle(.bordered)
                .tint(AppTheme.primary)
                Button {
                    generateStory()
                } label: {
                    Label("AI 生成故事", systemImage: "sparkles")
                }
                .buttonStyle(.borderedProminent)
                .tint(AppTheme.primary)
            }
            .frame(maxWidth: .infinity)
        }
        .padding()
        .background(AppTheme.cardBackground)
        .overlay(RoundedRectangle(cornerRadius: AppTheme.radius).stroke(AppTheme.border, lineWidth: 1))
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.radius))
    }

    private func addCustomTag() {
        let t = customTagInput.trimmingCharacters(in: .whitespaces)
        guard !t.isEmpty, t.count <= 8, !customTags.contains(t), !selectedTags.contains(t) else {
            customTagInput = ""
            return
        }
        customTags.append(t)
        customTagInput = ""
    }

    private var generatingStep: some View {
        VStack(spacing: 24) {
            if openingImageLoading {
                Text("配图生成中...")
                    .font(.caption)
                    .foregroundStyle(AppTheme.mutedText)
                    .frame(height: 80)
                    .frame(maxWidth: .infinity)
                    .background(AppTheme.secondaryBackground)
                    .clipShape(RoundedRectangle(cornerRadius: AppTheme.radius))
            } else if let data = openingImageData, let ui = UIImage(data: data) {
                Image(uiImage: ui)
                    .resizable()
                    .scaledToFill()
                    .frame(height: 100)
                    .clipped()
                    .clipShape(RoundedRectangle(cornerRadius: AppTheme.radius))
            }
            Image(systemName: "sparkles")
                .font(.system(size: 48))
                .foregroundStyle(AppTheme.secondaryText)
            Text("AI 正在生成你的故事宇宙...")
                .font(.headline)
                .foregroundStyle(AppTheme.primaryText)
            ProgressView(value: min(max(progress, 0), 100), total: 100)
                .tint(AppTheme.primary)
            Text(progress < 30 ? "正在构建世界观..." : progress < 60 ? "正在生成主角设定..." : progress < 90 ? "正在拆解剧情大纲..." : "正在生成第一章任务...")
                .font(.caption)
                .foregroundStyle(AppTheme.mutedText)
        }
        .padding(32)
        .frame(maxWidth: .infinity)
        .background(AppTheme.cardBackground)
        .overlay(RoundedRectangle(cornerRadius: AppTheme.radius).stroke(AppTheme.border, lineWidth: 1))
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.radius))
    }

    /// 开场卡：可下滑查看更多章节，开始阅读固定在底部，衔接处渐变透明
    private var openingStep: some View {
        Group {
            if let g = generated {
                ZStack(alignment: .bottom) {
                    ScrollView {
                        VStack(alignment: .center, spacing: 0) {
                            openingIllustration(g: g)
                            Text(g.location)
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundStyle(AppTheme.secondaryText)
                                .frame(maxWidth: .infinity)
                                .padding(.top, 20)
                                .padding(.bottom, 8)
                            Text(g.title.hasPrefix("《") ? g.title : "《\(g.title)》")
                                .font(.system(size: 18, weight: .bold))
                                .foregroundStyle(AppTheme.primaryText)
                                .frame(maxWidth: .infinity)
                                .multilineTextAlignment(.center)
                                .padding(.bottom, 16)
                            Text(attributed(g.openingNarrative))
                                .font(.system(size: 14))
                                .lineSpacing(6)
                                .foregroundStyle(AppTheme.secondaryText)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(.bottom, 16)
                            Text(attributed(g.climax))
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundStyle(AppTheme.primaryText)
                                .multilineTextAlignment(.center)
                                .lineLimit(1)
                                .truncationMode(.tail)
                                .frame(maxWidth: .infinity)
                                .padding(.bottom, 24)
                            if !g.milestones.isEmpty {
                                Text("目标拆解 → 剧情里程碑")
                                    .font(.system(size: 13))
                                    .foregroundStyle(AppTheme.mutedText)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .padding(.bottom, 8)
                                VStack(alignment: .leading, spacing: 0) {
                                    ForEach(Self.uniqueChapters(from: g.milestones), id: \.title) { ch in
                                        HStack {
                                            Text(ch.title)
                                                .font(.system(size: 13))
                                                .foregroundStyle(AppTheme.primaryText)
                                            Spacer()
                                            Text(ch.phasesSummary)
                                                .font(.system(size: 13))
                                                .foregroundStyle(AppTheme.secondaryText)
                                        }
                                        .padding(.vertical, 6)
                                    }
                                }
                                .padding(.bottom, 100)
                            }
                        }
                        .padding()
                    }
                    .background(AppTheme.cardBackground)
                    .clipShape(RoundedRectangle(cornerRadius: AppTheme.radius))
                    .overlay(RoundedRectangle(cornerRadius: AppTheme.radius).stroke(AppTheme.border, lineWidth: 1))
                    .padding(.horizontal)

                    VStack(spacing: 0) {
                        LinearGradient(
                            colors: [AppTheme.cardBackground.opacity(0), AppTheme.background],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                        .frame(height: 40)
                        .allowsHitTesting(false)
                    Button {
                        if let data = openingImageData, let gId = store.activeGoalId {
                            store.setOpeningImage(data, forGoalId: gId)
                        }
                        if dismissOnStartReading {
                            dismiss()
                        } else {
                            path = NavigationPath()
                            switchToStoryTab()
                        }
                    } label: {
                            Label("开始阅读", systemImage: "chevron.right")
                                .font(.system(size: 16, weight: .medium))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(AppTheme.primary)
                        .padding(.horizontal)
                        .padding(.bottom, 8)
                        .background(AppTheme.background)
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
    }

    @ViewBuilder
    private func openingIllustration(g: GeneratedStory) -> some View {
        ZStack {
            if let data = openingImageData, let ui = UIImage(data: data) {
                Image(uiImage: ui)
                    .resizable()
                    .scaledToFill()
                    .frame(height: 140)
                    .clipped()
            } else if openingImageLoading {
                VStack(spacing: 8) {
                    ProgressView()
                    Text("图片生成中...")
                        .font(.subheadline)
                        .foregroundStyle(AppTheme.mutedText)
                }
                .frame(maxWidth: .infinity)
                .frame(height: 140)
                .background(AppTheme.secondaryBackground)
            } else if openingImageTried {
                VStack(spacing: 8) {
                    Text("配图生成失败")
                        .font(.subheadline)
                        .foregroundStyle(AppTheme.mutedText)
                    Button("重新生成") {
                        retryOpeningImage()
                    }
                    .font(.caption)
                }
                .frame(maxWidth: .infinity)
                .frame(height: 140)
                .background(AppTheme.secondaryBackground)
            } else {
                Text("地点配图")
                    .font(.subheadline)
                    .foregroundStyle(AppTheme.mutedText)
                    .frame(maxWidth: .infinity)
                    .frame(height: 140)
                    .background(AppTheme.secondaryBackground)
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.radiusLg))
    }

    private func attributed(_ text: String) -> AttributedString {
        var result = AttributedString()
        let pattern = "\\*\\*(.+?)\\*\\*"
        guard let regex = try? NSRegularExpression(pattern: pattern) else {
            return AttributedString(text)
        }
        let ns = text as NSString
        let range = NSRange(location: 0, length: ns.length)
        let matches = regex.matches(in: text, range: range)
        var lastEnd = text.startIndex
        for m in matches {
            if m.numberOfRanges >= 2 {
                let full = m.range(at: 0)
                let inner = m.range(at: 1)
                guard let fullRange = Range(full, in: text), let innerRange = Range(inner, in: text) else { continue }
                result += AttributedString(String(text[lastEnd..<fullRange.lowerBound]))
                var bold = AttributedString(String(text[innerRange]))
                bold.font = .subheadline.bold()
                result += bold
                lastEnd = fullRange.upperBound
            }
        }
        result += AttributedString(String(text[lastEnd...]))
        return result
    }

    private func retryOpeningImage() {
        let genre = StoryGeneratorService.genreFromTags(allTags)
        let goalTrim = goal.trimmingCharacters(in: .whitespaces)
        let locForImage = StoryGeneratorService.templateLocation(genre: genre, goal: goalTrim, tags: allTags)
        openingImageLoading = true
        _Concurrency.Task { @MainActor in
            let base64 = await ImageGeneratorService.generateLocationImage(location: locForImage, genre: genre)
            openingImageLoading = false
            if let base64 = base64, let data = Data(base64Encoded: base64) {
                openingImageData = data
            }
        }
    }

    private func generateStory() {
        let genre = StoryGeneratorService.genreFromTags(allTags)
        step = .generating
        progress = 0
        openingImageData = nil
        openingImageLoading = ImageGeneratorService.isConfigured
        openingImageTried = ImageGeneratorService.isConfigured
        let goalTrim = goal.trimmingCharacters(in: .whitespaces)
        let locForImage = StoryGeneratorService.templateLocation(genre: genre, goal: goalTrim, tags: allTags)

        // 并行执行故事生成和图片生成
        let capturedFinalRewardDesc = finalRewardDescription.trimmingCharacters(in: .whitespacesAndNewlines)
        AsyncTask { @MainActor in
            // 捕获需要传递给 detached task 的值
            let capturedGoal = goalTrim
            let capturedGenre = genre
            let capturedTags = allTags
            let capturedLocation = locForImage
            let isLLMConfigured = LLMService.isConfigured

            // 故事生成任务
            let storyTask = _Concurrency.Task.detached {
                if isLLMConfigured {
                    let agentResult = await GoalDecomposerAgent.generate(input: GoalDecomposerInput(rawGoal: capturedGoal, genre: capturedGenre, tags: capturedTags))
                    if let result = agentResult {
                        return result
                    } else {
                        return await StoryGeneratorService.generateStory(goal: capturedGoal, genre: capturedGenre, tags: capturedTags)
                    }
                } else {
                    return await StoryGeneratorService.generateStory(goal: capturedGoal, genre: capturedGenre, tags: capturedTags)
                }
            }

            // 图片生成任务
            let imageTask = _Concurrency.Task.detached {
                await ImageGeneratorService.generateLocationImage(location: capturedLocation, genre: capturedGenre)
            }

            // 模拟进度更新
            for p in stride(from: 10.0, through: 85, by: 5) {
                try? await _Concurrency.Task.sleep(nanoseconds: 200_000_000) // 0.2秒
                progress = min(max(p, 0), 100)
            }

            // 等待两个任务都完成
            let finalStory = await storyTask.value
            let imageBase64 = await imageTask.value

            // 处理图片结果
            let finalImage = imageBase64.flatMap { Data(base64Encoded: $0) }

            // 更新最终状态
            openingImageLoading = false
            openingImageData = finalImage
            openingImageTried = true
            progress = 100

            // 确保我们有故事结果
            let result = finalStory

            generated = result
            // 若 AI 推荐了最终奖励且用户未填写，则预填（供下次编辑时看到）
            if let rec = result.recommendedFinalReward, !rec.isEmpty, capturedFinalRewardDesc.isEmpty {
                finalRewardDescription = rec
            }
            let descForFinal = capturedFinalRewardDesc.isEmpty ? (result.recommendedFinalReward ?? "") : capturedFinalRewardDesc
            let effectiveFinalReward: GoalReward? = descForFinal.trimmingCharacters(in: .whitespaces).isEmpty ? nil : GoalReward(description: descForFinal.trimmingCharacters(in: .whitespaces))
            store.setGeneratedStory(result, genre: genre, isGoalDecomposition: true, finalReward: effectiveFinalReward)
            // 应用 AI 推荐的每章阶段奖励（写入该章第一个里程碑）
            if let recChapters = result.recommendedChapterRewards, let goalId = store.activeGoalId {
                for (chapterTitle, rewardDesc) in recChapters where !rewardDesc.isEmpty {
                    if let m = store.state.milestones.first(where: { $0.chapterTitle == chapterTitle }) {
                        store.setStageReward(goalId: goalId, milestoneId: m.id, description: rewardDesc)
                    }
                }
            }
            // 保存最终奖励图片（若有）
            if let goalId = store.activeGoalId, let imgData = finalRewardImageData {
                store.setFinalRewardImage(goalId: goalId, data: imgData)
            }
            step = .opening
        }
    }

    /// 每章 3 个 milestone，去重后每章只显示一次，右侧统一显示核心名称（如「器材认知」不重复初/中/末）
    private static func uniqueChapters(from milestones: [GeneratedMilestone]) -> [(title: String, phasesSummary: String)] {
        var result: [(String, String)] = []
        var lastChapterTitle = ""
        for m in milestones {
            if m.chapterTitle != lastChapterTitle {
                let core = m.title.components(separatedBy: "·").first?.trimmingCharacters(in: .whitespaces) ?? m.title
                result.append((m.chapterTitle, StoryGeneratorService.shortTitle(core, maxLen: 8)))
                lastChapterTitle = m.chapterTitle
            }
        }
        return result
    }
}

/// 简单流式布局，用于热门目标标签
struct FlowLayout: Layout {
    var spacing: CGFloat = 8
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let result = layout(proposal: proposal, subviews: subviews)
        return result.size
    }
    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = layout(proposal: proposal, subviews: subviews)
        for (i, pos) in result.positions.enumerated() where i < subviews.count {
            subviews[i].place(at: CGPoint(x: bounds.minX + pos.x, y: bounds.minY + pos.y), proposal: .unspecified)
        }
    }
    private func layout(proposal: ProposedViewSize, subviews: Subviews) -> (size: CGSize, positions: [CGPoint]) {
        let maxWidth = proposal.width ?? 400
        var x: CGFloat = 0, y: CGFloat = 0
        var rowHeight: CGFloat = 0
        var positions: [CGPoint] = []
        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x + size.width > maxWidth && x > 0 {
                x = 0
                y += rowHeight + spacing
                rowHeight = 0
            }
            positions.append(CGPoint(x: x, y: y))
            rowHeight = max(rowHeight, size.height)
            x += size.width + spacing
        }
        return (CGSize(width: maxWidth, height: y + rowHeight), positions)
    }
}

struct CreateView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationStack {
            CreateView(path: .constant(NavigationPath()), dismissOnStartReading: true)
                .environment(\.storyStore, StoryStore(authManager: AuthManager()))
        }
    }
}
