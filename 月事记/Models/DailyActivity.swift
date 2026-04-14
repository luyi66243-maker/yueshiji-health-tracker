import Foundation
import SwiftData

/// 每日活动打卡记录模型
/// 记录用户每天的活动、运动、睡眠等信息
@Model
class DailyActivity {
    /// 打卡日期
    var date: Date
    
    /// 当日活动列表（如：["加班工作", "出去运动", ...]）
    var activities: [String]
    
    /// 运动时长（小时）
    var exerciseHours: Double?
    
    /// 昨晚睡眠质量（1-5，对应：很好、还行、一般、不好、失眠）
    var sleepQuality: Int?
    
    /// 失眠标记
    var hasSleepIssue: Bool
    
    /// 加班时长（小时）
    var overtimeHours: Double?
    
    /// 备注
    var notes: String?
    
    /// 创建时间
    var createdAt: Date
    
    init(
        date: Date = Date(),
        activities: [String] = [],
        exerciseHours: Double? = nil,
        sleepQuality: Int? = nil,
        hasSleepIssue: Bool = false,
        overtimeHours: Double? = nil,
        notes: String? = nil,
        createdAt: Date = Date()
    ) {
        self.date = date
        self.activities = activities
        self.exerciseHours = exerciseHours
        self.sleepQuality = sleepQuality
        self.hasSleepIssue = hasSleepIssue
        self.overtimeHours = overtimeHours
        self.notes = notes
        self.createdAt = createdAt
    }
}

// MARK: - 活动选项枚举
enum ActivityOption: String, CaseIterable, Identifiable {
    case overtime = "加班工作"
    case normalOff = "正常下班"
    case exercise = "出去运动"
    case diningOut = "和朋友聚餐"
    case restAtHome = "在家休息"
    case watchTV = "追剧看电影"
    case cooking = "做饭下厨"
    case shopping = "逛街购物"
    case studying = "学习充电"
    case housework = "做家务"
    case walking = "户外散步"
    case other = "其他"
    
    var id: String { rawValue }
    
    var emoji: String {
        switch self {
        case .overtime: return "💼"
        case .normalOff: return "🏠"
        case .exercise: return "🏃‍♀️"
        case .diningOut: return "🍽️"
        case .restAtHome: return "🛋️"
        case .watchTV: return "📺"
        case .cooking: return "👩‍🍳"
        case .shopping: return "🛍️"
        case .studying: return "📚"
        case .housework: return "🧹"
        case .walking: return "🌳"
        case .other: return "✨"
        }
    }
    
    var displayText: String {
        return "\(emoji) \(rawValue)"
    }
}

// MARK: - 睡眠质量枚举
enum SleepQuality: Int, CaseIterable, Identifiable {
    case excellent = 1  // 很好
    case good = 2       // 还行
    case fair = 3       // 一般
    case poor = 4       // 不好
    case insomnia = 5   // 失眠
    
    var id: Int { rawValue }
    
    var emoji: String {
        switch self {
        case .excellent: return "😊"
        case .good: return "😌"
        case .fair: return "😐"
        case .poor: return "😔"
        case .insomnia: return "😵"
        }
    }
    
    var description: String {
        switch self {
        case .excellent: return "超棒的"
        case .good: return "还不错"
        case .fair: return "一般般"
        case .poor: return "不太好"
        case .insomnia: return "失眠啦"
        }
    }
    
    /// 是否算作失眠
    var isInsomnia: Bool {
        return self == .insomnia
    }
}
