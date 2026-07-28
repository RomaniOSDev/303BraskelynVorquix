import AudioToolbox
import Foundation

enum SoundPlayer {
    /// App plays system sounds via AudioToolbox (no bundled audio files).
    static var hasSoundEffects: Bool { true }

    private static var isEnabled: Bool {
        if UserDefaults.standard.object(forKey: "soundEnabled") == nil {
            return true
        }
        return UserDefaults.standard.bool(forKey: "soundEnabled")
    }

    static func tap() {
        play(1104)
    }

    static func success() {
        play(1025)
    }

    static func complete() {
        play(1111)
    }

    static func delete() {
        play(1053)
    }

    static func error() {
        play(1053)
    }

    /// Soft tick used by Deep Work / Quick Sprint modes.
    static func tick() {
        play(1103)
    }

    private static func play(_ soundID: SystemSoundID) {
        guard hasSoundEffects, isEnabled else { return }
        AudioServicesPlaySystemSound(soundID)
    }
}
