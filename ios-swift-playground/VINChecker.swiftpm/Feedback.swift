import Foundation
import UIKit
import AudioToolbox

// 안드로이드 SoundManager + HapticFeedbackManager 대응 (MVP 단순 버전).
//
// 원본은 AudioTrack + PCM 스케일링(삼성 Dolby DRC 회피)을 썼지만, iOS 에는 해당 이슈가
// 없으므로 시스템 사운드 + UINotificationFeedbackGenerator 로 단순화했다.
// 필요하면 나중에 번들 OGG/WAV + AVAudioPlayer 로 교체 가능.
enum Feedback {
    static func play(_ status: MatchStatus, sound: Bool, haptic: Bool) {
        if haptic {
            let generator = UINotificationFeedbackGenerator()
            generator.notificationOccurred(status == .match ? .success : .error)
        }
        if sound {
            // 일치/불일치를 구분되는 시스템 사운드로 재생
            let soundID: SystemSoundID = (status == .match) ? 1057 : 1073
            AudioServicesPlaySystemSound(soundID)
        }
    }
}
