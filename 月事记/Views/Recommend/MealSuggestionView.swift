import SwiftUI

/// 餐食搭配建议视图
/// 展示一日三餐的搭配建议
struct MealSuggestionView: View {
    let mealSuggestion: MealSuggestion
    let phase: AppConstants.CyclePhase
    
    var body: some View {
        ScrollView {
            VStack(spacing: AppConstants.Spacing.lg) {
                // 头部
                headerSection
                
                // 餐食卡片
                VStack(spacing: AppConstants.Spacing.md) {
                    MealCard(
                        mealType: .breakfast,
                        content: mealSuggestion.breakfast,
                        phase: phase
                    )
                    
                    MealCard(
                        mealType: .lunch,
                        content: mealSuggestion.lunch,
                        phase: phase
                    )
                    
                    MealCard(
                        mealType: .dinner,
                        content: mealSuggestion.dinner,
                        phase: phase
                    )
                    
                    if let snack = mealSuggestion.snack {
                        MealCard(
                            mealType: .snack,
                            content: snack,
                            phase: phase
                        )
                    }
                }
                .padding(.horizontal, AppConstants.Spacing.md)
                
                // 小贴士
                tipSection
                
                Spacer().frame(height: AppConstants.Spacing.lg)
            }
        }
        .background(Color.creamBackground)
        .navigationTitle("餐食搭配")
        .navigationBarTitleDisplayMode(.inline)
    }
    
    // MARK: - 头部
    private var headerSection: some View {
        VStack(spacing: AppConstants.Spacing.md) {
            // 图标
            ZStack {
                Circle()
                    .fill(phase.color.opacity(0.15))
                    .frame(width: 72, height: 72)
                
                Image(systemName: "fork.knife.circle.fill")
                    .font(.system(size: AppConstants.FontSize.display))
                    .foregroundColor(phase.color)
            }
            
            Text("今日餐食搭配")
                .font(.system(size: AppConstants.FontSize.title2, weight: .bold))
                .foregroundColor(.textPrimary)
            
            HStack(spacing: AppConstants.Spacing.xs) {
                Image(systemName: phase.icon)
                    .font(.system(size: AppConstants.FontSize.small))
                Text("适合\(phase.rawValue)")
                    .font(.system(size: AppConstants.FontSize.body))
            }
            .foregroundColor(phase.color)
        }
        .padding(.vertical, AppConstants.Spacing.lg)
    }
    
    // MARK: - 小贴士
    private var tipSection: some View {
        VStack(alignment: .leading, spacing: AppConstants.Spacing.sm) {
            HStack {
                Image(systemName: "lightbulb.fill")
                    .foregroundColor(.lutealOrange)
                Text("饮食小贴士")
                    .font(.system(size: AppConstants.FontSize.body, weight: .semibold))
                    .foregroundColor(.textPrimary)
            }
            
            Text(tipContent)
                .font(.system(size: AppConstants.FontSize.caption))
                .foregroundColor(.textSecondary)
                .lineSpacing(AppConstants.LineSpacing.relaxed)
        }
        .padding(AppConstants.Spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.lutealOrange.opacity(0.1))
        .cornerRadius(AppConstants.CornerRadius.large)
        .padding(.horizontal, AppConstants.Spacing.md)
    }
    
    private var tipContent: String {
        switch phase {
        case .menstrual:
            return "经期期间宜温补，少食生冷。红糖姜茶、红枣等暖宫食物是好选择，同时注意补铁防贫血。"
        case .follicular:
            return "卵泡期是身体恢复期，新陈代谢加快，适合增加蛋白质摄入，也是减脂的黄金时期。"
        case .ovulation:
            return "排卵期身体状态最佳，可适当增加运动量，饮食上注重高蛋白和钙质补充。"
        case .luteal:
            return "黄体期情绪可能波动，多食安神类食物如香蕉、坚果，适当摄入甜食也能改善心情。"
        }
    }
}

// MARK: - 餐食类型
enum MealType {
    case breakfast
    case lunch
    case dinner
    case snack
    
    var title: String {
        switch self {
        case .breakfast: return "早餐"
        case .lunch: return "午餐"
        case .dinner: return "晚餐"
        case .snack: return "加餐"
        }
    }
    
    var icon: String {
        switch self {
        case .breakfast: return "sunrise.fill"
        case .lunch: return "sun.max.fill"
        case .dinner: return "sunset.fill"
        case .snack: return "cup.and.saucer.fill"
        }
    }
    
    var color: Color {
        switch self {
        case .breakfast: return .lutealOrange
        case .lunch: return .periodRed
        case .dinner: return .ovulationPurple
        case .snack: return .follicularGreen
        }
    }
    
    var emoji: String {
        switch self {
        case .breakfast: return "🍳"
        case .lunch: return "🍱"
        case .dinner: return "🍲"
        case .snack: return "🧁"
        }
    }
}

// MARK: - 餐食卡片
struct MealCard: View {
    let mealType: MealType
    let content: String
    let phase: AppConstants.CyclePhase
    
    var body: some View {
        HStack(alignment: .top, spacing: AppConstants.Spacing.md) {
            // 餐食类型图标
            VStack {
                Text(mealType.emoji)
                    .font(.system(size: AppConstants.FontSize.title1))
                
                Text(mealType.title)
                    .font(.system(size: AppConstants.FontSize.caption, weight: .semibold))
                    .foregroundColor(mealType.color)
            }
            .frame(width: 60)
            
            // 分隔线
            Rectangle()
                .fill(mealType.color.opacity(0.3))
                .frame(width: 2)
            
            // 餐食内容
            VStack(alignment: .leading, spacing: AppConstants.Spacing.xs) {
                // 时间提示
                Text(timeHint)
                    .font(.system(size: AppConstants.FontSize.tiny))
                    .foregroundColor(.textPlaceholder)
                
                // 餐食内容
                Text(content)
                    .font(.system(size: AppConstants.FontSize.body))
                    .foregroundColor(.textPrimary)
                    .lineSpacing(AppConstants.LineSpacing.normal)
            }
            
            Spacer()
        }
        .padding(AppConstants.Spacing.md)
        .background(Color.cardBackground)
        .cornerRadius(AppConstants.CornerRadius.large)
        .shadow(AppConstants.Shadow.card)
    }
    
    private var timeHint: String {
        switch mealType {
        case .breakfast: return "7:00 - 9:00"
        case .lunch: return "11:30 - 13:00"
        case .dinner: return "18:00 - 19:30"
        case .snack: return "下午茶 / 夜宵"
        }
    }
}

#Preview {
    NavigationStack {
        MealSuggestionView(
            mealSuggestion: MealSuggestion(
                breakfast: "红糖小米粥 + 水煮蛋 + 红枣3颗",
                lunch: "番茄牛腩面 + 清炒菠菜",
                dinner: "红枣桂圆银耳汤 + 蒸鱼 + 糙米饭",
                snack: "一杯红糖姜茶"
            ),
            phase: .menstrual
        )
    }
}
