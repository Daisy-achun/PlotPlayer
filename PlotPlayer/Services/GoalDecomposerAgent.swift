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

        #if DEBUG
        print("[GoalDecomposer] 开始LLM调用...")
        print("[GoalDecomposer] 目标: \(input.rawGoal)")
        print("[GoalDecomposer] 标签: \(input.tags)")
        print("[GoalDecomposer] 类型: \(input.genre)")
        #endif

        let systemPrompt = buildSystemPrompt(genre: input.genre, tags: input.tags, useSecondPerson: input.useSecondPerson)

        // 强化开场指令的 userPrompt
        let userPrompt = """
        用户目标：\(input.rawGoal)

        【重要提醒】生成 openingNarrative 时必须遵守：
        ⛔ 禁止写："你，XXX，一个被..."这种介绍式开场
        ✅ 必须写：直接用对话、动作、冲突切入场景

        请根据目标拆解并生成故事 JSON。
        """

        // 尝试最多2次
        for attempt in 1...2 {
            do {
                #if DEBUG
                print("[GoalDecomposer] 第\(attempt)次尝试调用LLM...")
                #endif

                let raw = try await LLMService.chat(
                    systemPrompt: systemPrompt,
                    userPrompt: userPrompt,
                    model: "glm-4",
                    maxTokens: 2500
                )

                #if DEBUG
                print("[GoalDecomposer] LLM调用成功，响应长度: \(raw.count)")
                #endif

                if let result = parseAndBuildStory(raw: raw, goal: input.rawGoal, genre: input.genre, tags: input.tags) {
                    #if DEBUG
                    print("[GoalDecomposer] ✅ 解析成功")
                    #endif
                    return result
                } else {
                    #if DEBUG
                    print("[GoalDecomposer] ⚠️ 解析失败，响应内容: \(raw.prefix(500))")
                    #endif
                }
            } catch {
                #if DEBUG
                print("[GoalDecomposer] ❌ LLM调用失败(第\(attempt)次): \(error.localizedDescription)")
                #endif
            }
        }

        #if DEBUG
        print("[GoalDecomposer] ❌ 所有尝试均失败，返回nil使用模板降级")
        #endif
        return nil
    }

    /// 生成开场示例文本（根据标签动态生成，支持所有标签）
    private static func getOpeningExamples(for genre: StoryGenre, tags: [String]) -> String {
        // 分析标签类型
        let tagInfo = analyzeTags(tags: tags)

        // 根据标签类型生成示例
        return """
        ═══════════════════════════════════════════════════════════════════════════════
        【基于标签的开场示例（参考格式和风格，禁止完全照抄）】
        ═══════════════════════════════════════════════════════════════════════════════

        标签主题：\(tags.joined(separator: " + "))
        场景类型：\(tagInfo.sceneType)
        人物类型：\(tagInfo.characterType)
        故事基调：\(tagInfo.storyTone)

        ✅ 对话开场示例（\(tagInfo.storyTone)主题）：
        \(generateDialogueOpeningExample(tagInfo: tagInfo))

        ✅ 动作开场示例（\(tagInfo.sceneType)场景）：
        \(generateActionOpeningExample(tagInfo: tagInfo))

        ✅ 冲突开场示例（\(tagInfo.characterType)视角）：
        \(generateConflictOpeningExample(tagInfo: tagInfo))

        ═══════════════════════════════════════════════════════════════════════════════
        ⚠️ 重要提醒：
        1. 以上示例仅展示格式和风格，每次生成必须创造全新的场景和人物
        2. 禁止使用固定的名字（如顾寒沉、林绿茶等），必须根据标签创造全新人物
        3. 场景、人物、剧情都必须完全贴合用户选择的标签
        4. 对于用户自定义标签，根据标签名称合理推断场景和人物
        ═══════════════════════════════════════════════════════════════════════════════
        """
    }

    /// 生成对话开场示例
    private static func generateDialogueOpeningExample(tagInfo: TagAnalysisInfo) -> String {
        let scene = tagInfo.sceneType
        let character = tagInfo.characterType

        if scene.contains("学校") {
            return "\"\"同学，你的书掉了。\"一个清亮的声音在你身后响起。你回过头，**阳光从他身后洒进来，给他的轮廓镀上了一层金边**。\"我叫林宇，大二计算机系的。\"他笑着说，**眼睛里有星星**。**你低下头，掩饰自己发烫的脸颊**。"
        } else if scene.contains("公司") || scene.contains("豪华") {
            return "\"\"这份方案需要您签字。\"助理的声音在门外响起。你低头，看到自己的倒影映在办公桌的玻璃上——**头发凌乱，身上的廉价衬衫和这个奢华的办公室格格不入**。门外传来高跟鞋的声音，越来越近。**你知道那是谁，也知道接下来会发生什么**。"
        } else if scene.contains("皇宫") || scene.contains("古代") {
            return "\"\"跪下。\"那个男人的声音冷漠得没有一丝温度。你跪在大殿中央，**膝盖已经失去了知觉**。周围的人在窃窃私语，有人在笑，有人在摇头。**你抬起头，看向高位上的那个人**，眼中没有恐惧，只有不屈。"
        } else if scene.contains("温馨") {
            return "\"\"这里有人坐吗？\"一个温柔的声音在你头顶响起。你抬起头，看到一个男生站在那里，**手里拿着两杯咖啡**。\"我看你一个人，想跟你一起。\"他笑着说，**眼睛里有春天的暖意**。"
        } else {
            return "\"\"这就是你住的地方？\"一个声音在你身后响起。你转过身，看到一个陌生的人站在门口，**眼神里带着探究**。\"我是新来的邻居。\"他说，**但你知道他来者不善**。"
        }
    }

    /// 生成动作开场示例
    private static func generateActionOpeningExample(tagInfo: TagAnalysisInfo) -> String {
        let scene = tagInfo.sceneType

        if scene.contains("学校") {
            return "图书馆里静悄悄的，只有翻书的声音。你坐在靠窗的位置，**阳光洒在桌面上，把你的影子拉得很长**。对面突然传来一阵轻响，你抬头，**看到一个陌生人正坐在你对面，手里拿着和你一样的一本书**。他抬起头，目光和你相遇，**空气仿佛凝固了一秒**。"
        } else if scene.contains("公司") || scene.contains("豪华") {
            return "会议室里静悄悄的，所有人都在等你。你推开门，**几十双眼睛齐刷刷地看向你**。桌上放着一份文件，**红色的解聘书三个字格外刺眼**。你深吸一口气，**走到主位坐下**——从今天起，**这就是你的战场**。"
        } else if scene.contains("皇宫") || scene.contains("古代") {
            return "深夜的皇宫一片死寂，只有巡逻士兵的脚步声。你站在御花园中，**月光洒在你的脸上**。你知道，**今夜是你唯一的机会**。你握紧手中的匕首，**指节已经发白**。今夜，**要么成功，要么死亡**。"
        } else if scene.contains("温馨") {
            return "咖啡馆里飘着淡淡的香气，你坐在靠窗的位置，**看着窗外的雨**。门铃响起，一个身影走了进来——**是他**。他收起雨伞，**雨水顺着他的发梢滴落**。他找到你的位置，**在你对面坐下**，**脸上的笑容让你感到温暖**。"
        } else {
            return "夜幕降临，你站在空旷的街道上，**风从四面八方吹来**。你知道，**今夜将是改变一切的一夜**。你握紧拳头，**深吸一口气**，然后迈出了第一步。"
        }
    }

    /// 生成冲突开场示例
    private static func generateConflictOpeningExample(tagInfo: TagAnalysisInfo) -> String {
        let scene = tagInfo.sceneType
        let character = tagInfo.characterType

        if scene.contains("学校") {
            return "\"\"不是吧？又是她？\"窃窃私语传入你的耳朵。你端着餐盘，**感觉周围的人都在看你**。昨天的事情已经传遍了整个校园——**你在某件事上失败了**。你找了个角落坐下，**低头快速扒着饭**。但就在这时，一个阴影笼罩了你——\"这里有人坐吗？\""
        } else if scene.contains("公司") || scene.contains("豪华") {
            return "\"\"这就是你带来的新员工？\"那个男人的声音里满是失望。会议室里一片死寂，**所有人的目光都集中在你身上**。**你握紧了手中的文件，指节泛白**。这是你的第一份工作，**也是你证明自己的唯一机会**。"
        } else if scene.contains("皇宫") || scene.contains("古代") {
            return "\"\"把这个贱婢拖下去！\"尖厉的声音划破了清晨的宁静。你跪在地上，**周围的人都在看你的笑话**。你知道，**在这个吃人的地方，没有人会同情弱者**。你低下头，**握紧了拳头**——**总有一天，你会让所有人刮目相看**。"
        } else if scene.contains("温馨") {
            return "\"\"我们分手吧。\"这五个字像刀子一样割着你的心。你站在街头，**看着他转身离去的背影**。**眼泪止不住地流下来**，但你没有追上去。**你知道，从这一刻起，你必须学会独自坚强**。"
        } else {
            return "\"\"这就是你的全部实力？\"嘲讽的声音在你耳边响起。你站在原地，**周围的人都在嘲笑你**。**你握紧了拳头，指节泛白**。这是你第无数次失败，**但你告诉自己——绝不能放弃**。"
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

        // 根据标签动态生成指导（支持所有标签，包括用户自定义标签）
        let tagGuidance = generateTagBasedGuidance(tags: tags, genre: genre)

        // 顶级网文写作风格指南
        let writingStyleGuide = generateWebNovelWritingStyleGuide()

        // 【最关键的开场指令】- 放在 prompt 最前面，确保 LLM 优先遵守
        let criticalOpeningInstruction = """

        ═══════════════════════════════════════════════════════════════════════════════
        【极其重要的开场写作指令 - 必须严格遵守！】
        ═══════════════════════════════════════════════════════════════════════════════

        ⛔ 禁止介绍式开场写法（一票否决）：
        ❌ 错误："你，林晓月，一个被仙界视为废材的凡人女童..."
        ❌ 错误："你是集团总裁的女儿，被继母陷害..."
        ❌ 错误："你，某某，穿越到了古代..."

        ✅ 正确的开场写法（顶级网文标准）：
        1. 【对话开场】直接用人物对话切入：
           "\"学废物资，帮我交一下作业。\"一张试卷甩在你桌上..."

        2. 【动作开场】直接用动作描写切入：
           "雨夜，破庙。你坐在火堆旁，突然——**剑气破空而来**..."

        3. 【冲突开场】直接进入冲突场景：
           "\"cut！\"导演的声音像刀子一样划破片场..."

        4. 【悬念开场】制造疑问和好奇心：
           "掌门大殿之上，所有人都在等你的答案。**跪下，还是死？**"

        📌 开场黄金法则：
        • 开头50字内必须进入冲突场景
        • 禁止任何形式的"你，XXX，是/被..."句式
        • 禁止在开头交代主角的身世、背景、来历
        • 让读者通过剧情悬念自然想知道主角是谁
        • 学习三生三世十里桃花、斗罗大陆等顶级网文的开场方式

        ═══════════════════════════════════════════════════════════════════════════════
        """

        return """
        你是「专注羊」的故事架构师。你的使命是根据用户的大目标，设计一个**高度沉浸式、张力十足、让人无法自拔**的故事背景，并拆解为6-8个递进式的故事里程碑。

        故事类型：\(genreDesc)
        \(personHint)

        \(tagGuidance)

        \(writingStyleGuide)

        \(criticalOpeningInstruction)

        【核心设计原则】
        1. 🎯 沉浸式：让用户在完成每个专注任务时，感到自己在推动故事发展
        2. 🔄 递进性：**必须生成6-8个里程碑**（重要！少于6个或超过8个都是错误的），形成清晰的进度阶梯
        3. ⚡ 张力感：从开场的压力→中段的冲突→高潮的决战，节奏逐渐加速
        4. 🎪 爽感/虐感：每个里程碑都内含成功（爽）或失败（虐）的二分法，强化用户的代入感
        5. 🌟 目标关联：故事目标要与用户的真实目标直接相关，完成任务即等于故事推进

        【严禁事项】
        ❌ 使用固定的人物名字（顾寒沉、林绿茶等）——必须根据标签创造全新人物
        ❌ 使用介绍式开场写法——开场必须直接进入冲突场景
        ❌ 内容与标签无关——标签是约束，不是建议
        ❌ 平淡乏味的故事——必须有对抗、有压力、有高潮

        【里程碑设计指南】
        - **必须生成6-8个里程碑**（重要！不是2-3个，不是10个，是6-8个）
        - 每个里程碑应该代表故事中的一个关键转折点
        - 里程碑名称应该能独立成为一个小故事的标题
        - 章节标题必须「第X章 四字成语/短语」，**完全贴合用户选择的标签**
        - 系统提示必须**与标签场景和人物相关**，禁止使用通用模板
        - 从简到难、从隐到显、从压抑到爆发的递进关系

        ⚠️ 标签适配要求：
        - **所有场景、人物、章节标题、系统提示都必须完全贴合用户选择的标签**
        - **禁止套用不相关模板**（如：校园标签下出现职场场景、职场标签下出现校园场景）
        - **用户自定义标签**：根据标签名称合理推断场景和人物

        【加粗标记要求（极其重要）- 加粗完整句子】
        在 storyBackground、protagonistIntro、openingNarrative 中使用 **完整的句子** 进行标记，而不是单个词：
        * **完整句子示例**：**你是集团最不起眼的实习生，被继妹压制三年**、**这场仗，你必须赢**、**从今日起，你就是主角**
        * ❌ 不要只加粗词组：**主角**、**霸总**、**集团大楼**（错误）
        * ✅ 要加粗完整句子：**你是顾氏集团最不起眼的实习生**、**今夜就是你翻身的机会**（正确）
        * 每个字段至少3-5个加粗句子，确保读者能快速抓住核心信息

        【开场示例参考 - 学习这些写法】

        \(getOpeningExamples(for: genre, tags: tags))

        【JSON 格式要求】
        ⚠️ **极其重要：必须生成6-8个里程碑！不是2-3个，不是10个，是6-8个！**

        必须返回严格 JSON，格式如下（不要包含其他文字）：
        {
            "title": "《故事标题》（带书名号，一听就牛逼、一听就爽）",
            "synopsis": "一句话简介，突出故事的核心张力",
            "location": "主要场景地点（如：顶级互联网公司、魔法学院、古代长安等）",
            "storyBackground": "故事背景3-5句。讲清楚：用户是谁、面临什么压力、要达成什么目标。必须用**加粗完整句子**标记关键信息，至少3-5处。",
            "protagonistIntro": "主角人物介绍3-5句。讲清楚：年纪、身份、性格、当前困境。必须用**加粗完整句子**标记关键身份和吸引点，至少3-5处。",
            "openingNarrative": "300字左右。⛔【严禁】禁止介绍式写法，如：'你，XXX，一个被...'、'你是XXX，因为...'、'你，某某，穿越到...'。✅【必须】直接用对话/动作/冲突切入场景，如：'\\\"XXX！\\\"一个声音响起...'、'雨夜，破庙...'、'掌门大殿之上，所有人都...。用第二人称「你」叙述，禁止连续\\\"你\\\"开头。必须用**加粗完整句子**标记关键信息，至少8-12处。",
            "climax": "高潮预告1句。15字以内，暗示故事的最终对决会是什么样的",
            "milestones": [
                {
                    "title": "阶段1名称（要体现故事的推动）",
                    "chapterTitle": "第一章 四字名",
                    "systemPrompt": "与剧情相关的系统提示（20字内）。必须贴合故事人物和当前剧情，禁止使用通用模板。"
                },
                ...总共6-8个里程碑...
            ],
            "recommendedFinalReward": "完成此大目标后用户给自己的奖励建议，如：买一台 iPad、吃一顿大餐（10字内）",
            "recommendedChapterRewards": {
                "第一章 四字名": "该章完成后的阶段奖励建议，如：一杯奶茶、看电影（8字内）",
                "第二章 四字名": "...",
                ...每章一个...
            }
        }

        【质量检查清单】
        ✅ milestones 数量是6-8个（不是2-3个，不是10个！）
        ✅ title 有《》书名号
        ✅ title 听起来真的爽（如：逆袭、宗师、觉醒、穿越）
        ✅ synopsis 让人想读下去
        ✅ storyBackground 清楚说明了压力和目标
        ✅ protagonistIntro 用第二人称「你」
        ✅ openingNarrative 用第二人称「你」
        ✅ openingNarrative 直接进入冲突场景，没有介绍式写法（最重要！）
        ✅ openingNarrative 用对话或动作开场（最重要！）
        ✅ openingNarrative 禁止"你，XXX，是/被..."句式（最重要！）
        ✅ milestones 有递进关系、没有跳跃、从开始到高潮
        ✅ chapterTitle 都是「第X章 四字XX」型
        ✅ 每个milestone的systemPrompt必须贴合故事人物和当前剧情，禁止使用通用模板
        ✅ 内容**完全贴合用户选择的标签**，不套用无关模板
        ✅ 对于**用户自定义标签**，根据标签名称合理推断场景和人物

        ⚠️ 再次强调：openingNarrative 必须使用对话/动作直接切入冲突场景，禁止任何介绍式写法！
        ⚠️ 再次强调：systemPrompt必须与剧情人物相关，禁止通用模板！
        ⚠️ 再次强调：必须生成6-8个里程碑，这是硬性要求！
        ⚠️ 再次强调：所有内容必须完全贴合用户选择的标签，包括用户自定义标签！

        输出必须是合法 JSON。
        """
    }

    private static func parseAndBuildStory(raw: String, goal: String, genre: StoryGenre, tags: [String] = []) -> GeneratedStory? {
        #if DEBUG
        print("[GoalDecomposer] 开始解析LLM响应...")
        print("[GoalDecomposer] 原始响应长度: \(raw.count)")
        print("[GoalDecomposer] 原始响应前300字: \(String(raw.prefix(300)))")
        #endif

        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        var jsonStr = trimmed

        // 尝试提取 JSON
        if let start = trimmed.range(of: "```json"),
           let end = trimmed.range(of: "```", range: start.upperBound..<trimmed.endIndex) {
            jsonStr = String(trimmed[start.upperBound..<end.lowerBound])
            #if DEBUG
            print("[GoalDecomposer] 使用```json...```提取")
            #endif
        } else if let start = trimmed.range(of: "```"),
                  let end = trimmed.range(of: "```", range: start.upperBound..<trimmed.endIndex) {
            jsonStr = String(trimmed[start.upperBound..<end.lowerBound])
            #if DEBUG
            print("[GoalDecomposer] 使用```...```提取")
            #endif
        } else if let firstBrace = trimmed.firstIndex(of: "{"),
                  let lastBrace = trimmed.lastIndex(of: "}"),
                  firstBrace < lastBrace {
            jsonStr = String(trimmed[firstBrace...lastBrace])
            #if DEBUG
            print("[GoalDecomposer] 使用{...}提取")
            #endif
        } else {
            #if DEBUG
            print("[GoalDecomposer] ❌ 无法找到JSON格式")
            #endif
            return nil
        }

        #if DEBUG
        print("[GoalDecomposer] 提取的JSON长度: \(jsonStr.count)")
        #endif

        // 尝试修复截断的JSON
        let fixedJsonStr = attemptFixTruncatedJSON(jsonStr)

        guard let data = fixedJsonStr.data(using: .utf8),
              let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            #if DEBUG
            print("[GoalDecomposer] ❌ JSON解析失败（尝试修复后仍然失败）")
            print("[GoalDecomposer] 提取的JSON字符串前200字: \(String(jsonStr.prefix(200)))")
            #endif

            // 尝试使用正则表达式提取各个字段
            #if DEBUG
            print("[GoalDecomposer] 尝试使用正则表达式提取字段...")
            #endif
            return parseUsingRegex(jsonStr, goal: goal, genre: genre, tags: tags)
        }

        #if DEBUG
        print("[GoalDecomposer] ✅ JSON解析成功")
        print("[GoalDecomposer] JSON键: \(json.keys.joined(separator: ", "))")
        #endif

        // 检查关键字段
        var missingFields: [String] = []
        if json["title"] == nil { missingFields.append("title") }
        if json["milestones"] == nil { missingFields.append("milestones") }

        if !missingFields.isEmpty {
            #if DEBUG
            print("[GoalDecomposer] ❌ 缺少必需字段: \(missingFields.joined(separator: ", "))")
            #endif
            // 如果缺少关键但可以降级的字段，使用模板
        }

        // 安全检查：确保提取的内容不包含原始JSON结构
        func sanitizeField(_ value: String?, fieldName: String) -> String {
            guard let value = value, !value.isEmpty else { return "" }

            // 检查内容是否看起来像原始JSON（包含字段名模式）
            let jsonFieldPatterns = ["\"title\":", "\"synopsis\":", "\"location\":", "\"storyBackground\":",
                                     "\"prologueBackground\":", "\"protagonistIntro\":", "\"prologueIntro\":",
                                     "\"openingNarrative\":", "\"climax\":", "\"milestones\":"]

            for pattern in jsonFieldPatterns {
                if value.contains(pattern) {
                    #if DEBUG
                    print("[GoalDecomposer] ⚠️ 字段 \(fieldName) 包含原始JSON模式，使用模板替代")
                    #endif
                    // 返回空字符串，让调用方使用模板
                    return ""
                }
            }

            // 检查是否包含未转义的引号（常见的JSON错误）
            if value.components(separatedBy: "\"").count > 10 && !value.contains("\\\"") {
                #if DEBUG
                print("[GoalDecomposer] ⚠️ 字段 \(fieldName) 可能包含未转义的引号")
                #endif
                // 尝试修复：移除可能导致问题的内容
                return value.components(separatedBy: "\"").joined(separator: "'")
            }

            return value
        }

        var title = sanitizeField((json["title"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines), fieldName: "title")
            ?? StoryGeneratorService.templateTitle(genre: genre, goal: goal, tags: tags)
        if !title.hasPrefix("《") { title = "《\(title)" }
        if !title.hasSuffix("》") { title = "\(title)》" }
        if title.isEmpty { title = StoryGeneratorService.templateTitle(genre: genre, goal: goal, tags: tags) }

        let synopsis = sanitizeField((json["synopsis"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines), fieldName: "synopsis")
            ?? StoryGeneratorService.templateSynopsis(genre: genre, goal: goal, tags: tags)
        let location = sanitizeField((json["location"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines), fieldName: "location")
            ?? StoryGeneratorService.templateLocation(genre: genre, goal: goal, tags: tags)
        let storyBackground = sanitizeField((json["storyBackground"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines), fieldName: "storyBackground")
            ?? StoryGeneratorService.templateStoryBackground(genre: genre, goal: goal, tags: tags)
        let protagonistIntro = sanitizeField((json["protagonistIntro"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines), fieldName: "protagonistIntro")
            ?? StoryGeneratorService.templateProtagonistIntro(genre: genre, goal: goal, tags: tags)
        let openingNarrative = sanitizeField((json["openingNarrative"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines), fieldName: "openingNarrative")
            ?? StoryGeneratorService.templateOpening(genre: genre, goal: goal, tags: tags)
        let climax = sanitizeField((json["climax"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines), fieldName: "climax")
            ?? StoryGeneratorService.templateClimax(genre: genre, tags: tags)

        guard let milestonesArr = json["milestones"] as? [[String: Any]],
              !milestonesArr.isEmpty else {
            #if DEBUG
            print("[GoalDecomposer] ❌ milestones字段缺失或为空")
            #endif
            return nil
        }

        let chapterTitles = StoryGeneratorService.chapterTitles[genre] ?? ["第一章 序幕", "第二章 初章", "第三章 进阶", "第四章 高潮", "第五章 终章"]
        let fallbacks = ["第一章", "第二章", "第三章", "第四章", "第五章", "第六章", "第七章", "第八章", "第九章", "第十章"]

        // 计算每章应该有多少个里程碑（基于里程碑总数和章节数）
        let totalMilestones = milestonesArr.count
        let totalChapters = min(chapterTitles.count, (totalMilestones + 2) / 3) // 假设每章至少3个里程碑
        let milestonesPerChapter = max(1, totalMilestones / totalChapters)

        #if DEBUG
        print("[GoalDecomposer] 里程碑总数: \(totalMilestones), 章节数: \(totalChapters), 每章里程碑数: \(milestonesPerChapter)")
        print("[GoalDecomposer] 预定义章节标题: \(chapterTitles)")
        #endif

        let milestones: [GeneratedMilestone] = milestonesArr.prefix(10).enumerated().map { i, m in
            let titleVal = (m["title"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines)
                ?? "阶段\(i + 1)"

            // 计算当前里程碑属于哪一章
            let chapterIndex = min(i / milestonesPerChapter, chapterTitles.count - 1)
            let expectedChapterTitle = chapterTitles[chapterIndex]

            var chapterTitle = (m["chapterTitle"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines)

            #if DEBUG
            print("[GoalDecomposer] 里程碑 \(i): \(titleVal)")
            print("[GoalDecomposer]   LLM返回的章节标题: \(chapterTitle ?? "无")")
            print("[GoalDecomposer]   预期的章节标题: \(expectedChapterTitle)")
            #endif

            if chapterTitle == nil || chapterTitle!.isEmpty {
                // 如果LLM没有提供章节标题，使用预定义的
                chapterTitle = expectedChapterTitle
                #if DEBUG
                print("[GoalDecomposer]   使用预定义章节标题")
                #endif
            } else {
                // LLM提供了章节标题，验证它是否合理
                // 检查章节标题是否包含正确的章节编号
                let expectedChapterNum = chapterIndex + 1
                let llmChapterNum = extractChapterNumber(chapterTitle!)

                if llmChapterNum != expectedChapterNum {
                    #if DEBUG
                    print("[GoalDecomposer]   ⚠️ LLM章节编号(\(llmChapterNum))与预期不符(\(expectedChapterNum))，使用预定义标题")
                    #endif
                    chapterTitle = expectedChapterTitle
                }
            }

            // 确保章节标题格式正确
            if !chapterTitle!.hasPrefix("第") {
                chapterTitle = "\(fallbacks[min(chapterIndex, fallbacks.count - 1)]) \(chapterTitle!)"
            }

            #if DEBUG
            print("[GoalDecomposer]   最终章节标题: \(chapterTitle!)")
            #endif

            let variants = StoryGeneratorService.missionWrap(genre: genre, milestone: titleVal, index: i, tags: tags)
            // 优先使用LLM生成的系统提示，否则使用模板
            let llmSystemPrompt = (m["systemPrompt"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines)
            let sysPrompt = llmSystemPrompt ?? StoryGeneratorService.systemPrompt(genre: genre, milestone: titleVal, index: i, tags: tags)
            return GeneratedMilestone(
                id: "m\(i + 1)",
                order: i + 1,
                title: titleVal,
                chapterTitle: chapterTitle!,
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

        let recommendedFinalReward = (json["recommendedFinalReward"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines)
        let recommendedChapterRewardsRaw = json["recommendedChapterRewards"] as? [String: Any]
        let recommendedChapterRewards: [String: String]? = recommendedChapterRewardsRaw?.compactMapValues { $0 as? String }.filter { !$0.value.isEmpty }

        #if DEBUG
        print("[GoalDecomposer] ✅ 故事构建成功: \(title), \(milestones.count)个里程碑")
        #endif

        return GeneratedStory(
            title: title,
            synopsis: synopsis,
            location: location,
            storyBackground: storyBackground,
            protagonistIntro: protagonistIntro,
            openingNarrative: openingNarrative,
            climax: climax,
            milestones: milestones,
            recommendedFinalReward: recommendedFinalReward?.isEmpty == true ? nil : recommendedFinalReward,
            recommendedChapterRewards: recommendedChapterRewards
        )
    }

    // MARK: - Helper functions for robust JSON parsing

    /// 尝试修复截断的JSON（关闭未闭合的括号和引号）
    private static func attemptFixTruncatedJSON(_ jsonStr: String) -> String {
        var fixed = jsonStr
        let openBraces = fixed.components(separatedBy: "{").count - 1
        let closeBraces = fixed.components(separatedBy: "}").count - 1
        let openBrackets = fixed.components(separatedBy: "[").count - 1
        let closeBrackets = fixed.components(separatedBy: "]").count - 1

        // 关闭未闭合的数组
        let missingBrackets = openBrackets - closeBrackets
        if missingBrackets > 0 {
            fixed += String(repeating: "]", count: missingBrackets)
        }

        // 关闭未闭合的对象
        let missingBraces = openBraces - closeBraces
        if missingBraces > 0 {
            fixed += String(repeating: "}", count: missingBraces)
        }

        return fixed
    }

    /// 当JSON解析失败时，尝试使用正则表达式提取各个字段
    private static func parseUsingRegex(_ jsonStr: String, goal: String, genre: StoryGenre, tags: [String] = []) -> GeneratedStory? {
        #if DEBUG
        print("[GoalDecomposer] 使用正则表达式解析字段...")
        #endif

        // 字段名称映射：处理LLM可能返回的不同字段名
        let fieldMappings: [String: [String]] = [
            "title": ["title"],
            "synopsis": ["synopsis"],
            "location": ["location"],
            "storyBackground": ["storyBackground", "prologueBackground", "background", "prologue"],
            "protagonistIntro": ["protagonistIntro", "prologueIntro", "intro", "protagonist"],
            "openingNarrative": ["openingNarrative", "opening", "narrative"],
            "climax": ["climax", "ending"]
        ]

        func extractField(_ fieldName: String) -> String? {
            // 获取该字段的所有可能名称
            let possibleNames = fieldMappings[fieldName] ?? [fieldName]

            for name in possibleNames {
                // 匹配 "fieldName": "value" 或 "fieldName": "value",
                // 使用非贪婪匹配，支持多行
                let pattern = "\"\\\(name)\"\\s*:\\s*\"([^\"]*(?:\"[^\"]*)*)\""
                guard let regex = try? NSRegularExpression(pattern: pattern, options: [.dotMatchesLineSeparators]),
                      let match = regex.firstMatch(in: jsonStr, range: NSRange(jsonStr.startIndex..., in: jsonStr)),
                      let range = Range(match.range(at: 1), in: jsonStr) else {
                    continue
                }
                let value = String(jsonStr[range])
                #if DEBUG
                print("[GoalDecomposer] 提取字段 \(fieldName) (使用 \(name)): \(value.prefix(50))...")
                #endif
                return value
            }

            #if DEBUG
            print("[GoalDecomposer] 未找到字段: \(fieldName)")
            #endif
            return nil
        }

        // 提取各个字段
        let title = extractField("title")
            ?? StoryGeneratorService.templateTitle(genre: genre, goal: goal, tags: tags)
        let synopsis = extractField("synopsis")
            ?? StoryGeneratorService.templateSynopsis(genre: genre, goal: goal, tags: tags)
        let location = extractField("location")
            ?? StoryGeneratorService.templateLocation(genre: genre, goal: goal, tags: tags)
        let storyBackground = extractField("storyBackground")
            ?? StoryGeneratorService.templateStoryBackground(genre: genre, goal: goal, tags: tags)
        let protagonistIntro = extractField("protagonistIntro")
            ?? StoryGeneratorService.templateProtagonistIntro(genre: genre, goal: goal, tags: tags)
        let openingNarrative = extractField("openingNarrative")
            ?? StoryGeneratorService.templateOpening(genre: genre, goal: goal, tags: tags)
        let climax = extractField("climax")
            ?? StoryGeneratorService.templateClimax(genre: genre, tags: tags)

        // 对提取的字段进行安全检查
        func sanitizeExtracted(_ value: String?, fieldName: String) -> String {
            guard let value = value, !value.isEmpty else { return "" }

            // 检查内容是否看起来像原始JSON（包含字段名模式）
            let jsonFieldPatterns = ["\"title\":", "\"synopsis\":", "\"location\":", "\"storyBackground\":",
                                     "\"prologueBackground\":", "\"protagonistIntro\":", "\"prologueIntro\":",
                                     "\"openingNarrative\":", "\"climax\":", "\"milestones\":"]

            for pattern in jsonFieldPatterns {
                if value.contains(pattern) {
                    #if DEBUG
                    print("[GoalDecomposer] ⚠️ 正则提取的 \(fieldName) 包含原始JSON，使用模板")
                    #endif
                    return ""
                }
            }

            return value
        }

        // 应用安全检查，如果失败则使用模板
        let finalTitle = sanitizeExtracted(title, fieldName: "title").isEmpty
            ? StoryGeneratorService.templateTitle(genre: genre, goal: goal, tags: tags)
            : title
        let finalSynopsis = sanitizeExtracted(synopsis, fieldName: "synopsis").isEmpty
            ? StoryGeneratorService.templateSynopsis(genre: genre, goal: goal, tags: tags)
            : synopsis
        let finalLocation = sanitizeExtracted(location, fieldName: "location").isEmpty
            ? StoryGeneratorService.templateLocation(genre: genre, goal: goal, tags: tags)
            : location
        let finalStoryBackground = sanitizeExtracted(storyBackground, fieldName: "storyBackground").isEmpty
            ? StoryGeneratorService.templateStoryBackground(genre: genre, goal: goal, tags: tags)
            : storyBackground
        let finalProtagonistIntro = sanitizeExtracted(protagonistIntro, fieldName: "protagonistIntro").isEmpty
            ? StoryGeneratorService.templateProtagonistIntro(genre: genre, goal: goal, tags: tags)
            : protagonistIntro
        let finalOpeningNarrative = sanitizeExtracted(openingNarrative, fieldName: "openingNarrative").isEmpty
            ? StoryGeneratorService.templateOpening(genre: genre, goal: goal, tags: tags)
            : openingNarrative
        let finalClimax = sanitizeExtracted(climax, fieldName: "climax").isEmpty
            ? StoryGeneratorService.templateClimax(genre: genre, tags: tags)
            : climax

        // 尝试提取 milestones 数组
        var milestones: [GeneratedMilestone] = []
        if extractField("milestones") != nil {
            // 尝试解析 milestones 数组
            // 查找所有 { } 对
            let pattern = "\\{[^{}]*\\}"
            if let regex = try? NSRegularExpression(pattern: pattern) {
                let matches = regex.matches(in: jsonStr, range: NSRange(jsonStr.startIndex..., in: jsonStr))
                #if DEBUG
                print("[GoalDecomposer] 找到 \(matches.count) 个里程碑对象")
                #endif
                let chapterTitles = StoryGeneratorService.chapterTitles[genre] ?? ["第一章 序幕", "第二章 初章", "第三章 进阶", "第四章 高潮", "第五章 终章"]
                let fallbacks = ["第一章", "第二章", "第三章", "第四章", "第五章", "第六章", "第七章", "第八章", "第九章", "第十章"]

                // 计算每章应该有多少个里程碑
                let totalMilestones = matches.count
                let totalChapters = min(chapterTitles.count, (totalMilestones + 2) / 3)
                let milestonesPerChapter = max(1, totalMilestones / totalChapters)

                for (i, match) in matches.enumerated() {
                    guard i < 10 else { break }
                    if let range = Range(match.range, in: jsonStr) {
                        let milestoneStr = String(jsonStr[range])
                        // 从 milestoneStr 中提取 title 和 chapterTitle
                        let titleVal = extractFieldFromMilestone(milestoneStr, fieldName: "title") ?? "阶段\(i + 1)"

                        // 计算当前里程碑属于哪一章
                        let chapterIndex = min(i / milestonesPerChapter, chapterTitles.count - 1)

                        var chapterTitle = extractFieldFromMilestone(milestoneStr, fieldName: "chapterTitle")
                        if chapterTitle == nil || chapterTitle!.isEmpty {
                            chapterTitle = chapterTitles[chapterIndex]
                        }
                        // 确保章节标题格式正确
                        if !chapterTitle!.hasPrefix("第") {
                            chapterTitle = "\(fallbacks[min(chapterIndex, fallbacks.count - 1)]) \(chapterTitle!)"
                        }

                        let variants = StoryGeneratorService.missionWrap(genre: genre, milestone: titleVal, index: i, tags: tags)
                        // 优先使用LLM生成的系统提示，否则使用模板
                        let llmSystemPrompt = extractFieldFromMilestone(milestoneStr, fieldName: "systemPrompt")
                        let sysPrompt = llmSystemPrompt ?? StoryGeneratorService.systemPrompt(genre: genre, milestone: titleVal, index: i, tags: tags)
                        milestones.append(GeneratedMilestone(
                            id: "m\(i + 1)",
                            order: i + 1,
                            title: titleVal,
                            chapterTitle: chapterTitle!,
                            systemPrompt: sysPrompt,
                            missionTitle: nil,
                            missionBrief: nil,
                            successNarrative: nil,
                            failureNarrative: nil,
                            estimatedMinutes: nil,
                            difficulty: nil,
                            taskVariants: variants
                        ))
                    }
                }
            }
        }

        // 如果没有提取到里程碑，使用模板
        if milestones.isEmpty {
            #if DEBUG
            print("[GoalDecomposer] 未提取到里程碑，使用模板生成")
            #endif
            let chapterTitles = StoryGeneratorService.chapterTitles[genre] ?? ["第一章 序幕", "第二章 初章", "第三章 进阶", "第四章 高潮", "第五章 终章"]
            let fallbacks = ["第一章", "第二章", "第三章", "第四章", "第五章", "第六章", "第七章", "第八章", "第九章", "第十章"]

            // 生成6个里程碑，每章3个，共2章
            let milestonesPerChapter = 3
            let totalMilestones = 6

            for i in 0..<totalMilestones {
                let titleVal = "阶段\(i + 1)"
                // 计算当前里程碑属于哪一章
                let chapterIndex = min(i / milestonesPerChapter, chapterTitles.count - 1)
                let chapterTitle = chapterTitles[chapterIndex]

                let variants = StoryGeneratorService.missionWrap(genre: genre, milestone: titleVal, index: i, tags: tags)
                let sysPrompt = StoryGeneratorService.systemPrompt(genre: genre, milestone: titleVal, index: i, tags: tags)
                milestones.append(GeneratedMilestone(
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
                ))
            }
        }

        #if DEBUG
        print("[GoalDecomposer] ✅ 使用正则表达式成功构建故事: \(finalTitle), \(milestones.count)个里程碑")
        #endif

        return GeneratedStory(
            title: finalTitle,
            synopsis: finalSynopsis,
            location: finalLocation,
            storyBackground: finalStoryBackground,
            protagonistIntro: finalProtagonistIntro,
            openingNarrative: finalOpeningNarrative,
            climax: finalClimax,
            milestones: milestones,
            recommendedFinalReward: nil,
            recommendedChapterRewards: nil
        )
    }

    /// 从单个里程碑对象中提取字段
    private static func extractFieldFromMilestone(_ milestoneStr: String, fieldName: String) -> String? {
        // 先尝试标准的JSON格式
        let standardPattern = "\"\\(fieldName)\"\\s*:\\s*\"([^\"]*(?:\"[^\"]*)*)\""
        guard let regex = try? NSRegularExpression(pattern: standardPattern, options: [.dotMatchesLineSeparators]),
              let match = regex.firstMatch(in: milestoneStr, range: NSRange(milestoneStr.startIndex..., in: milestoneStr)),
              let range = Range(match.range(at: 1), in: milestoneStr) else {
            return nil
        }
        return String(milestoneStr[range])
    }

    /// 从章节标题中提取章节编号（如"第一章 风暴前夕"返回1）
    private static func extractChapterNumber(_ chapterTitle: String) -> Int {
        // 匹配 "第X章" 或 "第X章 " 格式
        let pattern = "第([一二三四五六七八九十百千0-9]+)章"
        guard let regex = try? NSRegularExpression(pattern: pattern),
              let match = regex.firstMatch(in: chapterTitle, range: NSRange(chapterTitle.startIndex..., in: chapterTitle)),
              let range = Range(match.range(at: 1), in: chapterTitle) else {
            return 0
        }

        let numStr = String(chapterTitle[range])
        return chineseNumberToInt(numStr)
    }

    /// 将中文数字转换为阿拉伯数字
    private static func chineseNumberToInt(_ chinese: String) -> Int {
        let digits = ["零": 0, "一": 1, "二": 2, "三": 3, "四": 4, "五": 5, "六": 6, "七": 7, "八": 8, "九": 9]
        let units = ["": 1, "十": 10, "百": 100, "千": 1000]

        // 如果是纯阿拉伯数字
        if let num = Int(chinese) {
            return num
        }

        // 处理中文数字
        var result = 0
        var temp = 0
        var i = 0

        while i < chinese.count {
            let index = chinese.index(chinese.startIndex, offsetBy: i)
            let char = String(chinese[index])

            if let digit = digits[char] {
                temp = temp * 10 + digit
            } else if let unit = units[char] {
                if unit == 10 && temp == 0 {
                    // 处理 "十一"、"十二" 这种情况
                    temp = 1
                }
                temp *= unit
                result += temp
                temp = 0
            }
            i += 1
        }

        result += temp
        return result
    }

    /// 根据标签动态生成指导内容（支持所有标签，包括用户自定义标签）
    /// 生成顶级网文写作风格指南（基于5部经典网文分析）
    private static func generateWebNovelWritingStyleGuide() -> String {
        return """
        ═══════════════════════════════════════════════════════════════════════════════
        【🔥顶级网文写作风格指南（必须学习并应用）】
        ═══════════════════════════════════════════════════════════════════════════════

        基于《明朝败家子》《武神主宰》《退婚当天，我闪婚了京圈第一大佬》《斗破苍穹》《娇软小人鱼在霸总文里被宠哭》5部经典网文的写作分析：

        📖 【核心写作原则】

        1. **黄金开篇法（5种经典开场）**
           ├─ 【对话开场】直接用人物对话切入，制造悬念
           │  例：「学废物资，帮我交一下作业。」一张试卷甩在你桌上...
           │  例：「跪下。」那个男人的声音冷漠得没有一丝温度...
           ├─ 【动作开场】直接用动作描写切入，快速进入场景
           │  例：雨夜，破庙。你坐在火堆旁，突然——**剑气破空而来**...
           │  例：会议室里静悄悄的，所有人都在等你。你推开门...
           ├─ 【冲突开场】直接进入冲突场景，制造紧张感
           │  例：「cut！」导演的声音像刀子一样划破片场...
           │  例：「这就是你带来的新员工？」那个男人的声音里满是失望...
           ├─ 【悬念开场】制造疑问和好奇心
           │  例：掌门大殿之上，所有人都在等你的答案。**跪下，还是死？**
           │  例：这鱼缸顶部就被封上了，还盖上了一块黑布，将所有光芒隔绝...
           └─ 【氛围开场】用环境描写营造氛围
              例：月光如水，漫天繁星。山崖之颠，你斜躺在草地之上...

        2. **人物塑造法则**
           ├─ 【身份反差】制造身份与现实的强烈对比
           │  • 明朝败家子：现代学霸穿越成古代纨绔，内心现代vs表面败家
           │  • 武神主宰：大陆顶尖强者重生为"废物"，实则强者为尊
           │  • 退婚当天：被弃真千金vs隐藏大佬身份（神医、黑客、金融巨鳄）
           │  • 斗破苍穹：天才沦为废物，实则另有隐情
           │  • 小人鱼：绝美美人鱼vs被抓捕的弱势地位
           ├─ 【性格立体】人物要有复杂的内心世界
           │  • 外表行为与内心想法的反差（如表面嚣张内心谨慎）
           │  • 过去经历对现在性格的影响（如被背叛后的复仇心）
           │  • 在极端情况下的真实反应（如面对背叛者的选择）
           └─ 【对话特色】每个人物都要有独特的说话方式
              • 霸总：简短、有力、不容置疑
              • 学生：青春、活泼、略带稚气
              • 古人：典雅、含蓄、暗藏机锋
              • 反派：阴阳怪气、明褒暗贬

        3. **情节推进节奏**
           ├─ 【快节奏开局】前50字必须进入冲突/悬念
           │  • 不要铺垫背景，直接让读者进入场景
           │  • 用对话/动作快速建立人物关系
           │  • 制造即时的紧张感或好奇心
           ├─ 【递进式冲突】每个阶段都要有新的挑战
           │  • 阶段1：小冲突→介绍人物关系
           │  • 阶段2-3：中等冲突→揭示部分真相
           │  • 阶段4-5：大冲突→对抗升级
           │  • 阶段6-8：终极冲突→高潮对决
           └─ 【伏笔埋设】早期埋下后期爆发的伏笔
              • 不经意提到的某个细节（如特殊的玉佩、戒指）
              • 某个看似无关的人物（如突然出现的神秘人）
              • 某个异常的现象（如身体突然的变化）

        4. **场景描写技巧**
           ├─ 【五感描写】调用视觉、听觉、触觉、嗅觉、味觉
           │  • 视觉：**阳光从他身后洒进来，给他的轮廓镀上了一层金边**
           │  • 听觉：**雨声、风声、脚步声、心跳声**
           │  • 触觉：**冰冷的雨水、温暖的手掌、尖锐的疼痛**
           │  • 嗅觉：**淡淡的香气、血腥味、海水的咸味**
           │  • 味觉：**苦涩、甜蜜、辛辣**
           ├─ 【细节刻画】用具体细节代替笼统描述
           │  ❌ 你很紧张
           │  ✅ **你握紧了拳头，指节已经发白**
           │  ❌ 他很生气
           │  ✅ **他的脸涨得通红，额头青筋暴起**
           └─ 【环境烘托】用环境反映人物心理
              • 紧张时：风雨交加、雷声隆隆
              • 温馨时：阳光明媚、花香四溢
              • 压抑时：乌云密布、空气凝重

        5. **对话设计法则**
           ├─ 【潜台词】话里有话，表面意思与真实意图不同
           │  例：「少爷的病终于好些了，小的...真为少爷高兴」（实则讽刺）
           │  例：「这把椅子坐着挺舒服的」（实则在暗示地位）
           ├─ 【断句技巧】用断句制造节奏感和悬念
           │  例：「你知道，她是...谁的未婚妻吗？」
           │  例：「三个月内，我还你一双健康的腿，顺便...送你几个商业机密」
           └─ 【行动伴随】对话要有动作配合
              • 「你说什么？」他**猛地站起来**，椅子被**撞倒**在地
              • 「我同意。」她**低下头**，掩饰**发烫的脸颊**

        6. **情感共鸣技巧**
           ├─ 【代入感】让读者感同身受
           │  • 描述普遍的情感体验（被误解的委屈、逆袭的爽感）
           │  • 用具体的细节引发共鸣（童年阴影、初恋的甜蜜）
           │  • 展示人物内心的脆弱和坚强
           ├─ 【爽点设计】制造让读者感到爽快的时刻
           │  • 打脸：被看不起的人证明自己
           │  • 逆袭：从底层爬到顶层
           │  • 复仇：对背叛者的惩罚
           │  • 揭秘：真相大白时的震撼
           └─ 【虐点设计】制造让读者心疼的时刻
              • 牺牲自己保护他人
              • 被最信任的人背叛
              • 明明相爱却不能在一起

        7. **章节标题设计**
           ├─ 四字成语/短语，简洁有力
           ├─ 与该章节内容紧密相关
           ├─ 带有悬念或暗示
           例：第一章 败家子、第二章 母亲、第三章 客人、第四章 云岚宗
           例：第一章 让他们慢慢求、第二章 他的腿只有我能治

        8. **系统提示设计**
           ├─ 与当前剧情紧密相关
           ├─ 制造紧迫感或期待感
           ├─ 给出明确的任务目标
           例：「明天的高数考试，今晚必须复习」
           例：「明天的会议，今晚必须完成方案」
           例：「师父三日的考核，今日需精修心法」

        ═══════════════════════════════════════════════════════════════════════════════
        ⚠️ 【核心禁忌】（违反这些将导致故事质量大幅下降）
        ═══════════════════════════════════════════════════════════════════════════════

        ❌ 禁止介绍式开场（如："你，XXX，一个被..."、"你是XXX，因为..."）
        ❌ 禁止大段背景交代（在开场讲故事背景，让读者在剧情中自然了解）
        ❌ 禁止平淡无奇的故事（每个阶段都要有冲突、压力、挑战）
        ❌ 禁止人物性格单一（要有立体感、复杂度、成长弧线）
        ❌ 禁止对话无特色（每个人说话方式要不同，要有潜台词）
        ❌ 禁止笼统描写（要用具体细节，不要"很紧张"、"很生气"等空洞描述）
        ❌ 禁止节奏拖沓（开场50字内必须进入冲突，全程保持快节奏）

        ═══════════════════════════════════════════════════════════════════════════════
        """
    }

    private static func generateTagBasedGuidance(tags: [String], genre: StoryGenre) -> String {
        guard !tags.isEmpty else { return "" }

        // 分析标签类型
        let tagInfo = analyzeTags(tags: tags)

        var guidance = """

        ═══════════════════════════════════════════════════════════════════════════════
        【🔥标签专用设定（极其重要，必须严格遵守！）】
        ═══════════════════════════════════════════════════════════════════════════════

        📍 用户选择的标签：\(tags.joined(separator: " + "))

        🎯 标签分析结果：
        • 主要场景类型：\(tagInfo.sceneType)
        • 人物身份类型：\(tagInfo.characterType)
        • 故事基调：\(tagInfo.storyTone)

        📍 推荐场景设定：
        \(tagInfo.sceneSuggestions)

        👤 推荐人物身份：
        \(tagInfo.characterSuggestions)

        📖 推荐章节标题格式：
        \(tagInfo.chapterTitleExamples)

        ⚙️ 推荐系统提示格式：
        \(tagInfo.systemPromptExamples)

        🎯 推荐剧情方向：
        \(tagInfo.storyDirections)

        ═══════════════════════════════════════════════════════════════════════════════
        """

        return guidance
    }

    /// 分析标签，提取场景、人物、剧情等信息
    private static func analyzeTags(tags: [String]) -> TagAnalysisInfo {
        var sceneType = "通用场景"
        var characterType = "普通人"
        var storyTone = "日常"
        var sceneSuggestions = [String]()
        var characterSuggestions = [String]()
        var chapterTitleExamples = [String]()
        var systemPromptExamples = [String]()
        var storyDirections = [String]()

        // 标签关键词映射
        let tagKeywords: [String: (scene: String, character: String, tone: String)] = [
            "校园": ("学校场景", "学生", "青春成长"),
            "学校": ("学校场景", "学生", "青春成长"),
            "甜宠": ("温馨场景", "恋人", "甜蜜温暖"),
            "日常": ("日常生活", "普通人", "轻松日常"),
            "豪门": ("豪华场景", "豪门人物", "奢华富贵"),
            "霸总": ("公司场景", "总裁/高管", "商战风云"),
            "职场": ("办公室", "职员", "职场竞争"),
            "宫廷": ("皇宫", "宫廷人物", "权谋争斗"),
            "古代": ("古代场景", "古人", "古风古韵"),
            "穿越": ("穿越场景", "穿越者", "时空交错"),
            "仙侠": ("修仙界", "修仙者", "仙侠奇幻"),
            "武侠": ("江湖", "侠客", "江湖恩怨"),
            "魔法": ("魔法世界", "魔法师", "魔法奇幻"),
            "学院": ("学院场景", "学生", "校园成长"),
            "娱乐圈": ("娱乐圈", "明星艺人", "星光璀璨"),
            "电竞": ("电竞圈", "电竞选手", "热血竞技"),
            "游戏": ("游戏世界", "玩家", "虚拟冒险"),
            "悬疑": ("悬疑场景", "侦探", "神秘紧张"),
            "推理": ("推理场景", "侦探", "烧脑推理"),
            "科幻": ("科幻世界", "科学家", "未来科技"),
            "末世": ("末世", "幸存者", "生存挑战"),
            "无限流": ("副本世界", "玩家", "冒险通关"),
            "快穿": ("多个世界", "快穿者", "世界跳跃"),
            "系统": ("系统空间", "系统拥有者", "任务攻略"),
            "重生": ("重生后", "重生者", "复仇逆袭"),
            "复仇": ("复仇场景", "复仇者", "恩怨情仇"),
            "爽文": ("逆袭场景", "逆袭者", "逆袭打脸"),
            "虐文": ("虐心场景", "受害者", "情感纠葛"),
            "欢喜冤家": ("冤家场景", "冤家", "欢喜冤家"),
            "青梅竹马": ("成长场景", "青梅竹马", "两小无猜"),
            "暗恋": ("暗恋场景", "暗恋者", "单相思/双向暗恋"),
            "暗恋成真": ("双向奔赴场景", "恋人", "甜蜜恋爱"),
            "双向": ("双向奔赴场景", "恋人", "甜蜜恋爱"),
            "契约": ("契约场景", "契约关系", "契约关系")
        ]

        // 分析每个标签
        for tag in tags {
            let lowerTag = tag.lowercased()

            // 检查是否匹配任何关键词
            var matched = false
            for (keyword, info) in tagKeywords {
                if lowerTag.contains(keyword.lowercased()) {
                    sceneType = info.scene
                    characterType = info.character
                    storyTone = info.tone
                    matched = true
                    break
                }
            }

            // 如果没有匹配到关键词，使用标签名称本身作为提示
            if !matched {
                // 将标签名称作为场景提示
                sceneSuggestions.append("根据标签「\(tag)」设定相关场景")
                characterSuggestions.append("根据标签「\(tag)」设定相关人物身份")
                chapterTitleExamples.append("第一章 \(tag)相关")
                systemPromptExamples.append("与「\(tag)」相关的任务或事件")
                storyDirections.append("围绕「\(tag)」展开剧情")
            }
        }

        // 根据分析的标签类型生成具体建议
        if sceneSuggestions.isEmpty {
            // 基于关键词类型生成建议
            sceneSuggestions = generateSceneSuggestions(for: sceneType)
            characterSuggestions = generateCharacterSuggestions(for: characterType)
            chapterTitleExamples = generateChapterTitleExamples(for: sceneType)
            systemPromptExamples = generateSystemPromptExamples(for: sceneType)
            storyDirections = generateStoryDirections(for: storyTone)
        }

        return TagAnalysisInfo(
            sceneType: sceneType,
            characterType: characterType,
            storyTone: storyTone,
            sceneSuggestions: sceneSuggestions.joined(separator: "\n"),
            characterSuggestions: characterSuggestions.joined(separator: "\n"),
            chapterTitleExamples: chapterTitleExamples.joined(separator: "\n"),
            systemPromptExamples: systemPromptExamples.joined(separator: "\n"),
            storyDirections: storyDirections.joined(separator: "\n")
        )
    }

    /// 生成场景建议
    private static func generateSceneSuggestions(for sceneType: String) -> [String] {
        switch sceneType {
        case "学校场景":
            return ["✅ 教室、图书馆、操场、食堂、宿舍、实验室、自习室", "❌ 办公室、会议室、公司大楼"]
        case "温馨场景":
            return ["✅ 咖啡馆、书店、公园、家、小镇街道", "❌ 冰冷的公司、残酷的战场"]
        case "公司场景", "豪华场景":
            return ["✅ 办公室、会议室、公司大楼、宴会厅、商务场所", "❌ 学校教室、图书馆"]
        case "皇宫", "古代场景":
            return ["✅ 皇宫、御花园、大殿、王府、古代街道", "❌ 现代建筑、办公室"]
        case "修仙界", "江湖":
            return ["✅ 宗门、山洞、江湖客栈、武林大会", "❌ 现代都市、学校"]
        case "魔法世界", "学院场景":
            return ["✅ 魔法学院、魔法塔、训练场、图书馆", "❌ 现代办公室"]
        default:
            return ["✅ 根据标签设定相关场景"]
        }
    }

    /// 生成人物建议
    private static func generateCharacterSuggestions(for characterType: String) -> [String] {
        switch characterType {
        case "学生":
            return ["✅ 大学生、高中生、学长/学妹、校草/校花、室友、社团成员", "❌ 总裁、秘书、职员"]
        case "恋人":
            return ["✅ 男朋友、女朋友、青梅竹马、学长学妹", "❌ 单身、无关人员"]
        case "豪门人物", "总裁/高管":
            return ["✅ 总裁、高管、富二代、豪门千金、秘书", "❌ 学生、普通职员"]
        case "宫廷人物", "古人":
            return ["✅ 皇上、贵妃、公主、侍卫、王爷", "❌ 现代人物"]
        case "修仙者", "侠客":
            return ["✅ 宗主、师尊、弟子、侠客", "❌ 现代人"]
        case "魔法师":
            return ["✅ 魔法师、教授、学生", "❌ 普通职员"]
        default:
            return ["✅ 根据标签设定相关人物"]
        }
    }

    /// 生成章节标题示例
    private static func generateChapterTitleExamples(for sceneType: String) -> [String] {
        switch sceneType {
        case "学校场景":
            return ["✅ \"第一章 初入校园\"", "✅ \"第二章 图书馆偶遇\"", "✅ \"第三章 考试风波\"", "❌ \"第一章 逆袭\"", "❌ \"第二章 会议\""]
        case "温馨场景":
            return ["✅ \"第一章 初次相遇\"", "✅ \"第二章 咖啡馆\"", "✅ \"第三章 温馨日常\""]
        case "公司场景", "豪华场景":
            return ["✅ \"第一章 入职\"", "✅ \"第二章 会议\"", "✅ \"第三章 商战\""]
        case "皇宫", "古代场景":
            return ["✅ \"第一章 初入宫廷\"", "✅ \"第二章 御花园\"", "✅ \"第三章 宫廷宴\""]
        case "修仙界", "江湖":
            return ["✅ \"第一章 拜师\"", "✅ \"第二章 修炼\"", "✅ \"第三章 比武\""]
        default:
            return ["✅ \"第一章 标签相关\"", "✅ \"第二章 标签展开\""]
        }
    }

    /// 生成系统提示示例
    private static func generateSystemPromptExamples(for sceneType: String) -> [String] {
        switch sceneType {
        case "学校场景":
            return ["✅ \"明天的高数考试，今晚必须复习\"", "✅ \"社团招新截止，今日需准备材料\""]
        case "温馨场景":
            return ["✅ \"明天的约会，需要准备好礼物\"", "✅ \"周末的旅行，今日需完成计划\""]
        case "公司场景", "豪华场景":
            return ["✅ \"明天的会议，今晚必须完成方案\"", "✅ \"老板要求的汇报，今日需准备\""]
        case "皇宫", "古代场景":
            return ["✅ \"明日的御花园诗会，今晚需练好诗作\"", "✅ \"皇上的选秀，今日需准备妆容\""]
        case "修仙界", "江湖":
            return ["✅ \"师父三日的考核，今日需精修心法\"", "✅ \"武林大会，今日需练好剑法\""]
        default:
            return ["✅ \"根据标签设定相关任务\""]
        }
    }

    /// 生成剧情方向
    private static func generateStoryDirections(for storyTone: String) -> [String] {
        switch storyTone {
        case "青春成长":
            return ["✅ 成长、学习、友情、初恋、校园生活"]
        case "甜蜜温暖":
            return ["✅ 甜蜜互动、温馨日常、恋爱、陪伴"]
        case "商战风云", "奢华富贵":
            return ["✅ 商战、逆袭、打脸、权力、财富"]
        case "权谋争斗", "古风古韵":
            return ["✅ 宫斗、权谋、地位、恩怨"]
        case "仙侠奇幻", "江湖恩怨":
            return ["✅ 修炼、突破、复仇、争霸"]
        case "魔法奇幻":
            return ["✅ 魔法、冒险、成长、拯救"]
        case "热血竞技":
            return ["✅ 比赛、训练、团队合作、胜利"]
        case "神秘紧张", "烧脑推理":
            return ["✅ 悬疑、推理、解谜、真相"]
        default:
            return ["✅ 根据标签设定剧情方向"]
        }
    }
}

/// 标签分析结果
struct TagAnalysisInfo {
    let sceneType: String
    let characterType: String
    let storyTone: String
    let sceneSuggestions: String
    let characterSuggestions: String
    let chapterTitleExamples: String
    let systemPromptExamples: String
    let storyDirections: String
}
