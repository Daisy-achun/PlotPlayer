//
//  WebNovelMethodology.swift
//  PlotPlayer
//
//  爆款网文撰写方法论 - 核心引擎
//  基于《三生三世十里桃花》《斗罗大陆》等顶级网文的成功经验
//

import Foundation

// MARK: - 黄金核心系统

/// 故事的黄金核心 - 一句话梗概 + 核心看点
struct GoldenCore {
    let oneSentenceHook: String      // 一句话梗概
    let coreAppeal: String            // 核心看点/金手指
    let targetAudience: String        // 目标读者群
    let emotionalCore: String         // 情感核心（如"打脸"、"逆袭"、"甜宠"）

    /// 生成黄金核心prompt
    func generatePrompt() -> String {
        return """
        【黄金核心 - 必须遵守】

        一句话梗概（故事的核心卖点）：
        \(oneSentenceHook)

        核心看点/金手指（独特之处）：
        \(coreAppeal)

        情感核心（读者要get到的情绪）：
        \(emotionalCore)

        要求：
        - 每次续写必须紧扣这个黄金核心，不能偏离主线
        - 所有情节都要服务于这个核心卖点
        - 让读者时刻感受到"这个故事很特别"
        """
    }
}

/// 四大故事类型的黄金核心模板
enum GoldenCoreTemplate {
    static func urbanRomanceCore() -> GoldenCore {
        GoldenCore(
            oneSentenceHook: "职场社畜穿成豪门受气小透明，她靠现代职场兵法在霸总圈层逆袭上位，最终成为商业帝国掌权人。",
            coreAppeal: "现代职场思维 + 豪门宅斗 + 打脸爽文 + 女性觉醒",
            targetAudience: "20-35岁都市女性，渴望职场逆袭和情感征服",
            emotionalCore: "打脸爽感 + 权力征服 + 情感拉扯 + 逆袭翻身"
        )
    }

    static func wuxiaCore() -> GoldenCore {
        GoldenCore(
            oneSentenceHook: "废柴弟子意外获得上古剑修传承，在修仙界从底层爬到巅峰，揭开灭门真相并成为一代剑仙。",
            coreAppeal: "废柴逆袭 + 神秘传承 + 复仇主线 + 修仙升级",
            targetAudience: "15-30岁男性，渴望逆袭和力量成长",
            emotionalCore: "逆袭爽感 + 实力碾压 + 复仇痛快 + 探秘解谜"
        )
    }

    static func magicAcademyCore() -> GoldenCore {
        GoldenCore(
            oneSentenceHook: "麻瓜出身的女孩在魔法学院觉醒预言之力，在黑魔法复苏的危机中拯救魔法世界，揭开自己身世的惊天秘密。",
            coreAppeal: "学院日常 + 预言设定 + 黑暗复苏 + 身世之谜",
            targetAudience: "12-25岁青少年，喜欢魔法世界和成长故事",
            emotionalCore: "成长爽感 + 友情羁绊 + 探索解谜 + 救世英雄"
        )
    }

    static func historicalCore() -> GoldenCore {
        GoldenCore(
            oneSentenceHook: "现代历史系教授穿越到北宋变法时期，协助王安石推行新法，在朝堂斗争中改变历史走向，成为一代名相。",
            coreAppeal: "历史穿越 + 变法改革 + 朝堂斗争 + 改变历史",
            targetAudience: "25-40岁历史爱好者，喜欢权谋和改变历史",
            emotionalCore: "智斗爽感 + 影响历史 + 家国情怀 + 成就感"
        )
    }
}

// MARK: - 钩子艺术系统

/// 钩子艺术 - 黄金三章
struct HookArt {
    let chapterOpeningHook: String     // 开篇钩子
    let middleConflict: String         // 中段冲突
    let endingSuspense: String         // 结尾悬念

    /// 生成钩子艺术prompt
    func generatePrompt() -> String {
        return """
        【钩子艺术 - 黄金三章标准】

        第一章开篇钩子（必须在前300字抛出）：
        \(chapterOpeningHook)

        第二章冲突展示（第一个小冲突/金手指应用）：
        \(middleConflict)

        第三章悬念设置（短期目标+小悬念）：
        \(endingSuspense)

        要求：
        - 开篇300字内必须抛出核心事件（穿越/重生/危机）
        - 快速建立主角人设和生存困境，拒绝大段背景描写
        - 每章结尾必须留钩子，勾着读者点"下一页"
        - 短期目标要具体（如"三天内赚到第一桶金"）
        """
    }
}

/// 四大故事类型的钩子模板
enum HookTemplate {
    static func urbanRomanceHook() -> HookArt {
        HookArt(
            chapterOpeningHook: "穿越成豪门不受宠的小透明，开局就是婚礼当天被新郎放鸽子，全场嘲笑中她站起来说：'这场婚，我退！'",
            middleConflict: "第一次面对绿茶姐姐的陷害，她没有忍气吞声，而是用现代职场兵法当众反击，让所有人刮目相看。",
            endingSuspense: "就在她以为自己掌握主动时，霸总前夫突然出现说：'你身上的味道，很熟悉。'她震惊——他认出她了？"
        )
    }

    static func wuxiaHook() -> HookArt {
        HookArt(
            chapterOpeningHook: "废柴弟子在宗门考核中再次倒数第一，正要被逐出山门时，一把断剑突然认主，冲天而起的光芒惊动掌门。",
            middleConflict: "第一次使用断剑的力量，他在切磋中一招击败平日欺辱他的师兄，所有人都在问：'他是怎么办到的？'",
            endingSuspense: "就在他沉浸在力量提升的喜悦中时，一个神秘黑衣人出现说：'那把剑，我找了五十年。'——这把剑到底是什么来历？"
        )
    }

    static func magicAcademyHook() -> HookArt {
        HookArt(
            chapterOpeningHook: "麻瓜出身的新生在分院仪式上，帽子刚碰到她的头就尖叫起来，全场震惊——帽子从未有过这种反应！",
            middleConflict: "第一堂魔咒课，她念咒语时意外触发了古老的预言，整个教室被金光笼罩，教授脸色大变。",
            endingSuspense: "就在她还搞不清状况时，校长找到她说：'你的到来，被预言了五百年。'——她到底肩负什么使命？"
        )
    }

    static func historicalHook() -> HookArt {
        HookArt(
            chapterOpeningHook: "历史系教授在博物馆讲解变法时，突然被文物吸入，睁开眼发现自己跪在朝堂上，满朝文武都在等他表态——他成了王安石！",
            middleConflict: "第一次面对保守派的质问，他用现代经济学理论当堂反驳，让所有人都震惊于他的超前思维。",
            endingSuspense: "就在他以为可以大展拳脚时，皇帝深夜召见说：朕知道你不是真正的王安石——身份暴露了？"
        )
    }
}

// MARK: - 爽点节奏系统

/// 爽点节奏管理
struct SatisfactionRhythm {
    let smallSatisfaction: String       // 小爽点（每章）
    let mediumSatisfaction: String      // 中爽点（5-10章）
    let largeClimax: String             // 大高潮（30-50章）

    /// 生成爽点节奏prompt
    func generatePrompt() -> String {
        return """
        【爽点节奏学 - 让读者上瘾的配方】

        小爽点（每章至少一个）：
        \(smallSatisfaction)

        中爽点（每5-10章一个）：
        \(mediumSatisfaction)

        大高潮（每30-50章一个）：
        \(largeClimax)

        节奏规律：
        铺垫（受挫/期待）→ 爆发（打脸/成功）→ 奖励（收获/升级）→ 新目标，循环往复

        要求：
        - 每次专注续写必须包含至少一个小爽点
        - 爽点要有层次感，从打脸小配角到打脸大反派
        - 奖励要具体：获得新技能、提升地位、获得重要信息等
        - 爽点之后立即设置新的期待，保持读者上瘾
        """
    }
}

/// 四大故事类型的爽点模板
enum SatisfactionTemplate {
    static func urbanRomanceSatisfaction() -> SatisfactionRhythm {
        SatisfactionRhythm(
            smallSatisfaction: "打脸小配角（茶水间同事、前台小妹）、获得小奖励（得到关键信息、小胜一局）",
            mediumSatisfaction: "完成阶段目标（赢得一个项目、获得晋升、在聚会上出风头）",
            largeClimax: "剧情重大转折（身份揭露、商业帝国到手、霸总跪求复合）"
        )
    }

    static func wuxiaSatisfaction() -> SatisfactionRhythm {
        SatisfactionRhythm(
            smallSatisfaction: "击败欺凌者、学会新招式、获得修炼资源",
            mediumSatisfaction: "赢得比武大会、突破境界、获得重要法宝",
            largeClimax: "身世揭露、复仇成功、成为一代宗师"
        )
    }

    static func magicAcademySatisfaction() -> SatisfactionRhythm {
        SatisfactionRhythm(
            smallSatisfaction: "学会新咒语、赢得课堂竞赛、获得学院积分",
            mediumSatisfaction: "通过重要考试、获得稀有魔法、解开一个谜题",
            largeClimax: "预言实现、击败黑暗势力、拯救魔法世界"
        )
    }

    static func historicalSatisfaction() -> SatisfactionRhythm {
        SatisfactionRhythm(
            smallSatisfaction: "在辩论中获胜、获得皇帝赏识、推行一项小改革",
            mediumSatisfaction: "完成重要任务、获得升迁、影响一项政策",
            largeClimax: "改变历史走向、完成变法、成为一代名相"
        )
    }
}

// MARK: - 期待感管理系统

/// 期待感管理 - 网文的生命线
struct AnticipationManager {
    let currentHook: String              // 当前钩子
    let nextTeaser: String               // 下章预告
    let longTermMystery: String          // 长期伏笔

    /// 生成期待感prompt
    func generatePrompt() -> String {
        return """
        【期待感管理 - 网文的生命线】

        当前章节钩子（必须抓住读者）：
        \(currentHook)

        下章预告（制造悬念）：
        \(nextTeaser)

        长期伏笔（贯穿全文）：
        \(longTermMystery)

        要求：
        - 每章结尾必须留下小钩子，让读者想看下一章
        - 设置多个层次的期待：短期（下章）、中期（近期目标）、长期（终极目标）
        - 利用人物秘密埋下伏笔，适时揭晓
        - 控制信息披露节奏，不要一次性把底牌打光
        - 保持"欲知后事如何，请听下回分解"的效果
        """
    }
}

// MARK: - 代入感塑造系统

/// 代入感塑造
struct ImmersionBuilder {
    let protagonistProfile: String       // 主角画像
    let emotionalResonance: String       // 情感共鸣点
    let readerPsychology: String         // 读者心理

    /// 生成代入感prompt
    func generatePrompt() -> String {
        return """
        【代入感塑造 - 让读者成为主角】

        主角画像（目标清晰、行动力强、有成长弧光）：
        \(protagonistProfile)

        情感共鸣点（让读者与主角同频共振）：
        \(emotionalResonance)

        读者心理分析（为什么要代入这个主角）：
        \(readerPsychology)

        要求：
        - 主角目标要清晰，让读者知道他想要什么
        - 主角要行动力强，不要优柔寡断
        - 主角可以有缺点，但大方向要让读者支持
        - 准确传递情绪：愤怒、委屈、扬眉吐气
        - 让读者觉得"如果是我，也会这样做"
        - 第二人称"你"贯穿全文，强化代入感
        """
    }
}

// MARK: - 避坑指南

/// 避坑指南 - 常见毒点检查
struct PitfallAvoidance {
    let openingTaboos: [String]         // 开头禁忌
    let protagonistTaboos: [String]      // 主角禁忌
    let plotTaboos: [String]            // 剧情禁忌
    let pacingTaboos: [String]          // 节奏禁忌

    /// 生成避坑prompt
    func generatePrompt() -> String {
        return """
        【避坑指南 - 绝对不能犯的错误】

        开头禁忌（绝对不要做）：
        \(openingTaboos.enumerated().map { "\($0.offset + 1)). \($0.element)" }.joined(separator: "\n"))

        主角禁忌（读者会弃书的特征）：
        \(protagonistTaboos.enumerated().map { "\($0.offset + 1)). \($0.element)" }.joined(separator: "\n"))

        剧情禁忌（逻辑硬伤、降智）：
        \(plotTaboos.enumerated().map { "\($0.offset + 1)). \($0.element)" }.joined(separator: "\n"))

        节奏禁忌（拖沓、水字数）：
        \(pacingTaboos.enumerated().map { "\($0.offset + 1)). \($0.element)" }.joined(separator: "\n"))

        ⚠️ 触犯任何一条都会导致读者弃书，必须严格遵守！
        """
    }
}

/// 四大故事类型的避坑模板
enum PitfallTemplate {
    static func commonTaboos() -> PitfallAvoidance {
        PitfallAvoidance(
            openingTaboos: [
                "❌ 大段世界观介绍（开头300字内不要出现）",
                "❌ 大段人物外貌描写（除非与核心剧情相关）",
                "❌ 无意义的对话（你好、吃饭了吗这种）",
                "❌ 慢节奏铺垫（开篇就要有冲突）",
                "❌ 没有钩子（读者为什么要看下一章？）"
            ],
            protagonistTaboos: [
                "❌ 优柔寡断（做决定要果断）",
                "❌ 双标严苛（对人对己标准要一致）",
                "❌ 过分圣母（可以善良但不能圣母）",
                "❌ 滥杀无辜（可以狠但不能变态）",
                "❌ 没有成长（主角要有变化和进步）"
            ],
            plotTaboos: [
                "❌ 长期压抑无爽点（压抑3章内必须释放）",
                "❌ 逻辑硬伤（时间线、人物行为要合理）",
                "❌ 配角强行降智（对手也要有智商）",
                "❌ 突然机械降神（解决方式要有铺垫）",
                "❌ 为虐而虐（虐要有意义）"
            ],
            pacingTaboos: [
                "❌ 在无关紧要的场景拖沓",
                "❌ 大段解释设定（融入剧情中）",
                "❌ 重复相似情节（每次要有新意）",
                "❌ 没有推进剧情（每章都要有进展）",
                "❌ 忘记主线（不要跑题太远）"
            ]
        )
    }
}

// MARK: - 质量评分系统

/// 爆款网文质量评分（基于方法论）
struct WebNovelQualityScore {
    let hookScore: Int              // 钩子得分（0-100）
    let satisfactionScore: Int      // 爽点得分（0-100）
    let immersionScore: Int         // 代入感得分（0-100）
    let anticipationScore: Int      // 期待感得分（0-100）
    let pacingScore: Int            // 节奏得分（0-100）

    var totalScore: Int {
        (hookScore + satisfactionScore + immersionScore + anticipationScore + pacingScore) / 5
    }

    var rating: String {
        switch totalScore {
        case 90...100: return "S级 - 必火爆款"
        case 80..<90: return "A级 - 潜力爆款"
        case 70..<80: return "B级 - 优秀作品"
        case 60..<70: return "C级 - 及格作品"
        default: return "D级 - 需要改进"
        }
    }

    /// 生成评分报告
    func generateReport() -> String {
        return """
        【爆款网文质量评分】

        钩子艺术：\(hookScore)/100 \(hookScore >= 80 ? "✅" : "❌")
        爽点节奏：\(satisfactionScore)/100 \(satisfactionScore >= 80 ? "✅" : "❌")
        代入感塑造：\(immersionScore)/100 \(immersionScore >= 80 ? "✅" : "❌")
        期待感管理：\(anticipationScore)/100 \(anticipationScore >= 80 ? "✅" : "❌")
        节奏控制：\(pacingScore)/100 \(pacingScore >= 80 ? "✅" : "❌")

        总评：\(totalScore)/100 - \(rating)

        \(totalScore >= 70 ? "✅ 达到爆款标准！" : "❌ 需要改进以下方面")
        """
    }
}

// MARK: - 完整方法论整合

/// 爆款网文方法论完整引擎
struct WebNovelMethodologyEngine {
    let goldenCore: GoldenCore
    let hookArt: HookArt
    let satisfactionRhythm: SatisfactionRhythm
    let anticipationManager: AnticipationManager
    let immersionBuilder: ImmersionBuilder
    let pitfallAvoidance: PitfallAvoidance

    /// 根据故事类型生成完整方法论
    static func forGenre(_ genre: StoryGenre) -> WebNovelMethodologyEngine {
        switch genre {
        case .urbanRomance:
            return WebNovelMethodologyEngine(
                goldenCore: GoldenCoreTemplate.urbanRomanceCore(),
                hookArt: HookTemplate.urbanRomanceHook(),
                satisfactionRhythm: SatisfactionTemplate.urbanRomanceSatisfaction(),
                anticipationManager: AnticipationManager(
                    currentHook: "霸总突然说我们重新开始，女主该接受还是拒绝？",
                    nextTeaser: "绿茶姐姐发现了女主的真实身份，威胁要揭穿她...",
                    longTermMystery: "女主的真实身份到底是什么？她为什么穿越到这个身体？"
                ),
                immersionBuilder: ImmersionBuilder(
                    protagonistProfile: "现代职场女性，聪明能干，从底层爬到总监位置。穿成受气小透明后，她决定不再忍受，用现代兵法在豪门圈层逆袭。",
                    emotionalResonance: "被轻视的愤怒、打脸的爽感、从弱到强的成长、掌控自己命运的快感",
                    readerPsychology: "读者代入女主，体验职场逆袭和征服霸总的爽感，满足对权力和爱情的渴望"
                ),
                pitfallAvoidance: PitfallTemplate.commonTaboos()
            )

        case .wuxia:
            return WebNovelMethodologyEngine(
                goldenCore: GoldenCoreTemplate.wuxiaCore(),
                hookArt: HookTemplate.wuxiaHook(),
                satisfactionRhythm: SatisfactionTemplate.wuxiaSatisfaction(),
                anticipationManager: AnticipationManager(
                    currentHook: "断剑突然震动，传递来神秘信息——它要带他去一个地方",
                    nextTeaser: "仇敌的追杀已经展开，而他发现仇敌背后有更大的势力...",
                    longTermMystery: "灭门惨案的真相到底是什么？断剑的前主人是谁？"
                ),
                immersionBuilder: ImmersionBuilder(
                    protagonistProfile: "废柴弟子，永不放弃的意志，意外获得神秘传承。从被所有人看不起到成为人人敬仰的剑仙。",
                    emotionalResonance: "被轻视的不甘、逆袭的爽感、实力提升的快感、复仇的痛快",
                    readerPsychology: "读者代入主角，体验从废柴到强者的逆袭之路，满足对力量和认可的渴望"
                ),
                pitfallAvoidance: PitfallTemplate.commonTaboos()
            )

        case .magicAcademy:
            return WebNovelMethodologyEngine(
                goldenCore: GoldenCoreTemplate.magicAcademyCore(),
                hookArt: HookTemplate.magicAcademyHook(),
                satisfactionRhythm: SatisfactionTemplate.magicAcademySatisfaction(),
                anticipationManager: AnticipationManager(
                    currentHook: "预言中的一句话浮现：'当月光变红之时，黑暗将降临...'而今晚就是满月",
                    nextTeaser: "一个黑影在学院中出现，它似乎在寻找什么...而所有线索都指向主角",
                    longTermMystery: "主角的身世之谜是什么？预言中的黑暗势力到底是什么？"
                ),
                immersionBuilder: ImmersionBuilder(
                    protagonistProfile: "麻瓜出身的新生，意外觉醒预言之力。在魔法学院中，她从被嘲笑的对象成为拯救世界的英雄。",
                    emotionalResonance: "被质疑的不甘、发现能力的惊喜、成长的自豪、守护朋友的勇气",
                    readerPsychology: "读者代入主角，体验从普通到非凡的成长之路，满足对魔法和英雄主义的渴望"
                ),
                pitfallAvoidance: PitfallTemplate.commonTaboos()
            )

        case .historical:
            return WebNovelMethodologyEngine(
                goldenCore: GoldenCoreTemplate.historicalCore(),
                hookArt: HookTemplate.historicalHook(),
                satisfactionRhythm: SatisfactionTemplate.historicalSatisfaction(),
                anticipationManager: AnticipationManager(
                    currentHook: "皇帝深夜密召：'朕知道你不是真正的王安石，但朕需要你的帮助...'",
                    nextTeaser: "保守派发现了主角的异常，开始秘密调查...而主角的前世记忆开始恢复",
                    longTermMystery: "主角为什么会穿越？改变历史会有什么后果？他能回到现代吗？"
                ),
                immersionBuilder: ImmersionBuilder(
                    protagonistProfile: "现代历史系教授，精通北宋历史。穿越成王安石后，他用现代知识推进变法，在朝堂斗争中步步为营。",
                    emotionalResonance: "改变历史的兴奋、在权谋中获胜的爽感、影响历史的成就感、思乡的惆怅",
                    readerPsychology: "读者代入主角，体验改变历史的快感和古代政治的博弈，满足对权力和影响力的渴望"
                ),
                pitfallAvoidance: PitfallTemplate.commonTaboos()
            )
        }
    }

    /// 生成完整的方法论prompt
    func generateFullPrompt() -> String {
        return """
        ═══════════════════════════════════════════════════════════════
        爆款网文撰写方法论 - 核心引擎
        参考：《三生三世十里桃花》《斗罗大陆》《庆余年》等顶级作品
        ═══════════════════════════════════════════════════════════════

        \(goldenCore.generatePrompt())

        \(hookArt.generatePrompt())

        \(satisfactionRhythm.generatePrompt())

        \(anticipationManager.generatePrompt())

        \(immersionBuilder.generatePrompt())

        \(pitfallAvoidance.generatePrompt())

        ═══════════════════════════════════════════════════════════════
        总结：写出爆款的核心要诀
        ═══════════════════════════════════════════════════════════════

        1. 开篇300字必须抛出核心事件（穿越/重生/危机）
        2. 每章至少一个爽点，从打脸小配角到打脸大反派
        3. 每章结尾留钩子，让读者想看下一章
        4. 主角目标清晰、行动力强、有成长弧光
        5. 控制信息披露节奏，不要一次性把底牌打光
        6. 利用人物秘密埋下伏笔，适时揭晓
        7. 情绪要到位：愤怒、委屈、扬眉吐气、爽快感
        8. 节奏要紧凑：铺垫→爆发→奖励→新目标，循环往复

        记住：读者的时间是宝贵的，必须在开头就抓住他们！
        ═══════════════════════════════════════════════════════════════
        """
    }
}

// MARK: - 示例场景生成器

/// 爆款场景示例
struct WebNovelSceneExamples {
    /// 生成打脸场景示例
    static func faceSlapScene(genre: StoryGenre) -> String {
        switch genre {
        case .urbanRomance:
            return """
            【打脸场景示例 - 都市爱情】

            背景：茶水间，林绿茶在散播主角谣言

            "听说她连基本的Excel都不会用，真是不知道怎么进公司的。"林绿茶的声音不大，但刚好让周围的同事都听到。

            你刚走进来，听到这话没有生气，反而笑了。"林小姐说得对，我是不会用Excel。"

            她眼中闪过得意。

            "不过，"你话锋一转，"我用Excel做的那个市场分析报告，顾总昨天在高管会议上夸了整整十分钟。对了，林小姐你的报告，顾总看了吗？"

            周围瞬间安静。

            林绿茶的脸色瞬间变得难看。

            就在这时，**顾寒沉**走了进来，目光扫过众人，最后落在你身上。"那个报告做得不错，今晚来我办公室，我们详细聊聊。"

            转身时，你看到林绿茶握着咖啡杯的手在发抖。

            ——打脸三要素：对方挑衅 → 主角冷静反击 → 权威人物站台
            """

        case .wuxia:
            return """
            【打脸场景示例 - 武侠江湖】

            背景：演武场，主角再次被嘲笑

            "这不是我们的废柴师弟吗？今天又要第几个倒数？"师兄的嘲笑声引来一片哄笑。

            你没有说话，只是缓缓拔出背后的断剑。

            "怎么？不服气？来啊，让师兄教教你什么叫差距！"

            你看着他的剑刺过来，脑海中闪过断剑传来的心法。身体本能地动了。

            叮！

            师兄的剑飞了出去。

            全场死寂。

            "这...这怎么可能？"他瞪大眼睛，不敢相信。

            你收剑入鞘，转身就走，留下一个背影。

            掌门在高台上看着这一切，眼中闪过震惊。

            ——打脸三要素：对方挑衅 → 主角展现实力 → 权威人物注意
            """

        case .magicAcademy:
            return """
            【打脸场景示例 - 魔法学院】

            背景：魔咒课，德拉克在嘲笑主角

            "看来我们的麻瓜新生连最简单的'荧光闪烁'都不会。"德拉克的嘲弄引来斯莱特林们的笑声。

            赫敏想要为你说话，你摇了摇头。

            你举起魔杖，念出咒语时，整个教室突然被金光笼罩。

            "那不是'荧光闪烁'！"维克多教授站起来，眼中满是震惊，"这是...这是传说中的预言之光！"

            全场哗然。

            德拉克的笑容僵在脸上。

            艾琳娜院长的声音在所有人脑海中响起："所有教授立即到校长办公室！"

            下课时，你发现所有人都用不一样的眼光看着你。

            ——打脸三要素：对方挑衅 → 主角展现特殊能力 → 震动整个学院
            """

        case .historical:
            return """
            【打脸场景示例 - 历史穿越】

            背景：朝堂辩论，保守派质疑主角

            "王相公此言差矣！祖宗之法不可变，这是千古铁律！"司马光的声音铿锵有力，引来满朝附和。

            你站起来，平静地说："司马大人说得对，祖宗之法确实不可变。"

            司马光眼中闪过得意。

            "但是，"你话锋一转，"祖宗之法中，有一条——'苟利国家生死以，岂因祸福避趋之'。若国家有难而不变法，岂不是违背了祖宗真正的用意？"

            全场寂静。

            司马光脸色铁青："你这是曲解圣意！"

            "那请司马大人解释，何为真正的圣意？"你反问。

            龙椅上，**宋神宗**的眼中闪过赞赏。

            散朝后，皇帝身边的太监找到你："陛下召见。"

            ——打脸三要素：对方引用权威 → 主角重新诠释 → 皇帝表态支持
            """
        }
    }

    /// 生成悬念场景示例
    static func suspenseScene(genre: StoryGenre) -> String {
        switch genre {
        case .urbanRomance:
            return """
            【悬念场景示例 - 都市爱情】

            你以为一切都结束了，以为你已经掌控了局面。

            直到那天晚上，你加班到很晚，准备离开时，发现**顾寒沉**还在办公室。

            "等一下。"他叫住你。

            你回头："顾总还有什么事？"

            他走到你面前，距离近到你能感受到他的呼吸。"我突然想起...我们在哪里见过吗？"

            你心脏漏跳一拍。

            "顾总真会开玩笑。"你强作镇定。

            "是吗？"他的眼神深邃如潭，"那为什么每次看到你，我都有种...熟悉的感觉？"

            就在这时，他的手机响了。

            接完电话，他脸色变得难看："**林绿茶**说，她发现了关于你的...有趣的事情。"

            他看向你："你有什么要解释的吗？"

            你的手在背后紧紧握成拳头。

            ——悬念三要素：看似平静 → 突然转折 → 新的危机
            """

        case .wuxia:
            return """
            【悬念场景示例 - 武侠江湖】

            断剑带你来到一个神秘的山洞。

            山洞深处，你看到一个白发老人坐在那里。

            "你终于来了。"老人说，"我等这把剑...等了五十年。"

            "你是谁？"你警惕地问。

            "我是这把剑的上一任主人。"老人缓缓站起来，"也是...杀害你全家的凶手之一。"

            你握剑的手猛地收紧。

            "你想报仇？"老人笑了，"现在的你，还不够格。不过..."

            他一挥手，整个山洞亮了起来。

            你震惊地发现，山洞的墙上画满了剑招，而最后一幅...

            "那是你父亲生前留下的。"老人说，"他说，如果他死了，能找到这里的人，就有资格继承他的衣钵。"

            "为什么要告诉我这些？"

            "因为，"老人的眼神变得复杂，"有人要对你不利...而那个人，连我都对付不了。"

            "是谁？"

            "你的..."老人的话还没说完，一支毒镖突然飞来！

            ——悬念三要素：真相浮现 → 更大秘密 → 突发危机
            """

        case .magicAcademy:
            return """
            【悬念场景示例 - 魔法学院】

            预言课教室，**艾琳娜院长**亲自来上课。

            "今天我要讲一个关于'黑暗归来'的古老预言。"她的声音严肃，"五百年前，一个强大的黑巫师差点毁灭了魔法世界。在被封印前，他留下预言：'当月光变红之时，我将通过一个拥有预言之力的女孩重生...'"

            全班都在看你。

            "院长，您是在说..."**德拉克**站起来。

            "没错。"院长点头，"而那个女孩，就在我们中间。"

            下课铃响时，院长把你叫住："今晚满月，你要小心。"

            "为什么？"

            她的眼神很复杂："因为...月光变红时，黑暗会通过预言之力找到你。"

            晚上，你在宿舍等待，看着窗外的月亮慢慢变成红色。

            突然，你感觉到一股强大的黑暗力量在靠近...

            ——悬念三要素：预言揭示 → 直接威胁 → 危机降临
            """

        case .historical:
            return """
            【悬念场景示例 - 历史穿越】

            夜深了，你还在书房研究变法方案。

            突然，一个黑衣人出现："你的真实身份，我已经知道了。"

            你正要叫人，他摆摆手："别紧张，我不是来害你的。事实上...我是来帮你的。"

            "你是谁？"

            他摘下面罩，你震惊地发现...这张脸，和你在现代时长得一模一样！

            "这不可能..."

            "我来自五十年后的未来。"他说，"那时的历史被改变了...改变者，就是你。"

            "什么意思？"

            "你成功推进了变法，但...这导致了更严重的后果。所以我要回来...阻止你。"

            就在这时，门外传来脚步声——是**皇帝**！

            "快走！"黑衣人把你推出窗外，"记住，改变历史是要付出代价的！"

            你落在庭院中，回头时，房间已经空无一人。

            只有一张纸条："不是所有的改变都是好事。"

            ——悬念三要素：身份质疑 → 时间穿越悖论 → 道德困境
            """
        }
    }
}
