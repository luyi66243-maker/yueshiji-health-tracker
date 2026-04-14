import Foundation
import SwiftData

/// 用户档案模型
/// 存储用户的基本信息、健康目标和月经周期配置
@Model
class UserProfile {
    /// 用户昵称
    var nickname: String
    
    /// 生日
    var birthday: Date?
    
    /// 身高（厘米）
    var height: Double?
    
    /// 体重（千克）
    var weight: Double?
    
    /// 体脂率（百分比）
    var bodyFatPercentage: Double?
    
    /// 健康目标：减肥/增肌/维持/无特殊目标
    var healthGoal: String
    
    /// 月经周期长度（天），默认28天
    var cycleLength: Int
    
    /// 经期长度（天），默认5天
    var periodLength: Int
    
    /// 经量：偏多/正常/偏少
    var flowLevel: String
    
    /// 上次月经开始日期
    var lastPeriodDate: Date?
    
    /// 是否有贫血
    var hasAnemia: Bool
    
    /// 是否有痛经
    var hasDysmenorrhea: Bool
    
    /// 是否已完成新手引导
    var hasCompletedOnboarding: Bool
    
    // MARK: - 生活偏好字段
    
    /// 工作作息模式：单休 / 双休 / 不固定
    var workSchedule: String
    
    /// 休息日（周几：1-7，1=周一，7=周日）
    var restDays: [Int]
    
    /// 工作类型：久坐办公 / 体力劳动 / 自由职业 / 学生
    var workType: String
    
    /// 地区类型：北方 / 南方
    var regionType: String
    
    /// 每日打卡提醒时间
    var dailyCheckInTime: Date
    
    /// 早安推送时间
    var morningPushTime: Date
    
    /// 晚安推送时间
    var eveningPushTime: Date
    
    /// 生活关怀推送开关
    var enableLifestylePush: Bool
    
    /// 创建时间
    var createdAt: Date
    
    /// 更新时间
    var updatedAt: Date
    
    init(
        nickname: String = "",
        birthday: Date? = nil,
        height: Double? = nil,
        weight: Double? = nil,
        bodyFatPercentage: Double? = nil,
        healthGoal: String = "无特殊目标",
        cycleLength: Int = 28,
        periodLength: Int = 5,
        flowLevel: String = "正常",
        lastPeriodDate: Date? = nil,
        hasAnemia: Bool = false,
        hasDysmenorrhea: Bool = false,
        hasCompletedOnboarding: Bool = false,
        workSchedule: String = "双休",
        restDays: [Int] = [6, 7],
        workType: String = "久坐办公",
        regionType: String = "",
        dailyCheckInTime: Date = Calendar.current.date(from: DateComponents(hour: 18, minute: 0)) ?? Date(),
        morningPushTime: Date = Calendar.current.date(from: DateComponents(hour: 8, minute: 0)) ?? Date(),
        eveningPushTime: Date = Calendar.current.date(from: DateComponents(hour: 21, minute: 0)) ?? Date(),
        enableLifestylePush: Bool = true,
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.nickname = nickname
        self.birthday = birthday
        self.height = height
        self.weight = weight
        self.bodyFatPercentage = bodyFatPercentage
        self.healthGoal = healthGoal
        self.cycleLength = cycleLength
        self.periodLength = periodLength
        self.flowLevel = flowLevel
        self.lastPeriodDate = lastPeriodDate
        self.hasAnemia = hasAnemia
        self.hasDysmenorrhea = hasDysmenorrhea
        self.hasCompletedOnboarding = hasCompletedOnboarding
        self.workSchedule = workSchedule
        self.restDays = restDays
        self.workType = workType
        self.regionType = regionType
        self.dailyCheckInTime = dailyCheckInTime
        self.morningPushTime = morningPushTime
        self.eveningPushTime = eveningPushTime
        self.enableLifestylePush = enableLifestylePush
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
    
    /// 计算 BMI
    var bmi: Double? {
        guard let height = height, let weight = weight, height > 0 else { return nil }
        let heightInMeters = height / 100
        return weight / (heightInMeters * heightInMeters)
    }
    
    /// 计算年龄
    var age: Int? {
        guard let birthday = birthday else { return nil }
        let calendar = Calendar.current
        let ageComponents = calendar.dateComponents([.year], from: birthday, to: Date())
        return ageComponents.year
    }
}

// MARK: - 健康目标枚举
enum HealthGoal: String, CaseIterable {
    case loseWeight = "减肥"
    case gainMuscle = "增肌"
    case maintain = "维持"
    case none = "无特殊目标"
}

// MARK: - 经量枚举
enum FlowLevel: String, CaseIterable {
    case heavy = "偏多"
    case normal = "正常"
    case light = "偏少"
}

// MARK: - 工作作息模式枚举
enum WorkSchedule: String, CaseIterable {
    case singleDay = "单休"
    case doubleDays = "双休"
    case flexible = "不固定"
}

// MARK: - 工作类型枚举
enum WorkType: String, CaseIterable {
    case sedentary = "久坐办公"
    case physical = "体力劳动"
    case freelance = "自由职业"
    case student = "学生"
    
    var icon: String {
        switch self {
        case .sedentary: return "laptopcomputer"
        case .physical: return "figure.walk"
        case .freelance: return "cup.and.saucer.fill"
        case .student: return "book.fill"
        }
    }
    
    var description: String {
        switch self {
        case .sedentary: return "长期坐姿工作"
        case .physical: return "需要体力活动"
        case .freelance: return "时间相对自由"
        case .student: return "校园学习生活"
        }
    }
}

// MARK: - 地区类型枚举
enum RegionType: String, CaseIterable {
    case north = "北方"
    case south = "南方"
    case unknown = ""
}
