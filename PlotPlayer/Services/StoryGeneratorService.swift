//
//  StoryGeneratorService.swift
//  PlotPlayer
//
//  AI 故事系统 - 模板引擎（从 quest-life-schedule 迁移，无网络依赖，适合 App Store）
//

import Foundation

enum StoryGeneratorService {

    static let goalMilestones: [String: [String]] = [
        "default": ["入门准备", "基础认知", "核心技能", "进阶突破", "熟练运用", "融会贯通", "实战检验"],
        "python": ["Python 环境与基础语法", "变量与数据类型", "条件与循环", "函数定义", "列表与字典", "文件读写", "面向对象基础", "小型项目实战"],
        "编程": ["环境搭建", "基础语法", "逻辑结构", "函数模块", "数据结构", "项目入门"],
        "英语": ["字母与音标", "基础词汇", "简单句型", "听力入门", "阅读理解", "书面表达", "口语交流"],
        "雅思": ["词汇积累", "听力精听", "阅读长难句", "写作结构", "口语 Part1", "口语 Part2", "真题模考"],
        "考研": ["教材通读", "基础习题", "强化训练", "真题一刷", "错题攻克", "真题二刷", "冲刺模拟"],
        "健身": ["体能评估", "热身动作", "基础力量", "核心训练", "有氧配合", "拉伸恢复", "计划调整"],
        "摄影": ["器材认知", "曝光三要素", "构图法则", "光线运用", "后期基础", "主题拍摄"],
        "阅读": ["选书规划", "阅读环境", "阅读节奏", "笔记方法", "知识串联", "输出实践"],
        "设计": ["概念草图", "方案优化", "汇报演示", "细节打磨", "终审答辩"],
        "职场": ["基础技能", "核心项目", "汇报呈现", "人脉拓展", "晋升答辩"],
        "项目": ["需求理解", "方案初稿", "核心交付", "汇报演示", "项目收尾"],
    ]

    /// 章节格式：第一章 xxxx，四字名，符合故事类型
    static let chapterTitles: [StoryGenre: [String]] = [
        .urbanRomance: ["第一章 风暴前夕", "第二章 初露锋芒", "第三章 深入虎穴", "第四章 决战前夕", "第五章 终极对决"],
        .wuxia: ["第一章 初入江湖", "第二章 历练修行", "第三章 锋芒初现", "第四章 决战前夕", "第五章 一代宗师"],
        .magicAcademy: ["第一章 觉醒之时", "第二章 初识魔法", "第三章 进阶之路", "第四章 黑暗前夕", "第五章 终极对决"],
        .historical: ["第一章 穿越之初", "第二章 立足时代", "第三章 崭露头角", "第四章 关键抉择", "第五章 改写历史"],
    ]

    private static func numberForChapter(_ n: Int) -> String {
        let digits = ["零", "一", "二", "三", "四", "五", "六", "七", "八", "九", "十"]
        if n <= 10 { return digits[n] }
        if n < 20 { return "十" + digits[n - 10] }
        let tens = n / 10
        let ones = n % 10
        return digits[tens] + "十" + (ones > 0 ? digits[ones] : "")
    }

    private static func fourCharFallback(genre: StoryGenre, index: Int) -> String {
        let list: [String] = {
            switch genre {
            case .urbanRomance: return ["逆袭开端", "锋芒毕露", "步步为营", "绝地反击"]
            case .wuxia: return ["初入江湖", "修行历练", "锋芒初露", "一代宗师"]
            case .magicAcademy: return ["觉醒魔力", "魔法进阶", "黑暗降临", "终极对决"]
            case .historical: return ["穿越之始", "立足时代", "崭露头角", "改写历史"]
            }
        }()
        return list[min(index, list.count - 1)]
    }

    static func shortTitle(_ title: String, maxLen: Int = 5) -> String {
        if title.isEmpty || title.count <= maxLen { return title }
        return String(title.prefix(maxLen))
    }

    /// 体验人生：根据标签推导目标文案与故事类型
    static func goalAndGenreFromTags(_ tags: [String]) -> (goal: String, genre: StoryGenre) {
        let joined = tags.joined(separator: "、")
        let goal = "体验\(joined)"
        let genre = genreFromTags(tags)
        return (goal, genre)
    }

    /// 根据标签推导故事类型（目标拆解/体验人生通用，标签为空时默认都市爱情）
    static func genreFromTags(_ tags: [String]) -> StoryGenre {
        guard !tags.isEmpty else { return .urbanRomance }
        for t in tags {
            if t.contains("仙侠") || t.contains("修仙") || t.contains("武侠") || t.contains("江湖") { return .wuxia }
            if t.contains("魔法") || t.contains("末世") { return .magicAcademy }
            if t.contains("穿越") || t.contains("古风") || t.contains("历史") { return .historical }
            if t.contains("爱情") || t.contains("暖系") || t.contains("甜宠") || t.contains("霸总") ||
               t.contains("校园") || t.contains("娱乐圈") || t.contains("青梅") || t.contains("暗恋") ||
               t.contains("婚后") || t.contains("大女主") || t.contains("逆袭") { return .urbanRomance }
        }
        return .urbanRomance
    }

    static func detectGoalType(_ goal: String) -> [String] {
        let lower = goal.lowercased()
        if lower.contains("python") || lower.contains("编程") || lower.contains("代码") { return goalMilestones["python"] ?? goalMilestones["default"]! }
        if lower.contains("雅思") || lower.contains("ielts") { return goalMilestones["雅思"]! }
        if lower.contains("英语") { return goalMilestones["英语"]! }
        if lower.contains("考研") { return goalMilestones["考研"]! }
        if lower.contains("健身") || lower.contains("减脂") || lower.contains("运动") { return goalMilestones["健身"]! }
        if lower.contains("摄影") { return goalMilestones["摄影"]! }
        if lower.contains("读书") || lower.contains("阅读") { return goalMilestones["阅读"]! }
        if lower.contains("设计") || lower.contains("主设计") || lower.contains("设计师") { return goalMilestones["设计"]! }
        if lower.contains("职场") || lower.contains("升职") || lower.contains("加薪") { return goalMilestones["职场"]! }
        if lower.contains("项目") || lower.contains("竞标") { return goalMilestones["项目"]! }
        return goalMilestones["default"]!
    }

    /// 每章至少 3 次专注任务，按大目标拆分；失败需完成挽回任务
    /// - Parameter tags: 用户选择的故事标签，用于生成更贴合标签的剧情
    static func generateStory(goal: String, genre: StoryGenre, tags: [String] = []) -> GeneratedStory {
        let raw = Array(detectGoalType(goal).prefix(10))
        let titles = chapterTitles[genre] ?? ["第一章 序幕", "第二章 初章", "第三章 进阶", "第四章 高潮", "第五章 终章"]
        let tasksPerChapter = 3
        var milestones: [GeneratedMilestone] = []
        var globalIdx = 0
        for (chapterIdx, m) in raw.enumerated() {
            let chapterTitle = chapterIdx < titles.count ? titles[chapterIdx] : "第\(numberForChapter(chapterIdx + 1))章 \(fourCharFallback(genre: genre, index: chapterIdx))"
            for phase in 0..<tasksPerChapter {
                let subTitle = phase == 0 ? "\(m)·初段" : (phase == 1 ? "\(m)·中段" : "\(m)·末段")
                let variants = missionWrap(genre: genre, milestone: subTitle, index: globalIdx)
                let sysPrompt = systemPrompt(genre: genre, milestone: subTitle, index: globalIdx)
                milestones.append(GeneratedMilestone(
                    id: "m\(globalIdx + 1)",
                    order: globalIdx + 1,
                    title: subTitle,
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
                globalIdx += 1
            }
        }

        return GeneratedStory(
            title: templateTitle(genre: genre, goal: goal, tags: tags),
            synopsis: templateSynopsis(genre: genre, goal: goal, tags: tags),
            location: templateLocation(genre: genre, goal: goal, tags: tags),
            storyBackground: templateStoryBackground(genre: genre, goal: goal, tags: tags),
            protagonistIntro: templateProtagonistIntro(genre: genre, goal: goal, tags: tags),
            openingNarrative: templateOpening(genre: genre, goal: goal, tags: tags),
            climax: templateClimax(genre: genre, tags: tags),
            milestones: milestones
        )
    }

    /// 爽文风格标题，统一加书名号，一听就爽；根据标签微调
    static func templateTitle(genre: StoryGenre, goal: String, tags: [String] = []) -> String {
        let prefix = String(goal.prefix(6))
        switch genre {
        case .urbanRomance:
            if tags.contains(where: { $0.contains("校园") }) { return "《校园逆袭：\(prefix)学神之路》" }
            if tags.contains(where: { $0.contains("甜宠") || $0.contains("暖系") }) { return "《甜宠日常：\(prefix)心动时刻》" }
            if tags.contains(where: { $0.contains("娱乐圈") }) { return "《娱乐圈逆袭：\(prefix)顶流之路》" }
            if tags.contains(where: { $0.contains("暗恋") || $0.contains("青梅") }) { return "《暗恋成真：\(prefix)心动成双》" }
            return "《豪门逆袭：\(prefix)总裁夫人》"
        case .wuxia: return "《\(prefix)江湖录》"
        case .magicAcademy: return "《\(prefix)魔法之路》"
        case .historical: return "《时空逆袭：\(prefix)纪》"
        }
    }

    /// 第二人称：你的人生背景、你经历了什么、你干嘛干嘛；根据标签微调
    static func templateSynopsis(genre: StoryGenre, goal: String, tags: [String] = []) -> String {
        switch genre {
        case .urbanRomance:
            if tags.contains(where: { $0.contains("校园") }) { return "你是校园里最不起眼的学生。通过\(goal)逆袭翻盘，成为学神，让那些瞧不起你的人统统打脸。" }
            if tags.contains(where: { $0.contains("甜宠") || $0.contains("暖系") }) { return "你是平凡生活中的普通人。通过\(goal)一步步成长，收获甜宠日常与心动时刻。" }
            if tags.contains(where: { $0.contains("娱乐圈") }) { return "你是娱乐圈的小透明。通过\(goal)逆袭翻盘，成为顶流，让那些瞧不起你的人统统打脸。" }
            if tags.contains(where: { $0.contains("暗恋") || $0.contains("青梅") }) { return "你与青梅竹马相识多年，暗恋藏在心底。通过\(goal)一步步靠近，让暗恋成真、双向奔赴。" }
            return "你是集团最不起眼的实习生，被继妹压制三年。通过\(goal)逆袭翻盘，拿下霸总的心，让那些瞧不起你的人统统打脸。"
        case .wuxia: return "江湖乱世，你身负使命。通过\(goal)修炼武学心法，快意恩仇，终成一代宗师。"
        case .magicAcademy: return "魔法世界面临黑暗势力威胁。在学院通过\(goal)学习咒语与魔法，拯救世界于危难。"
        case .historical: return "穿越到关键历史节点。通过\(goal)了解时代、与古人交流，谨慎改变历史进程。"
        }
    }

    static func templateLocation(genre: StoryGenre, goal: String, tags: [String] = []) -> String {
        switch genre {
        case .urbanRomance:
            if tags.contains(where: { $0.contains("校园") }) { return "青城大学，教学楼与图书馆" }
            if tags.contains(where: { $0.contains("甜宠") || $0.contains("暖系") }) { return "温馨小城，咖啡馆与书店" }
            if tags.contains(where: { $0.contains("娱乐圈") }) { return "影视城，片场与经纪公司" }
            if tags.contains(where: { $0.contains("暗恋") || $0.contains("青梅") }) { return "老街巷弄，青梅竹马的小城" }
            return "江城，顾氏集团摩天大楼"
        case .wuxia: return "大明江湖，京城"
        case .magicAcademy: return "魔法纪元，银月学院"
        case .historical: return "公元前221年，咸阳"
        }
    }

    static func templateStoryBackground(genre: StoryGenre, goal: String, tags: [String] = []) -> String {
        switch genre {
        case .urbanRomance:
            if tags.contains(where: { $0.contains("校园") }) {
                return """
                **青城大学**的梧桐叶落了又长。
                校园里有三股势力：死学霸云集的**学霸社**、只看颜值与流量的**校园论坛吃瓜组**、以及暗中操控一切活动资源的**学生会**。

                你是其中最不起眼的一员，被宿舍群戏称为“透明人”。
                宿舍有只“**暖系小狗**”一样的室友每天给你打气，也有把你当对手的“学神对标对象”，还有一位只在关键时刻出手的**冷脸辅导员**。

                所有人都默认，你只会摆烂。
                直到你决定：用 \(goal) 这件事，撕开命运的一条缝。
                """
            }
            if tags.contains(where: { $0.contains("甜宠") || $0.contains("暖系") }) {
                return """
                **这座温馨小城**四季如春。
                你白天在互联网小厂搬砖，晚上在街角**咖啡馆**兼职画插画。
                楼上是你的出租屋，隔壁是爱管闲事的**暖心房东太太**，对面住着每天给你塞零食的**恋爱博主闺蜜**。

                城市里有三条主线：
                温柔却事业心爆棚的上司、从小一起长大的青梅竹马、以及你自己想成为的那个人。
                每一次为 \(goal) 投入的专注时间，都会在这三条线里掀起新的变化。
                """
            }
            if tags.contains(where: { $0.contains("娱乐圈") }) {
                return """
                **云海影视城**的灯光昼夜不息。
                顶流云集的**星耀经纪公司**、只要流量不要演技的**选秀节目组**、以及神秘的**匿名爆料号“吃瓜不吐籽”**，共同构成了这个浮华世界。

                你是十八线小透明，被经纪人当成可随时丢弃的备胎艺人。
                同公司有一位曾经照顾过你的过气前辈，也有一位处处针对你的当红女星。
                你只有一件武器：愿意为 \(goal) 投入的每一分钟。
                """
            }
            if tags.contains(where: { $0.contains("暗恋") || $0.contains("青梅") }) {
                return """
                **老街巷弄**，梧桐成荫。
                小城里有一家快要倒闭的旧书店、开在街角的手冲咖啡摊、以及年年都会办庙会的**城隍庙**。

                你与 **TA** 青梅竹马一起长大：
                有总帮你挡祸的竹马、永远站在 TA 那一边的损友、和只希望你“找个稳定工作”的父母。

                你喜欢的人已经成了别人眼中的“高岭之花”，只有你记得他（她）曾经摔跤时哭得像个小孩。
                每一次为 \(goal) 付出的努力，都是你向“并肩而立”迈出的一步。
                """
            }
            if tags.contains(where: { $0.contains("大女主") || $0.contains("逆袭") || $0.contains("霸总") || $0.contains("豪门") || $0.contains("先婚后爱") }) {
                return """
                雨点拍打着**集团摩天大楼**的落地窗，像是在预示着今晚的不平静。
                这座掌控全城经济命脉的商业帝国，由三个势力暗中角力：
                冷厉矜贵的**总裁本家**、步步为营的**继母与继妹阵营**、以及你背后那支被压制多年的**创业小团队**。

                你表面是最不起眼的实习生／挂名小职员，实际上握着整个项目的核心方案。
                你的婚姻、事业、人脉，都被卷入同一盘大棋。
                \(goal) 不只是自我提升，更是你翻盘、逆袭、重夺话语权的筹码。
                """
            }
            return """
            这座城市从不缺故事。
            写字楼里的加班族、深夜便利店的店员、开网约车的中年人，每个人都背着自己的难处。
            你只是其中最普通的一个，却在某一天，意识到不能再这样被生活推着走。

            你决定以 \(goal) 为起点，重写自己的人生剧本——
            而这座城市，将见证你的每一次逆袭与崩溃。
            """
        case .wuxia:
            return """
            **大明嘉靖年间**，江湖暗流涌动。
            朝廷与武林势力明争暗斗，名门正派“**天衡剑宗**”、江湖情报组织“**听潮阁**”、杀手楼“**血河堂**”、神秘王府“**镇北王府**”彼此牵制。

            多年前，一场围剿**魔门“幽罗殿”**的大战中，天下第一剑客失踪，传闻随之消失的，还有能贯通百家武学的**《万象心经》**残卷。

            你出身于被世人遗忘的**小门派“青霄观”**：
            有性子火爆却刀子嘴豆腐心的**大师姐**，有一心钻研毒与药的**小师妹**，还有每次见到你就想拔剑比试的**死对头——天衡剑宗少主**。

            表面上，你只是个扫院子、喂灵鹤的小杂役；只有观主与大师姐知道，你体内封印着当年大战遗留的**一缕剑意**。
            这段被尘封的秘密，注定会在你为\(goal)而修行的过程中，被一点点揭开。
            """
        case .magicAcademy:
            if tags.contains(where: { $0.contains("末世") || $0.contains("生存") }) {
                return """
                一场突如其来的**灵能风暴**之后，世界被划分成数座幸存者基地。
                最大的三座分别是：信奉秩序的**黎明基地**、崇尚武力的**铁城军府**、以及暗中进行人体实验的**极光研究所**。

                城外游荡着失控的“**空壳者**”，城内则充斥着黑市、走私、派系斗争。
                你原本只是黎明基地里的一名普通后勤，却在某次事故中觉醒了罕见的灵能。

                为了完成 \(goal)，你不得不在资源短缺、权力倾轧、生死博弈之间，一步步升级自己的能力，也重新定义“活下去”的意义。
                """
            }
            return """
            **银月学院**，魔法世界中最古老的学府。
            学院由四大学院构成：擅长元素战斗的**赤焰院**、主修治愈与防护的**星辉院**、研究禁制与结界的**幽纹院**、以及只招收问题学生的**影鸦院**。

            院长、教授、学生会、各大家族赞助人、以及传说中的“预言之子”，共同编织出这张庞大的权力之网。
            你只是新生之中的一个，却在入学测试中暴露出极其危险的魔力特征。
            为了达成 \(goal)，你必须在课程、试炼、副本世界与学院暗线之间周旋。
            """
        case .historical:
            return """
            你意外卷入一场**时空乱流**，醒来时已身处**古代**。
            朝堂有皇帝与权臣对峙，后宫有嫔妃与家族势力明争暗斗，江湖上也流传着关于“天降外客”的预言。

            你落在一个不起眼的小官／商户之家，被当成远方亲戚收留。
            看似安全的身份背后，却牵扯出一连串与**改科举制度、商路重开、边疆战事**有关的局。

            为了完成 \(goal)，你必须一边学习适应这个时代，一边在不惊动“历史线”的前提下，谨慎推动事情往对你有利的方向发展。
            """
        }
    }

    static func templateProtagonistIntro(genre: StoryGenre, goal: String, tags: [String] = []) -> String {
        switch genre {
        case .urbanRomance:
            if tags.contains(where: { $0.contains("校园") }) {
                return "没有人知道你为什么总是独来独往，**也没有人知道你口袋里装着的那张纸条上写的是什么**。他们只看到你坐在教室最后一排，**戴着耳机，安静得像个透明人**。但今天，你摘下了耳机。**是时候让他们看看真正的你是什么样子了**。"
            }
            if tags.contains(where: { $0.contains("甜宠") || $0.contains("暖系") }) {
                return "你总是习惯安静地待在角落里，**看着别人来来往往**。你有一个小小的本子，里面记录着每一个美好的瞬间。**今天，你决定翻开新的一页**。"
            }
            if tags.contains(where: { $0.contains("娱乐圈") }) {
                return "十八次试镜，十八次失败。**你已经数不清在深夜里哭过多少次了**。但你还在坚持，**因为你知道，有些事是值得的**。你的手机里存着一张照片，**照片里的人是你曾经的样子**，那个眼神里还带着光的你。今天，**你要找回那个自己**。"
            }
            if tags.contains(where: { $0.contains("暗恋") || $0.contains("青梅") }) {
                return "你们曾经是最好的朋友，**无话不谈，形影不离**。但不知道从什么时候开始，**你们之间的距离越来越远**。你还记得他小时候的样子，记得他第一次学骑自行车摔倒在路上的样子，记得他第一次考试不及格时哭泣的样子。**但现在的他，已经不记得这些了**。今天，**你要让他重新记起**。"
            }
            return "你总是最早到公司，最晚离开的那个人。**你的工位在角落里，和总裁办公室隔着整个楼层**。没有人知道你为什么这么努力，**也没有人知道你每天都在等什么**。但今天，**你决定不再等待**。"
        case .wuxia:
            return """
            你从小在**青霄观**长大。
            观主将你捡回来的那天，**你怀里紧抱着一截断剑**，浑身是血，却始终没有松手。

            大师姐总嫌你笨嘴笨舌，却会在你每次练剑摔倒后，嘴上嫌弃、手上却递来药酒；
            小师妹嘴上说“你要是死了我就少一个试毒的人”，每次你闭关，她都会悄悄把吃食放到你门口；
            而那个来自**天衡剑宗**、每次见面就说要和你比剑的死对头——
            他从来不承认你是朋友，却在你被人围攻时，**第一个杀出来挡在你前面**。

            你知道，自己并不只是个无名小卒。
            那截断剑、那缕潜藏在体内的剑意、还有与“幽罗殿”残党有关的噩梦，正一点点把你推向风暴中心。
            """
        case .magicAcademy:
            if tags.contains(where: { $0.contains("末世") || $0.contains("生存") }) {
                return """
                末世之后，你在**黎明基地**长大。
                别人都以为你只是个普通后勤，却不知道你在废墟里救下过一位昏迷的“实验体”，也不知道你手腕上那串不起眼的手链，其实是极光研究所的编号。

                你有三个对你人生影响巨大的人：
                说话毒舌却一直罩着你的**小队长**，总给你塞违规物资的**黑市商人少年**，以及你曾在暴风雪天救过一命、后来却成为上层指挥官的**冷面军官**。
                他们各自站在不同阵营，你夹在中间，只能用自己的成长做出选择。
                """
            }
            return """
            你穿着最普通的学院制服，坐在教室的最后一排。
            你的魔杖是二手的，课本是学长学姐送的，选课系统里你的名字总被排在最后。

            宿舍里有一个永远睡不醒但考试次次第一的天才室友、有一个疯狂开副本赚钱的游戏主播同学、还有一个疑似是贵族私生子的神秘舍友。
            你本该是这群人中最不起眼的那个，直到入学仪式上，**水晶球在你手中炸裂**。
            """
        case .historical:
            return """
            你穿着现代的衣服，站在古代的街道上。
            好在你掉落的位置是偏僻小镇，没有立刻被当成妖怪烧死。

            身上仅存的，是一块破碎的手表、一张模糊的合照，以及脑海里尚算完整的现代知识。
            收留你的这户人家有一位唠叨却心软的寡妇、一位志在科举却屡试不中的表哥、还有一个看似柔弱实则心思缜密的“青梅表妹”。

            他们每个人都在这个时代被逼着做出选择，而你的出现，让原本固定的命运线出现了偏差。
            """
        }
    }

    static func templateOpening(genre: StoryGenre, goal: String, tags: [String] = []) -> String {
        // 顶级网文开场技巧：对话/动作直接切入，制造悬念，避免介绍式写法
        // 学习三生三世十里桃花、斗罗大陆等顶级网文的开场方式
        switch genre {
        case .urbanRomance:
            if tags.contains(where: { $0.contains("校园") }) {
                return "“**学废物资**，帮我交一下作业。”一张试卷甩在你桌上，砸中你的笔盒。你抬头，看到几个熟悉的身影嬉笑着走开。教室里有人窃窃私语，有人直接笑了出来。你握紧了手中的笔，**指节因用力而发白**。这已经不是第一次了，但今天，**你决定不再沉默**。"
            }
            if tags.contains(where: { $0.contains("甜宠") || $0.contains("暖系") }) {
                return "咖啡馆的门铃响起，那个熟悉的身影推门而入。他点了一杯和你一样的咖啡，坐在离你不远的角落。阳光透过窗户洒在他身上，**你低头看着书页，上面的字却一个也没看进去**。他似乎感觉到了什么，转过头来——**你们就这样再次相遇了**。"
            }
            if tags.contains(where: { $0.contains("娱乐圈") }) {
                return "“**cut！**”导演的声音打破了片场的宁静。你站在原地，周围的工作人员开始收拾器材，没有人多看你一眼。“**连路都不会走，还想当演员？**”经纪人的声音在你身后响起，带着毫不掩饰的嘲讽。**你低头看着自己的鞋子，指节因用力捏着剧本而发白**。这是你第十八次试镜，也是第十八次失败。"
            }
            if tags.contains(where: { $0.contains("暗恋") || $0.contains("青梅") }) {
                return "“**借过一下**。”熟悉的声音在你身后响起。你侧身，让他通过。他没有认出你，或者说，**他从来没有真正看过你**。你们曾经一起长大，曾经无话不谈，但现在，**你是他记忆里的一个影子，而他是你整个青春的主角**。你站在原地，看着他的背影渐行渐远，**今天，你决定改变这一切**。"
            }
            // 默认场景：根据是否有校园标签来决定
            if tags.contains(where: { $0.contains("校园") || $0.contains("学校") }) {
                return "“**同学，你的书掉了**。”一个声音在你身后响起。你回过头，看到一个男生站在那里，手里拿着你的书。**阳光从他身后洒进来，给他的轮廓镀上了一层金边**。他微笑着说：**\"我叫林宇，大二计算机系的\"**。**你低下头，掩饰自己发烫的脸颊**。"
            }
            // 如果没有特殊标签，使用通用场景（不使用总裁等固定人物）
            return "“**你好，请问这里是...**”你推开门，看到里面的人都在忙碌。有人抬起头看了你一眼，**你的心跳漏了一拍**。你知道，**从今天开始，一切都会不同**。"
        case .wuxia:
            return """
            “**第三百八十七次——失败。**”
            大师姐的声音在演武场上空回荡，她一脚踢开被你劈成两半的木桩，掐着腰看向你。

            你收剑站好，胸口起伏，手臂因为长时间挥剑而微微发抖。
            观主坐在廊下煮茶，**听潮阁**派来的白衣信使靠在柱子上打盹，镇北王府的护卫悄悄打量着你，仿佛在评估什么。

            就在这时，山门外传来急促的钟声——
            **“幽罗殿余孽出现在临川城，疑似携带《万象心经》残页。”**

            大师姐收起玩笑的神情，丢给你一块刻着“青霄”二字的木令牌：
            “小师弟，下山历练的机会来了。这一次，不只是考你能不能坚持\(goal)，也是考你——在这乱世江湖里，到底想成为什么样的人。” 
            """
        case .magicAcademy:
            return "水晶球在你手中发出微弱的光，然后——**啪**的一声，裂开了。教室里一片死寂。教授推了推眼镜，**眼神中闪过一丝失望**。“**预言中的人……是你？**”周围的同学开始窃窃私语，有人直接笑出了声。**你站在原地，手心还残留着水晶球的碎片**。院长说过，被选中的人将拯救世界，但此刻，**你只想找个地洞钻进去**。"
        case .historical:
            return "你醒来的时候，发现自己躺在一张陌生的木床上。**房间里的一切都是古色古香的**——铜镜、木桌、青花瓷瓶。你坐起来，头痛欲裂。记忆中的最后一幕，是**那场车祸，刺耳的刹车声，挡风玻璃碎裂的瞬间**。但现在你还活着，**只是——你不在原来的时代了**。门外传来脚步声，**你迅速躺回床上，假装还在熟睡**。"
        }
    }

    /// 戏剧性过渡句：一行以内（约15字），用于开场卡
    static func templateClimax(genre: StoryGenre, tags: [String] = []) -> String {
        switch genre {
        case .urbanRomance:
            if tags.contains(where: { $0.contains("校园") }) { return "期末考，**逆袭**或深渊？" }
            if tags.contains(where: { $0.contains("甜宠") || $0.contains("暖系") }) { return "**心动**，正在发生..." }
            if tags.contains(where: { $0.contains("娱乐圈") }) { return "试镜日，**逆袭**或深渊？" }
            if tags.contains(where: { $0.contains("暗恋") || $0.contains("青梅") }) { return "**心意**，会被看见吗？" }
            return "今夜，**逆袭**或深渊？"
        case .wuxia: return "今夜，**月圆之夜，决斗之期**..."
        case .magicAcademy: return "**黑暗降临**，你准备好了吗？"
        case .historical: return "**历史的转折**，因你而变..."
        }
    }

    static func systemPrompt(genre: StoryGenre, milestone: String, index: Int, tags: [String] = []) -> String {
        // 检查是否有校园相关标签
        let hasSchoolTag = tags.contains { $0.contains("校园") || $0.contains("学校") || $0.contains("学院") }

        switch genre {
        case .urbanRomance:
            let hours = ["10小时", "8小时", "6小时", "4小时", "2小时", "1小时", "30分钟"][min(index, 6)]
            if hasSchoolTag {
                return "距离明天的考试还有\(hours)。你需要完成\(milestone)。"
            } else {
                return "距离重要任务还有\(hours)。你需要完成\(milestone)。"
            }
        case .wuxia: return "师父限定时限。你需在今日完成“\(milestone)”的精修。"
        case .magicAcademy: return "教授布置 deadline。你需在今日掌握“\(milestone)”的精髓。"
        case .historical: return "老者明日考校。你需在今日领会“\(milestone)”的要领。"
        }
    }

    static func missionWrap(genre: StoryGenre, milestone: String, index: Int, tags: [String] = []) -> [TaskVariant] {
        let s = shortTitle(milestone)
        // 检查是否有校园相关标签
        let hasSchoolTag = tags.contains { $0.contains("校园") || $0.contains("学校") || $0.contains("学院") }

        switch genre {
        case .urbanRomance:
            if hasSchoolTag {
                return [
                    TaskVariant(missionTitle: "轻量·速成“\(s)”初版", missionBrief: "室友刚调侃你\"只会拖延\"。十分钟，速成“\(s)”初版，证明自己。", successNarrative: urbanSuccess(10), failureNarrative: urbanFailure(10), estimatedMinutes: 10, difficulty: 1),
                    TaskVariant(missionTitle: "标准·完成“\(s)”核心", missionBrief: "考试倒计时。二十五分钟完成“\(s)”核心。这是拿高分的必经之路。", successNarrative: urbanSuccess(25), failureNarrative: urbanFailure(25), estimatedMinutes: 25, difficulty: 2),
                    TaskVariant(missionTitle: "深入·“\(s)”完美呈现", missionBrief: "“\(s)”决定期末成绩。四十分钟全神贯注。赢则获得认可；输则重修课程。", successNarrative: urbanSuccess(40), failureNarrative: urbanFailure(40), estimatedMinutes: 40, difficulty: 3),
                ]
            } else {
                return [
                    TaskVariant(missionTitle: "轻量·速成“\(s)”初版", missionBrief: "同事刚质疑你\"只会拖延\"。十分钟，速成“\(s)”初版，证明实力。", successNarrative: urbanSuccess(10), failureNarrative: urbanFailure(10), estimatedMinutes: 10, difficulty: 1),
                    TaskVariant(missionTitle: "标准·完成“\(s)”核心", missionBrief: "项目倒计时。二十五分钟完成“\(s)”核心。这是展示能力的关键时刻。", successNarrative: urbanSuccess(25), failureNarrative: urbanFailure(25), estimatedMinutes: 25, difficulty: 2),
                    TaskVariant(missionTitle: "深入·“\(s)”完美呈现", missionBrief: "“\(s)”决定项目成败。四十分钟全神贯注。成功则获得认可；失败则前功尽弃。", successNarrative: urbanSuccess(40), failureNarrative: urbanFailure(40), estimatedMinutes: 40, difficulty: 3),
                ]
            }
        case .wuxia:
            let base = ["入门心法", "招式精要", "内功筑基", "身法轻功", "绝学大成"][min(index, 4)]
            return [
                TaskVariant(missionTitle: "浅尝·\(base)", missionBrief: "初涉“\(milestone)”之道，调息一炷香，略窥门径即可。", successNarrative: "十分钟转瞬即逝。师父微微颔首：“孺子可教。”", failureNarrative: "十分钟转瞬即逝。师父：“习武之道，贵在坚持。明日再炼。”", estimatedMinutes: 10, difficulty: 1),
                TaskVariant(missionTitle: "精修·\(base)", missionBrief: "闭关修炼“\(milestone)”精髓，心无杂念，二刻半不得间断。", successNarrative: "二十五分钟悄然流逝。师父捋须：“\(milestone)已得其七分，假以时日，必成大器。”江湖已闻汝名。", failureNarrative: "二十五分钟悄然流逝。心神涣散，险些入魔。师父渡入真气：“休整几日再战。”", estimatedMinutes: 25, difficulty: 2),
                TaskVariant(missionTitle: "贯通·\(base)", missionBrief: "彻悟“\(milestone)”奥义，需三刻有余，非大毅力者不可为。", successNarrative: "四十分钟的专注后。师父大喜：“吾徒当兴师门！”武林震动。", failureNarrative: "四十分钟的专注后。真气紊乱，须静养旬日。师父叹道：“欲速则不达。”", estimatedMinutes: 40, difficulty: 3),
            ]
        case .magicAcademy:
            let base = ["咒语入门", "元素感应", "魔阵绘制", "高阶咒文", "禁咒初探"][min(index, 4)]
            return [
                TaskVariant(missionTitle: "初感·\(base)", missionBrief: "初涉“\(milestone)”之门，冥想一刻，与元素建立微弱的联结。", successNarrative: "十分钟转瞬即逝。魔杖微亮。教授颔首：“有缘之人。”", failureNarrative: "十分钟转瞬即逝。教授：“预言之人，亦需时日。明日再试。”", estimatedMinutes: 10, difficulty: 1),
                TaskVariant(missionTitle: "精修·\(base)", missionBrief: "“\(milestone)”精髓，冥想二刻半，与魔法共鸣。分心则反噬。", successNarrative: "二十五分钟悄然流逝。教授起身：“掌握速度比老夫当年快三倍！”满堂哗然。", failureNarrative: "二十五分钟悄然流逝。魔力紊乱。室友递来热可可：“被选中的人，从不言弃。”", estimatedMinutes: 25, difficulty: 2),
                TaskVariant(missionTitle: "贯通·\(base)", missionBrief: "彻悟“\(milestone)”真意，四刻冥想，非大悟性者不可为。", successNarrative: "四十分钟的专注后。院长亲临：“黑暗将因你而退散。”", failureNarrative: "四十分钟的专注后。教授：“真正的强者，必经此劫。”教授为你稳住魔力。", estimatedMinutes: 40, difficulty: 3),
            ]
        case .historical:
            let base = ["观察时代", "学习礼仪", "结交人脉", "参与事件", "关键抉择"][min(index, 4)]
            return [
                TaskVariant(missionTitle: "略观·\(base)", missionBrief: "初涉“\(milestone)”之道，书房静阅一刻，略知其意。", successNarrative: "十分钟转瞬即逝。老者捋须：“可造之材。”", failureNarrative: "十分钟转瞬即逝。老者：“学问之道，贵在积累。明日再读。”", estimatedMinutes: 10, difficulty: 1),
                TaskVariant(missionTitle: "深耕·\(base)", missionBrief: "研习“\(milestone)”精髓，书房二刻半，须得要领。", successNarrative: "二十五分钟悄然流逝。老者拦路：“方才见解令老夫耳目一新！师从何人？”你微微一笑——\(milestone)，已成。", failureNarrative: "二十五分钟悄然流逝。管家送茶：“老爷云：学问非一日之功。公子且歇。”", estimatedMinutes: 25, difficulty: 2),
                TaskVariant(missionTitle: "融贯·\(base)", missionBrief: "彻悟“\(milestone)”真谛，书房四刻，方可立足此世。", successNarrative: "四十分钟的专注后。名士登门：“公子大才，他日必成大器！”", failureNarrative: "四十分钟的专注后。老者：“欲速则不达。公子且安。”", estimatedMinutes: 40, difficulty: 3),
            ]
        }
    }

    private static func urbanSuccess(_ mins: Int) -> String {
        let work = "你的笔尖在数位板上飞舞，线条如同有了生命。你巧妙地将古典园林与现代极简主义融合，灵感如泉涌般爆发。"
        if mins <= 10 {
            return "倒计时结束的提示音清脆响起，像是一场胜利的号角。\n\n这\(mins)分钟里，你仿佛进入了无人之境。外界的嘲讽、继妹的打压统统消失，\(work)\n\n“完成。”你看着屏幕上那个惊艳的雏形，**脸上终于露出了久违的轻松**。\n\n就在这时，办公室的感应门无声滑开。总裁路过，目光在你屏幕上停留三秒：“有点意思。”继妹脸色煞白。"
        }
        if mins <= 25 {
            return "倒计时结束的提示音清脆响起。\n\n这\(mins)分钟里，你仿佛进入了无人之境。\(work)\n\n“完成。”你看着屏幕上那个惊艳的雏形。就在这时，总裁逆光走来，目光越过你落在屏幕上，眼底闪过一丝惊艳。他修长的手指撑在你的桌沿，俯身逼近：“这是你画的？”你抬头，不卑不亢地对视。总裁盯着你看了三秒：“继妹交上来的方案和你比，简直就是垃圾。今晚别走了，去我办公室。”继妹正好推门而入，看到这一幕，嫉妒得脸都扭曲了。"
        }
        return "倒计时结束的提示音清脆响起。这\(mins)分钟里，\(work)\n\n“完成。”总裁当众宣布：“从今天起，她是我的人。继妹，你的职位——给她。”你赢了。"
    }

    private static func urbanFailure(_ mins: Int) -> String {
        let prefix = "你本来想画画，但手机屏幕亮了一下。“就看一眼消息……”你心存侥幸。短视频一个接一个。当你猛然惊醒时，\(mins)分钟已经过去了。屏幕上依旧是一片空白，只有几个凌乱且毫无逻辑的线条。\n\n"
        if mins <= 10 {
            return prefix + "人事路过，冷冷瞥了你一眼。继妹发来和总裁的合影，配文：“姐姐，加油哦～”"
        }
        return prefix + "“砰！”办公室的大门被猛地推开。继妹身后跟着一脸冷漠的人事部经理。“总裁刚才路过监控室，特意看了设计部的实时监控。他说他最讨厌在公司浪费时间玩手机的蛀虫。”人事部经理将一份解聘书扔在你的脸上：“总裁亲自下的令，让你立刻滚。”你狼狈地收拾东西，被保安架出了大楼。大雨倾盆而下。你跌坐在泥水里，看着集团大楼顶层那扇灯火通明的落地窗。总裁搂着继妹，冷眼俯视着雨中如蝼蚁般的你。"
    }

    /// 挽回任务文案（专注失败后必须完成才能继续）
    static func redemptionTaskVariant(genre: StoryGenre, milestoneTitle: String) -> TaskVariant {
        let s = shortTitle(milestoneTitle)
        switch genre {
        case .urbanRomance:
            return TaskVariant(
                missionTitle: "挽回·证明实力",
                missionBrief: "上一战失利，继妹得意忘形。二十五分钟专注完成「\(s)」核心，挽回形象——否则总裁将彻底放弃你。",
                successNarrative: "二十五分钟悄然而逝。你交上了一份令人惊艳的成果。总裁目光微变：「还能抢救。」继妹脸色铁青。",
                failureNarrative: "分心再度毁了一切。人事部递来解聘书，总裁背对着你：「出去。」",
                estimatedMinutes: 25,
                difficulty: 2
            )
        case .wuxia:
            return TaskVariant(
                missionTitle: "复仇·重整旗鼓",
                missionBrief: "上一役落败，师门失望。二十五分钟专注精修「\(s)」，证明自己——否则将逐出山门。",
                successNarrative: "二十五分钟悄然流逝。师父捋须：「知错能改，善莫大焉。」",
                failureNarrative: "再度失败。师父挥袖：「你走吧。」",
                estimatedMinutes: 25,
                difficulty: 2
            )
        case .magicAcademy:
            return TaskVariant(
                missionTitle: "复仇·稳定魔力",
                missionBrief: "魔力反噬后，教授担忧。二十五分钟专注掌握「\(s)」精髓，稳住根基——否则将被关禁闭。",
                successNarrative: "二十五分钟悄然流逝。教授颔首：「预言之人，果然不凡。」",
                failureNarrative: "魔力再度紊乱。教授叹息：「禁闭室，三个月。」",
                estimatedMinutes: 25,
                difficulty: 2
            )
        case .historical:
            return TaskVariant(
                missionTitle: "逆袭·证明才学",
                missionBrief: "考校失利，老者叹息。二十五分钟专注研习「\(s)」要领，证明才学——否则将再无立足之地。",
                successNarrative: "二十五分钟悄然流逝。老者拦路：「方才见解，令老夫耳目一新！」",
                failureNarrative: "再度失利。老者摇头：「公子，请回吧。」",
                estimatedMinutes: 25,
                difficulty: 2
            )
        }
    }

    /// 专注结束时的默认奖励/惩罚文案：统一为专注时间 + 专注币
    /// - Parameters:
    ///   - success: 是否成功
    ///   - estimatedMinutes: 估计的分钟数（用于惩罚文案计算）
    ///   - actualMinutes: 实际专注的分钟数（用于奖励文案显示）
    ///   - genre: 故事类型（保留参数兼容，文案已统一为专注币）
    static func defaultFocusRewards(success: Bool, estimatedMinutes: Int, actualMinutes: Int? = nil, genre: StoryGenre) -> String {
        if success {
            let displayMinutes = actualMinutes ?? estimatedMinutes
            let coins = max(1, displayMinutes / 15)
            return "**奖励**：专注时间+\(displayMinutes)分钟，获得 \(coins) 专注币"
        }
        return "**惩罚**：未获得专注币。挽回任务：完成1个专注任务可获得专注币"
    }
}
