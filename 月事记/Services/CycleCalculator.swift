import Foundation
import SwiftUI

/// 周期阶段枚举
/// 使用 AppConstants.CyclePhase 的别名以保持兼容
typealias CyclePhase = AppConstants.CyclePhase

/// 周期计算器
/// 负责月经周期相关的计算逻辑
class CycleCalculator {
    
    // MARK: - 静态方法（供 ViewModel 和 Views 使用）
    
    /// 根据历史记录计算平均周期长度
    /// - Parameter records: 周期记录列表（按日期倒序）
    /// - Returns: 平均周期长度（天）
    static func averageCycleLength(from records: [CycleRecord]) -> Int {
        guard records.count >= 2 else {
            return AppConstants.Cycle.defaultCycleLength
        }
        
        var cycleLengths: [Int] = []
        let sortedRecords = records.sorted { $0.startDate > $1.startDate }
        
        for i in 0..<(sortedRecords.count - 1) {
            let days = sortedRecords[i + 1].startDate.daysBetween(sortedRecords[i].startDate)
            if days > 0 && days < 60 { // 过滤异常值
                cycleLengths.append(days)
            }
        }
        
        guard !cycleLengths.isEmpty else {
            return AppConstants.Cycle.defaultCycleLength
        }
        
        return cycleLengths.reduce(0, +) / cycleLengths.count
    }
    
    /// 根据历史记录计算平均经期长度
    /// - Parameter records: 周期记录列表
    /// - Returns: 平均经期长度（天）
    static func averagePeriodLength(from records: [CycleRecord]) -> Int {
        let completedRecords = records.filter { !$0.isOngoing && $0.periodDays != nil }
        guard !completedRecords.isEmpty else {
            return AppConstants.Cycle.defaultPeriodLength
        }
        
        let totalDays = completedRecords.compactMap { $0.periodDays }.reduce(0, +)
        return totalDays / completedRecords.count
    }
    
    /// 预测下次经期开始日期
    /// - Parameters:
    ///   - lastPeriodDate: 上次经期开始日期
    ///   - cycleLength: 周期长度（天）
    /// - Returns: 预测的下次经期日期
    static func predictNextPeriodDate(lastPeriodDate: Date, cycleLength: Int) -> Date {
        // 计算从上次经期到现在经过了多少个完整周期
        let daysSince = lastPeriodDate.startOfDay.daysBetween(Date().startOfDay)
        
        if daysSince < 0 {
            // 上次经期还没开始（预设的未来日期）
            return lastPeriodDate
        }
        
        // 计算下一个周期的开始日期
        let completeCycles = daysSince / cycleLength
        let nextPeriodDate = lastPeriodDate.addDays((completeCycles + 1) * cycleLength)
        
        return nextPeriodDate
    }
    
    /// 判断给定日期处于哪个周期阶段
    /// - Parameters:
    ///   - date: 要判断的日期
    ///   - lastPeriodDate: 上次经期开始日期
    ///   - cycleLength: 周期长度（天）
    ///   - periodLength: 经期长度（天）
    /// - Returns: 周期阶段
    static func currentPhase(for date: Date, lastPeriodDate: Date, cycleLength: Int, periodLength: Int) -> CyclePhase {
        let dayInCycle = dayInCycle(for: date, lastPeriodDate: lastPeriodDate, cycleLength: cycleLength)
        
        // 经期：第1天到经期结束
        if dayInCycle <= periodLength {
            return .menstrual
        }
        
        // 计算排卵日在周期中的位置
        let ovulationDay = cycleLength - 14
        
        // 卵泡期：经期结束后到排卵前3天
        if dayInCycle <= ovulationDay - 2 {
            return .follicular
        }
        
        // 排卵期：排卵日前2天到排卵日后2天（共5天）
        if dayInCycle <= ovulationDay + 2 {
            return .ovulation
        }
        
        // 黄体期：排卵后到下次经期前
        return .luteal
    }
    
    /// 计算排卵日期
    /// - Parameters:
    ///   - lastPeriodDate: 上次经期开始日期
    ///   - cycleLength: 周期长度（天）
    /// - Returns: 预测的排卵日期
    static func ovulationDate(lastPeriodDate: Date, cycleLength: Int) -> Date {
        // 排卵日 = 下次预计经期日 - 14 天
        let nextPeriod = predictNextPeriodDate(lastPeriodDate: lastPeriodDate, cycleLength: cycleLength)
        return nextPeriod.addDays(-14)
    }
    
    /// 获取各阶段的日期范围
    /// - Parameters:
    ///   - lastPeriodDate: 上次经期开始日期
    ///   - cycleLength: 周期长度（天）
    ///   - periodLength: 经期长度（天）
    /// - Returns: 各阶段对应的日期范围字典
    static func phaseRanges(lastPeriodDate: Date, cycleLength: Int, periodLength: Int) -> [CyclePhase: ClosedRange<Date>] {
        var ranges: [CyclePhase: ClosedRange<Date>] = [:]
        
        // 找到当前周期的起始日期
        let daysSince = lastPeriodDate.startOfDay.daysBetween(Date().startOfDay)
        let completeCycles = max(0, daysSince / cycleLength)
        let currentCycleStart = lastPeriodDate.addDays(completeCycles * cycleLength)
        
        // 经期
        let menstrualStart = currentCycleStart
        let menstrualEnd = currentCycleStart.addDays(periodLength - 1)
        ranges[.menstrual] = menstrualStart...menstrualEnd
        
        // 排卵日
        let ovulationDay = cycleLength - 14
        let ovulationDate = currentCycleStart.addDays(ovulationDay - 1)
        
        // 卵泡期
        let follicularStart = menstrualEnd.addDays(1)
        let follicularEnd = ovulationDate.addDays(-3)
        if follicularStart <= follicularEnd {
            ranges[.follicular] = follicularStart...follicularEnd
        }
        
        // 排卵期（排卵日前2天到后2天）
        let ovulationStart = ovulationDate.addDays(-2)
        let ovulationEnd = ovulationDate.addDays(2)
        ranges[.ovulation] = ovulationStart...ovulationEnd
        
        // 黄体期
        let lutealStart = ovulationEnd.addDays(1)
        let lutealEnd = currentCycleStart.addDays(cycleLength - 1)
        if lutealStart <= lutealEnd {
            ranges[.luteal] = lutealStart...lutealEnd
        }
        
        return ranges
    }
    
    /// 当前是经期第几天（如果在经期中）
    /// - Parameters:
    ///   - date: 要判断的日期
    ///   - lastPeriodDate: 上次经期开始日期
    ///   - cycleLength: 周期长度（天）
    ///   - periodLength: 经期长度（天）
    /// - Returns: 经期第几天，如果不在经期中返回 nil
    static func periodDay(for date: Date, lastPeriodDate: Date, cycleLength: Int, periodLength: Int) -> Int? {
        let dayInCycle = dayInCycle(for: date, lastPeriodDate: lastPeriodDate, cycleLength: cycleLength)
        
        if dayInCycle >= 1 && dayInCycle <= periodLength {
            return dayInCycle
        }
        return nil
    }
    
    /// 距离下次经期还有几天
    /// - Parameters:
    ///   - date: 计算基准日期
    ///   - lastPeriodDate: 上次经期开始日期
    ///   - cycleLength: 周期长度（天）
    /// - Returns: 距离下次经期的天数
    static func daysUntilNextPeriod(from date: Date, lastPeriodDate: Date, cycleLength: Int) -> Int {
        let dayInCycle = dayInCycle(for: date, lastPeriodDate: lastPeriodDate, cycleLength: cycleLength)
        return cycleLength - dayInCycle
    }
    
    /// 计算给定日期在周期中的天数（1开始）
    /// - Parameters:
    ///   - date: 要判断的日期
    ///   - lastPeriodDate: 上次经期开始日期
    ///   - cycleLength: 周期长度
    /// - Returns: 周期天数
    static func dayInCycle(for date: Date, lastPeriodDate: Date, cycleLength: Int) -> Int {
        let daysSince = lastPeriodDate.startOfDay.daysBetween(date.startOfDay)
        
        if daysSince < 0 {
            // 日期在上次经期之前，需要反向计算
            let daysBack = abs(daysSince)
            let cyclesBack = (daysBack / cycleLength) + 1
            let adjustedDays = (cyclesBack * cycleLength) + daysSince
            return (adjustedDays % cycleLength) + 1
        }
        
        return (daysSince % cycleLength) + 1
    }
    
    /// 判断日期是否是预测的经期日（非实际记录）
    /// - Parameters:
    ///   - date: 要判断的日期
    ///   - lastPeriodDate: 上次经期开始日期
    ///   - cycleLength: 周期长度
    ///   - periodLength: 经期长度
    ///   - records: 实际的经期记录
    /// - Returns: 是否是预测经期日
    static func isPredictedPeriodDay(_ date: Date, lastPeriodDate: Date, cycleLength: Int, periodLength: Int, records: [CycleRecord]) -> Bool {
        // 先检查是否是实际记录的经期日
        for record in records {
            let endDate = record.endDate ?? record.startDate.addDays(periodLength - 1)
            if date >= record.startDate.startOfDay && date <= endDate.endOfDay {
                return false // 这是实际记录，不是预测
            }
        }
        
        // 检查是否在预测的经期范围内
        let dayInCycle = dayInCycle(for: date, lastPeriodDate: lastPeriodDate, cycleLength: cycleLength)
        return dayInCycle >= 1 && dayInCycle <= periodLength
    }
    
    /// 判断日期是否在实际经期记录中
    /// - Parameters:
    ///   - date: 要判断的日期
    ///   - records: 经期记录列表
    /// - Returns: 是否在经期中
    static func isActualPeriodDay(_ date: Date, records: [CycleRecord]) -> Bool {
        for record in records {
            let endDate = record.endDate ?? Date()
            if date >= record.startDate.startOfDay && date <= endDate.endOfDay {
                return true
            }
        }
        return false
    }
    
    // MARK: - 实例方法（保持向后兼容）
    
    /// 计算当前周期阶段
    func currentPhase(lastPeriodDate: Date, cycleLength: Int, periodLength: Int) -> CyclePhase {
        return CycleCalculator.currentPhase(
            for: Date(),
            lastPeriodDate: lastPeriodDate,
            cycleLength: cycleLength,
            periodLength: periodLength
        )
    }
    
    /// 计算当前是周期第几天
    func dayInCycle(lastPeriodDate: Date, cycleLength: Int) -> Int {
        return CycleCalculator.dayInCycle(
            for: Date(),
            lastPeriodDate: lastPeriodDate,
            cycleLength: cycleLength
        )
    }
    
    /// 预测下次月经日期
    func nextPeriodDate(lastPeriodDate: Date, cycleLength: Int) -> Date {
        return CycleCalculator.predictNextPeriodDate(
            lastPeriodDate: lastPeriodDate,
            cycleLength: cycleLength
        )
    }
    
    /// 计算排卵日期
    func ovulationDate(lastPeriodDate: Date, cycleLength: Int) -> Date {
        return CycleCalculator.ovulationDate(
            lastPeriodDate: lastPeriodDate,
            cycleLength: cycleLength
        )
    }
    
    /// 计算易孕期范围
    func fertilePeriod(ovulationDate: Date) -> (start: Date, end: Date) {
        let start = ovulationDate.addDays(-5)
        let end = ovulationDate.addDays(1)
        return (start, end)
    }
    
    /// 计算安全期范围
    func safePeriods(lastPeriodDate: Date, cycleLength: Int, periodLength: Int) -> [(start: Date, end: Date)] {
        let ovulation = self.ovulationDate(lastPeriodDate: lastPeriodDate, cycleLength: cycleLength)
        let fertile = fertilePeriod(ovulationDate: ovulation)
        let nextPeriod = self.nextPeriodDate(lastPeriodDate: lastPeriodDate, cycleLength: cycleLength)
        
        let periodEnd = lastPeriodDate.addDays(periodLength)
        let safePeriod1 = (start: periodEnd, end: fertile.start.addDays(-1))
        let safePeriod2 = (start: fertile.end.addDays(1), end: nextPeriod.addDays(-1))
        
        return [safePeriod1, safePeriod2]
    }
    
    // MARK: - 周期分析
    
    /// 分析周期规律性
    func analyzeCycleRegularity(records: [CycleRecord]) -> CycleRegularityResult {
        guard records.count >= 3 else {
            return CycleRegularityResult(
                averageCycleLength: nil,
                standardDeviation: nil,
                regularity: .insufficient,
                suggestion: "记录数据不足，请继续记录至少3个完整周期"
            )
        }
        
        var cycleLengths: [Int] = []
        let sortedRecords = records.sorted { $0.startDate > $1.startDate }
        
        for i in 0..<(sortedRecords.count - 1) {
            let days = sortedRecords[i + 1].startDate.daysBetween(sortedRecords[i].startDate)
            if days > 0 && days < 60 {
                cycleLengths.append(days)
            }
        }
        
        guard !cycleLengths.isEmpty else {
            return CycleRegularityResult(
                averageCycleLength: nil,
                standardDeviation: nil,
                regularity: .insufficient,
                suggestion: "无法计算周期长度"
            )
        }
        
        let average = Double(cycleLengths.reduce(0, +)) / Double(cycleLengths.count)
        let sumOfSquares = cycleLengths.reduce(0.0) { $0 + pow(Double($1) - average, 2) }
        let variance = sumOfSquares / Double(cycleLengths.count)
        let stdDev = sqrt(variance)
        
        let regularity: CycleRegularity
        let suggestion: String
        
        if stdDev <= 2 {
            regularity = .veryRegular
            suggestion = "您的周期非常规律，请继续保持良好的生活习惯"
        } else if stdDev <= 4 {
            regularity = .regular
            suggestion = "您的周期较为规律，建议保持充足睡眠和适度运动"
        } else if stdDev <= 7 {
            regularity = .irregular
            suggestion = "您的周期有一定波动，建议关注压力管理和饮食调节"
        } else {
            regularity = .veryIrregular
            suggestion = "您的周期波动较大，建议咨询医生排除健康问题"
        }
        
        return CycleRegularityResult(
            averageCycleLength: Int(average.rounded()),
            standardDeviation: stdDev,
            regularity: regularity,
            suggestion: suggestion
        )
    }
    
    /// 分析经期症状趋势
    func analyzeSymptoms(records: [CycleRecord]) -> [String: Int] {
        var symptomCounts: [String: Int] = [:]
        
        for record in records {
            for symptom in record.symptoms {
                symptomCounts[symptom, default: 0] += 1
            }
        }
        
        return symptomCounts
    }
    
    /// 判断某日期是否是经期
    func isPeriodDay(_ date: Date, records: [CycleRecord]) -> Bool {
        return CycleCalculator.isActualPeriodDay(date, records: records)
    }
    
    /// 获取日期对应的周期阶段
    func phaseForDate(_ date: Date, lastPeriodDate: Date, cycleLength: Int, periodLength: Int) -> CyclePhase {
        return CycleCalculator.currentPhase(
            for: date,
            lastPeriodDate: lastPeriodDate,
            cycleLength: cycleLength,
            periodLength: periodLength
        )
    }
}

// MARK: - 周期规律性结果
struct CycleRegularityResult {
    let averageCycleLength: Int?
    let standardDeviation: Double?
    let regularity: CycleRegularity
    let suggestion: String
}

// MARK: - 周期规律性枚举
enum CycleRegularity: String {
    case veryRegular = "非常规律"
    case regular = "较为规律"
    case irregular = "一般"
    case veryIrregular = "不太规律"
    case insufficient = "数据不足"
}
