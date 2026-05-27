import SwiftUI

/// 瑜伽姿势数据模型
struct YogaPose: Identifiable {
    let id = UUID()
    let name: String
    let icon: String
    let steps: [String]
    let duration: String
    let cautions: String
}

/// 冥想步骤数据模型
struct MeditationStep: Identifiable {
    let id = UUID()
    let order: Int
    let text: String
}

/// 放松练习视图
struct RelaxationView: View {
    @State private var selectedTab: RelaxationType = .breathing
    
    enum RelaxationType: String, CaseIterable {
        case breathing = "呼吸练习"
        case yoga = "瑜伽姿势"
        case meditation = "冥想引导"
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // 分段选择器
            segmentedPicker
            
            // 内容区域
            TabView(selection: $selectedTab) {
                BreathingExerciseView()
                    .tag(RelaxationType.breathing)
                
                YogaPosesView()
                    .tag(RelaxationType.yoga)
                
                MeditationGuideView()
                    .tag(RelaxationType.meditation)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
        }
        .background(Color.creamBackground)
        .navigationTitle("放松练习")
        .navigationBarTitleDisplayMode(.inline)
    }
    
    // 分段选择器
    private var segmentedPicker: some View {
        HStack(spacing: 0) {
            ForEach(RelaxationType.allCases, id: \.self) { type in
                Button(action: {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        selectedTab = type
                    }
                }) {
                    Text(type.rawValue)
                        .font(.system(size: AppConstants.FontSize.caption, weight: selectedTab == type ? .semibold : .regular))
                        .foregroundColor(selectedTab == type ? .white : .textSecondary)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, AppConstants.Spacing.sm)
                        .background(
                            selectedTab == type ?
                            Color.primaryPink :
                            Color.clear
                        )
                        .cornerRadius(AppConstants.CornerRadius.small)
                }
            }
        }
        .padding(4)
        .background(Color.primaryPink.opacity(0.15))
        .cornerRadius(AppConstants.CornerRadius.medium)
        .padding(.horizontal, AppConstants.Spacing.md)
        .padding(.vertical, AppConstants.Spacing.sm)
    }
}

// MARK: - 呼吸练习视图
struct BreathingExerciseView: View {
    @State private var isRunning: Bool = false
    @State private var currentPhase: BreathPhase = .inhale
    @State private var circleScale: CGFloat = 0.6
    @State private var currentRound: Int = 1
    @State private var phaseProgress: CGFloat = 0
    @State private var timer: Timer?
    
    enum BreathPhase: String {
        case inhale = "吸气"
        case hold = "屏住"
        case exhale = "呼气"
        
        var duration: Double {
            switch self {
            case .inhale: return 4
            case .hold: return 7
            case .exhale: return 8
            }
        }
        
        var color: Color {
            switch self {
            case .inhale: return .follicularGreen
            case .hold: return .lavender
            case .exhale: return .primaryPink
            }
        }
        
        var next: BreathPhase {
            switch self {
            case .inhale: return .hold
            case .hold: return .exhale
            case .exhale: return .inhale
            }
        }
    }
    
    private let totalRounds = 4
    
    var body: some View {
        ScrollView {
            VStack(spacing: AppConstants.Spacing.xl) {
                // 说明
                introSection
                
                // 动画区域
                breathingAnimationSection
                
                // 控制按钮
                controlSection
                
                // 轮次指示
                roundIndicator
                
                // 练习说明
                instructionSection
            }
            .padding(AppConstants.Spacing.md)
        }
    }
    
    // 介绍部分
    private var introSection: some View {
        VStack(spacing: AppConstants.Spacing.sm) {
            Text("4-7-8 呼吸法")
                .font(.system(size: AppConstants.FontSize.title2, weight: .bold))
                .foregroundColor(.textPrimary)
            
            Text("有助于放松身心、缓解焦虑、改善睡眠")
                .font(.system(size: AppConstants.FontSize.body))
                .foregroundColor(.textSecondary)
        }
    }
    
    // 呼吸动画
    private var breathingAnimationSection: some View {
        ZStack {
            // 背景渐变圆
            Circle()
                .fill(
                    RadialGradient(
                        colors: [
                            currentPhase.color.opacity(0.3),
                            currentPhase.color.opacity(0.1),
                            Color.clear
                        ],
                        center: .center,
                        startRadius: 0,
                        endRadius: 150
                    )
                )
                .frame(width: 300, height: 300)
            
            // 主动画圆
            Circle()
                .fill(
                    LinearGradient(
                        colors: [currentPhase.color, currentPhase.color.opacity(0.7)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 180, height: 180)
                .scaleEffect(circleScale)
                .shadow(color: currentPhase.color.opacity(0.4), radius: 20)
            
            // 文字提示
            VStack(spacing: AppConstants.Spacing.xs) {
                Text(currentPhase.rawValue)
                    .font(.system(size: AppConstants.FontSize.title2, weight: .semibold))
                    .foregroundColor(.white)
                
                Text("\(Int(currentPhase.duration))秒")
                    .font(.system(size: AppConstants.FontSize.body))
                    .foregroundColor(.white.opacity(0.8))
            }
        }
        .frame(height: 300)
    }
    
    // 控制按钮
    private var controlSection: some View {
        Button(action: toggleBreathing) {
            HStack(spacing: AppConstants.Spacing.sm) {
                Image(systemName: isRunning ? "pause.fill" : "play.fill")
                Text(isRunning ? "暂停" : "开始")
            }
            .font(.system(size: AppConstants.FontSize.body, weight: .semibold))
            .foregroundColor(.white)
            .frame(width: 140, height: 50)
            .background(isRunning ? Color.lavender : Color.primaryPink)
            .cornerRadius(AppConstants.CornerRadius.pill)
            .shadow(color: (isRunning ? Color.lavender : Color.primaryPink).opacity(0.4), radius: 8)
        }
    }
    
    // 轮次指示器
    private var roundIndicator: some View {
        VStack(spacing: AppConstants.Spacing.sm) {
            Text("第 \(currentRound) / \(totalRounds) 轮")
                .font(.system(size: AppConstants.FontSize.body))
                .foregroundColor(.textSecondary)
            
            HStack(spacing: AppConstants.Spacing.sm) {
                ForEach(1...totalRounds, id: \.self) { round in
                    Circle()
                        .fill(round <= currentRound ? Color.primaryPink : Color.divider)
                        .frame(width: 10, height: 10)
                }
            }
        }
    }
    
    // 练习说明
    private var instructionSection: some View {
        VStack(alignment: .leading, spacing: AppConstants.Spacing.md) {
            Text("练习步骤")
                .font(.system(size: AppConstants.FontSize.body, weight: .semibold))
            
            VStack(alignment: .leading, spacing: AppConstants.Spacing.sm) {
                stepRow(number: 1, text: "吸气 4 秒 — 通过鼻子缓缓吸气", color: .follicularGreen)
                stepRow(number: 2, text: "屏住 7 秒 — 保持呼吸，放松身体", color: .lavender)
                stepRow(number: 3, text: "呼气 8 秒 — 通过嘴巴缓缓呼出", color: .primaryPink)
            }
            
            Text("建议每次练习 4 轮，每天 2-3 次")
                .font(.system(size: AppConstants.FontSize.caption))
                .foregroundColor(.textPlaceholder)
                .padding(.top, AppConstants.Spacing.xs)
        }
        .cardStyle()
    }
    
    private func stepRow(number: Int, text: String, color: Color) -> some View {
        HStack(spacing: AppConstants.Spacing.sm) {
            Circle()
                .fill(color)
                .frame(width: 24, height: 24)
                .overlay(
                    Text("\(number)")
                        .font(.system(size: AppConstants.FontSize.caption, weight: .bold))
                        .foregroundColor(.white)
                )
            
            Text(text)
                .font(.system(size: AppConstants.FontSize.body))
                .foregroundColor(.textPrimary)
        }
    }
    
    // MARK: - 控制逻辑
    private func toggleBreathing() {
        if isRunning {
            stopBreathing()
        } else {
            startBreathing()
        }
    }
    
    private func startBreathing() {
        isRunning = true
        currentPhase = .inhale
        currentRound = 1
        runPhase()
    }
    
    private func stopBreathing() {
        isRunning = false
        timer?.invalidate()
        timer = nil
        withAnimation(.easeInOut(duration: 0.3)) {
            circleScale = 0.6
        }
    }
    
    private func runPhase() {
        guard isRunning else { return }
        
        // 根据阶段设置动画
        let targetScale: CGFloat
        switch currentPhase {
        case .inhale:
            targetScale = 1.0
        case .hold:
            targetScale = 1.0
        case .exhale:
            targetScale = 0.6
        }
        
        withAnimation(.easeInOut(duration: currentPhase.duration)) {
            circleScale = targetScale
        }
        
        // 设置定时器进入下一阶段
        timer = Timer.scheduledTimer(withTimeInterval: currentPhase.duration, repeats: false) { _ in
            let nextPhase = currentPhase.next
            
            if nextPhase == .inhale {
                // 完成一轮
                if currentRound >= totalRounds {
                    // 完成所有轮次
                    stopBreathing()
                    return
                } else {
                    currentRound += 1
                }
            }
            
            currentPhase = nextPhase
            runPhase()
        }
    }
}

// MARK: - 瑜伽姿势视图
struct YogaPosesView: View {
    private let poses: [YogaPose] = [
        YogaPose(
            name: "猫牛式",
            icon: "figure.yoga",
            steps: [
                "双手双膝着地，手腕在肩膀正下方",
                "吸气时背部下沉，抬头望向天花板（牛式）",
                "呼气时背部拱起，下巴收向胸口（猫式）",
                "跟随呼吸，缓慢交替进行"
            ],
            duration: "10-15次",
            cautions: "保持动作缓慢，避免过度拉伸"
        ),
        YogaPose(
            name: "婴儿式",
            icon: "figure.mind.and.body",
            steps: [
                "跪坐在垫子上，大脚趾相碰",
                "膝盖分开与髋部同宽",
                "向前弯曲，将腹部放在大腿之间",
                "手臂向前伸展或放在身体两侧",
                "前额轻触地面，深呼吸"
            ],
            duration: "1-3分钟",
            cautions: "膝盖不适者可在臀部下垫毯子"
        ),
        YogaPose(
            name: "蝴蝶式",
            icon: "leaf.fill",
            steps: [
                "坐姿，双脚脚掌相对",
                "双手握住脚踝或脚尖",
                "轻轻将膝盖向地面下压",
                "保持脊柱挺直，深呼吸",
                "可以轻柔地上下摆动膝盖"
            ],
            duration: "1-2分钟",
            cautions: "髋部紧张者不要强迫膝盖贴地"
        ),
        YogaPose(
            name: "仰卧扭转",
            icon: "arrow.triangle.2.circlepath",
            steps: [
                "仰卧，双腿弯曲，脚掌踩地",
                "双臂向两侧打开呈T字形",
                "呼气时双腿倒向右侧",
                "头部转向左侧，保持30秒",
                "吸气回正，换另一侧"
            ],
            duration: "每侧30秒-1分钟",
            cautions: "保持双肩贴地，动作轻柔"
        ),
        YogaPose(
            name: "腿靠墙式",
            icon: "arrow.up.to.line",
            steps: [
                "侧卧靠近墙壁",
                "转身仰卧，将双腿沿墙壁伸直",
                "臀部尽量靠近墙壁",
                "双臂放在身体两侧，掌心朝上",
                "闭眼深呼吸，放松全身"
            ],
            duration: "5-10分钟",
            cautions: "可在腰下垫薄枕头增加舒适度"
        )
    ]
    
    var body: some View {
        ScrollView {
            VStack(spacing: AppConstants.Spacing.md) {
                // 说明
                Text("以下姿势适合经期练习，有助于缓解不适")
                    .font(.system(size: AppConstants.FontSize.body))
                    .foregroundColor(.textSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.vertical, AppConstants.Spacing.sm)
                
                // 姿势卡片列表
                ForEach(poses) { pose in
                    yogaPoseCard(pose)
                }
            }
            .padding(AppConstants.Spacing.md)
        }
    }
    
    private func yogaPoseCard(_ pose: YogaPose) -> some View {
        VStack(alignment: .leading, spacing: AppConstants.Spacing.md) {
            // 标题行
            HStack {
                Image(systemName: pose.icon)
                    .font(.system(size: AppConstants.FontSize.title2))
                    .foregroundColor(.lavender)
                
                Text(pose.name)
                    .font(.system(size: AppConstants.FontSize.title3, weight: .semibold))
                    .foregroundColor(.textPrimary)
                
                Spacer()
                
                Text(pose.duration)
                    .font(.system(size: AppConstants.FontSize.caption))
                    .foregroundColor(.textSecondary)
                    .padding(.horizontal, AppConstants.Spacing.sm)
                    .padding(.vertical, 4)
                    .background(Color.lavender.opacity(0.15))
                    .cornerRadius(AppConstants.CornerRadius.small)
            }
            
            // 步骤
            VStack(alignment: .leading, spacing: AppConstants.Spacing.xs) {
                ForEach(Array(pose.steps.enumerated()), id: \.offset) { index, step in
                    HStack(alignment: .top, spacing: AppConstants.Spacing.sm) {
                        Text("\(index + 1).")
                            .font(.system(size: AppConstants.FontSize.caption, weight: .semibold))
                            .foregroundColor(.lavender)
                            .frame(width: 20, alignment: .leading)
                        
                        Text(step)
                            .font(.system(size: AppConstants.FontSize.body))
                            .foregroundColor(.textPrimary)
                    }
                }
            }
            
            // 注意事项
            HStack(spacing: AppConstants.Spacing.xs) {
                Image(systemName: "exclamationmark.circle")
                    .font(.system(size: AppConstants.FontSize.caption))
                    .foregroundColor(.warning)
                
                Text(pose.cautions)
                    .font(.system(size: AppConstants.FontSize.caption))
                    .foregroundColor(.textSecondary)
            }
            .padding(AppConstants.Spacing.sm)
            .background(Color.warning.opacity(0.1))
            .cornerRadius(AppConstants.CornerRadius.small)
        }
        .cardStyle()
    }
}

// MARK: - 冥想引导视图
struct MeditationGuideView: View {
    @State private var currentStepIndex: Int = 0
    @State private var isStarted: Bool = false
    
    private let meditationSteps: [MeditationStep] = [
        MeditationStep(order: 1, text: "找一个舒适的位置坐下来，可以是椅子上，也可以是地板上。让你的脊柱自然挺直，双手放在膝盖上。"),
        MeditationStep(order: 2, text: "轻轻闭上眼睛。让你的面部肌肉放松，嘴角微微上扬，保持一个柔和的表情。"),
        MeditationStep(order: 3, text: "将注意力带到你的呼吸上。不需要改变呼吸的方式，只是观察它。感受空气进入鼻腔的凉爽，感受胸腔和腹部的起伏。"),
        MeditationStep(order: 4, text: "现在，让你的呼吸变得更深、更慢。吸气时，感受能量充满全身。呼气时，释放所有的紧张和压力。"),
        MeditationStep(order: 5, text: "想象有一道温暖的金色光芒，从头顶缓缓流入。它流过你的额头、眼睛、脸颊，带走所有的疲惫。"),
        MeditationStep(order: 6, text: "这道光芒继续流淌，经过你的脖子、肩膀、手臂，直到指尖。感受肩膀的紧张被融化，双臂变得轻盈。"),
        MeditationStep(order: 7, text: "光芒流入你的胸口，温暖着你的心。感受内心的平静与安宁。所有的担忧和焦虑都在融化。"),
        MeditationStep(order: 8, text: "让光芒继续流过腹部、腰部、臀部，流入双腿，直到脚底。你的整个身体都被温暖包围，完全放松。"),
        MeditationStep(order: 9, text: "在这份宁静中停留片刻。你是安全的，你是被爱的，你是完整的。"),
        MeditationStep(order: 10, text: "现在，慢慢地将注意力带回房间。轻轻动动手指和脚趾，当你准备好时，慢慢睁开眼睛。")
    ]
    
    var body: some View {
        ScrollView {
            VStack(spacing: AppConstants.Spacing.lg) {
                if !isStarted {
                    // 开始界面
                    startView
                } else {
                    // 冥想进行中
                    meditationContentView
                }
            }
            .padding(AppConstants.Spacing.md)
        }
    }
    
    // 开始界面
    private var startView: some View {
        VStack(spacing: AppConstants.Spacing.xl) {
            Spacer().frame(height: 40)
            
            // 图标
            ZStack {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [Color.lavender.opacity(0.3), Color.clear],
                            center: .center,
                            startRadius: 0,
                            endRadius: 100
                        )
                    )
                    .frame(width: 200, height: 200)
                
                Image(systemName: "brain.head.profile")
                    .font(.system(size: AppConstants.IconSize.emptyState))
                    .foregroundColor(.lavender)
            }
            
            Text("5分钟冥想引导")
                .font(.system(size: AppConstants.FontSize.title2, weight: .bold))
                .foregroundColor(.textPrimary)
            
            Text("通过简单的引导，让身心得到深度放松。\n找一个安静的地方，给自己5分钟的时间。")
                .font(.system(size: AppConstants.FontSize.body))
                .foregroundColor(.textSecondary)
                .multilineTextAlignment(.center)
            
            Button(action: {
                withAnimation {
                    isStarted = true
                    currentStepIndex = 0
                }
            }) {
                HStack {
                    Image(systemName: "play.fill")
                    Text("开始冥想")
                }
                .primaryButtonStyle()
            }
            
            Spacer()
        }
    }
    
    // 冥想内容
    private var meditationContentView: some View {
        VStack(spacing: AppConstants.Spacing.lg) {
            // 进度指示
            progressView
            
            // 当前步骤内容
            currentStepView
            
            // 导航按钮
            navigationButtons
        }
    }
    
    // 进度指示
    private var progressView: some View {
        VStack(spacing: AppConstants.Spacing.sm) {
            Text("第 \(currentStepIndex + 1) / \(meditationSteps.count) 步")
                .font(.system(size: AppConstants.FontSize.caption))
                .foregroundColor(.textSecondary)
            
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.divider)
                    
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.lavender)
                        .frame(width: geometry.size.width * CGFloat(currentStepIndex + 1) / CGFloat(meditationSteps.count))
                }
            }
            .frame(height: 6)
        }
    }
    
    // 当前步骤
    private var currentStepView: some View {
        VStack(spacing: AppConstants.Spacing.lg) {
            // 背景装饰
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [Color.lavender.opacity(0.2), Color.primaryPink.opacity(0.1)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 120, height: 120)
                
                Image(systemName: "sparkles")
                    .font(.system(size: AppConstants.IconSize.feature))
                    .foregroundColor(.lavender)
            }
            
            // 引导文字
            Text(meditationSteps[currentStepIndex].text)
                .font(.system(size: AppConstants.FontSize.title3))
                .foregroundColor(.textPrimary)
                .multilineTextAlignment(.center)
                .lineSpacing(AppConstants.LineSpacing.paragraph)
                .padding(.horizontal, AppConstants.Spacing.md)
                .frame(minHeight: 150)
        }
        .padding(.vertical, AppConstants.Spacing.xl)
    }
    
    // 导航按钮
    private var navigationButtons: some View {
        HStack(spacing: AppConstants.Spacing.md) {
            // 上一步
            Button(action: {
                withAnimation(.easeInOut) {
                    if currentStepIndex > 0 {
                        currentStepIndex -= 1
                    }
                }
            }) {
                HStack {
                    Image(systemName: "chevron.left")
                    Text("上一步")
                }
                .font(.system(size: AppConstants.FontSize.body))
                .foregroundColor(currentStepIndex > 0 ? .textSecondary : .textDisabled)
                .frame(maxWidth: .infinity)
                .padding(.vertical, AppConstants.Spacing.md)
                .background(Color.lightGrayBackground)
                .cornerRadius(AppConstants.CornerRadius.medium)
            }
            .disabled(currentStepIndex == 0)
            
            // 下一步 / 完成
            Button(action: {
                withAnimation(.easeInOut) {
                    if currentStepIndex < meditationSteps.count - 1 {
                        currentStepIndex += 1
                    } else {
                        // 完成冥想
                        isStarted = false
                        currentStepIndex = 0
                    }
                }
            }) {
                HStack {
                    Text(currentStepIndex < meditationSteps.count - 1 ? "下一步" : "完成")
                    Image(systemName: currentStepIndex < meditationSteps.count - 1 ? "chevron.right" : "checkmark")
                }
                .font(.system(size: AppConstants.FontSize.body, weight: .semibold))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, AppConstants.Spacing.md)
                .background(Color.lavender)
                .cornerRadius(AppConstants.CornerRadius.medium)
            }
        }
    }
}

#Preview {
    NavigationStack {
        RelaxationView()
    }
}
