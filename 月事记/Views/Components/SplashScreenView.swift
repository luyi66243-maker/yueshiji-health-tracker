import SwiftUI

/// 启动动画视图 - 花朵绽放效果
/// 一朵粉色花朵从中心缓缓绽放，花瓣轻柔展开
/// 花蕊中浮现"月事记"三个字，周围飘落几片花瓣
struct SplashScreenView: View {
    // MARK: - 动画状态
    @State private var flowerScale: CGFloat = 0
    @State private var flowerOpacity: Double = 0
    @State private var petalRotations: [Double] = Array(repeating: 0, count: 6)
    @State private var titleOpacity: Double = 0
    @State private var titleScale: CGFloat = 0.5
    @State private var subtitleOpacity: Double = 0
    @State private var fallingPetalsVisible = false
    @State private var isFinished = false
    
    /// 动画完成回调
    var onFinished: () -> Void
    
    // MARK: - 配色
    private let gradientColors: [Color] = [
        .primaryPink,
        .warmPink,
        .lavender
    ]
    
    private let petalColors: [Color] = [
        .primaryPink,
        .primaryPink.opacity(0.85),
        .primaryPink.opacity(0.7),
        .lavender.opacity(0.8),
        .lavender.opacity(0.65),
        .primaryPink.opacity(0.9)
    ]
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // 渐变背景
                backgroundGradient
                
                // 飘落的花瓣
                fallingPetals(in: geometry.size)
                
                // 中心内容
                VStack(spacing: 0) {
                    Spacer()
                    
                    // 花朵
                    flowerView
                        .frame(width: 200, height: 200)
                    
                    Spacer()
                        .frame(height: 40)
                    
                    // 标题
                    titleView
                    
                    Spacer()
                }
            }
        }
        .ignoresSafeArea()
        .opacity(isFinished ? 0 : 1)
        .onAppear {
            startAnimationSequence()
        }
    }
    
    // MARK: - 子视图
    
    /// 渐变背景
    private var backgroundGradient: some View {
        LinearGradient(
            colors: gradientColors,
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
    
    /// 花朵视图
    private var flowerView: some View {
        ZStack {
            // 6片花瓣
            ForEach(0..<6, id: \.self) { index in
                PetalShape()
                    .fill(
                        LinearGradient(
                            colors: [
                                petalColors[index].opacity(0.9),
                                petalColors[index].opacity(0.7)
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(width: 55, height: 85)
                    .shadow(color: Color.cardBackground.opacity(0.3), radius: 2, x: 0, y: 1)
                    .rotationEffect(.degrees(Double(index) * 60 + petalRotations[index]))
                    .offset(y: -30)
                    .rotationEffect(.degrees(Double(index) * 60))
                    .scaleEffect(flowerScale)
                    .opacity(flowerOpacity)
            }
            
            // 花蕊
            ZStack {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [
                                .goldAccent.opacity(0.9),
                                .goldAccent.opacity(0.8),
                                .coralAccent.opacity(0.6)
                            ],
                            center: .center,
                            startRadius: 0,
                            endRadius: 25
                        )
                    )
                    .frame(width: 50, height: 50)
                
                // 花蕊细节点
                ForEach(0..<8, id: \.self) { index in
                    Circle()
                        .fill(Color.coralAccent.opacity(0.6))
                        .frame(width: 4, height: 4)
                        .offset(y: -12)
                        .rotationEffect(.degrees(Double(index) * 45))
                }
            }
            .scaleEffect(flowerScale)
            .opacity(flowerOpacity)
        }
    }
    
    /// 标题视图
    private var titleView: some View {
        VStack(spacing: 12) {
            Text("月事记")
                .font(.system(size: AppConstants.FontSize.jumbo, weight: .bold, design: .rounded))
                .foregroundStyle(Color.cardBackground)
                .shadow(AppConstants.Shadow.elevated)
                .opacity(titleOpacity)
                .scaleEffect(titleScale)
            
            Text("你的贴心健康伙伴")
                .font(.system(size: AppConstants.FontSize.body, weight: .medium, design: .rounded))
                .foregroundStyle(Color.white.opacity(0.85))
                .opacity(subtitleOpacity)
        }
    }
    
    /// 飘落的花瓣
    private func fallingPetals(in size: CGSize) -> some View {
        ForEach(0..<8, id: \.self) { index in
            FallingPetalView(
                index: index,
                screenSize: size,
                isVisible: fallingPetalsVisible
            )
        }
    }
    
    // MARK: - 动画序列
    
    private func startAnimationSequence() {
        // 花朵绽放动画
        withAnimation(.spring(response: 0.8, dampingFraction: 0.65).delay(0.2)) {
            flowerScale = 1
            flowerOpacity = 1
        }
        
        // 花瓣轻微旋转动画（增加生动感）
        for i in 0..<6 {
            withAnimation(.easeInOut(duration: 0.6).delay(0.3 + Double(i) * 0.08)) {
                petalRotations[i] = Double.random(in: -5...5)
            }
        }
        
        // 飘落花瓣
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
            withAnimation(.easeOut(duration: 0.3)) {
                fallingPetalsVisible = true
            }
        }
        
        // 标题出现
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.7) {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.7)) {
                titleOpacity = 1
                titleScale = 1
            }
        }
        
        // 副标题出现
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            withAnimation(.easeIn(duration: 0.4)) {
                subtitleOpacity = 1
            }
        }
        
        // 动画完成，开始淡出
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.3) {
            withAnimation(.easeOut(duration: 0.4)) {
                isFinished = true
            }
            
            // 回调完成
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.45) {
                onFinished()
            }
        }
    }
}

// MARK: - 花瓣形状

/// 花瓣自定义形状
struct PetalShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let width = rect.width
        let height = rect.height
        
        // 花瓣底部（连接点）
        path.move(to: CGPoint(x: width / 2, y: height))
        
        // 左侧曲线
        path.addQuadCurve(
            to: CGPoint(x: width / 2, y: 0),
            control: CGPoint(x: -width * 0.1, y: height * 0.4)
        )
        
        // 右侧曲线
        path.addQuadCurve(
            to: CGPoint(x: width / 2, y: height),
            control: CGPoint(x: width * 1.1, y: height * 0.4)
        )
        
        return path
    }
}

// MARK: - 飘落花瓣视图

/// 单个飘落花瓣
struct FallingPetalView: View {
    let index: Int
    let screenSize: CGSize
    let isVisible: Bool
    
    @State private var offsetY: CGFloat = -50
    @State private var offsetX: CGFloat = 0
    @State private var rotation: Double = 0
    @State private var opacity: Double = 0
    
    private var initialX: CGFloat {
        // 随机分布在屏幕宽度范围内
        let positions: [CGFloat] = [-0.3, -0.15, 0, 0.15, 0.3, -0.25, 0.25, 0.1]
        return screenSize.width * (0.5 + positions[index % positions.count])
    }
    
    private var petalSize: CGFloat {
        CGFloat([18, 22, 16, 20, 24, 17, 21, 19][index % 8])
    }
    
    private var animationDuration: Double {
        [2.5, 3.0, 2.8, 2.6, 3.2, 2.7, 2.9, 3.1][index % 8]
    }
    
    private var animationDelay: Double {
        Double(index) * 0.15
    }
    
    var body: some View {
        SmallPetalShape()
            .fill(
                LinearGradient(
                    colors: [
                        Color.primaryPink.opacity(0.8),
                        Color.primaryPink.opacity(0.6)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
            .frame(width: petalSize, height: petalSize * 1.4)
            .rotationEffect(.degrees(rotation))
            .offset(x: offsetX, y: offsetY)
            .opacity(opacity)
            .position(x: initialX, y: 0)
            .onChange(of: isVisible) { _, visible in
                if visible {
                    startFalling()
                }
            }
    }
    
    private func startFalling() {
        // 设置初始状态
        offsetY = -50
        offsetX = 0
        rotation = Double.random(in: -30...30)
        
        // 淡入
        withAnimation(.easeIn(duration: 0.3).delay(animationDelay)) {
            opacity = 0.85
        }
        
        // 飘落动画
        withAnimation(
            .easeInOut(duration: animationDuration)
            .delay(animationDelay)
        ) {
            offsetY = screenSize.height + 100
            offsetX = CGFloat.random(in: -60...60)
            rotation = Double.random(in: -180...180)
        }
        
        // 淡出
        withAnimation(
            .easeOut(duration: 0.5)
            .delay(animationDelay + animationDuration - 0.5)
        ) {
            opacity = 0
        }
    }
}

/// 小花瓣形状（用于飘落）
struct SmallPetalShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let width = rect.width
        let height = rect.height
        
        path.move(to: CGPoint(x: width / 2, y: height))
        path.addQuadCurve(
            to: CGPoint(x: width / 2, y: 0),
            control: CGPoint(x: 0, y: height * 0.35)
        )
        path.addQuadCurve(
            to: CGPoint(x: width / 2, y: height),
            control: CGPoint(x: width, y: height * 0.35)
        )
        
        return path
    }
}

// MARK: - 预览

#Preview("Splash Screen") {
    SplashScreenView {
        print("Animation finished!")
    }
}
