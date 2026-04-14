import SwiftUI
import SwiftData

/// 月事记 App 入口
/// 配置 SwiftData 和 CloudKit
@main
struct 月事记App: App {
    
    /// SwiftData 模型容器
    let modelContainer: ModelContainer
    
    init() {
        do {
            // 定义数据模型架构
            let schema = Schema([
                UserProfile.self,
                CycleRecord.self,
                DailyLog.self,
                HealthMetric.self,
                DailyActivity.self,
                WeeklySummary.self,
                ContextMemory.self
            ])
            
            // 配置 ModelContainer
            // 使用 CloudKit 自动同步（需要在 Xcode 中配置 CloudKit entitlement）
            let modelConfiguration = ModelConfiguration(
                schema: schema,
                isStoredInMemoryOnly: false,
                cloudKitDatabase: .automatic
            )
            
            modelContainer = try ModelContainer(
                for: schema,
                configurations: [modelConfiguration]
            )
        } catch {
            fatalError("无法初始化 ModelContainer: \(error)")
        }
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .task {
                    // 初始化通知服务
                    await NotificationService.shared.initialize()
                }
        }
        .modelContainer(modelContainer)
    }
}
