import SwiftUI

/// 体检数据录入页
/// 收集用户的健康检查数据（可选）
struct HealthDataView: View {
    
    /// 是否有贫血
    @Binding var hasAnemia: Bool
    
    /// 是否有痛经
    @Binding var hasDysmenorrhea: Bool
    
    /// 血红蛋白值
    @Binding var hemoglobin: String
    
    /// 红细胞计数
    @Binding var redBloodCell: String
    
    /// 铁
    @Binding var iron: String
    
    /// 钙
    @Binding var calcium: String
    
    /// 锌
    @Binding var zinc: String
    
    /// 雌二醇
    @Binding var estradiol: String
    
    /// 孕酮
    @Binding var progesterone: String
    
    /// 黄体生成素
    @Binding var lh: String
    
    /// 跳过回调
    let onSkip: () -> Void
    
    /// 完成回调
    let onComplete: () -> Void
    
    var body: some View {
        ScrollView {
            VStack(spacing: AppConstants.Spacing.lg) {
                // 进度指示器
                progressIndicator
                
                // 标题
                headerSection
                
                // 健康状况开关
                healthToggleSection
                
                // 血常规
                bloodRoutineSection
                
                // 微量元素
                traceElementSection
                
                // 激素六项
                hormoneSection
                
                Spacer(minLength: AppConstants.Spacing.lg)
                
                // 底部按钮
                bottomButtons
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
            Text("3/3")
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
                        .frame(width: geometry.size.width, height: 4)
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
            Image(systemName: "cross.case.fill")
                .font(.system(size: 50))
                .foregroundStyle(Color.primaryGradient)
            
            Text("体检数据")
                .font(.system(size: AppConstants.FontSize.title2, weight: .bold))
                .foregroundColor(.textPrimary)
            
            Text("可选填写，帮助提供更精准的健康建议")
                .font(.system(size: AppConstants.FontSize.body))
                .foregroundColor(.textSecondary)
                .multilineTextAlignment(.center)
        }
        .padding(.vertical, AppConstants.Spacing.md)
    }
    
    /// 健康状况开关区域
    private var healthToggleSection: some View {
        VStack(spacing: AppConstants.Spacing.md) {
            // 贫血开关
            HStack {
                Image(systemName: "drop.fill")
                    .foregroundColor(.periodRed)
                    .font(.system(size: 20))
                
                Text("是否有贫血")
                    .font(.system(size: AppConstants.FontSize.body))
                    .foregroundColor(.textPrimary)
                
                Spacer()
                
                Toggle("", isOn: $hasAnemia)
                    .labelsHidden()
                    .tint(.primaryPink)
            }
            .padding()
            .background(Color.cardBackground)
            .cornerRadius(AppConstants.CornerRadius.medium)
            
            // 痛经开关
            HStack {
                Image(systemName: "bolt.heart.fill")
                    .foregroundColor(.coralAccent)
                    .font(.system(size: 20))
                
                Text("是否有痛经")
                    .font(.system(size: AppConstants.FontSize.body))
                    .foregroundColor(.textPrimary)
                
                Spacer()
                
                Toggle("", isOn: $hasDysmenorrhea)
                    .labelsHidden()
                    .tint(.primaryPink)
            }
            .padding()
            .background(Color.cardBackground)
            .cornerRadius(AppConstants.CornerRadius.medium)
        }
    }
    
    /// 血常规区域
    private var bloodRoutineSection: some View {
        VStack(alignment: .leading, spacing: AppConstants.Spacing.md) {
            HStack {
                Image(systemName: "testtube.2")
                    .foregroundColor(.periodRed)
                Text("血常规")
                    .font(.system(size: AppConstants.FontSize.body, weight: .semibold))
                    .foregroundColor(.textPrimary)
            }
            
            VStack(spacing: AppConstants.Spacing.sm) {
                HealthInputField(
                    label: "血红蛋白",
                    unit: "g/L",
                    placeholder: "如：120",
                    text: $hemoglobin
                )
                
                HealthInputField(
                    label: "红细胞计数",
                    unit: "×10¹²/L",
                    placeholder: "如：4.5",
                    text: $redBloodCell
                )
            }
            .padding()
            .background(Color.cardBackground)
            .cornerRadius(AppConstants.CornerRadius.medium)
        }
    }
    
    /// 微量元素区域
    private var traceElementSection: some View {
        VStack(alignment: .leading, spacing: AppConstants.Spacing.md) {
            HStack {
                Image(systemName: "atom")
                    .foregroundColor(.follicularGreen)
                Text("微量元素")
                    .font(.system(size: AppConstants.FontSize.body, weight: .semibold))
                    .foregroundColor(.textPrimary)
            }
            
            VStack(spacing: AppConstants.Spacing.sm) {
                HealthInputField(
                    label: "铁",
                    unit: "μmol/L",
                    placeholder: "如：15",
                    text: $iron
                )
                
                HealthInputField(
                    label: "钙",
                    unit: "mmol/L",
                    placeholder: "如：2.3",
                    text: $calcium
                )
                
                HealthInputField(
                    label: "锌",
                    unit: "μmol/L",
                    placeholder: "如：12",
                    text: $zinc
                )
            }
            .padding()
            .background(Color.cardBackground)
            .cornerRadius(AppConstants.CornerRadius.medium)
        }
    }
    
    /// 激素六项区域
    private var hormoneSection: some View {
        VStack(alignment: .leading, spacing: AppConstants.Spacing.md) {
            HStack {
                Image(systemName: "waveform.path.ecg")
                    .foregroundColor(.ovulationPurple)
                Text("激素")
                    .font(.system(size: AppConstants.FontSize.body, weight: .semibold))
                    .foregroundColor(.textPrimary)
            }
            
            VStack(spacing: AppConstants.Spacing.sm) {
                HealthInputField(
                    label: "雌二醇",
                    unit: "pmol/L",
                    placeholder: "如：200",
                    text: $estradiol
                )
                
                HealthInputField(
                    label: "孕酮",
                    unit: "nmol/L",
                    placeholder: "如：2.5",
                    text: $progesterone
                )
                
                HealthInputField(
                    label: "黄体生成素",
                    unit: "IU/L",
                    placeholder: "如：5",
                    text: $lh
                )
            }
            .padding()
            .background(Color.cardBackground)
            .cornerRadius(AppConstants.CornerRadius.medium)
        }
    }
    
    /// 底部按钮
    private var bottomButtons: some View {
        HStack(spacing: AppConstants.Spacing.md) {
            // 跳过按钮
            Button(action: onSkip) {
                Text("跳过")
                    .secondaryButtonStyle()
            }
            
            // 完成按钮
            Button(action: onComplete) {
                Text("完成")
                    .primaryButtonStyle()
            }
        }
        .padding(.bottom, AppConstants.Spacing.lg)
    }
}

/// 健康数据输入框
struct HealthInputField: View {
    let label: String
    let unit: String
    let placeholder: String
    @Binding var text: String
    
    var body: some View {
        HStack(spacing: AppConstants.Spacing.md) {
            Text(label)
                .font(.system(size: AppConstants.FontSize.body))
                .foregroundColor(.textPrimary)
                .frame(width: 90, alignment: .leading)
            
            HStack {
                TextField(placeholder, text: $text)
                    .font(.system(size: AppConstants.FontSize.body))
                    .keyboardType(.decimalPad)
                    .multilineTextAlignment(.trailing)
                
                Text(unit)
                    .font(.system(size: AppConstants.FontSize.caption))
                    .foregroundColor(.textSecondary)
                    .frame(width: 60, alignment: .trailing)
            }
            .padding(.horizontal, AppConstants.Spacing.sm)
            .padding(.vertical, AppConstants.Spacing.sm)
            .background(Color.lightGrayBackground)
            .cornerRadius(AppConstants.CornerRadius.small)
        }
    }
}

#Preview {
    HealthDataView(
        hasAnemia: .constant(false),
        hasDysmenorrhea: .constant(false),
        hemoglobin: .constant(""),
        redBloodCell: .constant(""),
        iron: .constant(""),
        calcium: .constant(""),
        zinc: .constant(""),
        estradiol: .constant(""),
        progesterone: .constant(""),
        lh: .constant(""),
        onSkip: {},
        onComplete: {}
    )
}
