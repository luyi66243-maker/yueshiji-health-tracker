import SwiftUI

/// APP 图标预览视图
/// 用于在 SwiftUI 中预览图标设计
/// 实际图标通过 Python 脚本生成 PNG 文件
struct AppIconView: View {
    let size: CGFloat
    
    init(size: CGFloat = 512) {
        self.size = size
    }
    
    var body: some View {
        ZStack {
            // 粉紫渐变背景
            RoundedRectangle(cornerRadius: size * 0.22)
                .fill(
                    LinearGradient(
                        colors: [
                            Color(hex: "FFB5C5"),
                            Color(hex: "E8A4C9"),
                            Color(hex: "C4A7D7")
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            
            // 装饰性光晕
            Circle()
                .fill(Color.white.opacity(0.15))
                .frame(width: size * 0.6, height: size * 0.6)
                .offset(x: -size * 0.15, y: -size * 0.15)
                .blur(radius: size * 0.1)
            
            // 主要内容
            VStack(spacing: size * 0.02) {
                // 月牙和花朵组合
                ZStack {
                    // 月牙
                    MoonShape()
                        .fill(Color.white)
                        .frame(width: size * 0.45, height: size * 0.45)
                        .shadow(color: Color.black.opacity(0.1), radius: size * 0.02, x: 0, y: size * 0.01)
                    
                    // 小花装饰 - 右上角
                    SmallFlowerView(petalColor: Color.white.opacity(0.9), centerColor: Color(hex: "FFD4E0"))
                        .frame(width: size * 0.15, height: size * 0.15)
                        .offset(x: size * 0.18, y: -size * 0.15)
                    
                    // 小花装饰 - 左下角
                    SmallFlowerView(petalColor: Color.white.opacity(0.85), centerColor: Color(hex: "E8C4D7"))
                        .frame(width: size * 0.12, height: size * 0.12)
                        .offset(x: -size * 0.2, y: size * 0.12)
                    
                    // 小星星装饰
                    Image(systemName: "sparkle")
                        .font(.system(size: size * 0.06, weight: .bold))
                        .foregroundStyle(Color.white.opacity(0.9))
                        .offset(x: size * 0.22, y: size * 0.08)
                    
                    // 小爱心装饰
                    Image(systemName: "heart.fill")
                        .font(.system(size: size * 0.05))
                        .foregroundStyle(Color.white.opacity(0.85))
                        .offset(x: -size * 0.12, y: -size * 0.2)
                }
            }
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: size * 0.22))
    }
}

/// 月牙形状
struct MoonShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let radius = min(rect.width, rect.height) / 2
        
        // 外圆
        path.addArc(
            center: center,
            radius: radius,
            startAngle: .degrees(0),
            endAngle: .degrees(360),
            clockwise: false
        )
        
        // 内圆（挖空形成月牙）- 偏移到右上方
        let innerCenter = CGPoint(
            x: center.x + radius * 0.35,
            y: center.y - radius * 0.1
        )
        let innerRadius = radius * 0.75
        
        path.addArc(
            center: innerCenter,
            radius: innerRadius,
            startAngle: .degrees(0),
            endAngle: .degrees(360),
            clockwise: true
        )
        
        return path
    }
}

/// 小花视图
struct SmallFlowerView: View {
    let petalColor: Color
    let centerColor: Color
    let petalCount: Int = 5
    
    var body: some View {
        GeometryReader { geo in
            let size = min(geo.size.width, geo.size.height)
            
            ZStack {
                // 花瓣
                ForEach(0..<petalCount, id: \.self) { index in
                    Ellipse()
                        .fill(petalColor)
                        .frame(width: size * 0.35, height: size * 0.5)
                        .offset(y: -size * 0.2)
                        .rotationEffect(.degrees(Double(index) * 360.0 / Double(petalCount)))
                }
                
                // 花蕊
                Circle()
                    .fill(centerColor)
                    .frame(width: size * 0.3, height: size * 0.3)
            }
            .frame(width: size, height: size)
            .position(x: geo.size.width / 2, y: geo.size.height / 2)
        }
    }
}

#Preview("App Icon - Large") {
    AppIconView(size: 512)
        .padding()
        .background(Color.gray.opacity(0.2))
}

#Preview("App Icon - Small") {
    AppIconView(size: 120)
        .padding()
        .background(Color.gray.opacity(0.2))
}

#Preview("App Icon Grid") {
    VStack(spacing: 20) {
        HStack(spacing: 20) {
            AppIconView(size: 180)
            AppIconView(size: 120)
            AppIconView(size: 87)
        }
        HStack(spacing: 20) {
            AppIconView(size: 80)
            AppIconView(size: 60)
            AppIconView(size: 40)
        }
    }
    .padding()
    .background(Color.gray.opacity(0.2))
}
