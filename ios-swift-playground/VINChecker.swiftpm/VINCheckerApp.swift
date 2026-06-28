import SwiftUI
import SwiftData

// 앱 진입점. 안드로이드의 VINCheckerApplication + MainActivity 역할.
// SwiftData 모델 컨테이너를 구성한다 (Room의 AppDatabase 대응).
@main
struct VINCheckerApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: [ScanResultModel.self, RegionCodeModel.self])
    }
}
