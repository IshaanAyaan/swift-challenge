import AudioToolbox
import Foundation

enum AppSoundCue {
    case tap
    case success
    case retry
    case reward
    case transition
}

final class AudioCueService {
    func play(_ cue: AppSoundCue, enabled: Bool) {
        guard enabled else { return }

        let soundID: SystemSoundID
        switch cue {
        case .tap:
            soundID = 1104
        case .success:
            soundID = 1113
        case .retry:
            soundID = 1053
        case .reward:
            soundID = 1025
        case .transition:
            soundID = 1156
        }

        AudioServicesPlaySystemSound(soundID)
    }
}
