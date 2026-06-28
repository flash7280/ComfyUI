import SwiftUI

// 안드로이드 ui/navigation 의 BottomNavBar 대응.
// 원본의 Scan / History / Settings 3개 탭을 TabView 로 구성.
// (CodeSetting 화면은 MVP 에서 Settings 안으로 통합)
struct ContentView: View {
    var body: some View {
        TabView {
            ScanScreen()
                .tabItem { Label("스캔", systemImage: "barcode.viewfinder") }

            HistoryScreen()
                .tabItem { Label("이력", systemImage: "clock.arrow.circlepath") }

            SettingsScreen()
                .tabItem { Label("설정", systemImage: "gearshape") }
        }
    }
}
