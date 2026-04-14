import SwiftUI
import SwiftData

/// 周期数据统计页面
struct CycleHistoryView: View {
    
    @Environment(\.colorScheme) private var colorScheme
    
    @Query(sort: \CycleRecord.startDate, order: .reverse)
    private var cycleRecords: [CycleRecord]
    
    /// 已完成的周期记录（有结束日期的）
    private var completedRecords: [CycleRecord] {
        cycleRecords.filter { !$0.isOngoing }
    }
    
    /// 平均周期长度
    private var averageCycleLength: Int? {
        guard cycleRecords.count >= 2 else { return nil }
        
        var totalDays = 0
        var count = 0
        
        for i in 0..<(cycleRecords.count - 1) {
            let days = cycleRecords[i + 1].startDate.daysBetween(cycleRecords[i].startDate)
            if days > 0 && days < 60 {
                totalDays += abs(days)
                count += 1
            }
        }
        
        return count > 0 ? totalDays / count : nil
    }
    
    /// 平均经期长度
    private var averagePeriodLength: Int? {
        let withPeriodDays = completedRecords.filter { $0.periodDays != nil }
        guard !withPeriodDays.isEmpty else { return nil }
        
        let totalDays = withPeriodDays.compactMap { $0.periodDays }.reduce(0, +)
        return totalDays / withPeriodDays.count
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: AppConstants.Spacing.lg) {
                // 统计摘要
                statisticsSummary
                
                // 周期记录列表
                cycleRecordsList
            }
            .padding(AppConstants.Spacing.md)
        }
        .background(colorScheme == .dark ? Color(.systemBackground) : Color.creamBackground)
        .navigationTitle("周期统计")
        .navigationBarTitleDisplayMode(.inline)
    }
    
    /// 统计摘要
    private var statisticsSummary: some View {
        VStack(spacing: AppConstants.Spacing.md) {
            HStack(spacing: AppConstants.Spacing.md) {
                // 平均周期
                StatisticCard(
                    title: "平均周期",
                    value: averageCycleLength.map { "\($0)" } ?? "--",
                    unit: "天",
                    icon: "calendar.circle.fill",
                    color: .primaryPink
                )
                
                // 平均经期
                StatisticCard(
                    title: "平均经期",
                    value: averagePeriodLength.map { "\($0)" } ?? "--",
                    unit: "天",
                    icon: "drop.circle.fill",
                    color: .periodRed
                )
            }
            
            HStack(spacing: AppConstants.Spacing.md) {
                // 记录次数
                StatisticCard(
                    title: "记录周期",
                    value: "\(cycleRecords.count)",
                    unit: "次",
                    icon: "list.bullet.circle.fill",
                    color: .lavender
                )
                
                // 使用天数
                StatisticCard(
                    title: "使用天数",
                    value: usageDays,
                    unit: "天",
                    icon: "clock.circle.fill",
                    color: .follicularGreen
                )
            }
        }
    }
    
    /// 使用天数
    private var usageDays: String {
        guard let oldest = cycleRecords.last else { return "--" }
        let days = oldest.startDate.daysBetween(Date())
        return "\(abs(days))"
    }
    
    /// 周期记录列表
    private var cycleRecordsList: some View {
        VStack(alignment: .leading, spacing: AppConstants.Spacing.sm) {
            HStack {
                Text("历史周期")
                    .font(.system(size: AppConstants.FontSize.body, weight: .semibold))
                    .foregroundColor(.textPrimary)
                
                Spacer()
                
                Text("共 \(cycleRecords.count) 次")
                    .font(.system(size: AppConstants.FontSize.caption))
                    .foregroundColor(.textSecondary)
            }
            
            if cycleRecords.isEmpty {
                emptyStateView
            } else {
                VStack(spacing: 0) {
                    ForEach(Array(cycleRecords.enumerated()), id: \.element.startDate) { index, record in
                        CycleRecordRow(record: record, index: index)
                        
                        if index < cycleRecords.count - 1 {
                            Divider()
                                .padding(.leading, AppConstants.Spacing.xxl)
                        }
                    }
                }
                .background(colorScheme == .dark ? Color(.secondarySystemBackground) : .white)
                .cornerRadius(AppConstants.CornerRadius.large)
            }
        }
    }
    
    /// 空状态视图
    private var emptyStateView: some View {
        VStack(spacing: AppConstants.Spacing.md) {
            Image(systemName: "calendar.badge.clock")
                .font(.system(size: 50))
                .foregroundColor(.textPlaceholder)
            
            Text("暂无周期记录")
                .font(.system(size: AppConstants.FontSize.body))
                .foregroundColor(.textSecondary)
            
            Text("开始记录你的周期，了解自己的身体规律")
                .font(.system(size: AppConstants.FontSize.caption))
                .foregroundColor(.textPlaceholder)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(AppConstants.Spacing.xxl)
        .background(colorScheme == .dark ? Color(.secondarySystemBackground) : .white)
        .cornerRadius(AppConstants.CornerRadius.large)
    }
}

/// 统计卡片
struct StatisticCard: View {
    let title: String
    let value: String
    let unit: String
    let icon: String
    let color: Color
    
    @Environment(\.colorScheme) private var colorScheme
    
    var body: some View {
        VStack(spacing: AppConstants.Spacing.sm) {
            HStack {
                Image(systemName: icon)
                    .font(.system(size: 16))
                    .foregroundColor(color)
                
                Spacer()
            }
            
            HStack(alignment: .lastTextBaseline, spacing: 2) {
                Text(value)
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(color)
                
                Text(unit)
                    .font(.system(size: AppConstants.FontSize.caption))
                    .foregroundColor(.textSecondary)
            }
            
            Text(title)
                .font(.system(size: AppConstants.FontSize.caption))
                .foregroundColor(.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(AppConstants.Spacing.md)
        .background(color.opacity(colorScheme == .dark ? 0.15 : 0.1))
        .cornerRadius(AppConstants.CornerRadius.medium)
    }
}

/// 周期记录行
struct CycleRecordRow: View {
    let record: CycleRecord
    let index: Int
    
    /// 经量图标
    private var flowIcon: String {
        switch record.flowLevel {
        case "大":
            return "drop.fill"
        case "中":
            return "drop.halffull"
        case "小":
            return "drop"
        default:
            return "drop.halffull"
        }
    }
    
    /// 经量颜色
    private var flowColor: Color {
        switch record.flowLevel {
        case "大":
            return .periodRed
        case "中":
            return .coralAccent
        case "小":
            return .lutealOrange
        default:
            return .coralAccent
        }
    }
    
    var body: some View {
        HStack(spacing: AppConstants.Spacing.md) {
            // 序号
            ZStack {
                Circle()
                    .fill(Color.primaryPink.opacity(0.15))
                    .frame(width: 36, height: 36)
                
                Text("\(index + 1)")
                    .font(.system(size: AppConstants.FontSize.caption, weight: .semibold))
                    .foregroundColor(.primaryPink)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                // 日期范围
                HStack(spacing: 4) {
                    Text(record.startDate.shortDateString)
                        .font(.system(size: AppConstants.FontSize.body, weight: .medium))
                        .foregroundColor(.textPrimary)
                    
                    if let endDate = record.endDate {
                        Text("-")
                            .foregroundColor(.textSecondary)
                        
                        Text(endDate.shortDateString)
                            .font(.system(size: AppConstants.FontSize.body, weight: .medium))
                            .foregroundColor(.textPrimary)
                    } else {
                        Text("(进行中)")
                            .font(.system(size: AppConstants.FontSize.caption))
                            .foregroundColor(.periodRed)
                    }
                }
                
                // 详细信息
                HStack(spacing: AppConstants.Spacing.sm) {
                    if let days = record.periodDays {
                        HStack(spacing: 2) {
                            Image(systemName: "clock")
                                .font(.system(size: 10))
                            Text("\(days)天")
                        }
                        .font(.system(size: AppConstants.FontSize.caption))
                        .foregroundColor(.textSecondary)
                    }
                    
                    HStack(spacing: 2) {
                        Image(systemName: flowIcon)
                            .font(.system(size: 10))
                        Text(record.flowLevel)
                    }
                    .font(.system(size: AppConstants.FontSize.caption))
                    .foregroundColor(flowColor)
                    
                    if !record.symptoms.isEmpty {
                        HStack(spacing: 2) {
                            Image(systemName: "note.text")
                                .font(.system(size: 10))
                            Text("\(record.symptoms.count)个症状")
                        }
                        .font(.system(size: AppConstants.FontSize.caption))
                        .foregroundColor(.textSecondary)
                    }
                }
            }
            
            Spacer()
            
            // 状态指示
            if record.isOngoing {
                Image(systemName: "circle.fill")
                    .font(.system(size: 8))
                    .foregroundColor(.periodRed)
            }
        }
        .padding(.horizontal, AppConstants.Spacing.md)
        .padding(.vertical, AppConstants.Spacing.sm)
    }
}

#Preview {
    NavigationStack {
        CycleHistoryView()
    }
    .modelContainer(for: [CycleRecord.self], inMemory: true)
}
