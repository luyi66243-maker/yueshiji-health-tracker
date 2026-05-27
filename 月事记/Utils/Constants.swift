import SwiftUI

/// 应用常量定义
/// 包含配色方案、尺寸规范、文本常量等
enum AppConstants {
    
    // MARK: - 应用信息
    enum App {
        static let name = "月事记"
        static let version = "1.0.0"
        static let minimumIOSVersion = "17.0"
    }
    
    // MARK: - 周期相关默认值
    enum Cycle {
        static let defaultCycleLength = 28
        static let defaultPeriodLength = 5
        static let minCycleLength = 21
        static let maxCycleLength = 45
        static let minPeriodLength = 2
        static let maxPeriodLength = 10
    }
    
    // MARK: - 周期阶段
    enum CyclePhase: String, CaseIterable {
        case menstrual = "经期"
        case follicular = "卵泡期"
        case ovulation = "排卵期"
        case luteal = "黄体期"
        
        var description: String {
            switch self {
            case .menstrual: return "月经期间，身体正在更新"
            case .follicular: return "卵泡发育期，精力逐渐恢复"
            case .ovulation: return "排卵期，身体状态最佳"
            case .luteal: return "黄体期，注意情绪调节"
            }
        }
        
        var icon: String {
            switch self {
            case .menstrual: return "drop.fill"
            case .follicular: return "leaf.fill"
            case .ovulation: return "sparkles"
            case .luteal: return "moon.fill"
            }
        }
        
        var color: Color {
            switch self {
            case .menstrual: return .periodRed
            case .follicular: return .follicularGreen
            case .ovulation: return .ovulationPurple
            case .luteal: return .lutealOrange
            }
        }
    }
    
    // MARK: - 动画时长
    enum Animation {
        static let quick: Double = 0.2
        static let normal: Double = 0.3
        static let slow: Double = 0.5
    }
    
    // MARK: - 间距
    enum Spacing {
        static let xs: CGFloat = 4
        static let sm: CGFloat = 8
        static let md: CGFloat = 16
        static let lg: CGFloat = 24
        static let xl: CGFloat = 32
        static let xxl: CGFloat = 48
    }
    
    // MARK: - 圆角
    enum CornerRadius {
        static let small: CGFloat = 8
        static let medium: CGFloat = 12
        static let large: CGFloat = 16
        static let extraLarge: CGFloat = 24
        static let pill: CGFloat = 9999
    }
    
    // MARK: - 字体大小
    enum FontSize {
        /// 10pt — 极小辅助文字
        static let tiny: CGFloat = 10
        /// 11pt — 微小标签
        static let micro: CGFloat = 11
        /// 12pt — 脚注/标签
        static let caption: CGFloat = 12
        /// 13pt — 小字说明
        static let footnote: CGFloat = 13
        /// 14pt — 辅助正文
        static let small: CGFloat = 14
        /// 16pt — 正文
        static let body: CGFloat = 16
        /// 18pt — 小标题
        static let headline: CGFloat = 18
        /// 20pt — Title3
        static let title3: CGFloat = 20
        /// 22pt — Title 副标题
        static let title: CGFloat = 22
        /// 24pt — Title2
        static let title2: CGFloat = 24
        /// 28pt — Title1
        static let title1: CGFloat = 28
        /// 34pt — 大标题
        static let largeTitle: CGFloat = 34
        /// 36pt — 展示标题
        static let display: CGFloat = 36
        /// 38pt — 超大标题
        static let jumbo: CGFloat = 38
    }
    
    // MARK: - 图标尺寸
    enum IconSize {
        /// 10pt — 极小图标
        static let tiny: CGFloat = 10
        /// 12pt — 微小图标
        static let xs: CGFloat = 12
        /// 14pt — 小图标
        static let sm: CGFloat = 14
        /// 16pt — 标准小图标
        static let md: CGFloat = 16
        /// 18pt — 标准图标
        static let lg: CGFloat = 18
        /// 20pt — 中等图标
        static let xl: CGFloat = 20
        /// 24pt — 大图标
        static let xxl: CGFloat = 24
        /// 28pt — 特大图标
        static let display: CGFloat = 28
        /// 32pt — 展示图标
        static let hero: CGFloat = 32
        /// 36pt — 卡片图标
        static let card: CGFloat = 36
        /// 40pt — 功能图标
        static let feature: CGFloat = 40
        /// 48pt — 大功能图标
        static let jumbo: CGFloat = 48
        /// 56pt — 超大图标
        static let splash: CGFloat = 56
        /// 60pt — 空状态图标
        static let emptyState: CGFloat = 60
        /// 64pt — 特殊展示
        static let showcase: CGFloat = 64
        /// 80pt — 首页大图标
        static let heroLarge: CGFloat = 80
    }
    
    // MARK: - 阴影
    enum Shadow {
        /// 轻微阴影 — 卡片默认
        static let light = ShadowStyle(color: .black.opacity(0.04), radius: 4, y: 1)
        /// 标准阴影 — 卡片悬浮
        static let card = ShadowStyle(color: .black.opacity(0.05), radius: 8, y: 2)
        /// 提升阴影 — 弹窗/浮层
        static let elevated = ShadowStyle(color: .black.opacity(0.08), radius: 12, y: 4)
        /// 强调阴影 — 重要卡片
        static let prominent = ShadowStyle(color: .black.opacity(0.10), radius: 16, y: 6)
    }
    
    // MARK: - 按钮高度
    enum ButtonHeight {
        /// 44pt — 紧凑按钮
        static let compact: CGFloat = 44
        /// 50pt — 标准按钮
        static let standard: CGFloat = 50
        /// 54pt — 大按钮（首页快捷操作）
        static let large: CGFloat = 54
    }
    
    // MARK: - 行间距
    enum LineSpacing {
        /// 紧凑行距
        static let tight: CGFloat = 2
        /// 标准行距
        static let normal: CGFloat = 4
        /// 宽松行距
        static let relaxed: CGFloat = 6
        /// 段落行距
        static let paragraph: CGFloat = 8
    }
    
    // MARK: - Tab 配置
    enum Tab: String, CaseIterable {
        case home = "首页"
        case calendar = "日历"
        case recommend = "推荐"
        case profile = "我的"
        
        var icon: String {
            switch self {
            case .home: return "house.fill"
            case .calendar: return "calendar"
            case .recommend: return "heart.text.square.fill"
            case .profile: return "person.fill"
            }
        }
        
        var selectedIcon: String {
            switch self {
            case .home: return "house.fill"
            case .calendar: return "calendar"
            case .recommend: return "heart.text.square.fill"
            case .profile: return "person.fill"
            }
        }
    }
    
    // MARK: - CloudKit 配置
    enum CloudKit {
        static let containerIdentifier = "iCloud.com.yueshiji.app"
    }
    
    // MARK: - 通知标识符
    enum NotificationIdentifier {
        static let periodReminder = "period_reminder"
        static let ovulationReminder = "ovulation_reminder"
        static let dailyLog = "daily_log"
        static let medicineReminder = "medicine_reminder"
        
        // 经期前提醒
        static let periodBefore2Days = "period_before_2days"
        static let periodBefore1Day = "period_before_1day"
        
        // 经期每日提示
        static let periodDay1 = "period_day_1"
        static let periodDay2 = "period_day_2"
        static let periodDay3 = "period_day_3"
        static let periodDay4 = "period_day_4"
        static let periodDayLast = "period_day_last"
        static let periodEnded = "period_ended"
        
        // 黄体期提醒
        static let lutealPhase = "luteal_phase"
        static let preMenstrualWeek = "pre_menstrual_week"
    }
    
    // MARK: - 通知设置键
    enum NotificationSettingsKey {
        static let isEnabled = "notification_enabled"
        static let periodReminderEnabled = "period_reminder_enabled"
        static let periodDailyEnabled = "period_daily_enabled"
        static let lutealReminderEnabled = "luteal_reminder_enabled"
        static let ovulationReminderEnabled = "ovulation_reminder_enabled"
        static let reminderHour = "reminder_hour"
        static let reminderMinute = "reminder_minute"
    }
}

// MARK: - 阴影样式
struct ShadowStyle {
    let color: Color
    let radius: CGFloat
    let x: CGFloat
    let y: CGFloat
    
    init(color: Color, radius: CGFloat, x: CGFloat = 0, y: CGFloat) {
        self.color = color
        self.radius = radius
        self.x = x
        self.y = y
    }
}

// MARK: - View 扩展：阴影应用
extension View {
    func shadow(_ style: ShadowStyle) -> some View {
        self.shadow(color: style.color, radius: style.radius, x: style.x, y: style.y)
    }
}

// MARK: - 配色方案 Color 扩展
extension Color {
    // MARK: - 主色调
    /// 主色调：柔和粉色
    static let primaryPink = Color(hex: "FFB5C5")
    
    /// 次色调：薰衣草紫
    static let lavender = Color(hex: "C4A7D7")
    
    /// 强调色：珊瑚橙
    static let coralAccent = Color(hex: "FF8A80")
    
    /// 背景色：奶白色
    static let creamBackground = Color(hex: "FFF5F5")
    
    // MARK: - 周期阶段色
    /// 经期红
    static let periodRed = Color(hex: "FF6B6B")
    
    /// 卵泡期绿
    static let follicularGreen = Color(hex: "81C784")
    
    /// 排卵期紫
    static let ovulationPurple = Color(hex: "BA68C8")
    
    /// 黄体期橙
    static let lutealOrange = Color(hex: "FFB74D")
    
    // MARK: - 文字色（自适应暗黑模式）
    /// 主要文字色
    static let textPrimary = Color(light: Color(hex: "333333"), dark: Color(hex: "F0F0F0"))
    
    /// 次要文字色
    static let textSecondary = Color(light: Color(hex: "666666"), dark: Color(hex: "B0B0B0"))
    
    /// 占位文字色
    static let textPlaceholder = Color(light: Color(hex: "999999"), dark: Color(hex: "808080"))
    
    /// 禁用文字色
    static let textDisabled = Color(light: Color(hex: "CCCCCC"), dark: Color(hex: "555555"))
    
    // MARK: - 功能色
    /// 成功色
    static let success = Color(hex: "4CAF50")
    
    /// 警告色
    static let warning = Color(hex: "FFC107")
    
    /// 错误色
    static let error = Color(hex: "F44336")
    
    /// 信息色
    static let info = Color(hex: "2196F3")
    
    // MARK: - 辅助背景色（自适应暗黑模式）
    /// 卡片背景色
    static let cardBackground = Color(light: .white, dark: Color(hex: "1C1C1E"))
    
    /// 分割线颜色
    static let divider = Color(light: Color(hex: "EEEEEE"), dark: Color(hex: "3A3A3C"))
    
    /// 浅灰背景
    static let lightGrayBackground = Color(light: Color(hex: "F5F5F5"), dark: Color(hex: "2C2C2E"))
    
    /// 沙色背景（暖色调页面用）
    static let sandBackground = Color(light: Color(hex: "F5EBE0"), dark: Color(hex: "2C2A28"))
    
    // MARK: - 专属场景色
    /// 冥想/疗愈室深色背景
    static let healingDark = Color(hex: "1A1A2E")
    /// 冥想/疗愈室中色背景
    static let healingMid = Color(hex: "16213E")
    /// 冥想/疗愈室蓝色
    static let healingBlue = Color(hex: "0F3460")
    /// 紫色强调
    static let accentPurple = Color(hex: "6C5CE7")
    /// 浅紫背景
    static let lightPurpleBg = Color(light: Color(hex: "E8E4F8"), dark: Color(hex: "2A2540"))
    /// 暖粉强调
    static let warmPink = Color(hex: "FF8FAB")
    /// 浅粉紫背景
    static let lightPinkPurpleBg = Color(light: Color(hex: "FFF0F5"), dark: Color(hex: "2E2530"))
    /// 中医/褐色
    static let tcmBrown = Color(hex: "A0826D")
    /// 中医/深红
    static let tcmDeepRed = Color(hex: "C75C5C")
    /// 中医/橄榄绿
    static let tcmOlive = Color(hex: "7B8B6F")
    /// 中医/浅红背景
    static let tcmLightRedBg = Color(light: Color(hex: "F8E8E8"), dark: Color(hex: "2E2525"))
    /// 中医/浅绿背景
    static let tcmLightGreenBg = Color(light: Color(hex: "EBF0E8"), dark: Color(hex: "252E25"))
    /// 金色（成就/徽章）
    static let goldAccent = Color(hex: "FFD700")
    
    // MARK: - 渐变色
    /// 主渐变色（粉紫）
    static var primaryGradient: LinearGradient {
        LinearGradient(
            colors: [.primaryPink, .lavender],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
    
    /// 温暖渐变色（粉橙）
    static var warmGradient: LinearGradient {
        LinearGradient(
            colors: [.primaryPink, .coralAccent],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
    
    /// 经期渐变色
    static var periodGradient: LinearGradient {
        LinearGradient(
            colors: [.periodRed.opacity(0.8), .periodRed],
            startPoint: .top,
            endPoint: .bottom
        )
    }
    
    /// 激励卡片渐变 — 粉紫
    static var motivationalPinkPurple: LinearGradient {
        LinearGradient(colors: [.primaryPink, .lavender], startPoint: .topLeading, endPoint: .bottomTrailing)
    }
    
    /// 激励卡片渐变 — 粉橙
    static var motivationalPinkOrange: LinearGradient {
        LinearGradient(colors: [.primaryPink, .lutealOrange], startPoint: .topLeading, endPoint: .bottomTrailing)
    }
    
    /// 激励卡片渐变 — 珊瑚紫
    static var motivationalCoralPurple: LinearGradient {
        LinearGradient(colors: [.coralAccent, .ovulationPurple], startPoint: .topLeading, endPoint: .bottomTrailing)
    }
    
    /// 激励卡片渐变 — 紫绿
    static var motivationalPurpleGreen: LinearGradient {
        LinearGradient(colors: [.lavender, .follicularGreen], startPoint: .topLeading, endPoint: .bottomTrailing)
    }
    
    /// 激励卡片渐变 — 橙粉
    static var motivationalOrangePink: LinearGradient {
        LinearGradient(colors: [.lutealOrange, .primaryPink], startPoint: .topLeading, endPoint: .bottomTrailing)
    }
    
    /// 激励卡片渐变 — 绿紫
    static var motivationalGreenPurple: LinearGradient {
        LinearGradient(colors: [.follicularGreen, .lavender], startPoint: .topLeading, endPoint: .bottomTrailing)
    }
    
    /// 激励卡片渐变 — 紫珊瑚
    static var motivationalPurpleCoral: LinearGradient {
        LinearGradient(colors: [.ovulationPurple, .coralAccent], startPoint: .topLeading, endPoint: .bottomTrailing)
    }
    
    /// 音乐播放器暗色渐变
    static var musicDarkGradient: LinearGradient {
        LinearGradient(colors: [.healingDark, .healingBlue], startPoint: .top, endPoint: .bottom)
    }
    
    /// 疗愈室背景渐变
    static var healingBackgroundGradient: LinearGradient {
        LinearGradient(colors: [.creamBackground, .lightPinkPurpleBg, .lightPurpleBg], startPoint: .top, endPoint: .bottom)
    }
}

// MARK: - 十六进制颜色初始化 + 暗黑模式自适应
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
    
    /// 根据 light/dark 模式自适应颜色
    init(light: Color, dark: Color) {
        self.init(uiColor: UIColor { traitCollection in
            switch traitCollection.userInterfaceStyle {
            case .dark: return UIColor(dark)
            default: return UIColor(light)
            }
        })
    }
}
