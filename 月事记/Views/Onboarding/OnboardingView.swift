import SwiftUI

/// 欢迎引导页
/// 3-4 页的 TabView 引导页，介绍应用功能
struct OnboardingView: View {
    
    /// 当前页面索引
    @State private var currentPage = 0
    
    /// 完成引导的回调
    let onComplete: () -> Void
    
    /// 引导页数据
    private let pages: [OnboardingPage] = [
        OnboardingPage(
            icon: "heart.circle.fill",
            title: "欢迎来到月事记！",
            subtitle: "你的贴心健康伙伴，陪伴你每一天",
            gradientColors: [Color.primaryPink, Color.lavender]
        ),
        OnboardingPage(
            icon: "calendar.badge.clock",
            title: "智能追踪生理周期",
            subtitle: "精准预测经期、排卵期\n科学了解你的身体节律",
            gradientColors: [Color.lavender, Color.ovulationPurple.opacity(0.7)]
        ),
        OnboardingPage(
            icon: "fork.knife.circle.fill",
            title: "个性化健康建议",
            subtitle: "根据你的周期阶段\n推荐合适的饮食和运动方案",
            gradientColors: [Color.coralAccent.opacity(0.8), Color.primaryPink]
        ),
        OnboardingPage(
            icon: "person.crop.circle.badge.checkmark",
            title: "开始专属之旅",
            subtitle: "设置你的个人档案\n开启健康管理新篇章",
            gradientColors: [Color.primaryPink, Color.coralAccent]
        )
    ]
    
    var body: some View {
        ZStack {
            // 背景渐变
            currentGradientBackground
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // 跳过按钮
                HStack {
                    Spacer()
                    if currentPage < pages.count - 1 {
                        Button("跳过") {
                            withAnimation(.easeInOut(duration: 0.3)) {
                                currentPage = pages.count - 1
                            }
                        }
                        .font(.system(size: AppConstants.FontSize.body))
                        .foregroundColor(.white.opacity(0.8))
                        .padding(.trailing, AppConstants.Spacing.lg)
                        .padding(.top, AppConstants.Spacing.md)
                    }
                }
                .frame(height: 44)
                
                // 页面内容
                TabView(selection: $currentPage) {
                    ForEach(0..<pages.count, id: \.self) { index in
                        pageContent(for: pages[index])
                            .tag(index)
                    }
                }
                .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
                
                // 底部区域
                bottomSection
            }
        }
    }
    
    /// 当前页面的渐变背景
    private var currentGradientBackground: some View {
        LinearGradient(
            colors: pages[currentPage].gradientColors,
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .animation(.easeInOut(duration: 0.5), value: currentPage)
    }
    
    /// 页面内容
    private func pageContent(for page: OnboardingPage) -> some View {
        VStack(spacing: AppConstants.Spacing.lg) {
            Spacer()
            
            // 图标
            ZStack {
                Circle()
                    .fill(Color.white.opacity(0.2))
                    .frame(width: 160, height: 160)
                
                Image(systemName: page.icon)
                    .font(.system(size: 80))
                    .foregroundColor(.white)
            }
            
            Spacer()
                .frame(height: AppConstants.Spacing.xl)
            
            // 标题
            Text(page.title)
                .font(.system(size: AppConstants.FontSize.title1, weight: .bold))
                .foregroundColor(.white)
                .multilineTextAlignment(.center)
            
            // 副标题
            Text(page.subtitle)
                .font(.system(size: AppConstants.FontSize.body))
                .foregroundColor(.white.opacity(0.9))
                .multilineTextAlignment(.center)
                .lineSpacing(4)
                .padding(.horizontal, AppConstants.Spacing.lg)
            
            Spacer()
            Spacer()
        }
    }
    
    /// 底部区域（页面指示器 + 按钮）
    private var bottomSection: some View {
        VStack(spacing: AppConstants.Spacing.lg) {
            // 页面指示器
            HStack(spacing: AppConstants.Spacing.sm) {
                ForEach(0..<pages.count, id: \.self) { index in
                    Circle()
                        .fill(index == currentPage ? Color.white : Color.white.opacity(0.4))
                        .frame(width: index == currentPage ? 10 : 8,
                               height: index == currentPage ? 10 : 8)
                        .animation(.easeInOut(duration: 0.2), value: currentPage)
                }
            }
            
            // 底部按钮
            if currentPage == pages.count - 1 {
                // 最后一页显示"开始"按钮
                Button(action: onComplete) {
                    HStack {
                        Text("开始设置")
                            .font(.system(size: AppConstants.FontSize.body, weight: .semibold))
                        Image(systemName: "arrow.right")
                            .font(.system(size: AppConstants.FontSize.body, weight: .semibold))
                    }
                    .foregroundColor(.primaryPink)
                    .frame(maxWidth: .infinity)
                    .frame(height: 54)
                    .background(Color.cardBackground)
                    .cornerRadius(AppConstants.CornerRadius.large)
                    .shadow(color: Color.black.opacity(0.1), radius: 10, x: 0, y: 5)
                }
                .padding(.horizontal, AppConstants.Spacing.xl)
            } else {
                // 其他页面显示"下一页"按钮
                Button {
                    withAnimation(.easeInOut(duration: 0.3)) {
                        currentPage += 1
                    }
                } label: {
                    HStack {
                        Text("下一页")
                            .font(.system(size: AppConstants.FontSize.body, weight: .semibold))
                        Image(systemName: "arrow.right")
                            .font(.system(size: AppConstants.FontSize.body, weight: .semibold))
                    }
                    .foregroundColor(.primaryPink)
                    .frame(maxWidth: .infinity)
                    .frame(height: 54)
                    .background(Color.cardBackground)
                    .cornerRadius(AppConstants.CornerRadius.large)
                    .shadow(color: Color.black.opacity(0.1), radius: 10, x: 0, y: 5)
                }
                .padding(.horizontal, AppConstants.Spacing.xl)
            }
        }
        .padding(.bottom, AppConstants.Spacing.xxl)
    }
}

/// 引导页数据模型
struct OnboardingPage {
    let icon: String
    let title: String
    let subtitle: String
    let gradientColors: [Color]
}

#Preview {
    OnboardingView {
        print("完成引导")
    }
}
