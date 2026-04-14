import Foundation
import SwiftData

/// 周报总结模型
/// 记录用户每周的活动统计和个性化建议
@Model
class WeeklySummary {
    /// 周开始日期
    var weekStartDate: Date
    
    /// 周结束日期
    var weekEndDate: Date
    
    /// 加班天数
    var overtimeDays: Int
    
    /// 总加班时长（小时）
    var totalOvertimeHours: Double
    
    /// 运动天数
    var exerciseDays: Int
    
    /// 总运动时长（小时）
    var totalExerciseHours: Double
    
    /// 平均睡眠质量（1-5）
    var avgSleepQuality: Double
    
    /// 连续失眠天数
    var consecutiveInsomniaDays: Int
    
    /// 疲劳等级：轻度 / 中度 / 重度
    var fatigueLevel: String
    
    /// 个性化建议列表
    var suggestions: [String]
    
    /// 鼓励语
    var encouragement: String
    
    /// 创建时间
    var createdAt: Date
    
    init(
        weekStartDate: Date,
        weekEndDate: Date,
        overtimeDays: Int = 0,
        totalOvertimeHours: Double = 0,
        exerciseDays: Int = 0,
        totalExerciseHours: Double = 0,
        avgSleepQuality: Double = 3.0,
        consecutiveInsomniaDays: Int = 0,
        fatigueLevel: String = "轻度",
        suggestions: [String] = [],
        encouragement: String = "",
        createdAt: Date = Date()
    ) {
        self.weekStartDate = weekStartDate
        self.weekEndDate = weekEndDate
        self.overtimeDays = overtimeDays
        self.totalOvertimeHours = totalOvertimeHours
        self.exerciseDays = exerciseDays
        self.totalExerciseHours = totalExerciseHours
        self.avgSleepQuality = avgSleepQuality
        self.consecutiveInsomniaDays = consecutiveInsomniaDays
        self.fatigueLevel = fatigueLevel
        self.suggestions = suggestions
        self.encouragement = encouragement
        self.createdAt = createdAt
    }
}

// MARK: - 疲劳等级枚举
enum FatigueLevel: String, CaseIterable {
    case light = "轻度"
    case moderate = "中度"
    case severe = "重度"
    
    /// 对应颜色
    var colorHex: String {
        switch self {
        case .light: return "81C784"    // 绿色
        case .moderate: return "FFB74D" // 橙色
        case .severe: return "FF6B6B"   // 红色
        }
    }
    
    /// 表情符号
    var emoji: String {
        switch self {
        case .light: return "😊"
        case .moderate: return "😓"
        case .severe: return "😵"
        }
    }
}

// MARK: - 睡眠质量显示
extension WeeklySummary {
    /// 睡眠质量表情
    var sleepQualityEmoji: String {
        switch avgSleepQuality {
        case 1..<2: return "😴"  // 很好
        case 2..<3: return "😌"  // 还行
        case 3..<4: return "😐"  // 一般
        case 4..<5: return "😩"  // 不好
        default: return "😵"     // 失眠
        }
    }
    
    /// 睡眠质量描述
    var sleepQualityDescription: String {
        switch avgSleepQuality {
        case 1..<2: return "很好"
        case 2..<3: return "还行"
        case 3..<4: return "一般"
        case 4..<5: return "不好"
        default: return "失眠"
        }
    }
    
    /// 疲劳等级枚举值
    var fatigueLevelEnum: FatigueLevel {
        return FatigueLevel(rawValue: fatigueLevel) ?? .light
    }
    
    /// 日期范围描述
    var dateRangeDescription: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "M月d日"
        return "\(formatter.string(from: weekStartDate)) - \(formatter.string(from: weekEndDate))"
    }
}
