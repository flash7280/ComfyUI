import Foundation
import Combine

// 안드로이드 ScanViewModel 의 2-스캔 비교 상태머신을 이식한 것.
//
// 상태 전이 (원본과 동일):
//   IDLE → 첫 바코드 → WAITING_FOR_SECOND
//   WAITING_FOR_SECOND → 두 번째(반대 타입) 바코드 → RESULT
//   RESULT → 2초 후 자동 리셋
//
// 분류/매칭 규칙 (원본 그대로):
//   FULL  : 등록된 3자리 REGION 코드로 시작하는 바코드
//   SHORT : REGION 접두사가 없는 바코드 (차종코드 + 6자리 시리얼)
//   매칭  : full.dropFirst(3) == short  →  MATCH, 아니면 MISMATCH
//
// 중복 스캔 방지: 동일 값 + 500ms 쿨다운 가드 (원본 Mutex + _scanReadyAt 대응)

enum ScanPhase {
    case idle
    case waitingForSecond
    case result
}

@MainActor
final class ScanViewModel: ObservableObject {

    @Published var phase: ScanPhase = .idle
    @Published var statusMessage: String = "첫 번째 바코드를 스캔하세요"
    @Published var lastResult: MatchStatus?
    @Published var resultFull: String = ""
    @Published var resultShort: String = ""

    private var firstBarcode: String?
    private var firstIsFull: Bool = false

    private var lastScanValue: String?
    private var lastScanAt: Date = .distantPast
    private let cooldown: TimeInterval = 0.5

    private var resetTask: Task<Void, Never>?

    /// 카메라/스캐너에서 들어온 바코드 1건 처리.
    func handleScan(_ raw: String, regions: Set<String>) {
        let barcode = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !barcode.isEmpty else { return }

        // 동일 값 쿨다운 가드
        let now = Date()
        if barcode == lastScanValue, now.timeIntervalSince(lastScanAt) < cooldown { return }
        lastScanValue = barcode
        lastScanAt = now

        let isFull = barcode.count > 3 && regions.contains(String(barcode.prefix(3)))

        switch phase {
        case .result:
            // 결과 표시 중에는 무시 (자동 리셋이 처리)
            return

        case .idle:
            firstBarcode = barcode
            firstIsFull = isFull
            phase = .waitingForSecond
            statusMessage = isFull
                ? "FULL 인식됨 · 이제 SHORT 바코드를 스캔하세요"
                : "SHORT 인식됨 · 이제 FULL 바코드를 스캔하세요"

        case .waitingForSecond:
            guard let first = firstBarcode else { reset(); return }

            // 두 번째는 반드시 반대 타입이어야 함 (원본 요구사항)
            if isFull == firstIsFull {
                statusMessage = "같은 종류입니다 · 반대쪽(\(firstIsFull ? "SHORT" : "FULL")) 바코드를 스캔하세요"
                return
            }

            let full  = isFull ? barcode : first
            let short = isFull ? first : barcode
            let matched = String(full.dropFirst(3)) == short
            let status: MatchStatus = matched ? .match : .mismatch

            resultFull = full
            resultShort = short
            lastResult = status
            statusMessage = matched ? "일치 (MATCH)" : "불일치 (MISMATCH)"
            phase = .result          // ← 이 전이를 ScanScreen 이 관찰해 DB 저장 + 피드백 수행

            scheduleReset()
        }
    }

    private func scheduleReset() {
        resetTask?.cancel()
        resetTask = Task { [weak self] in
            try? await Task.sleep(nanoseconds: 2_000_000_000)   // 2초
            if Task.isCancelled { return }
            self?.reset()
        }
    }

    func reset() {
        resetTask?.cancel()
        phase = .idle
        firstBarcode = nil
        firstIsFull = false
        resultFull = ""
        resultShort = ""
        lastResult = nil
        lastScanValue = nil
        statusMessage = "첫 번째 바코드를 스캔하세요"
    }
}
