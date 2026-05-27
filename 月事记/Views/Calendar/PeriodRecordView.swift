import Observation
import SwiftUI
import SwiftData

/// 经期记录视图
/// 快捷记录经期开始/结束
struct PeriodRecordView: View {
    
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    
    /// 视图模型
    @Bindable var viewModel: CycleViewModel
    
    /// 当前选择的操作类型
    @State private var recordType: RecordType = .start
    
    /// 选择的日期
    @State private var selectedDate: Date = Date()
    
    /// 是否显示日期选择器
    @State private var showDatePicker: Bool = false
    
    /// 是否显示确认对话框
    @State private var showConfirmation: Bool = false
    
    /// 是否已保存
    @State private var isSaved: Bool = false
    
    /// 选择的经量等级
    @State private var selectedFlowLevel: CycleFlowLevel = .medium
    
    /// 当前是否有进行中的经期
    private var hasOngoingPeriod: Bool {
        viewModel.cycleRecords.first?.isOngoing ?? false
    }
    
    /// 进行中的经期开始日期
    private var ongoingPeriodStartDate: Date? {
        guard let record = viewModel.cycleRecords.first, record.isOngoing else {
            return nil
        }
        return record.startDate
    }
    
    var body: some View {
        NavigationStack {
            VStack(spacing: AppConstants.Spacing.lg) {
                // 操作类型选择
                recordTypeSelector
                
                // 日期选择
                dateSelector
                
                // 经量选择
                if recordType == .start {
                    flowLevelSelector
                }
                
                // 当前状态提示
                statusInfo
                
                Spacer()
                
                // 操作按钮
                actionButton
            }
            .padding(AppConstants.Spacing.md)
            .background(Color.creamBackground)
            .navigationTitle("记录经期")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("取消") {
                        dismiss()
                    }
                    .foregroundColor(.textSecondary)
                }
            }
            .confirmationDialog(
                "确认记录",
                isPresented: $showConfirmation,
                titleVisibility: .visible
            ) {
                Button("确认") {
                    performRecord()
                }
                Button("取消", role: .cancel) {}
            } message: {
                Text(confirmationMessage)
            }
        }
    }
    
    // MARK: - 操作类型选择
    
    private var recordTypeSelector: some View {
        VStack(alignment: .leading, spacing: AppConstants.Spacing.sm) {
            Text("选择操作")
                .accessibilityAddTraits(.isHeader)
                .font(.system(size: AppConstants.FontSize.body, weight: .semibold))
                .foregroundColor(.textPrimary)
            
            HStack(spacing: AppConstants.Spacing.md) {
                // 经期开始按钮
                recordTypeButton(
                    type: .start,
                    title: "经期来了",
                    icon: "drop.fill",
                    color: .periodRed,
                    disabled: hasOngoingPeriod
                )
                
                // 经期结束按钮
                recordTypeButton(
                    type: .end,
                    title: "经期结束",
                    icon: "checkmark.circle.fill",
                    color: .follicularGreen,
                    disabled: !hasOngoingPeriod
                )
            }
        }
        .padding(AppConstants.Spacing.md)
        .background(Color.cardBackground)
        .cornerRadius(AppConstants.CornerRadius.large)
        .shadow(AppConstants.Shadow.card)
        .accessibilityElement(children: .combine)
    }
    
    private func recordTypeButton(type: RecordType, title: String, icon: String, color: Color, disabled: Bool) -> some View {
        Button {
            if !disabled {
                withAnimation(.spring(response: 0.3)) {
                    recordType = type
                    if type == .end, let startDate = ongoingPeriodStartDate {
                        // 结束日期默认为今天，但不能早于开始日期
                        selectedDate = max(Date(), startDate)
                    } else {
                        selectedDate = Date()
                    }
                }
            }
        } label: {
            VStack(spacing: AppConstants.Spacing.sm) {
                ZStack {
                    Circle()
                        .fill(
                            disabled
                                ? Color.lightGrayBackground
                                : (recordType == type ? color.opacity(0.2) : Color.lightGrayBackground)
                        )
                        .frame(width: AppConstants.IconSize.showcase, height: AppConstants.IconSize.showcase)
                    
                    Image(systemName: icon)
                        .font(.system(size: AppConstants.FontSize.title1))
                        .foregroundColor(disabled ? .textDisabled : (recordType == type ? color : .textSecondary))
                }
                
                Text(title)
                    .font(.system(size: AppConstants.FontSize.body, weight: .medium))
                    .foregroundColor(disabled ? .textDisabled : (recordType == type ? color : .textSecondary))
                
                if disabled {
                    Text(type == .start ? "已有进行中经期" : "无进行中经期")
                        .font(.system(size: AppConstants.FontSize.tiny))
                        .foregroundColor(.textPlaceholder)
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, AppConstants.Spacing.md)
            .background(
                RoundedRectangle(cornerRadius: AppConstants.CornerRadius.medium)
                    .stroke(
                        recordType == type && !disabled ? color : Color.clear,
                        lineWidth: 2
                    )
            )
        }
        .disabled(disabled)
        .accessibilityLabel(Text(title))
        .accessibilityHint(Text(disabled ? (type == .start ? "已有进行中经期，无法选择" : "无进行中经期，无法选择") : (type == .start ? "记录经期开始日期" : "记录经期结束日期")))
    }
    
    // MARK: - 日期选择
    
    private var dateSelector: some View {
        VStack(alignment: .leading, spacing: AppConstants.Spacing.sm) {
            Text(recordType == .start ? "经期开始日期" : "经期结束日期")
                .font(.system(size: AppConstants.FontSize.body, weight: .semibold))
                .foregroundColor(.textPrimary)
            
            Button {
                withAnimation {
                    showDatePicker.toggle()
                }
            } label: {
                HStack {
                    Image(systemName: "calendar")
                        .foregroundColor(.primaryPink)
                    
                    Text(selectedDate.fullDateString)
                        .font(.system(size: AppConstants.FontSize.body))
                        .foregroundColor(.textPrimary)
                    
                    if selectedDate.isToday {
                        Text("今天")
                            .font(.system(size: AppConstants.FontSize.caption))
                            .foregroundColor(.primaryPink)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 2)
                            .background(Color.primaryPink.opacity(0.1))
                            .cornerRadius(AppConstants.CornerRadius.medium)
                    }
                    
                    Spacer()
                    
                    Image(systemName: showDatePicker ? "chevron.up" : "chevron.down")
                        .foregroundColor(.textSecondary)
                        .font(.system(size: AppConstants.FontSize.small))
                }
                .padding(AppConstants.Spacing.md)
                .background(Color.lightGrayBackground)
                .cornerRadius(AppConstants.CornerRadius.medium)
            }
            
            if showDatePicker {
                DatePicker(
                    "",
                    selection: $selectedDate,
                    in: datePickerRange,
                    displayedComponents: .date
                )
                .datePickerStyle(.graphical)
                .tint(.primaryPink)
                .padding(.top, AppConstants.Spacing.sm)
            }
        }
        .padding(AppConstants.Spacing.md)
        .background(Color.cardBackground)
        .cornerRadius(AppConstants.CornerRadius.large)
        .shadow(AppConstants.Shadow.card)
        .accessibilityElement(children: .contain)
    }
    
    /// 日期选择范围
    private var datePickerRange: ClosedRange<Date> {
        if recordType == .end, let startDate = ongoingPeriodStartDate {
            return startDate...Date()
        } else {
            // 最多可以回溯60天
            let minDate = Date().addDays(-60)
            return minDate...Date()
        }
    }
    
    // MARK: - 状态提示
    
    private var statusInfo: some View {
        VStack(spacing: AppConstants.Spacing.sm) {
            if hasOngoingPeriod, let startDate = ongoingPeriodStartDate {
                // 显示当前经期信息
                HStack(spacing: AppConstants.Spacing.sm) {
                    Image(systemName: "info.circle.fill")
                        .foregroundColor(.periodRed)
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text("当前经期进行中")
                            .font(.system(size: AppConstants.FontSize.body, weight: .medium))
                            .foregroundColor(.textPrimary)
                        
                        Text("开始日期：\(startDate.fullDateString)（第 \(startDate.daysBetween(Date()) + 1) 天）")
                            .font(.system(size: AppConstants.FontSize.caption))
                            .foregroundColor(.textSecondary)
                    }
                    
                    Spacer()
                }
                .padding(AppConstants.Spacing.md)
                .background(Color.periodRed.opacity(0.1))
                .cornerRadius(AppConstants.CornerRadius.medium)
                .accessibilityElement(children: .combine)
            } else {
                // 显示预测信息
                if let nextPeriod = viewModel.nextPeriodDate as Date?,
                   viewModel.daysUntilNextPeriod > 0 {
                    HStack(spacing: AppConstants.Spacing.sm) {
                        Image(systemName: "calendar.badge.clock")
                            .foregroundColor(.lavender)
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Text("预计下次经期")
                                .font(.system(size: AppConstants.FontSize.body, weight: .medium))
                                .foregroundColor(.textPrimary)
                            
                            Text("\(nextPeriod.fullDateString)（还有 \(viewModel.daysUntilNextPeriod) 天）")
                                .font(.system(size: AppConstants.FontSize.caption))
                                .foregroundColor(.textSecondary)
                        }
                        
                        Spacer()
                    }
                    .padding(AppConstants.Spacing.md)
                    .background(Color.lavender.opacity(0.1))
                    .cornerRadius(AppConstants.CornerRadius.medium)
                    .accessibilityElement(children: .combine)
                }
            }
        }
        .padding(AppConstants.Spacing.md)
        .background(Color.cardBackground)
        .cornerRadius(AppConstants.CornerRadius.large)
        .shadow(AppConstants.Shadow.card)
        .accessibilityElement(children: .contain)
    }
    
    // MARK: - 操作按钮
    
    private var actionButton: some View {
        Button {
            showConfirmation = true
        } label: {
            HStack {
                if isSaved {
                    Image(systemName: "checkmark.circle.fill")
                    Text("已记录")
                } else {
                    Image(systemName: recordType == .start ? "drop.fill" : "checkmark.circle.fill")
                    Text(recordType == .start ? "记录经期开始" : "记录经期结束")
                }
            }
            .font(.system(size: AppConstants.FontSize.body, weight: .semibold))
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .frame(height: AppConstants.ButtonHeight.standard)
            .background(
                LinearGradient(
                    colors: recordType == .start
                        ? [.periodRed, .coralAccent]
                        : [.follicularGreen, .follicularGreen.opacity(0.8)],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .cornerRadius(AppConstants.CornerRadius.large)
        }
        .disabled(isSaved || (recordType == .start && hasOngoingPeriod) || (recordType == .end && !hasOngoingPeriod))
        .padding(.bottom, AppConstants.Spacing.md)
        .accessibilityLabel(Text(isSaved ? "已记录" : (recordType == .start ? "记录经期开始" : "记录经期结束")))
        .accessibilityHint(Text(isSaved ? "经期已记录成功" : "点击确认记录经期"))
    }
    
    /// 确认消息
    private var confirmationMessage: String {
        if recordType == .start {
            return "确认记录经期开始日期为 \(selectedDate.fullDateString)，经量\(selectedFlowLevel.rawValue)吗？"
        } else {
            return "确认记录经期结束日期为 \(selectedDate.fullDateString) 吗？"
        }
    }
    
    // MARK: - 经量选择器
    
    private var flowLevelSelector: some View {
        VStack(alignment: .leading, spacing: AppConstants.Spacing.sm) {
            Text("经量多少")
                .font(.system(size: AppConstants.FontSize.body, weight: .semibold))
                .foregroundColor(.textPrimary)
            
            HStack(spacing: AppConstants.Spacing.md) {
                ForEach(CycleFlowLevel.allCases) {
                    flowLevel in
                    flowLevelButton(flowLevel: flowLevel)
                }
            }
        }
        .padding(AppConstants.Spacing.md)
        .background(Color.cardBackground)
        .cornerRadius(AppConstants.CornerRadius.large)
        .shadow(AppConstants.Shadow.card)
        .accessibilityElement(children: .contain)
    }
    
    private func flowLevelButton(flowLevel: CycleFlowLevel) -> some View {
        Button {
            withAnimation(.spring(response: 0.3)) {
                selectedFlowLevel = flowLevel
            }
        } label: {
            VStack(spacing: AppConstants.Spacing.sm) {
                ZStack {
                    Circle()
                        .fill(
                            selectedFlowLevel == flowLevel
                                ? Color.periodRed.opacity(0.2)
                                : Color.lightGrayBackground
                        )
                        .frame(width: AppConstants.IconSize.showcase, height: AppConstants.IconSize.showcase)
                    
                    Image(systemName: flowLevel.icon)
                        .font(.system(size: AppConstants.FontSize.title2))
                        .foregroundColor(
                            selectedFlowLevel == flowLevel
                                ? Color.periodRed
                                : Color.textSecondary
                        )
                }
                
                Text(flowLevel.rawValue)
                    .font(.system(size: AppConstants.FontSize.body, weight: .medium))
                    .foregroundColor(
                        selectedFlowLevel == flowLevel
                            ? Color.periodRed
                            : Color.textSecondary
                    )
                
                Text(flowLevel.description)
                    .font(.system(size: AppConstants.FontSize.tiny))
                    .foregroundColor(
                        selectedFlowLevel == flowLevel
                            ? Color.periodRed
                            : Color.textPlaceholder
                    )
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, AppConstants.Spacing.md)
            .background(
                RoundedRectangle(cornerRadius: AppConstants.CornerRadius.medium)
                    .stroke(
                        selectedFlowLevel == flowLevel
                            ? Color.periodRed
                            : Color.clear,
                        lineWidth: 2
                    )
            )
        }
        .accessibilityLabel(Text("经量\(flowLevel.rawValue)"))
        .accessibilityHint(Text(flowLevel.description))
        .accessibilityAddTraits(selectedFlowLevel == flowLevel ? .isSelected : [])
    }
    
    /// 执行记录操作
    private func performRecord() {
        // 添加触觉反馈
        HapticManager.success()
        
        if recordType == .start {
            viewModel.startPeriod(date: selectedDate, flowLevel: selectedFlowLevel.rawValue, modelContext: modelContext)
        } else {
            viewModel.endPeriod(date: selectedDate, modelContext: modelContext)
        }
        
        withAnimation {
            isSaved = true
        }
        
        // 延迟关闭
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            dismiss()
        }
    }
}

// MARK: - 记录类型枚举

enum RecordType {
    case start
    case end
}

#Preview {
    PeriodRecordView(viewModel: CycleViewModel())
}
