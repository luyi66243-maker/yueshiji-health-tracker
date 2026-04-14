import SwiftUI
import SwiftData

/// 编辑个人信息页面
struct EditProfileView: View {
    
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme
    
    @Query private var userProfiles: [UserProfile]
    
    private var currentProfile: UserProfile? {
        userProfiles.first
    }
    
    // MARK: - 表单状态
    @State private var nickname: String = ""
    @State private var height: String = ""
    @State private var weight: String = ""
    @State private var bodyFatPercentage: String = ""
    @State private var selectedHealthGoal: HealthGoal = .none
    @State private var cycleLength: Int = 28
    @State private var periodLength: Int = 5
    @State private var selectedFlowLevel: FlowLevel = .normal
    
    @State private var showingSaveAlert = false
    
    var body: some View {
        Form {
            // 基本信息
            Section {
                HStack {
                    Label("昵称", systemImage: "person.fill")
                        .foregroundColor(.primaryPink)
                    Spacer()
                    TextField("输入昵称", text: $nickname)
                        .multilineTextAlignment(.trailing)
                }
                
                HStack {
                    Label("身高", systemImage: "ruler.fill")
                        .foregroundColor(.follicularGreen)
                    Spacer()
                    TextField("cm", text: $height)
                        .keyboardType(.decimalPad)
                        .multilineTextAlignment(.trailing)
                        .frame(width: 80)
                    Text("cm")
                        .foregroundColor(.textSecondary)
                }
                
                HStack {
                    Label("体重", systemImage: "scalemass.fill")
                        .foregroundColor(.lavender)
                    Spacer()
                    TextField("kg", text: $weight)
                        .keyboardType(.decimalPad)
                        .multilineTextAlignment(.trailing)
                        .frame(width: 80)
                    Text("kg")
                        .foregroundColor(.textSecondary)
                }
                
                HStack {
                    Label("体脂率", systemImage: "percent")
                        .foregroundColor(.lutealOrange)
                    Spacer()
                    TextField("%", text: $bodyFatPercentage)
                        .keyboardType(.decimalPad)
                        .multilineTextAlignment(.trailing)
                        .frame(width: 80)
                    Text("%")
                        .foregroundColor(.textSecondary)
                }
                
                Picker(selection: $selectedHealthGoal) {
                    ForEach(HealthGoal.allCases, id: \.self) { goal in
                        Text(goal.rawValue).tag(goal)
                    }
                } label: {
                    Label("健康目标", systemImage: "target")
                        .foregroundColor(.coralAccent)
                }
            } header: {
                SectionHeader(title: "基本信息", icon: "person.crop.circle.fill")
            }
            
            // 经期设置
            Section {
                Stepper(value: $cycleLength, in: AppConstants.Cycle.minCycleLength...AppConstants.Cycle.maxCycleLength) {
                    HStack {
                        Label("周期天数", systemImage: "calendar.circle.fill")
                            .foregroundColor(.periodRed)
                        Spacer()
                        Text("\(cycleLength) 天")
                            .foregroundColor(.textSecondary)
                    }
                }
                
                Stepper(value: $periodLength, in: AppConstants.Cycle.minPeriodLength...AppConstants.Cycle.maxPeriodLength) {
                    HStack {
                        Label("经期天数", systemImage: "drop.fill")
                            .foregroundColor(.periodRed)
                        Spacer()
                        Text("\(periodLength) 天")
                            .foregroundColor(.textSecondary)
                    }
                }
                
                Picker(selection: $selectedFlowLevel) {
                    ForEach(FlowLevel.allCases, id: \.self) { level in
                        Text(level.rawValue).tag(level)
                    }
                } label: {
                    Label("经量", systemImage: "drop.halffull")
                        .foregroundColor(.periodRed)
                }
            } header: {
                SectionHeader(title: "经期设置", icon: "drop.circle.fill")
            }
            
            // BMI 计算结果
            if let bmi = calculatedBMI {
                Section {
                    HStack {
                        Label("BMI 指数", systemImage: "heart.text.square.fill")
                            .foregroundColor(bmiColor(bmi))
                        Spacer()
                        VStack(alignment: .trailing, spacing: 2) {
                            Text(bmi.toString(decimalPlaces: 1))
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(bmiColor(bmi))
                            Text(bmiStatus(bmi))
                                .font(.system(size: AppConstants.FontSize.caption))
                                .foregroundColor(.textSecondary)
                        }
                    }
                } header: {
                    SectionHeader(title: "健康指标", icon: "heart.circle.fill")
                }
            }
        }
        .navigationTitle("编辑个人信息")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("保存") {
                    saveProfile()
                }
                .foregroundColor(.primaryPink)
                .fontWeight(.semibold)
            }
        }
        .onAppear {
            loadCurrentProfile()
        }
        .alert("保存成功", isPresented: $showingSaveAlert) {
            Button("好的") {
                dismiss()
            }
        } message: {
            Text("你的个人信息已更新")
        }
    }
    
    /// 计算的 BMI
    private var calculatedBMI: Double? {
        guard let h = Double(height), let w = Double(weight), h > 0 else { return nil }
        let heightInMeters = h / 100
        return w / (heightInMeters * heightInMeters)
    }
    
    /// BMI 颜色
    private func bmiColor(_ bmi: Double) -> Color {
        if bmi < 18.5 {
            return .warning
        } else if bmi < 24 {
            return .success
        } else if bmi < 28 {
            return .warning
        } else {
            return .error
        }
    }
    
    /// BMI 状态
    private func bmiStatus(_ bmi: Double) -> String {
        if bmi < 18.5 {
            return "偏瘦"
        } else if bmi < 24 {
            return "正常"
        } else if bmi < 28 {
            return "偏胖"
        } else {
            return "肥胖"
        }
    }
    
    /// 加载当前档案
    private func loadCurrentProfile() {
        guard let profile = currentProfile else { return }
        
        nickname = profile.nickname
        if let h = profile.height {
            height = h.toString(decimalPlaces: 0)
        }
        if let w = profile.weight {
            weight = w.toString(decimalPlaces: 1)
        }
        if let bfp = profile.bodyFatPercentage {
            bodyFatPercentage = bfp.toString(decimalPlaces: 1)
        }
        selectedHealthGoal = HealthGoal(rawValue: profile.healthGoal) ?? .none
        cycleLength = profile.cycleLength
        periodLength = profile.periodLength
        selectedFlowLevel = FlowLevel(rawValue: profile.flowLevel) ?? .normal
    }
    
    /// 保存档案
    private func saveProfile() {
        if let profile = currentProfile {
            // 更新现有档案
            profile.nickname = nickname
            profile.height = Double(height)
            profile.weight = Double(weight)
            profile.bodyFatPercentage = Double(bodyFatPercentage)
            profile.healthGoal = selectedHealthGoal.rawValue
            profile.cycleLength = cycleLength
            profile.periodLength = periodLength
            profile.flowLevel = selectedFlowLevel.rawValue
            profile.updatedAt = Date()
        } else {
            // 创建新档案
            let newProfile = UserProfile(
                nickname: nickname,
                height: Double(height),
                weight: Double(weight),
                bodyFatPercentage: Double(bodyFatPercentage),
                healthGoal: selectedHealthGoal.rawValue,
                cycleLength: cycleLength,
                periodLength: periodLength,
                flowLevel: selectedFlowLevel.rawValue,
                hasCompletedOnboarding: true
            )
            modelContext.insert(newProfile)
        }
        
        showingSaveAlert = true
    }
}

/// Section 标题
struct SectionHeader: View {
    let title: String
    let icon: String
    
    var body: some View {
        HStack(spacing: AppConstants.Spacing.xs) {
            Image(systemName: icon)
                .foregroundColor(.primaryPink)
                .font(.system(size: 14))
            Text(title)
                .foregroundColor(.textSecondary)
        }
    }
}

#Preview {
    NavigationStack {
        EditProfileView()
    }
    .modelContainer(for: [UserProfile.self], inMemory: true)
}
