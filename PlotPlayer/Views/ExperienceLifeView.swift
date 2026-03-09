//
//  ExperienceLifeView.swift
//  PlotPlayer
//
//  体验人生：选择小说标签，生成专属剧本，用户当主角
//

import SwiftUI

/// 预设标签（4 字以内）
private let presetTags = [
    "校园爱情", "暖系小狗", "豪门霸总", "甜宠日常",
    "仙侠修仙", "古风穿越", "大女主", "逆袭打脸",
    "娱乐圈", "青梅竹马", "暗恋成真", "先婚后爱",
    "悬疑推理", "末世生存", "魔法学院"
]

struct ExperienceLifeView: View {
    @Binding var path: NavigationPath
    @Environment(\.storyStore) private var store
    @Environment(\.switchToStoryTab) private var switchToStoryTab
    @Environment(\.dismiss) private var dismiss
    @State private var selectedTags: Set<String> = []
    @State private var customTagInput = ""
    @State private var customTags: [String] = []
    @State private var isGenerating = false
    @State private var progress: Double = 0
    @State private var generated: GeneratedStory?
    @State private var openingImageData: Data?
    @State private var openingImageLoading = false
    @State private var openingImageTried = false
    @State private var step: ExperienceStep = .tags
    private typealias AsyncTask = _Concurrency.Task

    enum ExperienceStep {
        case tags
        case generating
        case opening
    }

    private var allTags: [String] {
        Array(selectedTags).sorted() + customTags
    }

    private var canGenerate: Bool {
        !allTags.isEmpty
    }

    var body: some View {
        Group {
            switch step {
            case .tags:
                tagsStep
            case .generating:
                generatingStep
            case .opening:
                openingStep
            }
        }
        .background(AppTheme.background)
        .navigationTitle("体验人生")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var tagsStep: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("选择你喜欢的故事标签")
                        .font(.title3.bold())
                        .foregroundStyle(AppTheme.primaryText)
                    Text("点击标签选择，你将成为故事的主角")
                        .font(.subheadline)
                        .foregroundStyle(AppTheme.secondaryText)
                }

                // 预设标签：浮动有光泽气泡，点击扎破消失表示已选
                Text("热门标签")
                    .font(.subheadline.bold())
                    .foregroundStyle(AppTheme.primaryText)
                GlossyBubbleTagsView(tags: presetTags, selected: $selectedTags)

                // 自定义输入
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

                Button {
                    generateStory()
                } label: {
                    Label("生成我的故事人生", systemImage: "sparkles")
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                }
                .buttonStyle(.borderedProminent)
                .tint(AppTheme.primary)
                .disabled(!canGenerate || isGenerating)
            }
            .padding()
        }
    }

    private var generatingStep: some View {
        VStack(spacing: 24) {
            Image(systemName: "sparkles")
                .font(.system(size: 48))
                .foregroundStyle(AppTheme.primary)
            Text("AI 正在为你生成专属故事...")
                .font(.headline)
                .foregroundStyle(AppTheme.primaryText)
            ProgressView(value: min(max(progress, 0), 100), total: 100)
                .tint(AppTheme.primary)
            Text(progress < 30 ? "正在构建世界观..." : progress < 60 ? "正在设计主角..." : progress < 90 ? "正在生成剧情..." : "即将完成...")
                .font(.caption)
                .foregroundStyle(AppTheme.mutedText)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding()
    }

    @ViewBuilder
    private var openingStep: some View {
        if let g = generated {
            ZStack(alignment: .bottom) {
                ScrollView {
                    VStack(alignment: .center, spacing: 0) {
                        // 配图（与目标拆解一致）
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
                        if !g.climax.isEmpty {
                            Text(attributed(g.climax))
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundStyle(AppTheme.primaryText)
                                .multilineTextAlignment(.center)
                                .lineLimit(1)
                                .truncationMode(.tail)
                                .frame(maxWidth: .infinity)
                                .padding(.bottom, 24)
                        }
                        // 章节目录（仅当前及已完成章节可访问，后续锁定）
                        if !g.milestones.isEmpty {
                            Text("体验人生 → 剧情里程碑")
                                .font(.system(size: 13))
                                .foregroundStyle(AppTheme.mutedText)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(.bottom, 8)
                            // 修复：直接使用里程碑索引来判断章节锁定，而不是除以 tasksPerChapter
                            let uniqueChapters = Self.uniqueChapters(from: g.milestones)
                            let currentMilestoneIdx = store.state.currentTaskIndex
                            VStack(alignment: .leading, spacing: 0) {
                                ForEach(Array(uniqueChapters.enumerated()), id: \.element.title) { idx, ch in
                                    // 找到该章节第一个里程碑的索引
                                    let firstMilestoneIdx = g.milestones.firstIndex { $0.chapterTitle == ch.title } ?? 0
                                    let isLocked = firstMilestoneIdx > currentMilestoneIdx
                                    HStack {
                                        Text(ch.title)
                                            .font(.system(size: 13))
                                            .foregroundStyle(isLocked ? AppTheme.mutedText : AppTheme.primaryText)
                                        Spacer()
                                        if isLocked {
                                            Image(systemName: "lock.fill")
                                                .font(.caption2)
                                                .foregroundStyle(AppTheme.mutedText)
                                        } else {
                                            Text(ch.phasesSummary)
                                                .font(.system(size: 13))
                                                .foregroundStyle(AppTheme.secondaryText)
                                        }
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
                        colors: [AppTheme.background.opacity(0), AppTheme.background],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                    .frame(height: 40)
                    .allowsHitTesting(false)
                    Button {
                        if let data = openingImageData, let gId = store.activeGoalId {
                            store.setOpeningImage(data, forGoalId: gId)
                        }
                        path = NavigationPath()
                        switchToStoryTab()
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

    private func addCustomTag() {
        let t = customTagInput.trimmingCharacters(in: .whitespaces)
        guard !t.isEmpty, t.count <= 8, !customTags.contains(t), !selectedTags.contains(t) else {
            customTagInput = ""
            return
        }
        customTags.append(t)
        customTagInput = ""
    }

    private func retryOpeningImage() {
        let tags = allTags
        let joined = tags.joined(separator: "、")
        let goal = "体验\(joined)"
        let genre = StoryGeneratorService.genreFromTags(tags)
        let locForImage = StoryGeneratorService.templateLocation(genre: genre, goal: goal, tags: tags)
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
        guard canGenerate else { return }
        step = .generating
        isGenerating = true
        progress = 0
        openingImageData = nil
        openingImageLoading = ImageGeneratorService.isConfigured
        openingImageTried = ImageGeneratorService.isConfigured
        let tags = allTags

        let joined = tags.joined(separator: "、")
        let goal = "体验\(joined)"
        let genre = StoryGeneratorService.genreFromTags(tags)
        let locForImage = StoryGeneratorService.templateLocation(genre: genre, goal: goal, tags: tags)

        _Concurrency.Task { @MainActor in
            let base64 = await ImageGeneratorService.generateLocationImage(location: locForImage, genre: genre)
            openingImageLoading = false
            if let base64 = base64, let data = Data(base64Encoded: base64) {
                openingImageData = data
            }
        }

        AsyncTask { @MainActor in
            let result: GeneratedStory
            if LLMService.isConfigured {
                let progTask = AsyncTask { @MainActor in
                    for p in stride(from: 5.0, through: 90, by: 5) {
                        try? await AsyncTask.sleep(nanoseconds: 200_000_000)
                        if AsyncTask.isCancelled { return }
                        progress = min(max(p, 0), 100)
                    }
                }
                if let agentResult = await GoalDecomposerAgent.generate(input: GoalDecomposerInput(rawGoal: goal, genre: genre, tags: tags, useSecondPerson: true)) {
                    progTask.cancel()
                    result = agentResult
                } else {
                    progTask.cancel()
                    result = StoryGeneratorService.generateStory(goal: goal, genre: genre, tags: tags)
                }
                progress = 100
            } else {
                for p in stride(from: 0.0, through: 100, by: 8) {
                    progress = min(max(p, 0), 100)
                    try? await AsyncTask.sleep(nanoseconds: 120_000_000)
                }
                progress = 100
                result = StoryGeneratorService.generateStory(goal: goal, genre: genre, tags: tags)
            }
            generated = result
            store.setGeneratedStory(result, genre: genre, protagonistName: "你", isGoalDecomposition: false)
            step = .opening
            isGenerating = false
        }
    }
}

/// 浮动有光泽气泡标签：点击后气泡被扎破并消失，表示已选中
struct GlossyBubbleTagsView: View {
    let tags: [String]
    @Binding var selected: Set<String>
    @State private var poppingTag: String?
    @State private var floatPhase: CGFloat = 0

    var body: some View {
        let availableTags = tags.filter { !selected.contains($0) }
        FlowLayout(spacing: 16) {
            ForEach(availableTags, id: \.self) { tag in
                GlossyBubbleView(
                    tag: tag,
                    isPopping: poppingTag == tag,
                    floatPhase: floatPhase,
                    index: tags.firstIndex(of: tag) ?? 0
                ) {
                    tapBubble(tag)
                }
            }
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 2.5).repeatForever(autoreverses: true)) {
                floatPhase = 1
            }
        }
    }

    private func tapBubble(_ tag: String) {
        poppingTag = tag
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
            selected.insert(tag)
            poppingTag = nil
        }
    }
}

/// 单个有光泽的气泡：渐变高光、轻微浮动，点击时扎破消失
struct GlossyBubbleView: View {
    let tag: String
    let isPopping: Bool
    let floatPhase: CGFloat
    let index: Int
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            Text(tag)
                .font(.subheadline)
                .foregroundStyle(AppTheme.primaryText)
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(
                    ZStack {
                        // 气泡基底（椭圆胶囊形）
                        Capsule()
                            .fill(
                                LinearGradient(
                                    colors: [
                                        Color.white.opacity(0.95),
                                        AppTheme.secondaryBackground,
                                        Color(hex: "e8e8ed")
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                        // 高光反射（光泽感）
                        Capsule()
                            .fill(
                                LinearGradient(
                                    colors: [
                                        Color.white.opacity(0.6),
                                        Color.clear
                                    ],
                                    startPoint: .top,
                                    endPoint: .center
                                )
                            )
                            .scaleEffect(x: 0.9, y: 0.5)
                            .offset(y: -6)
                    }
                )
                .overlay(
                    Capsule()
                        .stroke(Color.white.opacity(0.8), lineWidth: 1.5)
                        .blur(radius: 0.5)
                )
                .shadow(color: Color.black.opacity(0.08), radius: 4, x: 0, y: 2)
                .shadow(color: Color.black.opacity(0.04), radius: 8, x: 0, y: 4)
        }
        .buttonStyle(.plain)
        .scaleEffect(isPopping ? 1.35 : 1)
        .opacity(isPopping ? 0 : 1)
        .offset(y: isPopping ? -15 : (floatPhase - 0.5 + Double(index % 6) * 0.08) * 6)
        .animation(.easeOut(duration: 0.35), value: isPopping)
    }
}

#Preview {
    NavigationStack {
        ExperienceLifeView(path: .constant(NavigationPath()))
            .environment(\.storyStore, StoryStore(authManager: AuthManager()))
    }
}
