import SwiftUI
import SwiftData
import VisionKit

// 안드로이드 ui/scan/ScanScreen + ScanViewModel 연결부 대응.
// 카메라 프리뷰(상단) + 상태/결과 패널(하단)으로 구성.
struct ScanScreen: View {
    @Environment(\.modelContext) private var context
    @Query private var regionCodes: [RegionCodeModel]
    @AppStorage("soundEnabled") private var soundEnabled = true
    @AppStorage("hapticEnabled") private var hapticEnabled = true
    @StateObject private var vm = ScanViewModel()

    private var regionSet: Set<String> { Set(regionCodes.map { $0.code }) }

    var body: some View {
        VStack(spacing: 0) {
            scannerArea
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            statusArea
        }
        // 결과 확정 시점(phase → .result)에 DB 저장 + 피드백.
        // @AppStorage 값을 이 시점에 직접 읽으므로 항상 최신 설정 반영.
        .onChange(of: vm.phase) { _, newPhase in
            if newPhase == .result, let status = vm.lastResult {
                commitResult(status)
            }
        }
    }

    @ViewBuilder private var scannerArea: some View {
        if DataScannerViewController.isSupported && DataScannerViewController.isAvailable {
            BarcodeScannerView { value in
                vm.handleScan(value, regions: regionSet)
            }
        } else {
            ContentUnavailableView(
                "카메라를 사용할 수 없습니다",
                systemImage: "camera.fill",
                description: Text("이 기기/환경에서는 라이브 바코드 스캔(VisionKit)이 지원되지 않습니다. A12 이상 실제 기기에서 실행하세요.")
            )
        }
    }

    private var statusArea: some View {
        VStack(spacing: 12) {
            Text(vm.statusMessage)
                .font(.headline)
                .multilineTextAlignment(.center)
                .foregroundStyle(statusColor)

            if vm.phase == .result {
                VStack(spacing: 4) {
                    Text("FULL  \(vm.resultFull)").font(.system(.caption, design: .monospaced))
                    Text("SHORT \(vm.resultShort)").font(.system(.caption, design: .monospaced))
                }
                .foregroundStyle(.secondary)
            }

            Button("초기화", action: vm.reset)
                .buttonStyle(.bordered)

            if regionCodes.isEmpty {
                Text("⚠︎ 등록된 REGION 코드가 없습니다. 설정 탭에서 3자리 코드를 추가하세요.")
                    .font(.caption2)
                    .foregroundStyle(.orange)
                    .multilineTextAlignment(.center)
            }
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(.thinMaterial)
    }

    private var statusColor: Color {
        guard let result = vm.lastResult else { return .primary }
        return result == .match ? .green : .red
    }

    private func commitResult(_ status: MatchStatus) {
        let model = ScanResultModel(fullBarcode: vm.resultFull,
                                    shortBarcode: vm.resultShort,
                                    status: status)
        context.insert(model)
        try? context.save()
        trimHistory()
        Feedback.play(status, sound: soundEnabled, haptic: hapticEnabled)
    }

    // 안드로이드 ScanRepository.trimToLimit() 대응 — 이력 상한 유지.
    private func trimHistory(limit: Int = 500) {
        let descriptor = FetchDescriptor<ScanResultModel>(
            sortBy: [SortDescriptor(\.timestamp, order: .reverse)]
        )
        guard let all = try? context.fetch(descriptor), all.count > limit else { return }
        for old in all[limit...] { context.delete(old) }
        try? context.save()
    }
}
