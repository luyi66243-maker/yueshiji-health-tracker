import Foundation
import SwiftData

/// 月经周期记录模型
/// 记录每次月经周期的详细信息
@Model
class CycleRecord {
    /// 月经开始日期
    var startDate: Date
    
    /// 月经结束日期
    var endDate: Date?
    
    /// 经量：大/中/小
    var flowLevel: String
    
    /// 症状列表
    var symptoms: [String]
    
    /// 备注
    var notes: String?
    
    /// 创建时间
    var createdAt: Date
    
    init(
        startDate: Date,
        endDate: Date? = nil,
        flowLevel: String = "中",
        symptoms: [String] = [],
        notes: String? = nil,
        createdAt: Date = Date()
    ) {
        self.startDate = startDate
        self.endDate = endDate
        self.flowLevel = flowLevel
        self.symptoms = symptoms
        self.notes = notes
        self.createdAt = createdAt
    }
    
    /// 计算经期天数
    var periodDays: Int? {
        guard let endDate = endDate else { return nil }
        let calendar = Calendar.current
        let components = calendar.dateComponents([.day], from: startDate, to: endDate)
        return (components.day ?? 0) + 1
    }
    
    /// 是否正在进行中（未结束）
    var isOngoing: Bool {
        return endDate == nil
    }
}

// MARK: - 经量等级枚举
enum CycleFlowLevel: String, CaseIterable, Identifiable {
    case heavy = "大"
    case medium = "中"
    case light = "小"
    
    var id: String { rawValue }
    
    var icon: String {
        switch self {
        case .heavy: return "drop.fill"
        case .medium: return "drop.halffull"
        case .light: return "drop"
        }
    }
    
    var description: String {
        switch self {
        case .heavy: return "经量偏多"
        case .medium: return "经量正常"
        case .light: return "经量偏少"
        }
    }
}

// MARK: - 常见症状枚举
enum CycleSymptom: String, CaseIterable {
    case dysmenorrhea = "痛经"
    case backache = "腰酸"
    case headache = "头痛"
    case breastTenderness = "乳房胀痛"
    case bloating = "腹胀"
    case fatigue = "疲劳"
    case moodSwings = "情绪波动"
    case acne = "长痘"
    case insomnia = "失眠"
    case appetite = "食欲变化"
    case nausea = "恶心"
    case dizziness = "头晕"
    
    var icon: String {
        switch self {
        case .dysmenorrhea: return "bolt.fill"
        case .backache: return "figure.stand"
        case .headache: return "brain.head.profile"
        case .breastTenderness: return "heart.fill"
        case .bloating: return "circle.fill"
        case .fatigue: return "battery.25"
        case .moodSwings: return "theatermasks.fill"
        case .acne: return "face.smiling"
        case .insomnia: return "moon.zzz.fill"
        case .appetite: return "fork.knife"
        case .nausea: return "tornado"
        case .dizziness: return "sparkles"
        }
    }
}
