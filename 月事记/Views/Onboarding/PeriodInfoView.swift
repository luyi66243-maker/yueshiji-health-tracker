import SwiftUI

/// 经期信息录入页
/// 收集用户的月经周期相关信息
struct PeriodInfoView: View {
    
    /// 绑定的上次经期开始日期
    @Binding var lastPeriodDate: Date
    
    /// 绑定的平均周期天数
    @Binding var cycleLength: Int
    
    /// 绑定的平均经期持续天数
    @Binding var periodLength: Int
    
    /// 绑定的经量程度
    @Binding var flowLevel: FlowLevel
    
    /// 下一步回调
    let onNext: () -> Void
    
    /// 是否显示日期选择器
    @State private var showDatePicker = false
    
    /// 验证上次经期日期是否有效（不能是未来日期）
    private var isLastPeriodDateValid: Bool {
        lastPeriodDate <= Date()
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: AppConstants.Spacing.lg) {
                // 进度指示器
                progressIndicator
                
                // 标题
                headerSection
                
                // 上次经期日期选择
                lastPeriodSection
                
                // 平均周期天数
                cycleLengthSection
                
                // 平均经期持续天数
                periodLengthSection
                
                // 经量程度
                flowLevelSection
                
                Spacer(minLength: AppConstants.Spacing.lg)
                
                // 下一步按钮
                nextButton
            }
            .padding(.horizontal, AppConstants.Spacing.lg)
            .padding(.vertical, AppConstants.Spacing.md)
        }
        .background(Color.creamBackground)
    }
    
    /// 进度指示器
    private var progressIndicator: some View {
        HStack {
            Text("2/3")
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
                        .frame(width: geometry.size.width * 0.66, height: 4)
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
            Image(systemName: "calendar.badge.clock")
                .font(.system(size: 50))
                .foregroundStyle(Color.primaryGradient)
            
            Text("经期信息")
                .font(.system(size: AppConstants.FontSize.title2, weight: .bold))
                .foregroundColor(.textPrimary)
            
            Text("帮助我们更准确地预测你的周期")
                .font(.system(size: AppConstants.FontSize.body))
                .foregroundColor(.textSecondary)
        }
        .padding(.vertical, AppConstants.Spacing.md)
    }
    
    /// 上次经期日期选择区域
    private var lastPeriodSection: some View {
        VStack(alignment: .leading, spacing: AppConstants.Spacing.sm) {
            HStack {
                Text("上次经期开始日期")
                    .font(.system(size: AppConstants.FontSize.body, weight: .medium))
                    .foregroundColor(.textPrimary)
                Text("*")
                    .foregroundColor(.error)
            }
            
            Button {
                withAnimation(.easeInOut(duration: 0.3)) {
                    showDatePicker.toggle()
                }
            } label: {
                HStack {
                    Image(systemName: "drop.fill")
                        .foregroundColor(.periodRed)
                    Text(lastPeriodDate.fullDateString)
                        .font(.system(size: AppConstants.FontSize.body))
                        .foregroundColor(.textPrimary)
                    Spacer()
                    Image(systemName: showDatePicker ? "chevron.up" : "chevron.down")
                        .foregroundColor(.primaryPink)
                        .font(.system(size: 14))
                }
                .padding()
                .background(Color.cardBackground)
                .cornerRadius(AppConstants.CornerRadius.medium)
                .overlay(
                    RoundedRectangle(cornerRadius: AppConstants.CornerRadius.medium)
                        .stroke(Color.primaryPink.opacity(0.5), lineWidth: 1)
                )
            }
            
            if showDatePicker {
                DatePicker(
                    "",
                    selection: $lastPeriodDate,
                    in: ...Date(),
                    displayedComponents: .date
                )
                .datePickerStyle(.graphical)
                .tint(.primaryPink)
                .labelsHidden()
                .environment(\.locale, Locale(identifier: "zh_CN"))
                .padding()
                .background(Color.cardBackground)
                .cornerRadius(AppConstants.CornerRadius.medium)
                .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 4)
            }
        }
    }
    
    /// 平均周期天数区域
    private var cycleLengthSection: some View {
        VStack(alignment: .leading, spacing: AppConstants.Spacing.sm) {
            Text("平均周期天数")
                .font(.system(size: AppConstants.FontSize.body, weight: .medium))
                .foregroundColor(.textPrimary)
            
            HStack {
                Text("\(cycleLength) 天")
                    .font(.system(size: AppConstants.FontSize.title2, weight: .bold))
                    .foregroundColor(.primaryPink)
                    .frame(width: 80)
                
                Spacer()
                
                HStack(spacing: 0) {
                    Button {
                        if cycleLength > AppConstants.Cycle.minCycleLength {
                            cycleLength -= 1
                        }
                    } label: {
                        Image(systemName: "minus")
                            .font(.system(size: 18, weight: .medium))
                            .foregroundColor(.white)
                            .frame(width: 44, height: 44)
                            .background(Color.primaryPink)
                            .cornerRadius(AppConstants.CornerRadius.small, corners: [.topLeft, .bottomLeft])
                    }
                    
                    Divider()
                        .frame(height: 44)
                        .background(Color.cardBackground)
                    
                    Button {
                        if cycleLength < AppConstants.Cycle.maxCycleLength {
                            cycleLength += 1
                        }
                    } label: {
                        Image(systemName: "plus")
                            .font(.system(size: 18, weight: .medium))
                            .foregroundColor(.white)
                            .frame(width: 44, height: 44)
                            .background(Color.primaryPink)
                            .cornerRadius(AppConstants.CornerRadius.small, corners: [.topRight, .bottomRight])
                    }
                }
            }
            .padding()
            .background(Color.cardBackground)
            .cornerRadius(AppConstants.CornerRadius.medium)
            
            Text("一般为21-45天，大多数人是28天")
                .font(.system(size: AppConstants.FontSize.caption))
                .foregroundColor(.textPlaceholder)
        }
    }
    
    /// 平均经期持续天数区域
    private var periodLengthSection: some View {
        VStack(alignment: .leading, spacing: AppConstants.Spacing.sm) {
            Text("平均经期持续天数")
                .font(.system(size: AppConstants.FontSize.body, weight: .medium))
                .foregroundColor(.textPrimary)
            
            HStack {
                Text("\(periodLength) 天")
                    .font(.system(size: AppConstants.FontSize.title2, weight: .bold))
                    .foregroundColor(.periodRed)
                    .frame(width: 80)
                
                Spacer()
                
                HStack(spacing: 0) {
                    Button {
                        if periodLength > AppConstants.Cycle.minPeriodLength {
                            periodLength -= 1
                        }
                    } label: {
                        Image(systemName: "minus")
                            .font(.system(size: 18, weight: .medium))
                            .foregroundColor(.white)
                            .frame(width: 44, height: 44)
                            .background(Color.periodRed)
                            .cornerRadius(AppConstants.CornerRadius.small, corners: [.topLeft, .bottomLeft])
                    }
                    
                    Divider()
                        .frame(height: 44)
                        .background(Color.cardBackground)
                    
                    Button {
                        if periodLength < AppConstants.Cycle.maxPeriodLength {
                            periodLength += 1
                        }
                    } label: {
                        Image(systemName: "plus")
                            .font(.system(size: 18, weight: .medium))
                            .foregroundColor(.white)
                            .frame(width: 44, height: 44)
                            .background(Color.periodRed)
                            .cornerRadius(AppConstants.CornerRadius.small, corners: [.topRight, .bottomRight])
                    }
                }
            }
            .padding()
            .background(Color.cardBackground)
            .cornerRadius(AppConstants.CornerRadius.medium)
            
            Text("一般为2-10天，大多数人是5天")
                .font(.system(size: AppConstants.FontSize.caption))
                .foregroundColor(.textPlaceholder)
        }
    }
    
    /// 经量程度区域
    private var flowLevelSection: some View {
        VStack(alignment: .leading, spacing: AppConstants.Spacing.md) {
            Text("经量程度")
                .font(.system(size: AppConstants.FontSize.body, weight: .medium))
                .foregroundColor(.textPrimary)
            
            HStack(spacing: AppConstants.Spacing.md) {
                ForEach(FlowLevel.allCases, id: \.self) { level in
                    FlowLevelCard(
                        level: level,
                        isSelected: flowLevel == level,
                        onTap: {
                            withAnimation(.easeInOut(duration: 0.2)) {
                                flowLevel = level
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
        .padding(.bottom, AppConstants.Spacing.lg)
    }
}

/// 经量程度卡片
struct FlowLevelCard: View {
    let level: FlowLevel
    let isSelected: Bool
    let onTap: () -> Void
    
    /// 获取等级对应的图标
    private var levelIcon: String {
        switch level {
        case .heavy: return "drop.fill"
        case .normal: return "drop.halffull"
        case .light: return "drop"
        }
    }
    
    /// 获取等级对应的颜色
    private var levelColor: Color {
        switch level {
        case .heavy: return .periodRed
        case .normal: return .primaryPink
        case .light: return .primaryPink.opacity(0.6)
        }
    }
    
    var body: some View {
        Button(action: onTap) {
            VStack(spacing: AppConstants.Spacing.sm) {
                Image(systemName: levelIcon)
                    .font(.system(size: 28))
                    .foregroundColor(isSelected ? .white : levelColor)
                
                Text(level.rawValue)
                    .font(.system(size: AppConstants.FontSize.body, weight: .medium))
                    .foregroundColor(isSelected ? .white : .textPrimary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, AppConstants.Spacing.lg)
            .background(
                isSelected ?
                AnyView(LinearGradient(
                    colors: [levelColor, levelColor.opacity(0.8)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )) :
                AnyView(Color.cardBackground)
            )
            .cornerRadius(AppConstants.CornerRadius.medium)
            .overlay(
                RoundedRectangle(cornerRadius: AppConstants.CornerRadius.medium)
                    .stroke(isSelected ? Color.clear : Color.divider, lineWidth: 1)
            )
            .shadow(color: isSelected ? levelColor.opacity(0.3) : Color.clear, radius: 8, x: 0, y: 4)
        }
    }
}

/// 圆角扩展
extension View {
    func cornerRadius(_ radius: CGFloat, corners: UIRectCorner) -> some View {
        clipShape(RoundedCorner(radius: radius, corners: corners))
    }
}

struct RoundedCorner: Shape {
    var radius: CGFloat = .infinity
    var corners: UIRectCorner = .allCorners

    func path(in rect: CGRect) -> Path {
        let path = UIBezierPath(
            roundedRect: rect,
            byRoundingCorners: corners,
            cornerRadii: CGSize(width: radius, height: radius)
        )
        return Path(path.cgPath)
    }
}

#Preview {
    PeriodInfoView(
        lastPeriodDate: .constant(Date()),
        cycleLength: .constant(28),
        periodLength: .constant(5),
        flowLevel: .constant(.normal),
        onNext: {}
    )
}
