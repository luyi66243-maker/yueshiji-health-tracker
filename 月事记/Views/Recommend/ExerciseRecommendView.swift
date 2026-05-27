import SwiftUI
import SwiftData

/// 运动项目数据模型
struct ExerciseItem: Identifiable {
    let id = UUID()
    let icon: String
    let name: String
    let duration: String
    let intensity: String
    let benefit: String
    let suitableMood: String
}

/// 运动警告数据模型
struct ExerciseWarning: Identifiable {
    let id = UUID()
    let text: String
}

/// 运动推荐数据
struct ExerciseRecommendation {
    let phase: CyclePhase
    let title: String
    let subtitle: String
    let exercises: [ExerciseItem]
    let warnings: [ExerciseWarning]
    let tip: String
}

/// 运动推荐视图
struct ExerciseRecommendView: View {
    @Query private var userProfiles: [UserProfile]
    
    private var userProfile: UserProfile? {
        userProfiles.first
    }
    
    private var currentPhase: CyclePhase {
        guard let profile = userProfile, let lastPeriod = profile.lastPeriodDate else {
            return .follicular
        }
        return CycleCalculator.currentPhase(
            for: Date(),
            lastPeriodDate: lastPeriod,
            cycleLength: profile.cycleLength,
            periodLength: profile.periodLength
        )
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: AppConstants.Spacing.lg) {
                // 当前阶段头部
                phaseHeaderView
                
                // 推荐运动列表
                recommendedExercisesView
                
                // 注意事项
                warningsView
                
                // 小贴士
                tipView
            }
            .padding(AppConstants.Spacing.md)
        }
        .background(Color.creamBackground)
        .navigationTitle("运动推荐")
        .navigationBarTitleDisplayMode(.inline)
    }
    
    // MARK: - 当前阶段头部
    private var phaseHeaderView: some View {
        let recommendation = getRecommendation(for: currentPhase)
        
        return VStack(spacing: AppConstants.Spacing.sm) {
            // 阶段图标
            ZStack {
                Circle()
                    .fill(currentPhase.color.opacity(0.2))
                    .frame(width: 80, height: 80)
                
                Image(systemName: currentPhase.icon)
                    .font(.system(size: AppConstants.FontSize.display))
                    .foregroundColor(currentPhase.color)
            }
            
            Text("当前处于\(currentPhase.rawValue)")
                .font(.system(size: AppConstants.FontSize.title3, weight: .semibold))
                .foregroundColor(.textPrimary)
            
            Text(recommendation.subtitle)
                .font(.system(size: AppConstants.FontSize.body))
                .foregroundColor(.textSecondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, AppConstants.Spacing.lg)
        .background(
            RoundedRectangle(cornerRadius: AppConstants.CornerRadius.large)
                .fill(
                    LinearGradient(
                        colors: [currentPhase.color.opacity(0.15), currentPhase.color.opacity(0.05)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        )
    }
    
    // MARK: - 推荐运动列表
    private var recommendedExercisesView: some View {
        let recommendation = getRecommendation(for: currentPhase)
        
        return VStack(alignment: .leading, spacing: AppConstants.Spacing.md) {
            HStack {
                Image(systemName: "figure.run")
                    .foregroundColor(currentPhase.color)
                Text("推荐运动")
                    .font(.system(size: AppConstants.FontSize.title3, weight: .semibold))
                Spacer()
            }
            
            ForEach(recommendation.exercises) { exercise in
                exerciseCard(exercise)
            }
        }
    }
    
    // 运动卡片
    private func exerciseCard(_ exercise: ExerciseItem) -> some View {
        HStack(spacing: AppConstants.Spacing.md) {
            // 图标
            ZStack {
                Circle()
                    .fill(currentPhase.color.opacity(0.15))
                    .frame(width: 56, height: 56)
                
                Image(systemName: exercise.icon)
                    .font(.system(size: AppConstants.FontSize.title2))
                    .foregroundColor(currentPhase.color)
            }
            
            // 内容
            VStack(alignment: .leading, spacing: AppConstants.Spacing.xs) {
                Text(exercise.name)
                    .font(.system(size: AppConstants.FontSize.body, weight: .semibold))
                    .foregroundColor(.textPrimary)
                
                Text(exercise.benefit)
                    .font(.system(size: AppConstants.FontSize.caption))
                    .foregroundColor(.textSecondary)
                    .lineLimit(2)
                
                HStack(spacing: AppConstants.Spacing.md) {
                    // 时长
                    HStack(spacing: 4) {
                        Image(systemName: "clock")
                            .font(.system(size: AppConstants.FontSize.tiny))
                        Text(exercise.duration)
                            .font(.system(size: AppConstants.FontSize.micro))
                    }
                    .foregroundColor(.textPlaceholder)
                    
                    // 强度
                    HStack(spacing: 4) {
                        Image(systemName: "bolt")
                            .font(.system(size: AppConstants.FontSize.tiny))
                        Text(exercise.intensity)
                            .font(.system(size: AppConstants.FontSize.micro))
                    }
                    .foregroundColor(.textPlaceholder)
                    
                    // 适合心情
                    HStack(spacing: 4) {
                        Image(systemName: "heart")
                            .font(.system(size: AppConstants.FontSize.tiny))
                        Text(exercise.suitableMood)
                            .font(.system(size: AppConstants.FontSize.micro))
                    }
                    .foregroundColor(.textPlaceholder)
                }
            }
            
            Spacer()
        }
        .padding(AppConstants.Spacing.md)
        .background(Color.cardBackground)
        .cornerRadius(AppConstants.CornerRadius.medium)
        .shadow(AppConstants.Shadow.light)
    }
    
    // MARK: - 注意事项
    private var warningsView: some View {
        let recommendation = getRecommendation(for: currentPhase)
        
        return Group {
            if !recommendation.warnings.isEmpty {
                VStack(alignment: .leading, spacing: AppConstants.Spacing.sm) {
                    HStack {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .foregroundColor(.warning)
                        Text("注意事项")
                            .font(.system(size: AppConstants.FontSize.body, weight: .semibold))
                        Spacer()
                    }
                    
                    ForEach(recommendation.warnings) { warning in
                        HStack(alignment: .top, spacing: AppConstants.Spacing.sm) {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundColor(.error.opacity(0.7))
                                .font(.system(size: AppConstants.FontSize.small))
                            
                            Text(warning.text)
                                .font(.system(size: AppConstants.FontSize.caption))
                                .foregroundColor(.textSecondary)
                        }
                    }
                }
                .padding(AppConstants.Spacing.md)
                .background(Color.warning.opacity(0.08))
                .cornerRadius(AppConstants.CornerRadius.medium)
            }
        }
    }
    
    // MARK: - 小贴士
    private var tipView: some View {
        let recommendation = getRecommendation(for: currentPhase)
        
        return HStack(spacing: AppConstants.Spacing.sm) {
            Image(systemName: "lightbulb.fill")
                .foregroundColor(.lutealOrange)
            
            Text(recommendation.tip)
                .font(.system(size: AppConstants.FontSize.body))
                .foregroundColor(.textPrimary)
        }
        .padding(AppConstants.Spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.lutealOrange.opacity(0.1))
        .cornerRadius(AppConstants.CornerRadius.medium)
    }
    
    // MARK: - 获取推荐数据
    private func getRecommendation(for phase: CyclePhase) -> ExerciseRecommendation {
        switch phase {
        case .menstrual:
            return ExerciseRecommendation(
                phase: .menstrual,
                title: "经期运动",
                subtitle: "身体正在更新，适合轻柔舒缓的运动",
                exercises: [
                    ExerciseItem(
                        icon: "figure.yoga",
                        name: "轻柔瑜伽",
                        duration: "15-20分钟",
                        intensity: "低强度",
                        benefit: "猫牛式、婴儿式等姿势可有效缓解痛经，放松身心",
                        suitableMood: "任何心情"
                    ),
                    ExerciseItem(
                        icon: "figure.walk",
                        name: "散步",
                        duration: "15-20分钟",
                        intensity: "低强度",
                        benefit: "舒缓身心，促进血液循环，改善情绪",
                        suitableMood: "平静/低落"
                    ),
                    ExerciseItem(
                        icon: "figure.cooldown",
                        name: "温和拉伸",
                        duration: "10-15分钟",
                        intensity: "低强度",
                        benefit: "放松腰背肌肉，缓解经期不适",
                        suitableMood: "疲惫时"
                    )
                ],
                warnings: [
                    ExerciseWarning(text: "避免剧烈运动，如跑步、跳绳等"),
                    ExerciseWarning(text: "避免倒立姿势"),
                    ExerciseWarning(text: "避免腹部强度训练")
                ],
                tip: "经期运动以舒适为主，感到不适时请立即停止休息~"
            )
            
        case .follicular:
            return ExerciseRecommendation(
                phase: .follicular,
                title: "卵泡期运动",
                subtitle: "身体恢复黄金期，精力逐渐充沛",
                exercises: [
                    ExerciseItem(
                        icon: "figure.run",
                        name: "有氧运动",
                        duration: "30-45分钟",
                        intensity: "中等强度",
                        benefit: "慢跑、跳绳、游泳等，身体恢复后的最佳有氧时期",
                        suitableMood: "开心/平静"
                    ),
                    ExerciseItem(
                        icon: "dumbbell.fill",
                        name: "力量训练",
                        duration: "30-40分钟",
                        intensity: "中高强度",
                        benefit: "增强体质，提升基础代谢，塑造身材",
                        suitableMood: "充满活力"
                    ),
                    ExerciseItem(
                        icon: "figure.dance",
                        name: "舞蹈",
                        duration: "30-60分钟",
                        intensity: "中等强度",
                        benefit: "释放活力，提升心情，增强协调性",
                        suitableMood: "开心时"
                    ),
                    ExerciseItem(
                        icon: "figure.outdoor.cycle",
                        name: "骑行",
                        duration: "30-45分钟",
                        intensity: "中等强度",
                        benefit: "享受户外，锻炼腿部力量",
                        suitableMood: "平静/开心"
                    )
                ],
                warnings: [],
                tip: "这是减脂的最佳时期！抓住机会增加运动量吧~"
            )
            
        case .ovulation:
            return ExerciseRecommendation(
                phase: .ovulation,
                title: "排卵期运动",
                subtitle: "精力最旺盛，身体状态最佳",
                exercises: [
                    ExerciseItem(
                        icon: "flame.fill",
                        name: "高强度间歇训练(HIIT)",
                        duration: "20-30分钟",
                        intensity: "高强度",
                        benefit: "精力最旺盛时期，燃脂效率最高",
                        suitableMood: "充满活力"
                    ),
                    ExerciseItem(
                        icon: "sportscourt.fill",
                        name: "团队运动",
                        duration: "45-60分钟",
                        intensity: "中高强度",
                        benefit: "社交活力最高，适合打球、健身课程等团体活动",
                        suitableMood: "开心时"
                    ),
                    ExerciseItem(
                        icon: "figure.run",
                        name: "户外跑步",
                        duration: "30-45分钟",
                        intensity: "中高强度",
                        benefit: "享受好状态，挑战自己的配速",
                        suitableMood: "任何心情"
                    ),
                    ExerciseItem(
                        icon: "figure.climbing",
                        name: "攀岩/游泳",
                        duration: "45-60分钟",
                        intensity: "中高强度",
                        benefit: "全身运动，提升耐力和力量",
                        suitableMood: "冒险心情"
                    )
                ],
                warnings: [],
                tip: "挑战自我的好时机！可以尝试平时不敢尝试的高强度运动~"
            )
            
        case .luteal:
            return ExerciseRecommendation(
                phase: .luteal,
                title: "黄体期运动",
                subtitle: "注意情绪调节，选择舒缓运动",
                exercises: [
                    ExerciseItem(
                        icon: "figure.yoga",
                        name: "瑜伽",
                        duration: "30-45分钟",
                        intensity: "低中强度",
                        benefit: "尤其是阴瑜伽，舒缓情绪，减轻焦虑",
                        suitableMood: "焦虑/烦躁"
                    ),
                    ExerciseItem(
                        icon: "figure.pool.swim",
                        name: "游泳",
                        duration: "30-40分钟",
                        intensity: "低中强度",
                        benefit: "低冲击运动，放松身心，缓解浮肿",
                        suitableMood: "任何心情"
                    ),
                    ExerciseItem(
                        icon: "brain.head.profile",
                        name: "冥想",
                        duration: "10-20分钟",
                        intensity: "静态",
                        benefit: "心灵放松，调节情绪，改善睡眠",
                        suitableMood: "焦虑/低落"
                    ),
                    ExerciseItem(
                        icon: "figure.walk",
                        name: "散步",
                        duration: "20-30分钟",
                        intensity: "低强度",
                        benefit: "减轻焦虑，保持活动量",
                        suitableMood: "任何心情"
                    )
                ],
                warnings: [
                    ExerciseWarning(text: "避免过于剧烈的运动"),
                    ExerciseWarning(text: "如有经前不适，减少运动强度")
                ],
                tip: "黄体期容易情绪波动，运动后记得补充水分和营养~"
            )
        }
    }
}

// MARK: - 其他阶段推荐卡片视图
struct PhaseExerciseCard: View {
    let phase: CyclePhase
    let isCurrentPhase: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: AppConstants.Spacing.md) {
                Image(systemName: phase.icon)
                    .font(.system(size: AppConstants.FontSize.title2))
                    .foregroundColor(phase.color)
                    .frame(width: 40)
                
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(phase.rawValue)
                            .font(.system(size: AppConstants.FontSize.body, weight: .semibold))
                            .foregroundColor(.textPrimary)
                        
                        if isCurrentPhase {
                            Text("当前")
                                .font(.system(size: AppConstants.FontSize.tiny))
                                .foregroundColor(.white)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(phase.color)
                                .cornerRadius(4)
                        }
                    }
                    
                    Text(phase.description)
                        .font(.system(size: AppConstants.FontSize.caption))
                        .foregroundColor(.textSecondary)
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .foregroundColor(.textPlaceholder)
            }
            .padding(AppConstants.Spacing.md)
            .background(isCurrentPhase ? phase.color.opacity(0.1) : Color.cardBackground)
            .cornerRadius(AppConstants.CornerRadius.medium)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

#Preview {
    NavigationStack {
        ExerciseRecommendView()
            .modelContainer(for: [UserProfile.self])
    }
}
