import SwiftUI

// MARK: - Date 扩展
extension Date {
    
    /// 获取年份
    var year: Int {
        Calendar.current.component(.year, from: self)
    }
    
    /// 获取月份
    var month: Int {
        Calendar.current.component(.month, from: self)
    }
    
    /// 获取日
    var day: Int {
        Calendar.current.component(.day, from: self)
    }
    
    /// 获取星期几（1=周日，2=周一，...，7=周六）
    var weekday: Int {
        Calendar.current.component(.weekday, from: self)
    }
    
    /// 获取中文星期几
    var weekdayString: String {
        let weekdays = ["周日", "周一", "周二", "周三", "周四", "周五", "周六"]
        return weekdays[weekday - 1]
    }
    
    /// 是否是今天
    var isToday: Bool {
        Calendar.current.isDateInToday(self)
    }
    
    /// 是否是昨天
    var isYesterday: Bool {
        Calendar.current.isDateInYesterday(self)
    }
    
    /// 是否是明天
    var isTomorrow: Bool {
        Calendar.current.isDateInTomorrow(self)
    }
    
    /// 是否是周末
    var isWeekend: Bool {
        Calendar.current.isDateInWeekend(self)
    }
    
    /// 一天的开始（00:00:00）
    var startOfDay: Date {
        Calendar.current.startOfDay(for: self)
    }
    
    /// 一天的结束（23:59:59）
    var endOfDay: Date {
        var components = DateComponents()
        components.day = 1
        components.second = -1
        return Calendar.current.date(byAdding: components, to: startOfDay) ?? self
    }
    
    /// 当月第一天
    var startOfMonth: Date {
        let components = Calendar.current.dateComponents([.year, .month], from: self)
        return Calendar.current.date(from: components) ?? self
    }
    
    /// 当月最后一天
    var endOfMonth: Date {
        var components = DateComponents()
        components.month = 1
        components.day = -1
        return Calendar.current.date(byAdding: components, to: startOfMonth) ?? self
    }
    
    /// 当月天数
    var daysInMonth: Int {
        Calendar.current.range(of: .day, in: .month, for: self)?.count ?? 30
    }
    
    /// 添加天数
    func addDays(_ days: Int) -> Date {
        Calendar.current.date(byAdding: .day, value: days, to: self) ?? self
    }
    
    /// 添加月数
    func addMonths(_ months: Int) -> Date {
        Calendar.current.date(byAdding: .month, value: months, to: self) ?? self
    }
    
    /// 计算与另一日期的天数差
    func daysBetween(_ date: Date) -> Int {
        let calendar = Calendar.current
        let components = calendar.dateComponents([.day], from: self.startOfDay, to: date.startOfDay)
        return components.day ?? 0
    }
    
    /// 是否与另一日期在同一天
    func isSameDay(as date: Date) -> Bool {
        Calendar.current.isDate(self, inSameDayAs: date)
    }
    
    /// 是否与另一日期在同一月
    func isSameMonth(as date: Date) -> Bool {
        let calendar = Calendar.current
        return calendar.component(.year, from: self) == calendar.component(.year, from: date) &&
               calendar.component(.month, from: self) == calendar.component(.month, from: date)
    }
    
    // MARK: - 格式化方法
    
    /// 格式化为 "yyyy-MM-dd"
    var dateString: String {
        formatted(format: "yyyy-MM-dd")
    }
    
    /// 格式化为 "MM月dd日"
    var shortDateString: String {
        formatted(format: "MM月dd日")
    }
    
    /// 格式化为 "yyyy年MM月dd日"
    var fullDateString: String {
        formatted(format: "yyyy年MM月dd日")
    }
    
    /// 格式化为 "MM月dd日 HH:mm"
    var dateTimeString: String {
        formatted(format: "MM月dd日 HH:mm")
    }
    
    /// 格式化为 "HH:mm"
    var timeString: String {
        formatted(format: "HH:mm")
    }
    
    /// 格式化为 "yyyy年MM月"
    var monthString: String {
        formatted(format: "yyyy年MM月")
    }
    
    /// 自定义格式化
    func formatted(format: String) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = format
        formatter.locale = Locale(identifier: "zh_CN")
        return formatter.string(from: self)
    }
    
    /// 相对时间描述（如：刚刚、5分钟前、昨天）
    var relativeTimeString: String {
        if isToday {
            let interval = Date().timeIntervalSince(self)
            if interval < 60 {
                return "刚刚"
            } else if interval < 3600 {
                return "\(Int(interval / 60))分钟前"
            } else {
                return "\(Int(interval / 3600))小时前"
            }
        } else if isYesterday {
            return "昨天"
        } else if daysBetween(Date()) < 7 {
            return weekdayString
        } else {
            return shortDateString
        }
    }
}

// MARK: - View 扩展
extension View {
    
    /// 应用主题卡片样式（自适应深色模式）
    func cardStyle(padding: CGFloat = AppConstants.Spacing.md) -> some View {
        self
            .padding(padding)
            .background(Color.cardBackground)
            .cornerRadius(AppConstants.CornerRadius.large)
            .shadow(AppConstants.Shadow.card)
    }
    
    /// 应用统一阴影样式
    func standardShadow() -> some View {
        self.shadow(AppConstants.Shadow.card)
    }
    
    /// 应用圆角边框
    func roundedBorder(color: Color = .divider, radius: CGFloat = AppConstants.CornerRadius.medium) -> some View {
        self
            .overlay(
                RoundedRectangle(cornerRadius: radius)
                    .stroke(color, lineWidth: 1)
            )
    }
    
    /// 应用主题按钮样式
    func primaryButtonStyle() -> some View {
        self
            .font(.system(size: AppConstants.FontSize.body, weight: .semibold))
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .frame(height: AppConstants.ButtonHeight.standard)
            .background(Color.primaryGradient)
            .cornerRadius(AppConstants.CornerRadius.large)
    }
    
    /// 应用次要按钮样式
    func secondaryButtonStyle() -> some View {
        self
            .font(.system(size: AppConstants.FontSize.body, weight: .medium))
            .foregroundColor(.primaryPink)
            .frame(maxWidth: .infinity)
            .frame(height: AppConstants.ButtonHeight.standard)
            .background(Color.primaryPink.opacity(0.1))
            .cornerRadius(AppConstants.CornerRadius.large)
    }
    
    /// 应用胶囊标签样式
    func capsuleTagStyle(backgroundColor: Color = .primaryPink.opacity(0.1), textColor: Color = .primaryPink) -> some View {
        self
            .font(.system(size: AppConstants.FontSize.caption))
            .foregroundColor(textColor)
            .padding(.horizontal, AppConstants.Spacing.sm)
            .padding(.vertical, AppConstants.Spacing.xs)
            .background(backgroundColor)
            .clipShape(Capsule())
    }
    
    /// 条件修饰符
    @ViewBuilder
    func `if`<Content: View>(_ condition: Bool, transform: (Self) -> Content) -> some View {
        if condition {
            transform(self)
        } else {
            self
        }
    }
    
    /// 隐藏键盘
    func hideKeyboard() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }
    
    /// 添加点击隐藏键盘
    func dismissKeyboardOnTap() -> some View {
        self.onTapGesture {
            hideKeyboard()
        }
    }
    
    /// 读取视图尺寸
    func readSize(onChange: @escaping (CGSize) -> Void) -> some View {
        background(
            GeometryReader { geometry in
                Color.clear
                    .preference(key: SizePreferenceKey.self, value: geometry.size)
            }
        )
        .onPreferenceChange(SizePreferenceKey.self, perform: onChange)
    }
}

// MARK: - PreferenceKey
struct SizePreferenceKey: PreferenceKey {
    static var defaultValue: CGSize = .zero
    static func reduce(value: inout CGSize, nextValue: () -> CGSize) {
        value = nextValue()
    }
}

// MARK: - String 扩展
extension String {
    
    /// 是否为空或只有空白字符
    var isBlank: Bool {
        trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
    
    /// 去除首尾空白
    var trimmed: String {
        trimmingCharacters(in: .whitespacesAndNewlines)
    }
}

// MARK: - Double 扩展
extension Double {
    
    /// 保留指定小数位
    func rounded(toPlaces places: Int) -> Double {
        let divisor = pow(10.0, Double(places))
        return (self * divisor).rounded() / divisor
    }
    
    /// 格式化为字符串
    func toString(decimalPlaces: Int = 1) -> String {
        String(format: "%.\(decimalPlaces)f", self)
    }
}

// MARK: - Array 扩展
extension Array {
    
    /// 安全下标访问
    subscript(safe index: Index) -> Element? {
        return indices.contains(index) ? self[index] : nil
    }
}

// MARK: - Optional 扩展
extension Optional where Wrapped == String {
    
    /// 如果为 nil 或空则返回 true
    var isNilOrEmpty: Bool {
        return self?.isEmpty ?? true
    }
}

// MARK: - Haptic 反馈管理
enum HapticManager {
    
    /// 轻触反馈
    static func lightImpact() {
        let generator = UIImpactFeedbackGenerator(style: .light)
        generator.impactOccurred()
    }
    
    /// 中等触反馈
    static func mediumImpact() {
        let generator = UIImpactFeedbackGenerator(style: .medium)
        generator.impactOccurred()
    }
    
    /// 重触反馈
    static func heavyImpact() {
        let generator = UIImpactFeedbackGenerator(style: .heavy)
        generator.impactOccurred()
    }
    
    /// 成功反馈
    static func success() {
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)
    }
    
    /// 警告反馈
    static func warning() {
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.warning)
    }
    
    /// 错误反馈
    static func error() {
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.error)
    }
    
    /// 选择反馈
    static func selection() {
        let generator = UISelectionFeedbackGenerator()
        generator.selectionChanged()
    }
}

// MARK: - 空状态视图组件
struct EmptyStateView: View {
    let icon: String
    let title: String
    let message: String
    var actionTitle: String? = nil
    var action: (() -> Void)? = nil
    
    var body: some View {
        VStack(spacing: AppConstants.Spacing.md) {
            Image(systemName: icon)
                .font(.system(size: AppConstants.IconSize.emptyState))
                .foregroundStyle(
                    LinearGradient(
                        colors: [.primaryPink.opacity(0.6), .lavender.opacity(0.6)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            
            Text(title)
                .font(.system(size: AppConstants.FontSize.body, weight: .medium))
                .foregroundColor(.textSecondary)
                .multilineTextAlignment(.center)
            
            Text(message)
                .font(.system(size: AppConstants.FontSize.caption))
                .foregroundColor(.textPlaceholder)
                .multilineTextAlignment(.center)
            
            if let actionTitle = actionTitle, let action = action {
                Button(action: action) {
                    Text(actionTitle)
                        .font(.system(size: AppConstants.FontSize.body, weight: .medium))
                        .foregroundColor(.white)
                        .padding(.horizontal, AppConstants.Spacing.lg)
                        .padding(.vertical, AppConstants.Spacing.sm)
                        .background(Color.primaryGradient)
                        .cornerRadius(AppConstants.CornerRadius.large)
                }
                .padding(.top, AppConstants.Spacing.sm)
            }
        }
        .padding(AppConstants.Spacing.xl)
    }
}
