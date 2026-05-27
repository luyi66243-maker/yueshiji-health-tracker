import SwiftUI
import SwiftData
import LocalAuthentication

/// 设置页面
struct SettingsView: View {
    
    @Environment(\.modelContext) private var modelContext
    
    @Query private var userProfiles: [UserProfile]
    @Query private var cycleRecords: [CycleRecord]
    @Query private var healthMetrics: [HealthMetric]
    
    // MARK: - 设置项（使用 AppStorage 持久化）
    @AppStorage(AppConstants.NotificationSettingsKey.periodReminderEnabled) private var periodReminderEnabled = true
    @AppStorage("dailyTipEnabled") private var dailyTipEnabled = true
    @AppStorage(AppConstants.NotificationSettingsKey.reminderHour) private var reminderHour = 9
    @AppStorage(AppConstants.NotificationSettingsKey.reminderMinute) private var reminderMinute = 0
    @AppStorage("biometricLockEnabled") private var biometricLockEnabled = false
    
    @State private var reminderTime = Date()
    @State private var showingExportSheet = false
    @State private var exportData: String = ""
    @State private var showingBiometricAlert = false
    @State private var biometricAlertMessage = ""
    
    /// 当前用户档案
    private var currentProfile: UserProfile? {
        userProfiles.first
    }
    
    /// iCloud 同步状态
    private var iCloudSyncStatus: String {
        // 检查 iCloud 可用性
        if FileManager.default.ubiquityIdentityToken != nil {
            return "已开启"
        } else {
            return "未登录 iCloud"
        }
    }
    
    /// 生物识别类型
    private var biometricType: String {
        let context = LAContext()
        var error: NSError?
        
        if context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) {
            switch context.biometryType {
            case .faceID:
                return "Face ID"
            case .touchID:
                return "Touch ID"
            case .opticID:
                return "Optic ID"
            case .none:
                return "生物识别"
            @unknown default:
                return "生物识别"
            }
        }
        return "生物识别"
    }

    /// 生物识别图标
    private var biometricIcon: String {
        let context = LAContext()
        var error: NSError?
        guard context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) else {
            return "lock.fill"
        }

        switch context.biometryType {
        case .faceID:
            return "faceid"
        case .touchID:
            return "touchid"
        case .opticID:
            return "opticid"
        case .none:
            return "lock.fill"
        @unknown default:
            return "lock.fill"
        }
    }
    
    var body: some View {
        List {
            // 通知设置
            notificationSection
            
            // 数据管理
            dataSection
            
            // 隐私设置
            privacySection
            
            // 关于
            aboutSection
        }
        .listStyle(.insetGrouped)
        .navigationTitle("设置")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            // 初始化提醒时间
            var components = DateComponents()
            components.hour = reminderHour
            components.minute = reminderMinute
            if let date = Calendar.current.date(from: components) {
                reminderTime = date
            }
        }
        .sheet(isPresented: $showingExportSheet) {
            ShareSheet(activityItems: [exportData])
        }
        .alert("提示", isPresented: $showingBiometricAlert) {
            Button("好的") {}
        } message: {
            Text(biometricAlertMessage)
        }
    }
    
    /// 通知设置 Section
    private var notificationSection: some View {
        Section {
            Toggle(isOn: $periodReminderEnabled) {
                HStack(spacing: AppConstants.Spacing.md) {
                    Image(systemName: "drop.fill")
                        .foregroundColor(.periodRed)
                        .frame(width: 24)
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text("经期提醒")
                            .font(.system(size: AppConstants.FontSize.body))
                            .foregroundColor(.textPrimary)
                        
                        Text("经期来临前1天提醒")
                            .font(.system(size: AppConstants.FontSize.caption))
                            .foregroundColor(.textSecondary)
                    }
                }
            }
            .tint(.primaryPink)
            
            Toggle(isOn: $dailyTipEnabled) {
                HStack(spacing: AppConstants.Spacing.md) {
                    Image(systemName: "lightbulb.fill")
                        .foregroundColor(.lutealOrange)
                        .frame(width: 24)
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text("每日提示")
                            .font(.system(size: AppConstants.FontSize.body))
                            .foregroundColor(.textPrimary)
                        
                        Text("推送健康小贴士")
                            .font(.system(size: AppConstants.FontSize.caption))
                            .foregroundColor(.textSecondary)
                    }
                }
            }
            .tint(.primaryPink)
            
            HStack(spacing: AppConstants.Spacing.md) {
                Image(systemName: "clock.fill")
                    .foregroundColor(.lavender)
                    .frame(width: 24)
                
                Text("提醒时间")
                    .font(.system(size: AppConstants.FontSize.body))
                    .foregroundColor(.textPrimary)
                
                Spacer()
                
                DatePicker("", selection: $reminderTime, displayedComponents: .hourAndMinute)
                    .labelsHidden()
                    .tint(.primaryPink)
                    .onChange(of: reminderTime) { _, newValue in
                        let components = Calendar.current.dateComponents([.hour, .minute], from: newValue)
                        reminderHour = components.hour ?? 9
                        reminderMinute = components.minute ?? 0
                    }
            }
        } header: {
            SettingsSectionHeader(title: "通知设置", icon: "bell.fill")
        }
    }
    
    /// 数据管理 Section
    private var dataSection: some View {
        Section {
            HStack(spacing: AppConstants.Spacing.md) {
                Image(systemName: "icloud.fill")
                    .foregroundColor(.info)
                    .frame(width: 24)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text("iCloud 同步")
                        .font(.system(size: AppConstants.FontSize.body))
                        .foregroundColor(.textPrimary)
                    
                    Text(iCloudSyncStatus)
                        .font(.system(size: AppConstants.FontSize.caption))
                        .foregroundColor(iCloudSyncStatus == "已开启" ? .success : .textSecondary)
                }
                
                Spacer()
                
                if iCloudSyncStatus == "已开启" {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(.success)
                }
            }
            
            Button {
                exportDataToJSON()
            } label: {
                HStack(spacing: AppConstants.Spacing.md) {
                    Image(systemName: "square.and.arrow.up.fill")
                        .foregroundColor(.follicularGreen)
                        .frame(width: 24)
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text("数据导出")
                            .font(.system(size: AppConstants.FontSize.body))
                            .foregroundColor(.textPrimary)
                        
                        Text("导出 JSON 格式数据")
                            .font(.system(size: AppConstants.FontSize.caption))
                            .foregroundColor(.textSecondary)
                    }
                    
                    Spacer()
                    
                    Image(systemName: "chevron.right")
                        .font(.system(size: AppConstants.IconSize.sm))
                        .foregroundColor(.textPlaceholder)
                }
            }
        } header: {
            SettingsSectionHeader(title: "数据管理", icon: "externaldrive.fill")
        }
    }
    
    /// 隐私设置 Section
    private var privacySection: some View {
        Section {
            Toggle(isOn: $biometricLockEnabled) {
                HStack(spacing: AppConstants.Spacing.md) {
                    Image(systemName: biometricIcon)
                        .foregroundColor(.coralAccent)
                        .frame(width: 24)
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text("\(biometricType) 锁定")
                            .font(.system(size: AppConstants.FontSize.body))
                            .foregroundColor(.textPrimary)
                        
                        Text("启动 App 时需要验证")
                            .font(.system(size: AppConstants.FontSize.caption))
                            .foregroundColor(.textSecondary)
                    }
                }
            }
            .tint(.primaryPink)
            .onChange(of: biometricLockEnabled) { _, newValue in
                if newValue {
                    authenticateBiometric()
                }
            }
            
            Link(destination: URL(string: "https://www.apple.com/legal/privacy/")!) {
                HStack(spacing: AppConstants.Spacing.md) {
                    Image(systemName: "hand.raised.fill")
                        .foregroundColor(.textSecondary)
                        .frame(width: 24)
                    
                    Text("隐私政策")
                        .font(.system(size: AppConstants.FontSize.body))
                        .foregroundColor(.textPrimary)
                    
                    Spacer()
                    
                    Image(systemName: "arrow.up.right")
                        .font(.system(size: AppConstants.IconSize.xs))
                        .foregroundColor(.textPlaceholder)
                }
            }
        } header: {
            SettingsSectionHeader(title: "隐私设置", icon: "lock.fill")
        }
    }
    
    /// 关于 Section
    private var aboutSection: some View {
        Section {
            NavigationLink {
                AboutView()
            } label: {
                HStack(spacing: AppConstants.Spacing.md) {
                    Image(systemName: "info.circle.fill")
                        .foregroundColor(.primaryPink)
                        .frame(width: 24)
                    
                    Text("关于月事记")
                        .font(.system(size: AppConstants.FontSize.body))
                        .foregroundColor(.textPrimary)
                }
            }
            
            HStack(spacing: AppConstants.Spacing.md) {
                Image(systemName: "app.badge.fill")
                    .foregroundColor(.lavender)
                    .frame(width: 24)
                
                Text("版本号")
                    .font(.system(size: AppConstants.FontSize.body))
                    .foregroundColor(.textPrimary)
                
                Spacer()
                
                Text(AppConstants.App.version)
                    .font(.system(size: AppConstants.FontSize.body))
                    .foregroundColor(.textSecondary)
            }
        } header: {
            SettingsSectionHeader(title: "关于", icon: "info.circle.fill")
        }
    }
    
    /// 导出数据为 JSON
    private func exportDataToJSON() {
        var exportDict: [String: Any] = [:]
        
        // 导出用户档案
        if let profile = currentProfile {
            exportDict["profile"] = [
                "nickname": profile.nickname,
                "height": profile.height ?? 0,
                "weight": profile.weight ?? 0,
                "bodyFatPercentage": profile.bodyFatPercentage ?? 0,
                "healthGoal": profile.healthGoal,
                "cycleLength": profile.cycleLength,
                "periodLength": profile.periodLength,
                "flowLevel": profile.flowLevel
            ]
        }
        
        // 导出周期记录
        let cycleData = cycleRecords.map { record -> [String: Any] in
            var dict: [String: Any] = [
                "startDate": record.startDate.dateString,
                "flowLevel": record.flowLevel,
                "symptoms": record.symptoms
            ]
            if let endDate = record.endDate {
                dict["endDate"] = endDate.dateString
            }
            if let notes = record.notes {
                dict["notes"] = notes
            }
            return dict
        }
        exportDict["cycleRecords"] = cycleData
        
        // 导出健康指标
        let metricData = healthMetrics.map { metric -> [String: Any] in
            [
                "type": metric.metricType,
                "value": metric.value,
                "unit": metric.unit,
                "category": metric.category,
                "recordDate": metric.recordDate.dateString
            ]
        }
        exportDict["healthMetrics"] = metricData
        
        // 添加导出时间
        exportDict["exportedAt"] = Date().dateTimeString
        
        // 转换为 JSON
        if let jsonData = try? JSONSerialization.data(withJSONObject: exportDict, options: .prettyPrinted),
           let jsonString = String(data: jsonData, encoding: .utf8) {
            exportData = jsonString
            showingExportSheet = true
        }
    }
    
    /// 生物识别验证
    private func authenticateBiometric() {
        let context = LAContext()
        var error: NSError?
        
        if context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) {
            context.evaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, localizedReason: "验证以启用 \(biometricType) 锁定") { success, error in
                DispatchQueue.main.async {
                    if !success {
                        biometricLockEnabled = false
                        biometricAlertMessage = "验证失败，\(biometricType) 锁定未启用"
                        showingBiometricAlert = true
                    }
                }
            }
        } else {
            biometricLockEnabled = false
            biometricAlertMessage = "您的设备不支持 \(biometricType)"
            showingBiometricAlert = true
        }
    }
}

/// 设置 Section 标题
struct SettingsSectionHeader: View {
    let title: String
    let icon: String
    
    var body: some View {
        HStack(spacing: AppConstants.Spacing.xs) {
            Image(systemName: icon)
                .foregroundColor(.primaryPink)
                .font(.system(size: AppConstants.IconSize.xs))
            Text(title)
        }
    }
}

/// 分享 Sheet
struct ShareSheet: UIViewControllerRepresentable {
    let activityItems: [Any]
    
    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: activityItems, applicationActivities: nil)
    }
    
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

#Preview {
    NavigationStack {
        SettingsView()
    }
    .modelContainer(for: [UserProfile.self, CycleRecord.self, HealthMetric.self], inMemory: true)
}
