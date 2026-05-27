import SwiftUI
import SwiftData

/// 首页仪表盘视图
/// 显示周期状态、今日提示、饮食推荐、快捷操作等
struct HomeView: View {
    
    // MARK: - 环境与数据查询
    
    @Environment(\.modelContext) private var modelContext
    
    @Query private var userProfiles: [UserProfile]
    
    @Query(sort: \CycleRecord.startDate, order: .reverse)
    private var cycleRecords: [CycleRecord]
    
    // MARK: - 状态
    
    @State private var showMoodSheet = false
    @State private var selectedMood: Int = 3
    @State private var appearAnimation = false
    @State private var showCheckInSheet = false
    @State private var showWeeklySummary = false
    
    @Query(sort: \DailyActivity.date, order: .reverse)
    private var dailyActivities: [DailyActivity]
    
    // MARK: - 计算属性
    
    /// 今天是否是休息日
    private var isRestDay: Bool {
        guard let profile = currentProfile else { return false }
        let calendar = Calendar.current
        let weekday = calendar.component(.weekday, from: Date())
        // iOS weekday: 1=周日, 2=周一, ..., 7=周六
        // 用户设置: 1=周一, ..., 7=周日
        let adjustedWeekday = weekday == 1 ? 7 : weekday - 1
        return profile.restDays.contains(adjustedWeekday)
    }
    
    /// 获取今日生活建议
    private var todayLifestyleAdvice: LifestyleAdvice {
        LifestyleRecommendEngine.getDailyLifestyleAdvice(
            activities: Array(dailyActivities),
            profile: currentProfile ?? UserProfile(),
            cyclePhase: currentPhase,
            periodDay: currentPeriodDay
        )
    }
    
    private var currentProfile: UserProfile? {
        userProfiles.first
    }
    
    /// 用户昵称
    private var nickname: String {
        currentProfile?.nickname ?? "小仙女"
    }
    
    /// 时间段问候语
    private var greetingText: String {
        let hour = Calendar.current.component(.hour, from: Date())
        if hour >= 5 && hour < 12 {
            return "早上好"
        } else if hour >= 12 && hour < 18 {
            return "下午好"
        } else {
            return "晚上好"
        }
    }
    
    /// 当前周期阶段
    private var currentPhase: CyclePhase {
        guard let profile = currentProfile,
              let lastPeriod = profile.lastPeriodDate else {
            return .follicular
        }
        return CycleCalculator.currentPhase(
            for: Date(),
            lastPeriodDate: lastPeriod,
            cycleLength: profile.cycleLength,
            periodLength: profile.periodLength
        )
    }
    
    /// 当前周期第几天
    private var currentDayInCycle: Int {
        guard let profile = currentProfile,
              let lastPeriod = profile.lastPeriodDate else {
            return 1
        }
        return CycleCalculator.dayInCycle(
            for: Date(),
            lastPeriodDate: lastPeriod,
            cycleLength: profile.cycleLength
        )
    }
    
    /// 周期总长度
    private var cycleLength: Int {
        currentProfile?.cycleLength ?? AppConstants.Cycle.defaultCycleLength
    }
    
    /// 经期长度
    private var periodLength: Int {
        currentProfile?.periodLength ?? AppConstants.Cycle.defaultPeriodLength
    }
    
    /// 距离下次经期天数
    private var daysUntilNextPeriod: Int {
        guard let profile = currentProfile,
              let lastPeriod = profile.lastPeriodDate else {
            return 0
        }
        return CycleCalculator.daysUntilNextPeriod(
            from: Date(),
            lastPeriodDate: lastPeriod,
            cycleLength: profile.cycleLength
        )
    }
    
    /// 当前是经期第几天
    private var currentPeriodDay: Int? {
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
    
    /// 周期进度 (0-1)
    private var cycleProgress: CGFloat {
        CGFloat(currentDayInCycle) / CGFloat(cycleLength)
    }
    
    /// 是否正在经期中
    private var isInPeriod: Bool {
        // 检查是否有未结束的经期记录
        if let latestRecord = cycleRecords.first, latestRecord.isOngoing {
            return true
        }
        return currentPhase == .menstrual
    }
    
    // MARK: - Body
    
    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: AppConstants.Spacing.lg) {
                    // 顶部问候区域
                    greetingSection
                        .opacity(appearAnimation ? 1 : 0)
                        .offset(y: appearAnimation ? 0 : 20)
                    
                    // 每日励志卡片
                    MotivationalCardView(isInPeriod: isInPeriod)
                        .opacity(appearAnimation ? 1 : 0)
                        .offset(y: appearAnimation ? 0 : 25)
                    
                    // 周期状态卡片
                    cycleStatusCard
                        .opacity(appearAnimation ? 1 : 0)
                        .offset(y: appearAnimation ? 0 : 30)
                    
                    // 今日打卡卡片
                    dailyCheckInCard
                        .opacity(appearAnimation ? 1 : 0)
                        .offset(y: appearAnimation ? 0 : 30)
                    
                    // 今日生活建议卡片
                    lifestyleAdviceCard
                        .opacity(appearAnimation ? 1 : 0)
                        .offset(y: appearAnimation ? 0 : 30)
                    
                    // 周报入口（仅休息日显示）
                    if isRestDay {
                        weeklySummaryEntryCard
                            .opacity(appearAnimation ? 1 : 0)
                            .offset(y: appearAnimation ? 0 : 30)
                    }
                    
                    // 今日提示卡片
                    todayTipCard
                        .opacity(appearAnimation ? 1 : 0)
                        .offset(y: appearAnimation ? 0 : 30)
                    
                    // 今日饮食推荐
                    foodRecommendSection
                        .opacity(appearAnimation ? 1 : 0)
                        .offset(y: appearAnimation ? 0 : 30)
                    
                    // 快捷操作区域
                    quickActionsSection
                        .opacity(appearAnimation ? 1 : 0)
                        .offset(y: appearAnimation ? 0 : 30)
                    
                    // 健康小贴士
                    healthTipBubble
                        .opacity(appearAnimation ? 1 : 0)
                        .offset(y: appearAnimation ? 0 : 30)
                }
                .padding(.horizontal, AppConstants.Spacing.md)
                .padding(.top, AppConstants.Spacing.sm)
                .padding(.bottom, AppConstants.Spacing.xl)
            }
            .background(
                LinearGradient(
                    colors: [Color.creamBackground, Color.primaryPink.opacity(0.1)],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()
            )
            .navigationTitle("")
            .navigationBarHidden(true)
            .onAppear {
                withAnimation(.easeOut(duration: 0.6)) {
                    appearAnimation = true
                }
            }
        }
        .sheet(isPresented: $showMoodSheet) {
            MoodSelectionSheet(selectedMood: $selectedMood) { mood in
                saveMood(mood)
            }
            .presentationDetents([.height(280)])
        }
        .sheet(isPresented: $showCheckInSheet) {
            DailyCheckInView()
        }
        .sheet(isPresented: $showWeeklySummary) {
            WeeklySummaryView()
        }
    }
    
    // MARK: - 顶部问候区域
    
    private var greetingSection: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("\(greetingText)，\(nickname)")
                    .font(.system(size: AppConstants.FontSize.title1, weight: .bold))
                    .foregroundColor(.textPrimary)

                Text(Date().fullDateString + " " + Date().weekdayString)
                    .font(.system(size: AppConstants.FontSize.small))
                    .foregroundColor(.textSecondary)
            }
            Spacer()
            
            // 可爱的装饰图标
            Image(systemName: "sparkles")
                .font(.system(size: AppConstants.IconSize.xxl))
                .accessibilityHidden(true)
                .foregroundStyle(
                    LinearGradient(
                        colors: [.primaryPink, .lavender],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        }
        .padding(.vertical, AppConstants.Spacing.sm)
    }
    
    // MARK: - 周期状态卡片
    
    private var cycleStatusCard: some View {
        VStack(spacing: AppConstants.Spacing.lg) {
            // 圆形进度条区域
            ZStack {
                // 背景圆环
                Circle()
                    .stroke(Color.divider, lineWidth: 12)
                    .frame(width: 160, height: 160)
                
                // 进度圆环
                Circle()
                    .trim(from: 0, to: cycleProgress)
                    .stroke(
                        currentPhase.color,
                        style: StrokeStyle(lineWidth: 12, lineCap: .round)
                    )
                    .frame(width: 160, height: 160)
                    .rotationEffect(.degrees(-90))
                    .animation(.easeInOut(duration: 0.5), value: cycleProgress)
                
                // 中心内容
                VStack(spacing: 6) {
                    Image(systemName: currentPhase.icon)
                        .font(.system(size: AppConstants.IconSize.hero))
                        .foregroundColor(currentPhase.color)
                    
                    Text(currentPhase.rawValue)
                        .font(.system(size: AppConstants.FontSize.headline, weight: .bold))
                        .foregroundColor(.textPrimary)
                }
            }
            
            // 周期信息
            VStack(spacing: 8) {
                Text("周期第 \(currentDayInCycle) 天")
                    .font(.system(size: AppConstants.FontSize.body, weight: .medium))
                    .foregroundColor(.textPrimary)
                
                if let periodDay = currentPeriodDay {
                    HStack(spacing: 4) {
                        Image(systemName: "drop.fill")
                            .font(.system(size: AppConstants.FontSize.caption))
                            .foregroundColor(.periodRed)
                        Text("经期第 \(periodDay) 天")
                            .font(.system(size: AppConstants.FontSize.small))
                            .foregroundColor(.periodRed)
                    }
                } else {
                    HStack(spacing: 4) {
                        Image(systemName: "calendar")
                            .font(.system(size: AppConstants.FontSize.caption))
                            .foregroundColor(.textSecondary)
                        Text("距下次经期还有 \(daysUntilNextPeriod) 天")
                            .font(.system(size: AppConstants.FontSize.small))
                            .foregroundColor(.textSecondary)
                    }
                }
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, AppConstants.Spacing.lg)
        .padding(.horizontal, AppConstants.Spacing.md)
        .background(Color.cardBackground)
        .cornerRadius(AppConstants.CornerRadius.extraLarge)
        .shadow(AppConstants.Shadow.card)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("周期状态：\(currentPhase.rawValue)，周期第\(currentDayInCycle)天")
        .accessibilityHint("显示当前月经周期阶段和进度")
    }
    
    // MARK: - 今日打卡卡片
    
    private var dailyCheckInCard: some View {
        let todayActivity = dailyActivities.first { $0.date.isToday }
        let hasCheckedIn = todayActivity != nil
        
        return Button {
            showCheckInSheet = true
        } label: {
            HStack(spacing: AppConstants.Spacing.md) {
                // 左侧图标
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [.primaryPink.opacity(0.2), .lavender.opacity(0.2)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 48, height: 48)
                    
                    Image(systemName: hasCheckedIn ? "checkmark.circle.fill" : "pencil.and.list.clipboard")
                        .font(.system(size: AppConstants.FontSize.title))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.primaryPink, .lavender],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                }
                
                // 中间内容
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 6) {
                        Text("今日打卡")
                            .font(.system(size: AppConstants.FontSize.body, weight: .semibold))
                            .foregroundColor(.textPrimary)
                        
                        if hasCheckedIn {
                            Text("已完成 ✓")
                                .font(.system(size: AppConstants.FontSize.caption, weight: .medium))
                                .foregroundColor(.white)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 2)
                                .background(Color.follicularGreen)
                                .cornerRadius(10)
                        }
                    }
                    
                    if hasCheckedIn, let activity = todayActivity {
                        // 显示已打卡的活动标签
                        Text(activity.activities.prefix(3).joined(separator: " · "))
                            .font(.system(size: AppConstants.FontSize.caption))
                            .foregroundColor(.textSecondary)
                            .lineLimit(1)
                    } else {
                        Text("还没打卡哦~ 点击记录今天的生活")
                            .font(.system(size: AppConstants.FontSize.caption))
                            .foregroundColor(.textSecondary)
                    }
                }
                
                Spacer()
                
                // 右侧箭头
                Image(systemName: "chevron.right")
                    .font(.system(size: AppConstants.FontSize.small, weight: .medium))
                    .foregroundColor(.textPlaceholder)
            }
            .padding(AppConstants.Spacing.md)
            .background(Color.cardBackground)
            .cornerRadius(AppConstants.CornerRadius.large)
            .shadow(AppConstants.Shadow.light)
        }
        .buttonStyle(PlainButtonStyle())
        .accessibilityLabel(hasCheckedIn ? "今日打卡，已完成" : "今日打卡，未完成")
        .accessibilityHint("点击打开每日打卡页面")
    }
    
    // MARK: - 今日生活建议卡片
    
    private var lifestyleAdviceCard: some View {
        let advice = todayLifestyleAdvice
        
        return HStack(spacing: AppConstants.Spacing.md) {
            // 左侧图标
            ZStack {
                Circle()
                    .fill(advice.category.color.opacity(0.15))
                    .frame(width: 48, height: 48)
                
                Image(systemName: advice.icon)
                    .font(.system(size: AppConstants.FontSize.title3))
                    .foregroundColor(advice.category.color)
            }
            
            // 中间内容
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Text(advice.title)
                        .font(.system(size: AppConstants.FontSize.body, weight: .semibold))
                        .foregroundColor(.textPrimary)
                    
                    Text(advice.category.rawValue)
                        .font(.system(size: AppConstants.FontSize.tiny, weight: .medium))
                        .foregroundColor(advice.category.color)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(advice.category.color.opacity(0.15))
                        .cornerRadius(8)
                }
                
                Text(advice.advice)
                    .font(.system(size: AppConstants.FontSize.footnote))
                    .foregroundColor(.textSecondary)
                    .lineLimit(2)
                    .lineSpacing(2)
            }
            
            Spacer()
        }
        .padding(AppConstants.Spacing.md)
        .background(Color.cardBackground)
        .cornerRadius(AppConstants.CornerRadius.large)
        .shadow(AppConstants.Shadow.light)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("生活建议：\(advice.title)，\(advice.advice)")
    }
    
    // MARK: - 周报入口卡片
    
    private var weeklySummaryEntryCard: some View {
        Button {
            showWeeklySummary = true
        } label: {
            HStack(spacing: AppConstants.Spacing.md) {
                // 左侧图标
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [.primaryPink.opacity(0.2), .lavender.opacity(0.2)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 48, height: 48)
                    
                    Image(systemName: "doc.text.fill")
                        .font(.system(size: AppConstants.FontSize.title3))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.primaryPink, .lavender],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                }
                
                // 中间内容
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 6) {
                        Text("本周小结")
                            .font(.system(size: AppConstants.FontSize.body, weight: .semibold))
                            .foregroundColor(.textPrimary)
                        
                        Text("已生成 ✨")
                            .font(.system(size: AppConstants.FontSize.micro, weight: .medium))
                            .foregroundColor(.white)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 2)
                            .background(
                                LinearGradient(
                                    colors: [.primaryPink, .lavender],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .cornerRadius(10)
                    }
                    
                    Text("休息日到啦~ 来看看这周的你做了什么吧")
                        .font(.system(size: AppConstants.FontSize.caption))
                        .foregroundColor(.textSecondary)
                }
                
                Spacer()
                
                // 右侧箭头
                Image(systemName: "chevron.right")
                    .font(.system(size: AppConstants.FontSize.small, weight: .medium))
                    .foregroundColor(.textPlaceholder)
            }
            .padding(AppConstants.Spacing.md)
            .background(
                LinearGradient(
                    colors: [Color.cardBackground, Color.primaryPink.opacity(0.05)],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .cornerRadius(AppConstants.CornerRadius.large)
           .shadow(AppConstants.Shadow.light)
       }
       .buttonStyle(PlainButtonStyle())
        .accessibilityLabel("本周小结")
        .accessibilityHint("点击查看本周健康报告")
    }
    
    // MARK: - 今日提示卡片
    
    private var todayTipCard: some View {
        let tip = getTodayTip()
        
        return HStack(spacing: AppConstants.Spacing.md) {
            // 左侧彩色竖条
            RoundedRectangle(cornerRadius: 4)
                .fill(currentPhase.color)
                .frame(width: 4)
            
            // 提示内容
            HStack(spacing: AppConstants.Spacing.sm) {
                Text(tip.icon)
                    .font(.system(size: AppConstants.IconSize.xxl))
                
                Text(tip.message)
                    .font(.system(size: AppConstants.FontSize.small))
                    .foregroundColor(.textPrimary)
                    .lineSpacing(AppConstants.LineSpacing.normal)
                    .fixedSize(horizontal: false, vertical: true)
            }
            
            Spacer()
        }
        .padding(AppConstants.Spacing.md)
        .background(currentPhase.color.opacity(0.1))
        .cornerRadius(AppConstants.CornerRadius.large)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("今日提示：\(tip.message)")
    }
    
    // MARK: - 今日饮食推荐
    
    private var foodRecommendSection: some View {
        VStack(alignment: .leading, spacing: AppConstants.Spacing.sm) {
            HStack {
                Image(systemName: "leaf.fill")
                    .foregroundColor(.follicularGreen)
                    .accessibilityHidden(true)
                Text("今日饮食推荐")
                    .font(.system(size: AppConstants.FontSize.body, weight: .semibold))
                    .foregroundColor(.textPrimary)
                
                Spacer()
                
                Button {
                    // 跳转到推荐Tab（暂时不实现）
                } label: {
                    HStack(spacing: 2) {
                        Text("查看更多")
                            .font(.system(size: AppConstants.FontSize.caption))
                        Image(systemName: "chevron.right")
                            .font(.system(size: AppConstants.FontSize.tiny))
                    }
                   .foregroundColor(.primaryPink)
               }
                .accessibilityLabel("查看更多饮食推荐")
            }
            
            HStack(spacing: AppConstants.Spacing.sm) {
                ForEach(getFoodRecommendations(), id: \.name) { food in
                    FoodItemView(food: food)
                }
            }
        }
        .padding(AppConstants.Spacing.md)
        .background(Color.cardBackground)
        .cornerRadius(AppConstants.CornerRadius.large)
        .shadow(AppConstants.Shadow.light)
    }
    
    // MARK: - 快捷操作区域
    
    private var quickActionsSection: some View {
        HStack(spacing: AppConstants.Spacing.md) {
            // 经期按钮
            Button {
                if isInPeriod {
                    endPeriod()
                } else {
                    startPeriod()
                }
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: isInPeriod ? "checkmark.circle.fill" : "drop.fill")
                        .font(.system(size: AppConstants.FontSize.title3))
                    Text(isInPeriod ? "经期结束" : "经期来了")
                        .font(.system(size: AppConstants.FontSize.body, weight: .semibold))
                }
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .frame(height: AppConstants.ButtonHeight.large)
                .background(
                    LinearGradient(
                        colors: [.primaryPink, .lavender],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
               .cornerRadius(AppConstants.CornerRadius.large)
           }
            .accessibilityLabel(isInPeriod ? "经期结束" : "经期来了")
            .accessibilityHint(isInPeriod ? "点击标记经期结束" : "点击标记经期开始")
            
            // 记录心情按钮
            Button {
                showMoodSheet = true
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "face.smiling.fill")
                        .font(.system(size: AppConstants.FontSize.title3))
                    Text("记录心情")
                        .font(.system(size: AppConstants.FontSize.body, weight: .semibold))
                }
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .frame(height: AppConstants.ButtonHeight.large)
                .background(
                    LinearGradient(
                        colors: [.lavender, .ovulationPurple],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
               .cornerRadius(AppConstants.CornerRadius.large)
           }
            .accessibilityLabel("记录心情")
            .accessibilityHint("点击打开心情选择页面")
        }
    }
    
    // MARK: - 健康小贴士
    
    private var healthTipBubble: some View {
        let tip = getRandomHealthTip()
        
        return HStack(alignment: .top, spacing: AppConstants.Spacing.sm) {
            // 小头像/图标
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [.primaryPink, .lavender],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 40, height: 40)
                
                Image(systemName: "heart.fill")
                    .font(.system(size: AppConstants.FontSize.headline))
                    .foregroundColor(.white)
            }
            
            // 对话气泡
            VStack(alignment: .leading, spacing: 4) {
                Text("每日小贴士")
                    .font(.system(size: AppConstants.FontSize.caption, weight: .medium))
                    .foregroundColor(.primaryPink)
                
                Text(tip)
                    .font(.system(size: AppConstants.FontSize.small))
                    .foregroundColor(.textPrimary)
                    .lineSpacing(AppConstants.LineSpacing.tight)
            }
            .padding(AppConstants.Spacing.md)
            .background(Color.cardBackground)
            .cornerRadius(AppConstants.CornerRadius.large)
            .overlay(
                // 小三角装饰
                Triangle()
                    .fill(Color.cardBackground)
                    .frame(width: 12, height: 10)
                    .rotationEffect(.degrees(-90))
                    .offset(x: -6, y: 0),
                alignment: .leading
            )
            
            Spacer()
        }
        .padding(.horizontal, AppConstants.Spacing.xs)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("每日小贴士：\(tip)")
    }
    
    // MARK: - 辅助方法
    
    /// 获取今日提示
    private func getTodayTip() -> (icon: String, message: String) {
        let dayInCycle = currentDayInCycle
        
        // 经期前2天
        if daysUntilNextPeriod == 2 {
            return ("🎒", "还有2天就要来月经啦~ 记得在包里备好卫生巾和暖宫贴哦！")
        }
        
        // 经期前1天
        if daysUntilNextPeriod == 1 {
            return ("🍰", "明天就是经期了！今天给自己吃点甜点犒劳一下吧~")
        }
        
        // 如果在经期中
        if let periodDay = currentPeriodDay {
            switch periodDay {
            case 1:
                return ("🌡️", "今天是经期第一天，注意保暖，避免冷饮哦！喝点红糖姜茶吧~")
            case 2:
                return ("💧", "今天经量可能较大，建议使用420mm卫生巾。多吃补铁食物~")
            case 3, 4:
                return ("🔄", "记得勤换卫生巾，每4-6小时更换一次是最好的~")
            default:
                return ("✨", "经量减少了，可以换用280mm的小号卫生巾啦~")
            }
        }
        
        // 经期刚结束（卵泡期前3天）
        if currentPhase == .follicular && dayInCycle <= periodLength + 3 {
            return ("🌱", "经期结束啦！接下来是身体恢复的好时机，注意补充营养~")
        }
        
        // 根据周期阶段返回提示
        switch currentPhase {
        case .menstrual:
            return ("🌡️", "经期期间注意保暖，多休息，避免剧烈运动哦~")
        case .follicular:
            return ("💪", "现在是卵泡期，身体状态在恢复，适合运动和调理~")
        case .ovulation:
            return ("⭐", "排卵期到了，身体状态最佳！适合运动和社交~")
        case .luteal:
            // 黄体期后期（经前一周内）
            if daysUntilNextPeriod <= 7 {
                return ("🍫", "经前期，给自己吃点巧克力或坚果，保持好心情~")
            } else {
                return ("🧘", "黄体期到了，可能会有点情绪波动，试试瑜伽或深呼吸放松~")
            }
        }
    }
    
    /// 获取饮食推荐
    private func getFoodRecommendations() -> [HomeFoodItem] {
        switch currentPhase {
        case .menstrual:
            return [
                HomeFoodItem(name: "红糖姜茶", icon: "cup.and.saucer.fill"),
                HomeFoodItem(name: "黑木耳", icon: "leaf.fill"),
                HomeFoodItem(name: "菠菜", icon: "carrot.fill")
            ]
        case .follicular:
            return [
                HomeFoodItem(name: "鸡蛋", icon: "oval.fill"),
                HomeFoodItem(name: "牛奶", icon: "cup.and.saucer.fill"),
                HomeFoodItem(name: "豆腐", icon: "square.fill")
            ]
        case .ovulation:
            return [
                HomeFoodItem(name: "坚果", icon: "leaf.circle.fill"),
                HomeFoodItem(name: "三文鱼", icon: "fish.fill"),
                HomeFoodItem(name: "牛油果", icon: "oval.portrait.fill")
            ]
        case .luteal:
            return [
                HomeFoodItem(name: "巧克力", icon: "square.grid.2x2.fill"),
                HomeFoodItem(name: "香蕉", icon: "moon.fill"),
                HomeFoodItem(name: "红枣", icon: "circle.fill")
            ]
        }
    }
    
    /// 获取随机健康小贴士
    private func getRandomHealthTip() -> String {
        let tips = [
            "你知道吗？用冷水洗内裤更干净哦~",
            "每天8杯水，皮肤更水润~",
            "睡前少看手机，睡眠质量会更好~",
            "红糖姜茶是经期的好伴侣~",
            "适量运动可以缓解经期不适~",
            "保持心情愉快，身体也会更健康~",
            "经期避免食用冰冷食物哦~",
            "记得按时作息，身体会更有规律~",
            "补充铁质可以预防经期贫血~",
            "穿宽松舒适的衣物，让身体放松~"
        ]
        
        // 根据日期选择，确保每天显示相同的提示
        let dayIndex = Calendar.current.component(.day, from: Date())
        return tips[dayIndex % tips.count]
    }
    
    /// 开始经期
    private func startPeriod() {
        HapticManager.success()
        
        let newRecord = CycleRecord(startDate: Date(), flowLevel: "中")
        modelContext.insert(newRecord)
        
        // 更新用户档案
        if let profile = currentProfile {
            profile.lastPeriodDate = Date()
            profile.updatedAt = Date()
        }
        
        try? modelContext.save()
    }
    
    /// 结束经期
    private func endPeriod() {
        HapticManager.success()
        
        if let latestRecord = cycleRecords.first, latestRecord.isOngoing {
            latestRecord.endDate = Date()
            try? modelContext.save()
        }
    }
    
    /// 保存心情
    private func saveMood(_ mood: Int) {
        HapticManager.lightImpact()
        
        let dailyLog = DailyLog(date: Date(), moodScore: mood)
        modelContext.insert(dailyLog)
        try? modelContext.save()
    }
}

// MARK: - 食物项模型

struct HomeFoodItem {
    let name: String
    let icon: String
}

// MARK: - 食物项视图

struct FoodItemView: View {
    let food: HomeFoodItem
    
    var body: some View {
        VStack(spacing: 8) {
            ZStack {
                Circle()
                    .fill(Color.follicularGreen.opacity(0.15))
                    .frame(width: 50, height: 50)
                
               Image(systemName: food.icon)
                   .font(.system(size: AppConstants.FontSize.title))
                   .foregroundColor(.follicularGreen)
                    .accessibilityHidden(true)
            }
            
            Text(food.name)
                .font(.system(size: AppConstants.FontSize.caption))
                .foregroundColor(.textPrimary)
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("推荐食物：\(food.name)")
    }
}

// MARK: - 心情选择 Sheet

struct MoodSelectionSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var selectedMood: Int
    let onSave: (Int) -> Void
    
    private let moods: [(emoji: String, text: String)] = [
        ("😢", "很差"),
        ("😔", "不好"),
        ("😐", "一般"),
        ("😊", "不错"),
        ("😄", "很好")
    ]
    
    var body: some View {
        VStack(spacing: AppConstants.Spacing.lg) {
            // 标题
            Text("今天心情怎么样？")
                .font(.system(size: AppConstants.FontSize.headline, weight: .semibold))
                .foregroundColor(.textPrimary)
                .padding(.top, AppConstants.Spacing.md)
            
            // 表情选择
            HStack(spacing: AppConstants.Spacing.md) {
                ForEach(1...5, id: \.self) { index in
                    VStack(spacing: 6) {
                        Text(moods[index - 1].emoji)
                            .font(.system(size: AppConstants.FontSize.jumbo))
                            .scaleEffect(selectedMood == index ? 1.2 : 1.0)
                            .animation(.spring(response: 0.3), value: selectedMood)
                            .accessibilityHidden(true)
                        
                        Text(moods[index - 1].text)
                            .font(.system(size: AppConstants.FontSize.micro))
                            .foregroundColor(selectedMood == index ? .primaryPink : .textSecondary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(selectedMood == index ? Color.primaryPink.opacity(0.15) : Color.clear)
                    )
                    .onTapGesture {
                        selectedMood = index
                    }
                    .accessibilityElement(children: .combine)
                    .accessibilityLabel("心情：\(moods[index - 1].text)")
                    .accessibilityAddTraits(selectedMood == index ? .isSelected : [])
                    .accessibilityAddTraits(.isButton)
                }
            }
            .padding(.horizontal, AppConstants.Spacing.sm)
            
            // 确认按钮
            Button {
                onSave(selectedMood)
                dismiss()
            } label: {
                Text("记录心情")
                    .primaryButtonStyle()
            }
            .accessibilityLabel("确认记录心情")
            .accessibilityHint("保存当前选择的心情")
            .padding(.horizontal, AppConstants.Spacing.md)
            
            Spacer()
        }
    }
}

// MARK: - 三角形装饰

struct Triangle: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}

// MARK: - Preview

#Preview {
    HomeView()
        .modelContainer(for: [
            UserProfile.self,
            CycleRecord.self,
            DailyLog.self,
            HealthMetric.self,
            DailyActivity.self,
            WeeklySummary.self
        ], inMemory: true)
}
