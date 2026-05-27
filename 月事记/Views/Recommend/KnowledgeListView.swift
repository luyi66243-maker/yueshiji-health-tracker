import SwiftUI

/// 知识库列表视图
/// 展示卫生护理相关的知识文章
struct KnowledgeListView: View {
    
    /// 收藏管理器
    @StateObject private var favoritesManager = FavoritesManager()
    
    /// 搜索文本
    @State private var searchText = ""
    
    /// 当前选中的分类（nil 表示全部）
    @State private var selectedCategory: KnowledgeCategory? = nil
    
    /// 是否只显示收藏
    @State private var showFavoritesOnly = false
    
    /// 过滤后的文章列表
    private var filteredArticles: [KnowledgeArticle] {
        var articles = HygieneKnowledge.allArticles
        
        // 按分类筛选
        if let category = selectedCategory {
            articles = articles.filter { $0.category == category }
        }
        
        // 按搜索词筛选
        if !searchText.isEmpty {
            articles = articles.filter { $0.matches(searchText: searchText) }
        }
        
        // 只显示收藏
        if showFavoritesOnly {
            articles = articles.filter { favoritesManager.isFavorite($0.id) }
        }
        
        return articles
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // 搜索栏
            searchBar
                .padding(.horizontal, AppConstants.Spacing.md)
                .padding(.top, AppConstants.Spacing.sm)
            
            // 分类选择器
            categorySelector
                .padding(.vertical, AppConstants.Spacing.md)
            
            // 文章列表
            if filteredArticles.isEmpty {
                emptyStateView
            } else {
                articleList
            }
        }
        .background(Color.creamBackground)
        .navigationTitle("知识库")
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                favoriteFilterButton
            }
        }
        .environmentObject(favoritesManager)
    }
    
    // MARK: - 搜索栏
    private var searchBar: some View {
        HStack(spacing: AppConstants.Spacing.sm) {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.textPlaceholder)
                .font(.system(size: AppConstants.FontSize.body))
            
            TextField("搜索知识文章...", text: $searchText)
                .font(.system(size: AppConstants.FontSize.body))
                .foregroundColor(.textPrimary)
            
            if !searchText.isEmpty {
                Button(action: { searchText = "" }) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.textPlaceholder)
                        .font(.system(size: AppConstants.FontSize.body))
                }
            }
        }
        .padding(.horizontal, AppConstants.Spacing.md)
        .padding(.vertical, AppConstants.Spacing.sm + 2)
        .background(Color.lightGrayBackground)
        .cornerRadius(AppConstants.CornerRadius.large)
    }
    
    // MARK: - 分类选择器
    private var categorySelector: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: AppConstants.Spacing.sm) {
                // 全部分类
                CategoryChip(
                    title: "全部",
                    icon: "square.grid.2x2.fill",
                    color: .primaryPink,
                    isSelected: selectedCategory == nil
                )
                .onTapGesture {
                    withAnimation(.easeInOut(duration: AppConstants.Animation.quick)) {
                        selectedCategory = nil
                    }
                }
                
                // 各个分类
                ForEach(KnowledgeCategory.allCases, id: \.self) { category in
                    CategoryChip(
                        title: category.rawValue,
                        icon: category.iconName,
                        color: category.color,
                        isSelected: selectedCategory == category
                    )
                    .onTapGesture {
                        withAnimation(.easeInOut(duration: AppConstants.Animation.quick)) {
                            selectedCategory = category
                        }
                    }
                }
            }
            .padding(.horizontal, AppConstants.Spacing.md)
        }
    }
    
    // MARK: - 收藏筛选按钮
    private var favoriteFilterButton: some View {
        Button(action: {
            withAnimation {
                showFavoritesOnly.toggle()
            }
        }) {
            Image(systemName: showFavoritesOnly ? "heart.fill" : "heart")
                .foregroundColor(showFavoritesOnly ? .coralAccent : .textSecondary)
                .font(.system(size: AppConstants.FontSize.headline))
        }
    }
    
    // MARK: - 文章列表
    private var articleList: some View {
        ScrollView {
            LazyVStack(spacing: AppConstants.Spacing.md) {
                ForEach(filteredArticles) { article in
                    NavigationLink(destination: KnowledgeDetailView(article: article, favoritesManager: favoritesManager)) {
                        KnowledgeArticleCard(article: article)
                    }
                    .buttonStyle(PlainButtonStyle())
                }
            }
            .padding(.horizontal, AppConstants.Spacing.md)
            .padding(.bottom, AppConstants.Spacing.lg)
        }
    }
    
    // MARK: - 空状态视图
    private var emptyStateView: some View {
        VStack(spacing: AppConstants.Spacing.md) {
            Spacer()
            
            Image(systemName: showFavoritesOnly ? "heart.slash" : "doc.text.magnifyingglass")
                .font(.system(size: AppConstants.IconSize.emptyState))
                .foregroundColor(.textPlaceholder)
            
            Text(showFavoritesOnly ? "还没有收藏的文章" : "没有找到相关文章")
                .font(.system(size: AppConstants.FontSize.body))
                .foregroundColor(.textSecondary)
            
            if showFavoritesOnly {
                Text("点击文章中的爱心图标收藏喜欢的内容")
                    .font(.system(size: AppConstants.FontSize.caption))
                    .foregroundColor(.textPlaceholder)
                    .multilineTextAlignment(.center)
            }
            
            Spacer()
        }
        .padding(.horizontal, AppConstants.Spacing.xl)
    }
}

// MARK: - 分类标签组件
struct CategoryChip: View {
    let title: String
    let icon: String
    let color: Color
    let isSelected: Bool
    
    var body: some View {
        HStack(spacing: AppConstants.Spacing.xs) {
            Image(systemName: icon)
                .font(.system(size: AppConstants.FontSize.caption))
            
            Text(title)
                .font(.system(size: AppConstants.FontSize.caption, weight: .medium))
        }
        .foregroundColor(isSelected ? .white : color)
        .padding(.horizontal, AppConstants.Spacing.md)
        .padding(.vertical, AppConstants.Spacing.sm)
        .background(isSelected ? color : color.opacity(0.1))
        .cornerRadius(AppConstants.CornerRadius.pill)
    }
}

// MARK: - 知识文章卡片
struct KnowledgeArticleCard: View {
    let article: KnowledgeArticle
    
    @EnvironmentObject var favoritesManager: FavoritesManager
    
    private var isFavorite: Bool {
        favoritesManager.isFavorite(article.id)
    }
    
    var body: some View {
        HStack(spacing: 0) {
            // 左侧颜色条
            Rectangle()
                .fill(article.category.color)
                .frame(width: 4)
            
            HStack(spacing: AppConstants.Spacing.md) {
                // 图标
                Image(systemName: article.iconName)
                    .font(.system(size: AppConstants.FontSize.title2))
                    .foregroundColor(article.category.color)
                    .frame(width: 44, height: 44)
                    .background(article.category.color.opacity(0.1))
                    .cornerRadius(AppConstants.CornerRadius.medium)
                
                // 内容
                VStack(alignment: .leading, spacing: AppConstants.Spacing.xs) {
                    Text(article.title)
                        .font(.system(size: AppConstants.FontSize.body, weight: .semibold))
                        .foregroundColor(.textPrimary)
                        .lineLimit(1)
                    
                    Text(article.summary)
                        .font(.system(size: AppConstants.FontSize.caption))
                        .foregroundColor(.textSecondary)
                        .lineLimit(2)
                    
                    // 标签
                    HStack(spacing: AppConstants.Spacing.xs) {
                        ForEach(article.tags.prefix(3), id: \.self) { tag in
                            Text(tag)
                                .font(.system(size: AppConstants.FontSize.tiny))
                                .foregroundColor(article.category.color)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(article.category.color.opacity(0.1))
                                .cornerRadius(4)
                        }
                    }
                }
                
                Spacer(minLength: AppConstants.Spacing.sm)
                
                // 收藏按钮
                Button(action: {
                    HapticManager.lightImpact()
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                        favoritesManager.toggleFavorite(article.id)
                    }
                }) {
                    Image(systemName: isFavorite ? "heart.fill" : "heart")
                        .font(.system(size: AppConstants.FontSize.title3))
                        .foregroundColor(isFavorite ? .coralAccent : .textPlaceholder)
                        .scaleEffect(isFavorite ? 1.1 : 1.0)
                }
                .buttonStyle(PlainButtonStyle())
            }
            .padding(AppConstants.Spacing.md)
        }
        .background(Color.cardBackground)
        .cornerRadius(AppConstants.CornerRadius.medium)
        .shadow(AppConstants.Shadow.card)
    }
}

#Preview {
    KnowledgeListView()
}
