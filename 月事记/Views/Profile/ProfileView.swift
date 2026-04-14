import SwiftUI
import SwiftData

/// 个人中心视图
/// 展示用户信息、健康数据和设置
struct ProfileView: View {
    
    /// 环境中的 ModelContext
    @Environment(\.modelContext) private var modelContext
    @Environment(\.colorScheme) private var colorScheme
    
    /// 查询用户档案
    @Query private var userProfiles: [UserProfile]
    
    /// 查询健康指标
    @Query(sort: \HealthMetric.recordDate, order: .reverse) 
    private var healthMetrics: [HealthMetric]
    
    /// 查询周期记录
    @Query(sort: \CycleRecord.startDate, order: .reverse)
    private var cycleRecords: [CycleRecord]
    
    /// 当前用户档案
    private var currentProfile: UserProfile? {
        userProfiles.first
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: AppConstants.Spacing.md) {
                    // 用户信息卡片
                    userInfoCard
                    
                    // 健康数据概览
                    healthDataSection
                    
                    // 功能菜单
                    menuSection
                    
                    // 设置项
                    settingsSection
                }
                .padding(.horizontal, AppConstants.Spacing.md)
                .padding(.vertical, AppConstants.Spacing.sm)
            }
            .background(backgroundColorAdaptive)
            .navigationTitle("我的")
            .navigationBarTitleDisplayMode(.large)
        }
    }
    
    /// 自适应背景色
    private var backgroundColorAdaptive: Color {
        colorScheme == .dark ? Color(.systemBackground) : Color.creamBackground
    }
    
    /// 自适应卡片背景色
    private var cardBackgroundAdaptive: Color {
        colorScheme == .dark ? Color(.secondarySystemBackground) : Color.cardBackground
    }
    
    /// 用户信息卡片
    private var userInfoCard: some View {
        VStack(spacing: AppConstants.Spacing.md) {
            HStack(spacing: AppConstants.Spacing.md) {
                // 头像
                ZStack {
                    Circle()
                        .fill(Color.primaryGradient)
                        .frame(width: 70, height: 70)
                    
                    Image(systemName: "person.circle.fill")
                        .font(.system(size: 30))
                        .foregroundColor(.white)
                }
                
                VStack(alignment: .leading, spacing: AppConstants.Spacing.xs) {
                    Text(currentProfile?.nickname.isEmpty == false ? currentProfile!.nickname : "可爱的你")
                        .font(.system(size: AppConstants.FontSize.title3, weight: .semibold))
                        .foregroundColor(.textPrimary)
                    
                    HStack(spacing: AppConstants.Spacing.sm) {
                        if let age = currentProfile?.age {
                            ProfileTagView(text: "\(age)岁")
                        }
                        
                        if let goal = currentProfile?.healthGoal, goal != "无特殊目标" {
                            ProfileTagView(text: goal)
                        }
                    }
                }
                
                Spacer()
                
                NavigationLink {
                    EditProfileView()
                } label: {
                    Image(systemName: "pencil.circle.fill")
                        .font(.system(size: 28))
                        .foregroundColor(.primaryPink)
                }
            }
            
            // 基本信息摘要
            if currentProfile != nil {
                basicInfoSummary
            }
        }
        .padding(AppConstants.Spacing.md)
        .background(
            LinearGradient(
                colors: [
                    colorScheme == .dark ? Color.primaryPink.opacity(0.2) : Color.primaryPink.opacity(0.1),
                    colorScheme == .dark ? Color.lavender.opacity(0.15) : Color.lavender.opacity(0.1)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .cornerRadius(AppConstants.CornerRadius.large)
    }
    
    /// 基本信息摘要
    private var basicInfoSummary: some View {
        HStack(spacing: AppConstants.Spacing.lg) {
            if let height = currentProfile?.height {
                VStack(spacing: 2) {
                    Text("身高")
                        .font(.system(size: AppConstants.FontSize.caption))
                        .foregroundColor(.textSecondary)
                    Text("\(height.toString(decimalPlaces: 0))cm")
                        .font(.system(size: AppConstants.FontSize.body, weight: .medium))
                        .foregroundColor(.textPrimary)
                }
            }
            
            if let weight = currentProfile?.weight {
                VStack(spacing: 2) {
                    Text("体重")
                        .font(.system(size: AppConstants.FontSize.caption))
                        .foregroundColor(.textSecondary)
                    Text("\(weight.toString(decimalPlaces: 1))kg")
                        .font(.system(size: AppConstants.FontSize.body, weight: .medium))
                        .foregroundColor(.textPrimary)
                }
            }
            
            if let bfp = currentProfile?.bodyFatPercentage {
                VStack(spacing: 2) {
                    Text("体脂率")
                        .font(.system(size: AppConstants.FontSize.caption))
                        .foregroundColor(.textSecondary)
                    Text("\(bfp.toString(decimalPlaces: 1))%")
                        .font(.system(size: AppConstants.FontSize.body, weight: .medium))
                        .foregroundColor(.textPrimary)
                }
            }
            
            if let bmi = currentProfile?.bmi {
                VStack(spacing: 2) {
                    Text("BMI")
                        .font(.system(size: AppConstants.FontSize.caption))
                        .foregroundColor(.textSecondary)
                    Text(bmi.toString(decimalPlaces: 1))
                        .font(.system(size: AppConstants.FontSize.body, weight: .medium))
                        .foregroundColor(bmiColor(bmi))
                }
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.top, AppConstants.Spacing.xs)
    }
    
    /// BMI颜色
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
    
    /// 健康数据概览
    private var healthDataSection: some View {
        VStack(alignment: .leading, spacing: AppConstants.Spacing.sm) {
            HStack {
                Text("健康数据")
                    .font(.system(size: AppConstants.FontSize.body, weight: .semibold))
                    .foregroundColor(.textPrimary)
                
                Spacer()
                
                NavigationLink {
                    HealthDataManageView()
                } label: {
                    Text("查看全部")
                        .font(.system(size: AppConstants.FontSize.caption))
                        .foregroundColor(.primaryPink)
                }
            }
            
            HStack(spacing: AppConstants.Spacing.sm) {
                HealthDataCard(
                    title: "BMI",
                    value: currentProfile?.bmi?.toString(decimalPlaces: 1) ?? "--",
                    unit: "",
                    color: .follicularGreen
                )
                
                HealthDataCard(
                    title: "体重",
                    value: currentProfile?.weight?.toString(decimalPlaces: 1) ?? "--",
                    unit: "kg",
                    color: .lavender
                )
                
                HealthDataCard(
                    title: "周期",
                    value: "\(currentProfile?.cycleLength ?? 28)",
                    unit: "天",
                    color: .coralAccent
                )
            }
        }
    }
    
    /// 功能菜单
    private var menuSection: some View {
        VStack(spacing: 0) {
            NavigationLink {
                EditProfileView()
            } label: {
                MenuRowContent(icon: "person.fill", title: "编辑个人信息", color: .primaryPink)
            }
            
            Divider().padding(.leading, 50)
            
            NavigationLink {
                HealthDataManageView()
            } label: {
                MenuRowContent(icon: "cross.case.fill", title: "体检数据管理", color: .lavender)
            }
            
            Divider().padding(.leading, 50)
            
            NavigationLink {
                CycleHistoryView()
            } label: {
                MenuRowContent(icon: "chart.line.uptrend.xyaxis", title: "周期数据统计", color: .follicularGreen)
            }
            
            Divider().padding(.leading, 50)
            
            NavigationLink {
                MemoryView()
            } label: {
                MenuRowContent(icon: "brain.head.profile", title: "我的记忆", color: .coralAccent)
            }
        }
        .background(cardBackgroundAdaptive)
        .cornerRadius(AppConstants.CornerRadius.medium)
    }
    
    /// 设置项
    private var settingsSection: some View {
        VStack(spacing: 0) {
            NavigationLink {
                NotificationSettingsView()
            } label: {
                MenuRowContent(icon: "bell.fill", title: "通知设置", color: .coralAccent)
            }
            
            Divider().padding(.leading, 50)
            
            NavigationLink {
                LifestyleSettingsView()
            } label: {
                MenuRowContent(icon: "heart.text.square", title: "生活偏好设置", color: .lavender)
            }
            
            Divider().padding(.leading, 50)
            
            NavigationLink {
                SettingsView()
            } label: {
                MenuRowContent(icon: "icloud.fill", title: "iCloud 同步", color: .info)
            }
            
            Divider().padding(.leading, 50)
            
            NavigationLink {
                SettingsView()
            } label: {
                MenuRowContent(icon: "square.and.arrow.up.fill", title: "数据导出", color: .lutealOrange)
            }
            
            Divider().padding(.leading, 50)
            
            NavigationLink {
                SettingsView()
            } label: {
                MenuRowContent(icon: "lock.fill", title: "隐私设置", color: .textSecondary)
            }
            
            Divider().padding(.leading, 50)
            
            NavigationLink {
                AboutView()
            } label: {
                MenuRowContent(icon: "info.circle.fill", title: "关于月事记", color: .primaryPink)
            }
        }
        .background(cardBackgroundAdaptive)
        .cornerRadius(AppConstants.CornerRadius.medium)
    }
}

/// 个人标签视图
struct ProfileTagView: View {
    let text: String
    
    var body: some View {
        Text(text)
            .font(.system(size: AppConstants.FontSize.caption))
            .foregroundColor(.lavender)
            .padding(.horizontal, AppConstants.Spacing.sm)
            .padding(.vertical, AppConstants.Spacing.xs)
            .background(Color.lavender.opacity(0.15))
            .cornerRadius(AppConstants.CornerRadius.small)
    }
}

/// 健康数据卡片
struct HealthDataCard: View {
    let title: String
    let value: String
    let unit: String
    let color: Color
    
    @Environment(\.colorScheme) private var colorScheme
    
    var body: some View {
        VStack(spacing: AppConstants.Spacing.xs) {
            Text(title)
                .font(.system(size: AppConstants.FontSize.caption))
                .foregroundColor(.textSecondary)
            
            HStack(alignment: .lastTextBaseline, spacing: 2) {
                Text(value)
                    .font(.system(size: AppConstants.FontSize.title2, weight: .bold))
                    .foregroundColor(color)
                
                if !unit.isEmpty {
                    Text(unit)
                        .font(.system(size: AppConstants.FontSize.caption))
                        .foregroundColor(.textSecondary)
                }
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, AppConstants.Spacing.md)
        .background(color.opacity(colorScheme == .dark ? 0.2 : 0.1))
        .cornerRadius(AppConstants.CornerRadius.medium)
    }
}

/// 菜单行内容（用于 NavigationLink）
struct MenuRowContent: View {
    let icon: String
    let title: String
    let color: Color
    
    var body: some View {
        HStack(spacing: AppConstants.Spacing.md) {
            Image(systemName: icon)
                .font(.system(size: 20))
                .foregroundColor(color)
                .frame(width: 30)
            
            Text(title)
                .font(.system(size: AppConstants.FontSize.body))
                .foregroundColor(.textPrimary)
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .font(.system(size: 14))
                .foregroundColor(.textPlaceholder)
        }
        .padding(.horizontal, AppConstants.Spacing.md)
        .padding(.vertical, AppConstants.Spacing.md)
    }
}

/// 菜单行（带动作）
struct MenuRow: View {
    let icon: String
    let title: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            MenuRowContent(icon: icon, title: title, color: color)
        }
    }
}

#Preview {
    ProfileView()
        .modelContainer(for: [
            UserProfile.self,
            CycleRecord.self,
            DailyLog.self,
            HealthMetric.self
        ], inMemory: true)
}
