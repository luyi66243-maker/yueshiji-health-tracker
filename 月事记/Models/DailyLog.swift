import Foundation
import SwiftData

/// 每日记录模型
/// 记录用户每天的心情、症状等信息
@Model
class DailyLog {
    /// 记录日期
    var date: Date
    
    /// 心情评分 1-5
    var moodScore: Int
    
    /// 症状列表
    var symptoms: [String]
    
    /// 备注
    var notes: String?
    
    /// 经量（经期时记录）
    var flowLevel: String?
    
    /// 创建时间
    var createdAt: Date
    
    init(
        date: Date = Date(),
        moodScore: Int = 3,
        symptoms: [String] = [],
        notes: String? = nil,
        flowLevel: String? = nil,
        createdAt: Date = Date()
    ) {
        self.date = date
        self.moodScore = moodScore
        self.symptoms = symptoms
        self.notes = notes
        self.flowLevel = flowLevel
        self.createdAt = createdAt
    }
    
    /// 是否为经期日
    var isPeriodDay: Bool {
        return flowLevel != nil
    }
}

// MARK: - 心情等级枚举
enum MoodLevel: Int, CaseIterable {
    case veryBad = 1
    case bad = 2
    case normal = 3
    case good = 4
    case veryGood = 5
    
    var icon: String {
        switch self {
        case .veryBad: return "😢"
        case .bad: return "😔"
        case .normal: return "😐"
        case .good: return "😊"
        case .veryGood: return "😄"
        }
    }
    
    var description: String {
        switch self {
        case .veryBad: return "很差"
        case .bad: return "不太好"
        case .normal: return "一般"
        case .good: return "不错"
        case .veryGood: return "很好"
        }
    }
    
    var color: String {
        switch self {
        case .veryBad: return "periodRed"
        case .bad: return "coralAccent"
        case .normal: return "lavender"
        case .good: return "follicularGreen"
        case .veryGood: return "primaryPink"
        }
    }
}

// MARK: - 每日症状枚举（扩展自周期症状）
enum DailySymptom: String, CaseIterable {
    // 身体症状
    case headache = "头痛"
    case fatigue = "疲劳"
    case bloating = "腹胀"
    case backache = "腰酸"
    case cramps = "腹痛"
    case breastTenderness = "乳房胀痛"
    case nausea = "恶心"
    case dizziness = "头晕"
    case hotFlashes = "潮热"
    case chills = "怕冷"
    
    // 情绪症状
    case anxiety = "焦虑"
    case irritability = "易怒"
    case depression = "情绪低落"
    case moodSwings = "情绪波动"
    
    // 其他
    case insomnia = "失眠"
    case acne = "长痘"
    case appetiteIncrease = "食欲增加"
    case appetiteDecrease = "食欲下降"
    case cravings = "想吃甜食"
    
    var category: SymptomCategory {
        switch self {
        case .headache, .fatigue, .bloating, .backache, .cramps,
             .breastTenderness, .nausea, .dizziness, .hotFlashes, .chills:
            return .physical
        case .anxiety, .irritability, .depression, .moodSwings:
            return .emotional
        case .insomnia, .acne, .appetiteIncrease, .appetiteDecrease, .cravings:
            return .other
        }
    }
    
    var icon: String {
        switch self {
        case .headache: return "brain.head.profile"
        case .fatigue: return "battery.25"
        case .bloating: return "circle.fill"
        case .backache: return "figure.stand"
        case .cramps: return "bolt.fill"
        case .breastTenderness: return "heart.fill"
        case .nausea: return "tornado"
        case .dizziness: return "sparkles"
        case .hotFlashes: return "flame.fill"
        case .chills: return "snowflake"
        case .anxiety: return "exclamationmark.triangle.fill"
        case .irritability: return "flame"
        case .depression: return "cloud.rain.fill"
        case .moodSwings: return "theatermasks.fill"
        case .insomnia: return "moon.zzz.fill"
        case .acne: return "face.smiling"
        case .appetiteIncrease: return "fork.knife"
        case .appetiteDecrease: return "fork.knife"
        case .cravings: return "birthday.cake.fill"
        }
    }
}

// MARK: - 症状分类枚举
enum SymptomCategory: String, CaseIterable {
    case physical = "身体症状"
    case emotional = "情绪症状"
    case other = "其他"
}
