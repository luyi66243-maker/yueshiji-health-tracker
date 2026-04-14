import Foundation
import SwiftData

/// 周报生成引擎
/// 负责分析用户一周的活动数据，生成个性化周报和建议
class WeeklySummaryEngine {
    
    // MARK: - 生成周报
    
    /// 生成本周周报
    /// - Parameters:
    ///   - activities: 本周的活动记录
    ///   - profile: 用户档案
    /// - Returns: 周报总结
    static func generateSummary(activities: [DailyActivity], profile: UserProfile) -> WeeklySummary {
        let calendar = Calendar.current
        let today = Date()
        
        // 计算本周开始和结束日期
        let weekStart = calendar.date(from: calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: today)) ?? today
        let weekEnd = calendar.date(byAdding: .day, value: 6, to: weekStart) ?? today
        
        // 统计加班数据
        let overtimeDays = countOvertimeDays(activities: activities)
        let totalOvertimeHours = calculateTotalOvertimeHours(activities: activities)
        
        // 统计运动数据
        let exerciseDays = countExerciseDays(activities: activities)
        let totalExerciseHours = calculateTotalExerciseHours(activities: activities)
        
        // 统计睡眠数据
        let avgSleepQuality = calculateAverageSleepQuality(activities: activities)
        let consecutiveInsomniaDays = countConsecutiveInsomniaDays(activities: activities)
        
        // 分析疲劳等级
        let fatigueLevel = analyzeFatigueLevel(
            overtimeDays: overtimeDays,
            totalOvertimeHours: totalOvertimeHours,
            avgSleepQuality: avgSleepQuality
        )
        
        // 生成个性化建议
        let suggestions = generateSuggestions(
            overtimeDays: overtimeDays,
            exerciseDays: exerciseDays,
            consecutiveInsomniaDays: consecutiveInsomniaDays,
            avgSleepQuality: avgSleepQuality,
            workType: profile.workType,
            regionType: profile.regionType
        )
        
        // 生成鼓励语
        let encouragement = generateEncouragement(
            fatigueLevel: fatigueLevel,
            exerciseDays: exerciseDays
        )
        
        return WeeklySummary(
            weekStartDate: weekStart,
            weekEndDate: weekEnd,
            overtimeDays: overtimeDays,
            totalOvertimeHours: totalOvertimeHours,
            exerciseDays: exerciseDays,
            totalExerciseHours: totalExerciseHours,
            avgSleepQuality: avgSleepQuality,
            consecutiveInsomniaDays: consecutiveInsomniaDays,
            fatigueLevel: fatigueLevel,
            suggestions: suggestions,
            encouragement: encouragement
        )
    }
    
    // MARK: - 疲劳分析
    
    /// 分析疲劳等级
    /// - Parameters:
    ///   - overtimeDays: 加班天数
    ///   - totalOvertimeHours: 总加班时长
    ///   - avgSleepQuality: 平均睡眠质量
    /// - Returns: 疲劳等级描述
    static func analyzeFatigueLevel(
        overtimeDays: Int,
        totalOvertimeHours: Double,
        avgSleepQuality: Double
    ) -> String {
        var fatigueScore = 0
        
        // 加班天数评分
        if overtimeDays >= 5 {
            fatigueScore += 3
        } else if overtimeDays >= 3 {
            fatigueScore += 2
        } else if overtimeDays >= 1 {
            fatigueScore += 1
        }
        
        // 加班时长评分
        if totalOvertimeHours >= 20 {
            fatigueScore += 3
        } else if totalOvertimeHours >= 10 {
            fatigueScore += 2
        } else if totalOvertimeHours >= 5 {
            fatigueScore += 1
        }
        
        // 睡眠质量评分（睡眠质量分数越高，睡得越差）
        if avgSleepQuality >= 4 {
            fatigueScore += 3
        } else if avgSleepQuality >= 3 {
            fatigueScore += 2
        } else if avgSleepQuality >= 2 {
            fatigueScore += 1
        }
        
        // 判断疲劳等级
        if fatigueScore >= 6 {
            return FatigueLevel.severe.rawValue
        } else if fatigueScore >= 3 {
            return FatigueLevel.moderate.rawValue
        } else {
            return FatigueLevel.light.rawValue
        }
    }
    
    // MARK: - 建议生成
    
    /// 生成个性化建议
    static func generateSuggestions(
        overtimeDays: Int,
        exerciseDays: Int,
        consecutiveInsomniaDays: Int,
        avgSleepQuality: Double,
        workType: String,
        regionType: String
    ) -> [String] {
        var suggestions: [String] = []
        
        // 疲劳模式建议（加班>=3天 或 平均睡眠<3，即睡眠质量>3）
        let isFatigued = overtimeDays >= 3 || avgSleepQuality > 3
        
        if isFatigued {
            suggestions.append("你这周真的辛苦了~ 工作很重要，但身体更重要哦")
            suggestions.append("建议今天出去散散步，呼吸新鲜空气，让身心放松一下")
            
            // 久坐办公特殊建议
            if workType == WorkType.sedentary.rawValue {
                suggestions.append("一直坐在电脑前很伤身体，今天可以去公园走走，接触大自然会让心情变好~")
            }
        }
        
        // 运动充足建议（运动>=3天）
        if exerciseDays >= 3 {
            suggestions.append("这周运动做得很棒！你的坚持让人佩服~")
            suggestions.append("今天可以好好休息一下，追追剧、吃点好的犒劳自己")
        }
        
        // 运动不足建议（运动0天）
        if exerciseDays == 0 {
            suggestions.append("这周还没有运动呢~ 今天天气不错，出去走走吧")
            suggestions.append("不用太剧烈，散步20分钟也很棒哦~")
        }
        
        // 长期失眠建议（连续失眠>=14天）
        if consecutiveInsomniaDays >= 14 {
            suggestions.append("你已经失眠有一段时间了，这对身体影响很大")
            suggestions.append("建议找个好中医调理一下，健康的睡眠真的很重要~")
            suggestions.append("爱自己，从好好睡觉开始")
        }
        // 短期失眠建议（连续失眠>=7天 且 <14天）
        else if consecutiveInsomniaDays >= 7 {
            suggestions.append("最近睡得不太好呢~ 试试睡前泡泡脚、喝杯热牛奶")
            suggestions.append("放下手机，让眼睛和大脑休息一下~")
        }
        
        // 地区+疲劳特殊建议
        if isFatigued {
            if regionType == RegionType.north.rawValue {
                suggestions.append("周末可以去泡个澡，放松一下身心~ 热水能缓解一周的疲劳")
                suggestions.append("约朋友一起去洗浴中心，搓个澡聊聊天~")
            } else if regionType == RegionType.south.rawValue {
                suggestions.append("可以去做个按摩或SPA，好好犒劳自己~")
                suggestions.append("找个安静的地方做个足疗，放松一下~")
            }
        }
        
        // 一般状态建议（如果没有其他特殊建议）
        if suggestions.isEmpty || (!isFatigued && exerciseDays > 0 && exerciseDays < 3 && consecutiveInsomniaDays < 7) {
            let generalSuggestions = [
                "今晚可以敷个面膜，放松一下自己~",
                "给自己点些水果吧，补充维C的同时追追剧~",
                "泡杯花茶，看本好书，享受周末时光~"
            ]
            suggestions.append(contentsOf: generalSuggestions)
        }
        
        // 去重并限制数量
        let uniqueSuggestions = Array(Set(suggestions))
        return Array(uniqueSuggestions.prefix(5))
    }
    
    // MARK: - 鼓励语生成
    
    /// 生成鼓励语
    static func generateEncouragement(fatigueLevel: String, exerciseDays: Int) -> String {
        switch fatigueLevel {
        case FatigueLevel.severe.rawValue:
            return "你真的太辛苦了，记住：没有什么比你的健康更重要。好好休息，你值得所有的温柔~"
        case FatigueLevel.moderate.rawValue:
            return "这周你付出了很多，别忘了也给自己充充电哦~ 你已经做得很棒了！"
        default:
            if exerciseDays >= 3 {
                return "你这周的节奏很棒！运动也很规律，继续保持，生活会越来越好的~"
            } else {
                return "你这周的节奏很棒！继续保持，生活会越来越好的~"
            }
        }
    }
    
    // MARK: - 统计辅助方法
    
    /// 统计加班天数
    private static func countOvertimeDays(activities: [DailyActivity]) -> Int {
        return activities.filter { activity in
            activity.activities.contains(ActivityOption.overtime.rawValue) ||
            (activity.overtimeHours ?? 0) > 0
        }.count
    }
    
    /// 计算总加班时长
    private static func calculateTotalOvertimeHours(activities: [DailyActivity]) -> Double {
        return activities.compactMap { $0.overtimeHours }.reduce(0, +)
    }
    
    /// 统计运动天数
    private static func countExerciseDays(activities: [DailyActivity]) -> Int {
        return activities.filter { activity in
            activity.activities.contains(ActivityOption.exercise.rawValue) ||
            activity.activities.contains(ActivityOption.walking.rawValue) ||
            (activity.exerciseHours ?? 0) > 0
        }.count
    }
    
    /// 计算总运动时长
    private static func calculateTotalExerciseHours(activities: [DailyActivity]) -> Double {
        return activities.compactMap { $0.exerciseHours }.reduce(0, +)
    }
    
    /// 计算平均睡眠质量
    private static func calculateAverageSleepQuality(activities: [DailyActivity]) -> Double {
        let sleepQualities = activities.compactMap { $0.sleepQuality }
        guard !sleepQualities.isEmpty else { return 3.0 } // 默认一般
        return Double(sleepQualities.reduce(0, +)) / Double(sleepQualities.count)
    }
    
    /// 统计连续失眠天数
    private static func countConsecutiveInsomniaDays(activities: [DailyActivity]) -> Int {
        let viewModel = ActivityViewModel()
        return viewModel.consecutiveInsomniaDays(from: activities)
    }
}
