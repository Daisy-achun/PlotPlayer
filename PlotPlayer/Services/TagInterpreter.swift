//
//  TagInterpreter.swift
//  PlotPlayer
//
//  标签解释器 - 从故事内容中提取标签和主题，动态生成对应的内容
//

import Foundation

/// 故事标签类型
struct StoryTag {
    let name: String           // 标签名称，如"校园爱情"、"豪门霸总"
    let category: TagCategory  // 标签分类
    let elements: [String]     // 该标签包含的元素

    enum TagCategory: String {
        case setting = "setting"        // 场景类（校园、豪门、古代朝堂）
        case relationship = "relationship"  // 关系类（青梅竹马、师徒、上下级）
        case tone = "tone"               // 风格类（甜宠、虐恋、爽文）
        case plot = "plot"               // 剧情类（重生、穿越、逆袭）
    }
}

/// 标签解释器
enum TagInterpreter {

    /// 从已有故事内容中提取标签和主题
    static func extractTagsFromContext(paragraphs: [ReadingParagraph], genre: StoryGenre) -> [StoryTag] {
        let content = paragraphs.map { $0.content }.joined(separator: "\n\n")
        var tags: [StoryTag] = []

        // 根据关键词识别标签
        tags.append(contentsOf: detectSettingTags(content: content, genre: genre))
        tags.append(contentsOf: detectRelationshipTags(content: content, genre: genre))
        tags.append(contentsOf: detectToneTags(content: content, genre: genre))
        tags.append(contentsOf: detectPlotTags(content: content, genre: genre))

        return tags
    }

    /// 检测场景类标签
    private static func detectSettingTags(content: String, genre: StoryGenre) -> [StoryTag] {
        var tags: [StoryTag] = []

        // 都市爱情 - 场景检测
        if genre == .urbanRomance {
            if content.contains("大学") || content.contains("校园") || content.contains("宿舍") || content.contains("教室") {
                tags.append(StoryTag(name: "校园爱情", category: .setting, elements: ["校园", "宿舍", "教室", "图书馆", "社团"]))
            }
            if content.contains("集团") || content.contains("公司") || content.contains("总裁") || content.contains("办公室") {
                tags.append(StoryTag(name: "职场", category: .setting, elements: ["公司", "总裁办公室", "会议室", "茶水间", "商务宴"]))
            }
            if content.contains("豪门") || content.contains("家族") || content.contains("宴会") || content.contains("联姻") {
                tags.append(StoryTag(name: "豪门", category: .setting, elements: ["豪门", "家族宴会", "联姻", "继承人争夺"]))
            }
            if content.contains("娱乐圈") || content.contains("片场") || content.contains("经纪人") || content.contains("通告") {
                tags.append(StoryTag(name: "娱乐圈", category: .setting, elements: ["片场", "经纪公司", "综艺节目", "粉丝"]))
            }
        }

        // 武侠江湖 - 场景检测
        if genre == .wuxia {
            if content.contains("宗门") || content.contains("山门") || content.contains("练功房") {
                tags.append(StoryTag(name: "宗门", category: .setting, elements: ["宗门", "山门", "练功房", "演武场"]))
            }
            if content.contains("江湖") || content.contains("客栈") || content.contains("武林大会") {
                tags.append(StoryTag(name: "江湖", category: .setting, elements: ["江湖", "客栈", "武林大会", "门派"]))
            }
        }

        // 魔法学院 - 场景检测
        if genre == .magicAcademy {
            if content.contains("学院") || content.contains("学校") || content.contains("教室") {
                tags.append(StoryTag(name: "魔法学院", category: .setting, elements: ["学院", "教室", "图书馆", "宿舍"]))
            }
        }

        // 历史穿越 - 场景检测
        if genre == .historical {
            if content.contains("朝堂") || content.contains("殿试") || content.contains("皇宫") {
                tags.append(StoryTag(name: "朝堂", category: .setting, elements: ["朝堂", "皇宫", "殿试", "御书房"]))
            }
            if content.contains("书院") || content.contains("考场") || content.contains("科举") {
                tags.append(StoryTag(name: "科举", category: .setting, elements: ["书院", "贡院", "殿试", "金榜"]))
            }
        }

        return tags.isEmpty ? [getDefaultSettingTag(for: genre)] : tags
    }

    /// 检测关系类标签
    private static func detectRelationshipTags(content: String, genre: StoryGenre) -> [StoryTag] {
        var tags: [StoryTag] = []

        // 检测青梅竹马
        if content.contains("从小") || content.contains("长大") || content.contains("童年") {
            tags.append(StoryTag(name: "青梅竹马", category: .relationship, elements: ["童年玩伴", "一起长大", "青梅竹马"]))
        }

        // 检测师徒关系
        if content.contains("师父") || content.contains("师傅") || content.contains("弟子") || content.contains("徒弟") {
            tags.append(StoryTag(name: "师徒", category: .relationship, elements: ["师父", "徒弟", "师门", "传承"]))
        }

        // 检测上下级关系
        if content.contains("上司") || content.contains("下属") || content.contains("老板") || content.contains("员工") {
            tags.append(StoryTag(name: "上下级", category: .relationship, elements: ["上司", "下属", "职场", "汇报关系"]))
        }

        // 检测竞争关系
        if content.contains("对手") || content.contains("敌人") || content.contains("竞争") || content.contains("宿敌") {
            tags.append(StoryTag(name: "宿敌", category: .relationship, elements: ["对手", "敌人", "竞争", "宿命对决"]))
        }

        return tags.isEmpty ? [getDefaultRelationshipTag(for: genre)] : tags
    }

    /// 检测风格类标签
    private static func detectToneTags(content: String, genre: StoryGenre) -> [StoryTag] {
        var tags: [StoryTag] = []

        // 检测甜宠
        if content.contains("宠") || content.contains("甜蜜") || content.contains("温柔") || content.contains("呵护") {
            tags.append(StoryTag(name: "甜宠", category: .tone, elements: ["甜蜜互动", "温柔呵护", "宠溺", "温馨日常"]))
        }

        // 检测虐恋
        if content.contains("虐") || content.contains("痛苦") || content.contains("折磨") || content.contains("误会") {
            tags.append(StoryTag(name: "虐恋", category: .tone, elements: ["误会", "痛苦", "折磨", "纠结"]))
        }

        // 检测爽文
        if content.contains("逆袭") || content.contains("打脸") || content.contains("翻身") || content.contains("扬眉吐气") {
            tags.append(StoryTag(name: "爽文", category: .tone, elements: ["打脸", "逆袭", "翻身", "扬眉吐气"]))
        }

        return tags.isEmpty ? [getDefaultToneTag(for: genre)] : tags
    }

    /// 检测剧情类标签
    private static func detectPlotTags(content: String, genre: StoryGenre) -> [StoryTag] {
        var tags: [StoryTag] = []

        // 检测重生
        if content.contains("重生") || content.contains("重来") || content.contains("第二次机会") {
            tags.append(StoryTag(name: "重生", category: .plot, elements: ["重生", "前世记忆", "改变命运"]))
        }

        // 检测穿越
        if content.contains("穿越") || content.contains("来到") || content.contains("现代") {
            tags.append(StoryTag(name: "穿越", category: .plot, elements: ["穿越", "现代知识", "改变历史"]))
        }

        // 检测逆袭
        if content.contains("逆袭") || content.contains("翻身") || content.contains("从零开始") {
            tags.append(StoryTag(name: "逆袭", category: .plot, elements: ["从零开始", "步步为营", "最终成功"]))
        }

        return tags.isEmpty ? [getDefaultPlotTag(for: genre)] : tags
    }

    /// 获取默认场景标签
    private static func getDefaultSettingTag(for genre: StoryGenre) -> StoryTag {
        switch genre {
        case .urbanRomance:
            return StoryTag(name: "职场", category: .setting, elements: ["公司", "办公室", "会议室", "商务宴"])
        case .wuxia:
            return StoryTag(name: "宗门", category: .setting, elements: ["宗门", "山门", "练功房", "演武场"])
        case .magicAcademy:
            return StoryTag(name: "魔法学院", category: .setting, elements: ["学院", "教室", "图书馆", "宿舍"])
        case .historical:
            return StoryTag(name: "朝堂", category: .setting, elements: ["朝堂", "皇宫", "殿试", "御书房"])
        }
    }

    /// 获取默认关系标签
    private static func getDefaultRelationshipTag(for genre: StoryGenre) -> StoryTag {
        switch genre {
        case .urbanRomance:
            return StoryTag(name: "上下级", category: .relationship, elements: ["上司", "下属", "职场", "汇报关系"])
        case .wuxia:
            return StoryTag(name: "师徒", category: .relationship, elements: ["师父", "徒弟", "师门", "传承"])
        case .magicAcademy:
            return StoryTag(name: "同学", category: .relationship, elements: ["同学", "室友", "学习伙伴", "团队"])
        case .historical:
            return StoryTag(name: "君臣", category: .relationship, elements: ["君臣", "师生", "同僚", "政敌"])
        }
    }

    /// 获取默认风格标签
    private static func getDefaultToneTag(for genre: StoryGenre) -> StoryTag {
        switch genre {
        case .urbanRomance:
            return StoryTag(name: "爽文", category: .tone, elements: ["打脸", "逆袭", "翻身", "扬眉吐气"])
        case .wuxia:
            return StoryTag(name: "爽文", category: .tone, elements: ["打脸", "逆袭", "翻身", "扬眉吐气"])
        case .magicAcademy:
            return StoryTag(name: "成长", category: .tone, elements: ["成长", "友情", "勇气", "拯救世界"])
        case .historical:
            return StoryTag(name: "权谋", category: .tone, elements: ["权谋", "智慧", "影响力", "改变历史"])
        }
    }

    /// 获取默认剧情标签
    private static func getDefaultPlotTag(for genre: StoryGenre) -> StoryTag {
        switch genre {
        case .urbanRomance:
            return StoryTag(name: "逆袭", category: .plot, elements: ["从零开始", "步步为营", "最终成功"])
        case .wuxia:
            return StoryTag(name: "成长", category: .plot, elements: ["修炼", "突破", "复仇", "成为强者"])
        case .magicAcademy:
            return StoryTag(name: "成长", category: .plot, elements: ["学习", "成长", "解谜", "拯救世界"])
        case .historical:
            return StoryTag(name: "穿越", category: .plot, elements: ["穿越", "现代知识", "改变历史"])
        }
    }

    /// 根据标签生成动态的黄金核心
    static func generateDynamicGoldenCore(tags: [StoryTag], genre: StoryGenre, userGoal: String) -> GoldenCore {
        // 获取主要标签
        let settingTag = tags.first { $0.category == .setting } ?? getDefaultSettingTag(for: genre)
        let relationshipTag = tags.first { $0.category == .relationship } ?? getDefaultRelationshipTag(for: genre)
        let toneTag = tags.first { $0.category == .tone } ?? getDefaultToneTag(for: genre)
        let plotTag = tags.first { $0.category == .plot } ?? getDefaultPlotTag(for: genre)

        // 生成一句话梗概
        let oneSentenceHook = generateHookFromTags(
            setting: settingTag,
            relationship: relationshipTag,
            tone: toneTag,
            plot: plotTag,
            userGoal: userGoal
        )

        // 生成核心看点
        let coreAppeal = generateCoreAppealFromTags(
            tags: tags,
            genre: genre
        )

        return GoldenCore(
            oneSentenceHook: oneSentenceHook,
            coreAppeal: coreAppeal,
            targetAudience: generateTargetAudience(from: tags),
            emotionalCore: generateEmotionalCore(from: toneTag)
        )
    }

    /// 根据标签生成钩子
    private static func generateHookFromTags(setting: StoryTag, relationship: StoryTag, tone: StoryTag, plot: StoryTag, userGoal: String) -> String {
        var components: [String] = []

        // 添加场景元素
        if setting.name == "校园爱情" {
            components.append("大学校园里")
        } else if setting.name == "豪门" {
            components.append("豪门世界里")
        } else if setting.name == "娱乐圈" {
            components.append("娱乐圈中")
        } else if setting.name == "职场" {
            components.append("职场中")
        } else {
            components.append(setting.elements.first ?? setting.name)
        }

        // 添加关系元素
        if relationship.name == "青梅竹马" {
            components.append("与竹马重逢")
        } else if relationship.name == "师徒" {
            components.append("跟随师父修炼")
        } else if relationship.name == "宿敌" {
            components.append("与宿敌对决")
        } else {
            components.append(relationship.elements.first ?? relationship.name)
        }

        // 添加剧情元素
        if plot.name == "逆袭" {
            components.append("从底层逆袭到巅峰")
        } else if plot.name == "重生" {
            components.append("重生改变命运")
        } else if plot.name == "穿越" {
            components.append("穿越到古代")
        } else {
            components.append(plot.elements.first ?? plot.name)
        }

        return components.joined(separator: "，") + "。"
    }

    /// 根据标签生成核心看点
    private static func generateCoreAppealFromTags(tags: [StoryTag], genre: StoryGenre) -> String {
        var appeals: [String] = []

        for tag in tags {
            appeals.append(contentsOf: tag.elements)
        }

        // 根据类型添加特定元素
        switch genre {
        case .urbanRomance:
            appeals.append("打脸爽感")
            appeals.append("情感拉扯")
        case .wuxia:
            appeals.append("实力提升")
            appeals.append("复仇痛快")
        case .magicAcademy:
            appeals.append("魔法成长")
            appeals.append("解谜探秘")
        case .historical:
            appeals.append("改变历史")
            appeals.append("权谋博弈")
        }

        return Array(Set(appeals)).prefix(6).joined(separator: " + ")
    }

    /// 生成目标读者群
    private static func generateTargetAudience(from tags: [StoryTag]) -> String {
        var audiences: [String] = []

        for tag in tags {
            switch tag.name {
            case "校园爱情", "青梅竹马":
                audiences.append("18-25岁学生")
            case "豪门", "娱乐圈":
                audiences.append("20-35岁都市人群")
            case "甜宠":
                audiences.append("喜欢温馨甜蜜的读者")
            case "虐恋":
                audiences.append("喜欢情感纠葛的读者")
            case "爽文":
                audiences.append("渴望逆袭爽感的读者")
            default:
                break
            }
        }

        return audiences.isEmpty ? "18-35岁网文读者" : audiences.joined(separator: "、")
    }

    /// 生成情感核心
    private static func generateEmotionalCore(from toneTag: StoryTag) -> String {
        switch toneTag.name {
        case "甜宠":
            return "甜蜜温馨 + 宠溺呵护 + 幸福美满"
        case "虐恋":
            return "情感纠葛 + 痛苦纠结 + 破镜重圆"
        case "爽文":
            return "打脸爽感 + 逆袭翻身 + 扬眉吐气"
        case "权谋":
            return "智斗快感 + 掌控全局 + 影响历史"
        case "成长":
            return "成长满足 + 实力提升 + 获得认可"
        default:
            return "情感共鸣 + 代入感 + 爽快体验"
        }
    }
}
