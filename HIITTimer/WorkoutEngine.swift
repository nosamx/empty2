import AVFoundation
import UIKit

/// Speaks prompts over any music that is playing, ducking it only while talking.
/// All audio work runs on a background queue so it never stalls the timer display.
/// While a workout runs it can also loop an inaudible sound, which is what lets iOS
/// keep the app (and so the timer and voice) alive with the screen locked.
final class Speaker: NSObject, AVSpeechSynthesizerDelegate {
    private let queue = DispatchQueue(label: "hiit.speaker", qos: .userInitiated)
    private let synthesizer = AVSpeechSynthesizer()
    private var voice: AVSpeechSynthesisVoice?
    private var keepAlive: AVAudioPlayer?
    private var generation = 0
    private var runID = 0
    private var ducking = false

    /// Read and written on the main thread only.
    var enabled = true
    var rate: Float = AVSpeechUtteranceDefaultSpeechRate

    override init() {
        super.init()
        synthesizer.delegate = self
    }

    func begin(keepRunning: Bool, voiceID: String?) {
        queue.async { [self] in
            runID += 1
            generation += 1
            ducking = false
            let session = AVAudioSession.sharedInstance()
            try? session.setCategory(.playback, mode: .voicePrompt, options: [.mixWithOthers])
            voice = VoiceCatalog.voice(id: voiceID) ?? VoiceCatalog.best()
            if keepRunning {
                try? session.setActive(true)
                startKeepAlive()
            }
        }
    }

    func speak(_ text: String) {
        guard enabled else { return }
        let rate = self.rate
        queue.async { [self] in
            generation += 1
            if synthesizer.isSpeaking {
                synthesizer.stopSpeaking(at: .immediate)
            }
            duck(true)
            let utterance = AVSpeechUtterance(string: text)
            utterance.voice = voice
            utterance.rate = rate
            utterance.volume = 1.0
            synthesizer.speak(utterance)
        }
    }

    /// Cuts off whatever is being said, but leaves the workout's audio session running.
    func silence() {
        queue.async { [self] in
            generation += 1
            synthesizer.stopSpeaking(at: .immediate)
            releaseSoon()
        }
    }

    /// Ends the workout's audio. A delay lets a final announcement finish first.
    func stop(after delay: Double = 0) {
        queue.async { [self] in
            let current = runID
            if delay <= 0 {
                runID += 1
                shutdown()
                return
            }
            queue.asyncAfter(deadline: .now() + delay) { [self] in
                guard runID == current else { return }
                runID += 1
                shutdown()
            }
        }
    }

    // MARK: Queue-confined helpers

    private func shutdown() {
        generation += 1
        synthesizer.stopSpeaking(at: .immediate)
        keepAlive?.stop()
        keepAlive = nil
        ducking = false
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
    }

    private func duck(_ on: Bool) {
        guard on != ducking else { return }
        ducking = on
        let session = AVAudioSession.sharedInstance()
        let options: AVAudioSession.CategoryOptions = on ? [.mixWithOthers, .duckOthers] : [.mixWithOthers]
        try? session.setCategory(.playback, mode: .voicePrompt, options: options)
        if keepAlive != nil || on {
            try? session.setActive(true)
        } else {
            try? session.setActive(false, options: .notifyOthersOnDeactivation)
        }
    }

    /// Lets music return to full volume once nothing has been said for a moment.
    /// The delay keeps the session ducked across the 3-2-1 countdown.
    private func releaseSoon() {
        let current = generation
        queue.asyncAfter(deadline: .now() + 1.2) { [weak self] in
            guard let self, self.generation == current, !self.synthesizer.isSpeaking else { return }
            self.duck(false)
        }
    }

    private func startKeepAlive() {
        if keepAlive == nil {
            keepAlive = try? AVAudioPlayer(data: Self.silentWAV())
            keepAlive?.numberOfLoops = -1
            keepAlive?.volume = 0
        }
        keepAlive?.play()
    }

    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        queue.async { [weak self] in self?.releaseSoon() }
    }

    /// One second of 8 kHz mono silence, as a WAV file.
    private static func silentWAV() -> Data {
        let sampleRate: UInt32 = 8000
        let dataSize = sampleRate * 2
        var data = Data()
        func text(_ s: String) { data.append(contentsOf: Array(s.utf8)) }
        func u32(_ v: UInt32) { data.append(contentsOf: withUnsafeBytes(of: v.littleEndian) { Array($0) }) }
        func u16(_ v: UInt16) { data.append(contentsOf: withUnsafeBytes(of: v.littleEndian) { Array($0) }) }
        text("RIFF"); u32(36 + dataSize); text("WAVE")
        text("fmt "); u32(16); u16(1); u16(1); u32(sampleRate); u32(sampleRate * 2); u16(2); u16(16)
        text("data"); u32(dataSize)
        data.append(Data(count: Int(dataSize)))
        return data
    }
}

final class WorkoutEngine: ObservableObject {
    @Published private(set) var steps: [WorkoutStep] = []
    @Published private(set) var index = 0
    /// Changes once per second, so the screen only redraws the number when it needs to.
    @Published private(set) var secondsLeft = 0
    @Published private(set) var isPaused = false
    @Published private(set) var isFinished = false
    @Published private(set) var isMuted = false

    /// Called once per workout with the settings it used, the seconds actually done and
    /// whether it ran to the end. Workouts ended early are reported once at least a minute is done.
    var onFinish: ((WorkoutSettings, Int, Bool) -> Void)?
    private var reported = false

    private let speaker = Speaker()
    private var current = WorkoutSettings.standard
    private var stepEnd = Date()
    private var pausedRemaining = 0.0
    private var timer: Timer?
    private var lastSecond = -1
    private var halfwayDone = false
    private var haptics = true

    private let lightImpact = UIImpactFeedbackGenerator(style: .light)
    private let heavyImpact = UIImpactFeedbackGenerator(style: .heavy)
    private let notifier = UINotificationFeedbackGenerator()

    var currentStep: WorkoutStep? {
        steps.indices.contains(index) ? steps[index] : nil
    }

    /// Seconds left in the current step, with fractions. Safe to call every frame.
    func remaining(at date: Date) -> Double {
        isPaused ? pausedRemaining : max(0, stepEnd.timeIntervalSince(date))
    }

    func progress(at date: Date) -> Double {
        guard let step = currentStep, step.duration > 0 else { return 0 }
        return min(1, max(0, 1 - remaining(at: date) / Double(step.duration)))
    }

    var workoutSeconds: Int {
        steps.reduce(0) { $0 + $1.duration } - (steps.first.map { $0.kind == .prepare ? $0.duration : 0 } ?? 0)
    }

    /// Seconds left in the whole workout, including the current step.
    var totalSecondsLeft: Int {
        guard !isFinished, steps.indices.contains(index) else { return 0 }
        return secondsLeft + steps[(index + 1)...].reduce(0) { $0 + $1.duration }
    }

    /// The next few exercises after the current step.
    var upcoming: [String] {
        guard steps.indices.contains(index) else { return [] }
        return steps[(index + 1)...].filter { $0.kind == .work }.prefix(3).map(\.title)
    }

    var overallProgress: Double {
        let total = steps.reduce(0) { $0 + $1.duration }
        guard total > 0 else { return 0 }
        return min(1, max(0, 1 - Double(totalSecondsLeft) / Double(total)))
    }

    func start(with settings: WorkoutSettings) {
        stop()
        current = settings
        speaker.enabled = settings.voiceEnabled
        speaker.rate = Float(settings.voiceRate)
        isMuted = !settings.voiceEnabled
        haptics = settings.hapticsEnabled
        steps = settings.buildSteps()
        isFinished = false
        reported = false
        isPaused = false
        guard !steps.isEmpty else { return }
        speaker.begin(keepRunning: settings.keepRunningLocked, voiceID: settings.voiceID)
        lightImpact.prepare()
        heavyImpact.prepare()
        notifier.prepare()
        enter(0, end: Date().addingTimeInterval(Double(steps[0].duration)))
        let timer = Timer(timeInterval: 0.1, repeats: true) { [weak self] _ in
            self?.tick()
        }
        RunLoop.main.add(timer, forMode: .common)
        self.timer = timer
    }

    func stop() {
        if timer != nil, !isFinished, !reported {
            reported = true
            let done = secondsDone
            if done >= 60 { onFinish?(current, done, false) }
        }
        timer?.invalidate()
        timer = nil
        speaker.stop()
    }

    /// Exercise and rest time completed so far, not counting the get-ready countdown.
    private var secondsDone: Int {
        guard steps.indices.contains(index) else { return 0 }
        let finished = steps[..<index].filter { $0.kind != .prepare }.reduce(0) { $0 + $1.duration }
        let step = steps[index]
        let current = step.kind == .prepare ? 0 : Int(Double(step.duration) - remaining(at: Date()))
        return finished + max(0, current)
    }

    func togglePause() {
        guard !isFinished, currentStep != nil else { return }
        if isPaused {
            stepEnd = Date().addingTimeInterval(pausedRemaining)
            isPaused = false
        } else {
            pausedRemaining = max(0, stepEnd.timeIntervalSinceNow)
            isPaused = true
            speaker.silence()
        }
    }

    func toggleMute() {
        isMuted.toggle()
        speaker.enabled = !isMuted
        if isMuted { speaker.silence() }
    }

    func skipForward() {
        guard !isFinished else { return }
        if index + 1 < steps.count {
            enter(index + 1, end: Date().addingTimeInterval(Double(steps[index + 1].duration)))
        } else {
            finish()
        }
    }

    func skipBack() {
        guard !isFinished, let step = currentStep else { return }
        // Restart the current step, or go to the previous one if it only just began.
        let elapsed = Double(step.duration) - remaining(at: Date())
        let target = elapsed < 2 && index > 0 ? index - 1 : index
        enter(target, end: Date().addingTimeInterval(Double(steps[target].duration)))
    }

    /// Lengthens the current step, e.g. to take a longer rest.
    func addTime(_ seconds: Int) {
        guard !isFinished, steps.indices.contains(index) else { return }
        steps[index].duration += seconds
        if isPaused {
            pausedRemaining += Double(seconds)
        } else {
            stepEnd = stepEnd.addingTimeInterval(Double(seconds))
        }
        let second = Int(remaining(at: Date()).rounded(.up))
        lastSecond = second
        secondsLeft = second
    }

    // MARK: Internals

    private func enter(_ newIndex: Int, end: Date) {
        let step = steps[newIndex]
        stepEnd = end
        isPaused = false
        halfwayDone = false
        index = newIndex
        let second = Int(max(0, end.timeIntervalSinceNow).rounded(.up))
        lastSecond = second
        secondsLeft = second
        speaker.speak(announcement(for: step))
        if haptics {
            if step.kind == .work {
                heavyImpact.impactOccurred()
            } else {
                lightImpact.impactOccurred()
            }
        }
    }

    private func announcement(for step: WorkoutStep) -> String {
        switch step.kind {
        case .prepare:
            return "Get ready. First up, \(step.next ?? "")"
        case .work:
            if step.round > 1 && step.exerciseNumber == 1 {
                return "Round \(step.round). \(step.title)"
            }
            return step.title
        case .rest:
            guard let next = step.next else { return "Rest" }
            // Keep it short on brief rests so it finishes before the countdown.
            return step.duration < 8 ? "Next, \(next)" : "Rest. Next up, \(next)"
        }
    }

    private func finish() {
        timer?.invalidate()
        timer = nil
        secondsLeft = 0
        isFinished = true
        speaker.speak("Workout complete. Great job!")
        speaker.stop(after: 5)
        if haptics { notifier.notificationOccurred(.success) }
        if !reported {
            reported = true
            onFinish?(current, workoutSeconds, true)
        }
    }

    private func tick() {
        guard !isPaused, !isFinished, !steps.isEmpty else { return }
        var remaining = stepEnd.timeIntervalSinceNow
        if remaining <= 0 {
            // Step times chain from the previous step's end, so there's no drift, and if the
            // app was suspended for a while this catches up to wherever the workout should be.
            var next = index
            var end = stepEnd
            while end.timeIntervalSinceNow <= 0 {
                next += 1
                if next >= steps.count {
                    finish()
                    return
                }
                end = end.addingTimeInterval(Double(steps[next].duration))
            }
            enter(next, end: end)
            remaining = end.timeIntervalSinceNow
        }
        let second = Int(remaining.rounded(.up))
        guard second != lastSecond else { return }
        lastSecond = second
        secondsLeft = second
        if (1...3).contains(second) {
            speaker.speak("\(second)")
            if haptics { lightImpact.impactOccurred() }
        } else if let step = currentStep, current.halfwayCallout, step.kind == .work,
                  step.duration >= 20, !halfwayDone, second == step.duration / 2 {
            halfwayDone = true
            speaker.speak("Halfway")
        }
    }
}
