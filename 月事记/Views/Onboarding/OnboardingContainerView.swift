import SwiftUI
import SwiftData

/// 引导流程容器视图
/// 管理整个新手引导流程的导航
struct OnboardingContainerView: View {
    
    /// 环境中的 ModelContext
    @Environment(\.modelContext) private var modelContext
    
    /// 导航路径
    @State private var navigationPath = NavigationPath()
    
    /// 当前步骤
    @State private var currentStep: OnboardingStep = .welcome
    
    // MARK: - 基础信息状态
    @State private var nickname: String = ""
    @State private var birthday: Date = Calendar.current.date(byAdding: .year, value: -25, to: Date()) ?? Date()
    @State private var height: Double = 160
    @State private var weight: Double = 50
    @State private var bodyFatPercentage: Double = 22
    @State private var healthGoal: HealthGoal = .none
    
    // MARK: - 经期信息状态
    @State private var lastPeriodDate: Date = Date().addDays(-14)
    @State private var cycleLength: Int = AppConstants.Cycle.defaultCycleLength
    @State private var periodLength: Int = AppConstants.Cycle.defaultPeriodLength
    @State private var flowLevel: FlowLevel = .normal
    
    // MARK: - 体检数据状态
    @State private var hasAnemia: Bool = false
    @State private var hasDysmenorrhea: Bool = false
    @State private var hemoglobin: String = ""
    @State private var redBloodCell: String = ""
    @State private var iron: String = ""
    @State private var calcium: String = ""
    @State private var zinc: String = ""
    @State private var estradiol: String = ""
    @State private var progesterone: String = ""
    @State private var lh: String = ""
    
    /// 完成引导的回调
    let onComplete: () -> Void
    
    var body: some View {
        NavigationStack(path: $navigationPath) {
            OnboardingView {
                navigateTo(.basicInfo)
            }
            .navigationBarHidden(true)
            .navigationDestination(for: OnboardingStep.self) { step in
                destinationView(for: step)
            }
        }
    }
    
    /// 根据步骤返回对应的视图
    @ViewBuilder
    private func destinationView(for step: OnboardingStep) -> some View {
        switch step {
        case .welcome:
            OnboardingView {
                navigateTo(.basicInfo)
            }
            .navigationBarHidden(true)
            
        case .basicInfo:
            BasicInfoView(
                nickname: $nickname,
                birthday: $birthday,
                height: $height,
                weight: $weight,
                bodyFatPercentage: $bodyFatPercentage,
                healthGoal: $healthGoal,
                onNext: {
                    navigateTo(.periodInfo)
                }
            )
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarBackButtonHidden(true)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    backButton
                }
            }
            
        case .periodInfo:
            PeriodInfoView(
                lastPeriodDate: $lastPeriodDate,
                cycleLength: $cycleLength,
                periodLength: $periodLength,
                flowLevel: $flowLevel,
                onNext: {
                    navigateTo(.healthData)
                }
            )
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarBackButtonHidden(true)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    backButton
                }
            }
            
        case .healthData:
            HealthDataView(
                hasAnemia: $hasAnemia,
                hasDysmenorrhea: $hasDysmenorrhea,
                hemoglobin: $hemoglobin,
                redBloodCell: $redBloodCell,
                iron: $iron,
                calcium: $calcium,
                zinc: $zinc,
                estradiol: $estradiol,
                progesterone: $progesterone,
                lh: $lh,
                onSkip: {
                    completeOnboarding(skipHealthData: true)
                },
                onComplete: {
                    completeOnboarding(skipHealthData: false)
                }
            )
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarBackButtonHidden(true)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    backButton
                }
            }
        }
    }
    
    /// 返回按钮
    private var backButton: some View {
        Button {
            if !navigationPath.isEmpty {
                navigationPath.removeLast()
            }
        } label: {
            HStack(spacing: 4) {
                Image(systemName: "chevron.left")
                    .font(.system(size: 14, weight: .semibold))
                Text("返回")
                    .font(.system(size: AppConstants.FontSize.body))
            }
            .foregroundColor(.primaryPink)
        }
    }
    
    /// 导航到指定步骤
    private func navigateTo(_ step: OnboardingStep) {
        currentStep = step
        navigationPath.append(step)
    }
    
    /// 完成引导流程
    private func completeOnboarding(skipHealthData: Bool) {
        // 添加触觉反馈
        HapticManager.success()
        
        // 创建用户档案
        let profile = UserProfile(
            nickname: nickname.trimmed,
            birthday: birthday,
            height: height,
            weight: weight,
            bodyFatPercentage: bodyFatPercentage,
            healthGoal: healthGoal.rawValue,
            cycleLength: cycleLength,
            periodLength: periodLength,
            flowLevel: flowLevel.rawValue,
            lastPeriodDate: lastPeriodDate,
            hasAnemia: hasAnemia,
            hasDysmenorrhea: hasDysmenorrhea,
            hasCompletedOnboarding: true
        )
        
        modelContext.insert(profile)
        
        // 如果没有跳过，保存体检数据
        if !skipHealthData {
            saveHealthMetrics()
        }
        
        // 调用完成回调
        onComplete()
    }
    
    /// 保存体检数据
    private func saveHealthMetrics() {
        let recordDate = Date()
        
        // 血常规
        if let value = Double(hemoglobin), value > 0 {
            let metric = HealthMetric(
                metricType: MetricType.hemoglobin.rawValue,
                value: value,
                unit: MetricType.hemoglobin.defaultUnit,
                recordDate: recordDate,
                category: MetricCategory.bloodRoutine.rawValue
            )
            modelContext.insert(metric)
        }
        
        if let value = Double(redBloodCell), value > 0 {
            let metric = HealthMetric(
                metricType: MetricType.redBloodCell.rawValue,
                value: value,
                unit: MetricType.redBloodCell.defaultUnit,
                recordDate: recordDate,
                category: MetricCategory.bloodRoutine.rawValue
            )
            modelContext.insert(metric)
        }
        
        // 微量元素
        if let value = Double(iron), value > 0 {
            let metric = HealthMetric(
                metricType: MetricType.iron.rawValue,
                value: value,
                unit: MetricType.iron.defaultUnit,
                recordDate: recordDate,
                category: MetricCategory.traceElement.rawValue
            )
            modelContext.insert(metric)
        }
        
        if let value = Double(calcium), value > 0 {
            let metric = HealthMetric(
                metricType: MetricType.calcium.rawValue,
                value: value,
                unit: MetricType.calcium.defaultUnit,
                recordDate: recordDate,
                category: MetricCategory.traceElement.rawValue
            )
            modelContext.insert(metric)
        }
        
        if let value = Double(zinc), value > 0 {
            let metric = HealthMetric(
                metricType: MetricType.zinc.rawValue,
                value: value,
                unit: MetricType.zinc.defaultUnit,
                recordDate: recordDate,
                category: MetricCategory.traceElement.rawValue
            )
            modelContext.insert(metric)
        }
        
        // 激素
        if let value = Double(estradiol), value > 0 {
            let metric = HealthMetric(
                metricType: MetricType.estradiol.rawValue,
                value: value,
                unit: MetricType.estradiol.defaultUnit,
                recordDate: recordDate,
                category: MetricCategory.hormone.rawValue
            )
            modelContext.insert(metric)
        }
        
        if let value = Double(progesterone), value > 0 {
            let metric = HealthMetric(
                metricType: MetricType.progesterone.rawValue,
                value: value,
                unit: MetricType.progesterone.defaultUnit,
                recordDate: recordDate,
                category: MetricCategory.hormone.rawValue
            )
            modelContext.insert(metric)
        }
        
        if let value = Double(lh), value > 0 {
            let metric = HealthMetric(
                metricType: MetricType.lh.rawValue,
                value: value,
                unit: MetricType.lh.defaultUnit,
                recordDate: recordDate,
                category: MetricCategory.hormone.rawValue
            )
            modelContext.insert(metric)
        }
    }
}

/// 引导步骤枚举
enum OnboardingStep: Hashable {
    case welcome
    case basicInfo
    case periodInfo
    case healthData
}

#Preview {
    OnboardingContainerView {
        print("完成引导")
    }
    .modelContainer(for: [
        UserProfile.self,
        HealthMetric.self
    ], inMemory: true)
}
