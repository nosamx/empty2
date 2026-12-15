import AVFoundation

enum VoiceCatalog {
    /// Names that tend to sound the clearest, in order of preference, used to break ties between
    /// voices of the same quality.
    private static let preferredNames = [
        "Ava", "Zoe", "Evan", "Samantha", "Nathan", "Allison", "Susan", "Aaron", "Nicky",
        "Tom", "Daniel", "Karen", "Moira",
    ]

    /// English voices fit for coaching, best first. Novelty voices (Zarvox, Bubbles, Bad News...)
    /// and the robotic Eloquence voices are left out; iOS lists them as US English too.
    static func voices() -> [AVSpeechSynthesisVoice] {
        AVSpeechSynthesisVoice.speechVoices()
            .filter { $0.language.hasPrefix("en") }
            .filter { !$0.identifier.contains("speech.synthesis.voice") && !$0.identifier.contains("eloquence") }
            .sorted { a, b in
                if a.quality.rawValue != b.quality.rawValue { return a.quality.rawValue > b.quality.rawValue }
                let ra = rank(a), rb = rank(b)
                if ra != rb { return ra < rb }
                return a.name < b.name
            }
    }

    static func best() -> AVSpeechSynthesisVoice? {
        voices().first ?? AVSpeechSynthesisVoice(language: "en-US")
    }

    static func voice(id: String?) -> AVSpeechSynthesisVoice? {
        guard let id else { return nil }
        return AVSpeechSynthesisVoice(identifier: id)
    }

    static func qualityLabel(_ voice: AVSpeechSynthesisVoice) -> String {
        switch voice.quality.rawValue {
        case 3...: return "Premium"
        case 2: return "Enhanced"
        default: return "Standard"
        }
    }

    private static func rank(_ voice: AVSpeechSynthesisVoice) -> Int {
        let nameRank = preferredNames.firstIndex { voice.name.hasPrefix($0) } ?? preferredNames.count
        return nameRank + (voice.language == "en-US" ? 0 : 100)
    }
}

/// Plays a short sample so a voice can be judged before choosing it.
final class VoicePreviewer: NSObject, AVSpeechSynthesizerDelegate {
    static let shared = VoicePreviewer()
    private let synthesizer = AVSpeechSynthesizer()

    private override init() {
        super.init()
        synthesizer.delegate = self
    }

    func play(identifier: String?, rate: Float) {
        synthesizer.stopSpeaking(at: .immediate)
        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(.playback, mode: .voicePrompt, options: [.mixWithOthers, .duckOthers])
        try? session.setActive(true)
        let utterance = AVSpeechUtterance(string: "Get ready. First up, squats. 3, 2, 1, go!")
        utterance.voice = VoiceCatalog.voice(id: identifier) ?? VoiceCatalog.best()
        utterance.rate = rate
        synthesizer.speak(utterance)
    }

    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
    }
}
