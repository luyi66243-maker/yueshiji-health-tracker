import SwiftUI
import SwiftData

/// 健康管理入口视图
/// 整合情绪管理和运动建议的入口
struct WellnessHubView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \DailyLog.date, order: .reverse) private var dailyLogs: [DailyLog]
    @Query private var userProfiles: [UserProfile]
    
    @State private var selectedQuickMood: MoodType?
    @State private var showMoodSaved: Bool = false
    @State private var animateMoodButton: Bool = false
    
    private var userProfile: UserProfile? {
        userProfiles.first
    }
    
    // 今日是否已记录心情
    private var hasTodayLog: Bool {
        dailyLogs.first { $0.date.isSameDay(as: Date()) } != nil
    }
    
    // 今日心情
    private var todayMood: MoodType? {
        guard let log = dailyLogs.first(where: { $0.date.isSameDay(as: Date()) }) else {
            return nil
        }
        return MoodType.from(score: log.moodScore)
    }
    
    // 当前周期阶段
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
        NavigationStack {
            ScrollView {
                VStack(spacing: AppConstants.Spacing.lg) {
                    // 顶部心情快捷记录
                    quickMoodSection
                    
                    // 功能入口卡片
                    featureCardsSection
                    
                    // 当前阶段小贴士
                    phaseTipsSection
                }
                .padding(AppConstants.Spacing.md)
            }
            .background(Color.creamBackground)
            .navigationTitle("身心管理")
            .navigationBarTitleDisplayMode(.large)
            .alert("记录成功", isPresented: $showMoodSaved) {
                Button("好的") { }
            } message: {
                Text("今日心情已记录~")
            }
        }
    }
    
    // MARK: - 快捷心情记录
    private var quickMoodSection: some View {
        VStack(spacing: AppConstants.Spacing.md) {
            HStack {
                Image(systemName: "heart.fill")
                    .foregroundColor(.primaryPink)
                Text(hasTodayLog ? "今日心情" : "记录今日心情")
                    .font(.system(size: AppConstants.FontSize.body, weight: .semibold))
                Spacer()
                
                if hasTodayLog, let mood = todayMood {
                    HStack(spacing: 4) {
                        Image(systemName: mood.icon)
                            .foregroundColor(mood.color)
                        Text(mood.name)
                            .font(.system(size: AppConstants.FontSize.caption))
                            .foregroundColor(mood.color)
                    }
                    .padding(.horizontal, AppConstants.Spacing.sm)
                    .padding(.vertical, 4)
                    .background(mood.color.opacity(0.15))
                    .cornerRadius(AppConstants.CornerRadius.pill)
                }
            }
            
            // 快捷表情选择
            HStack(spacing: AppConstants.Spacing.sm) {
                ForEach(MoodType.allCases, id: \.rawValue) { mood in
                    quickMoodButton(mood)
                }
            }
            
            // 详细记录入口
            NavigationLink(destination: MoodTrackingView()) {
                HStack {
                    Text("查看情绪趋势")
                        .font(.system(size: AppConstants.FontSize.caption))
                        .foregroundColor(.textSecondary)
                    Image(systemName: "chevron.right")
                        .font(.system(size: AppConstants.FontSize.tiny))
                        .foregroundColor(.textPlaceholder)
                }
            }
        }
        .cardStyle()
    }
    
    // 快捷心情按钮
    private func quickMoodButton(_ mood: MoodType) -> some View {
        Button(action: {
            saveQuickMood(mood)
        }) {
            VStack(spacing: 4) {
                Image(systemName: mood.icon)
                    .font(.system(size: AppConstants.FontSize.title2))
                    .foregroundColor(selectedQuickMood == mood ? mood.color : .textSecondary)
                    .scaleEffect(selectedQuickMood == mood && animateMoodButton ? 1.2 : 1.0)
                
                Text(mood.name)
                    .font(.system(size: AppConstants.FontSize.tiny))
                    .foregroundColor(selectedQuickMood == mood ? mood.color : .textPlaceholder)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, AppConstants.Spacing.sm)
            .background(
                RoundedRectangle(cornerRadius: AppConstants.CornerRadius.small)
                    .fill(todayMood == mood ? mood.color.opacity(0.15) : Color.clear)
            )
            .overlay(
                RoundedRectangle(cornerRadius: AppConstants.CornerRadius.small)
                    .stroke(todayMood == mood ? mood.color : Color.clear, lineWidth: 1.5)
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    // MARK: - 功能入口卡片
    private var featureCardsSection: some View {
        VStack(spacing: AppConstants.Spacing.md) {
            // 运动推荐
            NavigationLink(destination: ExerciseRecommendView()) {
                featureCard(
                    icon: "figure.run",
                    title: "运动推荐",
                    subtitle: "根据\(currentPhase.rawValue)定制运动方案",
                    color: currentPhase.color,
                    backgroundColor: currentPhase.color.opacity(0.1)
                )
            }
            .buttonStyle(PlainButtonStyle())
            
            // 放松练习
            NavigationLink(destination: RelaxationView()) {
                featureCard(
                    icon: "leaf.fill",
                    title: "放松练习",
                    subtitle: "呼吸练习、瑜伽姿势、冥想引导",
                    color: .lavender,
                    backgroundColor: .lavender.opacity(0.1)
                )
            }
            .buttonStyle(PlainButtonStyle())
            
            // 中医调理
            NavigationLink(destination: TCMAdviceView()) {
                featureCard(
                    icon: "leaf.circle.fill",
                    title: "中医调理",
                    subtitle: "传统智慧，温柔呵护身心",
                    color: .tcmBrown,
                    backgroundColor: .sandBackground
                )
            }
            .buttonStyle(PlainButtonStyle())
            
            // 音乐疗愈
            NavigationLink(destination: MusicRecommendView()) {
                featureCard(
                    icon: "headphones",
                    title: "音乐疗愈",
                    subtitle: "用音乐治愈心灵~",
                    color: .accentPurple,
                    backgroundColor: .lightPurpleBg
                )
            }
            .buttonStyle(PlainButtonStyle())
            
            // 疗愈小屋
            NavigationLink(destination: HealingRoomView()) {
                featureCard(
                    icon: "sparkles",
                    title: "疗愈小屋",
                    subtitle: "你值得被温柔以待~",
                    color: .warmPink,
                    backgroundColor: .lightPinkPurpleBg
                )
            }
            .buttonStyle(PlainButtonStyle())
        }
    }
    
    // 功能卡片
    private func featureCard(icon: String, title: String, subtitle: String, color: Color, backgroundColor: Color) -> some View {
        HStack(spacing: AppConstants.Spacing.md) {
            // 图标
            ZStack {
                Circle()
                    .fill(backgroundColor)
                    .frame(width: 56, height: 56)
                
                Image(systemName: icon)
                    .font(.system(size: AppConstants.FontSize.title2))
                    .foregroundColor(color)
            }
            
            // 文字
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: AppConstants.FontSize.body, weight: .semibold))
                    .foregroundColor(.textPrimary)
                
                Text(subtitle)
                    .font(.system(size: AppConstants.FontSize.caption))
                    .foregroundColor(.textSecondary)
                    .lineLimit(1)
            }
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .font(.system(size: AppConstants.FontSize.small))
                .foregroundColor(.textPlaceholder)
        }
        .padding(AppConstants.Spacing.md)
        .background(Color.cardBackground)
        .cornerRadius(AppConstants.CornerRadius.medium)
        .shadow(AppConstants.Shadow.light)
    }
    
    // MARK: - 当前阶段小贴士
    private var phaseTipsSection: some View {
        VStack(alignment: .leading, spacing: AppConstants.Spacing.md) {
            HStack {
                Image(systemName: "lightbulb.fill")
                    .foregroundColor(.warning)
                Text("\(currentPhase.rawValue)小贴士")
                    .font(.system(size: AppConstants.FontSize.body, weight: .semibold))
                Spacer()
            }
            
            VStack(alignment: .leading, spacing: AppConstants.Spacing.sm) {
                ForEach(phaseTips, id: \.self) { tip in
                    HStack(alignment: .top, spacing: AppConstants.Spacing.sm) {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: AppConstants.FontSize.small))
                            .foregroundColor(currentPhase.color)
                        
                        Text(tip)
                            .font(.system(size: AppConstants.FontSize.body))
                            .foregroundColor(.textPrimary)
                    }
                }
            }
        }
        .padding(AppConstants.Spacing.md)
        .background(
            RoundedRectangle(cornerRadius: AppConstants.CornerRadius.medium)
                .fill(currentPhase.color.opacity(0.08))
        )
    }
    
    // 阶段小贴士
    private var phaseTips: [String] {
        switch currentPhase {
        case .menstrual:
            return [
                "注意保暖，避免受凉",
                "选择轻柔舒缓的运动",
                "多喝温热饮品",
                "保证充足睡眠"
            ]
        case .follicular:
            return [
                "身体恢复期，可逐渐增加运动量",
                "是减脂的黄金时期",
                "精力逐渐充沛，适合安排重要事务",
                "可以尝试新的运动方式"
            ]
        case .ovulation:
            return [
                "精力最旺盛的阶段",
                "可以挑战高强度运动",
                "社交欲望强，适合团队活动",
                "肌肤状态最好，拍照最上镜"
            ]
        case .luteal:
            return [
                "注意情绪调节，避免过度焦虑",
                "选择瑜伽、游泳等舒缓运动",
                "控制甜食摄入",
                "保持心情愉悦，为经期做准备"
            ]
        }
    }
    
    // MARK: - 保存快捷心情
    private func saveQuickMood(_ mood: MoodType) {
        withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
            selectedQuickMood = mood
            animateMoodButton = true
        }
        
        // 添加触觉反馈
        HapticManager.lightImpact()
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            animateMoodButton = false
        }
        
        // 保存到数据库
        let today = Date().startOfDay
        if let existingLog = dailyLogs.first(where: { $0.date.isSameDay(as: today) }) {
            existingLog.moodScore = mood.rawValue
        } else {
            let newLog = DailyLog(
                date: today,
                moodScore: mood.rawValue
            )
            modelContext.insert(newLog)
        }
        
        // 显示成功提示
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            showMoodSaved = true
            selectedQuickMood = nil
        }
    }
}

// MARK: - 预览
#Preview {
    WellnessHubView()
        .modelContainer(for: [DailyLog.self, UserProfile.self, ContextMemory.self])
}
