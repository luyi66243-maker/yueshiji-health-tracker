import SwiftUI

/// 知识文章模型
/// 用于存储卫生护理相关的知识内容
struct KnowledgeArticle: Identifiable, Codable {
    let id: String
    let category: KnowledgeCategory
    let title: String
    let summary: String
    let content: String
    let iconName: String // SF Symbol name
    let tags: [String]
    var isFavorite: Bool = false
    
    /// 根据搜索关键词匹配文章
    func matches(searchText: String) -> Bool {
        guard !searchText.isEmpty else { return true }
        let lowercasedSearch = searchText.lowercased()
        return title.lowercased().contains(lowercasedSearch) ||
               summary.lowercased().contains(lowercasedSearch) ||
               tags.contains { $0.lowercased().contains(lowercasedSearch) }
    }
}

/// 知识分类枚举
enum KnowledgeCategory: String, Codable, CaseIterable {
    case padGuide = "卫生巾指南"
    case underwearCare = "内衣护理"
    case dailyCare = "日常护理"
    case medicalGuide = "就医指南"
    
    /// 分类图标
    var iconName: String {
        switch self {
        case .padGuide:
            return "bandage.fill"
        case .underwearCare:
            return "tshirt.fill"
        case .dailyCare:
            return "sparkles"
        case .medicalGuide:
            return "cross.case.fill"
        }
    }
    
    /// 分类颜色
    var color: Color {
        switch self {
        case .padGuide:
            return .primaryPink
        case .underwearCare:
            return .lavender
        case .dailyCare:
            return .follicularGreen
        case .medicalGuide:
            return .coralAccent
        }
    }
}

/// 收藏管理器
/// 使用 UserDefaults 存储收藏的文章 ID 列表
class FavoritesManager: ObservableObject {
    @Published var favoriteIDs: Set<String> = []
    
    private let favoritesKey = "favorite_article_ids"
    
    init() {
        loadFavorites()
    }
    
    /// 加载收藏列表
    private func loadFavorites() {
        if let data = UserDefaults.standard.data(forKey: favoritesKey),
           let ids = try? JSONDecoder().decode(Set<String>.self, from: data) {
            favoriteIDs = ids
        }
    }
    
    /// 保存收藏列表
    private func saveFavorites() {
        if let data = try? JSONEncoder().encode(favoriteIDs) {
            UserDefaults.standard.set(data, forKey: favoritesKey)
        }
    }
    
    /// 检查是否已收藏
    func isFavorite(_ articleID: String) -> Bool {
        favoriteIDs.contains(articleID)
    }
    
    /// 切换收藏状态
    func toggleFavorite(_ articleID: String) {
        if favoriteIDs.contains(articleID) {
            favoriteIDs.remove(articleID)
        } else {
            favoriteIDs.insert(articleID)
        }
        saveFavorites()
    }
    
    /// 添加收藏
    func addFavorite(_ articleID: String) {
        favoriteIDs.insert(articleID)
        saveFavorites()
    }
    
    /// 移除收藏
    func removeFavorite(_ articleID: String) {
        favoriteIDs.remove(articleID)
        saveFavorites()
    }
    
    /// 获取收藏的文章列表
    func getFavoriteArticles() -> [KnowledgeArticle] {
        HygieneKnowledge.allArticles.filter { favoriteIDs.contains($0.id) }
    }
}
