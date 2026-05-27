import SwiftUI
import SwiftData

/// 中医建议数据模型
struct TCMAdvice: Identifiable {
    let id = UUID()
    let icon: String
    let title: String
    let description: String
    let details: [String]
    let isPrescription: Bool  // 是否是药方（需要医嘱提示）
}

/// 中医调理阶段数据
struct TCMPhaseAdvice: Identifiable {
    let id = UUID()
    let phase: TCMPhase
    let title: String
    let subtitle: String
    let advices: [TCMAdvice]
}

/// 中医调理阶段枚举
enum TCMPhase: String, CaseIterable {
    case luteal = "黄体期调理"
    case menstrual = "经期调理"
    case postMenstrual = "经后调理"
    
    var icon: String {
        switch self {
        case .luteal: return "moon.fill"
        case .menstrual: return "drop.fill"
        case .postMenstrual: return "leaf.fill"
        }
    }
    
    var color: Color {
        switch self {
        case .luteal: return .tcmBrown  // 古风棕色
        case .menstrual: return .tcmDeepRed  // 暖红色
        case .postMenstrual: return .tcmOlive  // 草绿色
        }
    }
    
    var backgroundColor: Color {
        switch self {
        case .luteal: return .sandBackground
        case .menstrual: return .tcmLightRedBg
        case .postMenstrual: return .tcmLightGreenBg
        }
    }
}

/// 中医调理建议视图
struct TCMAdviceView: View {
    @Query private var userProfiles: [UserProfile]
    @State private var selectedPhase: TCMPhase = .menstrual
    
    private var userProfile: UserProfile? {
        userProfiles.first
    }
    
    // 根据当前周期阶段设置默认选中
    private var currentCyclePhase: CyclePhase {
        guard let profile = userProfile, let lastPeriod = profile.lastPeriodDate else {
            return .menstrual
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
                // 头部说明
                headerSection
                
                // 阶段选择器
                phaseSelector
                
                // 对应阶段的调理建议
                adviceListSection
                
                // 免责声明
                disclaimerSection
            }
            .padding(AppConstants.Spacing.md)
        }
        .background(Color.creamBackground)
        .navigationTitle("中医调理")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            // 根据当前周期阶段设置默认选中
            switch currentCyclePhase {
            case .luteal:
                selectedPhase = .luteal
            case .menstrual:
                selectedPhase = .menstrual
            case .follicular:
                selectedPhase = .postMenstrual
            case .ovulation:
                selectedPhase = .postMenstrual
            }
        }
    }
    
    // MARK: - 头部说明
    private var headerSection: some View {
        VStack(spacing: AppConstants.Spacing.sm) {
            ZStack {
                Circle()
                    .fill(.sandBackground)
                    .frame(width: 80, height: 80)
                
                Image(systemName: "leaf.circle.fill")
                    .font(.system(size: AppConstants.FontSize.jumbo))
                    .foregroundColor(.tcmBrown)
            }
            
            Text("传统智慧，温柔调理")
                .font(.system(size: AppConstants.FontSize.title3, weight: .semibold))
                .foregroundColor(.textPrimary)
            
            Text("根据周期阶段，选择适合的调理方式")
                .font(.system(size: AppConstants.FontSize.body))
                .foregroundColor(.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, AppConstants.Spacing.md)
    }
    
    // MARK: - 阶段选择器
    private var phaseSelector: some View {
        HStack(spacing: AppConstants.Spacing.sm) {
            ForEach(TCMPhase.allCases, id: \.self) { phase in
                Button(action: {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        selectedPhase = phase
                    }
                }) {
                    VStack(spacing: AppConstants.Spacing.xs) {
                        Image(systemName: phase.icon)
                            .font(.system(size: AppConstants.FontSize.title3))
                        Text(phase.rawValue)
                            .font(.system(size: AppConstants.FontSize.micro))
                    }
                    .foregroundColor(selectedPhase == phase ? .white : phase.color)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, AppConstants.Spacing.sm)
                    .background(
                        RoundedRectangle(cornerRadius: AppConstants.CornerRadius.medium)
                            .fill(selectedPhase == phase ? phase.color : phase.backgroundColor)
                    )
                }
                .buttonStyle(PlainButtonStyle())
            }
        }
    }
    
    // MARK: - 建议列表
    private var adviceListSection: some View {
        let phaseAdvice = getAdvice(for: selectedPhase)
        
        return VStack(alignment: .leading, spacing: AppConstants.Spacing.md) {
            Text(phaseAdvice.subtitle)
                .font(.system(size: AppConstants.FontSize.body))
                .foregroundColor(.textSecondary)
                .padding(.vertical, AppConstants.Spacing.xs)
            
            ForEach(phaseAdvice.advices) { advice in
                adviceCard(advice)
            }
        }
    }
    
    // 建议卡片
    private func adviceCard(_ advice: TCMAdvice) -> some View {
        VStack(alignment: .leading, spacing: AppConstants.Spacing.md) {
            // 标题行
            HStack(spacing: AppConstants.Spacing.sm) {
                Image(systemName: advice.icon)
                    .font(.system(size: AppConstants.FontSize.title3))
                    .foregroundColor(selectedPhase.color)
                
                Text(advice.title)
                    .font(.system(size: AppConstants.FontSize.body, weight: .semibold))
                    .foregroundColor(.textPrimary)
                
                if advice.isPrescription {
                    Text("遵医嘱")
                        .font(.system(size: AppConstants.FontSize.tiny))
                        .foregroundColor(.white)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Color.warning)
                        .cornerRadius(4)
                }
                
                Spacer()
            }
            
            // 描述
            Text(advice.description)
                .font(.system(size: AppConstants.FontSize.body))
                .foregroundColor(.textSecondary)
            
            // 详细内容
            VStack(alignment: .leading, spacing: AppConstants.Spacing.xs) {
                ForEach(advice.details, id: \.self) { detail in
                    HStack(alignment: .top, spacing: AppConstants.Spacing.sm) {
                        Circle()
                            .fill(selectedPhase.color)
                            .frame(width: 6, height: 6)
                            .padding(.top, 6)
                        
                        Text(detail)
                            .font(.system(size: AppConstants.FontSize.caption))
                            .foregroundColor(.textPrimary)
                    }
                }
            }
            .padding(AppConstants.Spacing.sm)
            .background(selectedPhase.backgroundColor.opacity(0.5))
            .cornerRadius(AppConstants.CornerRadius.small)
        }
        .padding(AppConstants.Spacing.md)
        .background(Color.cardBackground)
        .cornerRadius(AppConstants.CornerRadius.medium)
        .shadow(AppConstants.Shadow.light)
    }
    
    // MARK: - 免责声明
    private var disclaimerSection: some View {
        HStack(alignment: .top, spacing: AppConstants.Spacing.sm) {
            Image(systemName: "info.circle.fill")
                .foregroundColor(.info)
            
            Text("以上建议仅供参考，如有不适请及时咨询专业医师。中药调理需在专业指导下进行，切勿自行用药。")
                .font(.system(size: AppConstants.FontSize.caption))
                .foregroundColor(.textSecondary)
        }
        .padding(AppConstants.Spacing.md)
        .background(Color.info.opacity(0.08))
        .cornerRadius(AppConstants.CornerRadius.medium)
    }
    
    // MARK: - 获取调理建议数据
    private func getAdvice(for phase: TCMPhase) -> TCMPhaseAdvice {
        switch phase {
        case .luteal:
            return TCMPhaseAdvice(
                phase: .luteal,
                title: "黄体期情绪管理",
                subtitle: "疏肝解郁，调节情绪波动",
                advices: [
                    TCMAdvice(
                        icon: "pills.fill",
                        title: "逍遥丸",
                        description: "疏肝解郁、健脾和营，适合经前烦躁、胸闷的情况",
                        details: [
                            "功效：疏肝健脾，养血调经",
                            "适用：经前乳胀、情绪烦躁、食欲不振",
                            "用法用量请遵医嘱"
                        ],
                        isPrescription: true
                    ),
                    TCMAdvice(
                        icon: "cup.and.saucer.fill",
                        title: "玫瑰花茶",
                        description: "疏肝理气，缓解经前综合征",
                        details: [
                            "取干玫瑰花5-8朵",
                            "沸水冲泡，焖5分钟后饮用",
                            "可加入红枣、枸杞同泡",
                            "每日1-2杯，经前一周开始饮用"
                        ],
                        isPrescription: false
                    ),
                    TCMAdvice(
                        icon: "hand.point.up.fill",
                        title: "按揉太冲穴",
                        description: "疏肝解郁，缓解烦躁情绪",
                        details: [
                            "位置：足背第1、2趾间缝纹端向上约2横指处",
                            "方法：用拇指按揉，每次3-5分钟",
                            "力度：以有酸胀感为宜",
                            "每日2-3次，经前一周开始"
                        ],
                        isPrescription: false
                    ),
                    TCMAdvice(
                        icon: "cup.and.saucer.fill",
                        title: "佛手柑茶",
                        description: "理气解郁，和胃止痛",
                        details: [
                            "佛手柑5克，绿茶3克",
                            "沸水冲泡，代茶饮",
                            "适合情绪低落、胸闷不舒时饮用"
                        ],
                        isPrescription: false
                    )
                ]
            )
            
        case .menstrual:
            return TCMPhaseAdvice(
                phase: .menstrual,
                title: "经期暖宫调理",
                subtitle: "温经散寒，活血化瘀",
                advices: [
                    TCMAdvice(
                        icon: "flame.fill",
                        title: "暖宫贴使用",
                        description: "温热敷贴，缓解经期不适",
                        details: [
                            "贴敷位置：小腹部（关元穴附近）",
                            "也可贴于腰部（命门穴附近）",
                            "每次使用8-12小时",
                            "注意防止低温烫伤，皮肤敏感者隔衣贴敷"
                        ],
                        isPrescription: false
                    ),
                    TCMAdvice(
                        icon: "leaf.fill",
                        title: "艾灸关元穴",
                        description: "温阳散寒，调理气血",
                        details: [
                            "位置：肚脐下3寸（约4横指）",
                            "方法：温和灸15-20分钟",
                            "经期量少或有血块时使用效果佳",
                            "⚠️ 建议在专业人员指导下进行"
                        ],
                        isPrescription: true
                    ),
                    TCMAdvice(
                        icon: "cup.and.saucer.fill",
                        title: "红糖姜茶",
                        description: "温中散寒，活血化瘀",
                        details: [
                            "红糖20克，生姜3-5片",
                            "加水煮沸后小火煮10分钟",
                            "趁热饮用，每日1-2杯",
                            "适合痛经、手脚冰凉者"
                        ],
                        isPrescription: false
                    ),
                    TCMAdvice(
                        icon: "drop.fill",
                        title: "艾叶泡脚",
                        description: "温经通络，驱寒暖宫",
                        details: [
                            "干艾叶30克，加水2000ml",
                            "煮沸后小火煮15分钟",
                            "待水温降至40-45℃时泡脚",
                            "每次20-30分钟，泡至微微出汗",
                            "可加入生姜、花椒增强效果"
                        ],
                        isPrescription: false
                    ),
                    TCMAdvice(
                        icon: "cup.and.saucer.fill",
                        title: "益母草茶",
                        description: "活血调经，利水消肿",
                        details: [
                            "益母草10克，红枣3颗",
                            "加水煮沸后小火煮15分钟",
                            "适合经血量少、有血块者",
                            "⚠️ 经血量多者慎用"
                        ],
                        isPrescription: true
                    )
                ]
            )
            
        case .postMenstrual:
            return TCMPhaseAdvice(
                phase: .postMenstrual,
                title: "经后恢复调理",
                subtitle: "补血养血，恢复元气",
                advices: [
                    TCMAdvice(
                        icon: "leaf.circle.fill",
                        title: "四物汤",
                        description: "补血调经经典方",
                        details: [
                            "当归10克、熟地15克、白芍10克、川芎6克",
                            "加水煎煮30分钟，取汤饮用",
                            "也可与乌鸡、排骨同炖",
                            "经期结束后连服3-5天",
                            "⚠️ 感冒发热期间暂停服用"
                        ],
                        isPrescription: true
                    ),
                    TCMAdvice(
                        icon: "bird.fill",
                        title: "乌鸡汤",
                        description: "滋阴补血，强身健体",
                        details: [
                            "乌鸡半只，红枣6颗，枸杞15克",
                            "加入姜片、料酒，炖煮2小时",
                            "可加入当归、党参增强补益效果",
                            "经期结束后每周1-2次"
                        ],
                        isPrescription: false
                    ),
                    TCMAdvice(
                        icon: "cup.and.saucer.fill",
                        title: "红枣桂圆茶",
                        description: "补血安神，养心益脾",
                        details: [
                            "红枣5颗（去核）、桂圆肉10克",
                            "加入适量红糖，沸水冲泡",
                            "或加水小火煮15分钟",
                            "每日1杯，可长期饮用"
                        ],
                        isPrescription: false
                    ),
                    TCMAdvice(
                        icon: "fish.fill",
                        title: "阿胶糕",
                        description: "滋阴补血，润燥养颜",
                        details: [
                            "可购买成品阿胶糕",
                            "每日1-2块，饭后食用",
                            "也可自制：阿胶、核桃、芝麻、红枣",
                            "⚠️ 脾胃虚弱者少量食用"
                        ],
                        isPrescription: false
                    ),
                    TCMAdvice(
                        icon: "hand.point.up.fill",
                        title: "按摩三阴交",
                        description: "调理脾肝肾，养血调经",
                        details: [
                            "位置：内踝尖上3寸（约4横指）",
                            "方法：用拇指按揉，每次5-10分钟",
                            "力度：以有酸胀感为宜",
                            "每日1-2次，可长期坚持"
                        ],
                        isPrescription: false
                    )
                ]
            )
        }
    }
}

#Preview {
    NavigationStack {
        TCMAdviceView()
            .modelContainer(for: [UserProfile.self])
    }
}
