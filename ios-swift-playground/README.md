# VIN Checker (iOS / Swift Playgrounds 버전)

안드로이드 **VIN-CHECKER-V2.0** 의 핵심 기능을 iPhone/iPad에서 쓸 수 있도록
SwiftUI 로 새로 작성한 MVP입니다. iPad의 **Swift Playgrounds**(또는 Mac의 Swift
Playgrounds/Xcode)에서 `VINChecker.swiftpm` 폴더를 열면 바로 빌드·실행됩니다.

> ⚠️ 안드로이드 Kotlin 코드를 옮긴 것이 아니라 **Swift 로 재작성**한 것입니다.
> (플랫폼이 달라 코드 직접 이식은 불가)

## 포함된 기능 (원본과 매핑)

| 안드로이드 (Kotlin/Compose) | iOS (SwiftUI) |
|---|---|
| ScanViewModel 2-스캔 상태머신 | `ScanViewModel.swift` |
| BarcodeImageAnalyzer (CameraX+MLKit) | `BarcodeScannerView.swift` (VisionKit DataScanner) |
| Room `ScanResult` / DAO / DB | `Models.swift` + SwiftData |
| CodeSetting(REGION) | `RegionCodeModel` + 설정 화면 |
| SoundManager / HapticManager | `Feedback.swift` |
| BottomNavBar (Scan/History/Settings) | `ContentView.swift` TabView |

### 매칭 규칙 (원본 그대로)
- **FULL**: 등록된 3자리 REGION 코드로 시작
- **SHORT**: REGION 접두사 없음
- **MATCH**: `full.dropFirst(3) == short`

## iPad로 옮겨서 실행하는 법

1. 이 저장소를 ZIP으로 받거나 클론한다.
2. `ios-swift-playground/VINChecker.swiftpm` 폴더를 iPad의 **파일(Files)** 앱
   (iCloud Drive/온마이패드)로 복사한다. (AirDrop / iCloud / GitHub 다운로드 모두 가능)
3. 해당 `.swiftpm` 항목을 탭 → **Swift Playgrounds** 로 열림 → ▶︎ 실행.
4. 첫 실행 시 카메라 권한 허용. **설정** 탭에서 REGION 코드(3자리)를 먼저 등록해야
   FULL/SHORT 분류가 동작한다.

> 참고: `.swiftpm` 은 폴더형 패키지입니다. macOS Finder에서는 한 덩어리 파일처럼
> 보이며 더블클릭하면 Swift Playgrounds/Xcode로 열립니다.

## ⛔️ iOS 에서 빠진 기능 (플랫폼 정책상 불가)

원본의 아래 기능들은 iOS에 동등 구현이 **없어 제외**되었습니다.

- **BT HID 스캐너 백그라운드 자동 스캔** — iOS는 앱의 임의 백그라운드 실행을 금지
- **잠금화면 위 자동 실행 (AccessibilityService + setShowWhenLocked)** — iOS에 해당 개념 없음
- Device Admin — 원본에서도 이미 제거됨 (N/A)

→ iOS 버전은 **앱을 켠 상태에서 카메라로 직접 스캔**하는 사용 흐름만 지원합니다.

## 요구 사항
- iOS/iPadOS **17 이상** (SwiftData 사용)
- 라이브 바코드 스캔은 **A12 이상 실제 기기** 필요 (시뮬레이터/구형 기기 미지원 →
  안내 화면 표시)
