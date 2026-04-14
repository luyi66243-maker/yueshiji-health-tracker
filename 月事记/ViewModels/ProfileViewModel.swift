import Foundation
import Observation
import SwiftData
import SwiftUI

/// 个人中心视图模型
/// 负责用户档案和健康数据管理
@Observable
class ProfileViewModel {
    
    /// 模型上下文
    private var modelContext: ModelContext?
    
    /// 当前用户档案
    var currentProfile: UserProfile?
    
    /// 健康指标
    var healthMetrics: [HealthMetric] = []
    
    /// 周期记录
    var cycleRecords: [CycleRecord] = []
    
    /// 是否正在加载
    var isLoading: Bool = false
    
    /// 错误信息
    var errorMessage: String?
    
    // MARK: - 初始化
    
    init() {}
    
    /// 设置模型上下文
    func setModelContext(_ context: ModelContext) {
        self.modelContext = context
    }
    
    // MARK: - 数据加载
    
    /// 加载所有数据
    func loadData() {
        guard let context = modelContext else { return }
        isLoading = true
        
        // 加载用户档案
        let profileDescriptor = FetchDescriptor<UserProfile>()
        if let profiles = try? context.fetch(profileDescriptor) {
            currentProfile = profiles.first
        }
        
        // 加载健康指标
        var metricDescriptor = FetchDescriptor<HealthMetric>(
            sortBy: [SortDescriptor(\.recordDate, order: .reverse)]
        )
        metricDescriptor.fetchLimit = 100
        if let metrics = try? context.fetch(metricDescriptor) {
            healthMetrics = metrics
        }
        
        // 加载周期记录
        var recordDescriptor = FetchDescriptor<CycleRecord>(
            sortBy: [SortDescriptor(\.startDate, order: .reverse)]
        )
        recordDescriptor.fetchLimit = 24
        if let records = try? context.fetch(recordDescriptor) {
            cycleRecords = records
        }
        
        isLoading = false
    }
    
    // MARK: - 用户档案操作
    
    /// 创建或更新用户档案
    func saveProfile(
        nickname: String? = nil,
        birthday: Date? = nil,
        height: Double? = nil,
        weight: Double? = nil,
        bodyFatPercentage: Double? = nil,
        healthGoal: String? = nil,
        cycleLength: Int? = nil,
        periodLength: Int? = nil,
        flowLevel: String? = nil,
        hasAnemia: Bool? = nil,
        hasDysmenorrhea: Bool? = nil
    ) {
        guard let context = modelContext else { return }
        
        if let profile = currentProfile {
            // 更新现有档案
            if let nickname = nickname { profile.nickname = nickname }
            if let birthday = birthday { profile.birthday = birthday }
            if let height = height { profile.height = height }
            if let weight = weight { profile.weight = weight }
            if let bodyFatPercentage = bodyFatPercentage { profile.bodyFatPercentage = bodyFatPercentage }
            if let healthGoal = healthGoal { profile.healthGoal = healthGoal }
            if let cycleLength = cycleLength { profile.cycleLength = cycleLength }
            if let periodLength = periodLength { profile.periodLength = periodLength }
            if let flowLevel = flowLevel { profile.flowLevel = flowLevel }
            if let hasAnemia = hasAnemia { profile.hasAnemia = hasAnemia }
            if let hasDysmenorrhea = hasDysmenorrhea { profile.hasDysmenorrhea = hasDysmenorrhea }
            profile.updatedAt = Date()
        } else {
            // 创建新档案
            let newProfile = UserProfile(
                nickname: nickname ?? "",
                birthday: birthday,
                height: height,
                weight: weight,
                bodyFatPercentage: bodyFatPercentage,
                healthGoal: healthGoal ?? "无特殊目标",
                cycleLength: cycleLength ?? 28,
                periodLength: periodLength ?? 5,
                flowLevel: flowLevel ?? "正常",
                hasAnemia: hasAnemia ?? false,
                hasDysmenorrhea: hasDysmenorrhea ?? false
            )
            context.insert(newProfile)
            currentProfile = newProfile
        }
    }
    
    // MARK: - 健康指标操作
    
    /// 添加健康指标
    func addHealthMetric(
        metricType: String,
        value: Double,
        unit: String,
        category: String,
        recordDate: Date = Date()
    ) {
        guard let context = modelContext else { return }
        
        let metric = HealthMetric(
            metricType: metricType,
            value: value,
            unit: unit,
            recordDate: recordDate,
            category: category
        )
        context.insert(metric)
        loadData()
    }
    
    /// 删除健康指标
    func deleteHealthMetric(_ metric: HealthMetric) {
        guard let context = modelContext else { return }
        context.delete(metric)
        loadData()
    }
    
    /// 获取某类指标的最新值
    func latestMetric(ofType type: String) -> HealthMetric? {
        healthMetrics.first { $0.metricType == type }
    }
    
    /// 获取某类指标的历史记录
    func metricHistory(ofType type: String, limit: Int = 10) -> [HealthMetric] {
        Array(healthMetrics.filter { $0.metricType == type }.prefix(limit))
    }
    
    /// 获取某类指标的历史数据（用于趋势图，返回日期和数值）
    func metricHistoryForChart(type: String, from metrics: [HealthMetric]) -> [(Date, Double)] {
        metrics
            .filter { $0.metricType == type }
            .sorted { $0.recordDate < $1.recordDate }
            .map { ($0.recordDate, $0.value) }
    }
    
    /// 获取最新的体检数据（每种类型的最新值）
    func latestMetrics(from metrics: [HealthMetric]) -> [String: HealthMetric] {
        var result: [String: HealthMetric] = [:]
        let sortedMetrics = metrics.sorted { $0.recordDate > $1.recordDate }
        
        for metric in sortedMetrics {
            if result[metric.metricType] == nil {
                result[metric.metricType] = metric
            }
        }
        
        return result
    }
    
    /// 按分类分组的最新指标
    func latestMetricsByCategory(from metrics: [HealthMetric]) -> [String: [HealthMetric]] {
        let latest = latestMetrics(from: metrics)
        var result: [String: [HealthMetric]] = [:]
        
        for metric in latest.values {
            if result[metric.category] == nil {
                result[metric.category] = []
            }
            result[metric.category]?.append(metric)
        }
        
        // 按类型排序
        for (category, metricList) in result {
            result[category] = metricList.sorted { $0.metricType < $1.metricType }
        }
        
        return result
    }
    
    /// 更新用户基本信息
    func updateBasicInfo(
        profile: UserProfile,
        nickname: String? = nil,
        height: Double? = nil,
        weight: Double? = nil,
        bodyFatPercentage: Double? = nil,
        healthGoal: String? = nil,
        cycleLength: Int? = nil,
        periodLength: Int? = nil,
        flowLevel: String? = nil
    ) {
        if let nickname = nickname { profile.nickname = nickname }
        if let height = height { profile.height = height }
        if let weight = weight { profile.weight = weight }
        if let bodyFatPercentage = bodyFatPercentage { profile.bodyFatPercentage = bodyFatPercentage }
        if let healthGoal = healthGoal { profile.healthGoal = healthGoal }
        if let cycleLength = cycleLength { profile.cycleLength = cycleLength }
        if let periodLength = periodLength { profile.periodLength = periodLength }
        if let flowLevel = flowLevel { profile.flowLevel = flowLevel }
        profile.updatedAt = Date()
    }
    
    /// 添加健康指标（供外部使用的版本，带 ModelContext 参数）
    func addHealthMetric(
        type: String,
        value: Double,
        unit: String,
        category: String,
        recordDate: Date = Date(),
        modelContext: ModelContext
    ) {
        let metric = HealthMetric(
            metricType: type,
            value: value,
            unit: unit,
            recordDate: recordDate,
            category: category
        )
        modelContext.insert(metric)
    }
    
    /// 删除健康指标（供外部使用的版本，带 ModelContext 参数）
    func deleteHealthMetric(_ metric: HealthMetric, modelContext: ModelContext) {
        modelContext.delete(metric)
    }
    
    // MARK: - 统计数据
    
    /// 总记录天数
    var totalRecordDays: Int {
        guard let profile = currentProfile else { return 0 }
        return profile.createdAt.daysBetween(Date())
    }
    
    /// 周期记录数量
    var cycleRecordCount: Int {
        cycleRecords.count
    }
    
    /// 健康指标数量
    var healthMetricCount: Int {
        healthMetrics.count
    }
    
    /// BMI 状态
    var bmiStatus: String {
        guard let bmi = currentProfile?.bmi else { return "未知" }
        
        if bmi < 18.5 {
            return "偏瘦"
        } else if bmi < 24 {
            return "正常"
        } else if bmi < 28 {
            return "偏胖"
        } else {
            return "肥胖"
        }
    }
    
    /// 最近一次贫血指标
    var anemiaStatus: String {
        guard let hemoglobin = latestMetric(ofType: "血红蛋白") else {
            return "未检测"
        }
        
        // 女性正常血红蛋白范围：110-150 g/L
        if hemoglobin.value < 110 {
            return "偏低"
        } else if hemoglobin.value <= 150 {
            return "正常"
        } else {
            return "偏高"
        }
    }
    
    // MARK: - 数据导出
    
    /// 生成健康报告数据
    func generateHealthReport() -> HealthReport {
        HealthReport(
            profile: currentProfile,
            cycleRecords: cycleRecords,
            healthMetrics: healthMetrics,
            generatedAt: Date()
        )
    }
}

// MARK: - 健康报告模型
struct HealthReport {
    let profile: UserProfile?
    let cycleRecords: [CycleRecord]
    let healthMetrics: [HealthMetric]
    let generatedAt: Date
    
    /// 平均周期长度
    var averageCycleLength: Int? {
        guard cycleRecords.count >= 2 else { return nil }
        
        var totalDays = 0
        var count = 0
        
        for i in 0..<(cycleRecords.count - 1) {
            let days = cycleRecords[i + 1].startDate.daysBetween(cycleRecords[i].startDate)
            if days > 0 && days < 60 {
                totalDays += days
                count += 1
            }
        }
        
        return count > 0 ? totalDays / count : nil
    }
    
    /// 平均经期长度
    var averagePeriodLength: Int? {
        let completedRecords = cycleRecords.filter { !$0.isOngoing && $0.periodDays != nil }
        guard !completedRecords.isEmpty else { return nil }
        
        let totalDays = completedRecords.compactMap { $0.periodDays }.reduce(0, +)
        return totalDays / completedRecords.count
    }
}
