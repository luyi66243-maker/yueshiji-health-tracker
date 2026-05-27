import Charts
import Observation
import SwiftData
import SwiftUI

/// 周期统计视图
/// 显示周期数据统计和图表
struct CycleStatsView: View {
    
    @Environment(\.dismiss) private var dismiss
    
    /// 视图模型
    @Bindable var viewModel: CycleViewModel
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: AppConstants.Spacing.lg) {
                    // 概览卡片
                    overviewCard
                    
                    // 周期长度图表
                    cycleLengthChart
                    
                    // 详细统计
                    detailStats
                    
                    // 常见症状
                    symptomsStats
                }
                .padding(AppConstants.Spacing.md)
            }
            .background(Color.creamBackground)
            .navigationTitle("周期统计")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("完成") {
                        dismiss()
                    }
                    .foregroundColor(.primaryPink)
                }
            }
        }
    }
    
    // MARK: - 概览卡片
    
    private var overviewCard: some View {
        VStack(spacing: AppConstants.Spacing.md) {
            HStack {
                Text("周期概览")
                    .font(.system(size: AppConstants.FontSize.body, weight: .semibold))
                    .foregroundColor(.textPrimary)
                
                Spacer()
                
                Text(viewModel.cycleRegularity)
                    .font(.system(size: AppConstants.FontSize.caption, weight: .medium))
                    .foregroundColor(.follicularGreen)
                    .padding(.horizontal, 10)
                    .padding(.vertical, AppConstants.Spacing.xs)
                    .background(Color.follicularGreen.opacity(0.15))
                    .cornerRadius(AppConstants.CornerRadius.pill)
            }
            
            HStack(spacing: AppConstants.Spacing.lg) {
                overviewItem(
                    title: "平均周期",
                    value: viewModel.averageCycleLength.map { "\($0)" } ?? "--",
                    unit: "天",
                    color: .lavender
                )
                
                Divider()
                    .frame(height: 50)
                
                overviewItem(
                    title: "平均经期",
                    value: viewModel.averagePeriodLength.map { "\($0)" } ?? "--",
                    unit: "天",
                    color: .periodRed
                )
                
                Divider()
                    .frame(height: 50)
                
                overviewItem(
                    title: "记录次数",
                    value: "\(viewModel.cycleRecords.count)",
                    unit: "次",
                    color: .primaryPink
                )
            }
        }
        .padding(AppConstants.Spacing.md)
        .background(Color.cardBackground)
        .cornerRadius(AppConstants.CornerRadius.large)
        .shadow(AppConstants.Shadow.card)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("周期概览")
    }
    
    private func overviewItem(title: String, value: String, unit: String, color: Color) -> some View {
        VStack(spacing: 4) {
            Text(title)
                .accessibilityHidden(true)
                .font(.system(size: AppConstants.FontSize.caption))
                .foregroundColor(.textSecondary)
            
            HStack(alignment: .lastTextBaseline, spacing: 2) {
                Text(value)
                    .font(.system(size: AppConstants.FontSize.title2, weight: .bold, design: .rounded))
                    .foregroundColor(color)
                
                Text(unit)
                    .font(.system(size: AppConstants.FontSize.caption))
                    .foregroundColor(.textSecondary)
            }
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text("\(title) \(value)\(unit)"))
    }
    
    // MARK: - 周期长度图表
    
    private var cycleLengthChart: some View {
        VStack(alignment: .leading, spacing: AppConstants.Spacing.md) {
            Text("近期周期长度")
                .font(.system(size: AppConstants.FontSize.body, weight: .semibold))
                .foregroundColor(.textPrimary)
            
            if viewModel.cycleLengths.count >= 2 {
                // 使用 Swift Charts
                let chartData = createChartData()
                
                Chart {
                    ForEach(chartData) { item in
                        BarMark(
                            x: .value("周期", item.label),
                            y: .value("天数", item.length)
                        )
                        .foregroundStyle(barColor(for: item.length))
                        .cornerRadius(AppConstants.CornerRadius.small)
                        .annotation(position: .top) {
                            Text("\(item.length)")
                                .accessibilityHidden(true)
                                .font(.system(size: AppConstants.FontSize.tiny, weight: .medium))
                                .foregroundColor(.textSecondary)
                        }
                    }
                    
                    // 平均线
                    if let avg = viewModel.averageCycleLength {
                        RuleMark(y: .value("平均", avg))
                            .foregroundStyle(Color.lavender.opacity(0.8))
                            .lineStyle(StrokeStyle(lineWidth: 2, dash: [5, 3]))
                            .annotation(position: .trailing, alignment: .trailing) {
                                Text("平均 \(avg)天")
                                    .accessibilityHidden(true)
                                    .font(.system(size: AppConstants.FontSize.tiny))
                                    .foregroundColor(.lavender)
                            }
                    }
                }
                .chartYScale(domain: 20...40)
                .chartXAxis {
                    AxisMarks { _ in
                        AxisValueLabel()
                            .foregroundStyle(Color.textSecondary)
                    }
                }
                .chartYAxis {
                    AxisMarks(position: .leading) { _ in
                        AxisGridLine()
                            .foregroundStyle(Color.divider)
                        AxisValueLabel()
                            .foregroundStyle(Color.textSecondary)
                    }
                }
                .frame(height: 200)
            } else {
                // 数据不足时的占位
                VStack(spacing: AppConstants.Spacing.sm) {
                    Image(systemName: "chart.bar.fill")
                        .accessibilityHidden(true)
                        .font(.system(size: AppConstants.FontSize.jumbo))
                        .foregroundColor(.primaryPink.opacity(0.3))
                    
                    Text("需要至少2条记录才能生成图表")
                        .accessibilityHidden(true)
                        .font(.system(size: AppConstants.FontSize.caption))
                        .foregroundColor(.textPlaceholder)
                }
                .frame(height: 200)
                .frame(maxWidth: .infinity)
            }
        }
        .padding(AppConstants.Spacing.md)
        .background(Color.cardBackground)
        .cornerRadius(AppConstants.CornerRadius.large)
        .shadow(AppConstants.Shadow.card)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("近期周期长度图表")
        .accessibilityHint("展示最近几个周期的天数变化")
    }
    
    /// 创建图表数据
    private func createChartData() -> [CycleChartData] {
        let lengths = viewModel.cycleLengths
        let dates = viewModel.cycleStartDates
        
        var data: [CycleChartData] = []
        
        for i in 0..<min(lengths.count, 6) {
            let label: String
            if i < dates.count {
                label = dates[i].formatted(format: "M月")
            } else {
                label = "周期\(i + 1)"
            }
            
            data.append(CycleChartData(
                id: i,
                label: label,
                length: lengths[i]
            ))
        }
        
        return data
    }
    
    /// 根据周期长度返回颜色
    private func barColor(for length: Int) -> Color {
        if length < 24 {
            return .coralAccent
        } else if length > 35 {
            return .lutealOrange
        } else {
            return .primaryPink
        }
    }
    
    // MARK: - 详细统计
    
    private var detailStats: some View {
        VStack(alignment: .leading, spacing: AppConstants.Spacing.md) {
            Text("详细数据")
                .font(.system(size: AppConstants.FontSize.body, weight: .semibold))
                .foregroundColor(.textPrimary)
            
            VStack(spacing: AppConstants.Spacing.sm) {
                statRow(
                    icon: "arrow.down.circle.fill",
                    iconColor: .follicularGreen,
                    title: "最短周期",
                    value: viewModel.shortestCycleLength.map { "\($0) 天" } ?? "--"
                )
                
                Divider()
                
                statRow(
                    icon: "arrow.up.circle.fill",
                    iconColor: .coralAccent,
                    title: "最长周期",
                    value: viewModel.longestCycleLength.map { "\($0) 天" } ?? "--"
                )
                
                Divider()
                
                statRow(
                    icon: "waveform.path.ecg",
                    iconColor: .lavender,
                    title: "周期波动",
                    value: cycleVariation
                )
                
                Divider()
                
                statRow(
                    icon: "calendar.badge.clock",
                    iconColor: .ovulationPurple,
                    title: "下次预计",
                    value: viewModel.nextPeriodDate.shortDateString
                )
            }
        }
        .padding(AppConstants.Spacing.md)
        .background(Color.cardBackground)
        .cornerRadius(AppConstants.CornerRadius.large)
        .shadow(AppConstants.Shadow.card)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("详细数据")
    }
    
    /// 周期波动描述
    private var cycleVariation: String {
        guard let shortest = viewModel.shortestCycleLength,
              let longest = viewModel.longestCycleLength else {
            return "--"
        }
        
        let variation = longest - shortest
        if variation <= 2 {
            return "±\(variation) 天（非常稳定）"
        } else if variation <= 5 {
            return "±\(variation) 天（较稳定）"
        } else {
            return "±\(variation) 天（波动较大）"
        }
    }
    
    private func statRow(icon: String, iconColor: Color, title: String, value: String) -> some View {
        HStack {
            Image(systemName: icon)
                .accessibilityHidden(true)
                .font(.system(size: AppConstants.FontSize.title3))
                .foregroundColor(iconColor)
                .frame(width: AppConstants.IconSize.display)
            
            Text(title)
                .font(.system(size: AppConstants.FontSize.body))
                .foregroundColor(.textPrimary)
            
            Spacer()
            
            Text(value)
                .font(.system(size: AppConstants.FontSize.body, weight: .medium))
                .foregroundColor(.textSecondary)
        }
        .padding(.vertical, AppConstants.Spacing.xs)
    }
    
    // MARK: - 常见症状统计
    
    private var symptomsStats: some View {
        VStack(alignment: .leading, spacing: AppConstants.Spacing.md) {
            Text("常见症状")
                .font(.system(size: AppConstants.FontSize.body, weight: .semibold))
                .foregroundColor(.textPrimary)
            
            if viewModel.topSymptoms.isEmpty {
                VStack(spacing: AppConstants.Spacing.sm) {
                    Image(systemName: "heart.text.square")
                        .accessibilityHidden(true)
                        .font(.system(size: AppConstants.FontSize.display))
                        .foregroundColor(.primaryPink.opacity(0.3))
                    
                    Text("暂无症状记录")
                        .font(.system(size: AppConstants.FontSize.caption))
                        .foregroundColor(.textPlaceholder)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, AppConstants.Spacing.lg)
            } else {
                VStack(spacing: AppConstants.Spacing.sm) {
                    ForEach(viewModel.topSymptoms, id: \.symptom) { item in
                        symptomRow(symptom: item.symptom, count: item.count)
                    }
                }
            }
        }
        .padding(AppConstants.Spacing.md)
        .background(Color.cardBackground)
        .cornerRadius(AppConstants.CornerRadius.large)
        .shadow(AppConstants.Shadow.card)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("常见症状统计")
    }
    
    private func symptomRow(symptom: String, count: Int) -> some View {
        let maxCount = viewModel.topSymptoms.first?.count ?? 1
        let progress = Double(count) / Double(maxCount)
        
        return HStack {
            Text(symptom)
                .font(.system(size: AppConstants.FontSize.body))
                .foregroundColor(.textPrimary)
                .frame(width: 80, alignment: .leading)
            
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 4)
                        .accessibilityHidden(true)
                        .fill(Color.lightGrayBackground)
                        .frame(height: 8)
                    
                    RoundedRectangle(cornerRadius: 4)
                        .accessibilityHidden(true)
                        .fill(
                            LinearGradient(
                                colors: [.primaryPink, .lavender],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: geometry.size.width * progress, height: 8)
                }
            }
            .frame(height: 8)
            
            Text("\(count)次")
                .font(.system(size: AppConstants.FontSize.caption))
                .foregroundColor(.textSecondary)
                .frame(width: 40, alignment: .trailing)
        }
    }
}

// MARK: - 图表数据模型

struct CycleChartData: Identifiable {
    let id: Int
    let label: String
    let length: Int
}

#Preview {
    CycleStatsView(viewModel: CycleViewModel())
}
