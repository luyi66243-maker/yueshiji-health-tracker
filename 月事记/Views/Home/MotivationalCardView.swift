import SwiftUI

/// 每日励志卡片视图
/// 显示温暖治愈的励志语录，支持收藏和分享
struct MotivationalCardView: View {
    
    // MARK: - 属性
    
    /// 是否在经期中
    var isInPeriod: Bool = false
    
    // MARK: - 状态
    
    @State private var currentQuote: MotivationalQuotes.Quote
    @State private var isFavorite: Bool = false
    @State private var showBounce: Bool = false
    @State private var cardAppeared: Bool = false
    @State private var refreshRotation: Double = 0
    
    // MARK: - 存储
    
    @AppStorage("favoriteQuoteIds") private var favoriteIdsString: String = ""
    @AppStorage("lastQuoteId") private var lastQuoteId: String = ""
    @AppStorage("lastQuoteDate") private var lastQuoteDate: String = ""
    
    // MARK: - 计算属性
    
    /// 收藏的语录ID列表
    private var favoriteIds: [String] {
        get { favoriteIdsString.split(separator: ",").map(String.init) }
        set { favoriteIdsString = newValue.joined(separator: ",") }
    }
    
    /// 当前渐变色（基于日期变化）
    private var currentGradient: [Color] {
        let gradients: [[Color]] = [
            [Color(hex: "FFB5C5"), Color(hex: "C4A7D7")],  // 粉→紫
            [Color(hex: "FFB74D"), Color(hex: "FFB5C5")],  // 橙→粉
            [Color(hex: "FF8A80"), Color(hex: "FFB5C5")],  // 珊瑚→粉
            [Color(hex: "BA68C8"), Color(hex: "FFB5C5")],  // 紫→粉
            [Color(hex: "81C784"), Color(hex: "C4A7D7")],  // 绿→紫
            [Color(hex: "FFB5C5"), Color(hex: "FFB74D")],  // 粉→橙
            [Color(hex: "C4A7D7"), Color(hex: "81C784")],  // 紫→绿
        ]
        
        let dayOfYear = Calendar.current.ordinality(of: .day, in: .year, for: Date()) ?? 1
        return gradients[dayOfYear % gradients.count]
    }
    
    // MARK: - 初始化
    
    init(isInPeriod: Bool = false) {
        self.isInPeriod = isInPeriod
        // 初始化时获取一个语录
        _currentQuote = State(initialValue: MotivationalQuotes.contextualQuote(isInPeriod: isInPeriod))
    }
    
    // MARK: - Body
    
    var body: some View {
        ZStack {
            // 渐变背景
            RoundedRectangle(cornerRadius: AppConstants.CornerRadius.extraLarge)
                .fill(
                    LinearGradient(
                        colors: currentGradient,
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .shadow(color: currentGradient[0].opacity(0.3), radius: 12, x: 0, y: 6)
            
            VStack(spacing: AppConstants.Spacing.md) {
                // 顶部装饰
                HStack {
                    Image(systemName: currentQuote.category.icon)
                        .font(.system(size: 16))
                        .foregroundColor(.white.opacity(0.8))
                    
                    Text(currentQuote.category.rawValue)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.white.opacity(0.8))
                    
                    Spacer()
                    
                    // 刷新按钮
                    Button {
                        refreshQuote()
                    } label: {
                        Image(systemName: "arrow.clockwise")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(.white.opacity(0.8))
                            .rotationEffect(.degrees(refreshRotation))
                    }
                }
                
                Spacer()
                
                // 语录文字
                Text(currentQuote.text)
                    .font(.system(size: 20, weight: .medium))
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                    .lineSpacing(6)
                    .shadow(color: Color.black.opacity(0.1), radius: 2, x: 0, y: 1)
                    .padding(.horizontal, AppConstants.Spacing.sm)
                
                // 作者（如果有）
                if let author = currentQuote.author {
                    Text("—— \(author)")
                        .font(.system(size: 14, weight: .regular))
                        .foregroundColor(.white.opacity(0.8))
                        .padding(.top, AppConstants.Spacing.xs)
                }
                
                Spacer()
                
                // 底部按钮
                HStack(spacing: AppConstants.Spacing.lg) {
                    // 收藏按钮
                    Button {
                        toggleFavorite()
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: isFavorite ? "heart.fill" : "heart")
                                .font(.system(size: 16))
                                .scaleEffect(showBounce ? 1.3 : 1.0)
                            Text(isFavorite ? "已收藏" : "收藏")
                                .font(.system(size: 13))
                        }
                        .foregroundColor(.white)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(Color.white.opacity(0.2))
                        .cornerRadius(20)
                    }
                    
                    // 分享按钮
                    ShareLink(item: shareText) {
                        HStack(spacing: 6) {
                            Image(systemName: "square.and.arrow.up")
                                .font(.system(size: 14))
                            Text("分享")
                                .font(.system(size: 13))
                        }
                        .foregroundColor(.white)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(Color.white.opacity(0.2))
                        .cornerRadius(20)
                    }
                }
            }
            .padding(AppConstants.Spacing.lg)
        }
        .frame(height: 200)
        .scaleEffect(cardAppeared ? 1 : 0.95)
        .opacity(cardAppeared ? 1 : 0)
        .onAppear {
            loadTodayQuote()
            checkFavoriteStatus()
            withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
                cardAppeared = true
            }
        }
        .onTapGesture {
            refreshQuote()
        }
    }
    
    // MARK: - 分享文本
    
    private var shareText: String {
        var text = "「\(currentQuote.text)」"
        if let author = currentQuote.author {
            text += "\n—— \(author)"
        }
        text += "\n\n来自「月事记」App 💕"
        return text
    }
    
    // MARK: - 方法
    
    /// 加载今日语录
    private func loadTodayQuote() {
        let today = Date().dateString
        
        // 如果是同一天，使用保存的语录ID
        if lastQuoteDate == today, !lastQuoteId.isEmpty {
            if let savedQuote = MotivationalQuotes.allQuotes.first(where: { $0.id == lastQuoteId }) {
                currentQuote = savedQuote
                return
            }
        }
        
        // 否则获取新的今日语录
        currentQuote = MotivationalQuotes.contextualQuote(isInPeriod: isInPeriod)
        lastQuoteId = currentQuote.id
        lastQuoteDate = today
    }
    
    /// 刷新语录
    private func refreshQuote() {
        // 旋转动画
        withAnimation(.easeInOut(duration: 0.3)) {
            refreshRotation += 360
        }
        
        // 卡片缩放动画
        withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
            cardAppeared = false
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
            // 获取新语录（排除当前的）
            currentQuote = MotivationalQuotes.randomQuote(excluding: [currentQuote.id])
            lastQuoteId = currentQuote.id
            lastQuoteDate = Date().dateString
            checkFavoriteStatus()
            
            withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                cardAppeared = true
            }
        }
        
        // 触感反馈
        HapticManager.lightImpact()
    }
    
    /// 切换收藏状态
    private func toggleFavorite() {
        isFavorite.toggle()
        
        var ids = favoriteIds
        if isFavorite {
            if !ids.contains(currentQuote.id) {
                ids.append(currentQuote.id)
            }
        } else {
            ids.removeAll { $0 == currentQuote.id }
        }
        favoriteIdsString = ids.joined(separator: ",")
        
        // 弹性动画
        if isFavorite {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.4)) {
                showBounce = true
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                    showBounce = false
                }
            }
        }
        
        // 触感反馈
        HapticManager.lightImpact()
    }
    
    /// 检查收藏状态
    private func checkFavoriteStatus() {
        isFavorite = favoriteIds.contains(currentQuote.id)
    }
}

// MARK: - 预览

#Preview {
    VStack(spacing: 20) {
        MotivationalCardView(isInPeriod: false)
            .padding(.horizontal)
        
        MotivationalCardView(isInPeriod: true)
            .padding(.horizontal)
    }
    .background(Color.creamBackground)
}
