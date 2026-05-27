import SwiftUI
import SwiftData

/// 情感疗愈室主页
struct HealingRoomView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \DailyLog.date, order: .reverse) private var dailyLogs: [DailyLog]
    
    @State private var currentAffirmationIndex: Int = 0
    @State private var showingConversation: HealingConversation?
    @State private var praiseCards: [String] = []
    
    var body: some View {
        ScrollView {
            VStack(spacing: AppConstants.Spacing.lg) {
                // 今日肯定
                affirmationCard
                
                // 本周成就
                weeklyAchievements
                
                // 疗愈对话
                healingConversations
                
                // 夸夸墙
                praiseWall
            }
            .padding(AppConstants.Spacing.md)
        }
        .background(healingBackground)
        .navigationTitle("疗愈小屋")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            setupDailyAffirmation()
            refreshPraiseCards()
        }
        .sheet(item: $showingConversation) { conversation in
            ConversationView(conversation: conversation)
        }
    }
    
    // MARK: - 温暖背景
    private var healingBackground: some View {
        LinearGradient(
            colors: [
                .creamBackground,
                .lightPinkPurpleBg,
                .lightPurpleBg
            ],
            startPoint: .top,
            endPoint: .bottom
        )
        .ignoresSafeArea()
    }
    
    // MARK: - 今日肯定卡片
    private var affirmationCard: some View {
        VStack(spacing: AppConstants.Spacing.md) {
            HStack {
                Image(systemName: "sparkles")
                    .foregroundColor(.lavender)
                Text("今日肯定")
                    .font(.system(size: AppConstants.FontSize.body, weight: .semibold))
                    .foregroundColor(.textPrimary)
                Spacer()
            }
            
            VStack(spacing: AppConstants.Spacing.sm) {
                Text("🌸")
                    .font(.system(size: AppConstants.IconSize.card))
                
                Text(HealingData.affirmations[currentAffirmationIndex])
                    .font(.system(size: AppConstants.FontSize.title3, weight: .medium))
                    .foregroundColor(.textPrimary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, AppConstants.Spacing.md)
                
                Text("—— 送给今天努力的你")
                    .font(.system(size: AppConstants.FontSize.caption))
                    .foregroundColor(.textSecondary)
            }
            .padding(.vertical, AppConstants.Spacing.lg)
            .frame(maxWidth: .infinity)
            .background(
                LinearGradient(
                    colors: [
                        Color.primaryPink.opacity(0.15),
                        Color.lavender.opacity(0.1)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .cornerRadius(AppConstants.CornerRadius.large)
        }
        .cardStyle()
    }
    
    // MARK: - 本周成就
    private var weeklyAchievements: some View {
        VStack(spacing: AppConstants.Spacing.md) {
            HStack {
                Image(systemName: "trophy.fill")
                    .foregroundColor(.goldAccent)
                Text("本周成就")
                    .font(.system(size: AppConstants.FontSize.body, weight: .semibold))
                    .foregroundColor(.textPrimary)
                Spacer()
            }
            
            // 成就徽章列表
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: AppConstants.Spacing.md) {
                ForEach(weeklyAchievementData, id: \.title) { achievement in
                    achievementBadge(achievement)
                }
            }
        }
        .cardStyle()
    }
    
    private var weeklyAchievementData: [Achievement] {
        var achievements: [Achievement] = []
        
        // 统计本周心情记录数
        let calendar = Calendar.current
        let weekAgo = calendar.date(byAdding: .day, value: -7, to: Date()) ?? Date()
        let weekLogs = dailyLogs.filter { $0.date >= weekAgo }
        let moodLogCount = weekLogs.count
        
        if moodLogCount > 0 {
            achievements.append(Achievement(
                icon: "heart.fill",
                title: "心情记录者",
                detail: "这周记录了\(moodLogCount)次心情",
                color: .primaryPink
            ))
        }
        
        // 连续使用天数（简化计算）
        let consecutiveDays = min(dailyLogs.count, 7)
        if consecutiveDays >= 1 {
            achievements.append(Achievement(
                icon: "flame.fill",
                title: "坚持打卡",
                detail: "已使用月事记\(consecutiveDays)天",
                color: .coralAccent
            ))
        }
        
        // 添加一些静态成就
        achievements.append(Achievement(
            icon: "star.fill",
            title: "自我关爱",
            detail: "你愿意照顾自己",
            color: .goldAccent
        ))
        
        achievements.append(Achievement(
            icon: "leaf.fill",
            title: "身心平衡",
            detail: "关注健康的你真棒",
            color: .follicularGreen
        ))
        
        return achievements
    }
    
    private func achievementBadge(_ achievement: Achievement) -> some View {
        VStack(spacing: AppConstants.Spacing.sm) {
            ZStack {
                Circle()
                    .fill(achievement.color.opacity(0.15))
                    .frame(width: 50, height: 50)
                
                Image(systemName: achievement.icon)
                    .font(.system(size: AppConstants.FontSize.title))
                    .foregroundColor(achievement.color)
            }
            
            Text(achievement.title)
                .font(.system(size: AppConstants.FontSize.caption, weight: .semibold))
                .foregroundColor(.textPrimary)
            
            Text(achievement.detail)
                .font(.system(size: AppConstants.FontSize.tiny))
                .foregroundColor(.textSecondary)
                .lineLimit(1)
        }
        .padding(AppConstants.Spacing.sm)
        .frame(maxWidth: .infinity)
        .background(Color.cardBackground.opacity(0.5))
        .cornerRadius(AppConstants.CornerRadius.medium)
    }
    
    // MARK: - 疗愈对话
    private var healingConversations: some View {
        VStack(spacing: AppConstants.Spacing.md) {
            HStack {
                Image(systemName: "bubble.left.and.bubble.right.fill")
                    .foregroundColor(.lavender)
                Text("疗愈对话")
                    .font(.system(size: AppConstants.FontSize.body, weight: .semibold))
                    .foregroundColor(.textPrimary)
                Spacer()
            }
            
            VStack(spacing: AppConstants.Spacing.sm) {
                ForEach(HealingData.conversations) { conversation in
                    conversationCard(conversation)
                }
            }
        }
        .cardStyle()
    }
    
    private func conversationCard(_ conversation: HealingConversation) -> some View {
        Button(action: {
            HapticManager.lightImpact()
            showingConversation = conversation
        }) {
            HStack(spacing: AppConstants.Spacing.md) {
                Text(conversation.emoji)
                    .font(.system(size: AppConstants.FontSize.title1))
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(conversation.title)
                        .font(.system(size: AppConstants.FontSize.body, weight: .medium))
                        .foregroundColor(.textPrimary)
                    
                    Text(conversation.subtitle)
                        .font(.system(size: AppConstants.FontSize.caption))
                        .foregroundColor(.textSecondary)
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.system(size: AppConstants.FontSize.small))
                    .foregroundColor(.textPlaceholder)
            }
            .padding(AppConstants.Spacing.md)
            .background(
                LinearGradient(
                    colors: [conversation.color.opacity(0.1), conversation.color.opacity(0.05)],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .cornerRadius(AppConstants.CornerRadius.medium)
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    // MARK: - 夸夸墙
    private var praiseWall: some View {
        VStack(spacing: AppConstants.Spacing.md) {
            HStack {
                Image(systemName: "hands.clap.fill")
                    .foregroundColor(.warmPink)
                Text("夸夸墙")
                    .font(.system(size: AppConstants.FontSize.body, weight: .semibold))
                    .foregroundColor(.textPrimary)
                Spacer()
                
                Button(action: {
                    HapticManager.lightImpact()
                    withAnimation(.spring()) {
                        refreshPraiseCards()
                    }
                }) {
                    HStack(spacing: 4) {
                        Image(systemName: "arrow.clockwise")
                            .font(.system(size: AppConstants.FontSize.caption))
                        Text("换一批")
                            .font(.system(size: AppConstants.FontSize.caption))
                    }
                    .foregroundColor(.lavender)
                }
            }
            
            // 夸夸卡片网格
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: AppConstants.Spacing.sm) {
                ForEach(Array(praiseCards.enumerated()), id: \.offset) { index, praise in
                    praiseCard(praise, index: index)
                }
            }
        }
        .cardStyle()
    }
    
    private func praiseCard(_ praise: String, index: Int) -> some View {
        let colors = HealingData.praiseCardColors
        let colorPair = colors[index % colors.count]
        
        return Text(praise)
            .font(.system(size: AppConstants.FontSize.caption, weight: .medium))
            .foregroundColor(.white)
            .multilineTextAlignment(.center)
            .padding(AppConstants.Spacing.md)
            .frame(maxWidth: .infinity)
            .frame(minHeight: 80)
            .background(
                LinearGradient(
                    colors: colorPair,
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .cornerRadius(AppConstants.CornerRadius.medium)
    }
    
    // MARK: - 辅助方法
    private func setupDailyAffirmation() {
        // 基于日期生成稳定的随机索引
        let calendar = Calendar.current
        let dayOfYear = calendar.ordinality(of: .day, in: .year, for: Date()) ?? 1
        currentAffirmationIndex = dayOfYear % HealingData.affirmations.count
    }
    
    private func refreshPraiseCards() {
        praiseCards = HealingData.randomPraises(count: 6)
    }
}

// MARK: - 成就数据结构
struct Achievement {
    let icon: String
    let title: String
    let detail: String
    let color: Color
}

// MARK: - 对话视图
struct ConversationView: View {
    let conversation: HealingConversation
    @Environment(\.dismiss) private var dismiss
    
    @State private var messages: [ConversationMessage] = []
    @State private var currentStep: Int = 0
    @State private var showOptions: Bool = false
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // 消息列表
                ScrollViewReader { proxy in
                    ScrollView {
                        LazyVStack(spacing: AppConstants.Spacing.md) {
                            ForEach(messages) { message in
                                messageBubble(message)
                                    .id(message.id)
                            }
                        }
                        .padding(AppConstants.Spacing.md)
                    }
                    .onChange(of: messages.count) { _, _ in
                        withAnimation {
                            if let lastMessage = messages.last {
                                proxy.scrollTo(lastMessage.id, anchor: .bottom)
                            }
                        }
                    }
                }
                
                // 回复选项
                if showOptions && currentStep < conversation.steps.count {
                    replyOptions
                }
            }
            .background(Color.creamBackground)
            .navigationTitle(conversation.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("完成") {
                        dismiss()
                    }
                    .foregroundColor(.lavender)
                }
            }
        }
        .onAppear {
            startConversation()
        }
    }
    
    private func messageBubble(_ message: ConversationMessage) -> some View {
        HStack {
            if message.isFromUser {
                Spacer(minLength: 60)
            }
            
            VStack(alignment: message.isFromUser ? .trailing : .leading, spacing: 4) {
                Text(message.content)
                    .font(.system(size: AppConstants.FontSize.body))
                    .foregroundColor(message.isFromUser ? .white : .textPrimary)
                    .padding(AppConstants.Spacing.md)
                    .background(
                        message.isFromUser
                        ? AnyView(LinearGradient(
                            colors: [.primaryPink, .lavender],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ))
                        : AnyView(Color.cardBackground)
                    )
                    .cornerRadius(AppConstants.CornerRadius.large)
                    .cornerRadius(message.isFromUser ? AppConstants.CornerRadius.large : AppConstants.CornerRadius.large)
            }
            
            if !message.isFromUser {
                Spacer(minLength: 60)
            }
        }
    }
    
    private var replyOptions: some View {
        VStack(spacing: AppConstants.Spacing.sm) {
            let step = conversation.steps[currentStep]
            ForEach(step.options, id: \.self) { option in
                Button(action: {
                    selectOption(option)
                }) {
                    Text(option)
                        .font(.system(size: AppConstants.FontSize.body))
                        .foregroundColor(.lavender)
                        .padding(.horizontal, AppConstants.Spacing.md)
                        .padding(.vertical, AppConstants.Spacing.sm)
                        .frame(maxWidth: .infinity)
                        .background(Color.lavender.opacity(0.1))
                        .cornerRadius(AppConstants.CornerRadius.large)
                }
                .buttonStyle(PlainButtonStyle())
            }
        }
        .padding(AppConstants.Spacing.md)
        .background(Color.cardBackground)
    }
    
    private func startConversation() {
        // 显示第一条系统消息
        if let firstStep = conversation.steps.first {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                messages.append(ConversationMessage(content: firstStep.systemMessage, isFromUser: false))
                
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                    showOptions = true
                }
            }
        }
    }
    
    private func selectOption(_ option: String) {
        HapticManager.lightImpact()
        showOptions = false
        
        // 添加用户回复
        messages.append(ConversationMessage(content: option, isFromUser: true))
        
        // 添加系统回复
        let step = conversation.steps[currentStep]
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            messages.append(ConversationMessage(content: step.response, isFromUser: false))
            
            currentStep += 1
            
            // 继续下一步或显示结束语
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                if currentStep < conversation.steps.count {
                    let nextStep = conversation.steps[currentStep]
                    messages.append(ConversationMessage(content: nextStep.systemMessage, isFromUser: false))
                    
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                        showOptions = true
                    }
                } else {
                    // 对话结束
                    messages.append(ConversationMessage(content: conversation.endingMessage, isFromUser: false))
                }
            }
        }
    }
}

// MARK: - 消息结构
struct ConversationMessage: Identifiable {
    let id = UUID()
    let content: String
    let isFromUser: Bool
}

// MARK: - 疗愈数据
struct HealingData {
    // 今日肯定语（50+条）
    static let affirmations: [String] = [
        "你今天也很棒哦~",
        "无论发生什么，你都值得被爱",
        "你的努力终会被看见的",
        "今天的你，比昨天更强大",
        "你已经做得很好了",
        "允许自己休息，这也是一种成长",
        "你的存在本身就是一份礼物",
        "不完美也很美，真实的你最珍贵",
        "慢慢来，比较快",
        "你值得世界上所有美好的事物",
        "相信自己，你比想象中更厉害",
        "今天也要开开心心的呀",
        "累了就休息，明天又是新的一天",
        "你的感受很重要，请好好照顾自己",
        "每一个小进步都值得庆祝",
        "你正在成为更好的自己",
        "温柔地对待自己，就像对待好朋友一样",
        "你的坚持正在创造奇迹",
        "今天也要好好爱自己哦",
        "你散发着独特的光芒",
        "请记住，你不必事事完美",
        "你的笑容是世界上最美的风景",
        "相信过程，美好正在发生",
        "你值得拥有幸福和快乐",
        "每一天都是新的开始",
        "你的内心比你知道的更强大",
        "感谢今天努力的自己",
        "你正走在正确的道路上",
        "请允许自己感受所有的情绪",
        "你是独一无二的存在",
        "今天也是值得被记住的一天",
        "你的善良让世界更美好",
        "相信自己的选择",
        "你已经很努力了，辛苦了",
        "每一个挑战都让你更强大",
        "你的故事还在继续，精彩的还在后面",
        "记得对自己微笑",
        "你比你认为的更有价值",
        "今天也要相信美好会发生",
        "你的存在让某人的生活变得更好",
        "请温柔地拥抱今天的自己",
        "你正在书写属于自己的故事",
        "每一步都算数，继续加油",
        "你值得被理解和支持",
        "今天的阳光是为你而照耀的",
        "你的潜力是无限的",
        "请记住为自己感到骄傲",
        "你的心里住着一个小太阳",
        "无论如何，你都是被爱着的",
        "今天也要好好吃饭、好好睡觉哦"
    ]
    
    // 夸夸文案（50+条）
    static let praises: [String] = [
        "你笑起来真好看~",
        "你比你想象中更强大",
        "能遇到这么认真生活的你，真好",
        "你已经做得很棒了，不用那么累",
        "今天的你，值得一个大大的拥抱",
        "你的眼睛里有星星",
        "和你在一起让人感到温暖",
        "你是一个很温柔的人呀",
        "你的努力真的有被看到",
        "你让周围的人都变得更快乐",
        "你的存在本身就很治愈",
        "你是一颗闪闪发光的小星星",
        "你的善良是最珍贵的宝藏",
        "遇见你是一件很幸运的事",
        "你的笑容能照亮整个房间",
        "你比春天还要温暖",
        "你是最独特的那一个",
        "你的每一面都很可爱",
        "你值得世界上所有的美好",
        "你的勇气让人钦佩",
        "你是一个值得被爱的人",
        "你的认真让人感动",
        "你的坚持一定会有回报",
        "你是最闪亮的那颗星",
        "你的用心大家都感受到了",
        "你是一个很有魅力的人",
        "你的存在让世界更美好",
        "你值得被温柔对待",
        "你的每一天都在发光",
        "你是一个很棒的人呀",
        "你的内心很强大",
        "你散发着温暖的能量",
        "你的真诚很珍贵",
        "你是被爱着的",
        "你的样子真的很好看",
        "你的心意我们都懂",
        "你是一个很有担当的人",
        "你的细心让人感动",
        "你值得拥有最好的一切",
        "你是一道美丽的风景",
        "你的付出都有意义",
        "你是一个很有爱的人",
        "你的温柔最动人",
        "你的眼神里有光",
        "你是值得被珍惜的人",
        "你的每一步都很稳",
        "你是最好的你",
        "你的心里住着阳光",
        "你是一个宝藏女孩/男孩",
        "遇到你真的太好了"
    ]
    
    // 夸夸卡片渐变色
    static let praiseCardColors: [[Color]] = [
        [.warmPink, .primaryPink.opacity(0.85)],
        [.lavender, .accentPurple.opacity(0.9)],
        [.healingBlue, .healingBlue.opacity(0.85)],
        [.goldAccent, .warmPink.opacity(0.7)],
        [.follicularGreen, .follicularGreen.opacity(0.85)],
        [.coralAccent, .warmPink.opacity(0.9)],
        [.lightPurpleBg, .lavender.opacity(0.8)],
        [.primaryPink.opacity(0.6), .follicularGreen.opacity(0.7)]
    ]
    
    // 随机获取夸夸
    static func randomPraises(count: Int) -> [String] {
        Array(praises.shuffled().prefix(count))
    }
    
    // 疗愈对话列表
    static let conversations: [HealingConversation] = [
        HealingConversation(
            id: "stress",
            title: "工作压力大？来聊聊吧~",
            subtitle: "让我陪你倾诉",
            emoji: "💼",
            color: .healingBlue,
            steps: [
                ConversationStep(
                    systemMessage: "嗨~看起来你今天有点累呢，工作上遇到什么事了吗？",
                    options: ["任务太多做不完", "遇到了难题", "和同事有点小摩擦", "就是感觉很累"],
                    response: "我理解你的感受，这种时候真的很不容易。能说出来就是很棒的第一步~"
                ),
                ConversationStep(
                    systemMessage: "那你现在最想做什么呢？",
                    options: ["想好好休息一下", "想找人聊聊天", "想转移注意力", "想静静地待一会儿"],
                    response: "这个想法很好呀！记得要照顾好自己的感受，你的身心健康是最重要的~"
                ),
                ConversationStep(
                    systemMessage: "最后，今天有什么让你开心的小事吗？哪怕是很小很小的~",
                    options: ["吃了好吃的", "天气很好", "有人夸我了", "暂时想不到..."],
                    response: "生活中的小确幸都值得被记住呢！希望你每天都能发现一点点小美好~"
                )
            ],
            endingMessage: "聊完后感觉好点了吗？记住，你已经做得很好了，给自己一个大大的拥抱吧！有需要随时来找我聊天哦~ 💕"
        ),
        HealingConversation(
            id: "mood",
            title: "心情不好？让我陪陪你~",
            subtitle: "倾听你的心声",
            emoji: "🌧️",
            color: .accentPurple,
            steps: [
                ConversationStep(
                    systemMessage: "亲爱的，我感觉到你今天心情不太好，愿意告诉我是怎么了吗？",
                    options: ["莫名其妙地难过", "遇到了让我生气的事", "感觉很孤单", "说不清楚，就是不开心"],
                    response: "谢谢你愿意告诉我~你的感受都是真实的，允许自己有这样的情绪是很重要的。"
                ),
                ConversationStep(
                    systemMessage: "现在的你，需要什么呢？",
                    options: ["一个拥抱", "一些安慰", "一个人静静", "做点开心的事"],
                    response: "好的，我都懂~记住无论什么时候，你都值得被温柔对待。"
                ),
                ConversationStep(
                    systemMessage: "来，深呼吸一下，告诉我一件让你感到安心的事物？",
                    options: ["温暖的被窝", "喜欢的音乐", "家人朋友", "可爱的宠物"],
                    response: "这些美好的事物一直都在你身边陪伴着你呢，你并不孤单~"
                )
            ],
            endingMessage: "希望这次聊天能让你感觉好一点点~不开心的日子也会过去的，明天又是新的一天！永远支持你哦~ 🌸"
        ),
        HealingConversation(
            id: "praise",
            title: "今天想被夸夸吗？",
            subtitle: "来获取你的专属夸夸",
            emoji: "✨",
            color: .warmPink,
            steps: [
                ConversationStep(
                    systemMessage: "嘿嘿，今天想被夸夸呀~那首先告诉我，你今天做了什么呢？",
                    options: ["认真工作/学习了", "照顾好了自己", "帮助了别人", "就是存在着"],
                    response: "哇！这也太棒了吧！你真的很了不起呢！"
                ),
                ConversationStep(
                    systemMessage: "还有还有，你今天有没有对自己好一点呀？",
                    options: ["吃了想吃的东西", "好好休息了", "做了喜欢的事", "还在努力中"],
                    response: "你真的是一个很会照顾自己的人呀，给你点赞！"
                ),
                ConversationStep(
                    systemMessage: "最后一个问题~你觉得自己最大的优点是什么？",
                    options: ["善良温柔", "认真负责", "乐观开朗", "还在发掘中"],
                    response: "你说得太对了！这正是你最闪光的地方，而且你身上还有更多优点等待被发现~"
                )
            ],
            endingMessage: "夸夸时间结束啦~但我的夸夸是真心的哦！你是一个很棒很棒的人，永远要记住这一点！今天也要开开心心的呀~ ⭐"
        ),
        HealingConversation(
            id: "letter",
            title: "给自己写封信吧~",
            subtitle: "与自己温柔对话",
            emoji: "💌",
            color: .primaryPink,
            steps: [
                ConversationStep(
                    systemMessage: "写信之前，先想一想：如果现在有一个最了解你的人站在面前，你最想对TA说什么？",
                    options: ["谢谢你一直坚持", "对不起让你辛苦了", "我为你感到骄傲", "你做得已经很好了"],
                    response: "这句话，也请你对自己说一遍吧~因为你值得听到这些话。"
                ),
                ConversationStep(
                    systemMessage: "回想一下最近的自己，有什么想原谅自己的事吗？",
                    options: ["没能达到目标", "有时候太累不想努力", "对别人发了脾气", "没什么特别的"],
                    response: "我们都是普通人，偶尔做不到很正常的~请原谅那个也在努力的自己吧。"
                ),
                ConversationStep(
                    systemMessage: "最后，对未来的自己说一句话吧~",
                    options: ["会越来越好的", "我相信你", "继续加油", "慢慢来不着急"],
                    response: "这是来自此刻的你最真诚的祝福，未来的你一定能收到~"
                )
            ],
            endingMessage: "信写完啦~虽然是简短的对话，但这些都是你内心最真实的声音。请好好珍惜自己，你是最重要的！💕"
        )
    ]
}

// MARK: - 对话结构
struct HealingConversation: Identifiable {
    let id: String
    let title: String
    let subtitle: String
    let emoji: String
    let color: Color
    let steps: [ConversationStep]
    let endingMessage: String
}

struct ConversationStep {
    let systemMessage: String
    let options: [String]
    let response: String
}

// MARK: - 预览
#Preview {
    NavigationStack {
        HealingRoomView()
    }
    .modelContainer(for: [DailyLog.self])
}
