//
//  StoryContinuatorAgent.swift
//  PlotPlayer
//
//  剧情续写 Agent - 专注结束后生成沉浸式叙事与奖励/惩罚文案
//  优化点：3-Agent系统（15秒）、7-Agent系统备份、简化版降级
//

import Foundation

// MARK: - Input / Output

struct StoryContinuatorInput {
    let task: Task
    let success: Bool
    let actualMinutes: Int
    let previousParagraphs: [ReadingParagraph]
    let genre: StoryGenre
    let tags: [String]  // 用户选择的故事标签，用于生成更贴合标签的剧情
    let currentChapterTitle: String  // 当前任务的章节标题
    let currentChapterIndex: Int  // 当前任务索引（用于确保章节连续）
    let currentTaskIndexInChapter: Int  // 当前任务在当前章节中的位置（0,1,2）
    let isLastTaskInChapter: Bool  // 是否是当前章节的最后一个任务
    let nextChapterTitle: String?  // 下一章的标题（如果有）
}

struct StoryContinuatorOutput {
    let narrative: String
    let narrativeSummary: String?
    let focusRewards: String
    let nextChapterHook: String?
    /// 是否使用了本地/降级模板（用于在 UI 上提示用户）
    let isFallback: Bool
}

// MARK: - Agent

enum StoryContinuatorAgent {

    /// 生成专注结果对应的剧情续写；失败时返回 nil，调用方使用模板降级
    /// 优化策略：3-Agent系统（高质量）→ 简化版降级 → 终极保底
    /// 移除7-Agent系统以加快响应速度
    static func generate(input: StoryContinuatorInput) async -> StoryContinuatorOutput? {
        guard LLMService.isConfigured else { return nil }

        #if DEBUG
        print("[StoryContinuatorAgent] 开始生成续写，任务: \(input.task.title)")
        #endif

        // 优先尝试3-Agent系统（优化后的稳定版本）
        if let threeAgentOutput = await ThreeAgentOrchestrator.generateStoryProgression(input: input) {
            #if DEBUG
            print("[StoryContinuatorAgent] ✅ 3-Agent成功")
            #endif
            return threeAgentOutput
        }

        #if DEBUG
        print("[StoryContinuatorAgent] ⚠️ 3-Agent失败，使用简化版降级")
        #endif

        // 降级：简化版（跳过7-Agent以加快速度）
        if let fallbackOutput = await fallbackContinuation(input: input) {
            #if DEBUG
            print("[StoryContinuatorAgent] ✅ 简化版降级成功")
            #endif
            return fallbackOutput
        }

        #if DEBUG
        print("[StoryContinuatorAgent] ❌ 所有方案均失败，使用终极保底")
        #endif

        // 终极保底：确保永远有返回值（App Store 要求）
        return fallbackToBasicOutput(input: input)
    }

    // MARK: - 降级方案：简化版续写Agent
    
    private static func fallbackContinuation(input: StoryContinuatorInput) async -> StoryContinuatorOutput? {
        let systemPrompt = buildSystemPrompt(genre: input.genre)
        let userPrompt = buildUserPrompt(input: input)

        do {
            let raw = try await callStoryLLMProxy(
                systemPrompt: systemPrompt,
                userPrompt: userPrompt,
                maxTokens: 3000  // 与原逻辑保持一致
            )
            return parseResponse(raw)
        } catch {
            #if DEBUG
            print("[fallbackContinuation] ❌ 降级方案也失败了: \(error.localizedDescription)")
            #endif
            // 如果降级方案也失败，返回一个最基本的输出
            return fallbackToBasicOutput(input: input)
        }
    }

    // MARK: - LLM 代理调用（Supabase Edge Function）

    /// 计算 Supabase Edge Function 的 URL，例如：
    /// Supabase URL: https://xxxx.supabase.co
    /// Edge URL:     https://xxxx.functions.supabase.co/story-llm
    private static func llmProxyURL() -> URL? {
        guard let base = SupabaseConfig.url, let host = base.host else { return nil }
        let parts = host.split(separator: ".")
        guard let projectRef = parts.first else { return nil }
        return URL(string: "https://\(projectRef).functions.supabase.co/story-llm")
    }

    /// 调用自建的 LLM 代理接口（由 Supabase Edge Functions 实现）
    private static func callStoryLLMProxy(systemPrompt: String, userPrompt: String, maxTokens: Int) async throws -> String {
        guard let url = llmProxyURL() else {
            throw URLError(.badURL)
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        let body: [String: Any] = [
            "systemPrompt": systemPrompt,
            "userPrompt": userPrompt,
            "maxTokens": maxTokens
        ]
        request.httpBody = try JSONSerialization.data(withJSONObject: body, options: [])

        let (data, response) = try await URLSession.shared.data(for: request)
        guard let http = response as? HTTPURLResponse, http.statusCode == 200 else {
            #if DEBUG
            if let http = response as? HTTPURLResponse {
                print("[StoryContinuatorAgent] LLM proxy failed, status: \(http.statusCode)")
            } else {
                print("[StoryContinuatorAgent] LLM proxy failed: 非 HTTP 响应")
            }
            #endif
            throw URLError(.badServerResponse)
        }

        struct LLMProxyResponse: Decodable {
            let content: String
        }

        let decoded = try JSONDecoder().decode(LLMProxyResponse.self, from: data)
        return decoded.content
    }

    /// 当所有 LLM 方案都失败时的最后保底方案
    private static func fallbackToBasicOutput(input: StoryContinuatorInput) -> StoryContinuatorOutput {
        #if DEBUG
        print("[fallbackToBasicOutput] 使用本地模板生成内容")
        #endif

        // 生成基础叙事内容
        let baseNarrative: String
        if input.success {
            baseNarrative = """
            **你完成了\(input.task.title)。**虽然过程有些艰难，但你坚持下来了。这是一个小小的胜利。

            **时间一分一秒地流逝**，你专注于手头的任务。虽然有过想要放弃的念头，但你最终还是坚持到了最后。

            **这种专注的感觉很熟悉**，仿佛回到了以前的状态。你知道，这只是开始，未来还有更多的挑战等着你。

            **收拾好东西，你准备继续下一步**。这个小小的成功给了你信心，你相信自己能够做得更好。
            """
        } else {
            baseNarrative = """
            **这次\(input.task.title)没有完成。**你感到有些失望，但这不是终点。

            **过程中你遇到了一些困难**，也许是因为准备不足，也许是因为状态不佳。无论如何，结果已经无法改变。

            **看着未完成的任务，你叹了口气**。这种挫败感并不陌生，但你不能就这样放弃。

            **你告诉自己，下次一定要做得更好**。这不是终点，而是一个新的起点。下一次，你一定能完成任务。
            """
        }

        // 使用模板生成奖励文案
        let rewards = StoryGeneratorService.defaultFocusRewards(
            success: input.success,
            estimatedMinutes: input.task.estimatedMinutes,
            actualMinutes: input.actualMinutes,
            genre: input.genre
        )

        return StoryContinuatorOutput(
            narrative: baseNarrative,
            narrativeSummary: input.success ? "专注完成，小小的胜利给了你信心。" : "任务失败，但决心不减，下次会更好。",
            focusRewards: rewards,
            nextChapterHook: nil,
            isFallback: true
        )
    }

    // MARK: - Prompts

    private static func buildSystemPrompt(genre: StoryGenre) -> String {
        let genreDesc: String
        let styleGuide: String
        switch genre {
        case .urbanRomance:
            genreDesc = "职场逆袭恋爱爽文"
            styleGuide = """
            核心设定：主角、霸总/权威人物、反派/对手
            正向爽点（成功）：**「特权感」+「打脸快感」**——权威的宠溺与认可（俯身逼近、低语、当众表态）、对手的失利与嫉妒、周围人员的艳羡与转变。这是用户专注后的最高级奖赏。
            负向虐点（失败）：**「真实痛感」+「复仇动机」**——主角的失利与羞辱、权威的冷眼旁观或失望、对手的得意与嘲讽、孤立与落差。让用户感到深深的痛，激发「下次一定要赢回来」的决心。
            剧情卡点（必须遵守）：每次专注结束，故事必须停在**高潮边缘**——权威马上要说什么、重要事件即将发生、决定命运的一刻——吸引用户继续下一个25分钟。
            文风：短句+长句结合、感官细节丰富、台词有张力、每段一个镜头、节奏紧凑不拖沓。450-550字为佳，分段清晰。
            加粗标记（重要）：每段3-5处，用**完整句子**标记关键内容：
            * **顾寒沉冷冷地看着你，眼神中满是失望**（完整句子）
            * **所有人都在嘲笑你的失败**（完整句子）
            * **今夜就是你翻身的机会**（完整句子）
            """
        case .wuxia:
            genreDesc = "武侠江湖"
            styleGuide = """
            正向爽点（成功）：**「特权」+「打脸」**——**师父**/**掌门**的认可、武学飙升、仇敌吃瘪、同门敬畏。
            负向虐点（失败）：**「羞辱」+「失去」**——走火入魔、被追杀、师门失望、江湖嘲笑。
            剧情卡点：停在**高潮点**——决斗前、秘籍开启、仇敌现身的瞬间。400-500字，用「你」贯穿。
            加粗标记：用**完整句子**标记，如**师父今日格外严厉**、**这一刻你感到前所未有的羞耻**。
            """
        case .magicAcademy:
            genreDesc = "魔法学院"
            styleGuide = """
            正向爽点（成功）：**「特权」+「打脸」**——**教授**惊艳、魔力觉醒、暗黑势力退散、同学折服。
            负向虐点（失败）：**「羞辱」+「失去」**——魔力反噬、预言质疑、被禁闭、被放弃。
            剧情卡点：停在**高潮点**——禁咒发动、黑暗降临、最终对决前夜。400-500字。
            加粗标记：用**完整句子**标记，如**教授震惊地看着你**、**黑暗即将降临到整个学院**。
            """
        case .historical:
            genreDesc = "历史穿越"
            styleGuide = """
            正向爽点（成功）：**「特权」+「打脸」**——**名士**登门、博学惊艳、古人折服、朝堂侧目。
            负向虐点（失败）：**「羞辱」+「失去」**——考试失利、时代落伍、**老者**失望、被驱逐。
            剧情卡点：停在**高潮点**——殿试前、关键历史时刻揭晓前。400-500字。
            加粗标记：用**完整句子**标记，如**老者失望地看着你**、**时代的车轮正无情地碾压着你**。
            """
        }

        // 根据故事类型提供加粗示例（完整句子，不使用固定人物名）
        let boldExamples: String
        switch genre {
        case .urbanRomance:
            boldExamples = "**那个男人的目光冷冽如冰，刺得你无处可逃**、**所有人的嘲笑声像刀子一样割着你的心**、**今夜就是你唯一翻身的机会**、**手指紧紧抓着衣角，指节泛白**"
        case .wuxia:
            boldExamples = "**师父今日格外严厉，目光如炬**、**这一刻的羞耻将永远铭刻在心**、**就在这时，那个熟悉而可恨的身影突然出现**、**手指死死握住剑柄，青筋暴起**"
        case .magicAcademy:
            boldExamples = "**教授震惊的眼神说明了一切**、**黑暗即将吞噬整个魔法学院**、**魔力在体内疯狂涌动，几乎要撑破身体**、**所有人都屏住了呼吸，死死盯着你**"
        case .historical:
            boldExamples = "**那位长者的失望眼神刺痛了你的心**、**时代的洪流正无情地碾压着每一个人**、**前所未有的羞愧感涌上心头**、**今夜将注定改变一切**"
        }

        return """
        你是「专注羊」的故事大师。用户完成专注任务后，根据结果续写一段**极度沉浸式、让人无法自拔、张力十足**的剧情。

        故事类型：\(genreDesc)
        \(styleGuide)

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
        └─ 行动伴随：「你说什么？」他**猛然站起来**，椅子被**撞倒**在地

        ═══════════════════════════════════════════════════════════════════════════════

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

        **人称规定（极其重要，必须严格遵守）**：
        ❌ 严禁以下写法（错误示例）：
        - "你看着屏幕，你感到紧张，你想起..."
        - "你坐在那里，你抬头看，你发现..."
        - "你...。你...。你..." （连续三个句子以"你"开头）
        - **每段都用"你"开头**（如第一段"你..."，第二段"你..."，第三段"你..."）
        ✅ 正确写法（创新独特）：
        - 雨水打在脸上，冰冷的触感让你猛然清醒。
        - 那个熟悉的身影站在对面，目光冷冽。
        - 根据当前具体场景创造真实的描写，拒绝套路
        ⚠️ 关键要求：
        - **全文最多只有30%的句子以"你"开头**
        - **禁止连续两个段落都以"你"开头**
        - **禁止连续三个句子以"你"开头**
        - 必须交替使用环境、动作、心理、对话等其他方式开头

        **反套路化要求（极其重要）**：
        ❌ 严禁使用以下陈词滥调：
        - "月光如水"、"星光璀璨"、"夜色如墨"
        - "微风轻拂"、"狂风呼啸"、"电闪雷鸣"
        - "心跳如雷"、"手心出汗"、"浑身颤抖"
        - "所有的目光都集中在你身上"、"全场鸦雀无声"
        - "脑海中浮现出..."、"一道灵光闪过..."
        - "嘴角勾起一抹..."、"眼中闪过一丝..."
        ✅ 必须根据当前任务场景创造独特表达

        **人物规定（必须遵守）**：
        ❌ 严禁使用固定人物名字（如：顾寒沉、林绿茶、苏清婉等）
        ✅ 必须根据当前故事背景创造全新人物，每次生成都不同
        ✅ 使用描述性称呼（如：那个男人、总裁、师父、教授等）而非固定名字

        **开头规定（必须遵守）**：
        ❌ 禁止写大段背景介绍、环境描写、人物介绍
        ✅ **直接进入冲突场景**，开头控制在50字以内
        ✅ 开头第一段就要有张力，立即抓住读者

        **质量规定（必须遵守）**：
        1. 节拍感：快速升温→高潮爆发→悬念结尾，绝不能有拖沓感
        2. 五感画面：至少涉及视觉、听觉、触觉、嗅觉、味觉中的3种
        3. 对话＆独白：融入2-3段关键对话或内心独白，增加戏剧感
        4. 爽感/虐感极致化：成功时极尽特权与打脸，失败时彻底羞辱与失去
        5. 悬念钩子：结尾必须留下2-3个为什么，吸引继续
        6. **加粗标记（极其重要，必须执行）**：用 **完整的句子** 标记20-30处关键内容（约占全文20%）

        **渐进式叙事要求（极其重要，必须严格遵守）**：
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

        【加粗标记严格标准（必须遵守）- 加粗完整句子】
        ❌ 错误示例：只加粗词组，如**总裁**、**失望**、**羞辱**（单个词）
        ✅ 正确示例：加粗完整句子，如**总裁冷冷地看着你，眼神中满是失望**、**你感到一阵羞辱涌上心头**

        必须加粗的完整句子类型：
        - **人物身份和状态**：\(boldExamples)
        - **情感爆发时刻**：**所有人的目光都集中在你身上**、**这一刻你感到前所未有的羞辱**
        - **关键转折点**：**就在这一刻，你决定反击**、**今夜就是你翻身的机会**
        - **心理活动**：**你告诉自己绝不能放弃**、**这是最后一次证明自己的机会**
        - **重要动作和反应**：**你的手指紧紧抓着衣角**、**呼吸变得急促**、**浑身发抖**

        ⚠️ 加粗密度要求：**全文20%的文字需要加粗**！
        - 400-550字的故事中，至少要有20-30处完整句子加粗
        - 每段至少3-5个完整句子加粗
        - 每个加粗必须是完整句子或完整的分句，不是单个词
        - 加粗示例：**总裁冷冷地看着你**，眼神中满是**失望**。你感到一阵**羞辱**涌上心头，**手指紧紧抓着**衣角，**呼吸变得急促**。

        你必须返回严格 JSON，格式如下（不要包含其他文字）：
        {"narrative":"完整故事，段落间用\\n\\n换行。400-550字。每段1-2个镜头。用**文字**标记20-30处关键内容（约占全文20%）。","narrativeSummary":"100字内的情感转折概要。","focusRewards":"成功：10-20字的奖励文案，突出特权感或打脸快感 | 失败：15-25字的惩罚文案，格式：**惩罚**：xxx。挽回任务：完成1个xxx","nextChapterHook":"70-100字的悬念引子，留下悬念"}

        输出必须是合法 JSON。
        """
    }

    private static func buildUserPrompt(input: StoryContinuatorInput) -> String {
        let outcome = input.success ? "✅ 成功完成" : "❌ 失败中断"
        let recent = input.previousParagraphs.suffix(5).map { $0.content }.joined(separator: "\n\n")
        let recentContext = recent.isEmpty ? "（开场阶段，尚无故事铺垫）" : recent

        // 根据标签动态生成奖励类型（而不是使用固定的genre模板）
        let rewardTypes = generateDynamicRewardTypes(
            tags: input.tags,
            genre: input.genre,
            success: input.success
        )

        var prompt = """
        【任务信息】
        任务名称：\(input.task.title)
        任务描述：\(input.task.storyContext.missionBrief)
        计划时长：\(input.task.estimatedMinutes) 分钟
        实际专注：\(input.actualMinutes) 分钟
        本次结果：\(outcome)

        【已有故事（供衔接参考）】
        \(recentContext)

        """

        if !input.success {
            prompt += """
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

            """
        } else {
            prompt += """
            【✅ 成功】本次结果是成功！你应该写**爽文**（渐进式）：
            - 主角的小幅进步：比上次更好、抓住关键点
            - 权威人物的逐步认可：眼中惊讶、难得点头、口头赞许
            - 对手的微小失利：小失误、露出破绽、暂时落后
            - 周围人员转变态度：惊讶、羡慕、开始关注
            - 结尾留下悬念：为后续发展铺垫，引发「下一个任务会怎样」的期待

            ⚠️ 注意：不要写得主角突然无敌、所有人完全臣服、对手彻底失败

            """
        }

        // 添加奖励生成要求：统一为专注时间+专注币
        let coins = max(1, input.actualMinutes / 15)
        let focusRewardsRequirement = input.success ? """
        【focusRewards 要求 - 极其重要！】
        - 必须使用实际专注时间：\(input.actualMinutes)分钟
        - 专注币计算：max(1, 分钟数/15)，本次为 \(coins) 专注币
        - 格式（严格）：**奖励**：专注时间+\(input.actualMinutes)分钟，获得 \(coins) 专注币
        - 长度：20字以内
        """ : """
        【focusRewards 要求 - 极其重要！】
        - 格式（严格）：**惩罚**：未获得专注币。挽回任务：完成1个专注任务可获得专注币
        - 长度：25字以内
        """

        prompt += focusRewardsRequirement
        prompt += """

        【输出格式要求】
        你必须返回以下格式的严格JSON，不要包含任何其他文字：
        {
            "narrative": "完整故事文本，400-550字，分段用\\n\\n。⚠️ 重要：narrative中不能包含任何奖励或惩罚内容，奖励信息单独放在focusRewards字段中。用**加粗完整句子**标记20-30处关键内容（约占全文20%）",
            "narrativeSummary": "100字内的情感转折概要",
            "focusRewards": "\(input.success ? "**奖励**：专注时间+\(input.actualMinutes)分钟，获得 \(max(1, input.actualMinutes/15)) 专注币" : "**惩罚**：未获得专注币。挽回任务：完成1个专注任务可获得专注币")",
            "nextChapterHook": "70-100字的悬念引子"
        }

        ⚠️ 重要提示：
        1. narrative字段只能包含剧情文本，绝对不能包含任何奖励或惩罚内容
        2. 奖励/惩罚信息必须单独放在focusRewards字段中
        3. 必须使用实际专注时间\(input.actualMinutes)分钟
        4. 必须返回合法的JSON格式
        """
        return prompt
    }

    /// 根据标签动态生成奖励类型
    private static func generateDynamicRewardTypes(tags: [String], genre: StoryGenre, success: Bool) -> [String] {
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

    // MARK: - Parsing

    private static func parseResponse(_ raw: String) -> StoryContinuatorOutput? {
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        // 尝试提取 ```json ... ``` 或纯 JSON
        var jsonStr = trimmed
        if let start = trimmed.range(of: "```json"),
           let end = trimmed.range(of: "```", range: start.upperBound..<trimmed.endIndex) {
            jsonStr = String(trimmed[start.upperBound..<end.lowerBound])
        } else if let start = trimmed.range(of: "```"),
                  let end = trimmed.range(of: "```", range: start.upperBound..<trimmed.endIndex) {
            jsonStr = String(trimmed[start.upperBound..<end.lowerBound])
        }

        guard let data = jsonStr.data(using: .utf8),
              let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let narrative = json["narrative"] as? String,
              let focusRewards = json["focusRewards"] as? String,
              !narrative.isEmpty,
              !focusRewards.isEmpty else {
            #if DEBUG
            print("[parseResponse] ❌ 基本字段验证失败")
            #endif
            return nil
        }

        // 安全检查：确保 narrative 不包含原始 JSON 结构
        if isNarrativeContaminated(narrative) {
            #if DEBUG
            print("[parseResponse] ❌ narrative 包含原始 JSON 污染")
            #endif
            return nil
        }

        // 安全检查：确保 focusRewards 不包含原始 JSON 结构
        if isNarrativeContaminated(focusRewards) {
            #if DEBUG
            print("[parseResponse] ❌ focusRewards 包含原始 JSON 污染")
            #endif
            return nil
        }

        let narrativeSummary = (json["narrativeSummary"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines)
        let nextChapterHook = json["nextChapterHook"] as? String

        #if DEBUG
        print("[parseResponse] ✅ 解析成功，叙事长度: \(narrative.count)")
        #endif

        let normalizedNarrative = normalizeQuotes(in: narrative.trimmingCharacters(in: .whitespacesAndNewlines))
        return StoryContinuatorOutput(
            narrative: normalizedNarrative,
            narrativeSummary: narrativeSummary?.isEmpty == false ? narrativeSummary : nil,
            focusRewards: focusRewards.trimmingCharacters(in: .whitespacesAndNewlines),
            nextChapterHook: nextChapterHook?.isEmpty == false ? nextChapterHook : nil,
            isFallback: false
        )
    }

    /// 检查叙事内容是否被原始 JSON 污染（防止"完全乱码"问题）
    private static func isNarrativeContaminated(_ text: String) -> Bool {
        // 检查是否包含 JSON 字段名模式
        let jsonFieldPatterns = [
            "\"narrative\":",
            "\"narrativeSummary\":",
            "\"focusRewards\":",
            "\"nextChapterHook\":",
            "\"prologueBackground\":",
            "\"prologueIntro\":",
            "\"openingNarrative\":",
            "\"chapterTitle\":",
            "\"missionTitle\":",
            "\"successNarrative\":",
            "\"failureNarrative\":"
        ]

        for pattern in jsonFieldPatterns {
            if text.contains(pattern) {
                return true
            }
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

    /// 将叙事中的引号简单规范为中文双引号（不改动其它内容）
    private static func normalizeQuotes(in text: String) -> String {
        // 只做最小替换：将「」替换为中文直角引号“”
        var result = text
        result = result.replacingOccurrences(of: "「", with: "“")
        result = result.replacingOccurrences(of: "」", with: "”")
        return result
    }
}
