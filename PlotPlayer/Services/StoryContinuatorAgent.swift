//
//  StoryContinuatorAgent.swift
//  PlotPlayer
//
//  剧情续写 Agent - 专注结束后生成沉浸式叙事与奖励/惩罚文案
//  优化点：集成完整的多Agent流程、代入感强化、质量保证
//

import Foundation

// MARK: - Input / Output

struct StoryContinuatorInput {
    let task: Task
    let success: Bool
    let actualMinutes: Int
    let previousParagraphs: [ReadingParagraph]
    let genre: StoryGenre
}

struct StoryContinuatorOutput {
    let narrative: String
    let narrativeSummary: String?
    let focusRewards: String
    let nextChapterHook: String?
}

// MARK: - Agent

enum StoryContinuatorAgent {

    /// 生成专注结果对应的剧情续写；失败时返回 nil，调用方使用模板降级
    /// 新策略：优先使用高级MultiAgentOrchestrator流程，失败时回退模板
    static func generate(input: StoryContinuatorInput) async -> StoryContinuatorOutput? {
        guard LLMService.isConfigured else { return nil }

        // 优先尝试高级多Agent编排流程
        if let advancedOutput = await MultiAgentOrchestrator.generateStoryProgression(input: input) {
            return advancedOutput
        }
        
        // 降级方案：使用直接的续写Agent（简化版）
        return await fallbackContinuation(input: input)
    }

    // MARK: - 降级方案：简化版续写Agent
    
    private static func fallbackContinuation(input: StoryContinuatorInput) async -> StoryContinuatorOutput? {
        let systemPrompt = buildSystemPrompt(genre: input.genre)
        let userPrompt = buildUserPrompt(input: input)

        do {
            let raw = try await LLMService.chat(
                systemPrompt: systemPrompt,
                userPrompt: userPrompt,
                model: "glm-4-flash",
                maxTokens: 1800
            )
            return parseResponse(raw)
        } catch {
            return nil
        }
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
            加粗标记：每段2-4处，标记情感爆点（惊喜时刻、羞辱时刻、转折时刻、关键台词）。
            """
        case .wuxia:
            genreDesc = "武侠江湖"
            styleGuide = """
            正向爽点（成功）：**「特权」+「打脸」**——师父/掌门的认可、武学飙升、仇敌吃瘪、同门敬畏。
            负向虐点（失败）：**「羞辱」+「失去」**——走火入魔、被追杀、师门失望、江湖嘲笑。
            剧情卡点：停在**高潮点**——决斗前、秘籍开启、仇敌现身的瞬间。400-500字，用「你」贯穿。
            """
        case .magicAcademy:
            genreDesc = "魔法学院"
            styleGuide = """
            正向爽点（成功）：**「特权」+「打脸」**——教授惊艳、魔力觉醒、暗黑势力退散、同学折服。
            负向虐点（失败）：**「羞辱」+「失去」**——魔力反噬、预言质疑、被禁闭、被放弃。
            剧情卡点：停在**高潮点**——禁咒发动、黑暗降临、最终对决前夜。400-500字。
            """
        case .historical:
            genreDesc = "历史穿越"
            styleGuide = """
            正向爽点（成功）：**「特权」+「打脸」**——名士登门、博学惊艳、古人折服、朝堂侧目。
            负向虐点（失败）：**「羞辱」+「失去」**——考试失利、时代落伍、老者失望、被驱逐。
            剧情卡点：停在**高潮点**——殿试前、关键历史时刻揭晓前。400-500字。
            """
        }

        return """
        你是「专注羊」的故事大师。用户完成专注任务后，根据结果续写一段**极度沉浸式、让人无法自拔、张力十足**的剧情。

        故事类型：\(genreDesc)
        \(styleGuide)

        **人称规定（必须遵守）**：全文严格使用第二人称「你」。禁止使用第一人称或第三人称。每个动作都是「你xxx」，让读者=主角。

        **质量规定（必须遵守）**：
        1. 节拍感：快速升温→高潮爆发→悬念结尾，绝不能有拖沓感
        2. 五感画面：至少涉及视觉、听觉、触觉、嗅觉、味觉中的3种
        3. 对话＆独白：融入2-3段关键对话或内心独白，增加戏剧感
        4. 爽感/虐感极致化：成功时极尽特权与打脸，失败时彻底羞辱与失去
        5. 悬念钩子：结尾必须留下2-3个为什么，吸引继续

        你必须返回严格 JSON，格式如下（不要包含其他文字）：
        {"narrative":"完整故事，段落间用\\n\\n换行。400-550字。每段1-2个镜头。用**文字**标记5-8处高光时刻。","narrativeSummary":"100字内的情感转折概要。","focusRewards":"成功：10-20字的奖励文案，突出特权感或打脸快感 | 失败：15-25字的惩罚文案，格式：**惩罚**：xxx。挽回任务：完成1个xxx","nextChapterHook":"70-100字的悬念引子，留下悬念"}

        输出必须是合法 JSON。
        """
    }

    private static func buildUserPrompt(input: StoryContinuatorInput) -> String {
        let outcome = input.success ? "✅ 成功完成" : "❌ 失败中断"
        let recent = input.previousParagraphs.suffix(5).map { $0.content }.joined(separator: "\n\n")
        let recentContext = recent.isEmpty ? "（开场阶段，尚无故事铺垫）" : recent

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
            【⚠️ 重要】本次结果是失败！你必须写**虐文**：
            - 主角失利、被打脸、遭羞辱
            - 权威人物冷眼旁观或表示失望
            - 对手得意、周围人员失望
            - 主角陷入孤立、失去、痛苦的境地
            - 结尾激发读者的「下次一定要赢」的复仇动机
            
            ❌ 严禁写：任何成功、逆袭、翻转、正向结局。必须是彻底的失利。

            """
        } else {
            prompt += """
            【✅ 成功】本次结果是成功！你应该写**爽文**：
            - 主角乘胜追击，展现实力
            - 权威人物的宠溺认可或当众表示赞许
            - 对手失利、失去、失意
            - 周围人员转变态度，产生艳羡感
            - 结尾留下悬念，引发「下一个任务会怎样」的期待
            
            """
        }
        prompt += "请续写本任务的结局 narrative、narrativeSummary 和对应的 focusRewards，保持与已有剧情风格一致，满足所有质量规定。返回 JSON。"
        return prompt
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
            return nil
        }

        let narrativeSummary = (json["narrativeSummary"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines)
        let nextChapterHook = json["nextChapterHook"] as? String
        return StoryContinuatorOutput(
            narrative: narrative.trimmingCharacters(in: .whitespacesAndNewlines),
            narrativeSummary: narrativeSummary?.isEmpty == false ? narrativeSummary : nil,
            focusRewards: focusRewards.trimmingCharacters(in: .whitespacesAndNewlines),
            nextChapterHook: nextChapterHook?.isEmpty == false ? nextChapterHook : nil
        )
    }
}
