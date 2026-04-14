import Foundation
import SwiftData

/// 上下文记忆模型
/// 记录用户的交互历史、偏好设置和行为模式
@Model
class ContextMemory {
    /// 记忆唯一标识符
    var id: UUID
    
    /// 记忆类型
    var memoryType: MemoryType
    
    /// 记忆标题
    var title: String
    
    /// 记忆内容
    var content: String
    
    /// 相关关键词
    var keywords: [String]
    
    /// 重要程度（0-5，5最重要）
    var importance: Int
    
    /// 创建时间
    var createdAt: Date
    
    /// 最后访问时间
    var lastAccessedAt: Date
    
    /// 访问次数
    var accessCount: Int
    
    /// 关联的日期（可选）
    var relatedDate: Date?
    
    /// 过期时间（可选，用于临时记忆）
    var expiresAt: Date?
    
    init(
        id: UUID = UUID(),
        memoryType: MemoryType,
        title: String,
        content: String,
        keywords: [String] = [],
        importance: Int = 3,
        createdAt: Date = Date(),
        lastAccessedAt: Date = Date(),
        accessCount: Int = 0,
        relatedDate: Date? = nil,
        expiresAt: Date? = nil
    ) {
        self.id = id
        self.memoryType = memoryType
        self.title = title
        self.content = content
        self.keywords = keywords
        self.importance = importance
        self.createdAt = createdAt
        self.lastAccessedAt = lastAccessedAt
        self.accessCount = accessCount
        self.relatedDate = relatedDate
        self.expiresAt = expiresAt
    }
    
    /// 标记为已访问
    func markAsAccessed() {
        lastAccessedAt = Date()
        accessCount += 1
    }
    
    /// 检查记忆是否已过期
    var isExpired: Bool {
        guard let expiresAt = expiresAt else { return false }
        return Date() > expiresAt
    }
}

// MARK: - 记忆类型枚举
enum MemoryType: String, Codable, CaseIterable {
    case userPreference = "用户偏好"
    case interactionHistory = "交互历史"
    case healthPattern = "健康模式"
    case periodPattern = "经期模式"
    case foodPreference = "饮食偏好"
    case musicPreference = "音乐偏好"
    case activityPattern = "活动模式"
    case note = "备注"
    case reminder = "提醒"
    case achievement = "成就"
    case other = "其他"
    
    var icon: String {
        switch self {
        case .userPreference: return "⚙️"
        case .interactionHistory: return "📜"
        case .healthPattern: return "❤️"
        case .periodPattern: return "🩸"
        case .foodPreference: return "🍽️"
        case .musicPreference: return "🎵"
        case .activityPattern: return "🏃‍♀️"
        case .note: return "📝"
        case .reminder: return "🔔"
        case .achievement: return "🏆"
        case .other: return "✨"
        }
    }
}

// MARK: - 上下文记忆管理器
@MainActor
class ContextMemoryManager {
    private let modelContext: ModelContext
    
    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }
    
    /// 添加新记忆
    func addMemory(
        type: MemoryType,
        title: String,
        content: String,
        keywords: [String] = [],
        importance: Int = 3,
        relatedDate: Date? = nil,
        expiresAfter: TimeInterval? = nil
    ) {
        let expiresAt = expiresAfter.map { Date().addingTimeInterval($0) }
        
        let memory = ContextMemory(
            memoryType: type,
            title: title,
            content: content,
            keywords: keywords,
            importance: importance,
            relatedDate: relatedDate,
            expiresAt: expiresAt
        )
        
        modelContext.insert(memory)
        try? modelContext.save()
    }
    
    /// 获取所有未过期的记忆
    func fetchAllMemories() -> [ContextMemory] {
        let descriptor = FetchDescriptor<ContextMemory>(
            sortBy: [SortDescriptor(\.createdAt, order: .reverse)]
        )
        
        do {
            let memories = try modelContext.fetch(descriptor)
            return memories.filter { !$0.isExpired }
        } catch {
            print("获取记忆失败: \(error)")
            return []
        }
    }
    
    /// 按类型获取记忆
    func fetchMemories(by type: MemoryType) -> [ContextMemory] {
        let descriptor = FetchDescriptor<ContextMemory>(
            predicate: #Predicate { $0.memoryType == type },
            sortBy: [SortDescriptor(\.createdAt, order: .reverse)]
        )
        
        do {
            let memories = try modelContext.fetch(descriptor)
            return memories.filter { !$0.isExpired }
        } catch {
            print("获取\(type.rawValue)记忆失败: \(error)")
            return []
        }
    }
    
    /// 按关键词搜索记忆
    func searchMemories(keyword: String) -> [ContextMemory] {
        let allMemories = fetchAllMemories()
        let lowercasedKeyword = keyword.lowercased()
        
        return allMemories.filter { memory in
            memory.title.lowercased().contains(lowercasedKeyword) ||
            memory.content.lowercased().contains(lowercasedKeyword) ||
            memory.keywords.contains { $0.lowercased().contains(lowercasedKeyword) }
        }
    }
    
    /// 获取最近的记忆
    func fetchRecentMemories(limit: Int = 10) -> [ContextMemory] {
        let descriptor = FetchDescriptor<ContextMemory>(
            sortBy: [SortDescriptor(\.lastAccessedAt, order: .reverse)]
        )
        
        do {
            let memories = try modelContext.fetch(descriptor)
            return Array(memories.filter { !$0.isExpired }.prefix(limit))
        } catch {
            print("获取最近记忆失败: \(error)")
            return []
        }
    }
    
    /// 获取重要的记忆
    func fetchImportantMemories(minImportance: Int = 4) -> [ContextMemory] {
        let descriptor = FetchDescriptor<ContextMemory>(
            predicate: #Predicate { $0.importance >= minImportance },
            sortBy: [SortDescriptor(\.importance, order: .reverse)]
        )
        
        do {
            let memories = try modelContext.fetch(descriptor)
            return memories.filter { !$0.isExpired }
        } catch {
            print("获取重要记忆失败: \(error)")
            return []
        }
    }
    
    /// 删除记忆
    func deleteMemory(_ memory: ContextMemory) {
        modelContext.delete(memory)
        try? modelContext.save()
    }
    
    /// 清理过期的记忆
    func cleanupExpiredMemories() {
        let descriptor = FetchDescriptor<ContextMemory>()
        
        do {
            let memories = try modelContext.fetch(descriptor)
            for memory in memories where memory.isExpired {
                modelContext.delete(memory)
            }
            try modelContext.save()
        } catch {
            print("清理过期记忆失败: \(error)")
        }
    }
}
