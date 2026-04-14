import Foundation
import SwiftData

/// 健康指标模型
/// 存储用户的各项健康检查数据
@Model
class HealthMetric {
    /// 指标类型：血红蛋白/铁/钙/锌/雌二醇/孕酮/黄体生成素 等
    var metricType: String
    
    /// 指标数值
    var value: Double
    
    /// 单位
    var unit: String
    
    /// 记录日期
    var recordDate: Date
    
    /// 分类：血常规/微量元素/激素
    var category: String
    
    /// 创建时间
    var createdAt: Date
    
    init(
        metricType: String,
        value: Double,
        unit: String,
        recordDate: Date = Date(),
        category: String,
        createdAt: Date = Date()
    ) {
        self.metricType = metricType
        self.value = value
        self.unit = unit
        self.recordDate = recordDate
        self.category = category
        self.createdAt = createdAt
    }
}

// MARK: - 指标类型枚举
enum MetricType: String, CaseIterable {
    // 血常规
    case hemoglobin = "血红蛋白"
    case redBloodCell = "红细胞"
    case whiteBloodCell = "白细胞"
    case platelet = "血小板"
    
    // 微量元素
    case iron = "铁"
    case calcium = "钙"
    case zinc = "锌"
    case magnesium = "镁"
    case vitaminD = "维生素D"
    case vitaminB12 = "维生素B12"
    case folicAcid = "叶酸"
    
    // 激素
    case estradiol = "雌二醇"
    case progesterone = "孕酮"
    case lh = "黄体生成素"
    case fsh = "卵泡刺激素"
    case testosterone = "睾酮"
    case prolactin = "泌乳素"
    
    var category: MetricCategory {
        switch self {
        case .hemoglobin, .redBloodCell, .whiteBloodCell, .platelet:
            return .bloodRoutine
        case .iron, .calcium, .zinc, .magnesium, .vitaminD, .vitaminB12, .folicAcid:
            return .traceElement
        case .estradiol, .progesterone, .lh, .fsh, .testosterone, .prolactin:
            return .hormone
        }
    }
    
    var defaultUnit: String {
        switch self {
        case .hemoglobin:
            return "g/L"
        case .redBloodCell:
            return "10^12/L"
        case .whiteBloodCell:
            return "10^9/L"
        case .platelet:
            return "10^9/L"
        case .iron:
            return "μmol/L"
        case .calcium:
            return "mmol/L"
        case .zinc:
            return "μmol/L"
        case .magnesium:
            return "mmol/L"
        case .vitaminD:
            return "ng/mL"
        case .vitaminB12:
            return "pg/mL"
        case .folicAcid:
            return "ng/mL"
        case .estradiol:
            return "pg/mL"
        case .progesterone:
            return "ng/mL"
        case .lh:
            return "mIU/mL"
        case .fsh:
            return "mIU/mL"
        case .testosterone:
            return "ng/dL"
        case .prolactin:
            return "ng/mL"
        }
    }
}

// MARK: - 指标分类枚举
enum MetricCategory: String, CaseIterable {
    case bloodRoutine = "血常规"
    case traceElement = "微量元素"
    case hormone = "激素"
}
