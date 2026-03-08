//
//  ThreeAgentOrchestrator.swift
//  PlotPlayer
//
//  3-Agent编排器 - 高质量故事续写，15秒内完成
//  整合原7-Agent系统，优化性能
//

import Foundation

/// 3-Agent系统：高质量故事续写，15秒内完成
/// 流程：故事架构师(5秒) → 叙事创作师(7秒) → 质量卫士(3秒)
enum ThreeAgentOrchestrator {

    /// 优化后的3-Agent系统，专注于稳定性和速度
    /// 流程：故事架构师(3次重试) → 叙事创作师(3次重试) → 质量卫士(可选)
    static func generateStoryProgression(input: StoryContinuatorInput) async -> StoryContinuatorOutput? {
        guard LLMService.isConfigured else { return nil }

        let startTime = Date()
        #if DEBUG
        print("[ThreeAgentOrchestrator] 🚀 开始3-Agent流程...")
        #endif

        // Agent 1: 故事架构师（增加重试次数到3次以提高稳定性）
        #if DEBUG
        print("[ThreeAgentOrchestrator] 1️⃣ 故事架构师...")
        #endif
        let architectStart = Date()
        var architectOutput: StoryArchitectOutput?
        for attempt in 1...3 {
            architectOutput = await StoryArchitectAgent.analyze(input: input)
            if architectOutput != nil {
                #if DEBUG
                print("[ThreeAgentOrchestrator] ✅ 故事架构师第\(attempt)次尝试成功")
                #endif
                break
            }
            #if DEBUG
            print("[ThreeAgentOrchestrator] ⚠️ 故事架构师第\(attempt)次尝试失败")
            #endif
        }

        guard let architectOutput = architectOutput else {
            #if DEBUG
            print("[ThreeAgentOrchestrator] ❌ 故事架构师3次尝试均失败，降级到简化版")
            #endif
            return await fallbackToSimplified(input: input)
        }
        let architectDuration = Date().timeIntervalSince(architectStart)
        #if DEBUG
        print("[ThreeAgentOrchestrator] ✅ 故事架构师完成，耗时: \(Int(architectDuration))秒")
        #endif

        // Agent 2: 叙事创作师（增加重试次数到3次以提高稳定性）
        #if DEBUG
        print("[ThreeAgentOrchestrator] 2️⃣ 叙事创作师...")
        #endif
        let creatorStart = Date()
        var creatorOutput: NarrativeCreatorOutput?
        for attempt in 1...3 {
            creatorOutput = await NarrativeCreatorAgent.create(
                architect: architectOutput,
                input: input
            )
            if creatorOutput != nil {
                #if DEBUG
                print("[ThreeAgentOrchestrator] ✅ 叙事创作师第\(attempt)次尝试成功")
                #endif
                break
            }
            #if DEBUG
            print("[ThreeAgentOrchestrator] ⚠️ 叙事创作师第\(attempt)次尝试失败")
            #endif
        }

        guard let creatorOutput = creatorOutput else {
            #if DEBUG
            print("[ThreeAgentOrchestrator] ❌ 叙事创作师3次尝试均失败，降级到简化版")
            #endif
            return await fallbackToSimplified(input: input)
        }
        let creatorDuration = Date().timeIntervalSince(creatorStart)
        #if DEBUG
        print("[ThreeAgentOrchestrator] ✅ 叙事创作师完成，耗时: \(Int(creatorDuration))秒")
        #endif

        // 检查总耗时，如果超过10秒则跳过质量评估（优化响应速度）
        let totalSoFar = Date().timeIntervalSince(startTime)
        if totalSoFar > 10 {
            #if DEBUG
            print("[ThreeAgentOrchestrator] ⚠️ 总耗时已超过10秒，跳过质量评估以确保响应速度")
            #endif
            return creatorOutput.toContinuatorOutput()
        }

        // Agent 3: 质量卫士（失败不影响结果，可选优化）
        #if DEBUG
        print("[ThreeAgentOrchestrator] 3️⃣ 质量卫士...")
        #endif
        let guardStart = Date()
        let guardOutput = await QualityGuardAgent.evaluate(
            creator: creatorOutput,
            input: input
        )
        let guardDuration = Date().timeIntervalSince(guardStart)

        let totalDuration = Date().timeIntervalSince(startTime)
        #if DEBUG
        print("[ThreeAgentOrchestrator] ✅ 3-Agent流程完成")
        print("[ThreeAgentOrchestrator] 📊 性能统计：架构\(Int(architectDuration))s | 创作\(Int(creatorDuration))s | 质保\(Int(guardDuration))s | 总计\(Int(totalDuration))s")
        #endif

        // 质量卫士失败不影响最终结果，使用创作师的输出
        return guardOutput?.finalOutput ?? creatorOutput.toContinuatorOutput()
    }

    // 降级到简化版
    private static func fallbackToSimplified(input: StoryContinuatorInput) async -> StoryContinuatorOutput? {
        #if DEBUG
        print("[ThreeAgentOrchestrator] 降级到简化版续写Agent")
        #endif

        // 直接实现简化版逻辑，避免访问private方法
        let systemPrompt = buildFallbackSystemPrompt(genre: input.genre)
        let userPrompt = buildFallbackUserPrompt(input: input)

        do {
            let raw = try await LLMService.chat(
                systemPrompt: systemPrompt,
                userPrompt: userPrompt,
                model: "glm-4",
                maxTokens: 3000  // 与 StoryContinuatorAgent 保持一致，确保降级方案稳定
            )
            return parseFallbackResponse(raw)
        } catch {
            #if DEBUG
            print("[ThreeAgentOrchestrator] 降级方案调用失败: \(error.localizedDescription)")
            #endif
            return nil
        }
    }

    // 简化版的prompt构建
    private static func buildFallbackSystemPrompt(genre: StoryGenre) -> String {
        let genreDesc: String
        let styleGuide: String
        switch genre {
        case .urbanRomance:
            genreDesc = "职场逆袭恋爱爽文"
            styleGuide = """
            核心设定：主角、霸总/权威人物、反派/对手
            正向爽点（成功）：特权感+打脸快感
            负向虐点（失败）：真实痛感+复仇动机
            """
        case .wuxia:
            genreDesc = "武侠江湖"
            styleGuide = """
            正向爽点（成功）：特权+打脸
            负向虐点（失败）：羞辱+失去
            """
        case .magicAcademy:
            genreDesc = "魔法学院"
            styleGuide = """
            正向爽点（成功）：特权+打脸
            负向虐点（失败）：羞辱+失去
            """
        case .historical:
            genreDesc = "历史穿越"
            styleGuide = """
            正向爽点（成功）：特权+打脸
            负向虐点（失败）：羞辱+失去
            """
        }

        // 奖励模板
        let defaultRewards: String
        switch genre {
        case .urbanRomance:
            defaultRewards = "**奖励**：专注时间+25分钟，影响力+10"
        case .wuxia:
            defaultRewards = "**奖励**：专注时间+25分钟，内功修为+10"
        case .magicAcademy:
            defaultRewards = "**奖励**：专注时间+25分钟，魔法亲和力+10"
        case .historical:
            defaultRewards = "**奖励**：专注时间+25分钟，学识声望+10"
        }

        let boldExamples: String
        switch genre {
        case .urbanRomance:
            boldExamples = "**那个男人的目光冷冽如冰**、**所有人的嘲笑声像刀子一样**、**今夜就是翻身的机会**、**总裁办公室的空气凝固了**"
        case .wuxia:
            boldExamples = "**师父今日格外严厉**、**这一刻的羞耻将永远铭刻在心**、**仇敌的身影突然出现**、**练功房里死一般的寂静**"
        case .magicAcademy:
            boldExamples = "**教授震惊的眼神说明了一切**、**黑暗即将吞噬整个学院**、**魔力在体内疯狂涌动**、**预言的阴影笼罩着每个人**"
        case .historical:
            boldExamples = "**那位长者的失望眼神刺痛了你的心**、**时代的洪流正无情地碾压着每一个人**、**考场内的气氛压抑得让人窒息**、**金榜题名的梦想破灭了**"
        }

        return """
        你是「专注羊」的故事大师。用户完成专注任务后，根据结果续写一段**极度沉浸式、张力十足**的剧情。

        故事类型：\(genreDesc)
        \(styleGuide)

        ═══════════════════════════════════════════════════════════════════════════════
        【极其重要的开场写作指令 - 必须严格遵守！】
        ═══════════════════════════════════════════════════════════════════════════════

        ⛔ 禁止介绍式开场写法（一票否决）：
        ❌ 错误："你，林晓月，一个被仙界视为废材的凡人女童..."
        ❌ 错误："你是集团总裁的女儿，被继母陷害..."
        ❌ 错误："你，某某，穿越到了古代..."

        ⛔ 禁止陈词滥调和模板化表达（一票否决）：
        ❌ 错误："月光如水"、"星光璀璨"、"寂静的夜晚"
        ❌ 错误："微风轻拂"、"鸟语花香"、"春暖花开"
        ❌ 错误："心跳如雷"、"手心出汗"、"浑身颤抖"
        ❌ 错误："所有的目光都集中在你身上"、"全场鸦雀无声"
        ❌ 错误："脑海中浮现出..."、"一道灵光闪过..."
        ❌ 错误："你的眼泪流了下来"、"嘴角勾起一抹冷笑"

        ✅ 正确的开场写法（创新独特，拒绝套路）：
        • 根据当前任务的具体场景，创造独特的开场
        • 使用具体的、细节化的描写，而非泛泛之词
        • 让读者感到"这个场景是真实的"，而非"这是套路"
        • 每次续写都必须有不同的开场方式，禁止重复

        📌 创新黄金法则：
        • 开头必须具体到当前任务，不能通用化
        • 环境描写要贴合当前场景，不能套用"月光如水"等
        • 人物反应要符合性格和当前状态，不能公式化
        • 感官描写要真实，不能滥用形容词堆砌

        ═══════════════════════════════════════════════════════════════════════════════

        ## 一、 叙事视角与代入感规定
        *   **人称**：严格使用**第二人称"你"**进行叙述，确保读者深度代入主角。
        *   **执行标准**：
            1.  **必须**让"你"作为所有感官体验、动作和决策的承受者与执行者。
            2.  **禁止**机械重复"你"开头的句式。应通过环境描写、动作描写自然融入，例如：
                *   ✅ 雨水打在脸上，冰冷的触感让你猛然清醒。
                *   ✅ 指尖划过泛黄的书页，一个被遗忘的名字映入眼帘。
                *   ❌ 你感到雨水打在脸上。你感到冰冷。你清醒了。

        ## 二、 人物生成规定
        *   **核心原则**：**严禁**使用任何预设或上文中出现过的固定人物姓名（例如：顾寒沉、林晚晴、苏清婉等）。
        *   **生成要求**：
            1.  **每次生成都必须创造全新人物**，其身份、外貌、气质需完全契合当前故事背景与上下文。
            2.  **使用描述性称呼**：用其身份、关系、外貌特征来指代，例如：
                *   ✅ 那位身着墨色西装的总裁、你的师父、角落里咳嗽的病弱公子、红衣少女。
                *   ❌ 顾寒沉、林师尊、王公子、苏师妹。

        ## 三、 内容质量核心要素
        每次生成必须同时满足以下所有要素，这是评判质量的黄金标准：

        1.  **节拍与结构**：
            *   **快速升温**：开篇即切入紧张情境或揭示新冲突。
            *   **高潮爆发**：在中段设计一个情绪或剧情的爆发点（逆转、对峙、重大发现）。
            *   **悬念收尾**：在结尾处自然设置1-2个强有力的悬念钩子（"为什么？""接下来会怎样？"），引导后续期待。

        2.  **沉浸式描写**：
            *   至少调动**三种不同的感官**（视觉、听觉、触觉、嗅觉、味觉）进行描写，构建立体场景。

        3.  **对话与内心**：
            *   有机融入**2-3段**关键对话或内心独白，用于推进剧情或揭示人物心理。

        4.  **情绪浓度**：
            *   将"爽感"（逆袭、打脸、获得）或"虐感"（压迫、失去、背叛）推向极致，引发强烈情感共鸣。

        ## 四、 渐进式叙事要求（极其重要，必须严格遵守）
        故事进展必须合理、渐进、有逻辑，绝不能突然极端化！

        ✅ 成功场景的渐进式表现：
        - **小幅进步**：主角展现出的能力提升应该是渐进的，如"你比上次更加专注"、"这次你抓住了关键点"
        - **逐步认可**：权威人物的认可应该是逐步的，如"他眼中闪过一丝惊讶"、"难得地点了点头"
        - **微小优势**：获得的利益应该是合理的，如"这让你在下次会议中更有底气"、"对手的小失误让你看到了机会"
        - **铺垫未来**：成功的意义在于为后续发展奠定基础，而非瞬间解决所有问题
        - ❌ 严禁：主角突然变得无所不能、权威人物突然完全臣服、对手瞬间彻底失败

        ✅ 失败场景的渐进式表现：
        - **具体挫折**：主角遭遇的应该是具体的、可理解的失败，如"准备不够充分"、"关键时刻分心了"
        - **温和失望**：权威人物的反应应该是合理的，如"他叹了口气"、"失望地摇了摇头"
        - **对手得势**：对手的优势应该是暂时的、有理由的，如"他抓住了你的失误"、"这次他确实准备得更充分"
        - **挽回余地**：失败应该留下改进的空间，如"下次你会做得更好"、"你找到了问题所在"
        - ❌ 严禁：主角突然完全崩溃、权威人物彻底放弃、所有人彻底鄙视

        ## 四、 加粗标记规范（极其重要）
        此为增强文本表现力和冲击力的关键格式要求，**必须严格遵守**。

        *   **加粗对象**：必须是承载关键信息、情感或转折的**完整句子或完整分句**。
            *   ❌ 错误示例（禁止）：只加粗**词语**，如**顾寒沉**、**愤怒**、**突然**。
            *   ✅ 正确示例（必须）：加粗**完整句/分句**，如**那位总裁的眼神骤然冷了下来**、**一股混杂着铁锈味的愤怒涌上喉头**、**就在你即将触碰到它的瞬间，异变发生了**。

        *   **必须加粗的句子类型**（包括但不限于）：
            *   **主角核心状态**：**你是家族中那个灵力始终无法凝聚的废柴**。
            *   **强烈情感爆发**：**无尽的悔恨像冰锥一样刺穿了你的心脏**。
            *   **剧情关键转折**：**你撕碎了面前的契约，碎片如雪片般纷纷落下**。
            *   **重要动作/反应**：**你的手稳如磐石，扣下了扳机**。
            *   **决定性内心独白**：**你知道，从这一刻起，一切都将不同**。

        *   **加粗密度要求**：
            *   在单次生成的400-550字内容中，**必须有20%-25%的文字（约20-30个完整句子）被加粗**。
            *   平均每段应包含**3-5个**加粗句子，确保视觉节奏感。

        返回严格JSON：
        {"narrative":"完整故事，400-550字。用**文字**标记20-30处关键内容（约占全文20%）。","narrativeSummary":"概要","focusRewards":"\(defaultRewards)","nextChapterHook":"悬念引子"}

        输出必须是合法 JSON。
        """
    }

    private static func buildFallbackUserPrompt(input: StoryContinuatorInput) -> String {
        let outcome = input.success ? "✅ 成功完成" : "❌ 失败中断"
        let recent = input.previousParagraphs.suffix(3).map { $0.content }.joined(separator: "\n\n")
        let recentContext = recent.isEmpty ? "（开场阶段）" : recent.prefix(300)

        let failureWarning = !input.success ? """

        【⚠️ 失败叙事严格要求（渐进式）】
        本次结果为失败！你必须创作虐文：
        - 主角的具体挫折：准备不足、关键时刻失误、能力暂时不够
        - 权威人物的温和失望：叹气、摇头、眼中闪过失望
        - 对手的合理得势：抓住失误、准备更充分、暂时领先
        - 主角的挽回空间：找到问题所在、下次改进的决心
        - 结尾激发复仇动机，但留下挽回余地

        禁止任何夸赞、成功、逆袭内容！
        禁止极端化描写：彻底崩溃、所有人完全鄙视、毫无希望等
        """ : ""

        return """
        【任务信息】
        任务：\(input.task.title)
        描述：\(input.task.storyContext.missionBrief)
        实际专注：\(input.actualMinutes)分钟
        本次结果：\(outcome)\(failureWarning)

        【已有故事】
        \(recentContext)

        请续写本任务的结局 narrative、narrativeSummary 和对应的 focusRewards，返回 JSON。
        """
    }

    private static func parseFallbackResponse(_ raw: String) -> StoryContinuatorOutput? {
        guard let json = extractJSON(from: raw),
              let narrative = json["narrative"] as? String,
              !narrative.isEmpty else {
            #if DEBUG
            print("[parseFallbackResponse] ❌ 无法提取 narrative")
            #endif
            return nil
        }

        // 安全检查：确保 narrative 不包含原始 JSON 结构
        if isNarrativeContaminated(narrative) {
            #if DEBUG
            print("[parseFallbackResponse] ❌ narrative 包含原始 JSON 污染")
            #endif
            return nil
        }

        let summary = (json["narrativeSummary"] as? String)
        let rewards = (json["focusRewards"] as? String) ?? "**奖励**：专注时间+25分钟，影响力+10"
        let hook = (json["nextChapterHook"] as? String)

        #if DEBUG
        print("[parseFallbackResponse] ✅ 解析成功，叙事长度: \(narrative.count)")
        #endif

        return StoryContinuatorOutput(
            narrative: narrative,
            narrativeSummary: summary?.isEmpty == false ? summary : nil,
            focusRewards: rewards,
            nextChapterHook: hook?.isEmpty == false ? hook : nil
        )
    }
}

// MARK: - Agent 1: 故事架构师

struct StoryArchitectOutput {
    // 情节分析
    let currentTension: Int
    let paceRecommendation: String
    let conflictPoints: [String]
    let characterStates: [String: String]

    // 情感设计
    let emotionalArc: String
    let peakMoment: String
    let userImmersionTriggers: [String]
    let payoffOrPunishment: String

    // 叙事框架（给下一个Agent的指导）
    let narrativeFramework: String
}

enum StoryArchitectAgent {

    static func analyze(input: StoryContinuatorInput) async -> StoryArchitectOutput? {
        let genreDisplayName = input.genre.displayName
        let success = input.success
        let genre = input.genre

        // 从已有内容中提取标签
        let tags = TagInterpreter.extractTagsFromContext(paragraphs: input.previousParagraphs, genre: genre)

        // 根据标签生成动态的黄金核心
        let dynamicGoldenCore = TagInterpreter.generateDynamicGoldenCore(
            tags: tags,
            genre: genre,
            userGoal: input.task.title
        )

        // 获取爆款网文方法论
        let webNovelMethodology = WebNovelMethodologyEngine.forGenre(genre)
        let methodologyPrompt = webNovelMethodology.generateFullPrompt()

        let systemPrompt = """
        你是故事架构师。负责分析剧情并设计情感蓝图。

        故事类型：\(genreDisplayName)
        本次结果：\(success ? "成功完成" : "失败中断")

        ═══════════════════════════════════════════════════════════════════════════════
        【极其重要的开场写作指令 - 必须严格遵守！】
        ═══════════════════════════════════════════════════════════════════════════════

        ⛔ 禁止介绍式开场写法（一票否决）：
        ❌ 错误："你，林晓月，一个被仙界视为废材的凡人女童..."
        ❌ 错误："你是集团总裁的女儿，被继母陷害..."
        ❌ 错误："你，某某，穿越到了古代..."

        ⛔ 禁止陈词滥调和模板化表达（一票否决）：
        ❌ 错误："月光如水"、"星光璀璨"、"寂静的夜晚"
        ❌ 错误："微风轻拂"、"鸟语花香"、"春暖花开"
        ❌ 错误："心跳如雷"、"手心出汗"、"浑身颤抖"
        ❌ 错误："所有的目光都集中在你身上"、"全场鸦雀无声"
        ❌ 错误："脑海中浮现出..."、"一道灵光闪过..."
        ❌ 错误："你的眼泪流了下来"、"嘴角勾起一抹冷笑"

        ✅ 正确的开场写法（创新独特，拒绝套路）：
        • 根据当前任务的具体场景，创造独特的开场
        • 使用具体的、细节化的描写，而非泛泛之词
        • 让读者感到"这个场景是真实的"，而非"这是套路"
        • 每次续写都必须有不同的开场方式，禁止重复

        📌 创新黄金法则：
        • 开头必须具体到当前任务，不能通用化
        • 环境描写要贴合当前场景，不能套用"月光如水"等
        • 人物反应要符合性格和当前状态，不能公式化
        • 感官描写要真实，不能滥用形容词堆砌

        ═══════════════════════════════════════════════════════════════════════════════

        \(methodologyPrompt)

        【当前故事黄金核心】
        一句话钩子：\(dynamicGoldenCore.oneSentenceHook)
        核心看点：\(dynamicGoldenCore.coreAppeal)
        情感核心：\(dynamicGoldenCore.emotionalCore)

        【渐进式叙事原则（核心指导）】
        故事进展必须合理、渐进、有逻辑，绝不能突然极端化！

        \(success ? """
        ✅ 成功场景的渐进式设计：
        - 主角的能力提升应该是渐进的，展现"比上次更好"而非"无所不能"
        - 权威人物的认可应该是逐步的，从"惊讶"到"点头"到"认可"
        - 获得的利益应该是合理的、符合当前水平的，如"微小优势"、"改善机会"
        - 成功的意义在于为后续发展奠定基础，而非瞬间解决所有问题
        - 设计"小确幸"而非"大爆发"，让读者感受到持续进步的喜悦

        ❌ 严禁设计：
        - 主角突然变得强大无敌
        - 权威人物突然完全臣服或宠溺
        - 对手瞬间彻底失败或消失
        - 所有问题一次性解决
        """ : """
        ✅ 失败场景的渐进式设计：
        - 主角的挫折应该是具体的、可理解的，如"准备不足"、"关键时刻失误"
        - 权威人物的反应应该是合理的，从"期待"到"失望"到"叹息"
        - 对手的得势应该是暂时的、有理由的，如"抓住失误"、"准备更充分"
        - 失败应该留下改进空间和挽回余地
        - 设计"可挽回的挫折"而非"彻底毁灭"，让读者看到下次改进的希望

        ❌ 严禁设计：
        - 主角突然完全崩溃或一无是处
        - 权威人物彻底放弃或公开羞辱
        - 所有人突然完全鄙视主角
        - 毫无希望的绝望结局
        """)

        【第一步：剧情分析】
        - 评估当前张力（1-10的数字）
        - 分析节奏建议（"加速"/"平稳"/"高潮"）
        - 确定可用的冲突点（2-3个）
        - 分析角色当前状态
        - 评估主角当前能力水平（为渐进式设计提供基准）

        【第二步：情感设计】
        - 设计情感曲线描述（渐进式，避免突兀跳变）
        - 规划高潮时刻的具体场景（强度适中，符合当前水平）
        - 设计代入感触发点（2-3个）
        - 设计\(success ? "爽感" : "虐感")的具体形式（渐进式，避免极端）

        【第三步：叙事框架】
        - 为下一个Agent提供清晰的创作指导
        - 包括：场景设定、情感基调、关键元素
        - 强调：与前面故事的连接性、变化的渐进性、逻辑的合理性

        【输出格式要求】
        你必须返回以下格式的严格JSON，不要包含任何其他文字：
        {
            "currentTension": 1-10的数字,
            "paceRecommendation": "加速/平稳/高潮",
            "conflictPoints": ["冲突点1", "冲突点2"],
            "characterStates": {"角色名": "状态描述"},
            "emotionalArc": "情感曲线描述",
            "peakMoment": "高潮时刻场景描述",
            "userImmersionTriggers": ["触发点1", "触发点2"],
            "payoffOrPunishment": "\(success ? "爽感" : "虐感")具体形式描述",
            "narrativeFramework": "给叙事创作师的指导，包括场景设定、情感基调、关键元素"
        }

        ⚠️ 重要：必须返回合法的JSON格式，不要包含任何JSON之外的文字或解释。
        """

        let recentContext = input.previousParagraphs.suffix(3).map { $0.content }.joined(separator: "\n\n")
        let contextPreview = recentContext.isEmpty ? "（开场阶段）" : recentContext.prefix(300)

        let userPrompt = """
        【任务信息】
        任务：\(input.task.title)
        描述：\(input.task.storyContext.missionBrief)
        实际专注：\(input.actualMinutes)分钟

        【⚠️极其重要的章节信息】
        当前章节：\(input.currentChapterTitle)
        当前任务在章节中的位置：第\(input.currentTaskIndexInChapter + 1)个任务（每章共3个任务）
        是否当前章节的最后一个任务：\(input.isLastTaskInChapter ? "是" : "否")
        \(input.isLastTaskInChapter && input.nextChapterTitle != nil ? "下一章将是：\(input.nextChapterTitle!)" : "")

        ⛔ 严禁事项：
        - 禁止跳跃章节！必须续写当前章节的内容
        - 禁止在叙事中切换到下一章
        - 必须确保故事发生在\(input.currentChapterTitle)的框架内

        ✅ 正确做法：
        - 所有故事内容必须发生在当前章节的场景中
        - 故事推进必须符合当前章节的主题
        - 只有完成足够多的任务后才能进入下一章

        \(input.isLastTaskInChapter ? """
        【🔥章节末尾要求 - 极其重要！】
        这是\(input.currentChapterTitle)的最后一个任务！
        - 必须为\(input.nextChapterTitle ?? "下一章")做好铺垫和过渡
        - 故事结尾要自然引出下一章的开始，不要突兀
        - 可以设置悬念、伏笔或情节转折来衔接下一章
        - 让读者感到"这个章节结束了，但故事还在继续"
        """ : "")

        【已有剧情】
        \(contextPreview)

        【输出格式要求】
        你必须返回以下格式的严格JSON，不要包含任何其他文字：
        {
            "currentTension": 1-10的数字,
            "paceRecommendation": "加速/平稳/高潮",
            "conflictPoints": ["冲突点1", "冲突点2"],
            "characterStates": {"角色名": "状态描述"},
            "emotionalArc": "情感曲线描述",
            "peakMoment": "高潮时刻场景描述",
            "userImmersionTriggers": ["触发点1", "触发点2"],
            "payoffOrPunishment": "\(success ? "爽感" : "虐感")具体形式描述",
            "narrativeFramework": "给叙事创作师的指导，包括场景设定、情感基调、关键元素。⚠️ 必须确保所有故事内容发生在\(input.currentChapterTitle)\(input.isLastTaskInChapter ? "，并自然过渡到下一章" : "")"
        }

        ⚠️ 重要：必须返回合法的JSON格式，不要包含任何JSON之外的文字或解释。
        """

        do {
            let raw = try await LLMService.chat(
                systemPrompt: systemPrompt,
                userPrompt: userPrompt,
                model: "glm-4",
                maxTokens: 2500  // 增加到 2500，确保 JSON 完整
            )
            return parseArchitectOutput(raw)
        } catch {
            #if DEBUG
            print("[StoryArchitectAgent] 调用失败: \(error.localizedDescription)")
            #endif
            return nil
        }
    }

    private static func parseArchitectOutput(_ raw: String) -> StoryArchitectOutput? {
        #if DEBUG
        print("[StoryArchitectAgent] 开始解析JSON...")
        print("[StoryArchitectAgent] 原始响应长度: \(raw.count)")
        print("[StoryArchitectAgent] 原始响应前300字: \(String(raw.prefix(300)))")
        #endif

        guard let json = extractJSON(from: raw) else {
            #if DEBUG
            print("[StoryArchitectAgent] ❌ JSON提取失败")
            print("[StoryArchitectAgent] 尝试使用正则表达式提取字段...")
            #endif
            // 尝试使用正则表达式提取
            return parseArchitectOutputUsingRegex(raw)
        }

        #if DEBUG
        print("[StoryArchitectAgent] ✅ JSON提取成功")
        print("[StoryArchitectAgent] JSON键: \(json.keys.joined(separator: ", "))")
        #endif

        // 逐步检查每个必需字段，提供详细的错误信息
        let missingFields = NSMutableSet()
        if json["currentTension"] == nil { missingFields.add("currentTension") }
        if json["paceRecommendation"] == nil { missingFields.add("paceRecommendation") }
        if json["conflictPoints"] == nil { missingFields.add("conflictPoints") }
        if json["characterStates"] == nil { missingFields.add("characterStates") }
        if json["emotionalArc"] == nil { missingFields.add("emotionalArc") }
        if json["peakMoment"] == nil { missingFields.add("peakMoment") }
        if json["userImmersionTriggers"] == nil { missingFields.add("userImmersionTriggers") }
        if json["payoffOrPunishment"] == nil { missingFields.add("payoffOrPunishment") }
        if json["narrativeFramework"] == nil { missingFields.add("narrativeFramework") }

        guard let tension = json["currentTension"] as? Int,
              let pace = json["paceRecommendation"] as? String,
              let conflicts = json["conflictPoints"] as? [String],
              let states = json["characterStates"] as? [String: String],
              let arc = json["emotionalArc"] as? String,
              let peak = json["peakMoment"] as? String,
              let triggers = json["userImmersionTriggers"] as? [String],
              let payoff = json["payoffOrPunishment"] as? String,
              let framework = json["narrativeFramework"] as? String else {
            #if DEBUG
            print("[StoryArchitectAgent] ❌ JSON字段类型转换失败")
            #endif
            return nil
        }

        #if DEBUG
        print("[StoryArchitectAgent] ✅ 所有字段解析成功")
        #endif

        return StoryArchitectOutput(
            currentTension: tension,
            paceRecommendation: pace,
            conflictPoints: conflicts,
            characterStates: states,
            emotionalArc: arc,
            peakMoment: peak,
            userImmersionTriggers: triggers,
            payoffOrPunishment: payoff,
            narrativeFramework: framework
        )
    }

    /// 使用正则表达式解析StoryArchitect输出（当JSON解析失败时）
    private static func parseArchitectOutputUsingRegex(_ raw: String) -> StoryArchitectOutput? {
        func extractField(_ fieldName: String) -> String? {
            let pattern = "\"\\(fieldName)\"\\s*:\\s*\"([^\"]*(?:\"[^\"]*)*)\""
            guard let regex = try? NSRegularExpression(pattern: pattern, options: [.dotMatchesLineSeparators]),
                  let match = regex.firstMatch(in: raw, range: NSRange(raw.startIndex..., in: raw)),
                  let range = Range(match.range(at: 1), in: raw) else {
                return nil
            }
            return String(raw[range])
        }

        func extractArrayField(_ fieldName: String) -> [String]? {
            // 尝试匹配 "fieldName": ["item1", "item2", ...]
            let pattern = "\"\\(fieldName)\"\\s*:\\s*\\[([^\\]]*(?:\\][^\\]]*)*)\\]"
            guard let regex = try? NSRegularExpression(pattern: pattern, options: [.dotMatchesLineSeparators]),
                  let match = regex.firstMatch(in: raw, range: NSRange(raw.startIndex..., in: raw)),
                  let range = Range(match.range(at: 1), in: raw) else {
                return nil
            }
            let arrayContent = String(raw[range])
            // 分割数组项
            let items = arrayContent.components(separatedBy: ",").map { $0.trimmingCharacters(in: .whitespacesAndNewlines).trimmingCharacters(in: .init(charactersIn: "\"")) }
            return items.isEmpty ? nil : items
        }

        func extractIntField(_ fieldName: String) -> Int? {
            guard let str = extractField(fieldName) else { return nil }
            return Int(str)
        }

        // 提取字符串字段
        guard let pace = extractField("paceRecommendation"),
              let arc = extractField("emotionalArc"),
              let peak = extractField("peakMoment"),
              let payoff = extractField("payoffOrPunishment"),
              let framework = extractField("narrativeFramework") else {
            #if DEBUG
            print("[StoryArchitectAgent] ❌ 正则解析失败：缺少必需字段")
            #endif
            return nil
        }

        // 提取数组字段
        let conflicts = extractArrayField("conflictPoints") ?? []
        let triggers = extractArrayField("userImmersionTriggers") ?? []

        // 提取整数字段
        let tension = extractIntField("currentTension") ?? 50

        // 对于复杂的对象字段，使用简化版
        let states: [String: String] = [:] // 简化处理

        #if DEBUG
        print("[StoryArchitectAgent] ✅ 正则解析成功")
        #endif

        return StoryArchitectOutput(
            currentTension: tension,
            paceRecommendation: pace,
            conflictPoints: conflicts,
            characterStates: states,
            emotionalArc: arc,
            peakMoment: peak,
            userImmersionTriggers: triggers,
            payoffOrPunishment: payoff,
            narrativeFramework: framework
        )
    }
}

// MARK: - Agent 2: 叙事创作师

struct NarrativeCreatorOutput {
    let narrative: String
    let narrativeSummary: String?
    let focusRewards: String
    let nextChapterHook: String?

    // 元数据
    let dialogueCount: Int
    let boldMarkerCount: Int
    let secondPersonUsage: Int
    let sensoryDimensions: [String]

    func toContinuatorOutput() -> StoryContinuatorOutput {
        StoryContinuatorOutput(
            narrative: narrative,
            narrativeSummary: narrativeSummary,
            focusRewards: focusRewards,
            nextChapterHook: nextChapterHook
        )
    }
}

enum NarrativeCreatorAgent {

    static func create(architect: StoryArchitectOutput, input: StoryContinuatorInput) async -> NarrativeCreatorOutput? {
        let genre = input.genre
        let success = input.success

        // 从已有内容中提取标签
        let tags = TagInterpreter.extractTagsFromContext(paragraphs: input.previousParagraphs, genre: genre)

        // 根据标签生成动态的黄金核心
        let dynamicGoldenCore = TagInterpreter.generateDynamicGoldenCore(
            tags: tags,
            genre: genre,
            userGoal: input.task.title
        )

        // 获取人物关系图（现在也是基于标签的）
        let characterGraph = CharacterDatabase.getRelationshipGraph(for: genre)
        let characterPrompt = characterGraph.generateCharacterPrompt()

        // 获取爆款网文方法论（现在也是基于标签的）
        let webNovelMethodology = WebNovelMethodologyEngine.forGenre(genre)
        let methodologyPrompt = webNovelMethodology.generateFullPrompt()

        // 生成标签驱动的prompt
        let tagDrivenPrompt = generateTagDrivenPrompt(
            tags: tags,
            goldenCore: dynamicGoldenCore,
            genre: genre
        )

        // 根据标签动态生成奖励类型（而不是使用固定模板）
        let rewards = generateDynamicRewards(
            tags: tags,
            genre: genre,
            success: success,
            actualMinutes: input.actualMinutes
        )
        let actualMinutes = input.actualMinutes

        let failureNarrativeRequirement = !success ? """

        【⚠️ 失败叙事严格要求（必须遵守）】
        本次结果为**失败中断**，你必须创作**虐文**，严禁任何夸赞内容：

        ❌ 禁止出现的任何内容：
        - 禁止出现"你成功了"、"你做到了"、"你表现出色"等任何正向评价
        - 禁止出现权威人物对主角的认可、赞赏、夸奖
        - 禁止出现对手失利、失败、吃瘪等内容
        - 禁止出现周围人对主角的羡慕、敬佩、赞扬
        - 禁止出现主角能力提升、获得优势、转危为安等内容
        - 禁止出现任何形式的成功、逆袭、翻盘、翻转剧情
        - **禁止极端化描写**：主角彻底崩溃、所有人完全鄙视、毫无希望等

        ✅ 必须包含的内容（渐进式）：
        - 主角的具体挫折：准备不够充分、关键时刻失误、能力暂时不足
        - 权威人物的温和失望：叹气、摇头、眼中闪过失望
        - 对手的合理得势：抓住失误、准备更充分、暂时领先
        - 周围人的合理反应：轻视、摇头、小声议论
        - 主角的挽回空间：找到问题所在、下次改进的决心
        - 主角的内心不甘：想要证明自己、下次一定要赢的动机

        📝 渐进式虐文写作模板：
        - 开头：任务开始时的情况
        - 中段：你尝试努力，但因为具体原因失败了
        - 高潮：权威人物温和的失望/对手合理的小胜/周围人的理解式轻视
        - 结尾：你找到问题所在，发誓下次改进（留下挽回余地）

        结尾必须激发读者的「下次一定要赢」的动机，但不要写得毫无希望！
        """ : ""

        let systemPrompt = """
        你是叙事创作大师。负责创作极度沉浸式、张力十足的故事。

        故事类型：\(genre.displayName)
        结果：\(success ? "成功完成" : "失败中断")\(failureNarrativeRequirement)

        ═══════════════════════════════════════════════════════════════════════════════
        【🔥顶级网文写作风格指南（基于5部经典网文分析）】
        ═══════════════════════════════════════════════════════════════════════════════

        基于《明朝败家子》《武神主宰》《退婚当天，我闪婚了京圈第一大佬》《斗破苍穹》《娇软小人鱼在霸总文里被宠哭》的写作精髓：

        📖 【黄金开篇法】每次续写都要用新的开场方式
        ├─ 对话开场：「学废物资，帮我交一下作业。」一张试卷甩在你桌上...
        ├─ 动作开场：雨夜，破庙。你坐在火堆旁，突然——**剑气破空而来**...
        ├─ 冲突开场：「这就是你带来的新员工？」那个男人的声音里满是失望...
        ├─ 悬念开场：掌门大殿之上，所有人都在等你的答案。**跪下，还是死？**
        └─ 氛围开场：月光如银盘，漫天繁星。山崖之颠，你斜躺在草地之上...

        👤 【人物塑造】让人物立体生动
        ├─ 身份反差：表面败家实则学霸、废物天才实则强者、被弃千金实为大佬
        ├─ 性格复杂：外表嚣张内心谨慎、温柔外表下藏着锋芒、强者的脆弱时刻
        └─ 对话特色：霸总简短有力、学生青春活泼、古人典雅含蓄、反派阴阳怪气

        ⚡ 【情节推进】保持快节奏和张力
        ├─ 开头50字内必须进入冲突/悬念
        ├─ 每段都要有新的挑战或转折
        ├─ 用具体细节代替笼统描述（"握紧拳头指节发白"而非"很紧张"）
        └─ 五感描写：视觉（阳光镀金边）、听觉（风声雨声）、触觉（冰冷温暖）

        💬 【对话设计】让对话有潜台词和动作配合
        ├─ 潜台词：表面意思与真实意图不同
        ├─ 断句技巧：用断句制造节奏感（「你知道，她是...谁的未婚妻吗？」）
        └─ 行动伴随：「你说什么？」他**猛地站起来**，椅子被**撞倒**在地

        ═══════════════════════════════════════════════════════════════════════════════
        【极其重要的开场写作指令 - 必须严格遵守！】
        ═══════════════════════════════════════════════════════════════════════════════

        ⛔ 禁止介绍式开场写法（一票否决）：
        ❌ 错误："你，林晓月，一个被仙界视为废材的凡人女童..."
        ❌ 错误："你是集团总裁的女儿，被继母陷害..."
        ❌ 错误："你，某某，穿越到了古代..."

        ⛔ 禁止陈词滥调和模板化表达（一票否决）：
        ❌ 环境描写套路："月光如水"、"星光璀璨"、"夜色如墨"、"寂静的夜晚"
        ❌ 天气描写套路："微风轻拂"、"狂风呼啸"、"电闪雷鸣"
        ❌ 人物反应套路："心跳如雷"、"手心出汗"、"浑身颤抖"、"脸色煞白"
        ❌ 场景描写套路："所有的目光都集中在你身上"、"全场鸦雀无声"、"空气凝固了"
        ❌ 思维描写套路："脑海中浮现出..."、"一道灵光闪过..."、"突然想起了..."
        ❌ 表情描写套路："嘴角勾起一抹冷笑/微笑"、"眼中闪过一丝..."/"眉头紧锁"
        ❌ 动作描写套路："猛然惊醒"、"倒吸一口凉气"、"瘫坐在地"

        ✅ 创新写作要求（每次都必须不同）：
        • 根据当前任务的具体场景创造独特开场
        • 使用具体、细节化的描写，避免泛泛之词
        • 让读者感到"这是真实场景"，而非"这是套路"
        • 每次续写都必须创新，禁止重复使用相同的表达方式
        • 环境描写要贴合具体场景，不能通用化
        • 人物反应要符合性格和当前状态，不能公式化

        📌 创作黄金法则：
        • 开头50字内必须进入具体冲突场景
        • 描写要具体到当前任务的细节
        • 禁止套用任何常见的网文套路
        • 感官描写要真实可信，不能夸张堆砌

        ═══════════════════════════════════════════════════════════════════════════════

        \(characterPrompt)

        \(methodologyPrompt)

        \(tagDrivenPrompt)

        【创作流程 - 按此顺序思考】
        1. 五感细节设计：根据叙事框架设计视听嗅味触细节
        2. 人物选择：从人物关系图中选择2-3个相关角色参与本次剧情
        3. 对话与独白：生成5-8句关键对话和3-4句内心独白（符合人物性格）
        4. 代入感强化：
           - **全文最多30%句子以"你"开头**，避免重复
           - 节拍压缩：400-600字完成完整弧线
           - 悬念钩子：结尾留5-6个"为什么？"
        5. 编织最终叙事：
           - **开头50字内直接进入冲突场景**
           - 用**加粗完整句子**标记20-30处关键内容（约占全文20%）
           - 确保快速升温→高潮爆发→悬念结尾
           - 禁止使用【】括号分段标记
           - 人物互动要细腻，描写要栩栩如生

        【人称严格限制（必须遵守）】
        ❌ 严禁以下写法：
        - 连续三个句子以"你"开头，如"你...。你...。你..."
        - **每段都用"你"开头**（第一段"你..."，第二段"你..."，第三段"你..."）
        ✅ 正确：交替使用环境、动作、心理、对话开头，如"雨水打在脸上...。那个熟悉的身影...。你的心跳...。"
        ⚠️ 要求：
        - **全文最多30%句子以"你"开头**
        - **禁止连续两个段落都以"你"开头**
        - **禁止连续三个句子以"你"开头**

        【加粗严格限制（必须执行）】
        ❌ 严禁：不加粗或只加粗单个词
        ✅ 必须加粗完整句子，如**那个男人的目光冷冽如冰**
        ⚠️ 要求：**500-700字中必须有25-35处加粗完整句子（约占20%）**

        【质量标准】
        - 代入感：读者=主角，充分使用"你"但叙述要自然
        - 张力：跌宕起伏，有高潮有转折
        - 画面感：五感充分调动
        - \(success ? "爽感：权威认可、对手失利、众人艳羡" : "虐感：被羞辱、被抛弃、被看不起、孤立无援")
        - 悬念：强烈的继续欲望
        - 人物：至少涉及2-3个角色，人物互动细腻，描写栩栩如生，**每次生成全新人物**
        - 对话：5-8句关键对话，符合人物性格特点
        - 外貌：对出场人物要有细腻的外貌描写
        - 伏笔：合理利用人物秘密埋下伏笔

        【悬念式叙事要求（极其重要，必须严格遵守）】
        **禁止**在故事中直接交代主角的完整身世背景！让读者通过剧情逐步揭开：

        ✅ 正确做法：
        - 通过碎片化信息暗示背景：口袋里的旧照片、剑柄上的刻痕、只有主角知道的秘密
        - 通过其他角色的反应揭示身份：某人的震惊、陌生人的熟悉眼神、意外的称呼
        - 通过闪回片段暗示过去：突然浮现的记忆、梦境、熟悉的场景触发
        - 通过物品和细节埋下伏笔：神秘的信件、特殊的技能、不应该出现的知识

        ❌ 严禁做法：
        - 开头就写"你是XXX，穿越到了XXX"
        - 大段介绍主角的身世、来历、背景
        - 直接说明主角为什么在这个地方、面临什么处境
        - 用"你回忆起..."这种大段回忆的方式交代背景

        📝 示例对比：
        ❌ 错误："你是集团总裁的女儿，被继母陷害流落街头..."
        ✅ 正确："你口袋里装着一张泛黄的照片，照片上是两个人，其中一个已经被撕掉了。你不知道那个被撕掉的人是谁，但每次看到这张照片，心脏都会隐隐作痛..."

        【渐进式叙事要求（极其重要，必须严格遵守）】
        故事进展必须合理、渐进、有逻辑，绝不能突然极端化！

        ✅ 成功场景的渐进式表现：
        - **小幅进步**：主角展现出的能力提升应该是渐进的，如"你比上次更加专注"、"这次你抓住了关键点"
        - **逐步认可**：权威人物的认可应该是逐步的，如"他眼中闪过一丝惊讶"、"难得地点了点头"
        - **微小优势**：获得的利益应该是合理的，如"这让你在下次会议中更有底气"、"对手的小失误让你看到了机会"
        - **铺垫未来**：成功的意义在于为后续发展奠定基础，而非瞬间解决所有问题
        - ❌ 严禁：主角突然变得无所不能、权威人物突然完全臣服、对手瞬间彻底失败

        ✅ 失败场景的渐进式表现：
        - **具体挫折**：主角遭遇的应该是具体的、可理解的失败，如"准备不够充分"、"关键时刻分心了"
        - **温和失望**：权威人物的反应应该是合理的，如"他叹了口气"、"失望地摇了摇头"
        - **对手得势**：对手的优势应该是暂时的、有理由的，如"他抓住了你的失误"、"这次他确实准备得更充分"
        - **挽回余地**：失败应该留下改进的空间，如"下次你会做得更好"、"你找到了问题所在"
        - ❌ 严禁：主角突然完全崩溃、权威人物彻底放弃、所有人彻底鄙视

        🔗 故事连接性要求：
        - 每次续写必须与前面的故事情节自然衔接
        - 人物状态变化要有合理的原因和过程
        - 情感转变要符合逻辑，不能突兀跳变
        - 成功或失败都要符合任务的性质和主角的当前水平

        【加粗标记严格标准 - 加粗完整句子】
        ❌ 错误示例：只加粗词组，如**那个男人**、**失望**、**羞辱**（单个词）
        ✅ 正确示例：加粗完整句子，如**那个男人的目光冷冽如冰**、**你感到一阵羞辱涌上心头**、**手指紧紧抓着衣角**

        必须加粗的完整句子类型：
        - **人物身份和状态**：**你是公司最不起眼的实习生**、**那个严厉的上司今日格外严肃**
        - **情感爆发时刻**：**所有人的目光都集中在你身上**、**这一刻你感到前所未有的羞辱**
        - **关键转折点**：**就在这一刻，你决定反击**、**今夜就是你翻身的机会**
        - **心理活动**：**你告诉自己绝不能放弃**、**这是最后一次证明自己的机会**
        - **重要动作和反应**：**你的手指紧紧抓着衣角**、**呼吸变得急促**、**浑身发抖**

        ⚠️ 加粗密度要求：**全文20%的文字需要加粗**！
        - 500-700字的故事中，至少要有25-35处完整句子加粗
        - 每段至少3-5个完整句子加粗
        - 每个加粗必须是完整句子或完整的分句，不是单个词

        【focusRewards 生成要求】
        \(success ? "必须使用实际专注时间：\(actualMinutes)分钟。格式：**奖励**：专注时间+\(actualMinutes)分钟，\(rewards.first ?? "影响力")+10，解锁隐藏支线，\(rewards.count > 1 ? rewards[1] : "声望")+5" : "格式：**惩罚**：\(rewards.first ?? "好感度")-3，\(rewards.count > 1 ? rewards[1] : "对手值")+8。挽回任务：完成1个专注任务")

        【返回严格JSON格式】
        你必须返回以下格式的JSON，不要包含任何其他文字：
        {
            "narrative": "完整故事文本，500-700字，分段用\\n\\n。⚠️ 重要：narrative中不能包含任何奖励或惩罚内容，奖励信息单独放在focusRewards字段中。用**加粗完整句子**标记25-35处关键内容（约占全文20%）",
            "narrativeSummary": "100字内的情感转折概要",
            "focusRewards": "\(success ? "**奖励**：专注时间+\(actualMinutes)分钟，\(rewards.first ?? "影响力")+10，解锁隐藏支线，\(rewards.count > 1 ? rewards[1] : "声望")+5" : "**惩罚**：\(rewards.first ?? "好感度")-3，\(rewards.count > 1 ? rewards[1] : "对手值")+8。挽回任务：完成1个专注任务")",
            "nextChapterHook": "80-100字的悬念引子"
        }

        ⚠️ 重要：
        1. narrative字段中只能包含剧情文本，不能包含任何奖励或惩罚内容
        2. focusRewards字段必须使用实际专注时间\(actualMinutes)分钟
        3. 必须返回合法的JSON格式，不要包含任何其他文字
        """

        let userPrompt = """
        【叙事框架】
        \(architect.narrativeFramework)

        【情感蓝图】
        情感曲线：\(architect.emotionalArc)
        高潮时刻：\(architect.peakMoment)
        代入触发点：\(architect.userImmersionTriggers.joined(separator: " → "))
        \(success ? "爽感设计" : "虐感设计")：\(architect.payoffOrPunishment)

        【剧情状态】
        当前张力：\(architect.currentTension)/10
        节奏建议：\(architect.paceRecommendation)
        冲突点：\(architect.conflictPoints.joined(separator: "、"))

        【人物选择要求】
        - 从人物关系图中选择2-3个与当前剧情相关的角色
        - 优先选择与主角关系最密切的角色（导师、对手、恋爱对象等）
        - 利用人物之间的关系制造冲突和张力
        - 人物互动要符合其性格特点和关系设定
        - 利用人物秘密制造剧情转折和悬念

        【⚠️极其重要的章节信息】
        当前章节：\(input.currentChapterTitle)
        当前任务在章节中的位置：第\(input.currentTaskIndexInChapter + 1)个任务（每章共3个任务）
        是否当前章节的最后一个任务：\(input.isLastTaskInChapter ? "是" : "否")
        \(input.isLastTaskInChapter && input.nextChapterTitle != nil ? "下一章将是：\(input.nextChapterTitle!)" : "")

        ⛔ 严禁事项：
        - 禁止跳跃章节！所有故事内容必须发生在\(input.currentChapterTitle)
        - 禁止在叙事中切换到下一章的场景
        - 禁止使用"第X章"等章节标题标记（章节标题由系统自动添加）
        - 禁止写"三天后"、"次日清晨"等跨章时间跳跃

        ✅ 正确做法：
        - 所有故事内容必须发生在当前章节的场景中
        - 故事推进必须符合当前章节的主题和氛围
        - 时间推进应该是连续的，不能有大的时间跳跃
        - 场景转换应该在同一章节内进行

        \(input.isLastTaskInChapter ? """
        【🔥章节末尾特殊要求 - 极其重要！】
        这是\(input.currentChapterTitle)的最后一个任务！
        - 故事结尾要自然过渡到\(input.nextChapterTitle ?? "下一章")
        - 可以设置悬念、伏笔、人物变化或情节转折
        - 让读者感到"这一章结束了，但更大的故事才刚刚开始"
        - 不要突兀地结束，要为下一章做好铺垫
        """ : "")

        \(!success ? """
        【⚠️ 再次强调】本次结果为失败！你必须创作渐进式虐文：
        - 主角的具体挫折：准备不足、关键时刻失误、能力暂时不够
        - 权威人物的温和失望：叹气、摇头、眼中闪过失望（非极端）
        - 对手的合理得势：抓住失误、准备更充分、暂时领先
        - 主角的挽回空间：找到问题所在、下次改进的决心
        - 结尾激发复仇动机，但留下挽回余地

        禁止任何夸赞、成功、逆袭内容！
        禁止极端化描写：彻底崩溃、所有人完全鄙视、毫无希望等
        """ : "")

        【必须返回严格JSON格式】
        你必须返回以下格式的JSON，不要包含任何其他文字：
        {
            "narrative": "完整故事文本，500-700字，分段用\\n\\n，用**加粗完整句子**标记25-35处关键内容（约占全文20%）",
            "narrativeSummary": "100字内的情感转折概要",
            "focusRewards": "\(success ? "奖励文案" : "惩罚文案")",
            "nextChapterHook": "80-100字的悬念引子"
        }

        ⚠️ 重要：必须返回合法的JSON格式，不要包含任何JSON之外的文字或解释。
        """

        do {
            let raw = try await LLMService.chat(
                systemPrompt: systemPrompt,
                userPrompt: userPrompt,
                model: "glm-4",
                maxTokens: 3500  // 增加到 3500，确保完整 JSON 响应
            )
            return parseCreatorOutput(raw)
        } catch {
            #if DEBUG
            print("[NarrativeCreatorAgent] 调用失败: \(error.localizedDescription)")
            #endif
            return nil
        }
    }

    private static func parseCreatorOutput(_ raw: String) -> NarrativeCreatorOutput? {
        #if DEBUG
        print("[NarrativeCreatorAgent] 开始解析JSON...")
        print("[NarrativeCreatorAgent] 原始响应长度: \(raw.count)")
        print("[NarrativeCreatorAgent] 原始响应前400字: \(String(raw.prefix(400)))")
        #endif

        guard let json = extractJSON(from: raw) else {
            #if DEBUG
            print("[NarrativeCreatorAgent] ❌ JSON提取失败")
            print("[NarrativeCreatorAgent] 尝试使用正则表达式提取字段...")
            #endif
            // 尝试使用正则表达式提取
            return parseCreatorOutputUsingRegex(raw)
        }

        #if DEBUG
        print("[NarrativeCreatorAgent] ✅ JSON提取成功")
        print("[NarrativeCreatorAgent] JSON键: \(json.keys.joined(separator: ", "))")
        #endif

        // 检查必需字段
        guard let narrative = json["narrative"] as? String, !narrative.isEmpty else {
            #if DEBUG
            print("[NarrativeCreatorAgent] ❌ narrative字段缺失或为空")
            #endif
            return nil
        }

        // 安全检查：确保narrative不包含原始JSON结构
        if isNarrativeContaminated(narrative) {
            #if DEBUG
            print("[NarrativeCreatorAgent] ⚠️ narrative包含原始JSON，解析失败")
            #endif
            return nil
        }

        // focusRewards是必需的，但如果缺失可以使用默认值
        let rewards = json["focusRewards"] as? String ?? "\(defaultRewards())"
        if json["focusRewards"] == nil {
            #if DEBUG
            print("[NarrativeCreatorAgent] ⚠️ focusRewards字段缺失，使用默认值")
            #endif
        }

        let summary = (json["narrativeSummary"] as? String)?.isEmpty == false ? (json["narrativeSummary"] as! String) : nil
        let hook = (json["nextChapterHook"] as? String)?.isEmpty == false ? (json["nextChapterHook"] as! String) : nil

        // 计算元数据
        let dialogueCount = narrative.components(separatedBy: "：").count - 1
        let boldMarkerCount = narrative.components(separatedBy: "**").count / 2
        let secondPersonUsage = narrative.components(separatedBy: "你").count - 1

        var sensoryDims: [String] = []
        if narrative.contains("视觉") || narrative.contains("看到") || narrative.contains("颜色") { sensoryDims.append("视觉") }
        if narrative.contains("听觉") || narrative.contains("声音") || narrative.contains("听到") { sensoryDims.append("听觉") }
        if narrative.contains("触觉") || narrative.contains("感觉") || narrative.contains("触碰") { sensoryDims.append("触觉") }
        if narrative.contains("嗅觉") || narrative.contains("气味") || narrative.contains("闻到") { sensoryDims.append("嗅觉") }

        #if DEBUG
        print("[NarrativeCreatorAgent] ✅ 解析成功: narrative=\(narrative.count)字, bold=\(boldMarkerCount)处")
        #endif

        return NarrativeCreatorOutput(
            narrative: narrative,
            narrativeSummary: summary,
            focusRewards: rewards,
            nextChapterHook: hook,
            dialogueCount: dialogueCount,
            boldMarkerCount: boldMarkerCount,
            secondPersonUsage: secondPersonUsage,
            sensoryDimensions: sensoryDims
        )
    }

    /// 使用正则表达式解析NarrativeCreator输出（当JSON解析失败时）
    private static func parseCreatorOutputUsingRegex(_ raw: String) -> NarrativeCreatorOutput? {
        func extractField(_ fieldName: String) -> String? {
            let pattern = "\"\\(fieldName)\"\\s*:\\s*\"([^\"]*(?:\"[^\"]*)*)\""
            guard let regex = try? NSRegularExpression(pattern: pattern, options: [.dotMatchesLineSeparators]),
                  let match = regex.firstMatch(in: raw, range: NSRange(raw.startIndex..., in: raw)),
                  let range = Range(match.range(at: 1), in: raw) else {
                return nil
            }
            return String(raw[range])
        }

        guard let narrative = extractField("narrative"), !narrative.isEmpty else {
            #if DEBUG
            print("[NarrativeCreatorAgent] ❌ 无法提取narrative字段")
            #endif
            return nil
        }

        // 安全检查：确保narrative不包含原始JSON结构
        if isNarrativeContaminated(narrative) {
            #if DEBUG
            print("[NarrativeCreatorAgent] ⚠️ narrative包含原始JSON，解析失败")
            #endif
            return nil
        }

        let rewards = extractField("focusRewards") ?? "\(defaultRewards())"
        let summary = extractField("narrativeSummary")
        let hook = extractField("nextChapterHook")

        // 计算元数据
        let dialogueCount = narrative.components(separatedBy: "：").count - 1
        let boldMarkerCount = narrative.components(separatedBy: "**").count / 2
        let secondPersonUsage = narrative.components(separatedBy: "你").count - 1

        var sensoryDims: [String] = []
        if narrative.contains("视觉") || narrative.contains("看到") || narrative.contains("颜色") { sensoryDims.append("视觉") }
        if narrative.contains("听觉") || narrative.contains("声音") || narrative.contains("听到") { sensoryDims.append("听觉") }
        if narrative.contains("触觉") || narrative.contains("感觉") || narrative.contains("触碰") { sensoryDims.append("触觉") }
        if narrative.contains("嗅觉") || narrative.contains("气味") || narrative.contains("闻到") { sensoryDims.append("嗅觉") }

        #if DEBUG
        print("[NarrativeCreatorAgent] ✅ 正则解析成功: narrative=\(narrative.count)字, bold=\(boldMarkerCount)处")
        #endif

        return NarrativeCreatorOutput(
            narrative: narrative,
            narrativeSummary: summary,
            focusRewards: rewards,
            nextChapterHook: hook,
            dialogueCount: dialogueCount,
            boldMarkerCount: boldMarkerCount,
            secondPersonUsage: secondPersonUsage,
            sensoryDimensions: sensoryDims
        )
    }

    /// 生成标签驱动的prompt
    private static func generateTagDrivenPrompt(tags: [StoryTag], goldenCore: GoldenCore, genre: StoryGenre) -> String {
        let settingTag = tags.first { $0.category == .setting }
        let relationshipTag = tags.first { $0.category == .relationship }
        let toneTag = tags.first { $0.category == .tone }

        var prompt = """

        【标签驱动的动态故事生成】
        当前故事标签：\(tags.map { $0.name }.joined(separator: " + "))

        \(goldenCore.generatePrompt())

        【标签指导的创作要求】

        """

        // 添加场景指导
        if let setting = settingTag {
            prompt += """
        场景设定（\(setting.name)）：
        - 主要场景：\(setting.elements.prefix(3).joined(separator: "、"))
        - 环境描写要符合\(setting.name)的特点
        - 人物活动、对话都要符合场景设定

        """
        }

        // 添加关系指导
        if let relationship = relationshipTag {
            prompt += """
        人物关系（\(relationship.name)）：
        - 关系特点：\(relationship.elements.prefix(3).joined(separator: "、"))
        - 人物互动要体现\(relationship.name)的特色
        - 情感发展要符合关系设定

        """
        }

        // 添加风格指导
        if let tone = toneTag {
            prompt += """
        风格基调（\(tone.name)）：
        - 情感基调：\(tone.elements.prefix(3).joined(separator: "、"))
        - 叙述风格要体现\(tone.name)的特点
        - 读者情绪要向\(tone.elements.first ?? tone.name)方向引导

        """
        }

        prompt += """
        【重要】禁止使用固定的模板人物（如顾寒沉、林绿茶等）！
        - 人物必须根据当前标签和已有内容动态生成
        - 如果已有故事中有人物，必须沿用已有人物
        - 如果需要新人物，根据标签创建符合场景的新角色
        - 人名、身份、性格都要与标签和场景匹配
        """

        return prompt
    }

    private static func defaultRewards() -> String {
        return "**奖励**：专注时间+25分钟，影响力+10"
    }

    /// 根据标签动态生成奖励文案（而不是使用固定模板）
    private static func generateDynamicRewards(tags: [StoryTag], genre: StoryGenre, success: Bool, actualMinutes: Int) -> [String] {
        // 检查是否有校园爱情相关标签
        let hasSchoolRomanceTag = tags.contains { $0.name.contains("校园") || $0.name.contains("校园爱情") || $0.name.contains("甜宠") }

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
        let hasAncientCourtTag = tags.contains { $0.name.contains("宫廷") || $0.name.contains("古代") }
        let hasModernBusinessTag = tags.contains { $0.name.contains("职场") || $0.name.contains("商战") }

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
}

// MARK: - Agent 3: 质量卫士

struct QualityGuardOutput {
    let score: Int
    let finalOutput: StoryContinuatorOutput
}

enum QualityGuardAgent {

    static func evaluate(creator: NarrativeCreatorOutput, input: StoryContinuatorInput) async -> QualityGuardOutput? {
        let success = input.success

        let systemPrompt = """
        你是质量卫士。快速评估故事质量。

        【爆款网文质量评估维度】（各10分）
        1. 钩子艺术：开篇300字是否抛出核心事件，结尾是否留下悬念
        2. 爽点节奏：是否包含至少一个小爽点（打脸/奖励/突破）
        3. 代入感：读者能否感同身受，主角是否行动力强
        4. 张力：情节是否跌宕起伏，有冲突有转折
        5. 五感：视听嗅味触是否充分
        6. \(success ? "爽感" : "虐感")：\(success ? "成功或失败的强度" : "失利或羞辱的强度")
        7. 第二人称：是否充分使用「你」
        8. 悬念：结尾是否有足够钩子，让人想看下一章
        9. 人物：是否涉及2-3个角色，人物互动是否细腻
        10. 加粗标记：必须有25-35处**加粗**标记（约占全文20%）

        【打脸场景检查】
        - 是否有配角挑衅/质疑
        - 主角是否有反击/展现能力
        - 是否有权威人物/第三方见证
        - 打脸后对手是否有真实反应（震惊、难堪、愤怒）

        【悬念场景检查】
        - 是否有信息披露
        - 是否有转折或危机
        - 是否留下"为什么"想继续看

        【避坑检查（一票否决）】
        - ❌ 开头大段世界观介绍
        - ❌ 大段人物外貌描写（无关剧情）
        - ❌ 主角优柔寡断
        - ❌ 长期压抑无爽点
        - ❌ 逻辑硬伤/降智
        - ❌ 在无关场景拖沓

        【加粗标记严格标准 - 加粗完整句子】
        ❌ 错误示例：只加粗词组，如**顾寒沉**、**失望**、**羞辱**（单个词）
        ✅ 正确示例：加粗完整句子，如**顾寒沉冷冷地看着你，眼神中满是失望**、**你感到一阵羞辱涌上心头**

        必须加粗的完整句子类型：
        - **人物身份和状态**：**你是集团最不起眼的实习生，被继妹压制三年**
        - **情感爆发时刻**：**所有人的目光都集中在你身上**、**这一刻你感到前所未有的羞辱**
        - **关键转折点**：**就在这一刻，你决定反击**、**今夜就是你翻身的机会**
        - **心理活动**：**你告诉自己绝不能放弃**、**这是最后一次证明自己的机会**
        - **重要动作和反应**：**你的手指紧紧抓着衣角**、**呼吸变得急促**、**浑身发抖**

        【快速决策】
        - 总分≥75且加粗标记≥20处且无避坑：直接通过，在improvedOutput中返回null
        - 总分<75或加粗标记<20处或有避坑：在同一响应中返回改进后的完整内容

        返回严格JSON：
        {
            "score": 总分1-100,
            "dimensions": {
                "hookArt": 分数,
                "satisfactionRhythm": 分数,
                "immersion": 分数,
                "tension": 分数,
                "sensory": 分数,
                "payoff": 分数,
                "secondPerson": 分数,
                "cliffhanger": 分数,
                "characters": 分数,
                "boldMarkers": 分数
            },
            "pitfalls": ["触犯的避坑项1", "触犯的避坑项2"],
            "improvedOutput": null或改进后的完整内容
        }

        如果improvedOutput不为null，必须包含完整的narrative、narrativeSummary、focusRewards、nextChapterHook，且narrative中必须有25-35处**加粗**标记。
        """

        let userPrompt = """
        【待评估故事】
        \(creator.narrative)

        【元数据】
        字数：\(creator.narrative.count)字
        对话数量：\(creator.dialogueCount)句
        加粗标记：\(creator.boldMarkerCount)处（要求25-35处）
        "你"字出现：\(creator.secondPersonUsage)次
        感官维度：\(creator.sensoryDimensions.joined(separator: "、"))

        【爆款方法论检查】
        - 开篇300字是否有核心事件？
        - 是否有打脸场景？（挑衅→反击→见证）
        - 是否有悬念结尾？（让人想看下一章）
        - 人物互动是否细腻？（2-3个角色）
        - 节奏是否紧凑？（铺垫→爆发→奖励）

        【结果】
        \(success ? "成功完成" : "失败中断")

        请评估并返回JSON。
        """

        do {
            let raw = try await LLMService.chat(
                systemPrompt: systemPrompt,
                userPrompt: userPrompt,
                model: "glm-4",
                maxTokens: 2000
            )
            return parseGuardOutput(raw, creator: creator)
        } catch {
            #if DEBUG
            print("[QualityGuardAgent] 调用失败: \(error.localizedDescription)")
            #endif
            // 评估失败时返回原始内容
            return QualityGuardOutput(score: 70, finalOutput: creator.toContinuatorOutput())
        }
    }

    private static func parseGuardOutput(_ raw: String, creator: NarrativeCreatorOutput) -> QualityGuardOutput? {
        guard let json = extractJSON(from: raw),
              let score = json["score"] as? Int else {
            return nil
        }

        // 检查是否有改进版本
        if let improved = json["improvedOutput"] as? [String: Any],
           let improvedNarrative = improved["narrative"] as? String,
           !improvedNarrative.isEmpty {
            let improvedSummary = (improved["narrativeSummary"] as? String) ?? creator.narrativeSummary
            let improvedRewards = (improved["focusRewards"] as? String) ?? creator.focusRewards
            let improvedHook = (improved["nextChapterHook"] as? String) ?? creator.nextChapterHook

            return QualityGuardOutput(
                score: score,
                finalOutput: StoryContinuatorOutput(
                    narrative: improvedNarrative,
                    narrativeSummary: improvedSummary,
                    focusRewards: improvedRewards,
                    nextChapterHook: improvedHook
                )
            )
        }

        // 没有改进版本，使用原始内容
        return QualityGuardOutput(
            score: score,
            finalOutput: creator.toContinuatorOutput()
        )
    }
}

// MARK: - Helper

private func extractJSON(from raw: String) -> [String: Any]? {
    let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
    var jsonStr = trimmed

    // 尝试提取 ```json ... ```
    if let start = trimmed.range(of: "```json"),
       let end = trimmed.range(of: "```", range: start.upperBound..<trimmed.endIndex) {
        jsonStr = String(trimmed[start.upperBound..<end.lowerBound])
    } else if let start = trimmed.range(of: "```"),
              let end = trimmed.range(of: "```", range: start.upperBound..<trimmed.endIndex) {
        jsonStr = String(trimmed[start.upperBound..<end.lowerBound])
    } else if let firstBrace = trimmed.firstIndex(of: "{"),
              let lastBrace = trimmed.lastIndex(of: "}") {
        jsonStr = String(trimmed[firstBrace...lastBrace])
    }

    // 尝试修复被截断的 JSON
    let fixedJsonStr = attemptFixTruncatedJSON(jsonStr)

    guard let data = fixedJsonStr.data(using: .utf8),
          let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
        #if DEBUG
        print("[extractJSON] ❌ JSON解析失败，原始长度: \(jsonStr.count)")
        print("[extractJSON] 修复后长度: \(fixedJsonStr.count)")
        print("[extractJSON] 修复后前200字: \(String(fixedJsonStr.prefix(200)))")
        #endif
        return nil
    }

    return json
}

/// 尝试修复被截断的 JSON
private func attemptFixTruncatedJSON(_ jsonStr: String) -> String {
    var fixed = jsonStr

    // 检查是否可能被截断
    let openBraces = fixed.components(separatedBy: "{").count - 1
    let closeBraces = fixed.components(separatedBy: "}").count - 1
    let openBrackets = fixed.components(separatedBy: "[").count - 1
    let closeBrackets = fixed.components(separatedBy: "]").count - 1

    #if DEBUG
    if openBraces != closeBraces || openBrackets != closeBrackets {
        print("[attemptFixTruncatedJSON] 检测到可能的截断: {开=\(openBraces), 闭=\(closeBraces), [开=\(openBrackets), 闭=\(closeBrackets)")
    }
    #endif

    // 修复截断的大括号
    if openBraces > closeBraces {
        let needed = openBraces - closeBraces
        fixed += String(repeating: "}", count: needed)
        #if DEBUG
        print("[attemptFixTruncatedJSON] 添加了\(needed)个 closing braces")
        #endif
    }

    // 修复截断的中括号
    if openBrackets > closeBrackets {
        let needed = openBrackets - closeBrackets
        fixed += String(repeating: "]", count: needed)
        #if DEBUG
        print("[attemptFixTruncatedJSON] 添加了\(needed)个 closing brackets")
        #endif
    }

    // 检查是否在字符串中间被截断
    if fixed.contains("\"") {
        let quotes = fixed.components(separatedBy: "\"").count - 1
        if quotes % 2 != 0 {
            // 在末尾添加闭合引号
            fixed += "\""
            #if DEBUG
            print("[attemptFixTruncatedJSON] 添加了闭合引号")
            #endif
        }
    }

    return fixed
}

/// 检查叙事内容是否被原始 JSON 污染（防止"完全乱码"问题）
/// 防止 LLM 返回的内容包含原始 JSON 字段名或结构
private func isNarrativeContaminated(_ text: String) -> Bool {
    // 检查是否包含 JSON 字段名模式
    let jsonFieldPatterns = [
        "\"narrative\":", "\"narrativeSummary\":", "\"focusRewards\":", "\"nextChapterHook\":",
        "\"prologueBackground\":", "\"prologueIntro\":", "\"openingNarrative\":",
        "\"chapterTitle\":", "\"missionTitle\":", "\"successNarrative\":", "\"failureNarrative\":"
    ]

    for pattern in jsonFieldPatterns {
        if text.contains(pattern) { return true }
    }

    // 检查是否包含大量未转义的引号（可能是 JSON 碎片）
    let quoteCount = text.components(separatedBy: "\"").count - 1
    if quoteCount > 20 && text.contains("{") && text.contains("}") {
        return true
    }

    // 检查是否以 JSON 结构开头（表明解析失败）
    let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
    if trimmed.hasPrefix("{") || trimmed.hasPrefix("\"") {
        return true
    }

    return false
}
