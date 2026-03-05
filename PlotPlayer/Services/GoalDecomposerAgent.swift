//
//  GoalDecomposerAgent.swift
//  PlotPlayer
//
//  目标拆解 Agent - 大目标 → 故事里程碑与任务
//

import Foundation

struct GoalDecomposerInput {
    let rawGoal: String
    let genre: StoryGenre
    /// 用户选择的故事标签，用于生成更贴合标签的剧情（如校园爱情、豪门霸总）
    var tags: [String] = []
    /// 体验人生：使用第二人称「你」叙述
    var useSecondPerson: Bool = false
}

enum GoalDecomposerAgent {

    /// 调用大模型拆解目标生成故事；失败时返回 nil，调用方使用模板降级
    static func generate(input: GoalDecomposerInput) async -> GeneratedStory? {
        guard LLMService.isConfigured else { return nil }

        let systemPrompt = buildSystemPrompt(genre: input.genre, tags: input.tags, useSecondPerson: input.useSecondPerson)
        let userPrompt = "用户目标：\(input.rawGoal)\n\n请根据目标拆解并生成故事 JSON。"

        do {
            let raw = try await LLMService.chat(
                systemPrompt: systemPrompt,
                userPrompt: userPrompt,
                model: "glm-4-flash",
                maxTokens: 2500
            )
            return parseAndBuildStory(raw: raw, goal: input.rawGoal, genre: input.genre, tags: input.tags)
        } catch {
            #if DEBUG
            print("[GoalDecomposer] LLM 调用失败: \(error.localizedDescription)")
            #endif
            return nil
        }
    }

    private static func buildSystemPrompt(genre: StoryGenre, tags: [String], useSecondPerson: Bool = false) -> String {
        let genreDesc: String
        switch genre {
        case .urbanRomance: genreDesc = "都市爱情爽文"
        case .wuxia: genreDesc = "武侠江湖"
        case .magicAcademy: genreDesc = "魔法学院"
        case .historical: genreDesc = "历史穿越"
        }
        let personHint = useSecondPerson ? "\n\n【第二人称指导】全程使用第二人称「你」，让读者即为主角。protagonistIntro、openingNarrative、storyBackground 等所有文案均以「你」为主语，增强代入感。" : ""
        let tagHint = tags.isEmpty ? "" : "\n\n【标签驱动】用户选择的故事标签：\(tags.joined(separator: "、"))。这些标签**完全决定**了故事的走向、人物设定、场景、叙述风格。你必须完全围绕这些标签创作，禁止套用一般性模板。例如：校园→学校场景、学生身份；豪门→集团、总裁、宴会；甜宠→温馨小镇、咖啡馆、日常温暖互动；暗恋成真→青梅竹马、学长学妹、心动时刻。"

        return """
        你是「专注羊」的故事架构师。你的使命是根据用户的大目标，设计一个**高度沉浸式、张力十足、让人无法自拔**的故事背景，并拆解为6-8个递进式的故事里程碑。\(tagHint)\(personHint)

        【核心设计原则】
        1. 🎯 沉浸式：让用户在完成每个专注任务时，感到自己在推动故事发展
        2. 🔄 递进性：6-8个里程碑形成清晰的进度阶梯，每个阶梯都是一个「赢」或「输」的机会
        3. ⚡ 张力感：从开场的压力→中段的冲突→高潮的决战，节奏逐渐加速
        4. 🎪 爽感/虐感：每个里程碑都内含成功（爽）或失败（虐）的二分法，强化用户的代入感
        5. 🌟 目标关联：故事目标要与用户的真实目标直接相关，完成任务即等于故事推进

        【严禁事项】
        ❌ 使用固定的人物名字（顾寒沉、林绿茶等）——必须根据标签创造全新人物
        ❌ 内容与标签无关——标签是约束，不是建议
        ❌ 平淡乏味的故事——必须有对抗、有压力、有高潮

        【里程碑设计指南】
        - 每个里程碑应该代表故事中的一个关键转折点
        - 里程碑名称应该能独立成为一个小故事的标题
        - 章节标题必须是「第X章 四字成语/短语」，体现故事类型
        - 从简到难、从隐到显、从压抑到爆发的递进关系

        必须返回严格 JSON，格式如下（不要包含其他文字）：
        {
            "title": "《故事标题》（带书名号，一听就牛逼、一听就爽）",
            "synopsis": "一句话简介，突出故事的核心张力",
            "location": "主要场景地点（如：顶级互联网公司、魔法学院、古代长安等）",
            "storyBackground": "故事背景2-3句。讲清楚：用户是谁、面临什么压力、要达成什么目标",
            "protagonistIntro": "主角人物介绍2-3句。讲清楚：年纪、身份、性格、当前困境",
            "openingNarrative": "开篇叙述2句。用第二人称「你」，描写开局时的处境和心理",
            "climax": "高潮预告1句。15字以内，暗示故事的最终对决会是什么样的",
            "milestones": [
                {"title": "阶段1名称（要体现故事的推动）", "chapterTitle": "第一章 四字名"},
                ...至少5个、最多10个...
            ]
        }

        【质量检查清单】
        ✅ title 有《》书名号
        ✅ title 听起来真的爽（如：逆袭、宗师、觉醒、穿越）
        ✅ synopsis 让人想读下去
        ✅ storyBackground 清楚说明了压力和目标
        ✅ protagonistIntro 用第二人称「你」
        ✅ openingNarrative 用第二人称「你」
        ✅ milestones 有递进关系、没有跳跃、从开始到高潮
        ✅ chapterTitle 都是「第X章 四字XX」型
        ✅ 内容完全贴合标签，不套用模板

        输出必须是合法 JSON。
        """
    }

    private static func parseAndBuildStory(raw: String, goal: String, genre: StoryGenre, tags: [String] = []) -> GeneratedStory? {
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        var jsonStr = trimmed
        if let start = trimmed.range(of: "```json"),
           let end = trimmed.range(of: "```", range: start.upperBound..<trimmed.endIndex) {
            jsonStr = String(trimmed[start.upperBound..<end.lowerBound])
        } else if let start = trimmed.range(of: "```"),
                  let end = trimmed.range(of: "```", range: start.upperBound..<trimmed.endIndex) {
            jsonStr = String(trimmed[start.upperBound..<end.lowerBound])
        } else if let firstBrace = trimmed.firstIndex(of: "{"),
                  let lastBrace = trimmed.lastIndex(of: "}"),
                  firstBrace < lastBrace {
            jsonStr = String(trimmed[firstBrace...lastBrace])
        }

        guard let data = jsonStr.data(using: .utf8),
              let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            #if DEBUG
            print("[GoalDecomposer] JSON 解析失败，原始长度: \(raw.count)")
            #endif
            return nil
        }

        var title = (json["title"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines)
            ?? StoryGeneratorService.templateTitle(genre: genre, goal: goal, tags: tags)
        if !title.hasPrefix("《") { title = "《\(title)" }
        if !title.hasSuffix("》") { title = "\(title)》" }
        let synopsis = (json["synopsis"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines)
            ?? StoryGeneratorService.templateSynopsis(genre: genre, goal: goal, tags: tags)
        let location = (json["location"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines)
            ?? StoryGeneratorService.templateLocation(genre: genre, goal: goal, tags: tags)
        let storyBackground = (json["storyBackground"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines)
            ?? StoryGeneratorService.templateStoryBackground(genre: genre, goal: goal, tags: tags)
        let protagonistIntro = (json["protagonistIntro"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines)
            ?? StoryGeneratorService.templateProtagonistIntro(genre: genre, goal: goal, tags: tags)
        let openingNarrative = (json["openingNarrative"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines)
            ?? StoryGeneratorService.templateOpening(genre: genre, goal: goal, tags: tags)
        let climax = (json["climax"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines)
            ?? StoryGeneratorService.templateClimax(genre: genre, tags: tags)

        guard let milestonesArr = json["milestones"] as? [[String: Any]],
              !milestonesArr.isEmpty else {
            return nil
        }

        let chapterTitles = StoryGeneratorService.chapterTitles[genre] ?? ["第一章 序幕", "第二章 初章", "第三章 进阶", "第四章 高潮", "第五章 终章"]
        let fallbacks = ["第一章", "第二章", "第三章", "第四章", "第五章", "第六章", "第七章", "第八章", "第九章", "第十章"]
        let milestones: [GeneratedMilestone] = milestonesArr.prefix(10).enumerated().map { i, m in
            let titleVal = (m["title"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines)
                ?? "阶段\(i + 1)"
            var chapterTitle = (m["chapterTitle"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines)
                ?? (i < chapterTitles.count ? chapterTitles[i] : "\(fallbacks[min(i, 9)]) 进阶")
            if !chapterTitle.hasPrefix("第") { chapterTitle = "\(fallbacks[min(i, 9)]) \(chapterTitle)" }
            let variants = StoryGeneratorService.missionWrap(genre: genre, milestone: titleVal, index: i)
            let sysPrompt = StoryGeneratorService.systemPrompt(genre: genre, milestone: titleVal, index: i)
            return GeneratedMilestone(
                id: "m\(i + 1)",
                order: i + 1,
                title: titleVal,
                chapterTitle: chapterTitle,
                systemPrompt: sysPrompt,
                missionTitle: nil,
                missionBrief: nil,
                successNarrative: nil,
                failureNarrative: nil,
                estimatedMinutes: nil,
                difficulty: nil,
                taskVariants: variants
            )
        }

        return GeneratedStory(
            title: title,
            synopsis: synopsis,
            location: location,
            storyBackground: storyBackground,
            protagonistIntro: protagonistIntro,
            openingNarrative: openingNarrative,
            climax: climax,
            milestones: milestones
        )
    }
}
