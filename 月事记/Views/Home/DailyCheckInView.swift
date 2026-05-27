import SwiftUI
import SwiftData

/// 每日打卡弹窗视图
/// 用于记录用户每天的活动、运动、睡眠等信息
struct DailyCheckInView: View {
    
    // MARK: - 环境与数据
    
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    
    @Query(sort: \DailyActivity.date, order: .reverse)
    private var allActivities: [DailyActivity]
    
    // MARK: - 状态
    
    @State private var selectedActivities: Set<String> = []
    @State private var exerciseHours: Double = 1.0
    @State private var overtimeHours: Double = 1.0
    @State private var selectedSleepQuality: SleepQuality? = nil
    @State private var notes: String = ""
    @State private var yesterdayExerciseHours: Double = 1.0
    @State private var showYesterdayExerciseInput: Bool = false
    
    // MARK: - ViewModel
    
    private let viewModel = ActivityViewModel()
    
    // MARK: - 计算属性
    
    /// 是否选择了运动活动
    private var hasExerciseActivity: Bool {
        selectedActivities.contains(ActivityOption.exercise.rawValue) ||
        selectedActivities.contains(ActivityOption.walking.rawValue)
    }
    
    /// 是否选择了加班活动
    private var hasOvertimeActivity: Bool {
        selectedActivities.contains(ActivityOption.overtime.rawValue)
    }
    
    /// 昨天是否运动了但没记录时长
    private var needsYesterdayExerciseRecord: Bool {
        viewModel.didExerciseYesterday(from: allActivities)
    }
    
    /// 今天的日期字符串
    private var todayDateString: String {
        Date().fullDateString + " " + Date().weekdayString
    }
    
    // MARK: - Body
    
    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: AppConstants.Spacing.lg) {
                    // 顶部问候
                    greetingSection
                    
                    // 昨日运动补录提示
                    if needsYesterdayExerciseRecord {
                        yesterdayExerciseSection
                    }
                    
                    // 活动选择区域
                    activitySelectionSection
                    
                    // 条件追问区域
                    conditionalQuestionsSection
                    
                    // 睡眠评分区域
                    sleepQualitySection
                    
                    // 备注区域
                    notesSection
                    
                    // 保存按钮
                    saveButton
                }
                .padding(.horizontal, AppConstants.Spacing.md)
                .padding(.vertical, AppConstants.Spacing.md)
            }
            .background(Color.creamBackground.ignoresSafeArea())
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
               ToolbarItem(placement: .navigationBarLeading) {
                   Button("取消") {
                       dismiss()
                   }
                   .foregroundColor(.primaryPink)
                    .accessibilityLabel("取消打卡")
                    .accessibilityHint("关闭打卡页面，不保存")
                }
            }
        }
        .presentationDetents([.large])
        .onAppear {
            loadExistingData()
        }
    }
    
    // MARK: - 顶部问候区域
    
    private var greetingSection: some View {
        VStack(spacing: AppConstants.Spacing.sm) {
            Text("今天过得怎么样呀~ ✨")
                .font(.system(size: AppConstants.FontSize.title2, weight: .bold))
                .foregroundColor(.textPrimary)
            
            Text(todayDateString)
                .font(.system(size: AppConstants.FontSize.small))
                .foregroundColor(.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, AppConstants.Spacing.md)
    }
    
    // MARK: - 昨日运动补录区域
    
    private var yesterdayExerciseSection: some View {
        VStack(alignment: .leading, spacing: AppConstants.Spacing.sm) {
            HStack {
                   Text("🏃‍♀️")
                       .font(.system(size: AppConstants.FontSize.title3))
                       .accessibilityHidden(true)
                   Text("你昨天运动了！要补充记录一下运动时长吗？")
                        .font(.system(size: AppConstants.FontSize.small))
                    .foregroundColor(.textPrimary)
            }
            
            if showYesterdayExerciseInput {
                HStack {
                    Text("昨日运动时长")
                        .font(.system(size: AppConstants.FontSize.small))
                        .foregroundColor(.textSecondary)
                    
                    Spacer()
                    
                   Stepper(value: $yesterdayExerciseHours, in: 0.5...5.0, step: 0.5) {
                       Text("\(yesterdayExerciseHours, specifier: "%.1f") 小时")
                           .font(.system(size: AppConstants.FontSize.small, weight: .medium))
                           .foregroundColor(.primaryPink)
                   }
                   .tint(.primaryPink)
                    .accessibilityLabel("昨日运动时长")
                }
                .padding(.top, AppConstants.Spacing.xs)
            } else {
               Button {
                   withAnimation {
                       showYesterdayExerciseInput = true
                   }
               } label: {
                   Text("点击补录")
                       .font(.system(size: AppConstants.FontSize.small, weight: .medium))
                       .foregroundColor(.primaryPink)
               }
                .accessibilityLabel("补录昨日运动时长")
                .accessibilityHint("点击展开运动时长输入")
            }
        }
        .padding(AppConstants.Spacing.md)
        .background(Color.follicularGreen.opacity(0.1))
        .cornerRadius(AppConstants.CornerRadius.large)
    }
    
    // MARK: - 活动选择区域
    
    private var activitySelectionSection: some View {
        VStack(alignment: .leading, spacing: AppConstants.Spacing.md) {
            Text("今天做了什么？")
                .font(.system(size: AppConstants.FontSize.body, weight: .semibold))
                .foregroundColor(.textPrimary)
            
            FlowLayout(spacing: 10) {
                ForEach(ActivityOption.allCases) { option in
                    ActivityTagButton(
                        option: option,
                        isSelected: selectedActivities.contains(option.rawValue)
                    ) {
                        toggleActivity(option)
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    
    // MARK: - 条件追问区域
    
    @ViewBuilder
    private var conditionalQuestionsSection: some View {
        if hasExerciseActivity || hasOvertimeActivity {
            VStack(spacing: AppConstants.Spacing.md) {
                // 运动时长
                if hasExerciseActivity {
                    HStack {
                       Image(systemName: "figure.run")
                           .foregroundColor(.follicularGreen)
                            .accessibilityHidden(true)
                       Text("运动时长")
                            .font(.system(size: AppConstants.FontSize.small))
                            .foregroundColor(.textPrimary)
                        
                        Spacer()
                        
                       Stepper(value: $exerciseHours, in: 0.5...5.0, step: 0.5) {
                           Text("\(exerciseHours, specifier: "%.1f") 小时")
                               .font(.system(size: AppConstants.FontSize.small, weight: .medium))
                               .foregroundColor(.follicularGreen)
                       }
                       .tint(.follicularGreen)
                        .accessibilityLabel("运动时长")
                    }
                    .padding(AppConstants.Spacing.md)
                    .background(Color.follicularGreen.opacity(0.1))
                    .cornerRadius(AppConstants.CornerRadius.medium)
                }
                
                // 加班时长
                if hasOvertimeActivity {
                    HStack {
                       Image(systemName: "briefcase.fill")
                           .foregroundColor(.lutealOrange)
                            .accessibilityHidden(true)
                       Text("加班时长")
                            .font(.system(size: AppConstants.FontSize.small))
                            .foregroundColor(.textPrimary)
                        
                        Spacer()
                        
                       Stepper(value: $overtimeHours, in: 0.5...6.0, step: 0.5) {
                           Text("\(overtimeHours, specifier: "%.1f") 小时")
                               .font(.system(size: AppConstants.FontSize.small, weight: .medium))
                               .foregroundColor(.lutealOrange)
                       }
                       .tint(.lutealOrange)
                        .accessibilityLabel("加班时长")
                    }
                    .padding(AppConstants.Spacing.md)
                    .background(Color.lutealOrange.opacity(0.1))
                    .cornerRadius(AppConstants.CornerRadius.medium)
                }
            }
        }
    }
    
    // MARK: - 睡眠评分区域
    
    private var sleepQualitySection: some View {
        VStack(alignment: .leading, spacing: AppConstants.Spacing.md) {
            Text("昨晚睡得好吗？")
                .font(.system(size: AppConstants.FontSize.body, weight: .semibold))
                .foregroundColor(.textPrimary)
            
            HStack(spacing: 0) {
                ForEach(SleepQuality.allCases) { quality in
                    SleepQualityButton(
                        quality: quality,
                        isSelected: selectedSleepQuality == quality
                    ) {
                        withAnimation(.spring(response: 0.3)) {
                            selectedSleepQuality = quality
                        }
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    
    // MARK: - 备注区域
    
    private var notesSection: some View {
        VStack(alignment: .leading, spacing: AppConstants.Spacing.sm) {
            Text("还有什么想记录的~")
                .font(.system(size: AppConstants.FontSize.small))
                .foregroundColor(.textSecondary)
            
           TextField("备注（可选）", text: $notes, axis: .vertical)
               .font(.system(size: AppConstants.FontSize.small))
               .padding(AppConstants.Spacing.md)
               .background(Color.cardBackground)
               .cornerRadius(AppConstants.CornerRadius.medium)
               .lineLimit(3...5)
                .accessibilityLabel("备注")
                .accessibilityHint("可选，输入今日额外记录")
        }
    }
    
    // MARK: - 保存按钮
    
    private var saveButton: some View {
        Button {
            saveCheckIn()
        } label: {
            Text("打卡完成~ ✨")
                .font(.system(size: AppConstants.FontSize.headline, weight: .bold))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .frame(height: AppConstants.ButtonHeight.large)
                .background(
                    LinearGradient(
                        colors: [.primaryPink, .lavender],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .cornerRadius(AppConstants.CornerRadius.large)
        }
       .padding(.top, AppConstants.Spacing.md)
       .padding(.bottom, AppConstants.Spacing.lg)
        .accessibilityLabel("打卡完成")
        .accessibilityHint("保存今日打卡记录")
    }
    
    // MARK: - 辅助方法
    
    /// 切换活动选择状态
    private func toggleActivity(_ option: ActivityOption) {
        HapticManager.lightImpact()
        
        if selectedActivities.contains(option.rawValue) {
            selectedActivities.remove(option.rawValue)
        } else {
            selectedActivities.insert(option.rawValue)
        }
    }
    
    /// 加载已有数据（如果今天已经打过卡）
    private func loadExistingData() {
        if let todayActivity = viewModel.todayActivity(from: allActivities) {
            selectedActivities = Set(todayActivity.activities)
            exerciseHours = todayActivity.exerciseHours ?? 1.0
            overtimeHours = todayActivity.overtimeHours ?? 1.0
            notes = todayActivity.notes ?? ""
            
            if let quality = todayActivity.sleepQuality,
               let sleepQuality = SleepQuality(rawValue: quality) {
                selectedSleepQuality = sleepQuality
            }
        }
    }
    
    /// 保存打卡数据
    private func saveCheckIn() {
        HapticManager.success()
        
        let hasSleepIssue = selectedSleepQuality?.isInsomnia ?? false
        
        viewModel.saveActivity(
            date: Date(),
            activities: Array(selectedActivities),
            exerciseHours: hasExerciseActivity ? exerciseHours : nil,
            sleepQuality: selectedSleepQuality?.rawValue,
            hasSleepIssue: hasSleepIssue,
            overtimeHours: hasOvertimeActivity ? overtimeHours : nil,
            notes: notes.isEmpty ? nil : notes,
            modelContext: modelContext
        )
        
        // 如果有昨日运动补录
        if showYesterdayExerciseInput {
            updateYesterdayExercise()
        }
        
        dismiss()
    }
    
    /// 更新昨日运动时长
    private func updateYesterdayExercise() {
        if let yesterday = viewModel.yesterdayActivity(from: allActivities) {
            yesterday.exerciseHours = yesterdayExerciseHours
            try? modelContext.save()
        }
    }
}

// MARK: - 活动标签按钮

struct ActivityTagButton: View {
    let option: ActivityOption
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(option.displayText)
                .font(.system(size: AppConstants.FontSize.small))
                .foregroundColor(isSelected ? .white : .textPrimary)
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(
                    RoundedRectangle(cornerRadius: 20)
                        .fill(isSelected ? Color.primaryPink : Color.cardBackground)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(isSelected ? Color.clear : Color.divider, lineWidth: 1)
                )
        }
       .buttonStyle(PlainButtonStyle())
       .scaleEffect(isSelected ? 1.02 : 1.0)
       .animation(.spring(response: 0.3), value: isSelected)
        .accessibilityLabel(option.displayText)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .accessibilityAddTraits(.isButton)
    }
}

// MARK: - 睡眠质量按钮

struct SleepQualityButton: View {
    let quality: SleepQuality
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
               Text(quality.emoji)
                   .font(.system(size: AppConstants.IconSize.xxl))
                   .scaleEffect(isSelected ? 1.2 : 1.0)
                    .accessibilityHidden(true)
               
               Text(quality.description)
                    .font(.system(size: AppConstants.FontSize.micro))
                    .foregroundColor(isSelected ? .primaryPink : .textSecondary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 10)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(isSelected ? Color.primaryPink.opacity(0.15) : Color.clear)
            )
        }
       .buttonStyle(PlainButtonStyle())
       .animation(.spring(response: 0.3), value: isSelected)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("睡眠质量：\(quality.description)")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .accessibilityAddTraits(.isButton)
    }
}

// MARK: - Preview

#Preview {
    DailyCheckInView()
        .modelContainer(for: [DailyActivity.self], inMemory: true)
}
