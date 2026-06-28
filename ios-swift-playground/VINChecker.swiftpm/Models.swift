import Foundation
import SwiftData

// 안드로이드 data/entity 계층 대응 (Room @Entity → SwiftData @Model).

/// 비교 결과. 원본과 동일하게 MATCH / MISMATCH 두 가지만 존재한다.
/// (원본 주의: PARTIAL_MATCH 는 제거된 상태 — 재도입 금지)
enum MatchStatus: String, Codable {
    case match = "MATCH"
    case mismatch = "MISMATCH"
}

/// 스캔 결과 한 건. 안드로이드의 ScanResult 엔티티 대응.
@Model
final class ScanResultModel {
    var fullBarcode: String
    var shortBarcode: String
    var statusRaw: String
    var timestamp: Date

    init(fullBarcode: String, shortBarcode: String, status: MatchStatus, timestamp: Date = .now) {
        self.fullBarcode = fullBarcode
        self.shortBarcode = shortBarcode
        self.statusRaw = status.rawValue
        self.timestamp = timestamp
    }

    var status: MatchStatus { MatchStatus(rawValue: statusRaw) ?? .mismatch }
}

/// 등록된 3자리 REGION 코드. 안드로이드의 CodeSetting(CodeType.REGION) 대응.
/// FULL 바코드 판별에 사용된다.
@Model
final class RegionCodeModel {
    @Attribute(.unique) var code: String

    init(code: String) {
        self.code = code
    }
}
