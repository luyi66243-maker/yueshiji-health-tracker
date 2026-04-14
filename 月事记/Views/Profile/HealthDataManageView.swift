import SwiftUI
import SwiftData

/// 体检数据管理页面
struct HealthDataManageView: View {
    
    @Environment(\.modelContext) private var modelContext
    @Environment(\.colorScheme) private var colorScheme
    
    @Query(sort: \HealthMetric.recordDate, order: .reverse)
    private var allMetrics: [HealthMetric]
    
    @State private var showingAddMetric = false
    @State private var selectedMetric: HealthMetric?
    @State private var showingTrendView = false
    @State private var selectedMetricType: String = ""
    
    /// 按分类分组的最新指标
    private var latestMetricsByCategory: [String: [HealthMetric]] {
        var result: [String: [HealthMetric]] = [:]
        var latestByType: [String: HealthMetric] = [:]
        
        // 获取每种类型的最新值
        for metric in allMetrics {
            if latestByType[metric.metricType] == nil {
                latestByType[metric.metricType] = metric
            }
        }
        
        // 按分类分组
        for metric in latestByType.values {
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
    
    /// 分类顺序
    private let categoryOrder = ["血常规", "微量元素", "激素"]
    
    var body: some View {
        List {
            ForEach(categoryOrder, id: \.self) { category in
                if let metrics = latestMetricsByCategory[category], !metrics.isEmpty {
                    Section {
                        ForEach(metrics, id: \.metricType) { metric in
                            MetricRowView(metric: metric)
                                .contentShape(Rectangle())
                                .onTapGesture {
                                    selectedMetricType = metric.metricType
                                    showingTrendView = true
                                }
                                .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                    Button(role: .destructive) {
                                        deleteMetric(metric)
                                    } label: {
                                        Label("删除", systemImage: "trash")
                                    }
                                }
                        }
                    } header: {
                        CategoryHeader(category: category)
                    }
                }
            }
            
            if latestMetricsByCategory.isEmpty {
                Section {
                    VStack(spacing: AppConstants.Spacing.md) {
                        Image(systemName: "cross.case")
                            .font(.system(size: 50))
                            .foregroundColor(.textPlaceholder)
                        
                        Text("暂无体检数据")
                            .font(.system(size: AppConstants.FontSize.body))
                            .foregroundColor(.textSecondary)
                        
                        Text("点击右上角「+」添加你的体检数据")
                            .font(.system(size: AppConstants.FontSize.caption))
                            .foregroundColor(.textPlaceholder)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, AppConstants.Spacing.xxl)
                }
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle("体检数据")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    showingAddMetric = true
                } label: {
                    Image(systemName: "plus.circle.fill")
                        .font(.system(size: 22))
                        .foregroundColor(.primaryPink)
                }
            }
        }
        .sheet(isPresented: $showingAddMetric) {
            NavigationStack {
                AddHealthMetricView()
            }
        }
        .navigationDestination(isPresented: $showingTrendView) {
            MetricTrendView(metricType: selectedMetricType)
        }
    }
    
    /// 删除指标
    private func deleteMetric(_ metric: HealthMetric) {
        modelContext.delete(metric)
    }
}

/// 分类标题
struct CategoryHeader: View {
    let category: String
    
    var categoryIcon: String {
        switch category {
        case "血常规": return "drop.fill"
        case "微量元素": return "atom"
        case "激素": return "waveform.path.ecg"
        default: return "cross.case"
        }
    }
    
    var categoryColor: Color {
        switch category {
        case "血常规": return .periodRed
        case "微量元素": return .follicularGreen
        case "激素": return .lavender
        default: return .textSecondary
        }
    }
    
    var body: some View {
        HStack(spacing: AppConstants.Spacing.xs) {
            Image(systemName: categoryIcon)
                .foregroundColor(categoryColor)
                .font(.system(size: 14))
            Text(category)
        }
    }
}

/// 指标行视图
struct MetricRowView: View {
    let metric: HealthMetric
    
    @Environment(\.colorScheme) private var colorScheme
    
    /// 是否超出正常范围
    private var isOutOfRange: Bool {
        guard let range = normalRange else { return false }
        return metric.value < range.min || metric.value > range.max
    }
    
    /// 正常范围
    private var normalRange: (min: Double, max: Double, description: String)? {
        switch metric.metricType {
        case "血红蛋白":
            return (110, 150, "110-150 g/L")
        case "红细胞":
            return (3.5, 5.0, "3.5-5.0 10^12/L")
        case "白细胞":
            return (4.0, 10.0, "4.0-10.0 10^9/L")
        case "血小板":
            return (100, 300, "100-300 10^9/L")
        case "铁":
            return (10.7, 32.2, "10.7-32.2 μmol/L")
        case "钙":
            return (2.1, 2.6, "2.1-2.6 mmol/L")
        case "锌":
            return (11.0, 18.0, "11.0-18.0 μmol/L")
        case "镁":
            return (0.7, 1.0, "0.7-1.0 mmol/L")
        case "维生素D":
            return (30, 100, "30-100 ng/mL")
        case "维生素B12":
            return (200, 900, "200-900 pg/mL")
        case "叶酸":
            return (3.0, 17.0, "3.0-17.0 ng/mL")
        case "雌二醇":
            return (20, 400, "20-400 pg/mL")
        case "孕酮":
            return (0.2, 25, "0.2-25 ng/mL")
        case "黄体生成素":
            return (2, 15, "2-15 mIU/mL")
        case "卵泡刺激素":
            return (3, 20, "3-20 mIU/mL")
        case "睾酮":
            return (15, 70, "15-70 ng/dL")
        case "泌乳素":
            return (3, 25, "3-25 ng/mL")
        default:
            return nil
        }
    }
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(metric.metricType)
                    .font(.system(size: AppConstants.FontSize.body, weight: .medium))
                    .foregroundColor(.textPrimary)
                
                HStack(spacing: AppConstants.Spacing.sm) {
                    Text(metric.recordDate.shortDateString)
                        .font(.system(size: AppConstants.FontSize.caption))
                        .foregroundColor(.textSecondary)
                    
                    if let range = normalRange {
                        Text("正常: \(range.description)")
                            .font(.system(size: AppConstants.FontSize.caption))
                            .foregroundColor(.textPlaceholder)
                    }
                }
            }
            
            Spacer()
            
            HStack(alignment: .lastTextBaseline, spacing: 2) {
                Text(metric.value.toString(decimalPlaces: 1))
                    .font(.system(size: AppConstants.FontSize.title3, weight: .semibold))
                    .foregroundColor(isOutOfRange ? .error : .textPrimary)
                
                Text(metric.unit)
                    .font(.system(size: AppConstants.FontSize.caption))
                    .foregroundColor(.textSecondary)
            }
            
            Image(systemName: "chevron.right")
                .font(.system(size: 12))
                .foregroundColor(.textPlaceholder)
                .padding(.leading, 4)
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    NavigationStack {
        HealthDataManageView()
    }
    .modelContainer(for: [HealthMetric.self], inMemory: true)
}
