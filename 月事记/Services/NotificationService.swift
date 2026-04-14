import Foundation
import UserNotifications

/// 通知服务
/// 负责管理应用的本地通知
class NotificationService {
    
    /// 单例实例
    static let shared = NotificationService()
    
    /// 通知中心
    private let center = UNUserNotificationCenter.current()
    
    /// 默认提醒时间
    private var reminderHour: Int {
        let defaults = UserDefaults.standard
        if defaults.object(forKey: AppConstants.NotificationSettingsKey.reminderHour) == nil {
            return 8
        } else {
            return defaults.integer(forKey: AppConstants.NotificationSettingsKey.reminderHour)
        }
    }
    
    private var reminderMinute: Int {
        UserDefaults.standard.integer(forKey: AppConstants.NotificationSettingsKey.reminderMinute)
    }
    
    private init() {}
    
    // MARK: - 权限管理
    
    /// 请求通知权限
    func requestAuthorization() async -> Bool {
        do {
            let granted = try await center.requestAuthorization(options: [.alert, .badge, .sound])
            return granted
        } catch {
            print("通知权限请求失败: \(error)")
            return false
        }
    }
    
    /// 检查通知权限状态
    func checkAuthorizationStatus() async -> UNAuthorizationStatus {
        let settings = await center.notificationSettings()
        return settings.authorizationStatus
    }
    
    // MARK: - 通知内容模板
    
    /// 通知模板枚举
    enum NotificationTemplate {
        /// 经期前2天
        case periodBefore2Days
        /// 经期前1天
        case periodBefore1Day
        /// 经期第1天
        case periodDay1
        /// 经期第2天
        case periodDay2
        /// 经期第3天
        case periodDay3
        /// 经期第4天
        case periodDay4
        /// 经期最后一天
        case periodDayLast
        /// 经期结束后第1天
        case periodEnded
        /// 黄体期开始
        case lutealPhase
        /// 经前一周
        case preMenstrualWeek
        /// 排卵期
        case ovulation
        
        var title: String {
            switch self {
            case .periodBefore2Days:
                return "经期快到啦~ 🎒"
            case .periodBefore1Day:
                return "明天就是经期了 🍰"
            case .periodDay1:
                return "经期第一天 🌡️"
            case .periodDay2:
                return "注意补铁哦 💧"
            case .periodDay3:
                return "记得勤换卫生巾 🔄"
            case .periodDay4:
                return "快要结束啦 ✨"
            case .periodDayLast:
                return "经期要结束啦 🌸"
            case .periodEnded:
                return "经期结束，恢复时间 🌱"
            case .lutealPhase:
                return "进入黄体期 🧘"
            case .preMenstrualWeek:
                return "经前调理期 🍫"
            case .ovulation:
                return "排卵期到了 ⭐"
            }
        }
        
        var body: String {
            switch self {
            case .periodBefore2Days:
                return "还有2天就要来月经啦~ 记得在包里备好卫生巾和暖宫贴哦！提前准备，安心无忧~"
            case .periodBefore1Day:
                return "今天可以吃点甜点犒劳自己，保持好心情。建议做做深呼吸或轻柔瑜伽，迎接明天~"
            case .periodDay1:
                return "今天是经期第一天，注意保暖，不要吃冷饮哦！建议喝点红糖姜茶，好好照顾自己~"
            case .periodDay2:
                return "今天经量可能较大，建议使用420mm卫生巾。多吃点黑木耳、菠菜等补铁食物~"
            case .periodDay3:
                return "每4-6小时更换一次卫生巾是最好的~注意保持清洁卫生，让自己舒舒服服的！"
            case .periodDay4:
                return "经量快要减少了，可以换用280mm的卫生巾啦~ 再坚持一下就好了！"
            case .periodDayLast:
                return "经期即将结束！记得打开月事记记录一下哦~ 接下来注意补充营养，让身体恢复元气！"
            case .periodEnded:
                return "经期结束啦！接下来是身体恢复的好时机，多吃些富含铁和蛋白质的食物吧~"
            case .lutealPhase:
                return "你现在处于黄体期，可能会有点情绪波动，这是正常的~ 试试瑜伽或深呼吸来放松吧！"
            case .preMenstrualWeek:
                return "还有一周左右来月经~ 这段时间可以吃点巧克力、坚果，注意调节情绪，对自己温柔一点哦~"
            case .ovulation:
                return "今天是排卵期，身体状态最佳！适合运动和社交~ 精力充沛的你最棒了！"
            }
        }
        
        var identifier: String {
            switch self {
            case .periodBefore2Days:
                return AppConstants.NotificationIdentifier.periodBefore2Days
            case .periodBefore1Day:
                return AppConstants.NotificationIdentifier.periodBefore1Day
            case .periodDay1:
                return AppConstants.NotificationIdentifier.periodDay1
            case .periodDay2:
                return AppConstants.NotificationIdentifier.periodDay2
            case .periodDay3:
                return AppConstants.NotificationIdentifier.periodDay3
            case .periodDay4:
                return AppConstants.NotificationIdentifier.periodDay4
            case .periodDayLast:
                return AppConstants.NotificationIdentifier.periodDayLast
            case .periodEnded:
                return AppConstants.NotificationIdentifier.periodEnded
            case .lutealPhase:
                return AppConstants.NotificationIdentifier.lutealPhase
            case .preMenstrualWeek:
                return AppConstants.NotificationIdentifier.preMenstrualWeek
            case .ovulation:
                return AppConstants.NotificationIdentifier.ovulationReminder
            }
        }
    }
    
    // MARK: - 通知调度
    
    /// 根据用户周期数据调度所有通知
    /// - Parameter profile: 用户档案
    func scheduleAllNotifications(profile: UserProfile) {
        // 检查是否启用通知
        guard UserDefaults.standard.bool(forKey: AppConstants.NotificationSettingsKey.isEnabled) else {
            return
        }
        
        guard let lastPeriodDate = profile.lastPeriodDate else {
            return
        }
        
        let cycleLength = profile.cycleLength
        let periodLength = profile.periodLength
        
        // 预测下次经期
        let nextPeriodDate = CycleCalculator.predictNextPeriodDate(
            lastPeriodDate: lastPeriodDate,
            cycleLength: cycleLength
        )
        
        // 调度经期前提醒
        if UserDefaults.standard.bool(forKey: AppConstants.NotificationSettingsKey.periodReminderEnabled) {
            schedulePeriodBeforeReminders(nextPeriodDate: nextPeriodDate)
        }
        
        // 调度经期每日提醒
        if UserDefaults.standard.bool(forKey: AppConstants.NotificationSettingsKey.periodDailyEnabled) {
            schedulePeriodDailyReminders(nextPeriodDate: nextPeriodDate, periodLength: periodLength)
        }
        
        // 调度排卵期提醒
        if UserDefaults.standard.bool(forKey: AppConstants.NotificationSettingsKey.ovulationReminderEnabled) {
            let ovulationDate = CycleCalculator.ovulationDate(
                lastPeriodDate: lastPeriodDate,
                cycleLength: cycleLength
            )
            scheduleOvulationReminder(date: ovulationDate)
        }
        
        // 调度黄体期提醒
        if UserDefaults.standard.bool(forKey: AppConstants.NotificationSettingsKey.lutealReminderEnabled) {
            scheduleLutealReminders(
                nextPeriodDate: nextPeriodDate,
                lastPeriodDate: lastPeriodDate,
                cycleLength: cycleLength,
                periodLength: periodLength
            )
        }
        
        // 调度每日打卡提醒
        if profile.enableLifestylePush {
            scheduleDailyCheckInReminder(at: profile.dailyCheckInTime)
            
            // 调度早安晚安励志推送
            scheduleMorningMotivation(profile: profile)
            scheduleEveningMotivation(profile: profile)
        }
    }
    
    /// 调度经期前提醒（经期前1-2天）
    private func schedulePeriodBeforeReminders(nextPeriodDate: Date) {
        // 经期前2天
        let twoDaysBefore = nextPeriodDate.addDays(-2)
        scheduleNotification(
            template: .periodBefore2Days,
            date: twoDaysBefore,
            uniqueSuffix: nextPeriodDate.dateString
        )
        
        // 经期前1天
        let oneDayBefore = nextPeriodDate.addDays(-1)
        scheduleNotification(
            template: .periodBefore1Day,
            date: oneDayBefore,
            uniqueSuffix: nextPeriodDate.dateString
        )
    }
    
    /// 调度经期期间每日提醒
    private func schedulePeriodDailyReminders(nextPeriodDate: Date, periodLength: Int) {
        // 经期第1天
        scheduleNotification(
            template: .periodDay1,
            date: nextPeriodDate,
            uniqueSuffix: nextPeriodDate.dateString
        )
        
        // 经期第2天
        if periodLength >= 2 {
            scheduleNotification(
                template: .periodDay2,
                date: nextPeriodDate.addDays(1),
                uniqueSuffix: nextPeriodDate.dateString
            )
        }
        
        // 经期第3天
        if periodLength >= 3 {
            scheduleNotification(
                template: .periodDay3,
                date: nextPeriodDate.addDays(2),
                uniqueSuffix: nextPeriodDate.dateString
            )
        }
        
        // 经期第4天（假设经期5天，在第4天提示快要结束）
        if periodLength >= 5 {
            scheduleNotification(
                template: .periodDay4,
                date: nextPeriodDate.addDays(3),
                uniqueSuffix: nextPeriodDate.dateString
            )
        }
        
        // 经期最后一天
        if periodLength >= 2 {
            scheduleNotification(
                template: .periodDayLast,
                date: nextPeriodDate.addDays(periodLength - 1),
                uniqueSuffix: nextPeriodDate.dateString
            )
        }
        
        // 经期结束后第1天
        scheduleNotification(
            template: .periodEnded,
            date: nextPeriodDate.addDays(periodLength),
            uniqueSuffix: nextPeriodDate.dateString
        )
    }
    
    /// 调度排卵期提醒
    /// - Parameter date: 预计排卵日期
    func scheduleOvulationReminder(date: Date) {
        // 只调度未来的通知
        guard date > Date() else { return }
        
        scheduleNotification(
            template: .ovulation,
            date: date,
            uniqueSuffix: date.dateString
        )
    }
    
    /// 调度黄体期相关提醒
    private func scheduleLutealReminders(
        nextPeriodDate: Date,
        lastPeriodDate: Date,
        cycleLength: Int,
        periodLength: Int
    ) {
        // 计算排卵日（下次经期前14天）
        let ovulationDate = nextPeriodDate.addDays(-14)
        
        // 黄体期开始（排卵后第3天，排卵期结束后）
        let lutealStart = ovulationDate.addDays(3)
        if lutealStart > Date() {
            scheduleNotification(
                template: .lutealPhase,
                date: lutealStart,
                uniqueSuffix: nextPeriodDate.dateString
            )
        }
        
        // 经前一周
        let preMenstrualDate = nextPeriodDate.addDays(-7)
        if preMenstrualDate > Date() {
            scheduleNotification(
                template: .preMenstrualWeek,
                date: preMenstrualDate,
                uniqueSuffix: nextPeriodDate.dateString
            )
        }
    }
    
    /// 创建并调度通知
    private func scheduleNotification(
        template: NotificationTemplate,
        date: Date,
        uniqueSuffix: String
    ) {
        // 只调度未来的通知
        guard date > Date() else { return }
        
        let content = UNMutableNotificationContent()
        content.title = template.title
        content.body = template.body
        content.sound = .default
        content.badge = 1
        
        // 设置触发时间
        var dateComponents = Calendar.current.dateComponents([.year, .month, .day], from: date)
        dateComponents.hour = reminderHour
        dateComponents.minute = reminderMinute
        
        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: false)
        
        let identifier = "\(template.identifier)_\(uniqueSuffix)"
        let request = UNNotificationRequest(
            identifier: identifier,
            content: content,
            trigger: trigger
        )
        
        center.add(request) { error in
            if let error = error {
                print("设置通知失败[\(template.identifier)]: \(error)")
            }
        }
    }
    
    // MARK: - 通知管理
    
    /// 清除所有已调度的通知
    func cancelAllNotifications() {
        center.removeAllPendingNotificationRequests()
    }
    
    /// 重新调度通知（经期记录更新后调用）
    /// - Parameter profile: 用户档案
    func rescheduleNotifications(profile: UserProfile) {
        // 先清除旧通知
        cancelAllNotifications()
        
        // 重新调度
        scheduleAllNotifications(profile: profile)
    }
    
    /// 取消指定类型的所有通知
    /// - Parameter prefix: 通知标识符前缀
    func cancelNotifications(withPrefix prefix: String) {
        center.getPendingNotificationRequests { requests in
            let identifiers = requests
                .filter { $0.identifier.hasPrefix(prefix) }
                .map { $0.identifier }
            
            self.center.removePendingNotificationRequests(withIdentifiers: identifiers)
        }
    }
    
    /// 获取所有待发送的通知
    func getPendingNotifications() async -> [UNNotificationRequest] {
        return await center.pendingNotificationRequests()
    }
    
    /// 清除应用角标
    func clearBadge() {
        UNUserNotificationCenter.current().setBadgeCount(0) { error in
            if let error = error {
                print("清除角标失败: \(error)")
            }
        }
    }
    
    // MARK: - App 启动初始化
    
    /// 初始化通知服务（App 启动时调用）
    func initialize() async {
        // 设置默认值（如果还没有设置过）
        setDefaultSettingsIfNeeded()
        
        // 请求权限
        let granted = await requestAuthorization()
        if granted {
            print("通知权限已获取")
        }
    }
    
    /// 设置默认通知设置
    private func setDefaultSettingsIfNeeded() {
        let defaults = UserDefaults.standard
        
        // 如果没有设置过，使用默认值
        if !defaults.bool(forKey: "notification_settings_initialized") {
            defaults.set(true, forKey: AppConstants.NotificationSettingsKey.isEnabled)
            defaults.set(true, forKey: AppConstants.NotificationSettingsKey.periodReminderEnabled)
            defaults.set(true, forKey: AppConstants.NotificationSettingsKey.periodDailyEnabled)
            defaults.set(true, forKey: AppConstants.NotificationSettingsKey.lutealReminderEnabled)
            defaults.set(true, forKey: AppConstants.NotificationSettingsKey.ovulationReminderEnabled)
            defaults.set(8, forKey: AppConstants.NotificationSettingsKey.reminderHour)
            defaults.set(0, forKey: AppConstants.NotificationSettingsKey.reminderMinute)
            defaults.set(true, forKey: "notification_settings_initialized")
        }
    }
    
    // MARK: - 兼容旧方法
    
    /// 设置经期即将开始提醒（兼容旧API）
    func schedulePeriodReminder(date: Date, daysBefore: Int = 2) {
        let reminderDate = date.addDays(-daysBefore)
        
        let content = UNMutableNotificationContent()
        content.title = "经期提醒"
        content.body = "根据您的周期记录，月经预计将在\(daysBefore)天后到来，请做好准备~"
        content.sound = .default
        content.badge = 1
        
        let components = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: reminderDate)
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
        
        let request = UNNotificationRequest(
            identifier: "\(AppConstants.NotificationIdentifier.periodReminder)_\(date.dateString)",
            content: content,
            trigger: trigger
        )
        
        center.add(request) { error in
            if let error = error {
                print("设置经期提醒失败: \(error)")
            }
        }
    }
    
    /// 设置每日记录提醒（兼容旧API）
    func scheduleDailyLogReminder(hour: Int = 21, minute: Int = 0) {
        let content = UNMutableNotificationContent()
        content.title = "今日记录"
        content.body = "记得记录今天的心情和身体状况哦~"
        content.sound = .default
        
        var components = DateComponents()
        components.hour = hour
        components.minute = minute
        
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
        
        let request = UNNotificationRequest(
            identifier: AppConstants.NotificationIdentifier.dailyLog,
            content: content,
            trigger: trigger
        )
        
        center.add(request) { error in
            if let error = error {
                print("设置每日记录提醒失败: \(error)")
            }
        }
    }
    
    // MARK: - 每日打卡提醒
    
    /// 设置每日打卡提醒
    /// - Parameters:
    ///   - hour: 提醒小时（默认18点）
    ///   - minute: 提醒分钟（默认0分）
    func scheduleDailyCheckInReminder(hour: Int = 18, minute: Int = 0) {
        let content = UNMutableNotificationContent()
        content.title = "来记录今天的生活吧~"
        content.body = "今天过得怎么样呀？花几秒钟打个卡，记录你的一天~"
        content.sound = .default
        content.badge = 1
        
        var components = DateComponents()
        components.hour = hour
        components.minute = minute
        
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
        
        let request = UNNotificationRequest(
            identifier: "daily_check_in_reminder",
            content: content,
            trigger: trigger
        )
        
        center.add(request) { error in
            if let error = error {
                print("设置每日打卡提醒失败: \(error)")
            }
        }
    }
    
    /// 根据用户设置的时间设置打卡提醒
    /// - Parameter checkInTime: 用户设置的打卡提醒时间
    func scheduleDailyCheckInReminder(at checkInTime: Date) {
        let calendar = Calendar.current
        let hour = calendar.component(.hour, from: checkInTime)
        let minute = calendar.component(.minute, from: checkInTime)
        scheduleDailyCheckInReminder(hour: hour, minute: minute)
    }
    
    /// 取消每日打卡提醒
    func cancelDailyCheckInReminder() {
        center.removePendingNotificationRequests(withIdentifiers: ["daily_check_in_reminder"])
    }
    
    // MARK: - 早安晚安励志推送
    
    /// 设置早安励志推送
    /// - Parameter profile: 用户档案
    func scheduleMorningMotivation(profile: UserProfile) {
        // 先取消旧的早安推送
        center.removePendingNotificationRequests(withIdentifiers: ["morning_motivation"])
        
        // 获取随机早安语录
        let quote = MotivationalQuotes.randomQuote(category: .morning)
        
        let content = UNMutableNotificationContent()
        content.title = "早安~ 新的一天开始啦 ☀️"
        content.body = quote.text
        content.sound = .default
        content.badge = 1
        
        // 从用户设置的时间获取小时和分钟
        let calendar = Calendar.current
        let hour = calendar.component(.hour, from: profile.morningPushTime)
        let minute = calendar.component(.minute, from: profile.morningPushTime)
        
        var components = DateComponents()
        components.hour = hour
        components.minute = minute
        
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
        
        let request = UNNotificationRequest(
            identifier: "morning_motivation",
            content: content,
            trigger: trigger
        )
        
        center.add(request) { error in
            if let error = error {
                print("设置早安推送失败: \(error)")
            }
        }
    }
    
    /// 设置晚安励志推送
    /// - Parameter profile: 用户档案
    func scheduleEveningMotivation(profile: UserProfile) {
        // 先取消旧的晚安推送
        center.removePendingNotificationRequests(withIdentifiers: ["evening_motivation"])
        
        // 获取随机晚安语录
        let quote = MotivationalQuotes.randomQuote(category: .evening)
        
        let content = UNMutableNotificationContent()
        content.title = "晚安~ 今天辛苦了 🌙"
        content.body = quote.text + " 记得来打卡记录今天哦~"
        content.sound = .default
        content.badge = 1
        
        // 从用户设置的时间获取小时和分钟
        let calendar = Calendar.current
        let hour = calendar.component(.hour, from: profile.eveningPushTime)
        let minute = calendar.component(.minute, from: profile.eveningPushTime)
        
        var components = DateComponents()
        components.hour = hour
        components.minute = minute
        
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
        
        let request = UNNotificationRequest(
            identifier: "evening_motivation",
            content: content,
            trigger: trigger
        )
        
        center.add(request) { error in
            if let error = error {
                print("设置晚安推送失败: \(error)")
            }
        }
    }
    
    /// 取消早安晚安励志推送
    func cancelMotivationReminders() {
        center.removePendingNotificationRequests(withIdentifiers: ["morning_motivation", "evening_motivation"])
    }
}
