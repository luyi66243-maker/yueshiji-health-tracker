import SwiftUI
import SwiftData

/// 添加体检数据页面
struct AddHealthMetricView: View {
    
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme
    
    // MARK: - 表单状态
    @State private var selectedCategory: MetricCategory = .bloodRoutine
    @State private var selectedMetricType: MetricType = .hemoglobin
    @State private var valueText: String = ""
    @State private var recordDate: Date = Date()
    @State private var showingSaveAlert = false
    @State private var alertMessage = ""
    
    /// 当前分类下的指标类型
    private var availableMetricTypes: [MetricType] {
        MetricType.allCases.filter { $0.category == selectedCategory }
    }
    
    /// 当前选中指标的单位
    private var currentUnit: String {
        selectedMetricType.defaultUnit
    }
    
    /// 当前选中指标的正常范围描述
    private var normalRangeDescription: String? {
        switch selectedMetricType {
        case .hemoglobin:
            return "女性正常范围：110-150 g/L"
        case .redBloodCell:
            return "女性正常范围：3.5-5.0 10^12/L"
        case .whiteBloodCell:
            return "正常范围：4.0-10.0 10^9/L"
        case .platelet:
            return "正常范围：100-300 10^9/L"
        case .iron:
            return "正常范围：10.7-32.2 μmol/L"
        case .calcium:
            return "正常范围：2.1-2.6 mmol/L"
        case .zinc:
            return "正常范围：11.0-18.0 μmol/L"
        case .magnesium:
            return "正常范围：0.7-1.0 mmol/L"
        case .vitaminD:
            return "正常范围：30-100 ng/mL"
        case .vitaminB12:
            return "正常范围：200-900 pg/mL"
        case .folicAcid:
            return "正常范围：3.0-17.0 ng/mL"
        case .estradiol:
            return "因周期阶段而异：20-400 pg/mL"
        case .progesterone:
            return "因周期阶段而异：0.2-25 ng/mL"
        case .lh:
            return "因周期阶段而异：2-15 mIU/mL"
        case .fsh:
            return "因周期阶段而异：3-20 mIU/mL"
        case .testosterone:
            return "女性正常范围：15-70 ng/dL"
        case .prolactin:
            return "正常范围：3-25 ng/mL"
        }
    }
    
    var body: some View {
        Form {
            // 分类选择
            Section {
                Picker("选择分类", selection: $selectedCategory) {
                    ForEach(MetricCategory.allCases, id: \.self) { category in
                        HStack {
                            Image(systemName: categoryIcon(category))
                            Text(category.rawValue)
                        }
                        .tag(category)
                    }
                }
                .pickerStyle(.segmented)
                .onChange(of: selectedCategory) { _, newValue in
                    // 切换分类时，选择该分类的第一个指标
                    if let firstType = availableMetricTypes.first {
                        selectedMetricType = firstType
                    }
                }
            } header: {
                SectionHeader(title: "指标分类", icon: "folder.fill")
            }
            
            // 指标类型选择
            Section {
                Picker("指标类型", selection: $selectedMetricType) {
                    ForEach(availableMetricTypes, id: \.self) { type in
                        Text(type.rawValue).tag(type)
                    }
                }
            } header: {
                SectionHeader(title: "指标类型", icon: "list.bullet")
            }
            
            // 数值输入
            Section {
                HStack {
                    TextField("输入数值", text: $valueText)
                        .keyboardType(.decimalPad)
                        .font(.system(size: 24, weight: .semibold))
                        .foregroundColor(.primaryPink)
                    
                    Text(currentUnit)
                        .font(.system(size: AppConstants.FontSize.body))
                        .foregroundColor(.textSecondary)
                }
                
                if let rangeDesc = normalRangeDescription {
                    HStack {
                        Image(systemName: "info.circle.fill")
                            .foregroundColor(.info)
                            .font(.system(size: 14))
                        Text(rangeDesc)
                            .font(.system(size: AppConstants.FontSize.caption))
                            .foregroundColor(.textSecondary)
                    }
                }
            } header: {
                SectionHeader(title: "检测数值", icon: "number")
            }
            
            // 日期选择
            Section {
                DatePicker("检测日期", selection: $recordDate, displayedComponents: .date)
                    .datePickerStyle(.graphical)
                    .tint(.primaryPink)
            } header: {
                SectionHeader(title: "检测日期", icon: "calendar")
            }
        }
        .navigationTitle("添加体检数据")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("取消") {
                    dismiss()
                }
                .foregroundColor(.textSecondary)
            }
            
            ToolbarItem(placement: .confirmationAction) {
                Button("保存") {
                    saveMetric()
                }
                .foregroundColor(.primaryPink)
                .fontWeight(.semibold)
                .disabled(valueText.isEmpty)
            }
        }
        .alert(alertMessage, isPresented: $showingSaveAlert) {
            Button("好的") {
                if alertMessage == "保存成功" {
                    dismiss()
                }
            }
        }
    }
    
    /// 分类图标
    private func categoryIcon(_ category: MetricCategory) -> String {
        switch category {
        case .bloodRoutine:
            return "drop.fill"
        case .traceElement:
            return "atom"
        case .hormone:
            return "waveform.path.ecg"
        }
    }
    
    /// 保存指标
    private func saveMetric() {
        guard let value = Double(valueText) else {
            alertMessage = "请输入有效的数值"
            showingSaveAlert = true
            return
        }
        
        let metric = HealthMetric(
            metricType: selectedMetricType.rawValue,
            value: value,
            unit: currentUnit,
            recordDate: recordDate,
            category: selectedCategory.rawValue
        )
        
        modelContext.insert(metric)
        alertMessage = "保存成功"
        showingSaveAlert = true
    }
}

#Preview {
    NavigationStack {
        AddHealthMetricView()
    }
    .modelContainer(for: [HealthMetric.self], inMemory: true)
}
