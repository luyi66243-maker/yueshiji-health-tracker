import Foundation
import SwiftUI

// MARK: - 食物分类枚举
enum FoodCategory: String, CaseIterable, Codable {
    case ironRich = "补铁"
    case highProtein = "高蛋白"
    case calming = "安神"
    case warming = "暖宫"
    case highCalcium = "高钙"
    case fatLoss = "减脂"
    
    var color: Color {
        switch self {
        case .ironRich: return .periodRed
        case .highProtein: return .follicularGreen
        case .calming: return .lavender
        case .warming: return .coralAccent
        case .highCalcium: return .info
        case .fatLoss: return .ovulationPurple
        }
    }
    
    var iconName: String {
        switch self {
        case .ironRich: return "heart.fill"
        case .highProtein: return "fork.knife"
        case .calming: return "star.fill"
        case .warming: return "sun.min.fill"
        case .highCalcium: return "leaf"
        case .fatLoss: return "flame"
        }
    }
    
    var description: String {
        switch self {
        case .ironRich: return "补充铁元素，预防贫血"
        case .highProtein: return "优质蛋白，增强体质"
        case .calming: return "安神助眠，舒缓情绪"
        case .warming: return "温暖子宫，驱寒保暖"
        case .highCalcium: return "补充钙质，强健骨骼"
        case .fatLoss: return "低卡高纤，健康减脂"
        }
    }
}

// MARK: - 食物模型
struct FoodItem: Identifiable, Codable {
    let id: String
    let name: String
    let category: FoodCategory
    let nutrients: String
    let benefit: String
    let howToEat: String
    let iconEmoji: String
    let applicablePhases: [String]
    let applicableFlowLevels: [String] // 适用的经量等级：["大", "中", "小"]
    
    init(id: String = UUID().uuidString, name: String, category: FoodCategory, nutrients: String, benefit: String, howToEat: String, iconEmoji: String, applicablePhases: [String], applicableFlowLevels: [String] = ["大", "中", "小"]) {
        self.id = id
        self.name = name
        self.category = category
        self.nutrients = nutrients
        self.benefit = benefit
        self.howToEat = howToEat
        self.iconEmoji = iconEmoji
        self.applicablePhases = applicablePhases
        self.applicableFlowLevels = applicableFlowLevels
    }
}

extension FoodItem {
    /// 使用稳定 SF Symbol，避免部分环境下 emoji 缺字形。
    var iconSymbolName: String {
        if name.contains("鱼") || name.contains("虾") {
            return "fish.fill"
        }
        if name.contains("蛋") {
            return "oval.fill"
        }
        if name.contains("牛奶") || name.contains("茶") {
            return "cup.and.saucer.fill"
        }
        if name.contains("菠菜") || name.contains("西兰花") || name.contains("黄瓜") || name.contains("木耳") {
            return "leaf.fill"
        }
        if name.contains("香蕉") {
            return "moon.fill"
        }
        if name.contains("豆") {
            return "square.grid.2x2.fill"
        }
        if name.contains("牛肉") || name.contains("鸡胸") || name.contains("猪肝") || name.contains("鸭血") {
            return "fork.knife"
        }
        if name.contains("百合") || name.contains("莲子") || name.contains("酸枣仁") {
            return "star.fill"
        }
        if name.contains("红糖") || name.contains("生姜") || name.contains("桂圆") || name.contains("当归") || name.contains("艾叶") {
            return "sun.min.fill"
        }
        if name.contains("芝士") || name.contains("小鱼干") || name.contains("虾皮") {
            return "leaf"
        }
        if name.contains("燕麦") || name.contains("苹果") || name.contains("魔芋") {
            return "flame"
        }
        return category.iconName
    }
}

// MARK: - 饮食知识库
struct DietKnowledgeBase {
    
    // MARK: - 所有食物数据
    static let allFoods: [FoodItem] = ironRichFoods + highProteinFoods + calmingFoods + warmingFoods + highCalciumFoods + fatLossFoods
    
    // MARK: - 补铁类食物
    static let ironRichFoods: [FoodItem] = [
        FoodItem(
            name: "黑木耳",
            category: .ironRich,
            nutrients: "铁含量高达97.4mg/100g，维生素K、膳食纤维",
            benefit: "补血养血，被誉为「素中之王」，铁含量是猪肝的7倍",
            howToEat: "凉拌、炒菜或炖汤，每日15-20g干品即可，需泡发后食用",
            iconEmoji: "🍄",
            applicablePhases: ["经期", "卵泡期", "黄体期"],
            applicableFlowLevels: ["大", "中"]
        ),
        FoodItem(
            name: "猪肝",
            category: .ironRich,
            nutrients: "血红素铁22.6mg/100g，维生素A、B族维生素",
            benefit: "补血效果显著，血红素铁吸收率高达20-30%",
            howToEat: "爆炒或做汤，每周1-2次，每次50-80g，不宜过多",
            iconEmoji: "🥩",
            applicablePhases: ["经期", "卵泡期"],
            applicableFlowLevels: ["大"]
        ),
        FoodItem(
            name: "菠菜",
            category: .ironRich,
            nutrients: "铁2.9mg/100g，叶酸、维生素C、β胡萝卜素",
            benefit: "补铁同时富含叶酸，适合备孕和经期女性",
            howToEat: "焯水后凉拌或清炒，搭配富含维C的食物促进铁吸收",
            iconEmoji: "🥬",
            applicablePhases: ["经期", "卵泡期", "排卵期", "黄体期"],
            applicableFlowLevels: ["大", "中", "小"]
        ),
        FoodItem(
            name: "红枣",
            category: .ironRich,
            nutrients: "铁2.3mg/100g，维生素C、环磷酸腺苷",
            benefit: "补气养血，安神养颜，中医认为能补中益气",
            howToEat: "每日3-5颗，可泡水、煮粥或直接食用",
            iconEmoji: "🫘",
            applicablePhases: ["经期", "卵泡期", "黄体期"],
            applicableFlowLevels: ["大", "中"]
        ),
        FoodItem(
            name: "鸭血",
            category: .ironRich,
            nutrients: "血红素铁30.5mg/100g，蛋白质、维生素K",
            benefit: "补铁效果极佳，低脂肪高蛋白，适合减肥人群",
            howToEat: "做汤或火锅，每周2-3次，每次100g左右",
            iconEmoji: "🩸",
            applicablePhases: ["经期", "卵泡期"],
            applicableFlowLevels: ["大"]
        ),
        FoodItem(
            name: "瘦牛肉",
            category: .ironRich,
            nutrients: "血红素铁3.3mg/100g，优质蛋白、锌、B12",
            benefit: "补铁补锌，增强免疫力，肌肉修复",
            howToEat: "清炒、炖煮均可，每周2-3次，每次80-100g",
            iconEmoji: "🥩",
            applicablePhases: ["经期", "卵泡期", "排卵期"],
            applicableFlowLevels: ["大", "中"]
        )
    ]
    
    // MARK: - 高蛋白类食物
    static let highProteinFoods: [FoodItem] = [
        FoodItem(
            name: "鸡蛋",
            category: .highProtein,
            nutrients: "蛋白质13g/100g，卵磷脂、维生素A/D/E",
            benefit: "完全蛋白，氨基酸配比最接近人体需求",
            howToEat: "水煮、蒸蛋、炒蛋均可，每日1-2个",
            iconEmoji: "🥚",
            applicablePhases: ["卵泡期", "排卵期", "黄体期"]
        ),
        FoodItem(
            name: "鸡胸肉",
            category: .highProtein,
            nutrients: "蛋白质24g/100g，低脂肪，B族维生素",
            benefit: "高蛋白低脂肪，减脂增肌首选",
            howToEat: "水煮、清蒸或少油煎，每日100-150g",
            iconEmoji: "🍗",
            applicablePhases: ["卵泡期", "排卵期"]
        ),
        FoodItem(
            name: "三文鱼",
            category: .highProtein,
            nutrients: "蛋白质20g/100g，Omega-3脂肪酸、维生素D",
            benefit: "优质蛋白+健康脂肪，抗炎护心护脑",
            howToEat: "生食、煎或烤，每周2-3次，每次80-100g",
            iconEmoji: "🐟",
            applicablePhases: ["卵泡期", "排卵期", "黄体期"]
        ),
        FoodItem(
            name: "豆腐",
            category: .highProtein,
            nutrients: "蛋白质8g/100g，大豆异黄酮、钙",
            benefit: "植物蛋白，含大豆异黄酮调节内分泌",
            howToEat: "炖汤、凉拌、红烧均可，每日100-200g",
            iconEmoji: "🧈",
            applicablePhases: ["卵泡期", "排卵期", "黄体期"]
        ),
        FoodItem(
            name: "虾",
            category: .highProtein,
            nutrients: "蛋白质18g/100g，锌、硒、虾青素",
            benefit: "低脂高蛋白，富含抗氧化成分",
            howToEat: "白灼、清蒸最佳，每周2-3次，每次100g",
            iconEmoji: "🦐",
            applicablePhases: ["卵泡期", "排卵期"]
        ),
        FoodItem(
            name: "牛奶",
            category: .highProtein,
            nutrients: "蛋白质3.2g/100ml，钙、维生素D、乳糖",
            benefit: "优质蛋白+钙的良好来源，促进睡眠",
            howToEat: "每日250-500ml，可温热饮用",
            iconEmoji: "🥛",
            applicablePhases: ["卵泡期", "排卵期", "黄体期"]
        )
    ]
    
    // MARK: - 安神类食物
    static let calmingFoods: [FoodItem] = [
        FoodItem(
            name: "百合",
            category: .calming,
            nutrients: "秋水仙碱、蛋白质、淀粉、微量元素",
            benefit: "润肺止咳，清心安神，改善睡眠质量",
            howToEat: "煮粥、煲汤或与莲子同煮，每次10-15g",
            iconEmoji: "🌸",
            applicablePhases: ["黄体期", "经期"]
        ),
        FoodItem(
            name: "莲子",
            category: .calming,
            nutrients: "蛋白质、淀粉、磷脂、生物碱",
            benefit: "养心安神，健脾益肾，缓解心烦失眠",
            howToEat: "银耳莲子羹、莲子粥，每次15-20g",
            iconEmoji: "🪷",
            applicablePhases: ["黄体期", "经期"]
        ),
        FoodItem(
            name: "酸枣仁",
            category: .calming,
            nutrients: "皂苷、黄酮、脂肪油、维生素C",
            benefit: "养肝宁心，安神助眠，中医安神名药",
            howToEat: "泡茶或煮水，睡前1小时饮用，每次10g",
            iconEmoji: "🫒",
            applicablePhases: ["黄体期"]
        ),
        FoodItem(
            name: "温牛奶",
            category: .calming,
            nutrients: "色氨酸、钙、镁、维生素B族",
            benefit: "色氨酸转化为血清素和褪黑素，促进睡眠",
            howToEat: "睡前30分钟温热饮用，200-250ml",
            iconEmoji: "🥛",
            applicablePhases: ["黄体期", "经期"]
        ),
        FoodItem(
            name: "香蕉",
            category: .calming,
            nutrients: "色氨酸、维生素B6、镁、钾",
            benefit: "天然「安眠药」，缓解焦虑和压力",
            howToEat: "直接食用，每日1-2根，晚间食用更佳",
            iconEmoji: "🍌",
            applicablePhases: ["黄体期", "经期"]
        ),
        FoodItem(
            name: "核桃",
            category: .calming,
            nutrients: "Omega-3、褪黑素、维生素E、锌",
            benefit: "补脑安神，改善睡眠，抗氧化",
            howToEat: "每日2-3个，可加入牛奶或酸奶中",
            iconEmoji: "🌰",
            applicablePhases: ["黄体期", "排卵期"]
        )
    ]
    
    // MARK: - 暖宫类食物
    static let warmingFoods: [FoodItem] = [
        FoodItem(
            name: "红糖",
            category: .warming,
            nutrients: "蔗糖、铁、钙、锰、锌",
            benefit: "温经散寒，活血化瘀，缓解经期不适",
            howToEat: "冲水或煮姜茶，经期每日1-2杯",
            iconEmoji: "🧊",
            applicablePhases: ["经期", "黄体期"],
            applicableFlowLevels: ["小", "中"]
        ),
        FoodItem(
            name: "生姜",
            category: .warming,
            nutrients: "姜辣素、姜烯酚、维生素C、镁",
            benefit: "温中散寒，促进血液循环，缓解痛经",
            howToEat: "切片泡水或煮红糖姜茶，每日3-5片",
            iconEmoji: "🫚",
            applicablePhases: ["经期", "黄体期"],
            applicableFlowLevels: ["小", "中"]
        ),
        FoodItem(
            name: "桂圆",
            category: .warming,
            nutrients: "葡萄糖、蛋白质、铁、维生素A/B",
            benefit: "补血安神，温补心脾，改善气血不足",
            howToEat: "煮汤或泡茶，每日5-8颗，经期适量",
            iconEmoji: "🫐",
            applicablePhases: ["经期", "卵泡期", "黄体期"],
            applicableFlowLevels: ["小"]
        ),
        FoodItem(
            name: "红枣",
            category: .warming,
            nutrients: "铁、维生素C、环磷酸腺苷、黄酮",
            benefit: "补气养血，温中益气，美容养颜",
            howToEat: "泡水或煮粥，每日3-5颗",
            iconEmoji: "🫘",
            applicablePhases: ["经期", "卵泡期", "黄体期"],
            applicableFlowLevels: ["小", "中"]
        ),
        FoodItem(
            name: "当归",
            category: .warming,
            nutrients: "当归多糖、阿魏酸、挥发油",
            benefit: "补血活血，调经止痛，中医妇科圣药",
            howToEat: "炖鸡汤或泡茶，每次5-10g，经期前后食用",
            iconEmoji: "🌿",
            applicablePhases: ["卵泡期", "黄体期"],
            applicableFlowLevels: ["小"]
        ),
        FoodItem(
            name: "艾叶泡脚",
            category: .warming,
            nutrients: "挥发油、黄酮、桉叶素",
            benefit: "温经止血，散寒止痛，促进下肢血液循环",
            howToEat: "艾叶煮水泡脚，每晚15-20分钟，水温40°C左右",
            iconEmoji: "🦶",
            applicablePhases: ["经期", "黄体期"],
            applicableFlowLevels: ["小", "中"]
        )
    ]
    
    // MARK: - 高钙类食物
    static let highCalciumFoods: [FoodItem] = [
        FoodItem(
            name: "牛奶",
            category: .highCalcium,
            nutrients: "钙104mg/100ml，蛋白质、维生素D",
            benefit: "钙的最佳食物来源，吸收率高达32%",
            howToEat: "每日250-500ml，可温热饮用",
            iconEmoji: "🥛",
            applicablePhases: ["卵泡期", "排卵期", "黄体期"]
        ),
        FoodItem(
            name: "芝士",
            category: .highCalcium,
            nutrients: "钙799mg/100g，蛋白质、维生素A/B12",
            benefit: "浓缩的钙库，少量即可补充足量钙质",
            howToEat: "搭配面包、沙拉，每日20-30g",
            iconEmoji: "🧀",
            applicablePhases: ["卵泡期", "排卵期"]
        ),
        FoodItem(
            name: "小鱼干",
            category: .highCalcium,
            nutrients: "钙991mg/100g，蛋白质、DHA、锌",
            benefit: "连骨食用补钙效果极佳，同时补充蛋白质",
            howToEat: "直接食用或煮汤，每周2-3次，每次20-30g",
            iconEmoji: "🐟",
            applicablePhases: ["卵泡期", "排卵期", "黄体期"]
        ),
        FoodItem(
            name: "豆腐",
            category: .highCalcium,
            nutrients: "钙164mg/100g，蛋白质、大豆异黄酮",
            benefit: "植物性钙源，同时含有调节激素的异黄酮",
            howToEat: "炖汤、凉拌均可，每日100-200g",
            iconEmoji: "🧈",
            applicablePhases: ["卵泡期", "排卵期", "黄体期"]
        ),
        FoodItem(
            name: "西兰花",
            category: .highCalcium,
            nutrients: "钙67mg/100g，维生素C/K、叶酸、纤维",
            benefit: "蔬菜中的补钙能手，同时富含抗癌成分",
            howToEat: "清炒或水煮，每日100-150g",
            iconEmoji: "🥦",
            applicablePhases: ["卵泡期", "排卵期", "黄体期"]
        ),
        FoodItem(
            name: "虾皮",
            category: .highCalcium,
            nutrients: "钙991mg/100g，蛋白质、镁、磷",
            benefit: "钙含量极高，少量即可显著补钙",
            howToEat: "炒菜、煮汤调味用，每日5-10g",
            iconEmoji: "🦐",
            applicablePhases: ["卵泡期", "排卵期", "黄体期"]
        )
    ]
    
    // MARK: - 减脂类食物
    static let fatLossFoods: [FoodItem] = [
        FoodItem(
            name: "鸡胸肉",
            category: .fatLoss,
            nutrients: "蛋白质24g/100g，脂肪1.9g，B族维生素",
            benefit: "高蛋白低脂肪，增肌减脂首选",
            howToEat: "水煮或少油煎，每日100-150g",
            iconEmoji: "🍗",
            applicablePhases: ["卵泡期", "排卵期"]
        ),
        FoodItem(
            name: "西兰花",
            category: .fatLoss,
            nutrients: "热量34kcal/100g，纤维素、维生素C",
            benefit: "低热量高纤维，增强饱腹感，促进代谢",
            howToEat: "水煮或清炒，每餐100-150g",
            iconEmoji: "🥦",
            applicablePhases: ["卵泡期", "排卵期"]
        ),
        FoodItem(
            name: "黄瓜",
            category: .fatLoss,
            nutrients: "热量15kcal/100g，水分96%，维生素K",
            benefit: "超低热量，补水利尿，清热解毒",
            howToEat: "生吃或凉拌，可作为零食，不限量",
            iconEmoji: "🥒",
            applicablePhases: ["卵泡期", "排卵期", "黄体期"]
        ),
        FoodItem(
            name: "燕麦",
            category: .fatLoss,
            nutrients: "β葡聚糖、蛋白质、膳食纤维、镁",
            benefit: "低GI主食，稳定血糖，增强饱腹感",
            howToEat: "煮粥或泡牛奶，每餐30-50g干燕麦",
            iconEmoji: "🥣",
            applicablePhases: ["卵泡期", "排卵期", "黄体期"]
        ),
        FoodItem(
            name: "苹果",
            category: .fatLoss,
            nutrients: "热量52kcal/100g，果胶、维生素C、钾",
            benefit: "果胶促进肠道蠕动，帮助排毒瘦身",
            howToEat: "饭前食用增强饱腹感，每日1-2个",
            iconEmoji: "🍎",
            applicablePhases: ["卵泡期", "排卵期", "黄体期"]
        ),
        FoodItem(
            name: "魔芋",
            category: .fatLoss,
            nutrients: "热量5kcal/100g，葡甘聚糖、纤维素",
            benefit: "近乎零热量，超强饱腹感，通便排毒",
            howToEat: "凉拌或炒菜，可替代主食，每餐100-200g",
            iconEmoji: "🍜",
            applicablePhases: ["卵泡期", "排卵期"]
        )
    ]
    
    // MARK: - 按分类获取食物
    static func foods(for category: FoodCategory) -> [FoodItem] {
        switch category {
        case .ironRich: return ironRichFoods
        case .highProtein: return highProteinFoods
        case .calming: return calmingFoods
        case .warming: return warmingFoods
        case .highCalcium: return highCalciumFoods
        case .fatLoss: return fatLossFoods
        }
    }
    
    // MARK: - 按阶段筛选食物
    static func foods(forPhase phase: String) -> [FoodItem] {
        return allFoods.filter { $0.applicablePhases.contains(phase) }
    }
    
    // MARK: - 按分类和阶段筛选食物
    static func foods(for category: FoodCategory, phase: String) -> [FoodItem] {
        return foods(for: category).filter { $0.applicablePhases.contains(phase) }
    }
    
    // MARK: - 按阶段和经量等级筛选食物
    static func foods(forPhase phase: String, flowLevel: String) -> [FoodItem] {
        return allFoods.filter { $0.applicablePhases.contains(phase) && $0.applicableFlowLevels.contains(flowLevel) }
    }
    
    // MARK: - 按分类、阶段和经量等级筛选食物
    static func foods(for category: FoodCategory, phase: String, flowLevel: String) -> [FoodItem] {
        return foods(for: category).filter { $0.applicablePhases.contains(phase) && $0.applicableFlowLevels.contains(flowLevel) }
    }
}
