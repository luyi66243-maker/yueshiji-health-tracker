import SwiftUI
import SwiftData
import Charts

/// 心情类型枚举
enum MoodType: Int, CaseIterable {
    case happy = 5      // 开心
    case calm = 4       // 平静
    case sad = 2        // 低落
    case irritated = 1  // 烦躁
    case anxious = 3    // 焦虑
    
    var icon: String {
        switch self {
        case .happy: return "face.smiling"
        case .calm: return "face.smiling.inverse"
        case .sad: return "cloud.rain"
        case .irritated: return "flame"
        case .anxious: return "exclamationmark.triangle"
        }
    }
    
    var name: String {
        switch self {
        case .happy: return "开心"
        case .calm: return "平静"
        case .sad: return "低落"
        case .irritated: return "烦躁"
        case .anxious: return "焦虑"
        }
    }
    
    var color: Color {
        switch self {
        case .happy: return .primaryPink
        case .calm: return .follicularGreen
        case .sad: return .lavender
        case .irritated: return .periodRed
        case .anxious: return .lutealOrange
        }
    }
    
    static func from(score: Int) -> MoodType {
        switch score {
        case 5: return .happy
        case 4: return .calm
        case 3: return .anxious
        case 2: return .sad
        default: return .irritated
        }
    }
}

/// 情绪追踪视图
struct MoodTrackingView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \DailyLog.date, order: .reverse) private var dailyLogs: [DailyLog]
    @Query private var userProfiles: [UserProfile]
    
    @State private var selectedMood: MoodType?
    @State private var moodNote: String = ""
    @State private var showSaveSuccess: Bool = false
    @State private var animateMood: Bool = false
    
    private var userProfile: UserProfile? {
        userProfiles.first
    }
    
    // 最近30天的日志
    private var last30DaysLogs: [DailyLog] {
        let thirtyDaysAgo = Calendar.current.date(byAdding: .day, value: -30, to: Date()) ?? Date()
        return dailyLogs.filter { $0.date >= thirtyDaysAgo }
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: AppConstants.Spacing.lg) {
                // 心情记录区域
                moodRecordSection
                
                // 情绪趋势图表
                moodTrendSection
                
                // 心情统计
                moodStatisticsSection
            }
            .padding(AppConstants.Spacing.md)
        }
        .background(Color.creamBackground)
        .navigationTitle("情绪追踪")
        .navigationBarTitleDisplayMode(.inline)
        .alert("记录成功", isPresented: $showSaveSuccess) {
            Button("好的") { }
        } message: {
            Text("今天的心情已记录，继续保持好心态哦~")
        }
    }
    
    // MARK: - 心情记录区域
    private var moodRecordSection: some View {
        VStack(spacing: AppConstants.Spacing.md) {
            HStack {
                Image(systemName: "heart.fill")
                    .foregroundColor(.primaryPink)
                Text("记录今日心情")
                    .font(.system(size: AppConstants.FontSize.title3, weight: .semibold))
                Spacer()
            }
            
            // 表情选择器
            HStack(spacing: AppConstants.Spacing.md) {
                ForEach(MoodType.allCases, id: \.rawValue) { mood in
                    moodButton(mood)
                }
            }
            .padding(.vertical, AppConstants.Spacing.sm)
            
            // 心情日记输入框
            VStack(alignment: .leading, spacing: AppConstants.Spacing.sm) {
                Text("心情小记（可选）")
                    .font(.system(size: AppConstants.FontSize.caption))
                    .foregroundColor(.textSecondary)
                
                TextEditor(text: $moodNote)
                    .frame(height: 80)
                    .padding(AppConstants.Spacing.sm)
                    .background(Color.lightGrayBackground)
                    .cornerRadius(AppConstants.CornerRadius.medium)
                    .overlay(
                        RoundedRectangle(cornerRadius: AppConstants.CornerRadius.medium)
                            .stroke(Color.divider, lineWidth: 1)
                    )
            }
            
            // 保存按钮
            Button(action: saveMoodRecord) {
                HStack {
                    Image(systemName: "checkmark.circle.fill")
                    Text("保存记录")
                }
                .primaryButtonStyle()
            }
            .disabled(selectedMood == nil)
            .opacity(selectedMood == nil ? 0.5 : 1)
        }
        .cardStyle()
    }
    
    // 心情按钮
    private func moodButton(_ mood: MoodType) -> some View {
        Button(action: {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.6)) {
                selectedMood = mood
                animateMood = true
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                animateMood = false
            }
        }) {
            VStack(spacing: AppConstants.Spacing.xs) {
                Image(systemName: mood.icon)
                    .font(.system(size: AppConstants.IconSize.hero))
                    .foregroundColor(selectedMood == mood ? mood.color : .textSecondary)
                    .scaleEffect(selectedMood == mood && animateMood ? 1.3 : 1.0)
                
                Text(mood.name)
                    .font(.system(size: AppConstants.FontSize.caption))
                    .foregroundColor(selectedMood == mood ? mood.color : .textSecondary)
            }
            .frame(width: 56, height: 70)
            .background(
                RoundedRectangle(cornerRadius: AppConstants.CornerRadius.medium)
                    .fill(selectedMood == mood ? mood.color.opacity(0.15) : Color.clear)
            )
            .overlay(
                RoundedRectangle(cornerRadius: AppConstants.CornerRadius.medium)
                    .stroke(selectedMood == mood ? mood.color : Color.clear, lineWidth: 2)
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    // MARK: - 情绪趋势图表
    private var moodTrendSection: some View {
        VStack(spacing: AppConstants.Spacing.md) {
            HStack {
                Image(systemName: "chart.line.uptrend.xyaxis")
                    .foregroundColor(.lavender)
                Text("情绪趋势")
                    .font(.system(size: AppConstants.FontSize.title3, weight: .semibold))
                Spacer()
                Text("近30天")
                    .font(.system(size: AppConstants.FontSize.caption))
                    .foregroundColor(.textSecondary)
            }
            
            if last30DaysLogs.count >= 3 {
                moodChart
            } else {
                emptyChartPlaceholder
            }
        }
        .cardStyle()
    }
    
    // 心情图表
    private var moodChart: some View {
        VStack(spacing: AppConstants.Spacing.sm) {
            Chart {
                // 绘制周期阶段背景区域
                ForEach(phaseRanges, id: \.phase) { range in
                    RectangleMark(
                        xStart: .value("Start", range.start),
                        xEnd: .value("End", range.end),
                        yStart: .value("Min", 0),
                        yEnd: .value("Max", 6)
                    )
                    .foregroundStyle(range.phase.color.opacity(0.1))
                }
                
                // 绘制心情曲线
                ForEach(chartData, id: \.date) { item in
                    LineMark(
                        x: .value("日期", item.date),
                        y: .value("心情", item.score)
                    )
                    .foregroundStyle(Color.primaryPink)
                    .interpolationMethod(.catmullRom)
                    
                    PointMark(
                        x: .value("日期", item.date),
                        y: .value("心情", item.score)
                    )
                    .foregroundStyle(MoodType.from(score: item.score).color)
                    .symbolSize(40)
                }
            }
            .chartYScale(domain: 0...6)
            .chartYAxis {
                AxisMarks(values: [1, 2, 3, 4, 5]) { value in
                    AxisValueLabel {
                        if let score = value.as(Int.self) {
                            Text(MoodType.from(score: score).name)
                                .font(.system(size: AppConstants.FontSize.tiny))
                        }
                    }
                }
            }
            .chartXAxis {
                AxisMarks(values: .stride(by: .day, count: 7)) { _ in
                    AxisValueLabel(format: .dateTime.month().day())
                }
            }
            .frame(height: 200)
            
            // 周期阶段图例
            phaseLegendsView
        }
    }
    
    // 图表数据
    private var chartData: [(date: Date, score: Int)] {
        last30DaysLogs.sorted { $0.date < $1.date }.map { ($0.date, $0.moodScore) }
    }
    
    // 周期阶段范围
    private var phaseRanges: [(phase: CyclePhase, start: Date, end: Date)] {
        guard let profile = userProfile, let lastPeriod = profile.lastPeriodDate else {
            return []
        }
        
        let ranges = CycleCalculator.phaseRanges(
            lastPeriodDate: lastPeriod,
            cycleLength: profile.cycleLength,
            periodLength: profile.periodLength
        )
        
        return ranges.map { phase, range in
            (phase, range.lowerBound, range.upperBound)
        }
    }
    
    // 周期阶段图例
    private var phaseLegendsView: some View {
        HStack(spacing: AppConstants.Spacing.md) {
            ForEach(CyclePhase.allCases, id: \.self) { phase in
                HStack(spacing: 4) {
                    Circle()
                        .fill(phase.color.opacity(0.3))
                        .frame(width: 10, height: 10)
                    Text(phase.rawValue)
                        .font(.system(size: AppConstants.FontSize.tiny))
                        .foregroundColor(.textSecondary)
                }
            }
        }
    }
    
    // 空图表占位
    private var emptyChartPlaceholder: some View {
        VStack(spacing: AppConstants.Spacing.md) {
            Image(systemName: "heart.text.square")
                .font(.system(size: AppConstants.IconSize.splash))
                .foregroundStyle(
                    LinearGradient(
                        colors: [.lavender.opacity(0.6), .primaryPink.opacity(0.6)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            
            Text("开始记录心情，发现你的情绪规律~")
                .font(.system(size: AppConstants.FontSize.body, weight: .medium))
                .foregroundColor(.textSecondary)
            
            Text("至少记录3天后可查看趋势图")
                .font(.system(size: AppConstants.FontSize.caption))
                .foregroundColor(.textPlaceholder)
        }
        .frame(height: 180)
        .frame(maxWidth: .infinity)
        .background(Color(.tertiarySystemBackground))
        .cornerRadius(AppConstants.CornerRadius.medium)
    }
    
    // MARK: - 心情统计
    private var moodStatisticsSection: some View {
        VStack(spacing: AppConstants.Spacing.md) {
            HStack {
                Image(systemName: "chart.pie.fill")
                    .foregroundColor(.coralAccent)
                Text("心情统计")
                    .font(.system(size: AppConstants.FontSize.title3, weight: .semibold))
                Spacer()
            }
            
            if !last30DaysLogs.isEmpty {
                // 各表情频率
                moodFrequencyView
                
                Divider()
                
                // 最常出现的心情
                mostFrequentMoodView
                
                Divider()
                
                // 周期阶段关联分析
                phaseCorrelationView
            } else {
                Text("暂无数据，快来记录今天的心情吧~")
                    .font(.system(size: AppConstants.FontSize.body))
                    .foregroundColor(.textSecondary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, AppConstants.Spacing.lg)
            }
        }
        .cardStyle()
    }
    
    // 各心情频率
    private var moodFrequencyView: some View {
        VStack(spacing: AppConstants.Spacing.sm) {
            ForEach(moodFrequencies, id: \.mood) { item in
                HStack(spacing: AppConstants.Spacing.sm) {
                    Image(systemName: item.mood.icon)
                        .foregroundColor(item.mood.color)
                        .frame(width: 24)
                    
                    Text(item.mood.name)
                        .font(.system(size: AppConstants.FontSize.caption))
                        .frame(width: 40, alignment: .leading)
                    
                    GeometryReader { geometry in
                        ZStack(alignment: .leading) {
                            RoundedRectangle(cornerRadius: 4)
                                .fill(Color.lightGrayBackground)
                            
                            RoundedRectangle(cornerRadius: 4)
                                .fill(item.mood.color)
                                .frame(width: geometry.size.width * item.percentage)
                        }
                    }
                    .frame(height: 12)
                    
                    Text("\(Int(item.percentage * 100))%")
                        .font(.system(size: AppConstants.FontSize.caption))
                        .foregroundColor(.textSecondary)
                        .frame(width: 36, alignment: .trailing)
                }
            }
        }
    }
    
    // 心情频率数据
    private var moodFrequencies: [(mood: MoodType, count: Int, percentage: CGFloat)] {
        var counts: [MoodType: Int] = [:]
        for mood in MoodType.allCases {
            counts[mood] = 0
        }
        
        for log in last30DaysLogs {
            let mood = MoodType.from(score: log.moodScore)
            counts[mood, default: 0] += 1
        }
        
        let total = max(last30DaysLogs.count, 1)
        return MoodType.allCases.map { mood in
            let count = counts[mood] ?? 0
            return (mood, count, CGFloat(count) / CGFloat(total))
        }.sorted { $0.count > $1.count }
    }
    
    // 最常出现的心情
    private var mostFrequentMoodView: some View {
        let mostFrequent = moodFrequencies.first
        
        return HStack {
            Text("最常出现")
                .font(.system(size: AppConstants.FontSize.body))
                .foregroundColor(.textSecondary)
            
            Spacer()
            
            if let mood = mostFrequent {
                HStack(spacing: AppConstants.Spacing.xs) {
                    Image(systemName: mood.mood.icon)
                        .foregroundColor(mood.mood.color)
                    Text(mood.mood.name)
                        .font(.system(size: AppConstants.FontSize.body, weight: .medium))
                        .foregroundColor(mood.mood.color)
                }
            }
        }
        .padding(.vertical, AppConstants.Spacing.xs)
    }
    
    // 周期阶段关联分析
    private var phaseCorrelationView: some View {
        VStack(alignment: .leading, spacing: AppConstants.Spacing.sm) {
            Text("周期关联")
                .font(.system(size: AppConstants.FontSize.body))
                .foregroundColor(.textSecondary)
            
            if let analysis = analyzePhaseCorrelation() {
                HStack(spacing: AppConstants.Spacing.sm) {
                    Image(systemName: "lightbulb.fill")
                        .foregroundColor(.warning)
                    
                    Text(analysis)
                        .font(.system(size: AppConstants.FontSize.body))
                        .foregroundColor(.textPrimary)
                }
                .padding(AppConstants.Spacing.sm)
                .background(Color.warning.opacity(0.1))
                .cornerRadius(AppConstants.CornerRadius.small)
            } else {
                Text("记录更多数据后可查看分析")
                    .font(.system(size: AppConstants.FontSize.caption))
                    .foregroundColor(.textPlaceholder)
            }
        }
    }
    
    // 分析周期阶段关联
    private func analyzePhaseCorrelation() -> String? {
        guard let profile = userProfile, let lastPeriod = profile.lastPeriodDate else {
            return nil
        }
        
        var phaseScores: [CyclePhase: [Int]] = [:]
        for phase in CyclePhase.allCases {
            phaseScores[phase] = []
        }
        
        for log in last30DaysLogs {
            let phase = CycleCalculator.currentPhase(
                for: log.date,
                lastPeriodDate: lastPeriod,
                cycleLength: profile.cycleLength,
                periodLength: profile.periodLength
            )
            phaseScores[phase]?.append(log.moodScore)
        }
        
        var averages: [(phase: CyclePhase, avg: Double)] = []
        for (phase, scores) in phaseScores {
            if !scores.isEmpty {
                let avg = Double(scores.reduce(0, +)) / Double(scores.count)
                averages.append((phase, avg))
            }
        }
        
        guard !averages.isEmpty else { return nil }
        
        let lowest = averages.min { $0.avg < $1.avg }
        let highest = averages.max { $0.avg < $1.avg }
        
        if let low = lowest, low.avg < 3 {
            return "\(low.phase.rawValue)你的情绪偏低落，记得多关爱自己哦"
        } else if let high = highest {
            return "\(high.phase.rawValue)你的心情最好，精力充沛"
        }
        
        return nil
    }
    
    // MARK: - 保存记录
    private func saveMoodRecord() {
        guard let mood = selectedMood else { return }
        
        // 添加触觉反馈
        HapticManager.success()
        
        // 检查今天是否已有记录
        let today = Date().startOfDay
        if let existingLog = dailyLogs.first(where: { $0.date.isSameDay(as: today) }) {
            existingLog.moodScore = mood.rawValue
            if !moodNote.isEmpty {
                existingLog.notes = moodNote
            }
        } else {
            let newLog = DailyLog(
                date: today,
                moodScore: mood.rawValue,
                notes: moodNote.isEmpty ? nil : moodNote
            )
            modelContext.insert(newLog)
        }
        
        // 重置状态
        selectedMood = nil
        moodNote = ""
        showSaveSuccess = true
    }
}

#Preview {
    NavigationStack {
        MoodTrackingView()
            .modelContainer(for: [DailyLog.self, UserProfile.self])
    }
}
