import SwiftUI
import SwiftData

/// 主视图
/// 使用 TabView 搭建应用的主要导航结构
struct ContentView: View {
    
    /// 环境中的 ModelContext
    @Environment(\.modelContext) private var modelContext
    
    /// 查询用户档案
    @Query private var userProfiles: [UserProfile]
    
    /// 当前选中的 Tab
    @State private var selectedTab: AppConstants.Tab = .home
    
    /// 是否显示引导页
    @State private var showOnboarding: Bool = false
    
    /// 是否显示启动动画
    @State private var showSplash: Bool = true
    
    /// 当前用户档案
    private var currentProfile: UserProfile? {
        userProfiles.first
    }
    
    var body: some View {
        ZStack {
            // 主内容
            Group {
                if showOnboarding {
                    // 新手引导流程
                    OnboardingContainerView {
                        completeOnboarding()
                    }
                } else {
                    // 主 TabView
                    mainTabView
                }
            }
            
            // 启动动画覆盖层
            if showSplash {
                SplashScreenView {
                    withAnimation(.easeOut(duration: 0.3)) {
                        showSplash = false
                    }
                }
                .transition(.opacity)
                .zIndex(100)
            }
        }
        .onAppear {
            checkOnboardingStatus()
        }
    }
    
    /// 主 TabView
    private var mainTabView: some View {
        TabView(selection: $selectedTab) {
            HomeView()
                .tabItem {
                    Label(AppConstants.Tab.home.rawValue, systemImage: AppConstants.Tab.home.icon)
                }
                .tag(AppConstants.Tab.home)
                .accessibilityLabel(AppConstants.Tab.home.rawValue)
                .accessibilityIdentifier("tab_home")
            
            CalendarView()
                .tabItem {
                    Label(AppConstants.Tab.calendar.rawValue, systemImage: AppConstants.Tab.calendar.icon)
                }
                .tag(AppConstants.Tab.calendar)
                .accessibilityLabel(AppConstants.Tab.calendar.rawValue)
                .accessibilityIdentifier("tab_calendar")
            
            RecommendView()
                .tabItem {
                    Label(AppConstants.Tab.recommend.rawValue, systemImage: AppConstants.Tab.recommend.icon)
                }
                .tag(AppConstants.Tab.recommend)
                .accessibilityLabel(AppConstants.Tab.recommend.rawValue)
                .accessibilityIdentifier("tab_recommend")
            
            ProfileView()
                .tabItem {
                    Label(AppConstants.Tab.profile.rawValue, systemImage: AppConstants.Tab.profile.icon)
                }
                .tag(AppConstants.Tab.profile)
                .accessibilityLabel(AppConstants.Tab.profile.rawValue)
                .accessibilityIdentifier("tab_profile")
        }
        .tint(.primaryPink)
        .onAppear {
            setupTabBarAppearance()
        }
    }
    
    /// 配置 TabBar 外观
    private func setupTabBarAppearance() {
        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = UIColor(Color.cardBackground)
        
        // 选中状态
        appearance.stackedLayoutAppearance.selected.iconColor = UIColor(Color.primaryPink)
        appearance.stackedLayoutAppearance.selected.titleTextAttributes = [
            .foregroundColor: UIColor(Color.primaryPink)
        ]
        
        // 未选中状态
        appearance.stackedLayoutAppearance.normal.iconColor = UIColor(Color.textSecondary)
        appearance.stackedLayoutAppearance.normal.titleTextAttributes = [
            .foregroundColor: UIColor(Color.textSecondary)
        ]
        
        UITabBar.appearance().standardAppearance = appearance
        UITabBar.appearance().scrollEdgeAppearance = appearance
    }
    
    /// 检查引导状态
    private func checkOnboardingStatus() {
        if let profile = currentProfile {
            showOnboarding = !profile.hasCompletedOnboarding
        } else {
            // 没有用户档案，需要显示引导
            showOnboarding = true
        }
    }
    
    /// 完成引导
    private func completeOnboarding() {
        if let profile = currentProfile {
            profile.hasCompletedOnboarding = true
            profile.updatedAt = Date()
        } else {
            // 创建新用户档案
            let newProfile = UserProfile(hasCompletedOnboarding: true)
            modelContext.insert(newProfile)
        }
        
        withAnimation {
            showOnboarding = false
        }
    }
}

/// 引导页占位视图
struct OnboardingPlaceholderView: View {
    let onComplete: () -> Void
    
    var body: some View {
        VStack(spacing: AppConstants.Spacing.lg) {
            Spacer()
            
            Image(systemName: "heart.fill")
                .font(.system(size: AppConstants.IconSize.heroLarge))
                .foregroundStyle(Color.primaryGradient)
                .accessibilityHidden(true)
            
            Text("欢迎使用月事记")
                .font(.system(size: AppConstants.FontSize.title1, weight: .bold))
                .foregroundColor(.textPrimary)
            
            Text("您的贴心健康管理助手")
                .font(.system(size: AppConstants.FontSize.body))
                .foregroundColor(.textSecondary)
            
            Spacer()
            
            Button(action: onComplete) {
                Text("开始使用")
                    .primaryButtonStyle()
            }
            .accessibilityLabel("开始使用")
            .padding(.horizontal, AppConstants.Spacing.lg)
            .padding(.bottom, AppConstants.Spacing.xl)
        }
        .background(Color.creamBackground)
    }
}

#Preview {
    ContentView()
        .modelContainer(for: [
            UserProfile.self,
            CycleRecord.self,
            DailyLog.self,
            HealthMetric.self,
            DailyActivity.self,
            WeeklySummary.self
        ], inMemory: true)
}
