import SwiftUI
import VisionKit

// 안드로이드 BarcodeImageAnalyzer(CameraX + ML Kit) 대응.
// iOS 에서는 VisionKit 의 DataScannerViewController 가 라이브 카메라 + 바코드 인식을
// 모두 담당한다 (별도 프레임 처리 불필요).
//
// 주의: DataScannerViewController 는 시뮬레이터/일부 환경에서 미지원이다.
// 실제 기기(A12 이상)에서 실행해야 한다. 지원 여부는 ScanScreen 에서 검사한다.
struct BarcodeScannerView: UIViewControllerRepresentable {
    var onScan: (String) -> Void

    func makeUIViewController(context: Context) -> DataScannerViewController {
        let scanner = DataScannerViewController(
            recognizedDataTypes: [.barcode()],
            qualityLevel: .balanced,
            recognizesMultipleItems: false,
            isHighFrameRateTrackingEnabled: true,
            isGuidanceEnabled: true,
            isHighlightingEnabled: true
        )
        scanner.delegate = context.coordinator
        return scanner
    }

    func updateUIViewController(_ uiViewController: DataScannerViewController, context: Context) {
        try? uiViewController.startScanning()
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(onScan: onScan)
    }

    final class Coordinator: NSObject, DataScannerViewControllerDelegate {
        let onScan: (String) -> Void

        init(onScan: @escaping (String) -> Void) {
            self.onScan = onScan
        }

        func dataScanner(_ dataScanner: DataScannerViewController,
                         didAdd addedItems: [RecognizedItem],
                         allItems: [RecognizedItem]) {
            for item in addedItems {
                if case let .barcode(barcode) = item,
                   let value = barcode.payloadStringValue {
                    onScan(value)
                }
            }
        }
    }
}
