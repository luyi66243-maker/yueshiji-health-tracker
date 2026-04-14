import Foundation
import SwiftData
import Observation

/// 活动打卡视图模型
/// 管理每日活动记录的查询和保存
@Observable
class ActivityViewModel {
    
    // MARK: - 查询方法
    
    /// 获取今日活动记录
    /// - Parameter activities: 所有活动记录
    /// - Returns: 今日的活动记录（如果存在）
    func todayActivity(from activities: [DailyActivity]) -> DailyActivity? {
        let today = Date().startOfDay
        return activities.first { $0.date.startOfDay == today }
    }
    
    /// 获取本周活动记录
    /// - Parameter activities: 所有活动记录
    /// - Returns: 本周的活动记录列表
    func weekActivities(from activities: [DailyActivity]) -> [DailyActivity] {
        let calendar = Calendar.current
        let today = Date()
        guard let weekStart = calendar.date(from: calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: today)) else {
            return []
        }
        let weekEnd = calendar.date(byAdding: .day, value: 7, to: weekStart) ?? today
        
        return activities.filter { activity in
            activity.date >= weekStart && activity.date < weekEnd
        }
    }
    
    /// 获取昨日活动记录
    /// - Parameter activities: 所有活动记录
    /// - Returns: 昨日的活动记录（如果存在）
    func yesterdayActivity(from activities: [DailyActivity]) -> DailyActivity? {
        let yesterday = Date().addDays(-1).startOfDay
        return activities.first { $0.date.startOfDay == yesterday }
    }
    
    // MARK: - 保存方法
    
    /// 保存活动记录
    /// - Parameters:
    ///   - date: 日期
    ///   - activities: 活动列表
    ///   - exerciseHours: 运动时长
    ///   - sleepQuality: 睡眠质量
    ///   - hasSleepIssue: 是否失眠
    ///   - overtimeHours: 加班时长
    ///   - notes: 备注
    ///   - modelContext: SwiftData 上下文
    func saveActivity(
        date: Date,
        activities: [String],
        exerciseHours: Double?,
        sleepQuality: Int?,
        hasSleepIssue: Bool,
        overtimeHours: Double?,
        notes: String?,
        modelContext: ModelContext
    ) {
        // 先查找是否存在当日记录
        let targetDate = date.startOfDay
        let descriptor = FetchDescriptor<DailyActivity>(
            predicate: #Predicate { activity in
                activity.date >= targetDate
            }
        )
        
        do {
            let existingActivities = try modelContext.fetch(descriptor)
            let existingActivity = existingActivities.first { $0.date.startOfDay == targetDate }
            
            if let existing = existingActivity {
                // 更新现有记录
                existing.activities = activities
                existing.exerciseHours = exerciseHours
                existing.sleepQuality = sleepQuality
                existing.hasSleepIssue = hasSleepIssue
                existing.overtimeHours = overtimeHours
                existing.notes = notes
            } else {
                // 创建新记录
                let newActivity = DailyActivity(
                    date: targetDate,
                    activities: activities,
                    exerciseHours: exerciseHours,
                    sleepQuality: sleepQuality,
                    hasSleepIssue: hasSleepIssue,
                    overtimeHours: overtimeHours,
                    notes: notes
                )
                modelContext.insert(newActivity)
            }
            
            try modelContext.save()
        } catch {
            print("保存活动记录失败: \(error)")
        }
    }
    
    // MARK: - 统计方法
    
    /// 统计本周加班天数
    /// - Parameter activities: 所有活动记录
    /// - Returns: 本周加班的天数
    func weekOvertimeDays(from activities: [DailyActivity]) -> Int {
        let weekActivities = weekActivities(from: activities)
        return weekActivities.filter { activity in
            activity.activities.contains(ActivityOption.overtime.rawValue) ||
            (activity.overtimeHours ?? 0) > 0
        }.count
    }
    
    /// 统计本周运动天数
    /// - Parameter activities: 所有活动记录
    /// - Returns: 本周运动的天数
    func weekExerciseDays(from activities: [DailyActivity]) -> Int {
        let weekActivities = weekActivities(from: activities)
        return weekActivities.filter { activity in
            activity.activities.contains(ActivityOption.exercise.rawValue) ||
            activity.activities.contains(ActivityOption.walking.rawValue) ||
            (activity.exerciseHours ?? 0) > 0
        }.count
    }
    
    /// 统计连续失眠天数
    /// - Parameter activities: 所有活动记录（需要按日期降序排列）
    /// - Returns: 连续失眠的天数
    func consecutiveInsomniaDays(from activities: [DailyActivity]) -> Int {
        let sortedActivities = activities.sorted { $0.date > $1.date }
        var consecutiveDays = 0
        var currentDate = Date().startOfDay
        
        for activity in sortedActivities {
            // 检查是否是连续的日期
            if activity.date.startOfDay == currentDate || activity.date.startOfDay == currentDate.addDays(-1) {
                if activity.hasSleepIssue || activity.sleepQuality == SleepQuality.insomnia.rawValue {
                    consecutiveDays += 1
                    currentDate = activity.date.startOfDay.addDays(-1)
                } else {
                    break
                }
            } else if activity.date < currentDate.addDays(-1) {
                // 如果有空缺日期，中断连续计数
                break
            }
        }
        
        return consecutiveDays
    }
    
    /// 检查昨天是否运动了
    /// - Parameter activities: 所有活动记录
    /// - Returns: 昨天是否有运动记录
    func didExerciseYesterday(from activities: [DailyActivity]) -> Bool {
        guard let yesterday = yesterdayActivity(from: activities) else {
            return false
        }
        
        // 检查是否选择了运动相关活动
        let hasExerciseActivity = yesterday.activities.contains(ActivityOption.exercise.rawValue) ||
                                  yesterday.activities.contains(ActivityOption.walking.rawValue)
        
        // 但没有记录运动时长
        let noExerciseHours = yesterday.exerciseHours == nil || yesterday.exerciseHours == 0
        
        return hasExerciseActivity && noExerciseHours
    }
    
    /// 获取本周运动总时长
    /// - Parameter activities: 所有活动记录
    /// - Returns: 本周运动总时长（小时）
    func weekTotalExerciseHours(from activities: [DailyActivity]) -> Double {
        let weekActivities = weekActivities(from: activities)
        return weekActivities.compactMap { $0.exerciseHours }.reduce(0, +)
    }
    
    /// 获取本周加班总时长
    /// - Parameter activities: 所有活动记录
    /// - Returns: 本周加班总时长（小时）
    func weekTotalOvertimeHours(from activities: [DailyActivity]) -> Double {
        let weekActivities = weekActivities(from: activities)
        return weekActivities.compactMap { $0.overtimeHours }.reduce(0, +)
    }
    
    /// 获取本周平均睡眠质量
    /// - Parameter activities: 所有活动记录
    /// - Returns: 本周平均睡眠质量（1-5）
    func weekAverageSleepQuality(from activities: [DailyActivity]) -> Double? {
        let weekActivities = weekActivities(from: activities)
        let sleepQualities = weekActivities.compactMap { $0.sleepQuality }
        
        guard !sleepQualities.isEmpty else { return nil }
        
        return Double(sleepQualities.reduce(0, +)) / Double(sleepQualities.count)
    }
}
