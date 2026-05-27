import SwiftUI

/// 基础信息录入页
/// 收集用户的基本信息：昵称、生日、身高、体重、体脂率、健康目标
struct BasicInfoView: View {
    
    /// 绑定的昵称
    @Binding var nickname: String
    
    /// 绑定的生日
    @Binding var birthday: Date
    
    /// 绑定的身高
    @Binding var height: Double
    
    /// 绑定的体重
    @Binding var weight: Double
    
    /// 绑定的体脂率
    @Binding var bodyFatPercentage: Double
    
    /// 绑定的健康目标
    @Binding var healthGoal: HealthGoal
    
    /// 下一步回调
    let onNext: () -> Void
    
    /// 是否显示生日选择器
    @State private var showBirthdayPicker = false
    
    /// 验证昵称是否有效
    private var isNicknameValid: Bool {
        !nickname.trimmed.isEmpty
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: AppConstants.Spacing.lg) {
                // 进度指示器
                progressIndicator
                
                // 标题
                headerSection
                
                // 昵称输入
                nicknameSection
                
                // 生日选择
                birthdaySection
                
                // 身高输入
                heightSection
                
                // 体重输入
                weightSection
                
                // 体脂率输入
                bodyFatSection
                
                // 健康目标选择
                healthGoalSection
                
                Spacer(minLength: AppConstants.Spacing.lg)
                
                // 下一步按钮
                nextButton
            }
            .padding(.horizontal, AppConstants.Spacing.lg)
            .padding(.vertical, AppConstants.Spacing.md)
        }
        .background(Color.creamBackground)
        .dismissKeyboardOnTap()
    }
    
    /// 进度指示器
    private var progressIndicator: some View {
        HStack {
            Text("1/3")
                .font(.system(size: AppConstants.FontSize.caption, weight: .medium))
                .foregroundColor(.white)
                .padding(.horizontal, AppConstants.Spacing.sm)
                .padding(.vertical, AppConstants.Spacing.xs)
                .background(Color.primaryPink)
                .cornerRadius(AppConstants.CornerRadius.small)
            
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    Rectangle()
                        .fill(Color.primaryPink.opacity(0.2))
                        .frame(height: 4)
                        .cornerRadius(2)
                    
                    Rectangle()
                        .fill(Color.primaryPink)
                        .frame(width: geometry.size.width * 0.33, height: 4)
                        .cornerRadius(2)
                }
            }
            .frame(height: 4)
        }
        .padding(.top, AppConstants.Spacing.sm)
    }
    
    /// 标题区域
    private var headerSection: some View {
        VStack(spacing: AppConstants.Spacing.sm) {
            Image(systemName: "person.crop.circle.fill")
                .font(.system(size: 50))
                .foregroundStyle(Color.primaryGradient)
            
            Text("基础信息")
                .font(.system(size: AppConstants.FontSize.title2, weight: .bold))
                .foregroundColor(.textPrimary)
            
            Text("让我更好地了解你")
                .font(.system(size: AppConstants.FontSize.body))
                .foregroundColor(.textSecondary)
        }
        .padding(.vertical, AppConstants.Spacing.md)
    }
    
    /// 昵称输入区域
    private var nicknameSection: some View {
        VStack(alignment: .leading, spacing: AppConstants.Spacing.sm) {
            HStack {
                Text("昵称")
                    .font(.system(size: AppConstants.FontSize.body, weight: .medium))
                    .foregroundColor(.textPrimary)
                Text("*")
                    .foregroundColor(.error)
            }
            
            TextField("请输入你的昵称", text: $nickname)
                .font(.system(size: AppConstants.FontSize.body))
                .padding()
                .background(Color.cardBackground)
                .cornerRadius(AppConstants.CornerRadius.medium)
                .overlay(
                    RoundedRectangle(cornerRadius: AppConstants.CornerRadius.medium)
                        .stroke(nickname.isEmpty ? Color.divider : Color.primaryPink.opacity(0.5), lineWidth: 1)
                )
        }
    }
    
    /// 生日选择区域
    private var birthdaySection: some View {
        VStack(alignment: .leading, spacing: AppConstants.Spacing.sm) {
            Text("生日")
                .font(.system(size: AppConstants.FontSize.body, weight: .medium))
                .foregroundColor(.textPrimary)
            
            Button {
                showBirthdayPicker.toggle()
            } label: {
                HStack {
                    Text(birthday.fullDateString)
                        .font(.system(size: AppConstants.FontSize.body))
                        .foregroundColor(.textPrimary)
                    Spacer()
                    Image(systemName: "calendar")
                        .foregroundColor(.primaryPink)
                }
                .padding()
                .background(Color.cardBackground)
                .cornerRadius(AppConstants.CornerRadius.medium)
                .overlay(
                    RoundedRectangle(cornerRadius: AppConstants.CornerRadius.medium)
                        .stroke(Color.divider, lineWidth: 1)
                )
            }
            
            if showBirthdayPicker {
                DatePicker(
                    "",
                    selection: $birthday,
                    in: ...Date(),
                    displayedComponents: .date
                )
                .datePickerStyle(.wheel)
                .labelsHidden()
                .environment(\.locale, Locale(identifier: "zh_CN"))
                .background(Color.cardBackground)
                .cornerRadius(AppConstants.CornerRadius.medium)
            }
        }
    }
    
    /// 身高输入区域
    private var heightSection: some View {
        VStack(alignment: .leading, spacing: AppConstants.Spacing.sm) {
            HStack {
                Text("身高")
                    .font(.system(size: AppConstants.FontSize.body, weight: .medium))
                    .foregroundColor(.textPrimary)
                Spacer()
                Text("\(Int(height)) cm")
                    .font(.system(size: AppConstants.FontSize.body, weight: .semibold))
                    .foregroundColor(.primaryPink)
            }
            
            Slider(value: $height, in: 140...200, step: 1)
                .tint(.primaryPink)
            
            HStack {
                Text("140 cm")
                    .font(.system(size: AppConstants.FontSize.caption))
                    .foregroundColor(.textPlaceholder)
                Spacer()
                Text("200 cm")
                    .font(.system(size: AppConstants.FontSize.caption))
                    .foregroundColor(.textPlaceholder)
            }
        }
        .padding()
        .background(Color.cardBackground)
        .cornerRadius(AppConstants.CornerRadius.medium)
    }
    
    /// 体重输入区域
    private var weightSection: some View {
        VStack(alignment: .leading, spacing: AppConstants.Spacing.sm) {
            HStack {
                Text("体重")
                    .font(.system(size: AppConstants.FontSize.body, weight: .medium))
                    .foregroundColor(.textPrimary)
                Spacer()
                Text("\(weight.toString(decimalPlaces: 1)) kg")
                    .font(.system(size: AppConstants.FontSize.body, weight: .semibold))
                    .foregroundColor(.primaryPink)
            }
            
            Slider(value: $weight, in: 30...150, step: 0.5)
                .tint(.primaryPink)
            
            HStack {
                Text("30 kg")
                    .font(.system(size: AppConstants.FontSize.caption))
                    .foregroundColor(.textPlaceholder)
                Spacer()
                Text("150 kg")
                    .font(.system(size: AppConstants.FontSize.caption))
                    .foregroundColor(.textPlaceholder)
            }
        }
        .padding()
        .background(Color.cardBackground)
        .cornerRadius(AppConstants.CornerRadius.medium)
    }
    
    /// 体脂率输入区域
    private var bodyFatSection: some View {
        VStack(alignment: .leading, spacing: AppConstants.Spacing.sm) {
            HStack {
                Text("体脂率")
                    .font(.system(size: AppConstants.FontSize.body, weight: .medium))
                    .foregroundColor(.textPrimary)
                Text("(选填)")
                    .font(.system(size: AppConstants.FontSize.caption))
                    .foregroundColor(.textPlaceholder)
                Spacer()
                Text("\(Int(bodyFatPercentage))%")
                    .font(.system(size: AppConstants.FontSize.body, weight: .semibold))
                    .foregroundColor(.primaryPink)
            }
            
            Slider(value: $bodyFatPercentage, in: 5...50, step: 1)
                .tint(.primaryPink)
            
            HStack {
                Text("5%")
                    .font(.system(size: AppConstants.FontSize.caption))
                    .foregroundColor(.textPlaceholder)
                Spacer()
                Text("50%")
                    .font(.system(size: AppConstants.FontSize.caption))
                    .foregroundColor(.textPlaceholder)
            }
        }
        .padding()
        .background(Color.cardBackground)
        .cornerRadius(AppConstants.CornerRadius.medium)
    }
    
    /// 健康目标选择区域
    private var healthGoalSection: some View {
        VStack(alignment: .leading, spacing: AppConstants.Spacing.md) {
            Text("健康目标")
                .font(.system(size: AppConstants.FontSize.body, weight: .medium))
                .foregroundColor(.textPrimary)
            
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: AppConstants.Spacing.md) {
                ForEach(HealthGoal.allCases, id: \.self) { goal in
                    HealthGoalCard(
                        goal: goal,
                        isSelected: healthGoal == goal,
                        onTap: {
                            withAnimation(.easeInOut(duration: 0.2)) {
                                healthGoal = goal
                            }
                        }
                    )
                }
            }
        }
    }
    
    /// 下一步按钮
    private var nextButton: some View {
        Button(action: onNext) {
            Text("下一步")
                .primaryButtonStyle()
        }
        .disabled(!isNicknameValid)
        .opacity(isNicknameValid ? 1 : 0.6)
        .padding(.bottom, AppConstants.Spacing.lg)
    }
}

/// 健康目标卡片
struct HealthGoalCard: View {
    let goal: HealthGoal
    let isSelected: Bool
    let onTap: () -> Void
    
    /// 获取目标对应的图标
    private var goalIcon: String {
        switch goal {
        case .loseWeight: return "flame.fill"
        case .gainMuscle: return "figure.strengthtraining.traditional"
        case .maintain: return "heart.fill"
        case .none: return "sparkles"
        }
    }
    
    var body: some View {
        Button(action: onTap) {
            VStack(spacing: AppConstants.Spacing.sm) {
                Image(systemName: goalIcon)
                    .font(.system(size: 28))
                    .foregroundColor(isSelected ? .white : .primaryPink)
                
                Text(goal.rawValue)
                    .font(.system(size: AppConstants.FontSize.body, weight: .medium))
                    .foregroundColor(isSelected ? .white : .textPrimary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, AppConstants.Spacing.lg)
            .background(
                isSelected ?
                AnyView(Color.primaryGradient) :
                AnyView(Color.cardBackground)
            )
            .cornerRadius(AppConstants.CornerRadius.medium)
            .overlay(
                RoundedRectangle(cornerRadius: AppConstants.CornerRadius.medium)
                    .stroke(isSelected ? Color.clear : Color.divider, lineWidth: 1)
            )
            .shadow(color: isSelected ? Color.primaryPink.opacity(0.3) : Color.clear, radius: 8, x: 0, y: 4)
        }
    }
}

#Preview {
    BasicInfoView(
        nickname: .constant(""),
        birthday: .constant(Date()),
        height: .constant(165),
        weight: .constant(55),
        bodyFatPercentage: .constant(22),
        healthGoal: .constant(.none),
        onNext: {}
    )
}
