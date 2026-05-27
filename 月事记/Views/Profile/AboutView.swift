import SwiftUI

/// 关于页面
struct AboutView: View {
    
    var body: some View {
        ScrollView {
            VStack(spacing: AppConstants.Spacing.xl) {
                // App 图标和名称
                appHeader
                
                // 应用介绍
                introductionCard
                
                // 开发团队
                teamCard
                
                // 免责声明
                disclaimerCard
                
                // 联系方式
                contactCard
                
                // 版权信息
                copyrightFooter
            }
            .padding(AppConstants.Spacing.md)
        }
        .background(Color.creamBackground)
        .navigationTitle("关于月事记")
        .navigationBarTitleDisplayMode(.inline)
    }
    
    /// App 图标和名称
    private var appHeader: some View {
        VStack(spacing: AppConstants.Spacing.md) {
            // 应用图标
            ZStack {
                RoundedRectangle(cornerRadius: 24)
                    .fill(Color.primaryGradient)
                    .frame(width: 100, height: 100)
                    .shadow(AppConstants.Shadow.elevated)
                
                VStack(spacing: 4) {
                    Image(systemName: "drop.fill")
                        .font(.system(size: AppConstants.IconSize.card))
                        .foregroundColor(.white)
                    
                    Image(systemName: "calendar")
                        .font(.system(size: AppConstants.IconSize.lg))
                        .foregroundColor(.white.opacity(0.8))
                }
            }
            
            Text(AppConstants.App.name)
                .font(.system(size: AppConstants.FontSize.title1, weight: .bold))
                .foregroundColor(.textPrimary)
            
            Text("版本 \(AppConstants.App.version)")
                .font(.system(size: AppConstants.FontSize.caption))
                .foregroundColor(.textSecondary)
                .padding(.horizontal, AppConstants.Spacing.md)
                .padding(.vertical, AppConstants.Spacing.xs)
                .background(Color.primaryPink.opacity(0.1))
                .cornerRadius(AppConstants.CornerRadius.pill)
        }
        .padding(.top, AppConstants.Spacing.lg)
    }
    
    /// 应用介绍
    private var introductionCard: some View {
        VStack(alignment: .leading, spacing: AppConstants.Spacing.md) {
            HStack {
                Image(systemName: "heart.fill")
                    .foregroundColor(.periodRed)
                Text("关于我们")
                    .font(.system(size: AppConstants.FontSize.body, weight: .semibold))
                    .foregroundColor(.textPrimary)
            }
            
            Text("""
            月事记是你的贴心健康伙伴，陪你度过每一个周期。
            
            我们相信，每一位女性都应该更好地了解自己的身体。通过科学的周期记录和健康数据管理，月事记帮助你：
            
            🌸 追踪月经周期，预测下次经期
            🌸 记录每日身体状况和症状
            🌸 管理体检数据，关注健康趋势
            🌸 获取个性化的健康建议
            
            让我们一起，用心呵护每一天的你。
            """)
            .font(.system(size: AppConstants.FontSize.body))
            .foregroundColor(.textPrimary)
            .lineSpacing(AppConstants.LineSpacing.relaxed)
        }
        .padding(AppConstants.Spacing.md)
        .background(Color.cardBackground)
        .cornerRadius(AppConstants.CornerRadius.large)
    }
    
    /// 开发团队
    private var teamCard: some View {
        VStack(alignment: .leading, spacing: AppConstants.Spacing.md) {
            HStack {
                Image(systemName: "person.3.fill")
                    .foregroundColor(.lavender)
                Text("开发团队")
                    .font(.system(size: AppConstants.FontSize.body, weight: .semibold))
                    .foregroundColor(.textPrimary)
            }
            
            VStack(alignment: .leading, spacing: AppConstants.Spacing.sm) {
                TeamMemberRow(role: "产品设计", name: "月事记团队")
                TeamMemberRow(role: "技术开发", name: "月事记团队")
                TeamMemberRow(role: "健康顾问", name: "月事记团队")
            }
            
            Text("我们是一群热爱健康科技的开发者，致力于为女性用户打造最贴心的周期管理工具。")
                .font(.system(size: AppConstants.FontSize.caption))
                .foregroundColor(.textSecondary)
                .padding(.top, AppConstants.Spacing.xs)
        }
        .padding(AppConstants.Spacing.md)
        .background(Color.cardBackground)
        .cornerRadius(AppConstants.CornerRadius.large)
    }
    
    /// 免责声明
    private var disclaimerCard: some View {
        VStack(alignment: .leading, spacing: AppConstants.Spacing.md) {
            HStack {
                Image(systemName: "exclamationmark.triangle.fill")
                    .foregroundColor(.warning)
                Text("健康声明")
                    .font(.system(size: AppConstants.FontSize.body, weight: .semibold))
                    .foregroundColor(.textPrimary)
            }
            
            Text("""
            月事记提供的所有健康建议仅供参考，不能替代专业医疗诊断和治疗。
            
            如果你有任何健康问题或身体不适，请及时咨询专业医生。月经周期预测基于历史数据计算，可能存在误差，请勿将其作为避孕或备孕的唯一依据。
            
            你的健康是我们最关心的事情，有任何不适请及时就医。
            """)
            .font(.system(size: AppConstants.FontSize.body))
            .foregroundColor(.textPrimary)
            .lineSpacing(AppConstants.LineSpacing.normal)
        }
        .padding(AppConstants.Spacing.md)
        .background(Color.warning.opacity(0.1))
        .cornerRadius(AppConstants.CornerRadius.large)
    }
    
    /// 联系方式
    private var contactCard: some View {
        VStack(alignment: .leading, spacing: AppConstants.Spacing.md) {
            HStack {
                Image(systemName: "envelope.fill")
                    .foregroundColor(.info)
                Text("联系我们")
                    .font(.system(size: AppConstants.FontSize.body, weight: .semibold))
                    .foregroundColor(.textPrimary)
            }
            
            VStack(spacing: AppConstants.Spacing.sm) {
                ContactRow(icon: "envelope", title: "反馈邮箱", value: "feedback@yueshiji.app")
                ContactRow(icon: "globe", title: "官方网站", value: "www.yueshiji.app")
                ContactRow(icon: "bubble.left.and.bubble.right", title: "用户社区", value: "加入我们的社区")
            }
        }
        .padding(AppConstants.Spacing.md)
        .background(Color.cardBackground)
        .cornerRadius(AppConstants.CornerRadius.large)
    }
    
    /// 版权信息
    private var copyrightFooter: some View {
        VStack(spacing: AppConstants.Spacing.sm) {
            Image(systemName: "heart.fill")
                .foregroundColor(.primaryPink)
                .font(.system(size: AppConstants.IconSize.md))
            
            Text("用心守护你的每一天")
                .font(.system(size: AppConstants.FontSize.caption))
                .foregroundColor(.textSecondary)
            
            Text("© 2024 月事记团队 版权所有")
                .font(.system(size: AppConstants.FontSize.caption))
                .foregroundColor(.textPlaceholder)
        }
        .padding(.vertical, AppConstants.Spacing.lg)
    }
}

/// 团队成员行
struct TeamMemberRow: View {
    let role: String
    let name: String
    
    var body: some View {
        HStack {
            Text(role)
                .font(.system(size: AppConstants.FontSize.body))
                .foregroundColor(.textSecondary)
                .frame(width: 80, alignment: .leading)
            
            Text(name)
                .font(.system(size: AppConstants.FontSize.body))
                .foregroundColor(.textPrimary)
            
            Spacer()
        }
    }
}

/// 联系方式行
struct ContactRow: View {
    let icon: String
    let title: String
    let value: String
    
    var body: some View {
        HStack(spacing: AppConstants.Spacing.md) {
            Image(systemName: icon)
                .foregroundColor(.primaryPink)
                .frame(width: 20)
            
            Text(title)
                .font(.system(size: AppConstants.FontSize.body))
                .foregroundColor(.textSecondary)
            
            Spacer()
            
            Text(value)
                .font(.system(size: AppConstants.FontSize.body))
                .foregroundColor(.textPrimary)
        }
    }
}

#Preview {
    NavigationStack {
        AboutView()
    }
}
