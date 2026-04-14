import SwiftUI
import SwiftData
import CoreLocation

// MARK: - 定位管理器
class LocationManager: NSObject, ObservableObject, CLLocationManagerDelegate {
    private let manager = CLLocationManager()
    @Published var regionType: String = ""
    @Published var isLocating: Bool = false
    @Published var locationError: String? = nil
    
    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyKilometer
    }
    
    func requestLocation() {
        isLocating = true
        locationError = nil
        manager.requestWhenInUseAuthorization()
        manager.requestLocation()
    }
    
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        isLocating = false
        if let location = locations.first {
            // 秦岭-淮河线约北纬33度
            regionType = location.coordinate.latitude > 33.0 ? "北方" : "南方"
        }
    }
    
    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        isLocating = false
        locationError = "定位失败，请手动选择"
    }
}

// MARK: - 生活偏好设置视图
struct LifestyleSettingsView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.dismiss) private var dismiss
    
    @Query private var userProfiles: [UserProfile]
    @StateObject private var locationManager = LocationManager()
    
    // 本地状态
    @State private var workSchedule: String = "双休"
    @State private var restDays: Set<Int> = [6, 7]
    @State private var workType: String = "久坐办公"
    @State private var regionType: String = ""
    @State private var dailyCheckInTime: Date = Date()
    @State private var morningPushTime: Date = Date()
    @State private var eveningPushTime: Date = Date()
    @State private var enableLifestylePush: Bool = true
    
    @State private var showLocationAnimation: Bool = false
    
    private var currentProfile: UserProfile? {
        userProfiles.first
    }
    
    private var backgroundColorAdaptive: Color {
        colorScheme == .dark ? Color(.systemBackground) : Color.creamBackground
    }
    
    private var cardBackgroundAdaptive: Color {
        colorScheme == .dark ? Color(.secondarySystemBackground) : Color.cardBackground
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: AppConstants.Spacing.md) {
                // 工作作息 Section
                workScheduleSection
                
                // 地区设置 Section
                regionSection
                
                // 推送时间设置 Section
                pushTimeSection
            }
            .padding(.horizontal, AppConstants.Spacing.md)
            .padding(.vertical, AppConstants.Spacing.sm)
        }
        .background(backgroundColorAdaptive)
        .navigationTitle("生活偏好设置")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            loadUserData()
        }
        .onChange(of: locationManager.regionType) { _, newValue in
            if !newValue.isEmpty {
                withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
                    regionType = newValue
                    showLocationAnimation = true
                }
                saveUserData()
                HapticManager.success()
                
                // 动画结束后重置
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                    showLocationAnimation = false
                }
            }
        }
    }
    
    // MARK: - 工作作息 Section
    private var workScheduleSection: some View {
        VStack(alignment: .leading, spacing: AppConstants.Spacing.md) {
            sectionHeader(icon: "briefcase.fill", title: "工作作息", color: .lavender)
            
            VStack(spacing: AppConstants.Spacing.md) {
                // 工作模式选择
                VStack(alignment: .leading, spacing: AppConstants.Spacing.sm) {
                    Text("工作模式")
                        .font(.system(size: AppConstants.FontSize.caption))
                        .foregroundColor(.textSecondary)
                    
                    HStack(spacing: AppConstants.Spacing.sm) {
                        ForEach(WorkSchedule.allCases, id: \.self) { schedule in
                            Button {
                                withAnimation(.easeInOut(duration: 0.2)) {
                                    workSchedule = schedule.rawValue
                                    updateRestDaysForSchedule(schedule)
                                }
                                HapticManager.selection()
                                saveUserData()
                            } label: {
                                Text(schedule.rawValue)
                                    .font(.system(size: AppConstants.FontSize.body, weight: workSchedule == schedule.rawValue ? .semibold : .regular))
                                    .foregroundColor(workSchedule == schedule.rawValue ? .white : .textPrimary)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, AppConstants.Spacing.sm)
                                    .background(
                                        workSchedule == schedule.rawValue ?
                                        AnyShapeStyle(Color.primaryGradient) :
                                        AnyShapeStyle(Color.lightGrayBackground)
                                    )
                                    .cornerRadius(AppConstants.CornerRadius.medium)
                            }
                        }
                    }
                }
                
                // 休息日选择
                VStack(alignment: .leading, spacing: AppConstants.Spacing.sm) {
                    Text("休息日")
                        .font(.system(size: AppConstants.FontSize.caption))
                        .foregroundColor(.textSecondary)
                    
                    HStack(spacing: AppConstants.Spacing.sm) {
                        ForEach(1...7, id: \.self) { day in
                            let isSelected = restDays.contains(day)
                            Button {
                                withAnimation(.easeInOut(duration: 0.2)) {
                                    if isSelected {
                                        restDays.remove(day)
                                    } else {
                                        restDays.insert(day)
                                    }
                                }
                                HapticManager.selection()
                                saveUserData()
                            } label: {
                                Text(weekdayName(day))
                                    .font(.system(size: AppConstants.FontSize.caption, weight: isSelected ? .semibold : .regular))
                                    .foregroundColor(isSelected ? .white : .textSecondary)
                                    .frame(width: 36, height: 36)
                                    .background(
                                        Circle()
                                            .fill(isSelected ? Color.primaryPink : Color.lightGrayBackground)
                                    )
                            }
                        }
                    }
                    .frame(maxWidth: .infinity)
                }
                
                Divider()
                
                // 工作类型
                VStack(alignment: .leading, spacing: AppConstants.Spacing.sm) {
                    Text("工作类型")
                        .font(.system(size: AppConstants.FontSize.caption))
                        .foregroundColor(.textSecondary)
                    
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: AppConstants.Spacing.sm) {
                        ForEach(WorkType.allCases, id: \.self) { type in
                            WorkTypeCard(
                                type: type,
                                isSelected: workType == type.rawValue
                            ) {
                                withAnimation(.easeInOut(duration: 0.2)) {
                                    workType = type.rawValue
                                }
                                HapticManager.selection()
                                saveUserData()
                            }
                        }
                    }
                }
            }
            .padding(AppConstants.Spacing.md)
            .background(cardBackgroundAdaptive)
            .cornerRadius(AppConstants.CornerRadius.large)
        }
    }
    
    // MARK: - 地区设置 Section
    private var regionSection: some View {
        VStack(alignment: .leading, spacing: AppConstants.Spacing.md) {
            sectionHeader(icon: "location.fill", title: "地区设置", color: .follicularGreen)
            
            VStack(spacing: AppConstants.Spacing.md) {
                // 当前地区显示
                if !regionType.isEmpty {
                    HStack {
                        Image(systemName: regionType == "北方" ? "snowflake" : "sun.max.fill")
                            .font(.system(size: 24))
                            .foregroundColor(regionType == "北方" ? .info : .lutealOrange)
                            .scaleEffect(showLocationAnimation ? 1.2 : 1.0)
                        
                        Text("你在\(regionType)")
                            .font(.system(size: AppConstants.FontSize.title3, weight: .semibold))
                            .foregroundColor(.textPrimary)
                        
                        Spacer()
                        
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(.success)
                            .opacity(showLocationAnimation ? 1 : 0.6)
                    }
                    .padding(AppConstants.Spacing.md)
                    .background(
                        RoundedRectangle(cornerRadius: AppConstants.CornerRadius.medium)
                            .fill(regionType == "北方" ? Color.info.opacity(0.1) : Color.lutealOrange.opacity(0.1))
                    )
                } else {
                    HStack {
                        Image(systemName: "questionmark.circle")
                            .font(.system(size: 24))
                            .foregroundColor(.textPlaceholder)
                        
                        Text("尚未设置地区")
                            .font(.system(size: AppConstants.FontSize.body))
                            .foregroundColor(.textSecondary)
                        
                        Spacer()
                    }
                    .padding(AppConstants.Spacing.md)
                    .background(
                        RoundedRectangle(cornerRadius: AppConstants.CornerRadius.medium)
                            .fill(Color.lightGrayBackground)
                    )
                }
                
                // 定位按钮
                Button {
                    locationManager.requestLocation()
                } label: {
                    HStack {
                        if locationManager.isLocating {
                            ProgressView()
                                .scaleEffect(0.8)
                        } else {
                            Image(systemName: "location.fill")
                        }
                        Text(locationManager.isLocating ? "正在定位..." : "自动定位")
                    }
                    .font(.system(size: AppConstants.FontSize.body, weight: .medium))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, AppConstants.Spacing.sm)
                    .background(Color.primaryGradient)
                    .cornerRadius(AppConstants.CornerRadius.medium)
                }
                .disabled(locationManager.isLocating)
                
                // 错误提示
                if let error = locationManager.locationError {
                    Text(error)
                        .font(.system(size: AppConstants.FontSize.caption))
                        .foregroundColor(.warning)
                }
                
                // 手动切换
                HStack(spacing: AppConstants.Spacing.sm) {
                    Text("或手动选择：")
                        .font(.system(size: AppConstants.FontSize.caption))
                        .foregroundColor(.textSecondary)
                    
                    Button {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            regionType = "北方"
                        }
                        HapticManager.selection()
                        saveUserData()
                    } label: {
                        Text("北方")
                            .font(.system(size: AppConstants.FontSize.caption, weight: regionType == "北方" ? .semibold : .regular))
                            .foregroundColor(regionType == "北方" ? .white : .textSecondary)
                            .padding(.horizontal, AppConstants.Spacing.md)
                            .padding(.vertical, AppConstants.Spacing.xs)
                            .background(regionType == "北方" ? Color.info : Color.lightGrayBackground)
                            .cornerRadius(AppConstants.CornerRadius.small)
                    }
                    
                    Button {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            regionType = "南方"
                        }
                        HapticManager.selection()
                        saveUserData()
                    } label: {
                        Text("南方")
                            .font(.system(size: AppConstants.FontSize.caption, weight: regionType == "南方" ? .semibold : .regular))
                            .foregroundColor(regionType == "南方" ? .white : .textSecondary)
                            .padding(.horizontal, AppConstants.Spacing.md)
                            .padding(.vertical, AppConstants.Spacing.xs)
                            .background(regionType == "南方" ? Color.lutealOrange : Color.lightGrayBackground)
                            .cornerRadius(AppConstants.CornerRadius.small)
                    }
                }
            }
            .padding(AppConstants.Spacing.md)
            .background(cardBackgroundAdaptive)
            .cornerRadius(AppConstants.CornerRadius.large)
        }
    }
    
    // MARK: - 推送时间设置 Section
    private var pushTimeSection: some View {
        VStack(alignment: .leading, spacing: AppConstants.Spacing.md) {
            sectionHeader(icon: "bell.fill", title: "推送时间设置", color: .coralAccent)
            
            VStack(spacing: 0) {
                // 生活关怀推送总开关
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("生活关怀推送")
                            .font(.system(size: AppConstants.FontSize.body))
                            .foregroundColor(.textPrimary)
                        Text("包括早晚安问候和每日打卡提醒")
                            .font(.system(size: AppConstants.FontSize.caption))
                            .foregroundColor(.textSecondary)
                    }
                    
                    Spacer()
                    
                    Toggle("", isOn: $enableLifestylePush)
                        .labelsHidden()
                        .tint(.primaryPink)
                        .onChange(of: enableLifestylePush) { _, _ in
                            saveUserData()
                        }
                }
                .padding(AppConstants.Spacing.md)
                
                if enableLifestylePush {
                    Divider().padding(.leading, AppConstants.Spacing.md)
                    
                    // 早安推送时间
                    timePickerRow(
                        icon: "sunrise.fill",
                        iconColor: .lutealOrange,
                        title: "早安推送",
                        time: $morningPushTime
                    )
                    
                    Divider().padding(.leading, 50)
                    
                    // 每日打卡提醒
                    timePickerRow(
                        icon: "checkmark.circle.fill",
                        iconColor: .success,
                        title: "每日打卡提醒",
                        time: $dailyCheckInTime
                    )
                    
                    Divider().padding(.leading, 50)
                    
                    // 晚安推送时间
                    timePickerRow(
                        icon: "moon.fill",
                        iconColor: .lavender,
                        title: "晚安推送",
                        time: $eveningPushTime
                    )
                }
            }
            .background(cardBackgroundAdaptive)
            .cornerRadius(AppConstants.CornerRadius.large)
        }
    }
    
    // MARK: - 辅助视图
    private func sectionHeader(icon: String, title: String, color: Color) -> some View {
        HStack(spacing: AppConstants.Spacing.sm) {
            Image(systemName: icon)
                .foregroundColor(color)
            Text(title)
                .font(.system(size: AppConstants.FontSize.body, weight: .semibold))
                .foregroundColor(.textPrimary)
        }
    }
    
    private func timePickerRow(icon: String, iconColor: Color, title: String, time: Binding<Date>) -> some View {
        HStack {
            Image(systemName: icon)
                .font(.system(size: 20))
                .foregroundColor(iconColor)
                .frame(width: 30)
            
            Text(title)
                .font(.system(size: AppConstants.FontSize.body))
                .foregroundColor(.textPrimary)
            
            Spacer()
            
            DatePicker("", selection: time, displayedComponents: .hourAndMinute)
                .labelsHidden()
                .tint(.primaryPink)
                .onChange(of: time.wrappedValue) { _, _ in
                    saveUserData()
                }
        }
        .padding(.horizontal, AppConstants.Spacing.md)
        .padding(.vertical, AppConstants.Spacing.sm)
    }
    
    private func weekdayName(_ day: Int) -> String {
        let names = ["一", "二", "三", "四", "五", "六", "日"]
        return names[day - 1]
    }
    
    private func updateRestDaysForSchedule(_ schedule: WorkSchedule) {
        switch schedule {
        case .doubleDays:
            restDays = [6, 7]
        case .singleDay:
            if restDays.count != 1 {
                restDays = [7]
            }
        case .flexible:
            // 不固定模式保持当前选择
            break
        }
    }
    
    // MARK: - 数据管理
    private func loadUserData() {
        guard let profile = currentProfile else { return }
        workSchedule = profile.workSchedule
        restDays = Set(profile.restDays)
        workType = profile.workType
        regionType = profile.regionType
        dailyCheckInTime = profile.dailyCheckInTime
        morningPushTime = profile.morningPushTime
        eveningPushTime = profile.eveningPushTime
        enableLifestylePush = profile.enableLifestylePush
    }
    
    private func saveUserData() {
        guard let profile = currentProfile else { return }
        profile.workSchedule = workSchedule
        profile.restDays = Array(restDays).sorted()
        profile.workType = workType
        profile.regionType = regionType
        profile.dailyCheckInTime = dailyCheckInTime
        profile.morningPushTime = morningPushTime
        profile.eveningPushTime = eveningPushTime
        profile.enableLifestylePush = enableLifestylePush
        profile.updatedAt = Date()
        
        try? modelContext.save()
    }
}

// MARK: - 工作类型卡片
struct WorkTypeCard: View {
    let type: WorkType
    let isSelected: Bool
    let action: () -> Void
    
    @Environment(\.colorScheme) private var colorScheme
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: AppConstants.Spacing.sm) {
                ZStack {
                    Circle()
                        .fill(isSelected ? Color.primaryPink : Color.lightGrayBackground)
                        .frame(width: 50, height: 50)
                    
                    Image(systemName: type.icon)
                        .font(.system(size: 22))
                        .foregroundColor(isSelected ? .white : .textSecondary)
                }
                
                VStack(spacing: 2) {
                    Text(type.rawValue)
                        .font(.system(size: AppConstants.FontSize.body, weight: isSelected ? .semibold : .regular))
                        .foregroundColor(isSelected ? .primaryPink : .textPrimary)
                    
                    Text(type.description)
                        .font(.system(size: AppConstants.FontSize.caption))
                        .foregroundColor(.textSecondary)
                        .lineLimit(1)
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, AppConstants.Spacing.md)
            .background(
                RoundedRectangle(cornerRadius: AppConstants.CornerRadius.medium)
                    .fill(isSelected ? Color.primaryPink.opacity(colorScheme == .dark ? 0.2 : 0.1) : Color.lightGrayBackground.opacity(colorScheme == .dark ? 0.3 : 1))
            )
            .overlay(
                RoundedRectangle(cornerRadius: AppConstants.CornerRadius.medium)
                    .stroke(isSelected ? Color.primaryPink : Color.clear, lineWidth: 2)
            )
        }
    }
}

#Preview {
    NavigationStack {
        LifestyleSettingsView()
    }
    .modelContainer(for: [UserProfile.self], inMemory: true)
}
