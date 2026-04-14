import Foundation
import Observation
import SwiftData
import SwiftUI

/// 日历日期数据模型
struct CalendarDayData: Identifiable {
    let id = UUID()
    let date: Date
    let phase: CyclePhase?
    let isPredicted: Bool
    let isToday: Bool
    let hasLog: Bool
    let periodDay: Int?
    let isActualPeriod: Bool // 是否是实际记录的经期日
}

/// 周期管理视图模型
/// 负责处理月经周期相关的业务逻辑
@Observable
class CycleViewModel {
    
    /// 模型上下文
    private var modelContext: ModelContext?
    
    /// 周期计算器
    private let calculator = CycleCalculator()
    
    /// 当前用户档案
    var currentProfile: UserProfile?
    
    /// 周期记录列表
    var cycleRecords: [CycleRecord] = []
    
    /// 每日记录列表
    var dailyLogs: [DailyLog] = []
    
    /// 选中的日期
    var selectedDate: Date = Date()
    
    /// 当前周期阶段
    var currentPhase: CyclePhase {
        guard let profile = currentProfile,
              let lastPeriod = profile.lastPeriodDate else {
            return .follicular
        }
        
        return CycleCalculator.currentPhase(
            for: Date(),
            lastPeriodDate: lastPeriod,
            cycleLength: profile.cycleLength,
            periodLength: profile.periodLength
        )
    }
    
    /// 当前是经期第几天（如果在经期中）
    var periodDay: Int? {
        guard let profile = currentProfile,
              let lastPeriod = profile.lastPeriodDate else {
            return nil
        }
        
        return CycleCalculator.periodDay(
            for: Date(),
            lastPeriodDate: lastPeriod,
            cycleLength: profile.cycleLength,
            periodLength: profile.periodLength
        )
    }
    
    /// 当前周期第几天
    var currentDayInCycle: Int {
        guard let profile = currentProfile,
              let lastPeriod = profile.lastPeriodDate else {
            return 1
        }
        
        return CycleCalculator.dayInCycle(
            for: Date(),
            lastPeriodDate: lastPeriod,
            cycleLength: profile.cycleLength
        )
    }
    
    /// 周期天数（当前周期第几天的别名）
    var cycleDay: Int {
        return currentDayInCycle
    }
    
    /// 距离下次月经天数
    var daysUntilNextPeriod: Int {
        guard let profile = currentProfile,
              let lastPeriod = profile.lastPeriodDate else {
            return 0
        }
        
        return CycleCalculator.daysUntilNextPeriod(
            from: Date(),
            lastPeriodDate: lastPeriod,
            cycleLength: profile.cycleLength
        )
    }
    
    /// 下次月经日期
    var nextPeriodDate: Date {
        guard let profile = currentProfile,
              let lastPeriod = profile.lastPeriodDate else {
            return Date()
        }
        
        return CycleCalculator.predictNextPeriodDate(
            lastPeriodDate: lastPeriod,
            cycleLength: profile.cycleLength
        )
    }
    
    /// 排卵日期
    var ovulationDate: Date? {
        guard let profile = currentProfile,
              let lastPeriod = profile.lastPeriodDate else {
            return nil
        }
        
        return CycleCalculator.ovulationDate(
            lastPeriodDate: lastPeriod,
            cycleLength: profile.cycleLength
        )
    }
    
    /// 易孕期范围
    var fertilePeriod: (start: Date, end: Date)? {
        guard let ovulation = ovulationDate else { return nil }
        return calculator.fertilePeriod(ovulationDate: ovulation)
    }
    
    // MARK: - 初始化
    
    init() {}
    
    /// 设置模型上下文
    func setModelContext(_ context: ModelContext) {
        self.modelContext = context
    }
    
    // MARK: - 数据操作
    
    /// 加载数据
    func loadData() {
        guard let context = modelContext else { return }
        
        // 加载用户档案
        let profileDescriptor = FetchDescriptor<UserProfile>()
        if let profiles = try? context.fetch(profileDescriptor) {
            currentProfile = profiles.first
        }
        
        // 加载周期记录
        var recordDescriptor = FetchDescriptor<CycleRecord>(
            sortBy: [SortDescriptor(\.startDate, order: .reverse)]
        )
        recordDescriptor.fetchLimit = 12
        if let records = try? context.fetch(recordDescriptor) {
            cycleRecords = records
        }
        
        // 加载每日记录
        var logDescriptor = FetchDescriptor<DailyLog>(
            sortBy: [SortDescriptor(\.date, order: .reverse)]
        )
        logDescriptor.fetchLimit = 365
        if let logs = try? context.fetch(logDescriptor) {
            dailyLogs = logs
        }
    }
    
    /// 从 SwiftData 获取数据
    func loadData(profile: UserProfile, records: [CycleRecord]) {
        self.currentProfile = profile
        self.cycleRecords = records
    }
    
    // MARK: - 经期记录操作
    
    /// 开始新的经期（记录经期开始）
    func startPeriod(date: Date, flowLevel: String, modelContext: ModelContext) {
        // 结束上一个未完成的记录
        if let lastRecord = cycleRecords.first, lastRecord.isOngoing {
            lastRecord.endDate = date.addDays(-1)
        }
        
        // 创建新记录
        let newRecord = CycleRecord(
            startDate: date,
            flowLevel: flowLevel
        )
        modelContext.insert(newRecord)
        
        // 更新用户档案
        if let profile = currentProfile {
            profile.lastPeriodDate = date
            profile.updatedAt = Date()
        }
        
        // 重新加载数据
        self.modelContext = modelContext
        loadData()
    }
    
    /// 结束当前经期
    func endPeriod(date: Date, modelContext: ModelContext) {
        guard let currentRecord = cycleRecords.first,
              currentRecord.isOngoing else { return }
        
        currentRecord.endDate = date
        
        self.modelContext = modelContext
        loadData()
    }
    
    /// 开始新的经期（兼容旧方法）
    func startNewPeriod(date: Date = Date(), flowLevel: String = "中") {
        guard let context = modelContext else { return }
        
        if let lastRecord = cycleRecords.first, lastRecord.isOngoing {
            lastRecord.endDate = date.addDays(-1)
        }
        
        let newRecord = CycleRecord(
            startDate: date,
            flowLevel: flowLevel
        )
        context.insert(newRecord)
        
        if let profile = currentProfile {
            profile.lastPeriodDate = date
            profile.updatedAt = Date()
        }
        
        loadData()
    }
    
    /// 结束当前经期（兼容旧方法）
    func endCurrentPeriod(date: Date = Date()) {
        guard let currentRecord = cycleRecords.first,
              currentRecord.isOngoing else { return }
        
        currentRecord.endDate = date
        loadData()
    }
    
    // MARK: - 日历数据
    
    /// 获取指定月份的日历数据
    func calendarData(for month: Date, profile: UserProfile) -> [CalendarDayData] {
        guard let lastPeriod = profile.lastPeriodDate else {
            return generateEmptyCalendarData(for: month)
        }
        
        let calendar = Calendar.current
        let firstDayOfMonth = month.startOfMonth
        let daysInMonth = month.daysInMonth
        
        var calendarData: [CalendarDayData] = []
        
        for day in 0..<daysInMonth {
            guard let date = calendar.date(byAdding: .day, value: day, to: firstDayOfMonth) else {
                continue
            }
            
            let phase = CycleCalculator.currentPhase(
                for: date,
                lastPeriodDate: lastPeriod,
                cycleLength: profile.cycleLength,
                periodLength: profile.periodLength
            )
            
            let periodDay = CycleCalculator.periodDay(
                for: date,
                lastPeriodDate: lastPeriod,
                cycleLength: profile.cycleLength,
                periodLength: profile.periodLength
            )
            
            let isActualPeriod = CycleCalculator.isActualPeriodDay(date, records: cycleRecords)
            
            let isPredicted = CycleCalculator.isPredictedPeriodDay(
                date,
                lastPeriodDate: lastPeriod,
                cycleLength: profile.cycleLength,
                periodLength: profile.periodLength,
                records: cycleRecords
            )
            
            let hasLog = dailyLogs.contains { $0.date.isSameDay(as: date) }
            
            let dayData = CalendarDayData(
                date: date,
                phase: phase,
                isPredicted: isPredicted,
                isToday: date.isToday,
                hasLog: hasLog,
                periodDay: periodDay,
                isActualPeriod: isActualPeriod
            )
            
            calendarData.append(dayData)
        }
        
        return calendarData
    }
    
    /// 生成空的日历数据（无用户数据时使用）
    private func generateEmptyCalendarData(for month: Date) -> [CalendarDayData] {
        let calendar = Calendar.current
        let firstDayOfMonth = month.startOfMonth
        let daysInMonth = month.daysInMonth
        
        var calendarData: [CalendarDayData] = []
        
        for day in 0..<daysInMonth {
            guard let date = calendar.date(byAdding: .day, value: day, to: firstDayOfMonth) else {
                continue
            }
            
            let dayData = CalendarDayData(
                date: date,
                phase: nil,
                isPredicted: false,
                isToday: date.isToday,
                hasLog: false,
                periodDay: nil,
                isActualPeriod: false
            )
            
            calendarData.append(dayData)
        }
        
        return calendarData
    }
    
    // MARK: - 每日记录操作
    
    /// 保存每日记录
    func saveDailyLog(date: Date, mood: Int, symptoms: [String], notes: String?, flowLevel: String?, modelContext: ModelContext) {
        // 检查是否已有该日期的记录
        if let existingLog = dailyLogs.first(where: { $0.date.isSameDay(as: date) }) {
            // 更新现有记录
            existingLog.moodScore = mood
            existingLog.symptoms = symptoms
            existingLog.notes = notes
            existingLog.flowLevel = flowLevel
        } else {
            // 创建新记录
            let newLog = DailyLog(
                date: date,
                moodScore: mood,
                symptoms: symptoms,
                notes: notes,
                flowLevel: flowLevel
            )
            modelContext.insert(newLog)
        }
        
        self.modelContext = modelContext
        loadData()
    }
    
    /// 获取某天的日记
    func getDailyLog(for date: Date) -> DailyLog? {
        return dailyLogs.first { $0.date.isSameDay(as: date) }
    }
    
    // MARK: - 更新经期记录
    
    /// 更新经期记录
    func updateRecord(_ record: CycleRecord, flowLevel: String? = nil, symptoms: [String]? = nil, notes: String? = nil) {
        if let flowLevel = flowLevel {
            record.flowLevel = flowLevel
        }
        if let symptoms = symptoms {
            record.symptoms = symptoms
        }
        if let notes = notes {
            record.notes = notes
        }
    }
    
    /// 删除记录
    func deleteRecord(_ record: CycleRecord) {
        guard let context = modelContext else { return }
        context.delete(record)
        loadData()
    }
    
    // MARK: - 周期分析
    
    /// 计算平均周期长度
    var averageCycleLength: Int? {
        guard cycleRecords.count >= 2 else { return nil }
        return CycleCalculator.averageCycleLength(from: cycleRecords)
    }
    
    /// 计算平均经期长度
    var averagePeriodLength: Int? {
        let completedRecords = cycleRecords.filter { !$0.isOngoing && $0.periodDays != nil }
        guard !completedRecords.isEmpty else { return nil }
        return CycleCalculator.averagePeriodLength(from: cycleRecords)
    }
    
    /// 周期规律性评估
    var cycleRegularity: String {
        let result = calculator.analyzeCycleRegularity(records: cycleRecords)
        return result.regularity.rawValue
    }
    
    /// 获取周期长度列表（用于统计图表）
    var cycleLengths: [Int] {
        guard cycleRecords.count >= 2 else { return [] }
        
        var lengths: [Int] = []
        let sortedRecords = cycleRecords.sorted { $0.startDate > $1.startDate }
        
        for i in 0..<min(6, sortedRecords.count - 1) {
            let days = sortedRecords[i + 1].startDate.daysBetween(sortedRecords[i].startDate)
            if days > 0 && days < 60 {
                lengths.append(days)
            }
        }
        
        return lengths.reversed()
    }
    
    /// 获取周期开始日期列表（用于统计图表）
    var cycleStartDates: [Date] {
        let sortedRecords = cycleRecords.sorted { $0.startDate > $1.startDate }
        return Array(sortedRecords.prefix(7).map { $0.startDate }.reversed())
    }
    
    /// 最短周期长度
    var shortestCycleLength: Int? {
        let lengths = cycleLengths
        return lengths.isEmpty ? nil : lengths.min()
    }
    
    /// 最长周期长度
    var longestCycleLength: Int? {
        let lengths = cycleLengths
        return lengths.isEmpty ? nil : lengths.max()
    }
    
    /// 常见症状统计
    var topSymptoms: [(symptom: String, count: Int)] {
        let symptomCounts = calculator.analyzeSymptoms(records: cycleRecords)
        return symptomCounts
            .sorted { $0.value > $1.value }
            .prefix(5)
            .map { (symptom: $0.key, count: $0.value) }
    }
}
