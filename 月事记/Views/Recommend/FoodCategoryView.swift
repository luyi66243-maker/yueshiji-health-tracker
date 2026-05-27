import SwiftUI

/// 食物分类列表视图
/// 显示某个分类下的所有食物
struct FoodCategoryView: View {
    let category: FoodCategory
    
    /// 该分类的食物列表
    private var foods: [FoodItem] {
        DietKnowledgeBase.foods(for: category)
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: AppConstants.Spacing.md) {
                // 分类头部
                categoryHeader
                
                // 食物列表
                LazyVStack(spacing: AppConstants.Spacing.md) {
                    ForEach(foods) { food in
                        NavigationLink {
                            FoodDetailView(food: food)
                        } label: {
                            FoodListCard(food: food)
                        }
                    }
                }
            }
            .padding(AppConstants.Spacing.md)
        }
        .background(Color.creamBackground)
        .navigationTitle(category.rawValue)
        .navigationBarTitleDisplayMode(.inline)
    }
    
    // MARK: - 分类头部
    private var categoryHeader: some View {
        VStack(spacing: AppConstants.Spacing.md) {
            // 图标
            ZStack {
                Circle()
                    .fill(category.color.opacity(0.15))
                    .frame(width: 72, height: 72)
                
                Image(systemName: category.iconName)
                    .font(.system(size: AppConstants.FontSize.display))
                    .foregroundColor(category.color)
            }
            
            // 分类名称
            Text(category.rawValue)
                .font(.system(size: AppConstants.FontSize.title2, weight: .bold))
                .foregroundColor(category.color)
            
            // 分类描述
            Text(category.description)
                .font(.system(size: AppConstants.FontSize.body))
                .foregroundColor(.textSecondary)
            
            // 食物数量
            Text("共 \(foods.count) 种推荐食物")
                .font(.system(size: AppConstants.FontSize.caption))
                .foregroundColor(.textPlaceholder)
        }
        .padding(.vertical, AppConstants.Spacing.lg)
    }
}

// MARK: - 食物列表卡片
struct FoodListCard: View {
    let food: FoodItem
    
    var body: some View {
        HStack(spacing: AppConstants.Spacing.md) {
            // 使用 SF Symbol，避免 emoji 缺字形显示为问号
            Image(systemName: food.iconSymbolName)
                .font(.system(size: AppConstants.FontSize.title1))
                .foregroundColor(food.category.color)
                .frame(width: 60, height: 60)
                .background(food.category.color.opacity(0.1))
                .cornerRadius(AppConstants.CornerRadius.medium)
            
            // 内容
            VStack(alignment: .leading, spacing: AppConstants.Spacing.xs) {
                // 食物名称
                Text(food.name)
                    .font(.system(size: AppConstants.FontSize.body, weight: .semibold))
                    .foregroundColor(.textPrimary)
                
                // 营养成分简述
                Text(food.nutrients)
                    .font(.system(size: AppConstants.FontSize.caption))
                    .foregroundColor(.textSecondary)
                    .lineLimit(1)
                
                // 功效标签
                Text(food.benefit)
                    .font(.system(size: AppConstants.FontSize.micro))
                    .foregroundColor(.textSecondary)
                    .lineLimit(1)
                
                // 适用阶段
                HStack(spacing: 4) {
                    ForEach(food.applicablePhases.prefix(3), id: \.self) { phase in
                        Text(phase)
                            .font(.system(size: AppConstants.FontSize.tiny))
                            .foregroundColor(phaseColor(for: phase))
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(phaseColor(for: phase).opacity(0.1))
                            .cornerRadius(AppConstants.CornerRadius.pill)
                    }
                }
            }
            
            Spacer()
            
            // 箭头
            Image(systemName: "chevron.right")
                .font(.system(size: AppConstants.FontSize.small))
                .foregroundColor(.textPlaceholder)
        }
        .padding(AppConstants.Spacing.md)
        .background(Color.cardBackground)
        .cornerRadius(AppConstants.CornerRadius.large)
        .shadow(AppConstants.Shadow.card)
    }
    
    /// 获取阶段对应的颜色
    private func phaseColor(for phase: String) -> Color {
        switch phase {
        case "经期": return .periodRed
        case "卵泡期": return .follicularGreen
        case "排卵期": return .ovulationPurple
        case "黄体期": return .lutealOrange
        default: return .primaryPink
        }
    }
}

#Preview {
    NavigationStack {
        FoodCategoryView(category: .ironRich)
    }
}
