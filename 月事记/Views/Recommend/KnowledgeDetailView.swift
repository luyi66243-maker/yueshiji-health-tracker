import SwiftUI

/// 知识文章详情视图
/// 展示文章完整内容和相关推荐
struct KnowledgeDetailView: View {
    
    /// 文章数据
    let article: KnowledgeArticle
    
    /// 收藏管理器（显式注入，避免 EnvironmentObject 缺失导致崩溃）
    @ObservedObject var favoritesManager: FavoritesManager
    
    /// 是否已收藏
    private var isFavorite: Bool {
        favoritesManager.isFavorite(article.id)
    }
    
    /// 相关文章（同分类的其他文章）
    private var relatedArticles: [KnowledgeArticle] {
        HygieneKnowledge.articles(for: article.category)
            .filter { $0.id != article.id }
            .prefix(3)
            .map { $0 }
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                // 顶部头图区域
                headerSection
                
                // 文章内容
                contentSection
                
                // 相关推荐
                if !relatedArticles.isEmpty {
                    relatedSection
                }
                
                // 底部安全区域
                Spacer()
                    .frame(height: AppConstants.Spacing.xxl)
            }
        }
        .background(Color.creamBackground)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                favoriteButton
            }
        }
    }
    
    // MARK: - 顶部头图区域
    private var headerSection: some View {
        VStack(spacing: AppConstants.Spacing.md) {
            // 大图标
            ZStack {
                Circle()
                    .fill(article.category.color.opacity(0.15))
                    .frame(width: 100, height: 100)
                
                Image(systemName: article.iconName)
                    .font(.system(size: 44))
                    .foregroundColor(article.category.color)
            }
            .padding(.top, AppConstants.Spacing.lg)
            
            // 分类标签
            HStack(spacing: AppConstants.Spacing.xs) {
                Image(systemName: article.category.iconName)
                    .font(.system(size: AppConstants.FontSize.caption))
                
                Text(article.category.rawValue)
                    .font(.system(size: AppConstants.FontSize.caption, weight: .medium))
            }
            .foregroundColor(article.category.color)
            .padding(.horizontal, AppConstants.Spacing.md)
            .padding(.vertical, AppConstants.Spacing.xs)
            .background(article.category.color.opacity(0.1))
            .cornerRadius(AppConstants.CornerRadius.pill)
            
            // 标题
            Text(article.title)
                .font(.system(size: AppConstants.FontSize.title2, weight: .bold))
                .foregroundColor(.textPrimary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, AppConstants.Spacing.lg)
            
            // 摘要
            Text(article.summary)
                .font(.system(size: AppConstants.FontSize.body))
                .foregroundColor(.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, AppConstants.Spacing.lg)
            
            // 标签
            HStack(spacing: AppConstants.Spacing.sm) {
                ForEach(article.tags, id: \.self) { tag in
                    Text("#\(tag)")
                        .font(.system(size: AppConstants.FontSize.caption))
                        .foregroundColor(.textSecondary)
                }
            }
            .padding(.bottom, AppConstants.Spacing.md)
        }
        .frame(maxWidth: .infinity)
        .background(Color.cardBackground)
    }
    
    // MARK: - 文章内容区域
    private var contentSection: some View {
        VStack(alignment: .leading, spacing: 0) {
            // 内容卡片
            VStack(alignment: .leading, spacing: AppConstants.Spacing.md) {
                SafeContentView(content: article.content, categoryColor: article.category.color)
            }
            .padding(AppConstants.Spacing.lg)
            .background(Color.cardBackground)
            .cornerRadius(AppConstants.CornerRadius.large)
            .shadow(AppConstants.Shadow.card)
        }
        .padding(.horizontal, AppConstants.Spacing.md)
        .padding(.top, AppConstants.Spacing.md)
    }
    
    // MARK: - 相关推荐区域
    private var relatedSection: some View {
        VStack(alignment: .leading, spacing: AppConstants.Spacing.md) {
            // 标题
            HStack {
                Image(systemName: "lightbulb.fill")
                    .foregroundColor(.lutealOrange)
                
                Text("相关推荐")
                    .font(.system(size: AppConstants.FontSize.body, weight: .semibold))
                    .foregroundColor(.textPrimary)
            }
            .padding(.horizontal, AppConstants.Spacing.md)
            .padding(.top, AppConstants.Spacing.lg)
            
            // 相关文章列表
            VStack(spacing: AppConstants.Spacing.sm) {
                ForEach(relatedArticles) { relatedArticle in
                    NavigationLink(destination: KnowledgeDetailView(article: relatedArticle, favoritesManager: favoritesManager)) {
                        RelatedArticleCard(article: relatedArticle)
                    }
                    .buttonStyle(PlainButtonStyle())
                }
            }
            .padding(.horizontal, AppConstants.Spacing.md)
        }
    }
    
    // MARK: - 收藏按钮
    private var favoriteButton: some View {
        Button(action: {
            HapticManager.lightImpact()
            withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                favoritesManager.toggleFavorite(article.id)
            }
        }) {
            Image(systemName: isFavorite ? "heart.fill" : "heart")
                .font(.system(size: AppConstants.FontSize.title3))
                .foregroundColor(isFavorite ? .coralAccent : .textSecondary)
                .scaleEffect(isFavorite ? 1.15 : 1.0)
        }
    }
}

// MARK: - 安全的内容显示视图（不使用复杂 Markdown 解析）
struct SafeContentView: View {
    let content: String
    let categoryColor: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: AppConstants.Spacing.md) {
            let paragraphs = content.components(separatedBy: "\n")
            ForEach(Array(paragraphs.enumerated()), id: \.offset) { index, line in
                renderLine(line)
            }
        }
    }
    
    @ViewBuilder
    private func renderLine(_ line: String) -> some View {
        let trimmed = line.trimmingCharacters(in: .whitespaces)
        
        if trimmed.isEmpty {
            // 空行不显示
            EmptyView()
        } else if trimmed.hasPrefix("## ") {
            // 二级标题
            HStack(spacing: AppConstants.Spacing.sm) {
                Rectangle()
                    .fill(categoryColor)
                    .frame(width: 4)
                    .cornerRadius(2)
                
                Text(trimmed.replacingOccurrences(of: "## ", with: ""))
                    .font(.system(size: AppConstants.FontSize.title3, weight: .bold))
                    .foregroundColor(.textPrimary)
            }
            .padding(.top, AppConstants.Spacing.sm)
        } else if trimmed.hasPrefix("### ") {
            // 三级标题
            Text(trimmed.replacingOccurrences(of: "### ", with: ""))
                .font(.system(size: AppConstants.FontSize.body, weight: .semibold))
                .foregroundColor(.textPrimary)
                .padding(.top, AppConstants.Spacing.xs)
        } else if trimmed.hasPrefix("- ") || trimmed.hasPrefix("* ") {
            // 无序列表
            HStack(alignment: .top, spacing: AppConstants.Spacing.sm) {
                Circle()
                    .fill(categoryColor.opacity(0.6))
                    .frame(width: 6, height: 6)
                    .padding(.top, 7)
                
                Text(cleanMarkdownText(String(trimmed.dropFirst(2))))
                    .font(.system(size: AppConstants.FontSize.body))
                    .foregroundColor(.textSecondary)
                    .lineSpacing(AppConstants.LineSpacing.normal)
            }
        } else if let firstChar = trimmed.first, firstChar.isNumber, trimmed.contains(". ") {
            // 有序列表
            if let dotIndex = trimmed.firstIndex(of: ".") {
                let number = String(trimmed[..<dotIndex])
                let text = String(trimmed[trimmed.index(after: dotIndex)...]).trimmingCharacters(in: .whitespaces)
                HStack(alignment: .top, spacing: AppConstants.Spacing.sm) {
                    Text("\(number).")
                        .font(.system(size: AppConstants.FontSize.body, weight: .medium))
                        .foregroundColor(categoryColor)
                        .frame(width: 20, alignment: .leading)
                    
                    Text(cleanMarkdownText(text))
                        .font(.system(size: AppConstants.FontSize.body))
                        .foregroundColor(.textSecondary)
                        .lineSpacing(AppConstants.LineSpacing.normal)
                }
            }
        } else if trimmed.hasPrefix("**") && trimmed.hasSuffix("**") && trimmed.count > 4 {
            // 加粗文本块
            let boldText = String(trimmed.dropFirst(2).dropLast(2))
            Text(boldText)
                .font(.system(size: AppConstants.FontSize.body, weight: .semibold))
                .foregroundColor(.textPrimary)
                .padding(.vertical, 2)
        } else if trimmed.hasPrefix("|") {
            // 表格行 - 简单显示为文本
            let cleanedText = trimmed
                .replacingOccurrences(of: "|", with: "  ")
                .replacingOccurrences(of: "-", with: "")
                .trimmingCharacters(in: .whitespaces)
            if !cleanedText.isEmpty && !cleanedText.allSatisfy({ $0 == " " }) {
                Text(cleanedText)
                    .font(.system(size: AppConstants.FontSize.caption))
                    .foregroundColor(.textSecondary)
            }
        } else if trimmed.hasPrefix("❌") || trimmed.hasPrefix("✅") {
            // 特殊符号开头
            Text(trimmed)
                .font(.system(size: AppConstants.FontSize.body))
                .foregroundColor(.textSecondary)
                .lineSpacing(AppConstants.LineSpacing.normal)
        } else {
            // 普通段落
            Text(cleanMarkdownText(trimmed))
                .font(.system(size: AppConstants.FontSize.body))
                .foregroundColor(.textSecondary)
                .lineSpacing(AppConstants.LineSpacing.relaxed)
        }
    }
    
    /// 清理 Markdown 标记（简单处理加粗等）
    private func cleanMarkdownText(_ text: String) -> String {
        var result = text
        // 移除加粗标记
        while let range = result.range(of: "**") {
            if result[range.upperBound...].range(of: "**") != nil {
                result = result.replacingCharacters(in: range, with: "")
                if let newEndRange = result.range(of: "**") {
                    result = result.replacingCharacters(in: newEndRange, with: "")
                }
            } else {
                break
            }
        }
        // 移除斜体标记
        result = result.replacingOccurrences(of: "*", with: "")
        return result
    }
}

// MARK: - 相关文章卡片
struct RelatedArticleCard: View {
    let article: KnowledgeArticle
    
    var body: some View {
        HStack(spacing: AppConstants.Spacing.md) {
            // 图标
            Image(systemName: article.iconName)
                .font(.system(size: AppConstants.FontSize.headline))
                .foregroundColor(article.category.color)
                .frame(width: 36, height: 36)
                .background(article.category.color.opacity(0.1))
                .cornerRadius(AppConstants.CornerRadius.small)
            
            // 标题
            VStack(alignment: .leading, spacing: 2) {
                Text(article.title)
                    .font(.system(size: AppConstants.FontSize.body, weight: .medium))
                    .foregroundColor(.textPrimary)
                    .lineLimit(1)
                
                Text(article.summary)
                    .font(.system(size: AppConstants.FontSize.caption))
                    .foregroundColor(.textSecondary)
                    .lineLimit(1)
            }
            
            Spacer()
            
            // 箭头
            Image(systemName: "chevron.right")
                .font(.system(size: AppConstants.FontSize.small))
                .foregroundColor(.textPlaceholder)
        }
        .padding(AppConstants.Spacing.md)
        .background(Color.cardBackground)
        .cornerRadius(AppConstants.CornerRadius.medium)
        .shadow(AppConstants.Shadow.light)
    }
}

#Preview {
    NavigationStack {
        KnowledgeDetailView(
            article: HygieneKnowledge.allArticles.first!,
            favoritesManager: FavoritesManager()
        )
    }
}
