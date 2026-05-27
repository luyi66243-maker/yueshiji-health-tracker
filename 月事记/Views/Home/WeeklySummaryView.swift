import SwiftUI
import SwiftData

/// 周报总结视图
/// 展示本周的活动统计和个性化建议
struct WeeklySummaryView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    @Query private var activities: [DailyActivity]
    @Query private var profiles: [UserProfile]
    
    @State private var summary: WeeklySummary?
    @State private var isLoading = true
    
    private var profile: UserProfile? {
        profiles.first
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: AppConstants.Spacing.lg) {
                    if isLoading {
                        loadingView
                    } else if let summary = summary {
                        // 顶部标题区域
                        headerSection(summary: summary)
                        
                        // 一周数据总览
                        statsOverviewSection(summary: summary)
                        
                        // 个性化建议列表
                        suggestionsSection(summary: summary)
                        
                        // 鼓励语区域
                        encouragementSection(summary: summary)
                    } else {
                        emptyStateView
                    }
                }
                .padding()
            }
            .background(Color.creamBackground)
            .navigationTitle("本周小结")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("完成") {
                        dismiss()
                    }
                    .foregroundColor(.primaryPink)
                }
            }
        }
        .onAppear {
            generateSummary()
        }
    }
    
    // MARK: - 顶部标题区域
    
    @ViewBuilder
    private func headerSection(summary: WeeklySummary) -> some View {
        VStack(spacing: AppConstants.Spacing.sm) {
            // 装饰图标
            HStack(spacing: AppConstants.Spacing.sm) {
                Image(systemName: "sparkles")
                    .accessibilityHidden(true)
                    .foregroundColor(.primaryPink)
                Text("本周小结")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.textPrimary)
                Image(systemName: "sparkles")
                    .accessibilityHidden(true)
                    .foregroundColor(.lavender)
            }
            
            // 日期范围
            Text(summary.dateRangeDescription)
                .accessibilityAddTraits(.isSummaryElement)
                .font(.subheadline)
                .foregroundColor(.textSecondary)
        }
        .padding(.vertical, AppConstants.Spacing.sm)
    }
    
    // MARK: - 一周数据总览
    
    @ViewBuilder
    private func statsOverviewSection(summary: WeeklySummary) -> some View {
        VStack(alignment: .leading, spacing: AppConstants.Spacing.md) {
            Text("本周数据")
                .font(.headline)
                .foregroundColor(.textPrimary)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: AppConstants.Spacing.sm) {
                    // 加班天数/时长
                    statsCard(
                        icon: "briefcase.fill",
                        iconColor: .coralAccent,
                        title: "加班",
                        value: "\(summary.overtimeDays)天",
                        subtitle: String(format: "%.1f小时", summary.totalOvertimeHours)
                    )
                    
                    // 运动天数/时长
                    statsCard(
                        icon: "figure.run",
                        iconColor: .follicularGreen,
                        title: "运动",
                        value: "\(summary.exerciseDays)天",
                        subtitle: String(format: "%.1f小时", summary.totalExerciseHours)
                    )
                    
                    // 睡眠质量
                    statsCard(
                        icon: "moon.zzz.fill",
                        iconColor: .lavender,
                        title: "睡眠",
                        value: summary.sleepQualityEmoji,
                        subtitle: summary.sleepQualityDescription
                    )
                    
                    // 疲劳度
                    fatigueCard(summary: summary)
                }
                .padding(.horizontal, AppConstants.Spacing.xs)
            }
        }
    }
    
    @ViewBuilder
    private func statsCard(
        icon: String,
        iconColor: Color,
        title: String,
        value: String,
        subtitle: String
    ) -> some View {
        VStack(spacing: AppConstants.Spacing.sm) {
            // 图标
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(iconColor)
            
            // 标题
            Text(title)
                .font(.caption)
                .foregroundColor(.textSecondary)
            
            // 数值
            Text(value)
                .font(.title3)
                .fontWeight(.bold)
                .foregroundColor(.textPrimary)
            
            // 副标题
            Text(subtitle)
                .font(.caption2)
                .foregroundColor(.textSecondary)
        }
        .frame(width: 90, height: 120)
        .background(Color.cardBackground)
        .cornerRadius(AppConstants.CornerRadius.medium)
        .shadow(AppConstants.Shadow.card)
        .accessibilityElement(children: .combine)
        .accessibilityLabel(Text("\(title)：\(value)，\(subtitle)"))
    }
    
    @ViewBuilder
    private func fatigueCard(summary: WeeklySummary) -> some View {
        let fatigueLevel = summary.fatigueLevelEnum
        let color = Color(hex: fatigueLevel.colorHex)
        
        VStack(spacing: AppConstants.Spacing.sm) {
            // 图标
            Image(systemName: "battery.100")
                .font(.title2)
                .foregroundColor(color)
            
            // 标题
            Text("疲劳度")
                .font(.caption)
                .foregroundColor(.textSecondary)
            
            // 数值
            Text(fatigueLevel.emoji)
                .font(.title3)
            
            // 标签
            Text(fatigueLevel.rawValue)
                .font(.caption2)
                .foregroundColor(.white)
                .padding(.horizontal, AppConstants.Spacing.sm)
                .padding(.vertical, 2)
                .background(color)
                .cornerRadius(AppConstants.CornerRadius.small)
        }
        .frame(width: 90, height: 120)
        .background(Color.cardBackground)
        .cornerRadius(AppConstants.CornerRadius.medium)
        .shadow(AppConstants.Shadow.card)
        .accessibilityElement(children: .combine)
        .accessibilityLabel(Text("疲劳度：\(fatigueLevel.rawValue)"))
    }
    
    // MARK: - 个性化建议列表
    
    @ViewBuilder
    private func suggestionsSection(summary: WeeklySummary) -> some View {
        VStack(alignment: .leading, spacing: AppConstants.Spacing.md) {
            HStack {
                Image(systemName: "lightbulb.fill")
                    .accessibilityHidden(true)
                    .foregroundColor(.warning)
                Text("给你的小建议")
                    .font(.headline)
                    .foregroundColor(.textPrimary)
            }
            
            VStack(spacing: AppConstants.Spacing.sm) {
                ForEach(Array(summary.suggestions.enumerated()), id: \.offset) { index, suggestion in
                    suggestionCard(suggestion: suggestion, index: index)
                }
            }
        }
    }
    
    @ViewBuilder
    private func suggestionCard(suggestion: String, index: Int) -> some View {
        let colors: [Color] = [.primaryPink, .lavender, .follicularGreen, .coralAccent, .lutealOrange]
        let icons = ["heart.fill", "leaf.fill", "sparkles", "star.fill", "sun.max.fill"]
        let color = colors[index % colors.count]
        let icon = icons[index % icons.count]
        
        HStack(spacing: AppConstants.Spacing.sm) {
            // 左侧彩色竖条
            RoundedRectangle(cornerRadius: 2)
                .accessibilityHidden(true)
                .fill(color)
                .frame(width: 4)
            
            // 图标
            Image(systemName: icon)
                .accessibilityHidden(true)
                .font(.body)
                .foregroundColor(color)
                .frame(width: AppConstants.IconSize.xxl)
            
            // 建议文字
            Text(suggestion)
                .font(.subheadline)
                .foregroundColor(.textPrimary)
                .lineLimit(3)
            
            Spacer()
        }
        .padding(12)
        .background(color.opacity(0.1))
        .cornerRadius(AppConstants.CornerRadius.medium)
        .accessibilityElement(children: .combine)
        .accessibilityLabel(Text("建议\(index + 1)：\(suggestion)"))
    }
    
    @ViewBuilder
    private func encouragementSection(summary: WeeklySummary) -> some View {
        VStack(spacing: AppConstants.Spacing.md) {
            // 鼓励语
            Text(summary.encouragement)
                .font(.body)
                .fontWeight(.medium)
                .foregroundColor(.white)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 20)
            
            // 装饰文字
            HStack(spacing: AppConstants.Spacing.sm) {
                Image(systemName: "heart.fill")
                    .accessibilityHidden(true)
                    .foregroundColor(.white.opacity(0.8))
                Text("你很棒！")
                    .font(.headline)
                    .foregroundColor(.white)
                Image(systemName: "heart.fill")
                    .accessibilityHidden(true)
                    .foregroundColor(.white.opacity(0.8))
            }
        }
        .padding(.vertical, AppConstants.Spacing.lg)
        .padding(.horizontal, AppConstants.Spacing.md)
        .frame(maxWidth: .infinity)
        .background(
            LinearGradient(
                colors: [.primaryPink, .lavender],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .cornerRadius(AppConstants.CornerRadius.large)
        .shadow(AppConstants.Shadow.elevated)
        .accessibilityElement(children: .combine)
        .accessibilityLabel(Text("鼓励语：\(summary.encouragement)"))
    }
    
    // MARK: - 加载视图
    
    @ViewBuilder
    private var loadingView: some View {
        VStack(spacing: AppConstants.Spacing.md) {
            ProgressView()
                .scaleEffect(1.2)
            Text("正在生成周报...")
                .font(.subheadline)
                .foregroundColor(.textSecondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(.vertical, 100)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("正在生成周报，请稍候")
    }
    
    // MARK: - 空状态视图
    
    @ViewBuilder
    private var emptyStateView: some View {
        VStack(spacing: AppConstants.Spacing.md) {
            Image(systemName: "doc.text.magnifyingglass")
                .accessibilityHidden(true)
                .font(.system(size: AppConstants.IconSize.jumbo))
                .foregroundColor(.textPlaceholder)
            
            Text("暂无数据")
                .font(.headline)
                .foregroundColor(.textSecondary)
            
            Text("快去记录你的每日活动吧~")
                .font(.subheadline)
                .foregroundColor(.textPlaceholder)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(.vertical, 100)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("暂无数据，快去记录你的每日活动吧")
    }
    
    // MARK: - 生成周报
    
    private func generateSummary() {
        isLoading = true
        
        // 获取本周活动
        let calendar = Calendar.current
        let today = Date()
        guard let weekStart = calendar.date(from: calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: today)) else {
            isLoading = false
            return
        }
        let weekEnd = calendar.date(byAdding: .day, value: 7, to: weekStart) ?? today
        
        let weekActivities = activities.filter { activity in
            activity.date >= weekStart && activity.date < weekEnd
        }
        
        // 生成周报
        if let userProfile = profile {
            summary = WeeklySummaryEngine.generateSummary(
                activities: weekActivities,
                profile: userProfile
            )
        } else {
            // 如果没有用户档案，使用默认档案
            let defaultProfile = UserProfile()
            summary = WeeklySummaryEngine.generateSummary(
                activities: weekActivities,
                profile: defaultProfile
            )
        }
        
        isLoading = false
    }
}

#Preview {
    WeeklySummaryView()
        .modelContainer(for: [DailyActivity.self, UserProfile.self, WeeklySummary.self], inMemory: true)
}
