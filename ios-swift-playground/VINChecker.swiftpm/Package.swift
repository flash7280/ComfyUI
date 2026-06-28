// swift-tools-version: 5.9

// Swift Playgrounds App 프로젝트 매니페스트.
// iPad의 Swift Playgrounds(또는 Mac)에서 이 폴더(.swiftpm)를 열면 그대로 빌드·실행됩니다.

import PackageDescription
import AppleProductTypes

let package = Package(
    name: "VINChecker",
    platforms: [
        .iOS("17.0")   // SwiftData / ContentUnavailableView / onChange(of:) 2-param 사용
    ],
    products: [
        .iOSApplication(
            name: "VINChecker",
            targets: ["AppModule"],
            bundleIdentifier: "com.vinchecker.ios",
            teamIdentifier: "",
            displayVersion: "2.0",
            bundleVersion: "1",
            accentColor: .presetColor(.blue),
            supportedDeviceFamilies: [
                .pad,
                .phone
            ],
            supportedInterfaceOrientations: [
                .portrait,
                .landscapeRight,
                .landscapeLeft
            ],
            capabilities: [
                // NSCameraUsageDescription 자동 주입 — 카메라 바코드 스캔용
                .camera(purposeString: "바코드 스캔을 위해 카메라를 사용합니다.")
            ]
        )
    ],
    targets: [
        .executableTarget(
            name: "AppModule",
            path: "."
        )
    ]
)
