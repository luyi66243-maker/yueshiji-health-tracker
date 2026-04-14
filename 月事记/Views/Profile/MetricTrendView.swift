import SwiftUI
import SwiftData
import Charts

/// 体检指标趋势图页面
struct MetricTrendView: View {
    
    let metricType: String
    
    @Environment(\.modelContext) private var modelContext
    @Environment(\.colorScheme) private var colorScheme
    
    @Query(sort: \HealthMetric.recordDate)
    private var allMetrics: [HealthMetric]
    
    /// 当前类型的历史数据
    private var historyData: [HealthMetric] {
        allMetrics.filter { $0.metricType == metricType }
    }
    
    /// 最新值
    private var latestMetric: HealthMetric? {
        historyData.last
    }
    
    /// 正常范围
    private var normalRange: (min: Double, max: Double)? {
        switch metricType {
        case "血红蛋白":
            return (110, 150)
        case "红细胞":
            return (3.5, 5.0)
        case "白细胞":
            return (4.0, 10.0)
        case "血小板":
            return (100, 300)
        case "铁":
            return (10.7, 32.2)
        case "钙":
            return (2.1, 2.6)
        case "锌":
            return (11.0, 18.0)
        case "镁":
            return (0.7, 1.0)
        case "维生素D":
            return (30, 100)
        case "维生素B12":
            return (200, 900)
        case "叶酸":
            return (3.0, 17.0)
        case "雌二醇":
            return (20, 400)
        case "孕酮":
            return (0.2, 25)
        case "黄体生成素":
            return (2, 15)
        case "卵泡刺激素":
            return (3, 20)
        case "睾酮":
            return (15, 70)
        case "泌乳素":
            return (3, 25)
        default:
            return nil
        }
    }
    
    /// 单位
    private var unit: String {
        latestMetric?.unit ?? ""
    }
    
    /// Y轴范围
    private var yAxisRange: ClosedRange<Double> {
        guard !historyData.isEmpty else { return 0...100 }
        
        let values = historyData.map { $0.value }
        var minValue = values.min() ?? 0
        var maxValue = values.max() ?? 100
        
        // 包含正常范围
        if let range = normalRange {
            minValue = min(minValue, range.min)
            maxValue = max(maxValue, range.max)
        }
        
        // 添加一点边距
        let padding = (maxValue - minValue) * 0.1
        return (minValue - padding)...(maxValue + padding)
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: AppConstants.Spacing.lg) {
                // 最新数值卡片
                if let latest = latestMetric {
                    latestValueCard(latest)
                }
                
                // 趋势图
                if historyData.count >= 2 {
                    trendChartCard
                } else if historyData.count == 1 {
                    singleDataHint
                } else {
                    noDataHint
                }
                
                // 历史记录列表
                if !historyData.isEmpty {
                    historyListCard
                }
            }
            .padding(AppConstants.Spacing.md)
        }
        .background(colorScheme == .dark ? Color(.systemBackground) : Color.creamBackground)
        .navigationTitle(metricType)
        .navigationBarTitleDisplayMode(.inline)
    }
    
    /// 最新数值卡片
    private func latestValueCard(_ metric: HealthMetric) -> some View {
        VStack(spacing: AppConstants.Spacing.sm) {
            Text("最新检测值")
                .font(.system(size: AppConstants.FontSize.caption))
                .foregroundColor(.textSecondary)
            
            HStack(alignment: .lastTextBaseline, spacing: 4) {
                Text(metric.value.toString(decimalPlaces: 1))
                    .font(.system(size: 48, weight: .bold))
                    .foregroundColor(valueColor(metric.value))
                
                Text(unit)
                    .font(.system(size: AppConstants.FontSize.body))
                    .foregroundColor(.textSecondary)
            }
            
            Text(metric.recordDate.fullDateString)
                .font(.system(size: AppConstants.FontSize.caption))
                .foregroundColor(.textPlaceholder)
            
            if let range = normalRange {
                HStack(spacing: AppConstants.Spacing.xs) {
                    Circle()
                        .fill(valueColor(metric.value))
                        .frame(width: 8, height: 8)
                    
                    Text(valueStatus(metric.value))
                        .font(.system(size: AppConstants.FontSize.caption))
                        .foregroundColor(valueColor(metric.value))
                    
                    Text("(正常范围: \(range.min.toString(decimalPlaces: 1))-\(range.max.toString(decimalPlaces: 1)))")
                        .font(.system(size: AppConstants.FontSize.caption))
                        .foregroundColor(.textPlaceholder)
                }
            }
        }
        .frame(maxWidth: .infinity)
        .padding(AppConstants.Spacing.lg)
        .background(colorScheme == .dark ? Color(.secondarySystemBackground) : .white)
        .cornerRadius(AppConstants.CornerRadius.large)
    }
    
    /// 值的颜色
    private func valueColor(_ value: Double) -> Color {
        guard let range = normalRange else { return .textPrimary }
        
        if value < range.min {
            return .warning
        } else if value > range.max {
            return .error
        } else {
            return .success
        }
    }
    
    /// 值的状态
    private func valueStatus(_ value: Double) -> String {
        guard let range = normalRange else { return "" }
        
        if value < range.min {
            return "偏低"
        } else if value > range.max {
            return "偏高"
        } else {
            return "正常"
        }
    }
    
    /// 趋势图卡片
    private var trendChartCard: some View {
        VStack(alignment: .leading, spacing: AppConstants.Spacing.md) {
            Text("变化趋势")
                .font(.system(size: AppConstants.FontSize.body, weight: .semibold))
                .foregroundColor(.textPrimary)
            
            Chart {
                // 正常范围区域
                if let range = normalRange {
                    RectangleMark(
                        xStart: nil,
                        xEnd: nil,
                        yStart: .value("Min", range.min),
                        yEnd: .value("Max", range.max)
                    )
                    .foregroundStyle(Color.success.opacity(0.15))
                }
                
                // 数据点和折线
                ForEach(historyData, id: \.recordDate) { metric in
                    LineMark(
                        x: .value("日期", metric.recordDate),
                        y: .value("数值", metric.value)
                    )
                    .foregroundStyle(Color.primaryPink)
                    .lineStyle(StrokeStyle(lineWidth: 2))
                    
                    PointMark(
                        x: .value("日期", metric.recordDate),
                        y: .value("数值", metric.value)
                    )
                    .foregroundStyle(valueColor(metric.value))
                    .symbolSize(60)
                }
                
                // 最新值标注
                if let latest = latestMetric {
                    PointMark(
                        x: .value("日期", latest.recordDate),
                        y: .value("数值", latest.value)
                    )
                    .foregroundStyle(Color.primaryPink)
                    .symbolSize(100)
                    .annotation(position: .top) {
                        Text(latest.value.toString(decimalPlaces: 1))
                            .font(.system(size: AppConstants.FontSize.caption, weight: .semibold))
                            .foregroundColor(.primaryPink)
                    }
                }
            }
            .chartYScale(domain: yAxisRange)
            .chartXAxis {
                AxisMarks(values: .automatic) { value in
                    AxisValueLabel {
                        if let date = value.as(Date.self) {
                            Text(date.formatted(.dateTime.month().day()))
                                .font(.system(size: 10))
                        }
                    }
                    AxisGridLine()
                }
            }
            .chartYAxis {
                AxisMarks(position: .leading) { value in
                    AxisValueLabel {
                        if let doubleValue = value.as(Double.self) {
                            Text(doubleValue.toString(decimalPlaces: 0))
                                .font(.system(size: 10))
                        }
                    }
                    AxisGridLine()
                }
            }
            .frame(height: 250)
        }
        .padding(AppConstants.Spacing.md)
        .background(colorScheme == .dark ? Color(.secondarySystemBackground) : .white)
        .cornerRadius(AppConstants.CornerRadius.large)
    }
    
    /// 单条数据提示
    private var singleDataHint: some View {
        VStack(spacing: AppConstants.Spacing.md) {
            Image(systemName: "chart.line.uptrend.xyaxis")
                .font(.system(size: 40))
                .foregroundColor(.textPlaceholder)
            
            Text("添加更多数据后可查看趋势变化")
                .font(.system(size: AppConstants.FontSize.body))
                .foregroundColor(.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(AppConstants.Spacing.xxl)
        .background(colorScheme == .dark ? Color(.secondarySystemBackground) : .white)
        .cornerRadius(AppConstants.CornerRadius.large)
    }
    
    /// 无数据提示
    private var noDataHint: some View {
        VStack(spacing: AppConstants.Spacing.md) {
            Image(systemName: "chart.line.uptrend.xyaxis")
                .font(.system(size: 40))
                .foregroundColor(.textPlaceholder)
            
            Text("暂无检测数据")
                .font(.system(size: AppConstants.FontSize.body))
                .foregroundColor(.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(AppConstants.Spacing.xxl)
        .background(colorScheme == .dark ? Color(.secondarySystemBackground) : .white)
        .cornerRadius(AppConstants.CornerRadius.large)
    }
    
    /// 历史记录列表
    private var historyListCard: some View {
        VStack(alignment: .leading, spacing: AppConstants.Spacing.sm) {
            Text("历史记录")
                .font(.system(size: AppConstants.FontSize.body, weight: .semibold))
                .foregroundColor(.textPrimary)
            
            VStack(spacing: 0) {
                ForEach(historyData.reversed(), id: \.recordDate) { metric in
                    HStack {
                        Text(metric.recordDate.fullDateString)
                            .font(.system(size: AppConstants.FontSize.body))
                            .foregroundColor(.textPrimary)
                        
                        Spacer()
                        
                        HStack(alignment: .lastTextBaseline, spacing: 2) {
                            Text(metric.value.toString(decimalPlaces: 1))
                                .font(.system(size: AppConstants.FontSize.body, weight: .medium))
                                .foregroundColor(valueColor(metric.value))
                            
                            Text(unit)
                                .font(.system(size: AppConstants.FontSize.caption))
                                .foregroundColor(.textSecondary)
                        }
                    }
                    .padding(.vertical, AppConstants.Spacing.sm)
                    
                    if metric.recordDate != historyData.first?.recordDate {
                        Divider()
                    }
                }
            }
        }
        .padding(AppConstants.Spacing.md)
        .background(colorScheme == .dark ? Color(.secondarySystemBackground) : .white)
        .cornerRadius(AppConstants.CornerRadius.large)
    }
}

#Preview {
    NavigationStack {
        MetricTrendView(metricType: "血红蛋白")
    }
    .modelContainer(for: [HealthMetric.self], inMemory: true)
}
