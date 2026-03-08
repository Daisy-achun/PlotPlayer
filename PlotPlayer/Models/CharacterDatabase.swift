//
//  CharacterDatabase.swift
//  PlotPlayer
//
//  故事人物数据库 - 为每种故事类型提供丰富的人物关系、人设和背景
//

import Foundation

/// 人物关系类型
enum CharacterRelationType: String, Codable {
    case loveInterest = "love_interest"      // 恋爱对象
    case rival = "rival"                      // 对手/敌人
    case mentor = "mentor"                    // 导师/权威
    case friend = "friend"                    // 朋友/盟友
    case family = "family"                    // 家人
    case subordinate = "subordinate"          // 下属
    case neutral = "neutral"                  // 中立角色
}

/// 故事人物
struct StoryCharacter: Codable {
    let id: String
    let name: String
    let age: Int?
    let appearance: String        // 外貌描写
    let personality: [String]     // 性格特点
    let background: String        // 背景故事
    let relationType: CharacterRelationType
    let relationToProtagonist: String  // 与主角的关系描述
    let keyTraits: [String]       // 关键特质（用于加粗）
    let secret: String?           // 隐藏的秘密/伏笔
}

/// 人物关系图
struct CharacterRelationshipGraph {
    let genre: StoryGenre
    let mainCharacters: [StoryCharacter]
    let relationshipWeb: [String: [String]]  // characterId -> related character IDs

    func getCharacter(byId id: String) -> StoryCharacter? {
        mainCharacters.first { $0.id == id }
    }

    func getCharactersByRelation(_ type: CharacterRelationType) -> [StoryCharacter] {
        mainCharacters.filter { $0.relationType == type }
    }
}

/// 人物数据库
enum CharacterDatabase {

    static func getRelationshipGraph(for genre: StoryGenre) -> CharacterRelationshipGraph {
        switch genre {
        case .urbanRomance:
            return urbanRomanceCharacters()
        case .wuxia:
            return wuxiaCharacters()
        case .magicAcademy:
            return magicAcademyCharacters()
        case .historical:
            return historicalCharacters()
        }
    }

    /// 都市爱情人物关系图
    private static func urbanRomanceCharacters() -> CharacterRelationshipGraph {
        let characters = [
            StoryCharacter(
                id: "male_lead",
                name: "顾寒沉",
                age: 28,
                appearance: "身高187cm，五官如雕刻般冷峻，深邃的眼眸如同寒潭，鼻梁高挺，薄唇紧抿。常穿定制西装，举手投足间散发上位者气场",
                personality: ["霸道", "高冷", "控制欲强", "护短", "深情"],
                background: "顾氏集团掌权人，商业帝国继承人。母亲早逝，父亲严厉教育，造就冷漠性格。实则是为了保护内心柔软的一面",
                relationType: .loveInterest,
                relationToProtagonist: "从最初的雇主-员工关系，逐渐发展为势均力敌的对手，最终成为互相救赎的恋人",
                keyTraits: ["**顾寒沉**", "**霸总**", "**冷漠**", "**护短**", "**深情**"],
                secret: "小时候曾被主角帮助过，一直默默关注主角的成长"
            ),
            StoryCharacter(
                id: "female_rival",
                name: "林绿茶",
                age: 26,
                appearance: "精致妆容，名牌加身，看似温柔实则心机深沉。眼神中藏着算计，笑容背后是利刃",
                personality: ["心机", "善妒", "伪装高手", "控制欲强", "手段高明"],
                background: "富商之女，从小接受精英教育，擅长利用人心。将主角视为最大的威胁，誓要除掉而后快",
                relationType: .rival,
                relationToProtagonist: "表面姐妹情深，实则暗中使绊。是主角职场和情场的主要对手",
                keyTraits: ["**林绿茶**", "**心机**", "**伪装**", "**算计**", "**威胁**"],
                secret: "顾寒沉的未婚妻（家族联姻），但顾寒沉对她毫无感情"
            ),
            StoryCharacter(
                id: "mentor_figure",
                name: "苏清婉",
                age: 35,
                appearance: "知性优雅，保养得宜。眼神温和却充满力量，言谈举止间透着职场女强人的魄力",
                personality: ["智慧", "公正", "导师型", "毒舌", "护犊子"],
                background: "从底层打拼到高管位置，经历过职场的风风雨雨。看中主角的潜力，决定成为她的引路人",
                relationType: .mentor,
                relationToProtagonist: "职场导师，关键时刻给予指导和保护。是主角在顾氏集团的靠山",
                keyTraits: ["**苏清婉**", "**导师**", "**智慧**", "**公正**", "**护短**"],
                secret: "曾经和顾寒沉的父亲有过一段感情，是顾寒沉母亲的闺蜜"
            ),
            StoryCharacter(
                id: "best_friend",
                name: "小沫",
                age: 24,
                appearance: "扎着高马尾，眼睛明亮有神，笑容灿烂。虽然穿着普通，但气质阳光",
                personality: ["阳光", "直爽", "忠诚", "八卦", "关键时刻靠得住"],
                background: "大学同学，从普通家庭出来打拼。在顾氏集团做行政，是主角最好的倾诉对象",
                relationType: .friend,
                relationToProtagonist: "闺蜜兼战友，为主角提供情报支持，是主角在职场中少有的真心朋友",
                keyTraits: ["**小沫**", "**闺蜜**", "**忠诚**", "**阳光**", "**情报**"],
                secret: "暗恋林绿茶的哥哥，为主角提供过关键情报"
            ),
            StoryCharacter(
                id: "family_pressure",
                name: "主角母亲",
                age: 52,
                appearance: "保养得宜的中年女性，眼角有细纹但依然美丽。眼神中总是带着担忧和期盼",
                personality: ["传统", "望女成凤", "爱女心切", "易被煽动", "本性善良"],
                background: "普通家庭主妇，把所有希望寄托在女儿身上。容易被林绿茶利用，给主角制造压力",
                relationType: .family,
                relationToProtagonist: "爱与压力并存，是主角坚持的动力，也是软肋所在",
                keyTraits: ["**母亲**", "**压力**", "**期盼**", "**爱**", "**软肋**"],
                secret: "年轻时也有过梦想，为了家庭放弃了事业"
            )
        ]

        let relationships: [String: [String]] = [
            "male_lead": ["female_rival", "mentor_figure", "family_pressure"],
            "female_rival": ["male_lead", "best_friend"],
            "mentor_figure": ["male_lead", "family_pressure"],
            "best_friend": ["female_rival"],
            "family_pressure": ["male_lead", "female_rival"]
        ]

        return CharacterRelationshipGraph(
            genre: .urbanRomance,
            mainCharacters: characters,
            relationshipWeb: relationships
        )
    }

    /// 武侠江湖人物关系图
    private static func wuxiaCharacters() -> CharacterRelationshipGraph {
        let characters = [
            StoryCharacter(
                id: "master",
                name: "玄机老人",
                age: 75,
                appearance: "白发苍苍，仙风道骨，眼神如鹰隼锐利。一袭青衫，手持竹杖，看似虚弱实则内功深不可测",
                personality: ["严厉", "慈爱", "武学痴", "护短", "深藏不露"],
                background: "曾是武林第一人，因江湖恩怨隐退。收主角为徒，将自己一身武学倾囊相授",
                relationType: .mentor,
                relationToProtagonist: "师父如父，是主角武学和人生的引路人。也是主角最坚实的后盾",
                keyTraits: ["**师父**", "**玄机老人**", "**严厉**", "**慈爱**", "**护短**"],
                secret: "曾与主角家族有旧，主角父母之死与他有关"
            ),
            StoryCharacter(
                id: "rival",
                name: "冷无痕",
                age: 25,
                appearance: "剑眉星目，面容英俊却透着冷冽。身形修长，剑不离身，整个人像一把出鞘的利刃",
                personality: ["冷酷", "孤傲", "武学天才", "执着", "内心孤独"],
                background: "魔教教主之子，从小被当作复仇工具培养。与主角亦敌亦友，是宿命般的对手",
                relationType: .rival,
                relationToProtagonist: "宿敌，从最初的生死对立到后来的惺惺相惜，是主角武路上的最大试金石",
                keyTraits: ["**冷无痕**", "**宿敌**", "**天才**", "**冷酷**", "**孤独**"],
                secret: "内心渴望被理解，主角是他唯一认可的对手和朋友"
            ),
            StoryCharacter(
                id: "love_interest",
                name: "苏清月",
                age: 22,
                appearance: "清丽脱俗，如出水芙蓉。白衣胜雪，气质出尘，仿佛不食人间烟火",
                personality: ["温柔", "聪慧", "医术高超", "外柔内刚", "重情重义"],
                background: "医仙传人，从小在药王谷长大。救过主角一命，与主角情愫暗生",
                relationType: .loveInterest,
                relationToProtagonist: "红颜知己，是主角在江湖中的一抹温柔。也是主角受伤时的疗伤者",
                keyTraits: ["**苏清月**", "**红颜**", "**温柔**", "**医术**", "**情愫**"],
                secret: "身世与魔教有关，是连接主角和冷无痕的关键"
            ),
            StoryCharacter(
                id: "senior_brother",
                name: "杨剑",
                age: 28,
                appearance: "身材魁梧，面容憨厚。剑眉入鬓，一身正气，是典型的大侠形象",
                personality: ["正直", "忠诚", "憨厚", "武力高强", "保护欲强"],
                background: "大师兄，从小在门派长大。把主角当亲弟弟照顾，是主角最信任的人之一",
                relationType: .friend,
                relationToProtagonist: "师兄如兄，是主角在门派中最重要的依靠",
                keyTraits: ["**大师兄**", "**杨剑**", "**忠诚**", "**正直**", "**依靠**"],
                secret: "暗恋苏清月，但因为主角选择了成全"
            ),
            StoryCharacter(
                id: "sect_leader",
                name: "掌门师兄",
                age: 45,
                appearance: "道骨仙风，表面正气凛然。眼神深不可测，笑容背后藏着算计",
                personality: ["表面正派", "城府深", "野心大", "善于伪装", "心狠手辣"],
                background: "现任掌门，为了保住掌门位置不择手段。视主角为威胁，暗中使绊",
                relationType: .rival,
                relationToProtagonist: "表面上的师伯，实际上是暗中使绊的敌人",
                keyTraits: ["**掌门**", "**师伯**", "**伪善**", "**野心**", "**威胁**"],
                secret: "当年勾结外人害死主角父母，是主角复仇的最终目标"
            )
        ]

        let relationships: [String: [String]] = [
            "master": ["sect_leader", "rival"],
            "rival": ["love_interest", "sect_leader"],
            "love_interest": ["rival", "senior_brother"],
            "senior_brother": ["love_interest", "sect_leader"],
            "sect_leader": ["master", "rival"]
        ]

        return CharacterRelationshipGraph(
            genre: .wuxia,
            mainCharacters: characters,
            relationshipWeb: relationships
        )
    }

    /// 魔法学院人物关系图
    private static func magicAcademyCharacters() -> CharacterRelationshipGraph {
        let characters = [
            StoryCharacter(
                id: "professor",
                name: "维克多教授",
                age: 50,
                appearance: "高大的身材，灰白的头发，深邃的眼睛仿佛能看穿一切。身穿教授长袍，手持魔杖，威严而不失温和",
                personality: ["严厉", "公正", "博学", "护短", "深藏不露"],
                background: "魔法学院最年轻的教授，精通黑魔法防护术。看中主角的潜力，决定亲自指导",
                relationType: .mentor,
                relationToProtagonist: "导师，是主角魔法路上的引路人。关键时刻会挺身而出保护主角",
                keyTraits: ["**维克多教授**", "**导师**", "**严厉**", "**博学**", "**护短**"],
                secret: "曾经预言过主角的诞生，知道主角身世的秘密"
            ),
            StoryCharacter(
                id: "headmaster",
                name: "艾琳娜院长",
                age: 65,
                appearance: "银发如雪，面容慈祥却威严。眼神如星空般深邃，举手投足间散发着强大的魔法波动",
                personality: ["智慧", "威严", "公正", "神秘", "大局为重"],
                background: "魔法学院院长，活了数百年的传奇法师。知道学院和主角身世的真相",
                relationType: .mentor,
                relationToProtagonist: "最高权威，是主角在学院的最大靠山。但有时为了大局会做出艰难的决定",
                keyTraits: ["**艾琳娜院长**", "**权威**", "**智慧**", "**神秘**", "**靠山**"],
                secret: "与主角家族有旧，是主角父母的老师"
            ),
            StoryCharacter(
                id: "rival",
                name: "德拉克",
                age: 17,
                appearance: "金发碧眼，相貌英俊但眼神傲慢。身穿精致的法师袍，总是昂着头，一副目中无人的样子",
                personality: ["傲慢", "嫉妒", "天赋高", "心胸狭窄", "不择手段"],
                background: "魔法世家继承人，从小被捧在掌心长大。视主角为眼中钉，处处针对",
                relationType: .rival,
                relationToProtagonist: "学院对手，从开始的势同水火到后来的互相理解（虽然嘴上不承认）",
                keyTraits: ["**德拉克**", "**对手**", "**傲慢**", "**嫉妒**", "**针对**"],
                secret: "内心渴望被认可，主角是他唯一承认的天赋相当的对手"
            ),
            StoryCharacter(
                id: "best_friend",
                name: "赫敏",
                age: 17,
                appearance: "棕色卷发，聪明的大眼睛，戴着圆框眼镜。总是抱着厚厚的魔法书，学霸气质十足",
                personality: ["聪明", "好学", "忠诚", "有点较真", "关键时刻靠谱"],
                background: "麻瓜出身法师，靠努力成为年级第一。主角最好的朋友和学习搭档",
                relationType: .friend,
                relationToProtagonist: "闺蜜兼学习伙伴，为主角提供魔法知识支持和情感支持",
                keyTraits: ["**赫敏**", "**闺蜜**", "**学霸**", "**忠诚**", "**支持**"],
                secret: "暗中喜欢主角的好友，但为了友谊选择了不说"
            ),
            StoryCharacter(
                id: "love_interest",
                name: "金妮",
                age: 16,
                appearance: "火红的长发，明亮的棕色眼睛，笑容灿烂。身材娇小但充满活力，像一团火焰",
                personality: ["活泼", "勇敢", "天赋高", "直率", "重情重义"],
                background: "魔法家族的小女儿，从小听着英雄故事长大。对主角一见钟情，但不敢表白",
                relationType: .loveInterest,
                relationToProtagonist: "默默关注的主角迷妹，逐渐发展成为互相支持的伙伴和恋人",
                keyTraits: ["**金妮**", "**红发**", "**活泼**", "**勇敢**", "**情愫**"],
                secret: "从小就能看到主角的未来，知道主角会面临巨大的考验"
            ),
            StoryCharacter(
                id: "dark_force",
                name: "伏尔登",
                age: nil,
                appearance: "黑袍遮面，只能看到苍白的下巴和猩红的眼睛。全身散发着黑暗魔法的恐怖气息",
                personality: ["邪恶", "强大", "阴谋家", "复仇心切", "不择手段"],
                background: "曾经的黑魔法师，被学院封印百年后重新苏醒。目标是征服魔法世界和复仇",
                relationType: .rival,
                relationToProtagonist: "最终敌人，是主角必须面对的黑暗力量",
                keyTraits: ["**伏尔登**", "**黑暗**", "**敌人**", "**封印**", "**复仇**"],
                secret: "与主角家族有血缘关系，是主角祖父的兄弟"
            )
        ]

        let relationships: [String: [String]] = [
            "professor": ["headmaster", "rival"],
            "headmaster": ["professor", "dark_force"],
            "rival": ["love_interest", "dark_force"],
            "best_friend": ["love_interest"],
            "love_interest": ["rival", "best_friend"],
            "dark_force": ["headmaster", "professor"]
        ]

        return CharacterRelationshipGraph(
            genre: .magicAcademy,
            mainCharacters: characters,
            relationshipWeb: relationships
        )
    }

    /// 历史穿越人物关系图
    private static func historicalCharacters() -> CharacterRelationshipGraph {
        let characters = [
            StoryCharacter(
                id: "mentor",
                name: "王安石",
                age: 48,
                appearance: "面容清癯，胡须花白，眼神深邃如星空。身着官服，威严中透着书卷气",
                personality: ["改革家", "执着", "有远见", "固执", "忧国忧民"],
                background: "北宋名臣，变法改革家。看中主角的见识，决定将其收入门下",
                relationType: .mentor,
                relationToProtagonist: "恩师，是主角在朝中的最大靠山。也是变法事业的精神领袖",
                keyTraits: ["**王安石**", "**恩师**", "**改革家**", "**执着**", "**靠山**"],
                secret: "知道主角来自未来，但选择相信主角会帮助这个时代"
            ),
            StoryCharacter(
                id: "emperor",
                name: "宋神宗",
                age: 30,
                appearance: "年轻英俊，龙袍加身，眼神中既有帝王的威严，又有着对国家未来的忧虑",
                personality: ["英明", "果断", "有抱负", "优柔寡断", "多疑"],
                background: "年轻的皇帝，渴望通过改革强国。既重用改革派，又担心权力被削弱",
                relationType: .mentor,
                relationToProtagonist: "天子，是主角最大的机会，也是最大的风险",
                keyTraits: ["**皇帝**", "**天子**", "**英明**", "**多疑**", "**风险**"],
                secret: "暗中知道主角的来历，在利用主角的同时也在防备主角"
            ),
            StoryCharacter(
                id: "rival",
                name: "司马光",
                age: 45,
                appearance: "身材矮胖，面容和善，眼神温润如玉。给人一种忠厚长者的感觉",
                personality: ["保守", "稳重", "博学", "固执", "君子作风"],
                background: "保守派领袖，认为变法会乱天下。与王安石政见不合，处处作对",
                relationType: .rival,
                relationToProtagonist: "政敌，虽然是君子之争，但在政治立场上水火不容",
                keyTraits: ["**司马光**", "**政敌**", "**保守**", "**君子**", "**对立**"],
                secret: "私下认同主角的部分观点，但为了政治立场不得不反对"
            ),
            StoryCharacter(
                id: "love_interest",
                name: "苏小小",
                age: 20,
                appearance: "眉目如画，肌肤胜雪。一袭素衣却难掩绝世容颜，举手投足间透着古典美人的风韵",
                personality: ["聪慧", "温婉", "才女", "有主见", "外柔内刚"],
                background: "京城名妓，实则是落难贵女。琴棋书画样样精通，对主角一见倾心",
                relationType: .loveInterest,
                relationToProtagonist: "红颜知己，是主角在古代的情感寄托。也是主角了解这个时代的窗口",
                keyTraits: ["**苏小小**", "**红颜**", "**才女**", "**温婉**", "**情愫**"],
                secret: "真实身份是前朝公主，掌握着一个惊天秘密"
            ),
            StoryCharacter(
                id: "friend",
                name: "苏轼",
                age: 35,
                appearance: "身材魁梧，胡须浓密，笑容爽朗。一袭青衫，透着文人的风流倜傥",
                personality: ["豪放", "幽默", "才子", "酒鬼", "重情重义"],
                background: "文坛大家，性格豪爽不拘小节。与主角一见如故，成为酒友和文友",
                relationType: .friend,
                relationToProtagonist: "文友酒友，是主角在官场之外的精神寄托",
                keyTraits: ["**苏轼**", "**文友**", "**豪放**", "**幽默**", "**知己**"],
                secret: "暗中知道主角的来历，选择保守秘密并帮助主角"
            ),
            StoryCharacter(
                id: "family",
                name: "主角养父",
                age: 55,
                appearance: "面容沧桑，眼神慈爱。身穿布衣，是典型的老实农夫形象",
                personality: ["淳朴", "善良", "爱女心切", "胆小", "传统"],
                background: "在河边捡到还是婴儿的主角，含辛茹苦将主角养大",
                relationType: .family,
                relationToProtagonist: "养父如亲父，是主角在这个时代唯一的亲情牵挂",
                keyTraits: ["**养父**", "**亲情**", "**牵挂**", "**善良**", "**软肋**"],
                secret: "其实知道主角不凡，但一直不敢说"
            )
        ]

        let relationships: [String: [String]] = [
            "mentor": ["emperor", "rival"],
            "emperor": ["mentor", "rival"],
            "rival": ["emperor", "mentor"],
            "love_interest": ["friend", "family"],
            "friend": ["love_interest", "family"],
            "family": ["love_interest", "friend"]
        ]

        return CharacterRelationshipGraph(
            genre: .historical,
            mainCharacters: characters,
            relationshipWeb: relationships
        )
    }
}

/// 生成人物关系描述（用于prompt）
extension CharacterRelationshipGraph {
    func generateCharacterPrompt() -> String {
        var prompt = """
        【世界人物关系图 - 必须严格遵守】

        本故事有一个完整的人物关系网，每个角色都有丰富的背景、人设和与其他角色的关系。续写时必须严格遵守这些设定：

        """

        for character in mainCharacters {
            prompt += """
        【\(character.name)】
        - 身份：\(character.relationToProtagonist)
        - 外貌：\(character.appearance)
        - 性格：\(character.personality.joined(separator: "、"))
        - 背景：\(character.background)
        - 关键特质（必须加粗）：\(character.keyTraits.joined(separator: "、"))
        \(character.secret.map { "- 秘密：\($0)（可用于剧情转折和伏笔）" } ?? "")
        - 与其他角色的关系：
        """
            if let relatedIds = relationshipWeb[character.id] {
                for relatedId in relatedIds {
                    if let relatedChar = getCharacter(byId: relatedId) {
                        prompt += "\n  · 与\(relatedChar.name)：\(getRelationshipDescription(from: character, to: relatedChar))"
                    }
                }
            }
            prompt += "\n\n"
        }

        prompt += """
        【人物互动要求】
        - 每次续写必须涉及至少2-3个人物
        - 人物互动必须符合其性格和关系设定
        - 充分利用人物的秘密进行剧情转折
        - 人物对话要符合其性格特点（如霸总冷峻、师父严厉、闺蜜直爽等）
        - 人物外貌描写要细腻，让读者脑海中形成清晰画面
        - 人物关系要随剧情发展而变化（敌友转换、情感升温/降温等）

        【加粗标记人物】
        涉及人物时，必须使用**加粗**标记：
        - 人物姓名：\(mainCharacters.map { "**\($0.name)**" }.joined(separator: "、"))
        - 人物特质：\(mainCharacters.flatMap { $0.keyTraits }.joined(separator: "、"))
        """

        return prompt
    }

    private func getRelationshipDescription(from char1: StoryCharacter, to char2: StoryCharacter) -> String {
        // 根据两个角色的关系类型生成描述
        switch (char1.relationType, char2.relationType) {
        case (.loveInterest, .loveInterest):
            return "暧昧对象，互相吸引但未表白"
        case (.rival, .rival):
            return "宿敌，水火不容但惺惺相惜"
        case (.mentor, _):
            return "导师-学生，严厉但关心"
        case (_, .mentor):
            return "尊敬的导师"
        case (.friend, .friend):
            return "好友，互相信任"
        case (.family, _):
            return "至亲，血浓于水"
        case (_, .family):
            return "家人，深爱的亲人"
        default:
            return "相识，关系复杂"
        }
    }
}
