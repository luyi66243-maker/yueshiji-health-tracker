import SwiftUI
import SwiftData

/// 日历主视图
/// 展示月经周期日历和每日记录
struct CalendarMainView: View {
    
    /// 环境中的 ModelContext
    @Environment(\.modelContext) private var modelContext
    
    /// 查询用户档案
    @Query private var userProfiles: [UserProfile]
    
    /// 查询周期记录
    @Query(sort: \CycleRecord.startDate, order: .reverse)
    private var cycleRecords: [CycleRecord]
    
    /// 查询每日记录
    @Query(sort: \DailyLog.date, order: .reverse)
    private var dailyLogs: [DailyLog]
    
    /// 视图模型
    @State private var viewModel = CycleViewModel()
    
    /// 当前显示的月份
    @State private var currentMonth: Date = Date()
    
    /// 选中的日期
    @State private var selectedDate: Date = Date()
    
    /// 是否显示日期详情 Sheet
    @State private var showDayDetail: Bool = false
    
    /// 是否显示经期记录 Sheet
    @State private var showPeriodRecord: Bool = false
    
    /// 是否显示统计视图
    @State private var showStats: Bool = false
    
    /// 用户档案
    private var userProfile: UserProfile? {
        userProfiles.first
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 0) {
                    // 月份选择器
                    monthSelector
                    
                    // 星期标题
                    weekdayHeader
                    
                    // 日历网格
                    calendarGrid
                    
                    // 当前阶段信息卡片
                    currentPhaseCard
                        .padding(.top, AppConstants.Spacing.md)
                    
                    // 快捷操作按钮
                    quickActions
                        .padding(.top, AppConstants.Spacing.md)
                }
                .padding(.horizontal, AppConstants.Spacing.md)
            }
            .background(Color.creamBackground)
            .navigationTitle("日历")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button {
                        showStats = true
                    } label: {
                        Image(systemName: "chart.bar.fill")
                            .foregroundColor(.primaryPink)
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        withAnimation {
                            currentMonth = Date()
                            selectedDate = Date()
                        }
                    } label: {
                        Text("今天")
                            .font(.system(size: AppConstants.FontSize.caption, weight: .medium))
                            .foregroundColor(.primaryPink)
                    }
                }
            }
            .sheet(isPresented: $showDayDetail) {
                DayDetailView(
                    date: selectedDate,
                    viewModel: viewModel,
                    userProfile: userProfile
                )
                .presentationDetents([.medium, .large])
            }
            .sheet(isPresented: $showPeriodRecord) {
                PeriodRecordView(viewModel: viewModel)
            }
            .sheet(isPresented: $showStats) {
                CycleStatsView(viewModel: viewModel)
            }
            .onAppear {
                viewModel.setModelContext(modelContext)
                viewModel.loadData()
            }
        }
    }
    
    // MARK: - 月份选择器
    
    private var monthSelector: some View {
        HStack {
            Button {
                withAnimation(.easeInOut(duration: 0.3)) {
                    currentMonth = currentMonth.addMonths(-1)
                }
            } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 18, weight: .medium))
                    .foregroundColor(.primaryPink)
                    .frame(width: 44, height: 44)
            }
            
            Spacer()
            
            Text(currentMonth.monthString)
                .font(.system(size: AppConstants.FontSize.title3, weight: .semibold))
                .foregroundColor(.textPrimary)
            
            Spacer()
            
            Button {
                withAnimation(.easeInOut(duration: 0.3)) {
                    currentMonth = currentMonth.addMonths(1)
                }
            } label: {
                Image(systemName: "chevron.right")
                    .font(.system(size: 18, weight: .medium))
                    .foregroundColor(.primaryPink)
                    .frame(width: 44, height: 44)
            }
        }
        .padding(.vertical, AppConstants.Spacing.sm)
    }
    
    // MARK: - 星期标题
    
    private var weekdayHeader: some View {
        let weekdays = ["一", "二", "三", "四", "五", "六", "日"]
        return HStack(spacing: 0) {
            ForEach(weekdays, id: \.self) { day in
                Text(day)
                    .font(.system(size: AppConstants.FontSize.caption, weight: .medium))
                    .foregroundColor(day == "六" || day == "日" ? .coralAccent : .textSecondary)
                    .frame(maxWidth: .infinity)
            }
        }
        .padding(.vertical, AppConstants.Spacing.sm)
    }
    
    // MARK: - 日历网格
    
    private var calendarGrid: some View {
        let days = generateCalendarDays()
        let columns = Array(repeating: GridItem(.flexible(), spacing: 4), count: 7)
        
        return LazyVGrid(columns: columns, spacing: 4) {
            ForEach(Array(days.enumerated()), id: \.offset) { index, date in
                if let date = date {
                    CalendarDayCellView(
                        date: date,
                        isSelected: date.isSameDay(as: selectedDate),
                        dayData: getDayData(for: date)
                    )
                    .onTapGesture {
                        selectedDate = date
                        showDayDetail = true
                    }
                } else {
                    Color.clear
                        .frame(height: 48)
                }
            }
        }
    }
    
    // MARK: - 当前阶段信息卡片
    
    private var currentPhaseCard: some View {
        VStack(spacing: AppConstants.Spacing.md) {
            if let profile = userProfile, profile.lastPeriodDate != nil {
                let phase = viewModel.currentPhase
                
                HStack(spacing: AppConstants.Spacing.md) {
                    // 阶段图标
                    ZStack {
                        Circle()
                            .fill(phase.color.opacity(0.2))
                            .frame(width: 56, height: 56)
                        
                        Image(systemName: phase.icon)
                            .font(.system(size: 24))
                            .foregroundColor(phase.color)
                    }
                    
                    VStack(alignment: .leading, spacing: AppConstants.Spacing.xs) {
                        HStack {
                            Text(phase.rawValue)
                                .font(.system(size: AppConstants.FontSize.body, weight: .semibold))
                                .foregroundColor(.textPrimary)
                            
                            Text("第\(viewModel.cycleDay)天")
                                .font(.system(size: AppConstants.FontSize.caption))
                                .foregroundColor(.textSecondary)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 2)
                                .background(Color.lightGrayBackground)
                                .cornerRadius(10)
                        }
                        
                        Text(phase.description)
                            .font(.system(size: AppConstants.FontSize.caption))
                            .foregroundColor(.textSecondary)
                    }
                    
                    Spacer()
                }
                
                // 倒计时信息
                HStack(spacing: AppConstants.Spacing.lg) {
                    countdownItem(
                        title: "距下次经期",
                        days: viewModel.daysUntilNextPeriod,
                        color: .periodRed
                    )
                    
                    Divider()
                        .frame(height: 40)
                    
                    if let periodDay = viewModel.periodDay {
                        countdownItem(
                            title: "经期进行中",
                            days: periodDay,
                            color: .periodRed,
                            suffix: "天"
                        )
                    } else if let ovulationDate = viewModel.ovulationDate {
                        // 计算今天到排卵日的天数（正数表示排卵日在未来）
                        let daysToOvulation = Date().startOfDay.daysBetween(ovulationDate.startOfDay)
                        if daysToOvulation >= 0 && daysToOvulation <= 7 {
                            countdownItem(
                                title: "距排卵日",
                                days: daysToOvulation,
                                color: .ovulationPurple
                            )
                        } else {
                            countdownItem(
                                title: "周期长度",
                                days: profile.cycleLength,
                                color: .lavender,
                                suffix: "天"
                            )
                        }
                    } else {
                        countdownItem(
                            title: "周期长度",
                            days: profile.cycleLength,
                            color: .lavender,
                            suffix: "天"
                        )
                    }
                }
            } else {
                // 没有数据时的提示
                VStack(spacing: AppConstants.Spacing.sm) {
                    Image(systemName: "calendar.badge.plus")
                        .font(.system(size: 40))
                        .foregroundColor(.primaryPink.opacity(0.5))
                    
                    Text("还没有周期记录")
                        .font(.system(size: AppConstants.FontSize.body))
                        .foregroundColor(.textSecondary)
                    
                    Text("点击下方按钮记录经期")
                        .font(.system(size: AppConstants.FontSize.caption))
                        .foregroundColor(.textPlaceholder)
                }
                .padding(.vertical, AppConstants.Spacing.lg)
            }
        }
        .padding(AppConstants.Spacing.md)
        .background(Color.cardBackground)
        .cornerRadius(AppConstants.CornerRadius.large)
        .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 2)
    }
    
    private func countdownItem(title: String, days: Int, color: Color, suffix: String = "天") -> some View {
        VStack(spacing: 4) {
            Text(title)
                .font(.system(size: AppConstants.FontSize.caption))
                .foregroundColor(.textSecondary)
            
            HStack(alignment: .lastTextBaseline, spacing: 2) {
                Text("\(days)")
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundColor(color)
                
                Text(suffix)
                    .font(.system(size: AppConstants.FontSize.caption))
                    .foregroundColor(.textSecondary)
            }
        }
        .frame(maxWidth: .infinity)
    }
    
    // MARK: - 快捷操作按钮
    
    private var quickActions: some View {
        HStack(spacing: AppConstants.Spacing.md) {
            // 记录经期按钮
            Button {
                showPeriodRecord = true
            } label: {
                HStack {
                    Image(systemName: "drop.fill")
                    Text("记录经期")
                }
                .font(.system(size: AppConstants.FontSize.body, weight: .medium))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 48)
                .background(
                    LinearGradient(
                        colors: [.periodRed, .coralAccent],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .cornerRadius(AppConstants.CornerRadius.large)
            }
            
            // 今日记录按钮
            Button {
                selectedDate = Date()
                showDayDetail = true
            } label: {
                HStack {
                    Image(systemName: "square.and.pencil")
                    Text("今日记录")
                }
                .font(.system(size: AppConstants.FontSize.body, weight: .medium))
                .foregroundColor(.primaryPink)
                .frame(maxWidth: .infinity)
                .frame(height: 48)
                .background(Color.primaryPink.opacity(0.1))
                .cornerRadius(AppConstants.CornerRadius.large)
            }
        }
        .padding(.bottom, AppConstants.Spacing.md)
    }
    
    // MARK: - 辅助方法
    
    /// 生成日历天数数组（周一开始）
    private func generateCalendarDays() -> [Date?] {
        let calendar = Calendar.current
        let firstDayOfMonth = currentMonth.startOfMonth
        let daysInMonth = currentMonth.daysInMonth
        
        // 获取该月第一天是星期几（1=周日，2=周一，...，7=周六）
        var firstWeekday = calendar.component(.weekday, from: firstDayOfMonth)
        
        // 转换为周一开始（周一=1，周二=2，...，周日=7）
        firstWeekday = firstWeekday == 1 ? 7 : firstWeekday - 1
        
        var days: [Date?] = []
        
        // 添加空白天数（上个月）
        for _ in 1..<firstWeekday {
            days.append(nil)
        }
        
        // 添加当月天数
        for day in 0..<daysInMonth {
            if let date = calendar.date(byAdding: .day, value: day, to: firstDayOfMonth) {
                days.append(date)
            }
        }
        
        return days
    }
    
    /// 获取日期的日历数据
    private func getDayData(for date: Date) -> CalendarDayData {
        guard let profile = userProfile, let lastPeriod = profile.lastPeriodDate else {
            return CalendarDayData(
                date: date,
                phase: nil,
                isPredicted: false,
                isToday: date.isToday,
                hasLog: dailyLogs.contains { $0.date.isSameDay(as: date) },
                periodDay: nil,
                isActualPeriod: false
            )
        }
        
        let phase = CycleCalculator.currentPhase(
            for: date,
            lastPeriodDate: lastPeriod,
            cycleLength: profile.cycleLength,
            periodLength: profile.periodLength
        )
        
        let periodDay = CycleCalculator.periodDay(
            for: date,
            lastPeriodDate: lastPeriod,
            cycleLength: profile.cycleLength,
            periodLength: profile.periodLength
        )
        
        let isActualPeriod = CycleCalculator.isActualPeriodDay(date, records: cycleRecords)
        
        let isPredicted = CycleCalculator.isPredictedPeriodDay(
            date,
            lastPeriodDate: lastPeriod,
            cycleLength: profile.cycleLength,
            periodLength: profile.periodLength,
            records: cycleRecords
        )
        
        let hasLog = dailyLogs.contains { $0.date.isSameDay(as: date) }
        
        return CalendarDayData(
            date: date,
            phase: phase,
            isPredicted: isPredicted,
            isToday: date.isToday,
            hasLog: hasLog,
            periodDay: periodDay,
            isActualPeriod: isActualPeriod
        )
    }
}

// MARK: - 日历日期单元格视图

struct CalendarDayCellView: View {
    let date: Date
    let isSelected: Bool
    let dayData: CalendarDayData
    
    var body: some View {
        ZStack {
            // 背景色（根据周期阶段）
            if let phase = dayData.phase {
                RoundedRectangle(cornerRadius: 8)
                    .fill(phase.color.opacity(0.15))
            }
            
            // 选中/今天边框
            if isSelected {
                RoundedRectangle(cornerRadius: 8)
                    .stroke(Color.primaryPink, lineWidth: 2)
            } else if dayData.isToday {
                RoundedRectangle(cornerRadius: 8)
                    .stroke(Color.primaryPink.opacity(0.5), lineWidth: 1.5)
            }
            
            VStack(spacing: 2) {
                // 日期数字
                Text("\(date.day)")
                    .font(.system(
                        size: AppConstants.FontSize.body,
                        weight: dayData.isToday ? .bold : .regular
                    ))
                    .foregroundColor(dayData.isToday ? .primaryPink : .textPrimary)
                
                // 标记点
                HStack(spacing: 2) {
                    // 经期标记
                    if dayData.isActualPeriod {
                        // 实际记录的经期
                        Circle()
                            .fill(Color.periodRed)
                            .frame(width: 6, height: 6)
                    } else if dayData.isPredicted {
                        // 预测的经期（虚线圆）
                        Circle()
                            .strokeBorder(Color.periodRed, style: StrokeStyle(lineWidth: 1, dash: [2, 2]))
                            .frame(width: 6, height: 6)
                    }
                    
                    // 有记录标记
                    if dayData.hasLog {
                        Circle()
                            .fill(Color.lavender)
                            .frame(width: 4, height: 4)
                    }
                }
                .frame(height: 8)
            }
        }
        .frame(height: 48)
    }
}

#Preview {
    CalendarMainView()
        .modelContainer(for: [
            UserProfile.self,
            CycleRecord.self,
            DailyLog.self,
            HealthMetric.self
        ], inMemory: true)
}
