import SwiftUI
import SwiftData

/// 推荐视图
/// 根据周期阶段和健康数据提供个性化的饮食推荐
struct RecommendView: View {
    
    /// 环境中的 ModelContext
    @Environment(\.modelContext) private var modelContext
    
    /// 查询用户档案
    @Query private var userProfiles: [UserProfile]
    
    /// 查询健康指标
    @Query(sort: \HealthMetric.recordDate, order: .reverse) private var healthMetrics: [HealthMetric]
    
    /// ViewModel
    @State private var viewModel = RecommendViewModel()
    
    /// 当前用户档案
    private var currentProfile: UserProfile? {
        userProfiles.first
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: AppConstants.Spacing.lg) {
                    // 周期阶段头部卡片
                    cyclePhaseHeader
                    
                    // 卫生护理知识特色入口（最醒目位置）
                    hygieneKnowledgeFeatureCard
                    
                    // 今日饮食推荐区域
                    if let recommendation = viewModel.currentDietRecommendation {
                        todayRecommendationSection(recommendation)
                    }
                    
                    // 禁忌食物提醒
                    if let recommendation = viewModel.currentDietRecommendation, !recommendation.taboos.isEmpty {
                        tabooSection(recommendation.taboos)
                    }
                    
                    // 分类浏览区域
                    categoryBrowseSection
                    
                    // 底部间距
                    Spacer().frame(height: AppConstants.Spacing.lg)
                }
                .padding(.horizontal, AppConstants.Spacing.md)
            }
            .background(Color.creamBackground)
            .navigationTitle("健康推荐")
            .navigationBarTitleDisplayMode(.large)
        }
        .onAppear {
            viewModel.setModelContext(modelContext)
            viewModel.refreshDietRecommendation(profile: currentProfile, metrics: Array(healthMetrics.prefix(50)))
        }
        .onChange(of: userProfiles) { _, _ in
            viewModel.refreshDietRecommendation(profile: currentProfile, metrics: Array(healthMetrics.prefix(50)))
        }
    }
    
    // MARK: - 周期阶段头部
    private var cyclePhaseHeader: some View {
        HStack(spacing: AppConstants.Spacing.md) {
            // 阶段图标
            ZStack {
                Circle()
                    .fill(viewModel.currentPhase.color.opacity(0.15))
                    .frame(width: 56, height: 56)
                
                Image(systemName: viewModel.currentPhase.icon)
                    .font(.system(size: AppConstants.FontSize.title2))
                    .foregroundColor(viewModel.currentPhase.color)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text("当前阶段")
                    .font(.system(size: AppConstants.FontSize.caption))
                    .foregroundColor(.textSecondary)
                
                Text(viewModel.currentPhase.rawValue)
                    .font(.system(size: AppConstants.FontSize.title3, weight: .bold))
                    .foregroundColor(viewModel.currentPhase.color)
                
                if let periodDay = viewModel.currentPeriodDay {
                    Text("经期第\(periodDay)天")
                        .font(.system(size: AppConstants.FontSize.caption))
                        .foregroundColor(.textSecondary)
                }
            }
            
            Spacer()
            
            // 今日小贴士按钮
            NavigationLink {
                DailyTipView(tip: viewModel.getDietTip(), phase: viewModel.currentPhase)
            } label: {
                VStack(spacing: 2) {
                    Image(systemName: "lightbulb.fill")
                        .font(.system(size: AppConstants.FontSize.title3))
                        .foregroundColor(.lutealOrange)
                    Text("小贴士")
                        .font(.system(size: AppConstants.FontSize.tiny))
                        .foregroundColor(.textSecondary)
                }
                .frame(width: 50, height: 50)
                .background(Color.lutealOrange.opacity(0.1))
                .cornerRadius(AppConstants.CornerRadius.medium)
            }
        }
        .padding(AppConstants.Spacing.md)
        .background(Color.cardBackground)
        .cornerRadius(AppConstants.CornerRadius.large)
        .shadow(AppConstants.Shadow.card)
    }
    
    // MARK: - 今日饮食推荐区域
    private func todayRecommendationSection(_ recommendation: DietRecommendation) -> some View {
        VStack(alignment: .leading, spacing: AppConstants.Spacing.md) {
            // 标题
            HStack {
                Text("🍽️ \(recommendation.title)")
                    .font(.system(size: AppConstants.FontSize.title3, weight: .bold))
                    .foregroundColor(.textPrimary)
                
                Spacer()
                
                NavigationLink {
                    MealSuggestionView(
                        mealSuggestion: recommendation.mealSuggestion,
                        phase: viewModel.currentPhase
                    )
                } label: {
                    HStack(spacing: 4) {
                        Text("餐食搭配")
                            .font(.system(size: AppConstants.FontSize.caption))
                        Image(systemName: "chevron.right")
                            .font(.system(size: AppConstants.FontSize.tiny))
                    }
                    .foregroundColor(.primaryPink)
                }
            }
            
            // 描述
            Text(recommendation.description)
                .font(.system(size: AppConstants.FontSize.body))
                .foregroundColor(.textSecondary)
            
            // 推荐食物横向滚动
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: AppConstants.Spacing.sm) {
                    ForEach(recommendation.foods) { food in
                        NavigationLink {
                            FoodDetailView(food: food)
                        } label: {
                            FoodCard(food: food)
                        }
                    }
                }
            }
            
            // 特别提示
            if let specialNote = recommendation.specialNote, !specialNote.isEmpty {
                HStack(spacing: AppConstants.Spacing.sm) {
                    Image(systemName: "sparkles")
                        .foregroundColor(.lutealOrange)
                    
                    Text(specialNote)
                        .font(.system(size: AppConstants.FontSize.caption))
                        .foregroundColor(.textSecondary)
                }
                .padding(AppConstants.Spacing.sm)
                .background(Color.lutealOrange.opacity(0.1))
                .cornerRadius(AppConstants.CornerRadius.small)
            }
        }
        .padding(AppConstants.Spacing.md)
        .background(Color.cardBackground)
        .cornerRadius(AppConstants.CornerRadius.large)
        .shadow(AppConstants.Shadow.card)
    }
    
    // MARK: - 禁忌食物提醒
    private func tabooSection(_ taboos: [String]) -> some View {
        VStack(alignment: .leading, spacing: AppConstants.Spacing.sm) {
            HStack {
                Image(systemName: "exclamationmark.triangle.fill")
                    .foregroundColor(.error)
                Text("本阶段不宜食用")
                    .font(.system(size: AppConstants.FontSize.body, weight: .semibold))
                    .foregroundColor(.error)
            }
            
            FlowLayout(spacing: AppConstants.Spacing.xs) {
                ForEach(taboos, id: \.self) { taboo in
                    Text(taboo)
                        .font(.system(size: AppConstants.FontSize.caption))
                        .foregroundColor(.error)
                        .padding(.horizontal, AppConstants.Spacing.sm)
                        .padding(.vertical, 4)
                        .background(Color.error.opacity(0.1))
                        .cornerRadius(AppConstants.CornerRadius.pill)
                }
            }
        }
        .padding(AppConstants.Spacing.md)
        .background(Color.error.opacity(0.05))
        .cornerRadius(AppConstants.CornerRadius.large)
        .overlay(
            RoundedRectangle(cornerRadius: AppConstants.CornerRadius.large)
                .stroke(Color.error.opacity(0.2), lineWidth: 1)
        )
    }
    
    // MARK: - 分类浏览区域
    private var categoryBrowseSection: some View {
        VStack(alignment: .leading, spacing: AppConstants.Spacing.md) {
            Text("📚 分类浏览")
                .font(.system(size: AppConstants.FontSize.title3, weight: .bold))
                .foregroundColor(.textPrimary)
            
            // 食物分类网格
            LazyVGrid(columns: [
                GridItem(.flexible(), spacing: AppConstants.Spacing.sm),
                GridItem(.flexible(), spacing: AppConstants.Spacing.sm)
            ], spacing: AppConstants.Spacing.sm) {
                ForEach(FoodCategory.allCases, id: \.self) { category in
                    NavigationLink {
                        FoodCategoryView(category: category)
                    } label: {
                        FoodCategoryCard(category: category)
                    }
                }
            }
            
            // 身心调理入口
            NavigationLink {
                WellnessHubView()
            } label: {
                HStack {
                    Image(systemName: "heart.circle.fill")
                        .font(.system(size: AppConstants.FontSize.title2))
                        .foregroundColor(.primaryPink)
                        .frame(width: 44, height: 44)
                        .background(Color.primaryPink.opacity(0.15))
                        .cornerRadius(AppConstants.CornerRadius.medium)
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text("身心调理")
                            .font(.system(size: AppConstants.FontSize.body, weight: .semibold))
                            .foregroundColor(.textPrimary)
                        Text("情绪管理 · 运动建议 · 放松练习")
                            .font(.system(size: AppConstants.FontSize.caption))
                            .foregroundColor(.textSecondary)
                    }
                    
                    Spacer()
                    
                    Image(systemName: "chevron.right")
                        .foregroundColor(.textPlaceholder)
                }
                .padding(AppConstants.Spacing.md)
                .background(Color.cardBackground)
                .cornerRadius(AppConstants.CornerRadius.large)
                .shadow(AppConstants.Shadow.light)
            }
            
        }
    }
    
    // MARK: - 卫生护理知识特色入口卡片
    private var hygieneKnowledgeFeatureCard: some View {
        NavigationLink {
            KnowledgeListView()
        } label: {
            VStack(spacing: 0) {
                // 主内容区域
                HStack(spacing: AppConstants.Spacing.lg) {
                    // 左侧文字内容
                    VStack(alignment: .leading, spacing: AppConstants.Spacing.sm) {
                        // 标签
                        HStack(spacing: 4) {
                            Image(systemName: "sparkles")
                                .font(.system(size: AppConstants.FontSize.tiny))
                            Text("精选知识")
                                .font(.system(size: AppConstants.FontSize.tiny, weight: .medium))
                        }
                        .foregroundColor(.white.opacity(0.9))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.white.opacity(0.2))
                        .cornerRadius(AppConstants.CornerRadius.pill)
                        
                        // 标题
                        Text("卫生护理知识")
                            .font(.system(size: AppConstants.FontSize.title2, weight: .bold))
                            .foregroundColor(.white)
                        
                        // 副标题
                        Text("科学护理 · 贴心建议 · 健康生活")
                            .font(.system(size: AppConstants.FontSize.caption))
                            .foregroundColor(.white.opacity(0.85))
                        
                        // 文章数量提示
                        HStack(spacing: 4) {
                            Image(systemName: "doc.text.fill")
                                .font(.system(size: AppConstants.FontSize.caption))
                            Text("\\(HygieneKnowledge.allArticles.count)篇专业文章")
                                .font(.system(size: AppConstants.FontSize.caption))
                        }
                        .foregroundColor(.white.opacity(0.8))
                        .padding(.top, 4)
                    }
                    
                    Spacer()
                    
                    // 右侧图标
                    ZStack {
                        Circle()
                            .fill(Color.white.opacity(0.2))
                            .frame(width: 72, height: 72)
                        
                        Image(systemName: "book.fill")
                            .font(.system(size: AppConstants.FontSize.display))
                            .foregroundColor(.white)
                    }
                }
                .padding(AppConstants.Spacing.lg)
                
                // 底部操作栏
                HStack {
                    Text("点击查看全部内容")
                        .font(.system(size: AppConstants.FontSize.caption, weight: .medium))
                        .foregroundColor(.white.opacity(0.9))
                    
                    Spacer()
                    
                    Image(systemName: "arrow.right.circle.fill")
                        .font(.system(size: AppConstants.FontSize.title3))
                        .foregroundColor(.white)
                }
                .padding(.horizontal, AppConstants.Spacing.lg)
                .padding(.vertical, AppConstants.Spacing.sm)
                .background(Color.white.opacity(0.15))
            }
            .background(
                LinearGradient(
                    gradient: Gradient(colors: [Color.primaryPink, Color.primaryPink.opacity(0.8), Color.lavender]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .cornerRadius(AppConstants.CornerRadius.large)
            .shadow(AppConstants.Shadow.elevated)
        }
    }
}

// MARK: - 食物卡片
struct FoodCard: View {
    let food: FoodItem
    
    var body: some View {
        VStack(spacing: AppConstants.Spacing.xs) {
            // 使用 SF Symbol，避免 emoji 缺字形显示为问号
            Image(systemName: food.iconSymbolName)
                .font(.system(size: AppConstants.FontSize.title3))
                .foregroundColor(food.category.color)
                .frame(width: 44, height: 44)
                .background(food.category.color.opacity(0.12))
                .cornerRadius(AppConstants.CornerRadius.medium)
            
            // 食物名称
            Text(food.name)
                .font(.system(size: AppConstants.FontSize.caption, weight: .medium))
                .foregroundColor(.textPrimary)
            
            // 分类标签
            Text(food.category.rawValue)
                    .font(.system(size: AppConstants.FontSize.tiny))
                    .foregroundColor(food.category.color)
                .padding(.horizontal, 6)
                .padding(.vertical, 2)
                .background(food.category.color.opacity(0.1))
                .cornerRadius(AppConstants.CornerRadius.pill)
        }
        .frame(width: 90, height: 110)
        .background(Color.cardBackground)
        .cornerRadius(AppConstants.CornerRadius.medium)
            .shadow(AppConstants.Shadow.light)
    }
}

// MARK: - 食物分类卡片
struct FoodCategoryCard: View {
    let category: FoodCategory
    
    var body: some View {
        VStack(spacing: AppConstants.Spacing.sm) {
            Image(systemName: category.iconName)
                .font(.system(size: AppConstants.FontSize.title1))
                .foregroundColor(category.color)
            
            Text(category.rawValue)
                .font(.system(size: AppConstants.FontSize.body, weight: .semibold))
                .foregroundColor(.textPrimary)
            
            Text(category.description)
                .font(.system(size: AppConstants.FontSize.tiny))
                .foregroundColor(.textSecondary)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity)
        .padding(AppConstants.Spacing.md)
        .background(category.color.opacity(0.08))
        .cornerRadius(AppConstants.CornerRadius.large)
        .overlay(
            RoundedRectangle(cornerRadius: AppConstants.CornerRadius.large)
                .stroke(category.color.opacity(0.2), lineWidth: 1)
        )
    }
}

// MARK: - 流式布局
struct FlowLayout: Layout {
    var spacing: CGFloat = 8
    
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let result = FlowResult(in: proposal.width ?? 0, subviews: subviews, spacing: spacing)
        return result.size
    }
    
    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = FlowResult(in: bounds.width, subviews: subviews, spacing: spacing)
        for (index, subview) in subviews.enumerated() {
            subview.place(at: CGPoint(x: bounds.minX + result.positions[index].x, y: bounds.minY + result.positions[index].y), proposal: .unspecified)
        }
    }
    
    struct FlowResult {
        var size: CGSize = .zero
        var positions: [CGPoint] = []
        
        init(in width: CGFloat, subviews: Subviews, spacing: CGFloat) {
            var x: CGFloat = 0
            var y: CGFloat = 0
            var lineHeight: CGFloat = 0
            
            for subview in subviews {
                let size = subview.sizeThatFits(.unspecified)
                
                if x + size.width > width, x > 0 {
                    x = 0
                    y += lineHeight + spacing
                    lineHeight = 0
                }
                
                positions.append(CGPoint(x: x, y: y))
                lineHeight = max(lineHeight, size.height)
                x += size.width + spacing
            }
            
            self.size = CGSize(width: width, height: y + lineHeight)
        }
    }
}

// MARK: - 今日小贴士视图
struct DailyTipView: View {
    let tip: String
    let phase: AppConstants.CyclePhase
    
    var body: some View {
        ScrollView {
            VStack(spacing: AppConstants.Spacing.lg) {
                // 阶段图标
                ZStack {
                    Circle()
                        .fill(phase.color.opacity(0.15))
                        .frame(width: 80, height: 80)
                    
                    Image(systemName: phase.icon)
                        .font(.system(size: AppConstants.FontSize.display))
                        .foregroundColor(phase.color)
                }
                .padding(.top, AppConstants.Spacing.xl)
                
                Text(phase.rawValue)
                    .font(.system(size: AppConstants.FontSize.title2, weight: .bold))
                    .foregroundColor(phase.color)
                
                // 贴士内容
                Text(tip)
                    .font(.system(size: AppConstants.FontSize.body))
                    .foregroundColor(.textPrimary)
                    .lineSpacing(AppConstants.LineSpacing.paragraph)
                    .padding(AppConstants.Spacing.lg)
                    .background(Color.cardBackground)
                    .cornerRadius(AppConstants.CornerRadius.large)
                    .shadow(AppConstants.Shadow.card)
                
                Spacer()
            }
            .padding(AppConstants.Spacing.md)
        }
        .background(Color.creamBackground)
        .navigationTitle("今日小贴士")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    RecommendView()
        .modelContainer(for: [
            UserProfile.self,
            CycleRecord.self,
            DailyLog.self,
            HealthMetric.self
        ], inMemory: true)
}
