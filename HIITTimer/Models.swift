import Foundation

struct Exercise: Identifiable, Codable, Equatable {
    var id = UUID()
    var name: String
    var duration: Int
    var enabled = true
    /// An animation picked by the person; nil means "match it from the name".
    var animationKey: String?

    /// What the 3D figure shows for this exercise.
    var figureID: String { animationKey.map { "key:" + $0 } ?? name }
}

struct Preset: Identifiable {
    let name: String
    let work: Int
    let rest: Int
    var id: String { name }
}

/// A whole workout the person saved under a name.
struct CustomPreset: Identifiable, Codable, Equatable {
    var id = UUID()
    var name: String
    var exercises: [Exercise]
    var rest: Int
    var rounds: Int
    var prepareSeconds: Int

    var totalSeconds: Int {
        var copy = WorkoutSettings(exercises: exercises)
        copy.rest = rest
        copy.rounds = rounds
        return copy.totalSeconds
    }
}

struct WorkoutSettings: Codable, Equatable {
    var exercises: [Exercise]
    var rest = 15
    var rounds = 1
    var prepareSeconds = 10
    var voiceEnabled = true
    var voiceRate = 0.5
    var voiceID: String?
    var halfwayCallout = true
    var hapticsEnabled = true
    var keepRunningLocked = true
    var figureSkin = 1
    var figureOutfit = 0
    var customPresets: [CustomPreset] = []
    /// Personal versions of the built-in programs, keyed by program id.
    var programEdits: [String: [Exercise]] = [:]

    static let defaultDuration = 40

    static let defaultNames = [
        "Pushups", "Pull Ups", "Squats", "Calf Raises", "Wall Sits", "Planks",
        "Burpees", "Side Plank Right", "Side Plank Left", "Mountain Climbers",
        "Lunges", "Diamond Pushups", "Wide Pushups", "Russian Twists",
        "Bicycle Crunches",
    ]

    static let presets = [
        Preset(name: "Beginner · 30s / 30s", work: 30, rest: 30),
        Preset(name: "Standard · 40s / 20s", work: 40, rest: 20),
        Preset(name: "Endurance · 45s / 15s", work: 45, rest: 15),
        Preset(name: "Tabata · 20s / 10s", work: 20, rest: 10),
        Preset(name: "Hardcore · 50s / 10s", work: 50, rest: 10),
    ]

    static var standard: WorkoutSettings {
        WorkoutSettings(exercises: defaultNames.map { Exercise(name: $0, duration: defaultDuration) })
    }

    init(exercises: [Exercise]) {
        self.exercises = exercises
    }

    // Settings saved by older versions lack the newer keys, so every field falls back to its default.
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        exercises = try c.decode([Exercise].self, forKey: .exercises)
        rest = try c.decodeIfPresent(Int.self, forKey: .rest) ?? 15
        rounds = try c.decodeIfPresent(Int.self, forKey: .rounds) ?? 1
        prepareSeconds = try c.decodeIfPresent(Int.self, forKey: .prepareSeconds) ?? 10
        voiceEnabled = try c.decodeIfPresent(Bool.self, forKey: .voiceEnabled) ?? true
        voiceRate = try c.decodeIfPresent(Double.self, forKey: .voiceRate) ?? 0.5
        voiceID = try c.decodeIfPresent(String.self, forKey: .voiceID)
        halfwayCallout = try c.decodeIfPresent(Bool.self, forKey: .halfwayCallout) ?? true
        hapticsEnabled = try c.decodeIfPresent(Bool.self, forKey: .hapticsEnabled) ?? true
        keepRunningLocked = try c.decodeIfPresent(Bool.self, forKey: .keepRunningLocked) ?? true
        figureSkin = try c.decodeIfPresent(Int.self, forKey: .figureSkin) ?? 1
        figureOutfit = try c.decodeIfPresent(Int.self, forKey: .figureOutfit) ?? 0
        customPresets = try c.decodeIfPresent([CustomPreset].self, forKey: .customPresets) ?? []
        programEdits = try c.decodeIfPresent([String: [Exercise]].self, forKey: .programEdits) ?? [:]
    }

    var figureStyle: FigureStyle { FigureStyle(skin: figureSkin, outfit: figureOutfit) }

    var activeExercises: [Exercise] { exercises.filter(\.enabled) }

    /// Total workout time in seconds, excluding the get-ready countdown.
    var totalSeconds: Int {
        let active = activeExercises
        guard !active.isEmpty else { return 0 }
        let work = active.reduce(0) { $0 + $1.duration } * rounds
        let rests = (active.count * rounds - 1) * rest
        return work + rests
    }

    mutating func saveCustomPreset(named name: String) {
        customPresets.append(CustomPreset(name: name, exercises: exercises, rest: rest,
                                          rounds: rounds, prepareSeconds: prepareSeconds))
    }

    /// Overwrites a saved preset with the workout as it is set up now.
    mutating func updateCustomPreset(_ id: UUID) {
        guard let i = customPresets.firstIndex(where: { $0.id == id }) else { return }
        customPresets[i].exercises = exercises
        customPresets[i].rest = rest
        customPresets[i].rounds = rounds
        customPresets[i].prepareSeconds = prepareSeconds
    }

    mutating func apply(_ preset: CustomPreset) {
        exercises = preset.exercises
        rest = preset.rest
        rounds = preset.rounds
        prepareSeconds = preset.prepareSeconds
    }

    func matches(_ preset: CustomPreset) -> Bool {
        exercises == preset.exercises && rest == preset.rest && rounds == preset.rounds
            && prepareSeconds == preset.prepareSeconds
    }

    mutating func apply(_ preset: Preset) {
        for i in exercises.indices {
            exercises[i].duration = preset.work
        }
        rest = preset.rest
    }
}

enum StepKind {
    case prepare, work, rest
}

struct WorkoutStep {
    var kind: StepKind
    var title: String
    var duration: Int
    var next: String?
    /// Figure ids (see `Exercise.figureID`) for this step and the one after it.
    var figure: String
    var nextFigure: String?
    var round: Int
    var exerciseNumber: Int
}

extension WorkoutSettings {
    func buildSteps() -> [WorkoutStep] {
        let active = activeExercises
        guard !active.isEmpty else { return [] }
        var steps = [
            WorkoutStep(kind: .prepare, title: "Get Ready", duration: prepareSeconds,
                        next: active[0].name, figure: active[0].figureID, nextFigure: active[0].figureID,
                        round: 1, exerciseNumber: 0)
        ]
        for round in 1...rounds {
            for (i, exercise) in active.enumerated() {
                let isLast = round == rounds && i == active.count - 1
                let following: Exercise? = isLast ? nil : active[(i + 1) % active.count]
                let next = following?.name
                let nextFigure = following?.figureID
                steps.append(WorkoutStep(kind: .work, title: exercise.name, duration: exercise.duration,
                                         next: next, figure: exercise.figureID, nextFigure: nextFigure,
                                         round: round, exerciseNumber: i + 1))
                if !isLast && rest > 0 {
                    steps.append(WorkoutStep(kind: .rest, title: "Rest", duration: rest,
                                             next: next, figure: nextFigure ?? exercise.figureID,
                                             nextFigure: nextFigure, round: round, exerciseNumber: i + 1))
                }
            }
        }
        return steps
    }
}

final class SettingsStore: ObservableObject {
    private static let key = "workoutSettings.v1"

    @Published var settings: WorkoutSettings {
        didSet {
            if let data = try? JSONEncoder().encode(settings) {
                UserDefaults.standard.set(data, forKey: Self.key)
            }
        }
    }

    init() {
        if let data = UserDefaults.standard.data(forKey: Self.key),
           let saved = try? JSONDecoder().decode(WorkoutSettings.self, from: data) {
            settings = saved
        } else {
            settings = .standard
        }
    }
}

// MARK: - History

struct WorkoutRecord: Identifiable, Codable {
    var id = UUID()
    var date: Date
    var seconds: Int
    var exercises: Int
    var rounds: Int
    /// False when the workout was ended early. Older records have no value and were complete.
    var completed: Bool?
}

struct DayTotal: Identifiable {
    let date: Date
    let minutes: Double
    var id: Date { date }
}

/// Everything needed to restore the app on another phone or after a reinstall.
struct Backup: Codable {
    var settings: WorkoutSettings
    var records: [WorkoutRecord]
    var exported: Date
}

final class HistoryStore: ObservableObject {
    private static let key = "workoutHistory.v1"

    @Published private(set) var records: [WorkoutRecord] = []

    init() {
        if let data = UserDefaults.standard.data(forKey: Self.key),
           let saved = try? JSONDecoder().decode([WorkoutRecord].self, from: data) {
            records = saved
        }
    }

    func add(_ record: WorkoutRecord) {
        records.insert(record, at: 0)
        if records.count > 500 { records.removeLast(records.count - 500) }
        save()
    }

    func delete(at offsets: IndexSet) {
        records.remove(atOffsets: offsets)
        save()
    }

    var totalSeconds: Int { records.reduce(0) { $0 + $1.seconds } }

    func replace(with records: [WorkoutRecord]) {
        self.records = records.sorted { $0.date > $1.date }
        save()
    }

    /// Workout minutes for each of the last `days` days, oldest first.
    func dailyMinutes(days: Int = 7) -> [DayTotal] {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        return (0..<days).reversed().compactMap { offset in
            guard let day = calendar.date(byAdding: .day, value: -offset, to: today) else { return nil }
            let seconds = records.filter { calendar.isDate($0.date, inSameDayAs: day) }.reduce(0) { $0 + $1.seconds }
            return DayTotal(date: day, minutes: Double(seconds) / 60)
        }
    }

    /// Workouts done since the start of this week.
    var thisWeek: [WorkoutRecord] {
        guard let start = Calendar.current.dateInterval(of: .weekOfYear, for: Date())?.start else { return [] }
        return records.filter { $0.date >= start }
    }

    /// Consecutive days with a workout, ending today (or yesterday, so the streak survives until tonight).
    var currentStreak: Int {
        let calendar = Calendar.current
        let days = Set(records.map { calendar.startOfDay(for: $0.date) })
        var day = calendar.startOfDay(for: Date())
        if !days.contains(day), let yesterday = calendar.date(byAdding: .day, value: -1, to: day) {
            day = yesterday
        }
        var streak = 0
        while days.contains(day) {
            streak += 1
            guard let previous = calendar.date(byAdding: .day, value: -1, to: day) else { break }
            day = previous
        }
        return streak
    }

    private func save() {
        if let data = try? JSONEncoder().encode(records) {
            UserDefaults.standard.set(data, forKey: Self.key)
        }
    }
}

func formatTime(_ seconds: Int) -> String {
    String(format: "%d:%02d", seconds / 60, seconds % 60)
}
