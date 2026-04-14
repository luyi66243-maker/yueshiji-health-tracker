import SwiftUI
import SwiftData

/// 日历视图入口
/// 作为 Tab 入口，引用 CalendarMainView
struct CalendarView: View {
    
    var body: some View {
        CalendarMainView()
    }
}

#Preview {
    CalendarView()
        .modelContainer(for: [
            UserProfile.self,
            CycleRecord.self,
            DailyLog.self,
            HealthMetric.self
        ], inMemory: true)
}
