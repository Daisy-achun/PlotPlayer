//
//  MultiAgentOrchestrator.swift
//  PlotPlayer
//
//  多智能体编排器 - 协调各个专业 Agent 生成高质量、沉浸式的故事续写
//  优化点：完整的Agent链、代入感设计、质量评估、故事连贯性确保
//

import Foundation

/// 多智能体编排器：完整的故事生成流水线
enum MultiAgentOrchestrator {
    
    /// 高质量故事续写：通过多个专业Agent协作
    /// 流程：分析 → 情感 → 细节 → 对话 → 代入感 → 编织 → 质量评估
    static func generateStoryProgression(input: StoryContinuatorInput) async -> StoryContinuatorOutput? {
        guard LLMService.isConfigured else { return nil }

        let startTime = Date()
        #if DEBUG
        print("[MultiAgentOrchestrator] 🚀 开始7-Agent流程...")
        #endif

        // 1️⃣ 情节分析：了解当前剧情状态
        #if DEBUG
        print("[MultiAgentOrchestrator] 1️⃣ 情节分析...")
        #endif
        guard let plotAnalysis = await PlotAnalyzerAgent.analyze(
            previousParagraphs: input.previousParagraphs,
            currentTask: input.task,
            genre: input.genre
        ) else {
            #if DEBUG
            print("[MultiAgentOrchestrator] ❌ 情节分析失败")
            #endif
            return nil
        }

        // 2️⃣ 情感设计：设计情感曲线和高潮时刻
        #if DEBUG
        print("[MultiAgentOrchestrator] 2️⃣ 情感设计...")
        #endif
        guard let emotionalDesign = await EmotionalDesignerAgent.design(
            plotAnalysis: plotAnalysis,
            success: input.success,
            genre: input.genre
        ) else {
            #if DEBUG
            print("[MultiAgentOrchestrator] ❌ 情感设计失败")
            #endif
            return nil
        }

        // 3️⃣ 细节生成：营造五感体验和视觉可视化
        #if DEBUG
        print("[MultiAgentOrchestrator] 3️⃣ 细节生成...")
        #endif
        guard let sceneDetails = await SceneDetailAgent.generate(
            emotionalDesign: emotionalDesign,
            task: input.task,
            genre: input.genre
        ) else {
            #if DEBUG
            print("[MultiAgentOrchestrator] ❌ 细节生成失败")
            #endif
            return nil
        }

        // 4️⃣ 对话大师：生成张力十足的对话和内心独白
        #if DEBUG
        print("[MultiAgentOrchestrator] 4️⃣ 对话生成...")
        #endif
        guard let dialogues = await DialogueMasterAgent.generate(
            sceneDetails: sceneDetails,
            emotionalDesign: emotionalDesign,
            genre: input.genre
        ) else {
            #if DEBUG
            print("[MultiAgentOrchestrator] ❌ 对话生成失败")
            #endif
            return nil
        }

        // 5️⃣ 代入感强化：确保第二人称、节拍压缩、悬念设计
        #if DEBUG
        print("[MultiAgentOrchestrator] 5️⃣ 代入感强化...")
        #endif
        guard let immersionEnhanced = await ImmersionEnhancerAgent.enhance(
            narrative_draft: nil,
            emotionalDesign: emotionalDesign,
            input: input,
            genre: input.genre
        ) else {
            #if DEBUG
            print("[MultiAgentOrchestrator] ❌ 代入感强化失败")
            #endif
            return nil
        }

        // 6️⃣ 剧情编织：整合所有元素生成最终高质量叙事
        #if DEBUG
        print("[MultiAgentOrchestrator] 6️⃣ 剧情编织...")
        #endif
        guard let finalNarrative = await NarrativeWeaverAgent.weave(
            plotAnalysis: plotAnalysis,
            emotionalDesign: emotionalDesign,
            sceneDetails: sceneDetails,
            dialogues: dialogues,
            immersionEnhanced: immersionEnhanced,
            input: input
        ) else {
            #if DEBUG
            print("[MultiAgentOrchestrator] ❌ 剧情编织失败")
            #endif
            return nil
        }

        // 7️⃣ 质量评估：检查叙事质量和连贯性
        #if DEBUG
        print("[MultiAgentOrchestrator] 7️⃣ 质量评估...")
        #endif
        guard let quality = await QualityAssuranceAgent.evaluate(
            output: finalNarrative,
            input: input,
            maxRetries: 1
        ) else {
            #if DEBUG
            let duration = Int(Date().timeIntervalSince(startTime))
            print("[MultiAgentOrchestrator] ⚠️ 质量评估失败，返回初稿。总耗时: \(duration)秒")
            #endif
            return finalNarrative  // 若评估失败，仍返回初稿
        }

        let totalDuration = Int(Date().timeIntervalSince(startTime))
        #if DEBUG
        print("[MultiAgentOrchestrator] ✅ 7-Agent流程完成，总耗时: \(totalDuration)秒")
        #endif
        return quality.improvedOutput ?? finalNarrative
    }
}

// MARK: - 1. 情节分析 Agent

struct PlotAnalysis {
    let currentTension: Int // 1-10，当前剧情张力
    let paceRecommendation: String // "加速" / "平稳" / "高潮"
    let conflictPoints: [String] // 当前可用的冲突点
    let characterStates: [String: String] // 角色当前状态
    let nextBeatSuggestion: String // 下一个剧情节拍建议
}

enum PlotAnalyzerAgent {
    
    static func analyze(previousParagraphs: [ReadingParagraph], currentTask: Task, genre: StoryGenre) async -> PlotAnalysis? {
        let systemPrompt = """
        你是剧情分析专家。分析当前故事进度，评估剧情张力、节奏和冲突点。
        
        故事类型：\(genre.displayName)
        
        你必须返回严格 JSON：
        {
            "currentTension": 1-10的数字,
            "paceRecommendation": "加速/平稳/高潮",
            "conflictPoints": ["冲突点1", "冲突点2"],
            "characterStates": {"角色名": "状态描述"},
            "nextBeatSuggestion": "下一个剧情节拍的建议"
        }
        """
        
        let recentContext = previousParagraphs.suffix(5).map { $0.content }.joined(separator: "\n\n")
        let userPrompt = """
        当前任务：\(currentTask.title)
        任务描述：\(currentTask.storyContext.missionBrief)
        
        已有剧情：
        \(recentContext.isEmpty ? "（开场阶段）" : recentContext)
        
        请分析当前剧情状态并返回 JSON。
        """
        
        do {
            let raw = try await LLMService.chat(
                systemPrompt: systemPrompt,
                userPrompt: userPrompt,
                model: "glm-4",
                maxTokens: 800
            )
            return parsePlotAnalysis(raw)
        } catch {
            return nil
        }
    }
    
    private static func parsePlotAnalysis(_ raw: String) -> PlotAnalysis? {
        guard let json = extractJSON(from: raw),
              let tension = json["currentTension"] as? Int,
              let pace = json["paceRecommendation"] as? String,
              let conflicts = json["conflictPoints"] as? [String],
              let states = json["characterStates"] as? [String: String],
              let nextBeat = json["nextBeatSuggestion"] as? String else {
            return nil
        }
        
        return PlotAnalysis(
            currentTension: tension,
            paceRecommendation: pace,
            conflictPoints: conflicts,
            characterStates: states,
            nextBeatSuggestion: nextBeat
        )
    }
}

// MARK: - 2. 情感设计 Agent

struct EmotionalDesign {
    let emotionalArc: String // 情感曲线描述
    let peakMoment: String // 高潮时刻设计
    let userImmersionTriggers: [String] // 代入感触发点
    let tensionBuildup: String // 张力累积方式
    let payoffOrPunishment: String // 爽点/虐点设计
}

enum EmotionalDesignerAgent {
    
    static func design(plotAnalysis: PlotAnalysis, success: Bool, genre: StoryGenre) async -> EmotionalDesign? {
        let systemPrompt = """
        你是情感设计大师。根据剧情分析，设计情感曲线、代入感触发点和爽/虐点。
        
        故事类型：\(genre.displayName)
        结果：\(success ? "成功" : "失败")
        
        【核心原则】
        - 成功时：设计「特权感」+「打脸爽感」，让用户感受到努力的巨大回报
        - 失败时：设计「真实痛感」+「复仇动机」，让用户产生强烈的「下次一定要赢」的欲望
        - 代入感：使用第二人称「你」，调动五感（视觉、听觉、触觉、嗅觉、味觉）
        - 张力：每段结尾必须留悬念，吸引用户继续
        
        返回严格 JSON：
        {
            "emotionalArc": "情感曲线描述",
            "peakMoment": "高潮时刻设计",
            "userImmersionTriggers": ["触发点1", "触发点2", "触发点3"],
            "tensionBuildup": "张力累积方式",
            "payoffOrPunishment": "爽点或虐点的具体设计"
        }
        """
        
        let userPrompt = """
        当前剧情张力：\(plotAnalysis.currentTension)/10
        节奏建议：\(plotAnalysis.paceRecommendation)
        可用冲突点：\(plotAnalysis.conflictPoints.joined(separator: "、"))
        角色状态：\(plotAnalysis.characterStates.map { "\($0.key): \($0.value)" }.joined(separator: "；"))
        下一节拍：\(plotAnalysis.nextBeatSuggestion)
        
        请设计情感曲线和代入感触发点，返回 JSON。
        """
        
        do {
            let raw = try await LLMService.chat(
                systemPrompt: systemPrompt,
                userPrompt: userPrompt,
                model: "glm-4",
                maxTokens: 1000
            )
            return parseEmotionalDesign(raw)
        } catch {
            return nil
        }
    }
    
    private static func parseEmotionalDesign(_ raw: String) -> EmotionalDesign? {
        guard let json = extractJSON(from: raw),
              let arc = json["emotionalArc"] as? String,
              let peak = json["peakMoment"] as? String,
              let triggers = json["userImmersionTriggers"] as? [String],
              let buildup = json["tensionBuildup"] as? String,
              let payoff = json["payoffOrPunishment"] as? String else {
            return nil
        }
        
        return EmotionalDesign(
            emotionalArc: arc,
            peakMoment: peak,
            userImmersionTriggers: triggers,
            tensionBuildup: buildup,
            payoffOrPunishment: payoff
        )
    }
}

// MARK: - 3. 场景细节 Agent

struct SceneDetails {
    let visualDetails: [String] // 视觉细节
    let soundDetails: [String] // 听觉细节
    let tactileDetails: [String] // 触觉细节
    let atmosphereDescription: String // 氛围描写
    let symbolicElements: [String] // 象征性元素
}

enum SceneDetailAgent {
    
    static func generate(emotionalDesign: EmotionalDesign, task: Task, genre: StoryGenre) async -> SceneDetails? {
        let systemPrompt = """
        你是场景细节大师。生成丰富的感官细节，营造强烈的画面感和氛围感。
        
        故事类型：\(genre.displayName)
        
        【核心原则】
        - 调动五感：视觉（光影、色彩、动作）、听觉（声音、节奏）、触觉（温度、质感）
        - 象征性：用环境细节映射情绪（如雨夜=失败、阳光=希望）
        - 电影感：像导演一样设计镜头，有远景、中景、特写
        - 避免空洞：每个细节都要服务于情感和剧情
        
        返回严格 JSON：
        {
            "visualDetails": ["视觉细节1", "视觉细节2", "视觉细节3"],
            "soundDetails": ["听觉细节1", "听觉细节2"],
            "tactileDetails": ["触觉细节1", "触觉细节2"],
            "atmosphereDescription": "整体氛围描写",
            "symbolicElements": ["象征元素1", "象征元素2"]
        }
        """
        
        let userPrompt = """
        任务：\(task.title)
        情感曲线：\(emotionalDesign.emotionalArc)
        高潮时刻：\(emotionalDesign.peakMoment)
        代入感触发点：\(emotionalDesign.userImmersionTriggers.joined(separator: "、"))
        
        请生成丰富的场景细节，返回 JSON。
        """
        
        do {
            let raw = try await LLMService.chat(
                systemPrompt: systemPrompt,
                userPrompt: userPrompt,
                model: "glm-4",
                maxTokens: 1000
            )
            return parseSceneDetails(raw)
        } catch {
            return nil
        }
    }
    
    private static func parseSceneDetails(_ raw: String) -> SceneDetails? {
        guard let json = extractJSON(from: raw),
              let visual = json["visualDetails"] as? [String],
              let sound = json["soundDetails"] as? [String],
              let tactile = json["tactileDetails"] as? [String],
              let atmosphere = json["atmosphereDescription"] as? String,
              let symbolic = json["symbolicElements"] as? [String] else {
            return nil
        }
        
        return SceneDetails(
            visualDetails: visual,
            soundDetails: sound,
            tactileDetails: tactile,
            atmosphereDescription: atmosphere,
            symbolicElements: symbolic
        )
    }
}

// MARK: - 4. 对话大师 Agent

struct DialogueSet {
    let keyDialogues: [String] // 关键对话
    let internalMonologue: [String] // 内心独白
    let dialogueTension: String // 对话张力设计
    let subtext: [String] // 潜台词
}

enum DialogueMasterAgent {

    static func generate(sceneDetails: SceneDetails, emotionalDesign: EmotionalDesign, genre: StoryGenre) async -> DialogueSet? {
        // 根据故事类型提供示例对话
        let dialogueExamples: String
        switch genre {
        case .urbanRomance:
            dialogueExamples = """
            示例对话：
            keyDialogues: ["顾寒沉："这份方案是你做的？" 他撑在你的桌沿，俯身逼近。", "林绿茶："姐姐，顾总最讨厌废物。" 她的声音甜腻却恶毒。"]
            internalMonologue: ["你的心跳如鼓，手指发凉。不能输，绝不能输。", "这个男人身上有雪松的冷香，危险又迷人。"]
            """
        case .wuxia:
            dialogueExamples = """
            示例对话：
            keyDialogues: ["师父："今日是你踏入江湖的第一步。" 他捋须而笑。", "仇敌："隐世门派的余孽，纳命来！" 长剑直指。"]
            internalMonologue: ["内力在经脉中游走，师父的嘱托在耳边回响。", "剑气凌厉，你必须全力以赴。"]
            """
        case .magicAcademy:
            dialogueExamples = """
            示例对话：
            keyDialogues: ["教授："这魔力波动…… unprecedented。" 他推了推眼镜。", "室友："预言之人，压力很大吧？" 她递来热可可。"]
            internalMonologue: ["魔杖在手中微微发烫，预示着什么。", "被选中的光环，是荣耀还是诅咒？"]
            """
        case .historical:
            dialogueExamples = """
            示例对话：
            keyDialogues: ["老者："公子见解独到，老夫佩服。" 他作揖而叹。", "侍从："公子，殿试在即，不可懈怠。" 他躬身提醒。"]
            internalMonologue: ["古代的礼节繁琐，但必须适应。", "历史的齿轮在转动，你在其中。"]
            """
        }

        let systemPrompt = """
        你是对话大师。生成张力十足、有潜台词的对话和内心独白。

        故事类型：\(genre.displayName)

        【核心原则】
        - 对话要有张力：每句话都推动剧情或揭示性格
        - 潜台词：说的是一回事，意思是另一回事
        - 内心独白：展现主角的真实想法和情绪波动
        - 避免说教：用对话展示，不要直接告诉
        - 节奏感：长短句结合，有停顿、有爆发

        \(dialogueExamples)

        返回严格 JSON（必须包含所有字段）：
        {
            "keyDialogues": ["对话1", "对话2", "对话3"],
            "internalMonologue": ["独白1", "独白2"],
            "dialogueTension": "对话张力设计说明",
            "subtext": ["潜台词1", "潜台词2"]
        }
        """

        let userPrompt = """
        请根据以下信息生成关键对话和内心独白：

        【场景信息】
        氛围：\(sceneDetails.atmosphereDescription)
        视觉细节：\(sceneDetails.visualDetails.joined(separator: "、"))
        听觉细节：\(sceneDetails.soundDetails.joined(separator: "、"))

        【情感设计】
        高潮时刻：\(emotionalDesign.peakMoment)
        爽/虐点：\(emotionalDesign.payoffOrPunishment)

        请生成3-5句关键对话、2-3句内心独白，返回 JSON。
        """

        // 重试机制：最多2次
        for attempt in 0..<2 {
            do {
                let raw = try await LLMService.chat(
                    systemPrompt: systemPrompt,
                    userPrompt: userPrompt,
                    model: "glm-4",
                    maxTokens: 1500
                )
                if let result = parseDialogueSet(raw) {
                    return result
                }
                #if DEBUG
                print("[DialogueMasterAgent] 第\(attempt + 1)次尝试解析失败")
                #endif
            } catch {
                #if DEBUG
                print("[DialogueMasterAgent] 第\(attempt + 1)次调用失败: \(error.localizedDescription)")
                #endif
            }
        }

        // 如果两次都失败，返回默认对话
        #if DEBUG
        print("[DialogueMasterAgent] 降级到默认对话")
        #endif
        return fallbackDialogueSet(genre: genre)
    }

    private static func parseDialogueSet(_ raw: String) -> DialogueSet? {
        guard let json = extractJSON(from: raw) else {
            #if DEBUG
            print("[DialogueMasterAgent] 无法提取JSON")
            #endif
            return nil
        }

        // 更灵活的解析：允许部分字段缺失
        let dialogues = json["keyDialogues"] as? [String] ?? []
        let monologue = json["internalMonologue"] as? [String] ?? []
        let tension = json["dialogueTension"] as? String ?? "情感张力"
        let subtext = json["subtext"] as? [String] ?? []

        // 至少要有对话或独白
        guard !dialogues.isEmpty || !monologue.isEmpty else {
            #if DEBUG
            print("[DialogueMasterAgent] 对话和独白都为空")
            #endif
            return nil
        }

        return DialogueSet(
            keyDialogues: dialogues,
            internalMonologue: monologue,
            dialogueTension: tension,
            subtext: subtext
        )
    }

    // 降级方案：返回默认对话
    private static func fallbackDialogueSet(genre: StoryGenre) -> DialogueSet {
        switch genre {
        case .urbanRomance:
            return DialogueSet(
                keyDialogues: ["权威人物注视着你，眼神中闪过一丝不易察觉的光芒。", "对手在旁边冷笑，以为你又要失败了。"],
                internalMonologue: ["你的心跳加速，这次绝不能输。", "专注让你进入了无人之境。"],
                dialogueTension: "权威的认可 vs 对手的嘲讽",
                subtext: ["实力证明", "打脸时刻"]
            )
        case .wuxia:
            return DialogueSet(
                keyDialogues: ["师父点头，眼中流露出赞许。", "江湖仇敌虎视眈眈，等待着你的失误。"],
                internalMonologue: ["内力运转，你感受到了力量的增长。", "师门的荣耀，在此一举。"],
                dialogueTension: "师门认可 vs 仇敌威胁",
                subtext: ["武学突破", "复仇开始"]
            )
        case .magicAcademy:
            return DialogueSet(
                keyDialogues: ["教授推了推眼镜，对你的表现感到惊讶。", "同学们窃窃私语，不敢相信这是你的表现。"],
                internalMonologue: ["魔力在体内涌动，你感觉到了不同。", "预言之人的责任，你正在承担。"],
                dialogueTension: "教授认可 vs 同学质疑",
                subtext: ["天赋觉醒", "预言应验"]
            )
        case .historical:
            return DialogueSet(
                keyDialogues: ["老者捋须而笑，对你的见解表示赞赏。", "旁人侧目，不敢相信这个时代有人如此博学。"],
                internalMonologue: ["古代的智慧，你正在逐渐掌握。", "历史的真相，离你越来越近。"],
                dialogueTension: "老者认可 vs 旁人质疑",
                subtext: ["学识证明", "立足时代"]
            )
        }
    }
}

// MARK: - 5. 剧情编织 Agent

enum NarrativeWeaverAgent {

    static func weave(
        plotAnalysis: PlotAnalysis,
        emotionalDesign: EmotionalDesign,
        sceneDetails: SceneDetails,
        dialogues: DialogueSet,
        immersionEnhanced: ImmersionEnhancement,
        input: StoryContinuatorInput
    ) async -> StoryContinuatorOutput? {
        // 根据标签动态生成奖励类型（而不是使用固定的genre模板）
        let rewardTypes = generateDynamicRewardTypes(
            tags: input.tags,
            genre: input.genre,
            success: input.success
        )
        let actualMinutes = input.actualMinutes

        let focusRewardsInstruction = input.success ? """
        - **必须使用实际专注时间**：\(actualMinutes)分钟（不是计划时间）
        - 根据故事类型「\(input.genre.displayName)」生成相关奖励
        - 奖励类型：专注时间+\(actualMinutes)分钟、\(rewardTypes.joined(separator: "、"))
        - 格式：**奖励**：专注时间+\(actualMinutes)分钟，\(rewardTypes.first ?? "影响力")+10，解锁隐藏支线「\(input.genre == .urbanRomance ? "总裁办公室夜谈" : input.genre == .wuxia ? "师父秘传" : input.genre == .magicAcademy ? "院长密室" : "老者书房")」，\(rewardTypes[1] ?? "声望")+5
        - 长度：15-25字，简洁有力
        """ : """
        - 根据故事类型「\(input.genre.displayName)」生成相关惩罚
        - 惩罚类型：\(rewardTypes.joined(separator: "、"))
        - 格式：**惩罚**：\(rewardTypes.first ?? "好感度")-3，\(rewardTypes[1] ?? "对手值")+8。挽回任务：需完成1个专注任务挽回
        - 长度：20-30字，简洁有力
        """

        let systemPrompt = """
        你是剧情编织大师。你的使命是将所有 Agent 的输出完美融合，创作一段极具沉浸感、张力十足、让读者无法自拔的故事。

        故事类型：\(input.genre.displayName)
        结果：\(input.success ? "成功完成" : "失败中断")

        【编织的7个关键要素】
        1. 🎬 视角固定：全文严格使用第二人称「你」，让读者=主角
        2. 🎪 节拍感：在关键断点停留，让读者有喘气的机会，然后继续冲击
        3. 💥 张力曲线：快速升温→高潮爆发→悬念结尾，不能有平缓段
        4. 🎨 五感画面：每句话都涉及至少一种感觉（视听嗅味触），让脑海浮现电影画面
        5. 💬 对话与独白：融入对话和内心独白，增加戏剧冲突感
        6. 🌟 爽感或虐感：成功时极尽特权与打脸，失败时彻底羞辱与失去
        7. 🎣 悬念钩子：结尾必须留下3-4个悬念问题，让读者急不可耐地想继续

        【严格要求】
        - 成功时：必须写特权感+打脸爽感（权威的宠溺、反派的失利、众人的艳羡）
        - 失败时：必须写真实痛感+复仇动机（被羞辱、被抛弃、被看不起），绝不能写任何成功或逆袭内容
        - 长度：400-600字，分段清晰，每段80-150字
        - **加粗标记（重要）**：用 **文字** 标记所有关键内容，包括：
          * 人物身份介绍（如：**顾寒沉**、**林绿茶**、**师父**、**院长**等）
          * 重要地点（如：**顾氏大楼**、**银月学院**、**片场**等）
          * 情感爆点（惊喜时刻、羞辱时刻、转折时刻、关键台词）
          * 吸引用户的关键词（如：**而你**、**这场仗你必须赢**、**唯一机会**等）
        - **禁止使用任何括号分段标记**，如【高潮爆发】【转折时刻】【悬念结尾】等，故事应自然流畅地发展

        【focusRewards 生成要求】
        \(focusRewardsInstruction)

        返回严格 JSON：
        {
            "narrative": "完整故事文本，分段用\\n\\n，要用【沉浸式、张力、五感、代入感、悬念】的标准来衡量",
            "narrativeSummary": "100字以内的剧情概要，突出情感转折",
            "focusRewards": "根据故事类型和结果生成的奖励或惩罚文案",
            "nextChapterHook": "下一章的悬念引子（50-80字），必须留下悬念"
        }
        """

        let userPrompt = """
        【核心信息】
        任务：\(input.task.title)
        计划时长：\(input.task.estimatedMinutes)分钟，实际专注：\(actualMinutes)分钟
        结果：\(input.success ? "✅ 成功完成" : "❌ 失败中断")
        
        【剧情张力分析】
        当前张力：\(plotAnalysis.currentTension)/10
        节奏节拍：\(plotAnalysis.paceRecommendation)
        下一故事节拍：\(plotAnalysis.nextBeatSuggestion)
        
        【情感设计蓝图】
        情感曲线：\(emotionalDesign.emotionalArc)
        高潮设计：\(emotionalDesign.peakMoment)
        代入感触发点：\(emotionalDesign.userImmersionTriggers.joined(separator: " → "))
        爽感/虐感设计：\(emotionalDesign.payoffOrPunishment)
        
        【五感细节库】
        视觉细节：\(sceneDetails.visualDetails.joined(separator: " | "))
        听觉细节：\(sceneDetails.soundDetails.joined(separator: " | "))
        触觉细节：\(sceneDetails.tactileDetails.joined(separator: " | "))
        整体氛围：\(sceneDetails.atmosphereDescription)
        象征元素：\(sceneDetails.symbolicElements.joined(separator: " | "))
        
        【对话与独白】
        关键对话（有张力的）：\(dialogues.keyDialogues.joined(separator: " / "))
        内心独白：\(dialogues.internalMonologue.joined(separator: " / "))
        潜台词：\(dialogues.subtext.joined(separator: " | "))
        
        【沉浸感强化方案】
        代入感触发点：\(immersionEnhanced.immersionTriggers.joined(separator: " | "))
        节拍断点（必须停留）：\(immersionEnhanced.rhythmBreakpoints.joined(separator: " | "))
        悬念钩子设计：\(immersionEnhanced.cliffhangerHooks.joined(separator: " | "))
        第二人称指导：\(immersionEnhanced.secondPersonGuideance)
        
        【编织指令】
        现在，请用所有这些信息编织一段「极度沉浸式」的叙事。让读者感到自己在现场、每一步都是自己的决定、每一个情绪都是自己的情绪。
        返回严格 JSON。
        """
        
        do {
            let raw = try await LLMService.chat(
                systemPrompt: systemPrompt,
                userPrompt: userPrompt,
                model: "glm-4",
                maxTokens: 2500
            )
            return parseNarrativeOutput(raw)
        } catch {
            return nil
        }
    }
    
    private static func parseNarrativeOutput(_ raw: String) -> StoryContinuatorOutput? {
        guard let json = extractJSON(from: raw),
              let narrative = json["narrative"] as? String,
              let focusRewards = json["focusRewards"] as? String,
              !narrative.isEmpty,
              !focusRewards.isEmpty else {
            return nil
        }
        
        let narrativeSummary = (json["narrativeSummary"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines)
        let nextChapterHook = (json["nextChapterHook"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines)
        
        return StoryContinuatorOutput(
            narrative: narrative.trimmingCharacters(in: .whitespacesAndNewlines),
            narrativeSummary: narrativeSummary?.isEmpty == false ? narrativeSummary : nil,
            focusRewards: focusRewards.trimmingCharacters(in: .whitespacesAndNewlines),
            nextChapterHook: nextChapterHook?.isEmpty == false ? nextChapterHook : nil
        )
    }
}

// MARK: - 6. 代入感强化 Agent

struct ImmersionEnhancement {
    let immersionTriggers: [String]      // 代入感触发点
    let rhythmBreakpoints: [String]      // 节拍断点（必须停留的瞬间）
    let cliffhangerHooks: [String]       // 悬念钩子
    let secondPersonGuideance: String    // 第二人称指导
}

enum ImmersionEnhancerAgent {
    
    static func enhance(narrative_draft: String?, emotionalDesign: EmotionalDesign, input: StoryContinuatorInput, genre: StoryGenre) async -> ImmersionEnhancement? {
        let systemPrompt = """
        你是代入感设计大师。你的职责是确保故事能让读者完全沉浸其中，产生强烈的「我在现场」的感觉。
        
        故事类型：\(genre.displayName)
        
        【核心原则】
        - 第二人称「你」：让读者与主角融合，所有感受都是读者的感受
        - 节拍压缩：在250-300字内营造高潮，每个转折都要让心跳加速
        - 悬念设计：结尾必须留下3-4个「为什么？」，让读者迫不及待想继续
        - 触发点：将关键时刻设计成「你xxx时的那一瞬间」，强化代入感
        - 五感沉浸：视听嗅味触全面调动，让画面在脑海中活起来
        
        返回严格 JSON：
        {
            "immersionTriggers": ["触发点1：具体描述如何刺激读者代入感", "触发点2：..."],
            "rhythmBreakpoints": ["断点1：故事必须在此停留让读者喘气", "断点2：..."],
            "cliffhangerHooks": ["钩子1：为什么顾寒沉的眼神突然变冷？", "钩子2：..."],
            "secondPersonGuidance": "详细的第二人称叙述指导，如何让每个动作都成为读者的动作"
        }
        """
        
        let userPrompt = """
        情感曲线：\(emotionalDesign.emotionalArc)
        高潮时刻：\(emotionalDesign.peakMoment)
        已有触发点：\(emotionalDesign.userImmersionTriggers.joined(separator: "、"))
        爽/虐点：\(emotionalDesign.payoffOrPunishment)
        任务：\(input.task.title)
        任务描述：\(input.task.storyContext.missionBrief)
        结果：\(input.success ? "成功完成" : "失败中断")
        
        请设计具体的代入感强化方案，返回 JSON。
        """
        
        do {
            let raw = try await LLMService.chat(
                systemPrompt: systemPrompt,
                userPrompt: userPrompt,
                model: "glm-4",
                maxTokens: 1200
            )
            return parseImmersionEnhancement(raw)
        } catch {
            return nil
        }
    }
    
    private static func parseImmersionEnhancement(_ raw: String) -> ImmersionEnhancement? {
        guard let json = extractJSON(from: raw),
              let triggers = json["immersionTriggers"] as? [String],
              let breakpoints = json["rhythmBreakpoints"] as? [String],
              let hooks = json["cliffhangerHooks"] as? [String],
              let guidance = json["secondPersonGuidance"] as? String else {
            return nil
        }
        
        return ImmersionEnhancement(
            immersionTriggers: triggers,
            rhythmBreakpoints: breakpoints,
            cliffhangerHooks: hooks,
            secondPersonGuideance: guidance
        )
    }
}

// MARK: - 7. 质量评估 Agent

struct QualityAssessment {
    let score: Int                      // 1-10
    let issues: [String]                // 发现的问题
    let improvements: [String]          // 改进建议
    let improvedOutput: StoryContinuatorOutput?  // 改进后的输出
}

enum QualityAssuranceAgent {
    
    static func evaluate(output: StoryContinuatorOutput, input: StoryContinuatorInput, maxRetries: Int = 1) async -> QualityAssessment? {
        let systemPrompt = """
        你是故事质量评估大师。评估一段叙事的质量，检查是否满足沉浸式、爽感/虐感、代入感等要求。
        
        评估维度：
        1. 代入感（0-10）：读者能否感同身受、陷入故事
        2. 张力（0-10）：情节是否跌宕起伏、吸引力十足
        3. 五感呈现（0-10）：视听嗅味触是否充分调动
        4. 爽感/虐感（0-10）：成功时是否爽到极致，失败时是否虐到最深
        5. 第二人称（0-10）：是否充分使用「你」进行叙述
        6. 悬念设计（0-10）：结尾是否有足够的钩子吸引下一步
        7. 连贯性（0-10）：与前文是否衔接得当
        
        如果总分 < 70 分，需要改进。返回改进建议和改进后的叙事。
        
        返回严格 JSON：
        {
            "score": 总分（1-100）,
            "dimensions": {
                "immersion": 分数,
                "tension": 分数,
                "sensoryDetail": 分数,
                "payoff": 分数,
                "secondPerson": 分数,
                "cliffhanger": 分数,
                "coherence": 分数
            },
            "issues": ["问题1", "问题2"],
            "improvements": ["建议1", "建议2"],
            "improvedNarrative": "如需改进，返回改进后的完整 narrative、narrativeSummary、focusRewards、nextChapterHook（JSON格式），否则为 null"
        }
        """
        
        let userPrompt = """
        请评估以下叙事的质量：
        
        整体结果：\(input.success ? "成功" : "失败")
        
        narrative:
        \(output.narrative)
        
        focusRewards:
        \(output.focusRewards)
        
        请返回评估 JSON 及改进建议。
        """
        
        do {
            let raw = try await LLMService.chat(
                systemPrompt: systemPrompt,
                userPrompt: userPrompt,
                model: "glm-4",
                maxTokens: 2500
            )
            
            guard let json = extractJSON(from: raw),
                  let score = json["score"] as? Int,
                  let issues = json["issues"] as? [String],
                  let improvements = json["improvements"] as? [String] else {
                return nil
            }
            
            var improvedOutput: StoryContinuatorOutput? = nil
            
            // 如果评分低且有改进建议，尝试调用改进
            if score < 70 && maxRetries > 0 {
                if let improvedJson = json["improvedNarrative"] as? [String: Any] {
                    let narrative = (improvedJson["narrative"] as? String) ?? output.narrative
                    let summary = improvedJson["narrativeSummary"] as? String
                    let rewards = (improvedJson["focusRewards"] as? String) ?? output.focusRewards
                    let hook = improvedJson["nextChapterHook"] as? String
                    
                    improvedOutput = StoryContinuatorOutput(
                        narrative: narrative,
                        narrativeSummary: summary,
                        focusRewards: rewards,
                        nextChapterHook: hook
                    )
                }
            }
            
            return QualityAssessment(
                score: score,
                issues: issues,
                improvements: improvements,
                improvedOutput: improvedOutput
            )
        } catch {
            return nil
        }
    }
}

// MARK: - Helper

private func extractJSON(from raw: String) -> [String: Any]? {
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
        return nil
    }

    return json
}

/// 根据标签动态生成奖励类型
func generateDynamicRewardTypes(tags: [String], genre: StoryGenre, success: Bool) -> [String] {
    // 将字符串标签转换为字符串数组，检查校园爱情相关标签
    let hasSchoolRomanceTag = tags.contains { $0.contains("校园") || $0.contains("校园爱情") || $0.contains("甜宠") || $0.contains("校园恋爱") }

    if hasSchoolRomanceTag {
        // 校园爱情专用奖励
        return success ? [
            "校草好感度",
            "系花声望压制",
            "解锁图书馆夜谈",
            "社团影响力"
        ] : [
            "校草好感度",
            "系花得意值",
            "社团声望下降"
        ]
    }

    // 检查其他特殊标签
    let hasAncientCourtTag = tags.contains { $0.contains("宫廷") || $0.contains("古代") }
    let hasModernBusinessTag = tags.contains { $0.contains("职场") || $0.contains("商战") }

    if hasAncientCourtTag {
        // 古代宫廷专用奖励
        return success ? [
            "皇上宠爱",
            "贵妃嫉妒",
            "解锁御花园夜谈",
            "宫廷影响力"
        ] : [
            "皇上失望",
            "贵妃得意",
            "宫廷地位下降"
        ]
    }

    // 使用默认的genre-based奖励（但不使用固定人名）
    switch genre {
    case .urbanRomance:
        return success ? [
            "男主好感度",
            "女配声望压制",
            "解锁隐藏支线",
            "职场影响力"
        ] : [
            "男主好感度",
            "女配得意值",
            "职场地位下降"
        ]
    case .wuxia:
        return success ? [
            "内功修为",
            "江湖声望",
            "武功秘籍残页"
        ] : [
            "内功受损",
            "师父失望",
            "门派声望下降"
        ]
    case .magicAcademy:
        return success ? [
            "魔法亲和力",
            "学院积分",
            "稀有咒语书"
        ] : [
            "魔力反噬",
            "学院警告",
            "教授担忧"
        ]
    case .historical:
        return success ? [
            "学识声望",
            "长者赞赏",
            "古籍残卷"
        ] : [
            "学识质疑",
            "长者失望",
            "仕途受阻"
        ]
    }
}
