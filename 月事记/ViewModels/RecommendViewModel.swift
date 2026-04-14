import Foundation
import Observation
import SwiftData
import SwiftUI

/// 推荐视图模型
/// 负责生成个性化的健康推荐
@Observable
class RecommendViewModel {
    
    /// 模型上下文
    private var modelContext: ModelContext?
    
    /// 推荐引擎
    private let engine = RecommendationEngine()
    
    /// 当前用户档案
    var currentProfile: UserProfile?
    
    /// 健康指标
    var healthMetrics: [HealthMetric] = []
    
    /// 当前选中的分类
    var selectedCategory: RecommendCategory = .diet
    
    /// 当前饮食推荐
    var currentDietRecommendation: DietRecommendation?
    
    /// 选中的食物分类
    var selectedFoodCategory: FoodCategory?
    
    /// 当前周期阶段
    var currentPhase: AppConstants.CyclePhase {
        guard let profile = currentProfile,
              let lastPeriod = profile.lastPeriodDate else {
            return .follicular
        }
        
        let calculator = CycleCalculator()
        return calculator.currentPhase(
            lastPeriodDate: lastPeriod,
            cycleLength: profile.cycleLength,
            periodLength: profile.periodLength
        )
    }
    
    /// 当前经期第几天（如果在经期中）
    var currentPeriodDay: Int? {
        guard let profile = currentProfile,
              let lastPeriod = profile.lastPeriodDate else {
            return nil
        }
        
        return CycleCalculator.periodDay(
            for: Date(),
            lastPeriodDate: lastPeriod,
            cycleLength: profile.cycleLength,
            periodLength: profile.periodLength
        )
    }
    
    // MARK: - 初始化
    
    init() {}
    
    /// 设置模型上下文
    func setModelContext(_ context: ModelContext) {
        self.modelContext = context
    }
    
    // MARK: - 数据加载
    
    /// 加载数据
    func loadData() {
        guard let context = modelContext else { return }
        
        // 加载用户档案
        let profileDescriptor = FetchDescriptor<UserProfile>()
        if let profiles = try? context.fetch(profileDescriptor) {
            currentProfile = profiles.first
        }
        
        // 加载健康指标
        var metricDescriptor = FetchDescriptor<HealthMetric>(
            sortBy: [SortDescriptor(\.recordDate, order: .reverse)]
        )
        metricDescriptor.fetchLimit = 50
        if let metrics = try? context.fetch(metricDescriptor) {
            healthMetrics = metrics
        }
        
        // 加载饮食推荐
        loadDietRecommendation()
    }
    
    /// 加载饮食推荐
    func loadDietRecommendation() {
        currentDietRecommendation = RecommendationEngine.getDietRecommendations(
            phase: currentPhase,
            periodDay: currentPeriodDay,
            profile: currentProfile,
            metrics: healthMetrics
        )
    }
    
    /// 刷新饮食推荐
    func refreshDietRecommendation(profile: UserProfile?, metrics: [HealthMetric]) {
        currentProfile = profile
        healthMetrics = metrics
        loadDietRecommendation()
    }
    
    // MARK: - 食物相关方法
    
    /// 获取所有食物
    func allFoods() -> [FoodItem] {
        return DietKnowledgeBase.allFoods
    }
    
    /// 获取指定分类的食物
    func foods(for category: FoodCategory) -> [FoodItem] {
        return DietKnowledgeBase.foods(for: category)
    }
    
    /// 获取适合当前阶段的食物
    func foodsForCurrentPhase() -> [FoodItem] {
        return DietKnowledgeBase.foods(forPhase: currentPhase.rawValue)
    }
    
    /// 获取今日饮食小贴士
    func getDietTip() -> String {
        return RecommendationEngine.getDailyTip(
            phase: currentPhase,
            periodDay: currentPeriodDay,
            profile: currentProfile
        )
    }
    
    // MARK: - 推荐内容
    
    /// 获取当前分类的推荐
    func getRecommendations() -> [Recommendation] {
        return engine.generateRecommendations(
            category: selectedCategory,
            phase: currentPhase,
            profile: currentProfile,
            metrics: healthMetrics
        )
    }
    
    /// 获取今日提示
    func getDailyTip() -> String {
        return engine.getDailyTip(
            phase: currentPhase,
            profile: currentProfile
        )
    }
    
    /// 获取营养建议
    func getNutritionAdvice() -> [NutritionAdvice] {
        return engine.getNutritionAdvice(
            phase: currentPhase,
            profile: currentProfile,
            metrics: healthMetrics
        )
    }
}

// MARK: - 推荐分类
enum RecommendCategory: String, CaseIterable {
    case diet = "饮食"
    case exercise = "运动"
    case skincare = "护肤"
    case mood = "情绪"
    
    var icon: String {
        switch self {
        case .diet: return "fork.knife"
        case .exercise: return "figure.run"
        case .skincare: return "sparkles"
        case .mood: return "heart.fill"
        }
    }
}

// MARK: - 推荐模型
struct Recommendation: Identifiable {
    let id = UUID()
    let title: String
    let description: String
    let icon: String
    let color: Color
    let tags: [String]
    let priority: Int // 优先级，1最高
}

// MARK: - 营养建议模型
struct NutritionAdvice: Identifiable {
    let id = UUID()
    let nutrient: String // 营养素名称
    let status: NutrientStatus // 状态
    let currentValue: Double? // 当前值
    let targetValue: Double // 目标值
    let unit: String
    let advice: String // 建议
    let foods: [String] // 推荐食物
}

enum NutrientStatus: String {
    case deficient = "不足"
    case normal = "正常"
    case excessive = "过量"
    
    var color: Color {
        switch self {
        case .deficient: return .warning
        case .normal: return .success
        case .excessive: return .error
        }
    }
}
