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
        static let caption: CGFloat = 12
        static let body: CGFloat = 16
        static let title3: CGFloat = 20
        static let title2: CGFloat = 24
        static let title1: CGFloat = 28
        static let largeTitle: CGFloat = 34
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
    
    // MARK: - 文字色
    /// 主要文字色
    static let textPrimary = Color(hex: "333333")
    
    /// 次要文字色
    static let textSecondary = Color(hex: "666666")
    
    /// 占位文字色
    static let textPlaceholder = Color(hex: "999999")
    
    /// 禁用文字色
    static let textDisabled = Color(hex: "CCCCCC")
    
    // MARK: - 功能色
    /// 成功色
    static let success = Color(hex: "4CAF50")
    
    /// 警告色
    static let warning = Color(hex: "FFC107")
    
    /// 错误色
    static let error = Color(hex: "F44336")
    
    /// 信息色
    static let info = Color(hex: "2196F3")
    
    // MARK: - 辅助背景色
    /// 卡片背景色
    static let cardBackground = Color.white
    
    /// 分割线颜色
    static let divider = Color(hex: "EEEEEE")
    
    /// 浅灰背景
    static let lightGrayBackground = Color(hex: "F5F5F5")
    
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
}

// MARK: - 十六进制颜色初始化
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
}
