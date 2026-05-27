import Observation
import SwiftUI
import SwiftData

/// 日期详情视图
/// 点击日历日期后弹出的 Sheet
struct DayDetailView: View {
    
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    
    /// 选中的日期
    let date: Date
    
    /// 视图模型
    @Bindable var viewModel: CycleViewModel
    
    /// 用户档案
    let userProfile: UserProfile?
    
    /// 心情评分 (1-5)
    @State private var moodScore: Int = 3
    
    /// 选中的症状
    @State private var selectedSymptoms: Set<String> = []
    
    /// 备注
    @State private var notes: String = ""
    
    /// 经量
    @State private var flowLevel: String? = nil
    
    /// 是否已保存
    @State private var isSaved: Bool = false
    
    /// 周期阶段
    private var phase: CyclePhase? {
        guard let profile = userProfile,
              let lastPeriod = profile.lastPeriodDate else {
            return nil
        }
        
        return CycleCalculator.currentPhase(
            for: date,
            lastPeriodDate: lastPeriod,
            cycleLength: profile.cycleLength,
            periodLength: profile.periodLength
        )
    }
    
    /// 是否在经期中
    private var isInPeriod: Bool {
        guard let profile = userProfile,
              let lastPeriod = profile.lastPeriodDate else {
            return false
        }
        
        return CycleCalculator.periodDay(
            for: date,
            lastPeriodDate: lastPeriod,
            cycleLength: profile.cycleLength,
            periodLength: profile.periodLength
        ) != nil
    }
    
    /// 经期第几天
    private var periodDay: Int? {
        guard let profile = userProfile,
              let lastPeriod = profile.lastPeriodDate else {
            return nil
        }
        
        return CycleCalculator.periodDay(
            for: date,
            lastPeriodDate: lastPeriod,
            cycleLength: profile.cycleLength,
            periodLength: profile.periodLength
        )
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: AppConstants.Spacing.lg) {
                    // 日期头部
                    dateHeader
                    
                    // 如果是经期，显示经量选择
                    if isInPeriod {
                        flowLevelSection
                    }
                    
                    // 心情评分
                    moodSection
                    
                    // 症状选择
                    symptomsSection
                    
                    // 备注
                    notesSection
                    
                    // 保存按钮
                    saveButton
                }
                .padding(AppConstants.Spacing.md)
            }
            .background(Color.creamBackground)
            .navigationTitle("日期详情")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("取消") {
                        dismiss()
                    }
                    .foregroundColor(.textSecondary)
                }
            }
            .onAppear {
                loadExistingLog()
            }
        }
    }
    
    // MARK: - 日期头部
    
    private var dateHeader: some View {
        VStack(spacing: AppConstants.Spacing.sm) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(date.fullDateString)
                        .font(.system(size: AppConstants.FontSize.title3, weight: .semibold))
                        .foregroundColor(.textPrimary)
                    
                    Text(date.weekdayString)
                        .font(.system(size: AppConstants.FontSize.body))
                        .foregroundColor(.textSecondary)
                }
                
                Spacer()
                
                // 周期阶段标签
                if let phase = phase {
                    HStack(spacing: 4) {
                        Image(systemName: phase.icon)
                            .font(.system(size: AppConstants.FontSize.small))
                        Text(phase.rawValue)
                            .font(.system(size: AppConstants.FontSize.caption, weight: .medium))
                    }
                    .foregroundColor(phase.color)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(phase.color.opacity(0.15))
                    .cornerRadius(AppConstants.CornerRadius.pill)
                }
            }
            
            // 经期天数提示
            if let day = periodDay {
                HStack {
                    Image(systemName: "drop.fill")
                        .foregroundColor(.periodRed)
                    Text("经期第 \(day) 天")
                        .font(.system(size: AppConstants.FontSize.body, weight: .medium))
                        .foregroundColor(.periodRed)
                }
                .padding(.vertical, AppConstants.Spacing.sm)
                .padding(.horizontal, AppConstants.Spacing.md)
                .background(Color.periodRed.opacity(0.1))
                .cornerRadius(AppConstants.CornerRadius.medium)
            }
            
            if date.isToday {
                HStack {
                    Image(systemName: "star.fill")
                        .foregroundColor(.primaryPink)
                    Text("今天")
                        .font(.system(size: AppConstants.FontSize.caption, weight: .medium))
                        .foregroundColor(.primaryPink)
                }
                .capsuleTagStyle()
            }
        }
        .padding(AppConstants.Spacing.md)
        .background(Color.cardBackground)
        .cornerRadius(AppConstants.CornerRadius.large)
        .shadow(AppConstants.Shadow.card)
        .accessibilityElement(children: .combine)
    }
    
    // MARK: - 经量选择
    
    private var flowLevelSection: some View {
        VStack(alignment: .leading, spacing: AppConstants.Spacing.sm) {
            Text("经量记录")
                .font(.system(size: AppConstants.FontSize.body, weight: .semibold))
                .foregroundColor(.textPrimary)
            
            HStack(spacing: AppConstants.Spacing.md) {
                ForEach(CycleFlowLevel.allCases, id: \.rawValue) { level in
                    flowLevelButton(level)
                }
            }
        }
        .padding(AppConstants.Spacing.md)
        .background(Color.cardBackground)
        .cornerRadius(AppConstants.CornerRadius.large)
        .shadow(AppConstants.Shadow.card)
        .accessibilityElement(children: .contain)
        .accessibilityLabel("经量记录")
    }
    
    private func flowLevelButton(_ level: CycleFlowLevel) -> some View {
        Button {
            flowLevel = level.rawValue
        } label: {
            VStack(spacing: 6) {
                ZStack {
                    Circle()
                        .fill(flowLevel == level.rawValue ? Color.periodRed.opacity(0.2) : Color.lightGrayBackground)
                        .frame(width: AppConstants.IconSize.splash, height: AppConstants.IconSize.splash)
                    
                    Image(systemName: level.icon)
                        .font(.system(size: AppConstants.FontSize.title2))
                        .foregroundColor(flowLevel == level.rawValue ? .periodRed : .textSecondary)
                }
                
                Text(level.rawValue)
                    .font(.system(size: AppConstants.FontSize.caption))
                    .foregroundColor(flowLevel == level.rawValue ? .periodRed : .textSecondary)
            }
        }
        .frame(maxWidth: .infinity)
        .accessibilityLabel(Text("经量\(level.rawValue)"))
        .accessibilityHint(Text("点击选择此经量等级"))
        .accessibilityAddTraits(flowLevel == level.rawValue ? .isSelected : [])
    }
    
    private var moodSection: some View {
        VStack(alignment: .leading, spacing: AppConstants.Spacing.sm) {
            Text("今日心情")
                .font(.system(size: AppConstants.FontSize.body, weight: .semibold))
                .foregroundColor(.textPrimary)
            
            HStack(spacing: AppConstants.Spacing.md) {
                ForEach(MoodLevel.allCases, id: \.rawValue) { mood in
                    moodButton(mood)
                }
            }
        }
        .padding(AppConstants.Spacing.md)
        .background(Color.cardBackground)
        .cornerRadius(AppConstants.CornerRadius.large)
        .shadow(AppConstants.Shadow.card)
        .accessibilityElement(children: .contain)
        .accessibilityLabel("今日心情")
    }
    
    private func moodButton(_ mood: MoodLevel) -> some View {
        Button {
            moodScore = mood.rawValue
        } label: {
            VStack(spacing: 4) {
                Text(mood.icon)
                    .font(.system(size: AppConstants.FontSize.display))
                    .opacity(moodScore == mood.rawValue ? 1.0 : 0.5)
                    .scaleEffect(moodScore == mood.rawValue ? 1.2 : 1.0)
                
                Text(mood.description)
                    .font(.system(size: AppConstants.FontSize.tiny))
                    .foregroundColor(moodScore == mood.rawValue ? .primaryPink : .textPlaceholder)
            }
            .frame(maxWidth: .infinity)
        }
        .animation(.spring(response: 0.3), value: moodScore)
        .accessibilityLabel(Text("心情：\(mood.description)"))
        .accessibilityHint(Text("点击选择此心情"))
        .accessibilityAddTraits(moodScore == mood.rawValue ? .isSelected : [])
    }
    
    private var symptomsSection: some View {
        VStack(alignment: .leading, spacing: AppConstants.Spacing.sm) {
            Text("症状记录")
                .font(.system(size: AppConstants.FontSize.body, weight: .semibold))
                .foregroundColor(.textPrimary)
            
            // 常用症状
            let commonSymptoms = ["痛经", "腰酸", "头痛", "乳房胀痛", "腹胀", "疲劳", "情绪波动", "食欲变化"]
            
            FlowLayout(spacing: AppConstants.Spacing.sm) {
                ForEach(commonSymptoms, id: \.self) { symptom in
                    symptomTag(symptom)
                }
            }
        }
        .padding(AppConstants.Spacing.md)
        .background(Color.cardBackground)
        .cornerRadius(AppConstants.CornerRadius.large)
        .shadow(AppConstants.Shadow.card)
        .accessibilityElement(children: .contain)
        .accessibilityLabel("症状记录")
    }
    
    private func symptomTag(_ symptom: String) -> some View {
        Button {
            if selectedSymptoms.contains(symptom) {
                selectedSymptoms.remove(symptom)
            } else {
                selectedSymptoms.insert(symptom)
            }
        } label: {
            Text(symptom)
                .font(.system(size: AppConstants.FontSize.caption))
                .foregroundColor(selectedSymptoms.contains(symptom) ? .white : .textSecondary)
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(
                    selectedSymptoms.contains(symptom)
                        ? Color.primaryPink
                        : Color.lightGrayBackground
                )
                .cornerRadius(AppConstants.CornerRadius.pill)
        }
        .accessibilityLabel(Text(symptom))
        .accessibilityHint(Text(selectedSymptoms.contains(symptom) ? "已选中，点击取消选择" : "点击选择此症状"))
        .accessibilityAddTraits(selectedSymptoms.contains(symptom) ? .isSelected : [])
    }
    
    private var notesSection: some View {
        VStack(alignment: .leading, spacing: AppConstants.Spacing.sm) {
            Text("备注")
                .font(.system(size: AppConstants.FontSize.body, weight: .semibold))
                .foregroundColor(.textPrimary)
            
            TextField("记录今天的感受...", text: $notes, axis: .vertical)
                .font(.system(size: AppConstants.FontSize.body))
                .lineLimit(3...6)
                .padding(AppConstants.Spacing.sm)
                .background(Color.lightGrayBackground)
                .cornerRadius(AppConstants.CornerRadius.medium)
        }
        .padding(AppConstants.Spacing.md)
        .background(Color.cardBackground)
        .cornerRadius(AppConstants.CornerRadius.large)
        .shadow(AppConstants.Shadow.card)
        .accessibilityElement(children: .contain)
        .accessibilityLabel("备注")
    }
    
    // MARK: - 保存按钮
    
    private var saveButton: some View {
        Button {
            saveLog()
        } label: {
            HStack {
                if isSaved {
                    Image(systemName: "checkmark.circle.fill")
                    Text("已保存")
                } else {
                    Image(systemName: "square.and.arrow.down")
                    Text("保存记录")
                }
            }
            .primaryButtonStyle()
        }
        .disabled(isSaved)
        .accessibilityLabel(Text(isSaved ? "已保存" : "保存记录"))
        .accessibilityHint(Text(isSaved ? "记录已保存成功" : "保存今日的心情、症状和备注"))
    }
    
    /// 加载已有记录
    private func loadExistingLog() {
        if let log = viewModel.getDailyLog(for: date) {
            moodScore = log.moodScore
            selectedSymptoms = Set(log.symptoms)
            notes = log.notes ?? ""
            flowLevel = log.flowLevel
        }
    }
    
    /// 保存记录
    private func saveLog() {
        viewModel.saveDailyLog(
            date: date,
            mood: moodScore,
            symptoms: Array(selectedSymptoms),
            notes: notes.isEmpty ? nil : notes,
            flowLevel: flowLevel,
            modelContext: modelContext
        )
        
        withAnimation {
            isSaved = true
        }
        
        // 延迟关闭
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
            dismiss()
        }
    }
}

#Preview {
    DayDetailView(
        date: Date(),
        viewModel: CycleViewModel(),
        userProfile: nil
    )
}
