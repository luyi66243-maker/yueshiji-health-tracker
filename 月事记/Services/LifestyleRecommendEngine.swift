import Foundation
import SwiftUI

/// 生活建议类别
enum AdviceCategory: String, CaseIterable {
    case exercise = "运动"
    case diet = "饮食"
    case relax = "放松"
    case social = "社交"
    case medical = "就医"
    case selfCare = "自我关爱"
    
    /// 图标名称
    var iconName: String {
        switch self {
        case .exercise: return "figure.run"
        case .diet: return "fork.knife"
        case .relax: return "leaf.fill"
        case .social: return "person.2.fill"
        case .medical: return "cross.case.fill"
        case .selfCare: return "heart.fill"
        }
    }
    
    /// 类别颜色
    var color: Color {
        switch self {
        case .exercise: return .follicularGreen
        case .diet: return .coralAccent
        case .relax: return .lavender
        case .social: return .primaryPink
        case .medical: return .periodRed
        case .selfCare: return .lutealOrange
        }
    }
}

/// 生活建议结构
struct LifestyleAdvice: Identifiable {
    let id = UUID()
    let title: String
    let icon: String
    let advice: String
    let category: AdviceCategory
    let priority: Int  // 1-5，5最高
    
    /// 创建生活建议
    init(
        title: String,
        icon: String? = nil,
        advice: String,
        category: AdviceCategory,
        priority: Int = 3
    ) {
        self.title = title
        self.icon = icon ?? category.iconName
        self.advice = advice
        self.category = category
        self.priority = min(max(priority, 1), 5)
    }
}

/// 智能生活推荐引擎
/// 根据用户的活动数据、周期状态、地区等信息提供个性化生活建议
class LifestyleRecommendEngine {
    
    // MARK: - 获取今日生活建议
    
    /// 获取今日生活建议
    /// - Parameters:
    ///   - activities: 最近的活动记录
    ///   - profile: 用户档案
    ///   - cyclePhase: 当前周期阶段
    ///   - periodDay: 经期第几天（如果在经期中）
    /// - Returns: 生活建议
    static func getDailyLifestyleAdvice(
        activities: [DailyActivity],
        profile: UserProfile,
        cyclePhase: CyclePhase?,
        periodDay: Int?
    ) -> LifestyleAdvice {
        // 获取本周活动数据
        let weekActivities = getWeekActivities(from: activities)
        
        // 判断是否是休息日
        let isRestDay = isUserRestDay(profile: profile)
        
        // 判断是否需要推荐运动
        let needExercise = shouldRecommendExercise(weekActivities: weekActivities, isRestDay: isRestDay)
        
        // 判断是否在经期
        let isInPeriod = periodDay != nil
        
        // 计算疲劳等级
        let fatigueLevel = calculateFatigueLevel(activities: weekActivities)
        
        // 判断是否有失眠问题
        let hasInsomnia = checkInsomnia(activities: activities)
        
        // 检查昨天是否运动了
        let exercisedYesterday = didExerciseYesterday(activities: activities)
        
        // 根据条件生成建议
        return generateAdvice(
            isRestDay: isRestDay,
            needExercise: needExercise,
            isInPeriod: isInPeriod,
            fatigueLevel: fatigueLevel,
            hasInsomnia: hasInsomnia,
            exercisedYesterday: exercisedYesterday,
            regionType: profile.regionType,
            workType: profile.workType,
            cyclePhase: cyclePhase
        )
    }
    
    // MARK: - 运动推荐判断
    
    /// 判断是否需要运动提醒
    /// - Parameters:
    ///   - weekActivities: 本周活动记录
    ///   - isRestDay: 是否是休息日
    /// - Returns: 是否需要推荐运动
    static func shouldRecommendExercise(weekActivities: [DailyActivity], isRestDay: Bool) -> Bool {
        // 统计本周运动天数
        let exerciseDays = weekActivities.filter { activity in
            activity.activities.contains(ActivityOption.exercise.rawValue) ||
            activity.activities.contains(ActivityOption.walking.rawValue) ||
            (activity.exerciseHours ?? 0) > 0
        }.count
        
        // 休息日+本周运动充足 → 不推运动
        if isRestDay && exerciseDays >= 3 {
            return false
        }
        
        // 运动不足 → 推荐运动
        return exerciseDays < 3
    }
    
    // MARK: - 放松建议
    
    /// 获取放松建议
    /// - Parameters:
    ///   - regionType: 地区类型
    ///   - fatigueLevel: 疲劳等级
    /// - Returns: 放松建议文案
    static func getRelaxAdvice(regionType: String, fatigueLevel: String) -> String {
        if fatigueLevel == FatigueLevel.severe.rawValue || fatigueLevel == FatigueLevel.moderate.rawValue {
            if regionType == RegionType.north.rawValue {
                return LifestyleAdviceData.randomAdvice(from: LifestyleAdviceData.northernAdvices)
            } else if regionType == RegionType.south.rawValue {
                return LifestyleAdviceData.randomAdvice(from: LifestyleAdviceData.southernAdvices)
            }
        }
        return LifestyleAdviceData.randomAdvice(from: LifestyleAdviceData.relaxAdvices)
    }
    
    // MARK: - 私有方法
    
    /// 获取本周活动数据
    private static func getWeekActivities(from activities: [DailyActivity]) -> [DailyActivity] {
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
    
    /// 判断今天是否是用户的休息日
    private static func isUserRestDay(profile: UserProfile) -> Bool {
        let calendar = Calendar.current
        let weekday = calendar.component(.weekday, from: Date())
        // iOS weekday: 1=周日, 2=周一, ..., 7=周六
        // 用户设置: 1=周一, ..., 7=周日
        let adjustedWeekday = weekday == 1 ? 7 : weekday - 1
        return profile.restDays.contains(adjustedWeekday)
    }
    
    /// 计算疲劳等级
    private static func calculateFatigueLevel(activities: [DailyActivity]) -> String {
        let overtimeDays = activities.filter { activity in
            activity.activities.contains(ActivityOption.overtime.rawValue) ||
            (activity.overtimeHours ?? 0) > 0
        }.count
        
        let totalOvertimeHours = activities.compactMap { $0.overtimeHours }.reduce(0, +)
        
        let sleepQualities = activities.compactMap { $0.sleepQuality }
        let avgSleepQuality = sleepQualities.isEmpty ? 3.0 : Double(sleepQualities.reduce(0, +)) / Double(sleepQualities.count)
        
        return WeeklySummaryEngine.analyzeFatigueLevel(
            overtimeDays: overtimeDays,
            totalOvertimeHours: totalOvertimeHours,
            avgSleepQuality: avgSleepQuality
        )
    }
    
    /// 检查是否有失眠问题（连续失眠≥7天）
    private static func checkInsomnia(activities: [DailyActivity]) -> Bool {
        let viewModel = ActivityViewModel()
        let consecutiveDays = viewModel.consecutiveInsomniaDays(from: activities)
        return consecutiveDays >= 7
    }
    
    /// 检查昨天是否运动了
    private static func didExerciseYesterday(activities: [DailyActivity]) -> Bool {
        let yesterday = Date().addDays(-1).startOfDay
        guard let yesterdayActivity = activities.first(where: { $0.date.startOfDay == yesterday }) else {
            return false
        }
        
        return yesterdayActivity.activities.contains(ActivityOption.exercise.rawValue) ||
               yesterdayActivity.activities.contains(ActivityOption.walking.rawValue) ||
               (yesterdayActivity.exerciseHours ?? 0) > 0
    }
    
    /// 生成个性化建议
    private static func generateAdvice(
        isRestDay: Bool,
        needExercise: Bool,
        isInPeriod: Bool,
        fatigueLevel: String,
        hasInsomnia: Bool,
        exercisedYesterday: Bool,
        regionType: String,
        workType: String,
        cyclePhase: CyclePhase?
    ) -> LifestyleAdvice {
        let isFatigued = fatigueLevel == FatigueLevel.moderate.rawValue || fatigueLevel == FatigueLevel.severe.rawValue
        
        // 长期失眠 → 推荐就医（最高优先级）
        if hasInsomnia {
            return LifestyleAdvice(
                title: "关爱自己",
                advice: LifestyleAdviceData.randomAdvice(from: LifestyleAdviceData.medicalAdvices),
                category: .medical,
                priority: 5
            )
        }
        
        // 工作日+昨天运动了 → 记录提醒
        if !isRestDay && exercisedYesterday {
            return LifestyleAdvice(
                title: "运动记录",
                icon: "checkmark.circle.fill",
                advice: "昨天运动了！帮你记录一下~ 坚持运动，身体会越来越好的",
                category: .exercise,
                priority: 2
            )
        }
        
        // 休息日+一直加班（疲劳） → 推荐户外/公园/按摩
        if isRestDay && isFatigued {
            if regionType == RegionType.north.rawValue {
                return LifestyleAdvice(
                    title: "放松时光",
                    advice: LifestyleAdviceData.randomAdvice(from: LifestyleAdviceData.northernAdvices),
                    category: .relax,
                    priority: 4
                )
            } else if regionType == RegionType.south.rawValue {
                return LifestyleAdvice(
                    title: "放松时光",
                    advice: LifestyleAdviceData.randomAdvice(from: LifestyleAdviceData.southernAdvices),
                    category: .relax,
                    priority: 4
                )
            } else {
                return LifestyleAdvice(
                    title: "放松时光",
                    advice: "你这周真的辛苦了，今天好好休息一下吧~ 可以去公园走走，或者做个按摩放松身心",
                    category: .relax,
                    priority: 4
                )
            }
        }
        
        // 休息日+本周运动充足 → 不推运动，推荐休息/美食/追剧
        if isRestDay && !needExercise {
            let restAdvices = [
                "这周运动做得很棒！今天可以好好休息，追追剧、吃点好的犒劳自己~",
                "运动已经很充足啦，今天就躺平吧~ 给自己点份外卖，享受慵懒的一天",
                "本周运动达标！今天适合宅家休息，看看电影放松一下~"
            ]
            return LifestyleAdvice(
                title: "享受生活",
                icon: "cup.and.saucer.fill",
                advice: restAdvices.randomElement()!,
                category: .relax,
                priority: 3
            )
        }
        
        // 休息日+本周运动不足+非经期 → 推荐轻运动
        if isRestDay && needExercise && !isInPeriod {
            return LifestyleAdvice(
                title: "动起来",
                advice: LifestyleAdviceData.randomAdvice(from: LifestyleAdviceData.exerciseAdvices),
                category: .exercise,
                priority: 3
            )
        }
        
        // 经期 → 结合周期饮食建议
        if isInPeriod {
            let periodAdvices = [
                "经期要注意保暖哦~ 今天可以喝点红糖姜茶，暖暖身子",
                "这几天要对自己好一点，多休息，不要太累~",
                "经期可以适当补充铁元素，吃点红枣、菠菜之类的~"
            ]
            return LifestyleAdvice(
                title: "经期关怀",
                icon: "heart.text.square.fill",
                advice: periodAdvices.randomElement()!,
                category: .selfCare,
                priority: 4
            )
        }
        
        // 一般状态 → 自我关爱建议
        return LifestyleAdvice(
            title: "爱自己",
            advice: LifestyleAdviceData.randomAdvice(from: LifestyleAdviceData.selfCareAdvices),
            category: .selfCare,
            priority: 2
        )
    }
    
    // MARK: - 获取多条建议
    
    /// 获取今日所有相关建议
    /// - Parameters:
    ///   - activities: 活动记录
    ///   - profile: 用户档案
    ///   - cyclePhase: 周期阶段
    ///   - periodDay: 经期天数
    /// - Returns: 建议列表
    static func getDailyAdvices(
        activities: [DailyActivity],
        profile: UserProfile,
        cyclePhase: CyclePhase?,
        periodDay: Int?
    ) -> [LifestyleAdvice] {
        var advices: [LifestyleAdvice] = []
        
        // 主建议
        let mainAdvice = getDailyLifestyleAdvice(
            activities: activities,
            profile: profile,
            cyclePhase: cyclePhase,
            periodDay: periodDay
        )
        advices.append(mainAdvice)
        
        // 补充自我关爱建议
        if mainAdvice.category != .selfCare {
            advices.append(LifestyleAdvice(
                title: "小确幸",
                advice: LifestyleAdviceData.randomAdvice(from: LifestyleAdviceData.selfCareAdvices),
                category: .selfCare,
                priority: 1
            ))
        }
        
        // 如果是休息日，补充社交建议
        if isUserRestDay(profile: profile) && mainAdvice.category != .social {
            advices.append(LifestyleAdvice(
                title: "社交时光",
                advice: LifestyleAdviceData.randomAdvice(from: LifestyleAdviceData.socialAdvices),
                category: .social,
                priority: 1
            ))
        }
        
        // 按优先级排序
        return advices.sorted { $0.priority > $1.priority }
    }
}
