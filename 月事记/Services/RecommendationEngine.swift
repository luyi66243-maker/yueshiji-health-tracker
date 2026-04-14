import Foundation
import SwiftUI

// MARK: - 饮食推荐结果模型
struct DietRecommendation {
    let title: String           // 今日饮食主题
    let description: String     // 简要说明
    let foods: [FoodItem]       // 推荐食物列表
    let mealSuggestion: MealSuggestion  // 餐食搭配建议
    let taboos: [String]        // 禁忌食物
    let specialNote: String?    // 特别提示
}

// MARK: - 餐食搭配建议
struct MealSuggestion {
    let breakfast: String
    let lunch: String
    let dinner: String
    let snack: String?
}

/// 推荐引擎
/// 基于用户数据生成个性化健康推荐
class RecommendationEngine {
    
    // MARK: - 饮食推荐核心方法
    
    /// 获取当前阶段的饮食推荐
    static func getDietRecommendations(phase: CyclePhase, periodDay: Int?, flowLevel: String = "中", profile: UserProfile?, metrics: [HealthMetric]) -> DietRecommendation {
        var foods: [FoodItem] = []
        var title: String
        var description: String
        var specialNote: String? = nil
        
        // 基于周期阶段的推荐逻辑
        switch phase {
        case .menstrual:
            if let day = periodDay {
                if day == 1 {
                    // 经期第1天：暖宫类 + 补铁开始
                    title = "温暖呵护日"
                    description = "经期第一天，以暖宫食物为主，红糖姜茶温暖子宫"
                    if flowLevel == "大" {
                        foods = DietKnowledgeBase.warmingFoods.prefix(2).map { $0 } + DietKnowledgeBase.ironRichFoods.prefix(3).map { $0 }
                        specialNote = "第一天经量大，红糖姜茶 + 补铁双管齐下 ☕️"
                    } else if flowLevel == "小" {
                        foods = DietKnowledgeBase.warmingFoods.prefix(4).map { $0 } + DietKnowledgeBase.ironRichFoods.prefix(1).map { $0 }
                        specialNote = "第一天经量小，重点暖宫，红糖姜茶是好选择 ☕️"
                    } else {
                        foods = DietKnowledgeBase.warmingFoods.prefix(3).map { $0 } + DietKnowledgeBase.ironRichFoods.prefix(2).map { $0 }
                        specialNote = "第一天宜温补，红糖姜茶是好选择 ☕️"
                    }
                } else if day >= 2 && day <= 3 {
                    // 经期第2-3天：根据经量等级推荐
                    if flowLevel == "大" {
                        title = "补铁养血日"
                        description = "经量较大期间，重点补充铁元素，预防贫血"
                        foods = DietKnowledgeBase.ironRichFoods
                        specialNote = "经量大时多补铁，黑木耳、菠菜、瘦牛肉都是好选择 💪"
                    } else if flowLevel == "小" {
                        title = "暖宫调理日"
                        description = "经量较小期间，重点暖宫调理，促进经血排出"
                        foods = DietKnowledgeBase.warmingFoods + DietKnowledgeBase.ironRichFoods.prefix(2).map { $0 }
                        specialNote = "经量小时多暖宫，红糖姜茶、桂圆帮助经血排出 🫖"
                    } else {
                        title = "平衡调理日"
                        description = "经量正常期间，平衡补铁和暖宫"
                        foods = Array(DietKnowledgeBase.ironRichFoods.prefix(3)) + Array(DietKnowledgeBase.warmingFoods.prefix(3))
                        specialNote = "经量正常，平衡补铁和暖宫调理 ✨"
                    }
                } else if day >= 4 {
                    // 经期中后期：补铁 + 高蛋白恢复
                    title = "恢复营养日"
                    description = "经期后半程，补铁同时增加优质蛋白，帮助身体恢复"
                    if flowLevel == "大" {
                        foods = Array(DietKnowledgeBase.ironRichFoods.prefix(2)) + Array(DietKnowledgeBase.highProteinFoods.prefix(4))
                        specialNote = "经量大的后期，蛋白质帮助身体恢复 💪"
                    } else {
                        foods = Array(DietKnowledgeBase.ironRichFoods.prefix(3)) + Array(DietKnowledgeBase.highProteinFoods.prefix(3))
                        specialNote = "身体逐渐恢复，蛋白质帮助补充能量 ✨"
                    }
                } else {
                    title = "经期养护日"
                    description = "经期期间，温和进补，注意保暖"
                    foods = DietKnowledgeBase.warmingFoods.prefix(3).map { $0 } + DietKnowledgeBase.ironRichFoods.prefix(3).map { $0 }
                }
            } else {
                title = "经期养护日"
                description = "经期期间，温和进补，注意保暖"
                if flowLevel == "大" {
                    foods = DietKnowledgeBase.ironRichFoods.prefix(4).map { $0 } + DietKnowledgeBase.warmingFoods.prefix(2).map { $0 }
                } else if flowLevel == "小" {
                    foods = DietKnowledgeBase.warmingFoods.prefix(4).map { $0 } + DietKnowledgeBase.ironRichFoods.prefix(2).map { $0 }
                } else {
                    foods = DietKnowledgeBase.warmingFoods.prefix(3).map { $0 } + DietKnowledgeBase.ironRichFoods.prefix(3).map { $0 }
                }
            }
            
        case .follicular:
            // 卵泡期逻辑 - 基于用户目标
            if let goal = profile?.healthGoal {
                if goal == "减肥" {
                    let bodyFat = profile?.bodyFatPercentage ?? 22.0
                    if bodyFat < 18 {
                        // 体脂偏低，不宜过度节食
                        title = "均衡营养日"
                        description = "体脂率偏低，以均衡饮食为主，保证营养摄入"
                        foods = Array(DietKnowledgeBase.highProteinFoods.prefix(4)) + Array(DietKnowledgeBase.highCalciumFoods.prefix(2))
                        specialNote = "体脂偏低（<18%），不宜过度节食，保证营养更重要 💗"
                    } else {
                        // 正常体脂，推荐减脂食物
                        title = "减脂黄金期"
                        description = "卵泡期代谢加速，是减脂的最佳时机"
                        foods = DietKnowledgeBase.fatLossFoods
                        specialNote = "卵泡期是减脂黄金期！新陈代谢旺盛，运动效果加倍 🔥"
                    }
                } else if goal == "增肌" {
                    title = "增肌补充日"
                    description = "卵泡期精力充沛，适合增加蛋白质摄入"
                    foods = DietKnowledgeBase.highProteinFoods
                    specialNote = "精力充沛期，高蛋白 + 力量训练效果最佳 💪"
                } else {
                    title = "均衡饮食日"
                    description = "卵泡期身体恢复，均衡摄入各类营养"
                    foods = Array(DietKnowledgeBase.highProteinFoods.prefix(3)) + Array(DietKnowledgeBase.highCalciumFoods.prefix(2)) + Array(DietKnowledgeBase.fatLossFoods.prefix(1))
                }
            } else {
                title = "均衡饮食日"
                description = "卵泡期身体恢复，均衡摄入各类营养"
                foods = Array(DietKnowledgeBase.highProteinFoods.prefix(3)) + Array(DietKnowledgeBase.highCalciumFoods.prefix(2)) + Array(DietKnowledgeBase.fatLossFoods.prefix(1))
            }
            
        case .ovulation:
            title = "活力巅峰日"
            description = "排卵期身体状态最佳，高蛋白 + 高钙助力"
            foods = Array(DietKnowledgeBase.highProteinFoods.prefix(4)) + Array(DietKnowledgeBase.highCalciumFoods.prefix(2))
            specialNote = "身体状态最佳期，适合挑战运动目标 ⭐️"
            
        case .luteal:
            // 判断是否是黄体期后期（经前一周）
            title = "舒缓情绪日"
            description = "黄体期可能情绪波动，安神类食物帮助舒缓"
            foods = Array(DietKnowledgeBase.calmingFoods.prefix(4)) + Array(DietKnowledgeBase.warmingFoods.prefix(2))
            specialNote = "情绪波动期，适当吃点巧克力、坚果犒劳自己 🍫"
        }
        
        // 特殊情况补充
        // 贫血用户全周期额外推荐补铁食物
        if profile?.hasAnemia == true {
            let ironFoodsToAdd = DietKnowledgeBase.ironRichFoods.filter { food in
                !foods.contains(where: { $0.id == food.id })
            }.prefix(2)
            foods.append(contentsOf: ironFoodsToAdd)
            if specialNote == nil {
                specialNote = "您有贫血情况，已为您额外推荐补铁食物 ❤️"
            } else {
                specialNote = (specialNote ?? "") + "\n您有贫血情况，已额外推荐补铁食物 ❤️"
            }
        }
        
        // 检查健康指标 - 血红蛋白低
        if let hemoglobin = metrics.first(where: { $0.metricType == "血红蛋白" }), hemoglobin.value < 110 {
            let ironFoodsToAdd = DietKnowledgeBase.ironRichFoods.filter { food in
                !foods.contains(where: { $0.id == food.id })
            }.prefix(2)
            foods.append(contentsOf: ironFoodsToAdd)
            if !foods.contains(where: { $0.category == .ironRich }) {
                specialNote = (specialNote ?? "") + "\n血红蛋白偏低，建议多补充铁元素 💉"
            }
        }
        
        // 检查钙指标
        if let calcium = metrics.first(where: { $0.metricType == "钙" }), calcium.value < 2.1 {
            let calciumFoodsToAdd = DietKnowledgeBase.highCalciumFoods.filter { food in
                !foods.contains(where: { $0.id == food.id })
            }.prefix(2)
            foods.append(contentsOf: calciumFoodsToAdd)
            specialNote = (specialNote ?? "") + "\n钙含量偏低，已额外推荐高钙食物 🦴"
        }
        
        // 获取禁忌食物
        let taboos = getFoodTaboos(phase: phase, periodDay: periodDay)
        
        // 获取餐食搭配建议
        let mealSuggestion = getMealSuggestion(phase: phase, periodDay: periodDay, flowLevel: flowLevel, profile: profile)
        
        return DietRecommendation(
            title: title,
            description: description,
            foods: foods,
            mealSuggestion: mealSuggestion,
            taboos: taboos,
            specialNote: specialNote
        )
    }
    
    /// 获取禁忌食物
    static func getFoodTaboos(phase: CyclePhase, periodDay: Int?) -> [String] {
        switch phase {
        case .menstrual:
            return [
                "冷饮、冰淇淋",
                "螃蟹、贝类（寒凉）",
                "绿豆汤",
                "西瓜（寒凉）",
                "生冷食物",
                "咖啡浓茶"
            ]
        case .follicular:
            // 卵泡期基本无特殊禁忌
            return [
                "过度油腻食物",
                "高糖高热量零食"
            ]
        case .ovulation:
            return [
                "过度辛辣刺激",
                "大量酒精"
            ]
        case .luteal:
            return [
                "辛辣刺激食物",
                "咖啡过量（影响睡眠）",
                "高盐食物（加重水肿）",
                "酒精"
            ]
        }
    }
    
    /// 获取餐食搭配建议
    static func getMealSuggestion(phase: CyclePhase, periodDay: Int?, flowLevel: String = "中", profile: UserProfile?) -> MealSuggestion {
        switch phase {
        case .menstrual:
            if let day = periodDay, day == 1 {
                if flowLevel == "大" {
                    return MealSuggestion(
                        breakfast: "黑米粥 + 水煮蛋 + 红枣5颗",
                        lunch: "猪肝炒菠菜 + 番茄蛋汤 + 米饭",
                        dinner: "清蒸鱼 + 木耳炒蛋 + 红枣银耳羹",
                        snack: "红枣枸杞茶"
                    )
                } else if flowLevel == "小" {
                    return MealSuggestion(
                        breakfast: "红糖小米粥 + 水煮蛋 + 桂圆5颗",
                        lunch: "生姜鸡汤 + 清炒菠菜",
                        dinner: "红枣桂圆银耳汤 + 蒸鱼 + 糙米饭",
                        snack: "一杯红糖姜茶"
                    )
                } else {
                    return MealSuggestion(
                        breakfast: "红糖小米粥 + 水煮蛋 + 红枣3颗",
                        lunch: "番茄牛腩面 + 清炒菠菜",
                        dinner: "红枣桂圆银耳汤 + 蒸鱼 + 糙米饭",
                        snack: "一杯红糖姜茶"
                    )
                }
            } else if let day = periodDay, day >= 2 && day <= 3 {
                if flowLevel == "大" {
                    return MealSuggestion(
                        breakfast: "红枣黑米粥 + 水煮蛋 + 桂圆3颗",
                        lunch: "鸭血粉丝汤 + 清炒菠菜 + 米饭",
                        dinner: "清蒸鱼 + 黑木耳炒蛋 + 红枣银耳羹",
                        snack: "红枣枸杞茶"
                    )
                } else if flowLevel == "小" {
                    return MealSuggestion(
                        breakfast: "红糖小米粥 + 水煮蛋 + 桂圆5颗",
                        lunch: "生姜鸡汤 + 胡萝卜炒肉片",
                        dinner: "当归炖鸡 + 时蔬 + 糙米饭",
                        snack: "一杯红糖姜茶"
                    )
                } else {
                    return MealSuggestion(
                        breakfast: "黑米粥 + 水煮蛋 + 桂圆5颗",
                        lunch: "猪肝炒菠菜 + 番茄蛋汤 + 米饭",
                        dinner: "清蒸鱼 + 木耳炒蛋 + 红枣银耳羹",
                        snack: "红枣枸杞茶"
                    )
                }
            } else {
                if flowLevel == "大" {
                    return MealSuggestion(
                        breakfast: "燕麦牛奶 + 水煮蛋 + 红枣3颗",
                        lunch: "鸡胸肉沙拉 + 西兰花 + 糙米饭",
                        dinner: "清蒸鱼 + 黑木耳炒肉片 + 红枣桂圆汤",
                        snack: "温热豆浆"
                    )
                } else {
                    return MealSuggestion(
                        breakfast: "燕麦牛奶 + 水煮蛋 + 坚果少许",
                        lunch: "鸡胸肉沙拉 + 西兰花 + 糙米饭",
                        dinner: "清蒸鱼 + 时蔬 + 红枣桂圆汤",
                        snack: "温热豆浆"
                    )
                }
            }
            
        case .follicular:
            if profile?.healthGoal == "减肥" {
                return MealSuggestion(
                    breakfast: "无糖燕麦粥 + 水煮蛋 + 苹果",
                    lunch: "鸡胸肉 + 西兰花 + 少量糙米饭",
                    dinner: "清蒸鱼 + 大份蔬菜沙拉 + 魔芋丝",
                    snack: "黄瓜 / 小番茄"
                )
            } else if profile?.healthGoal == "增肌" {
                return MealSuggestion(
                    breakfast: "全麦面包 + 鸡蛋2个 + 牛奶 + 香蕉",
                    lunch: "牛肉 + 西兰花 + 糙米饭 + 鸡蛋",
                    dinner: "三文鱼 + 烤蔬菜 + 红薯",
                    snack: "希腊酸奶 + 坚果"
                )
            } else {
                return MealSuggestion(
                    breakfast: "鸡蛋三明治 + 牛奶 + 水果",
                    lunch: "鸡肉炒时蔬 + 米饭 + 豆腐汤",
                    dinner: "清蒸鱼 + 蔬菜 + 杂粮饭",
                    snack: "酸奶 + 坚果少许"
                )
            }
            
        case .ovulation:
            return MealSuggestion(
                breakfast: "全麦吐司 + 牛油果 + 水煮蛋 + 牛奶",
                lunch: "三文鱼 + 藜麦沙拉 + 水果",
                dinner: "鸡胸肉 + 西兰花 + 豆腐 + 杂粮饭",
                snack: "坚果 + 酸奶"
            )
            
        case .luteal:
            return MealSuggestion(
                breakfast: "香蕉燕麦粥 + 水煮蛋 + 温牛奶",
                lunch: "鸡肉 + 南瓜 + 糙米饭 + 紫菜蛋花汤",
                dinner: "清蒸鱼 + 百合莲子羹 + 时蔬",
                snack: "黑巧克力 + 坚果 / 香蕉"
            )
        }
    }
    
    /// 获取每日小贴士
    static func getDailyTip(phase: CyclePhase, periodDay: Int?, profile: UserProfile?) -> String {
        switch phase {
        case .menstrual:
            if let day = periodDay {
                switch day {
                case 1:
                    return "经期第一天，子宫正在脱落内膜，建议多喝温热饮品，注意保暖，避免剧烈运动。红糖姜茶是好帮手~ 🌸"
                case 2, 3:
                    return "经量较大的几天，身体流失较多铁元素，记得多吃补铁食物，如菠菜、黑木耳、瘦牛肉等。多休息，不要太累哦~ 💗"
                default:
                    return "经期后半程，身体逐渐恢复，可以适当增加蛋白质摄入，为身体补充能量。继续注意保暖~ ✨"
                }
            }
            return "经期期间建议多休息，注意保暖，避免剧烈运动。可以适当补充铁质，多喝红糖姜茶。🌸"
            
        case .follicular:
            if profile?.healthGoal == "减肥" {
                return "卵泡期是减脂的黄金时期！新陈代谢加快，运动效果更佳。配合低GI饮食，事半功倍~ 🔥"
            }
            return "卵泡期是身体恢复的好时机，精力逐渐充沛，适合进行中等强度的运动和学习新事物。✨"
            
        case .ovulation:
            return "排卵期是身体状态最佳的时期，皮肤状态好，精力充沛，适合社交和重要活动。记得补充优质蛋白~ ⭐️"
            
        case .luteal:
            if profile?.hasDysmenorrhea == true {
                return "黄体期后期，经前可能有不适感，提前开始暖宫调理，多吃安神食物，保持好心情~ 🌙"
            }
            return "黄体期可能会有情绪波动，建议保持良好心态，多吃富含维生素B的食物，适当犒劳自己~ 🍫"
        }
    }
    
    // MARK: - 推荐生成
    
    /// 生成推荐内容
    /// - Parameters:
    ///   - category: 推荐分类
    ///   - phase: 当前周期阶段
    ///   - profile: 用户档案
    ///   - metrics: 健康指标
    /// - Returns: 推荐列表
    func generateRecommendations(
        category: RecommendCategory,
        phase: AppConstants.CyclePhase,
        profile: UserProfile?,
        metrics: [HealthMetric]
    ) -> [Recommendation] {
        var recommendations: [Recommendation] = []
        
        // 基于周期阶段的推荐
        recommendations.append(contentsOf: phaseBasedRecommendations(category: category, phase: phase))
        
        // 基于健康目标的推荐
        if let goal = profile?.healthGoal {
            recommendations.append(contentsOf: goalBasedRecommendations(category: category, goal: goal))
        }
        
        // 基于健康指标的推荐
        recommendations.append(contentsOf: metricBasedRecommendations(category: category, metrics: metrics))
        
        // 基于特殊情况的推荐
        if let profile = profile {
            if profile.hasAnemia {
                recommendations.append(contentsOf: anemiaRecommendations(category: category))
            }
            if profile.hasDysmenorrhea && phase == .menstrual {
                recommendations.append(contentsOf: dysmenorrheaRecommendations(category: category))
            }
        }
        
        // 按优先级排序并去重
        return recommendations.sorted { $0.priority < $1.priority }
    }
    
    // MARK: - 基于周期阶段的推荐
    
    private func phaseBasedRecommendations(category: RecommendCategory, phase: AppConstants.CyclePhase) -> [Recommendation] {
        switch category {
        case .diet:
            return dietRecommendations(for: phase)
        case .exercise:
            return exerciseRecommendations(for: phase)
        case .skincare:
            return skincareRecommendations(for: phase)
        case .mood:
            return moodRecommendations(for: phase)
        }
    }
    
    private func dietRecommendations(for phase: AppConstants.CyclePhase) -> [Recommendation] {
        switch phase {
        case .menstrual:
            return [
                Recommendation(title: "红糖姜茶", description: "温暖子宫，缓解痛经", icon: "cup.and.saucer.fill", color: .periodRed, tags: ["暖宫", "补血"], priority: 1),
                Recommendation(title: "红枣桂圆", description: "补气养血，适合经期", icon: "leaf.fill", color: .coralAccent, tags: ["补血", "养颜"], priority: 2),
                Recommendation(title: "菠菜瘦肉", description: "补充铁元素", icon: "fork.knife", color: .follicularGreen, tags: ["补铁", "营养"], priority: 3),
            ]
        case .follicular:
            return [
                Recommendation(title: "优质蛋白", description: "鸡蛋、鱼肉促进卵泡发育", icon: "fish.fill", color: .lavender, tags: ["蛋白质", "恢复"], priority: 1),
                Recommendation(title: "深色蔬菜", description: "富含叶酸和维生素", icon: "leaf.fill", color: .follicularGreen, tags: ["维生素", "营养"], priority: 2),
            ]
        case .ovulation:
            return [
                Recommendation(title: "坚果类", description: "核桃杏仁，补充维E", icon: "circle.hexagonpath.fill", color: .lutealOrange, tags: ["维生素E", "抗氧化"], priority: 1),
                Recommendation(title: "豆制品", description: "平衡内分泌", icon: "square.grid.2x2.fill", color: .ovulationPurple, tags: ["雌激素", "平衡"], priority: 2),
            ]
        case .luteal:
            return [
                Recommendation(title: "香蕉", description: "维生素B6缓解PMS", icon: "leaf.fill", color: .lutealOrange, tags: ["维生素B", "缓解PMS"], priority: 1),
                Recommendation(title: "全谷物", description: "稳定血糖和情绪", icon: "rectangle.split.3x3.fill", color: .follicularGreen, tags: ["稳定血糖", "情绪"], priority: 2),
            ]
        }
    }
    
    private func exerciseRecommendations(for phase: AppConstants.CyclePhase) -> [Recommendation] {
        switch phase {
        case .menstrual:
            return [
                Recommendation(title: "轻柔瑜伽", description: "放松身心，缓解不适", icon: "figure.yoga", color: .lavender, tags: ["轻度", "放松"], priority: 1),
                Recommendation(title: "散步", description: "轻度有氧，促进循环", icon: "figure.walk", color: .follicularGreen, tags: ["轻度", "有氧"], priority: 2),
            ]
        case .follicular:
            return [
                Recommendation(title: "有氧运动", description: "跑步游泳，精力充沛", icon: "figure.run", color: .primaryPink, tags: ["中度", "有氧"], priority: 1),
                Recommendation(title: "力量训练", description: "适合增肌塑形", icon: "dumbbell.fill", color: .coralAccent, tags: ["中度", "增肌"], priority: 2),
            ]
        case .ovulation:
            return [
                Recommendation(title: "高强度训练", description: "状态最佳，可挑战高强度", icon: "flame.fill", color: .periodRed, tags: ["高强度", "挑战"], priority: 1),
                Recommendation(title: "团体运动", description: "适合社交和团队活动", icon: "person.3.fill", color: .ovulationPurple, tags: ["社交", "团体"], priority: 2),
            ]
        case .luteal:
            return [
                Recommendation(title: "低强度有氧", description: "避免过度疲劳", icon: "figure.cooldown", color: .lutealOrange, tags: ["低强度", "恢复"], priority: 1),
                Recommendation(title: "拉伸放松", description: "缓解肌肉紧张", icon: "figure.flexibility", color: .lavender, tags: ["放松", "拉伸"], priority: 2),
            ]
        }
    }
    
    private func skincareRecommendations(for phase: AppConstants.CyclePhase) -> [Recommendation] {
        switch phase {
        case .menstrual:
            return [
                Recommendation(title: "温和清洁", description: "皮肤敏感，使用温和产品", icon: "drop.fill", color: .lavender, tags: ["温和", "敏感"], priority: 1),
                Recommendation(title: "保湿修护", description: "加强保湿修护", icon: "humidity.fill", color: .primaryPink, tags: ["保湿", "修护"], priority: 2),
            ]
        case .follicular:
            return [
                Recommendation(title: "美白淡斑", description: "代谢加快，美白效果好", icon: "sparkles", color: .follicularGreen, tags: ["美白", "代谢"], priority: 1),
                Recommendation(title: "抗氧化", description: "补充维C抗氧化", icon: "sun.max.fill", color: .lutealOrange, tags: ["维C", "抗氧化"], priority: 2),
            ]
        case .ovulation:
            return [
                Recommendation(title: "状态最佳", description: "肌肤状态好，适合约会", icon: "star.fill", color: .ovulationPurple, tags: ["最佳", "约会"], priority: 1),
                Recommendation(title: "控油保湿", description: "注意控油平衡", icon: "drop.triangle.fill", color: .primaryPink, tags: ["控油", "平衡"], priority: 2),
            ]
        case .luteal:
            return [
                Recommendation(title: "抗痘护理", description: "皮脂旺盛，注意清洁", icon: "cross.circle.fill", color: .periodRed, tags: ["抗痘", "清洁"], priority: 1),
                Recommendation(title: "舒缓镇定", description: "使用舒缓产品", icon: "leaf.fill", color: .follicularGreen, tags: ["舒缓", "镇定"], priority: 2),
            ]
        }
    }
    
    private func moodRecommendations(for phase: AppConstants.CyclePhase) -> [Recommendation] {
        switch phase {
        case .menstrual:
            return [
                Recommendation(title: "充足休息", description: "保证睡眠让身体恢复", icon: "moon.zzz.fill", color: .lavender, tags: ["休息", "恢复"], priority: 1),
                Recommendation(title: "舒缓音乐", description: "听轻音乐放松心情", icon: "music.note", color: .primaryPink, tags: ["放松", "音乐"], priority: 2),
            ]
        case .follicular:
            return [
                Recommendation(title: "学习新技能", description: "精力充沛适合学习", icon: "book.fill", color: .follicularGreen, tags: ["学习", "成长"], priority: 1),
                Recommendation(title: "社交活动", description: "心情愉悦适合社交", icon: "person.2.fill", color: .primaryPink, tags: ["社交", "愉悦"], priority: 2),
            ]
        case .ovulation:
            return [
                Recommendation(title: "重要决定", description: "思维清晰适合决策", icon: "lightbulb.fill", color: .ovulationPurple, tags: ["决策", "清晰"], priority: 1),
                Recommendation(title: "创意工作", description: "创造力高峰期", icon: "paintbrush.fill", color: .coralAccent, tags: ["创意", "灵感"], priority: 2),
            ]
        case .luteal:
            return [
                Recommendation(title: "冥想放松", description: "情绪波动多做冥想", icon: "brain.head.profile", color: .lavender, tags: ["冥想", "平静"], priority: 1),
                Recommendation(title: "适度独处", description: "给自己独处时间", icon: "person.fill", color: .primaryPink, tags: ["独处", "充电"], priority: 2),
            ]
        }
    }
    
    // MARK: - 基于健康目标的推荐
    
    private func goalBasedRecommendations(category: RecommendCategory, goal: String) -> [Recommendation] {
        guard category == .diet || category == .exercise else { return [] }
        
        switch goal {
        case "减肥":
            if category == .diet {
                return [
                    Recommendation(title: "控制热量", description: "减少高热量食物摄入", icon: "flame", color: .coralAccent, tags: ["减脂", "热量"], priority: 3),
                ]
            } else {
                return [
                    Recommendation(title: "有氧运动", description: "每周3-5次有氧运动", icon: "figure.run", color: .primaryPink, tags: ["有氧", "燃脂"], priority: 3),
                ]
            }
        case "增肌":
            if category == .diet {
                return [
                    Recommendation(title: "高蛋白饮食", description: "增加蛋白质摄入", icon: "fish.fill", color: .follicularGreen, tags: ["蛋白质", "增肌"], priority: 3),
                ]
            } else {
                return [
                    Recommendation(title: "力量训练", description: "规律进行力量训练", icon: "dumbbell.fill", color: .coralAccent, tags: ["力量", "增肌"], priority: 3),
                ]
            }
        default:
            return []
        }
    }
    
    // MARK: - 基于健康指标的推荐
    
    private func metricBasedRecommendations(category: RecommendCategory, metrics: [HealthMetric]) -> [Recommendation] {
        guard category == .diet else { return [] }
        
        var recommendations: [Recommendation] = []
        
        // 检查血红蛋白水平
        if let hemoglobin = metrics.first(where: { $0.metricType == "血红蛋白" }) {
            if hemoglobin.value < 110 {
                recommendations.append(
                    Recommendation(title: "补铁食物", description: "血红蛋白偏低，多吃红肉和菠菜", icon: "drop.fill", color: .periodRed, tags: ["补铁", "贫血"], priority: 1)
                )
            }
        }
        
        // 检查铁水平
        if let iron = metrics.first(where: { $0.metricType == "铁" }) {
            if iron.value < 10 {
                recommendations.append(
                    Recommendation(title: "铁剂补充", description: "铁元素不足，建议咨询医生", icon: "pills.fill", color: .coralAccent, tags: ["补铁", "营养"], priority: 1)
                )
            }
        }
        
        return recommendations
    }
    
    // MARK: - 特殊情况推荐
    
    private func anemiaRecommendations(category: RecommendCategory) -> [Recommendation] {
        guard category == .diet else { return [] }
        
        return [
            Recommendation(title: "富铁食物", description: "红肉、动物肝脏补充铁元素", icon: "drop.fill", color: .periodRed, tags: ["补铁", "贫血"], priority: 1),
            Recommendation(title: "维生素C", description: "促进铁吸收", icon: "leaf.fill", color: .lutealOrange, tags: ["维C", "吸收"], priority: 2),
        ]
    }
    
    private func dysmenorrheaRecommendations(category: RecommendCategory) -> [Recommendation] {
        switch category {
        case .diet:
            return [
                Recommendation(title: "热饮", description: "红糖姜茶温暖子宫", icon: "cup.and.saucer.fill", color: .coralAccent, tags: ["暖宫", "止痛"], priority: 1),
            ]
        case .exercise:
            return [
                Recommendation(title: "避免剧烈运动", description: "经期注意休息", icon: "figure.cooldown", color: .lavender, tags: ["休息", "保护"], priority: 1),
            ]
        default:
            return []
        }
    }
    
    // MARK: - 今日提示
    
    func getDailyTip(phase: AppConstants.CyclePhase, profile: UserProfile?) -> String {
        switch phase {
        case .menstrual:
            return "经期期间建议多休息，注意保暖，避免剧烈运动。可以适当补充铁质，多喝红糖姜茶。"
        case .follicular:
            return "卵泡期是身体恢复的好时机，精力逐渐充沛，适合进行中等强度的运动和学习新事物。"
        case .ovulation:
            return "排卵期是身体状态最佳的时期，皮肤状态好，适合社交和重要活动。"
        case .luteal:
            return "黄体期可能会有情绪波动，建议保持良好心态，多吃富含维生素B的食物。"
        }
    }
    
    // MARK: - 营养建议
    
    func getNutritionAdvice(phase: AppConstants.CyclePhase, profile: UserProfile?, metrics: [HealthMetric]) -> [NutritionAdvice] {
        var advice: [NutritionAdvice] = []
        
        // 基于周期阶段的营养建议
        switch phase {
        case .menstrual:
            advice.append(NutritionAdvice(
                nutrient: "铁",
                status: .deficient,
                currentValue: nil,
                targetValue: 18,
                unit: "mg/天",
                advice: "经期失血需补充铁元素",
                foods: ["红肉", "菠菜", "红枣"]
            ))
        case .follicular:
            advice.append(NutritionAdvice(
                nutrient: "蛋白质",
                status: .normal,
                currentValue: nil,
                targetValue: 50,
                unit: "g/天",
                advice: "促进卵泡发育",
                foods: ["鸡蛋", "鱼肉", "豆腐"]
            ))
        case .ovulation:
            advice.append(NutritionAdvice(
                nutrient: "维生素E",
                status: .normal,
                currentValue: nil,
                targetValue: 15,
                unit: "mg/天",
                advice: "抗氧化保护",
                foods: ["坚果", "橄榄油", "牛油果"]
            ))
        case .luteal:
            advice.append(NutritionAdvice(
                nutrient: "维生素B6",
                status: .normal,
                currentValue: nil,
                targetValue: 1.5,
                unit: "mg/天",
                advice: "缓解经前综合征",
                foods: ["香蕉", "鸡肉", "全谷物"]
            ))
        }
        
        return advice
    }
}
