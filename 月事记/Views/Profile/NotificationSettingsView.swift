import SwiftUI
import SwiftData
import UserNotifications

/// 通知设置视图
struct NotificationSettingsView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var profiles: [UserProfile]
    
    // MARK: - 通知开关设置
    @AppStorage(AppConstants.NotificationSettingsKey.isEnabled)
    private var isNotificationEnabled = true
    
    @AppStorage(AppConstants.NotificationSettingsKey.periodReminderEnabled)
    private var isPeriodReminderEnabled = true
    
    @AppStorage(AppConstants.NotificationSettingsKey.periodDailyEnabled)
    private var isPeriodDailyEnabled = true
    
    @AppStorage(AppConstants.NotificationSettingsKey.lutealReminderEnabled)
    private var isLutealReminderEnabled = true
    
    @AppStorage(AppConstants.NotificationSettingsKey.ovulationReminderEnabled)
    private var isOvulationReminderEnabled = true
    
    @AppStorage(AppConstants.NotificationSettingsKey.reminderHour)
    private var reminderHour = 8
    
    @AppStorage(AppConstants.NotificationSettingsKey.reminderMinute)
    private var reminderMinute = 0
    
    // MARK: - 状态
    @State private var authorizationStatus: UNAuthorizationStatus = .notDetermined
    @State private var showingTimePicker = false
    @State private var selectedTime = Date()
    @State private var showingPreview = false
    @State private var previewTemplate: NotificationService.NotificationTemplate?
    
    private var userProfile: UserProfile? {
        profiles.first
    }
    
    private var reminderTime: Date {
        var components = DateComponents()
        components.hour = reminderHour
        components.minute = reminderMinute
        return Calendar.current.date(from: components) ?? Date()
    }
    
    var body: some View {
        List {
            // 权限状态区域
            authorizationSection
            
            // 总开关
            mainToggleSection
            
            if isNotificationEnabled && authorizationStatus == .authorized {
                // 分类开关
                categorySection
                
                // 提醒时间设置
                timeSection
                
                // 通知预览
                previewSection
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle("通知设置")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            checkAuthorizationStatus()
            updateSelectedTime()
        }
        .onChange(of: isNotificationEnabled) { _, _ in
            rescheduleNotifications()
        }
        .onChange(of: isPeriodReminderEnabled) { _, _ in
            rescheduleNotifications()
        }
        .onChange(of: isPeriodDailyEnabled) { _, _ in
            rescheduleNotifications()
        }
        .onChange(of: isLutealReminderEnabled) { _, _ in
            rescheduleNotifications()
        }
        .onChange(of: isOvulationReminderEnabled) { _, _ in
            rescheduleNotifications()
        }
        .onChange(of: reminderHour) { _, _ in
            rescheduleNotifications()
        }
        .onChange(of: reminderMinute) { _, _ in
            rescheduleNotifications()
        }
        .sheet(isPresented: $showingTimePicker) {
            timePickerSheet
        }
        .sheet(isPresented: $showingPreview) {
            if let template = previewTemplate {
                notificationPreviewSheet(template: template)
            }
        }
    }
    
    // MARK: - 权限状态区域
    private var authorizationSection: some View {
        Section {
            HStack {
                Image(systemName: authorizationStatusIcon)
                    .foregroundStyle(authorizationStatusColor)
                    .font(.title2)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("通知权限")
                        .font(.headline)
                    Text(authorizationStatusText)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                
                Spacer()
                
                if authorizationStatus == .denied {
                    Button("去设置") {
                        openSettings()
                    }
                    .font(.subheadline)
                    .foregroundStyle(Color.primaryPink)
                }
            }
            .padding(.vertical, 4)
        } header: {
            Text("权限状态")
        }
    }
    
    // MARK: - 总开关区域
    private var mainToggleSection: some View {
        Section {
            Toggle(isOn: $isNotificationEnabled) {
                HStack {
                    Image(systemName: "bell.fill")
                        .foregroundStyle(Color.primaryPink)
                    Text("启用通知提醒")
                }
            }
            .tint(Color.primaryPink)
            .disabled(authorizationStatus != .authorized)
        } header: {
            Text("通知开关")
        } footer: {
            if authorizationStatus != .authorized {
                Text("请先在系统设置中允许通知权限")
                    .foregroundStyle(.orange)
            }
        }
    }
    
    // MARK: - 分类开关区域
    private var categorySection: some View {
        Section {
            Toggle(isOn: $isPeriodReminderEnabled) {
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Image(systemName: "calendar.badge.clock")
                            .foregroundStyle(Color.periodRed)
                        Text("经期提前提醒")
                    }
                    Text("经期前1-2天提醒准备")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .tint(Color.primaryPink)
            
            Toggle(isOn: $isPeriodDailyEnabled) {
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Image(systemName: "drop.fill")
                            .foregroundStyle(Color.periodRed)
                        Text("经期每日提示")
                    }
                    Text("经期期间每天的贴心提示")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .tint(Color.primaryPink)
            
            Toggle(isOn: $isLutealReminderEnabled) {
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Image(systemName: "moon.fill")
                            .foregroundStyle(Color.lutealOrange)
                        Text("黄体期提醒")
                    }
                    Text("黄体期开始和经前一周提醒")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .tint(Color.primaryPink)
            
            Toggle(isOn: $isOvulationReminderEnabled) {
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Image(systemName: "sparkles")
                            .foregroundStyle(Color.ovulationPurple)
                        Text("排卵期提醒")
                    }
                    Text("排卵日当天提醒")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .tint(Color.primaryPink)
        } header: {
            Text("提醒类型")
        } footer: {
            Text("根据你的周期数据，我们会在合适的时间发送温馨提醒")
        }
    }
    
    // MARK: - 时间设置区域
    private var timeSection: some View {
        Section {
            Button {
                showingTimePicker = true
            } label: {
                HStack {
                    Image(systemName: "clock.fill")
                        .foregroundStyle(Color.primaryPink)
                    Text("提醒时间")
                        .foregroundStyle(.primary)
                    Spacer()
                    Text(timeString)
                        .foregroundStyle(.secondary)
                    Image(systemName: "chevron.right")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        } header: {
            Text("提醒时间")
        } footer: {
            Text("所有通知将在设定的时间发送")
        }
    }
    
    // MARK: - 通知预览区域
    private var previewSection: some View {
        Section {
            previewRow(
                template: .periodBefore2Days,
                icon: "calendar.badge.clock",
                iconColor: .periodRed
            )
            
            previewRow(
                template: .periodDay1,
                icon: "drop.fill",
                iconColor: .periodRed
            )
            
            previewRow(
                template: .ovulation,
                icon: "sparkles",
                iconColor: .ovulationPurple
            )
            
            previewRow(
                template: .lutealPhase,
                icon: "moon.fill",
                iconColor: .lutealOrange
            )
            
            previewRow(
                template: .preMenstrualWeek,
                icon: "heart.fill",
                iconColor: .primaryPink
            )
        } header: {
            Text("通知预览")
        } footer: {
            Text("点击查看通知示例内容")
        }
    }
    
    private func previewRow(
        template: NotificationService.NotificationTemplate,
        icon: String,
        iconColor: Color
    ) -> some View {
        Button {
            previewTemplate = template
            showingPreview = true
        } label: {
            HStack {
                Image(systemName: icon)
                    .foregroundStyle(iconColor)
                    .frame(width: 24)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(template.title)
                        .font(.subheadline)
                        .foregroundStyle(.primary)
                    Text(String(template.body.prefix(30)) + "...")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }
    
    // MARK: - 时间选择器 Sheet
    private var timePickerSheet: some View {
        NavigationStack {
            VStack(spacing: 20) {
                DatePicker(
                    "选择提醒时间",
                    selection: $selectedTime,
                    displayedComponents: .hourAndMinute
                )
                .datePickerStyle(.wheel)
                .labelsHidden()
                
                Text("每日通知将在 \(formatTime(selectedTime)) 发送")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                
                Spacer()
            }
            .padding()
            .navigationTitle("设置提醒时间")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") {
                        showingTimePicker = false
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("确定") {
                        saveTime()
                        showingTimePicker = false
                    }
                    .fontWeight(.semibold)
                    .foregroundStyle(Color.primaryPink)
                }
            }
        }
        .presentationDetents([.medium])
    }
    
    // MARK: - 通知预览 Sheet
    private func notificationPreviewSheet(template: NotificationService.NotificationTemplate) -> some View {
        NavigationStack {
            VStack(spacing: 0) {
                // 模拟通知卡片
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Image(systemName: "drop.fill")
                            .foregroundStyle(Color.primaryPink)
                            .font(.title2)
                        
                        VStack(alignment: .leading, spacing: 2) {
                            Text("月事记")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            Text("现在")
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }
                        
                        Spacer()
                    }
                    
                    Text(template.title)
                        .font(.headline)
                        .foregroundStyle(.primary)
                    
                    Text(template.body)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .lineSpacing(AppConstants.LineSpacing.normal)
                }
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color.creamBackground)
                        .shadow(AppConstants.Shadow.elevated)
                )
                .padding()
                
                Spacer()
                
                // 说明文字
                VStack(spacing: 8) {
                    Image(systemName: "info.circle.fill")
                        .foregroundStyle(Color.primaryPink)
                        .font(.title2)
                    
                    Text("这是通知的预览效果")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    
                    Text("实际通知将在设定时间推送到你的设备")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }
                .padding(.bottom, 40)
            }
            .navigationTitle("通知预览")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("完成") {
                        showingPreview = false
                    }
                    .foregroundStyle(Color.primaryPink)
                }
            }
        }
        .presentationDetents([.medium])
    }
    
    // MARK: - 辅助属性
    private var authorizationStatusIcon: String {
        switch authorizationStatus {
        case .authorized:
            return "checkmark.circle.fill"
        case .denied:
            return "xmark.circle.fill"
        case .provisional:
            return "clock.fill"
        case .notDetermined:
            return "questionmark.circle.fill"
        case .ephemeral:
            return "clock.fill"
        @unknown default:
            return "questionmark.circle.fill"
        }
    }
    
    private var authorizationStatusColor: Color {
        switch authorizationStatus {
        case .authorized:
            return .success
        case .denied:
            return .error
        case .provisional, .notDetermined, .ephemeral:
            return .warning
        @unknown default:
            return .warning
        }
    }
    
    private var authorizationStatusText: String {
        switch authorizationStatus {
        case .authorized:
            return "已允许 - 可以接收通知提醒"
        case .denied:
            return "已拒绝 - 请在设置中开启"
        case .provisional:
            return "临时授权"
        case .notDetermined:
            return "尚未确定"
        case .ephemeral:
            return "临时授权"
        @unknown default:
            return "未知状态"
        }
    }
    
    private var timeString: String {
        let hour = reminderHour
        let minute = reminderMinute
        return String(format: "%02d:%02d", hour, minute)
    }
    
    // MARK: - 辅助方法
    private func checkAuthorizationStatus() {
        Task {
            authorizationStatus = await NotificationService.shared.checkAuthorizationStatus()
            
            // 如果还未确定，请求权限
            if authorizationStatus == .notDetermined {
                let granted = await NotificationService.shared.requestAuthorization()
                authorizationStatus = granted ? .authorized : .denied
            }
        }
    }
    
    private func updateSelectedTime() {
        var components = DateComponents()
        components.hour = reminderHour
        components.minute = reminderMinute
        selectedTime = Calendar.current.date(from: components) ?? Date()
    }
    
    private func saveTime() {
        let components = Calendar.current.dateComponents([.hour, .minute], from: selectedTime)
        reminderHour = components.hour ?? 8
        reminderMinute = components.minute ?? 0
    }
    
    private func formatTime(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        return formatter.string(from: date)
    }
    
    private func rescheduleNotifications() {
        guard let profile = userProfile else { return }
        NotificationService.shared.rescheduleNotifications(profile: profile)
    }
    
    private func openSettings() {
        if let url = URL(string: UIApplication.openSettingsURLString) {
            UIApplication.shared.open(url)
        }
    }
}

#Preview {
    NavigationStack {
        NotificationSettingsView()
    }
}
