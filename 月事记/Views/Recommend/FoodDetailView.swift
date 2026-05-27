import SwiftUI

/// 食物详情视图
/// 展示食物的完整信息
struct FoodDetailView: View {
    let food: FoodItem
    
    var body: some View {
        ScrollView {
            VStack(spacing: AppConstants.Spacing.lg) {
                // 头部区域
                headerSection
                
                // 信息卡片
                VStack(spacing: AppConstants.Spacing.md) {
                    // 营养成分
                    InfoCard(
                        icon: "chart.bar.fill",
                        iconColor: .follicularGreen,
                        title: "营养成分",
                        content: food.nutrients
                    )
                    
                    // 功效说明
                    InfoCard(
                        icon: "heart.fill",
                        iconColor: .periodRed,
                        title: "功效说明",
                        content: food.benefit
                    )
                    
                    // 食用建议
                    InfoCard(
                        icon: "fork.knife",
                        iconColor: .lutealOrange,
                        title: "食用建议",
                        content: food.howToEat
                    )
                    
                    // 适用阶段
                    applicablePhasesCard
                }
                .padding(.horizontal, AppConstants.Spacing.md)
                
                Spacer().frame(height: AppConstants.Spacing.lg)
            }
        }
        .background(Color.creamBackground)
        .navigationTitle(food.name)
        .navigationBarTitleDisplayMode(.inline)
    }
    
    // MARK: - 头部区域
    private var headerSection: some View {
        VStack(spacing: AppConstants.Spacing.md) {
            // 使用 SF Symbol，避免 emoji 缺字形显示为问号
            Image(systemName: food.iconSymbolName)
                .font(.system(size: AppConstants.FontSize.jumbo))
                .foregroundColor(food.category.color)
                .frame(width: 110, height: 110)
                .background(food.category.color.opacity(0.12))
                .clipShape(Circle())
                .shadow(AppConstants.Shadow.elevated)
            
            // 食物名称
            Text(food.name)
                .font(.system(size: AppConstants.FontSize.title1, weight: .bold))
                .foregroundColor(.textPrimary)
            
            // 分类标签
            HStack(spacing: AppConstants.Spacing.xs) {
                Image(systemName: food.category.iconName)
                    .font(.system(size: AppConstants.FontSize.small))
                
                Text(food.category.rawValue)
                    .font(.system(size: AppConstants.FontSize.body, weight: .medium))
            }
            .foregroundColor(food.category.color)
            .padding(.horizontal, AppConstants.Spacing.md)
            .padding(.vertical, AppConstants.Spacing.sm)
            .background(food.category.color.opacity(0.1))
            .cornerRadius(AppConstants.CornerRadius.pill)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, AppConstants.Spacing.xl)
        .background(
            LinearGradient(
                colors: [food.category.color.opacity(0.1), Color.creamBackground],
                startPoint: .top,
                endPoint: .bottom
            )
        )
    }
    
    // MARK: - 适用阶段卡片
    private var applicablePhasesCard: some View {
        VStack(alignment: .leading, spacing: AppConstants.Spacing.md) {
            HStack(spacing: AppConstants.Spacing.sm) {
                Image(systemName: "calendar.circle.fill")
                    .font(.system(size: AppConstants.FontSize.title3))
                    .foregroundColor(.ovulationPurple)
                
                Text("适用周期阶段")
                    .font(.system(size: AppConstants.FontSize.body, weight: .semibold))
                    .foregroundColor(.textPrimary)
            }
            
            FlowLayout(spacing: AppConstants.Spacing.sm) {
                ForEach(food.applicablePhases, id: \.self) { phase in
                    PhaseTag(phase: phase)
                }
            }
        }
        .padding(AppConstants.Spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.cardBackground)
        .cornerRadius(AppConstants.CornerRadius.large)
        .shadow(AppConstants.Shadow.card)
    }
}

// MARK: - 信息卡片
struct InfoCard: View {
    let icon: String
    let iconColor: Color
    let title: String
    let content: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: AppConstants.Spacing.sm) {
            HStack(spacing: AppConstants.Spacing.sm) {
                Image(systemName: icon)
                    .font(.system(size: AppConstants.FontSize.title3))
                    .foregroundColor(iconColor)
                
                Text(title)
                    .font(.system(size: AppConstants.FontSize.body, weight: .semibold))
                    .foregroundColor(.textPrimary)
            }
            
            Text(content)
                .font(.system(size: AppConstants.FontSize.body))
                .foregroundColor(.textSecondary)
                .lineSpacing(AppConstants.LineSpacing.relaxed)
        }
        .padding(AppConstants.Spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.cardBackground)
        .cornerRadius(AppConstants.CornerRadius.large)
        .shadow(AppConstants.Shadow.card)
    }
}

// MARK: - 阶段标签
struct PhaseTag: View {
    let phase: String
    
    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: phaseIcon)
                .font(.system(size: AppConstants.FontSize.caption))
            
            Text(phase)
                .font(.system(size: AppConstants.FontSize.caption, weight: .medium))
        }
        .foregroundColor(phaseColor)
        .padding(.horizontal, AppConstants.Spacing.sm)
        .padding(.vertical, 6)
        .background(phaseColor.opacity(0.1))
        .cornerRadius(AppConstants.CornerRadius.pill)
    }
    
    private var phaseColor: Color {
        switch phase {
        case "经期": return .periodRed
        case "卵泡期": return .follicularGreen
        case "排卵期": return .ovulationPurple
        case "黄体期": return .lutealOrange
        default: return .primaryPink
        }
    }
    
    private var phaseIcon: String {
        switch phase {
        case "经期": return "drop.fill"
        case "卵泡期": return "leaf.fill"
        case "排卵期": return "sparkles"
        case "黄体期": return "moon.fill"
        default: return "circle.fill"
        }
    }
}

#Preview {
    NavigationStack {
        FoodDetailView(food: DietKnowledgeBase.ironRichFoods[0])
    }
}
