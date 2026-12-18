import SwiftUI

/// A ready-made workout plan. Loading one replaces the exercise list on the home page.
struct WorkoutProgram: Identifiable {
    struct Item {
        let name: String
        let key: String
        var seconds: Int? = nil
    }

    let id: String
    let name: String
    let focus: String
    let summary: String
    let icon: String
    let colors: [Color]
    let work: Int
    let rest: Int
    let rounds: Int
    let prepare: Int
    let items: [Item]

    var exercises: [Exercise] {
        items.map { Exercise(name: $0.name, duration: $0.seconds ?? work, animationKey: $0.key) }
    }

    func preset(with exercises: [Exercise]) -> CustomPreset {
        CustomPreset(name: name, exercises: exercises, rest: rest, rounds: rounds, prepareSeconds: prepare)
    }
}

extension WorkoutProgram {
    static let all: [WorkoutProgram] = [classic, core, arms, glutes, legs, stretch]

    static let classic = WorkoutProgram(
        id: "classic", name: "Classic 7-Minute", focus: "Full body",
        summary: "The research-backed circuit: 13 bodyweight moves, 30 seconds each with 10 seconds to switch. Alternates big muscle groups so one recovers while the next works. Repeat 2–3 rounds for a bigger session.",
        icon: "bolt.heart.fill", colors: [Color(red: 1, green: 0.36, blue: 0.24), Color(red: 1, green: 0.62, blue: 0.2)],
        work: 30, rest: 10, rounds: 1, prepare: 10,
        items: [
            Item(name: "Jumping Jacks", key: "jumpingJacks"),
            Item(name: "Wall Sit", key: "wallSits"),
            Item(name: "Push-ups", key: "pushups"),
            Item(name: "Crunches", key: "crunches"),
            Item(name: "Step-ups onto Chair", key: "stepUps"),
            Item(name: "Squats", key: "squats"),
            Item(name: "Tricep Dips on Chair", key: "tricepDips"),
            Item(name: "Plank", key: "planks"),
            Item(name: "High Knees", key: "highKnees"),
            Item(name: "Lunges", key: "lunges"),
            Item(name: "Push-up & Rotation", key: "pushupRotation"),
            Item(name: "Side Plank Right", key: "sidePlankRight"),
            Item(name: "Side Plank Left", key: "sidePlankLeft"),
        ]
    )

    static let core = WorkoutProgram(
        id: "core", name: "Core Crusher", focus: "Abs",
        summary: "Front, side and lower abs plus the back of the core, with a few full-body bursts to keep the heart rate up.",
        icon: "flame.fill", colors: [Color(red: 0.98, green: 0.25, blue: 0.45), Color(red: 0.62, green: 0.2, blue: 0.95)],
        work: 30, rest: 10, rounds: 1, prepare: 10,
        items: [
            Item(name: "Jump Squats", key: "jumpSquats"),
            Item(name: "Reverse Crunches", key: "reverseCrunches"),
            Item(name: "Straight-arm Plank", key: "highPlank"),
            Item(name: "Russian Twists", key: "russianTwists"),
            Item(name: "Bird Dog", key: "birdDog"),
            Item(name: "Burpees", key: "burpees"),
            Item(name: "Long-arm Crunches", key: "crunches"),
            Item(name: "Single-leg Bridge", key: "oneLegBridge"),
            Item(name: "Single-leg Push-ups", key: "oneLegPushup"),
            Item(name: "Plank", key: "planks"),
            Item(name: "Cross-arm Crunches", key: "crunches"),
            Item(name: "Mountain Climbers", key: "mountainClimbers"),
            Item(name: "Glute Bridge", key: "gluteBridges"),
            Item(name: "Bicycle Crunches", key: "bicycleCrunches"),
        ]
    )

    static let arms = WorkoutProgram(
        id: "arms", name: "Arm Sculpt", focus: "Arms & shoulders",
        summary: "Chest, triceps and shoulders with no equipment but a chair, finishing with stretches to loosen up.",
        icon: "figure.strengthtraining.functional", colors: [Color(red: 0.2, green: 0.55, blue: 1), Color(red: 0.25, green: 0.85, blue: 0.95)],
        work: 30, rest: 10, rounds: 1, prepare: 10,
        items: [
            Item(name: "Side Arm Raises", key: "sideArmRaise"),
            Item(name: "Push-ups", key: "pushups"),
            Item(name: "Tricep Dips on Chair", key: "tricepDips"),
            Item(name: "Diamond Push-ups", key: "diamondPushups"),
            Item(name: "Punches", key: "punches"),
            Item(name: "Up-down Plank", key: "upDownPlank"),
            Item(name: "Shoulder Stretch", key: "shoulderStretch", seconds: 20),
            Item(name: "Arm Circles", key: "armCircles"),
            Item(name: "Reverse Push-ups", key: "pushups"),
            Item(name: "Fast Punches", key: "punches"),
            Item(name: "Single-leg Push-ups", key: "oneLegPushup"),
            Item(name: "Plank Shoulder Taps", key: "plankTaps"),
            Item(name: "Triceps Stretch Left", key: "tricepsStretch", seconds: 20),
            Item(name: "Triceps Stretch Right", key: "tricepsStretch", seconds: 20),
        ]
    )

    static let glutes = WorkoutProgram(
        id: "glutes", name: "Glute Builder", focus: "Glutes",
        summary: "Squats, bridges and kicks that hit the glutes from every angle. Left and right sides are worked separately.",
        icon: "figure.cross.training", colors: [Color(red: 1, green: 0.42, blue: 0.62), Color(red: 1, green: 0.66, blue: 0.4)],
        work: 30, rest: 10, rounds: 1, prepare: 10,
        items: [
            Item(name: "Squats", key: "squats"),
            Item(name: "Froggy Glute Lifts", key: "froggyLifts"),
            Item(name: "Lunges", key: "lunges"),
            Item(name: "Glute Bridge", key: "gluteBridges"),
            Item(name: "Donkey Kicks Left", key: "donkeyKicks"),
            Item(name: "Split Squat Right", key: "splitSquat"),
            Item(name: "Fire Hydrant Left", key: "fireHydrant"),
            Item(name: "Fire Hydrant Right", key: "fireHydrant"),
            Item(name: "Plié Squats", key: "sumoSquats"),
            Item(name: "Donkey Kicks Right", key: "donkeyKicks"),
            Item(name: "Sumo Squat Calf Raises", key: "sumoCalfRaises"),
            Item(name: "Split Squat Left", key: "splitSquat"),
        ]
    )

    static let legs = WorkoutProgram(
        id: "legs", name: "Leg Day", focus: "Legs",
        summary: "Calves, quads, hamstrings and inner and outer thighs, with plyometric hops to build power.",
        icon: "figure.run", colors: [Color(red: 0.18, green: 0.8, blue: 0.5), Color(red: 0.15, green: 0.6, blue: 0.95)],
        work: 30, rest: 10, rounds: 1, prepare: 10,
        items: [
            Item(name: "Calf Raises", key: "calfRaises"),
            Item(name: "Curtsy Lunges", key: "curtsyLunges"),
            Item(name: "Single-leg Calf Raise Left", key: "singleLegCalfRaise"),
            Item(name: "Side Lunges", key: "sideLunges"),
            Item(name: "Lunge Knee Hops Left", key: "lungeKneeHop"),
            Item(name: "Single-leg Calf Raise Right", key: "singleLegCalfRaise"),
            Item(name: "Inner-thigh Lift Left", key: "bottomLegLift"),
            Item(name: "Inner-thigh Lift Right", key: "bottomLegLift"),
            Item(name: "Lunge Knee Hops Right", key: "lungeKneeHop"),
            Item(name: "Side Leg Circles Left", key: "sideLegCircles"),
            Item(name: "Side Leg Circles Right", key: "sideLegCircles"),
            Item(name: "Reverse Lunge & Kick Left", key: "reverseLungeKick"),
            Item(name: "Reverse Lunge & Kick Right", key: "reverseLungeKick"),
        ]
    )

    static let stretch = WorkoutProgram(
        id: "stretch", name: "Bedtime Stretch", focus: "Stretch & recover",
        summary: "Slow holds to release hips, calves, shoulders and back before sleep. Breathe out as you sink into each stretch.",
        icon: "moon.stars.fill", colors: [Color(red: 0.38, green: 0.34, blue: 0.95), Color(red: 0.62, green: 0.5, blue: 1)],
        work: 30, rest: 5, rounds: 1, prepare: 10,
        items: [
            Item(name: "Kneeling Lunge Stretch Left", key: "kneelingLungeStretch"),
            Item(name: "Kneeling Lunge Stretch Right", key: "kneelingLungeStretch"),
            Item(name: "Calf Stretch Left", key: "calfStretch"),
            Item(name: "Calf Stretch Right", key: "calfStretch"),
            Item(name: "Triceps Stretch Left", key: "tricepsStretch"),
            Item(name: "Triceps Stretch Right", key: "tricepsStretch"),
            Item(name: "Cat-Cow", key: "catCow"),
            Item(name: "Cobra Stretch", key: "cobra"),
            Item(name: "Child's Pose", key: "childsPose"),
            Item(name: "Spinal Twist Left", key: "spinalTwist"),
            Item(name: "Spinal Twist Right", key: "spinalTwist"),
        ]
    )
}

extension WorkoutSettings {
    /// The program's exercises, with the person's edits if they made any.
    func exercises(for program: WorkoutProgram) -> [Exercise] {
        programEdits[program.id] ?? program.exercises
    }

    func preset(for program: WorkoutProgram) -> CustomPreset {
        program.preset(with: exercises(for: program))
    }

    func isEdited(_ program: WorkoutProgram) -> Bool {
        programEdits[program.id] != nil
    }

    /// Saves a personal version of a program; matching the original clears the edit.
    mutating func setExercises(_ list: [Exercise], for program: WorkoutProgram) {
        func signature(_ e: [Exercise]) -> [String] {
            e.map { "\($0.name)|\($0.duration)|\($0.animationKey ?? "")" }
        }
        if signature(list) == signature(program.exercises) {
            programEdits[program.id] = nil
        } else {
            programEdits[program.id] = list.map { var e = $0; e.enabled = true; return e }
        }
    }

    /// Every exercise the person has in their workout, presets or edited programs, once each.
    var exerciseLibrary: [Exercise] {
        var seen = Set<String>()
        var result: [Exercise] = []
        let all = exercises + customPresets.flatMap(\.exercises) + programEdits.keys.sorted().flatMap { programEdits[$0] ?? [] }
        for e in all where seen.insert(e.name.lowercased()).inserted {
            result.append(e)
        }
        return result
    }

    /// The same workout, ignoring exercise ids.
    func isSameWorkout(_ preset: CustomPreset) -> Bool {
        rest == preset.rest && rounds == preset.rounds
            && exercises.map { [$0.name, "\($0.duration)", "\($0.enabled)"] }
                == preset.exercises.map { [$0.name, "\($0.duration)", "\($0.enabled)"] }
    }

    func isLoaded(_ program: WorkoutProgram) -> Bool {
        exercises.map(\.name) == exercises(for: program).map(\.name)
    }

    /// Whether the current workout would be lost by loading something else.
    var isUnsaved: Bool {
        !exercises.isEmpty
            && !customPresets.contains { isSameWorkout($0) }
            && !WorkoutProgram.all.contains { isLoaded($0) }
    }

    /// Loads a program. An unsaved workout is kept as the "My workout" preset first.
    mutating func load(_ program: WorkoutProgram) {
        if isUnsaved {
            if let i = customPresets.firstIndex(where: { $0.name == Self.autoSaveName }) {
                updateCustomPreset(customPresets[i].id)
            } else {
                saveCustomPreset(named: Self.autoSaveName)
            }
        }
        var plan = preset(for: program)
        plan.exercises = plan.exercises.map { var e = $0; e.id = UUID(); e.enabled = true; return e }
        apply(plan)
    }

    static let autoSaveName = "My workout"
}

/// Short, original coaching cues for each animation.
enum FormTips {
    static func tip(for key: String) -> String? { tips[key] }

    private static let tips: [String: String] = [
        "pushups": "Hands under shoulders, body in one straight line. Lower your chest to a fist's height from the floor.",
        "diamondPushups": "Touch thumbs and index fingers under your chest. Keep elbows tucked close to your ribs.",
        "widePushups": "Hands wider than shoulders. Lower slowly and feel it across the chest.",
        "pullUps": "Start from a dead hang, pull your chest to the bar, then lower all the way with control.",
        "tricepDips": "Hands on the edge of a sturdy chair, fingers forward. Bend elbows straight back to 90°.",
        "squats": "Feet shoulder-width, weight in the heels. Sit back until thighs are parallel, chest up.",
        "jumpSquats": "Squat down, then explode up. Land softly through the balls of your feet into the next squat.",
        "lunges": "Step forward and drop the back knee toward the floor. Front knee stays over the ankle.",
        "stepUps": "Drive through the heel on the chair to stand tall. Use a stable chair against a wall.",
        "calfRaises": "Rise onto the balls of your feet, pause at the top, lower slowly.",
        "wallSits": "Back flat on the wall, knees at 90° over your ankles. Breathe and hold.",
        "gluteBridges": "Feet flat, heels close. Squeeze your glutes to lift the hips into a straight line.",
        "donkeyKicks": "On all fours, keep the knee bent and press the heel up toward the ceiling.",
        "planks": "Elbows under shoulders, squeeze glutes and abs. Don't let the hips sag.",
        "sidePlankRight": "Elbow under shoulder, hips stacked and lifted. Keep a straight line head to heels.",
        "sidePlankLeft": "Elbow under shoulder, hips stacked and lifted. Keep a straight line head to heels.",
        "mountainClimbers": "From a high plank, drive knees to chest quickly while hips stay level.",
        "burpees": "Squat, jump the feet back to a plank, jump them in, then leap up with arms overhead.",
        "jumpingJacks": "Jump feet wide while raising arms overhead, then back together. Stay light on your feet.",
        "highKnees": "Run in place, bringing knees to hip height. Pump your arms.",
        "buttKicks": "Jog in place, kicking heels up toward your glutes.",
        "crunches": "Knees bent, lift your shoulder blades by tightening the abs. Don't pull on your neck.",
        "sitUps": "Feet anchored, curl all the way up to sitting, then roll down slowly.",
        "bicycleCrunches": "Bring opposite elbow to knee while the other leg extends. Slow and controlled.",
        "russianTwists": "Lean back with a straight spine, feet up if you can, and rotate side to side.",
        "legRaises": "Lower back pressed down. Lift straight legs to vertical, lower without touching the floor.",
        "flutterKicks": "Legs a few inches off the floor, kick up and down in small quick movements.",
        "superman": "Lying face down, lift arms, chest and legs together. Hold briefly at the top.",
        "march": "March on the spot, lifting knees and swinging arms.",
        "pushupRotation": "Do a push-up, then rotate into a side plank with your arm to the ceiling. Alternate sides.",
        "oneLegPushup": "Push-up with one foot lifted. Keep hips square to the floor. Switch legs halfway.",
        "upDownPlank": "From a forearm plank, press up to straight arms one hand at a time, then back down.",
        "plankTaps": "High plank with feet wide. Tap each hand to the opposite shoulder without rocking the hips.",
        "highPlank": "Hands under shoulders, arms straight. Brace the core and hold a straight line.",
        "sideArmRaise": "Raise straight arms out to shoulder height, then lower slowly.",
        "armCircles": "Arms straight out to the sides, make small fast circles. Reverse halfway.",
        "punches": "Soft knees, guard up. Throw quick straight punches, rotating through the torso.",
        "sumoSquats": "Wide stance, toes turned out. Sit straight down, knees tracking over toes.",
        "sumoCalfRaises": "Hold a wide squat and lift your heels up and down.",
        "splitSquat": "Staggered stance. Drop straight down until the back knee nearly touches the floor.",
        "sideLunges": "Step wide to one side, sit back into that hip with the other leg straight.",
        "curtsyLunges": "Step one leg diagonally behind the other and bend both knees, as in a curtsy.",
        "lungeKneeHop": "From a lunge, drive the back knee up and hop off the front foot. Land softly.",
        "reverseLungeKick": "Step back into a lunge, then drive up and kick that leg forward.",
        "singleLegCalfRaise": "Stand on one foot, holding a wall for balance. Rise high and lower slowly.",
        "oneLegBridge": "One foot on the floor, the other leg up. Lift the hips without letting them tilt.",
        "froggyLifts": "Lying face down, knees bent and heels together. Lift your knees off the floor by squeezing the glutes.",
        "fireHydrant": "On all fours, lift a bent knee out to the side to hip height. Keep the hips level.",
        "birdDog": "On all fours, reach the opposite arm and leg out long. Pause, return, switch.",
        "reverseCrunches": "Lying down, curl your knees toward your chest so the hips lift off the floor.",
        "sideLyingLegLift": "Lying on your side, raise the top leg with toes facing forward.",
        "sideLegCircles": "Lying on your side, lift the top leg and draw small circles. Reverse halfway.",
        "bottomLegLift": "Lying on your side, cross the top foot in front and lift the bottom leg.",
        "kneelingLungeStretch": "Kneel in a lunge and shift the hips forward until you feel the front of the back hip stretch.",
        "calfStretch": "Hands on a wall, one leg back with the heel down. Lean in gently.",
        "tricepsStretch": "Reach one hand down your back and gently press the elbow with the other hand.",
        "shoulderStretch": "Pull one straight arm across your chest with the other forearm. Keep shoulders down.",
        "catCow": "On all fours, round your back up as you breathe out, then arch and look up as you breathe in.",
        "cobra": "Lying face down, press through the hands to lift your chest. Keep hips on the floor.",
        "childsPose": "Kneel, sit back on your heels and reach your arms forward. Relax into the floor.",
        "spinalTwist": "Lying on your back, drop both knees to one side and look the other way.",
    ]
}

// MARK: - Views

struct ProgramCard: View {
    let program: WorkoutProgram
    let exercises: [Exercise]
    let totalSeconds: Int
    let edited: Bool
    let selected: Bool
    let style: FigureStyle

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .top) {
                Image(systemName: selected ? "checkmark" : program.icon)
                    .font(.system(size: 17, weight: .bold))
                    .frame(width: 36, height: 36)
                    .background(Color.white.opacity(selected ? 0.35 : 0.2), in: Circle())
                Spacer()
                FigureThumbnail(name: exercises.first?.figureID ?? "key:march", style: style)
                    .frame(width: 76, height: 76)
                    .padding(.trailing, -6)
                    .padding(.top, -6)
            }
            Spacer(minLength: 0)
            HStack(spacing: 4) {
                Text(program.focus.uppercased())
                if edited {
                    Text("· EDITED")
                }
            }
            .font(.caption2.weight(.heavy))
            .opacity(0.8)
            Text(program.name)
                .font(.system(.headline, design: .rounded).weight(.bold))
                .lineLimit(1)
                .minimumScaleFactor(0.8)
            Text("\(exercises.count) moves · \(formatTime(totalSeconds))")
                .font(.caption.weight(.semibold))
                .opacity(0.85)
        }
        .foregroundStyle(.white)
        .padding(14)
        .frame(width: 170, height: 170)
        .background(
            LinearGradient(colors: program.colors, startPoint: .topLeading, endPoint: .bottomTrailing),
            in: RoundedRectangle(cornerRadius: 24, style: .continuous)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .strokeBorder(Color.white.opacity(selected ? 0.9 : 0), lineWidth: 2.5)
        )
    }
}

struct ProgramDetailView: View {
    let program: WorkoutProgram
    let style: FigureStyle
    let onLoad: () -> Void
    let onStart: () -> Void

    @EnvironmentObject private var store: SettingsStore
    @Environment(\.dismiss) private var dismiss
    @State private var preview: String?
    @State private var editing = false

    private var exercises: [Exercise] { store.settings.exercises(for: program) }

    var body: some View {
        ZStack(alignment: .bottom) {
            Theme.background.ignoresSafeArea()
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    header
                    stats
                    Text(program.summary)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    if store.settings.isUnsaved {
                        Label("Your current workout will be saved as the “\(WorkoutSettings.autoSaveName)” preset, so you can switch back any time.",
                              systemImage: "tray.and.arrow.down.fill")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                            .padding(12)
                            .background(Theme.card, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                    }
                    HStack(alignment: .firstTextBaseline) {
                        Text("Exercises")
                            .font(.system(.title3, design: .rounded).weight(.bold))
                        if store.settings.isEdited(program) {
                            Text("Edited")
                                .font(.caption.weight(.bold))
                                .padding(.horizontal, 8)
                                .padding(.vertical, 3)
                                .background(Color.white.opacity(0.12), in: Capsule())
                        }
                        Spacer()
                        Button {
                            Haptics.tap()
                            editing = true
                        } label: {
                            Label("Edit", systemImage: "slider.horizontal.3")
                                .font(.subheadline.weight(.semibold))
                        }
                    }
                    VStack(spacing: 10) {
                        ForEach(Array(exercises.enumerated()), id: \.element.id) { index, exercise in
                            row(index: index, exercise: exercise)
                        }
                    }
                    Text("Tap Edit to swap in your own exercises, add or remove moves, change their order or set how long each one lasts.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
                .padding(20)
                .padding(.bottom, 120)
            }
            buttons
        }
        .preferredColorScheme(.dark)
        .sheet(isPresented: $editing) {
            ProgramEditorView(program: program, style: style)
                .environmentObject(store)
        }
    }

    private var header: some View {
        ZStack(alignment: .topTrailing) {
            HStack(alignment: .bottom) {
                VStack(alignment: .leading, spacing: 6) {
                    Image(systemName: program.icon)
                        .font(.system(size: 22, weight: .bold))
                        .frame(width: 46, height: 46)
                        .background(Color.white.opacity(0.2), in: Circle())
                    Spacer(minLength: 0)
                    Text(program.focus.uppercased())
                        .font(.caption.weight(.heavy))
                        .opacity(0.85)
                    Text(program.name)
                        .font(.system(.title, design: .rounded).weight(.heavy))
                        .lineLimit(2)
                        .minimumScaleFactor(0.7)
                }
                Spacer()
                Figure3DView(animation: FigureLibrary.animation(for: preview ?? exercises.first?.figureID ?? "key:march"),
                             style: style, paused: false, yaw: 0, autoOrbit: true)
                    .frame(width: 140, height: 160)
            }
            Button {
                dismiss()
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 15, weight: .bold))
                    .frame(width: 34, height: 34)
                    .background(Color.black.opacity(0.25), in: Circle())
            }
            .accessibilityLabel("Close")
        }
        .foregroundStyle(.white)
        .padding(18)
        .frame(height: 210)
        .background(
            LinearGradient(colors: program.colors, startPoint: .topLeading, endPoint: .bottomTrailing),
            in: RoundedRectangle(cornerRadius: 28, style: .continuous)
        )
    }

    private var stats: some View {
        HStack(spacing: 10) {
            stat(formatTime(store.settings.preset(for: program).totalSeconds), "Total")
            stat("\(exercises.count)", "Moves")
            stat("\(program.rest)s", "Rest")
        }
    }

    private func stat(_ value: String, _ label: String) -> some View {
        VStack(spacing: 2) {
            Text(value)
                .font(.system(.headline, design: .rounded).weight(.bold))
                .monospacedDigit()
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(Theme.card, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private func row(index: Int, exercise: Exercise) -> some View {
        Button {
            Haptics.select()
            withAnimation { preview = exercise.figureID }
        } label: {
            HStack(spacing: 12) {
                FigureThumbnail(name: exercise.figureID, style: style)
                    .frame(width: 58, height: 58)
                    .background(Color.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                VStack(alignment: .leading, spacing: 3) {
                    HStack {
                        Text("\(index + 1). \(exercise.name)")
                            .font(.subheadline.weight(.bold))
                            .foregroundStyle(.white)
                        Spacer()
                        Text("\(exercise.duration)s")
                            .font(.caption.weight(.semibold))
                            .monospacedDigit()
                            .foregroundStyle(.secondary)
                    }
                    if let tip = FormTips.tip(for: FigureLibrary.key(for: exercise.figureID)) {
                        Text(tip)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.leading)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
            .padding(10)
            .background(Theme.card, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .strokeBorder(preview == exercise.figureID ? program.colors[0] : Color.white.opacity(0.06), lineWidth: 1.5)
            )
        }
        .buttonStyle(PressableStyle())
    }

    private var buttons: some View {
        HStack(spacing: 12) {
            Button {
                Haptics.tap()
                onLoad()
                dismiss()
            } label: {
                Label("Load", systemImage: "square.and.arrow.down")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(Theme.card, in: Capsule())
                    .foregroundStyle(.white)
            }
            .buttonStyle(PressableStyle())
            Button {
                Haptics.tap()
                onStart()
            } label: {
                Label("Start now", systemImage: "play.fill")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(
                        LinearGradient(colors: program.colors, startPoint: .leading, endPoint: .trailing),
                        in: Capsule()
                    )
                    .foregroundStyle(.white)
            }
            .buttonStyle(PressableStyle())
            .disabled(exercises.isEmpty)
        }
        .padding(.horizontal, 20)
        .padding(.top, 12)
        .padding(.bottom, 8)
        .background(.ultraThinMaterial)
    }
}

/// Edits a program's exercise list: replace, add, remove, reorder and set durations.
struct ProgramEditorView: View {
    let program: WorkoutProgram
    let style: FigureStyle

    @EnvironmentObject private var store: SettingsStore
    @Environment(\.dismiss) private var dismiss
    @State private var items: [Exercise] = []
    @State private var loaded = false
    @State private var picking: PickTarget?
    @State private var confirmReset = false

    enum PickTarget: Identifiable {
        case add
        case replace(UUID)

        var id: String {
            switch self {
            case .add: return "add"
            case .replace(let id): return id.uuidString
            }
        }
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    ForEach($items) { $item in
                        HStack(spacing: 12) {
                            Button {
                                Haptics.tap()
                                picking = .replace(item.id)
                            } label: {
                                HStack(spacing: 12) {
                                    FigureThumbnail(name: item.figureID, style: style)
                                        .frame(width: 46, height: 46)
                                        .background(Color.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(item.name)
                                            .font(.subheadline.weight(.semibold))
                                            .foregroundStyle(.white)
                                            .lineLimit(1)
                                        Label("Replace", systemImage: "arrow.triangle.2.circlepath")
                                            .font(.caption)
                                            .foregroundStyle(Theme.accent)
                                    }
                                }
                            }
                            .buttonStyle(.plain)
                            Spacer(minLength: 4)
                            Stepper(value: $item.duration, in: 5...300, step: 5) {
                                Text("\(item.duration)s")
                                    .font(.subheadline.weight(.semibold))
                                    .monospacedDigit()
                                    .frame(maxWidth: .infinity, alignment: .trailing)
                            }
                            .fixedSize()
                        }
                    }
                    .onDelete { items.remove(atOffsets: $0) }
                    .onMove { items.move(fromOffsets: $0, toOffset: $1) }

                    Button {
                        Haptics.tap()
                        picking = .add
                    } label: {
                        Label("Add exercise", systemImage: "plus.circle.fill")
                            .font(.subheadline.weight(.semibold))
                    }
                } footer: {
                    Text("Tap an exercise to swap it for one of yours. Drag to reorder, swipe or tap − to remove.")
                }

                Section {
                    Button {
                        Haptics.tap()
                        for i in items.indices { items[i].duration = program.work }
                    } label: {
                        Label("Set every move to \(program.work)s", systemImage: "timer")
                    }
                    Button(role: .destructive) {
                        confirmReset = true
                    } label: {
                        Label("Restore original program", systemImage: "arrow.uturn.backward")
                    }
                }
            }
            .environment(\.editMode, .constant(.active))
            .navigationTitle(program.name)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        Haptics.tap()
                        store.settings.setExercises(items, for: program)
                        dismiss()
                    }
                    .fontWeight(.bold)
                    .disabled(items.isEmpty)
                }
            }
            .confirmationDialog("Restore the original exercises?", isPresented: $confirmReset, titleVisibility: .visible) {
                Button("Restore", role: .destructive) {
                    withAnimation { items = program.exercises }
                }
            }
            .sheet(item: $picking) { target in
                ExercisePickerView(style: style, defaultDuration: program.work) { picked in
                    switch target {
                    case .add:
                        items.append(picked)
                    case .replace(let id):
                        if let i = items.firstIndex(where: { $0.id == id }) {
                            var swapped = picked
                            swapped.duration = items[i].duration
                            items[i] = swapped
                        }
                    }
                }
                .environmentObject(store)
            }
        }
        .preferredColorScheme(.dark)
        .onAppear {
            guard !loaded else { return }
            loaded = true
            items = store.settings.exercises(for: program)
        }
    }
}

/// Picks an exercise: the person's own first, then every movement the app can animate.
struct ExercisePickerView: View {
    let style: FigureStyle
    let defaultDuration: Int
    let onPick: (Exercise) -> Void

    @EnvironmentObject private var store: SettingsStore
    @Environment(\.dismiss) private var dismiss
    @State private var query = ""

    private func matches(_ name: String) -> Bool {
        query.isEmpty || name.localizedCaseInsensitiveContains(query)
    }

    private var mine: [Exercise] {
        store.settings.exerciseLibrary.filter { matches($0.name) }
    }

    private var movements: [FigureChoice] {
        FigureLibrary.catalog.filter { matches($0.title) }
    }

    var body: some View {
        NavigationStack {
            List {
                let typed = query.trimmingCharacters(in: .whitespaces)
                if !typed.isEmpty && !store.settings.exerciseLibrary.contains(where: { $0.name.caseInsensitiveCompare(typed) == .orderedSame }) {
                    Section {
                        row(title: "Add “\(typed)”", subtitle: "New exercise, animation picked from its name", figure: typed) {
                            pick(Exercise(name: typed, duration: defaultDuration))
                        }
                    }
                }
                if !mine.isEmpty {
                    Section("Your exercises") {
                        ForEach(mine) { exercise in
                            row(title: exercise.name, subtitle: "\(exercise.duration)s in your workouts", figure: exercise.figureID) {
                                pick(Exercise(name: exercise.name, duration: defaultDuration, animationKey: exercise.animationKey))
                            }
                        }
                    }
                }
                if !movements.isEmpty {
                    Section("All movements") {
                        ForEach(movements) { choice in
                            row(title: choice.title, subtitle: nil, figure: "key:" + choice.key) {
                                pick(Exercise(name: choice.title, duration: defaultDuration, animationKey: choice.key))
                            }
                        }
                    }
                }
            }
            .searchable(text: $query, placement: .navigationBarDrawer(displayMode: .always), prompt: "Search or type a new exercise")
            .navigationTitle("Choose exercise")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
        .preferredColorScheme(.dark)
    }

    private func pick(_ exercise: Exercise) {
        Haptics.select()
        onPick(exercise)
        dismiss()
    }

    private func row(title: String, subtitle: String?, figure: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 12) {
                FigureThumbnail(name: figure, style: style)
                    .frame(width: 44, height: 44)
                    .background(Color.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.white)
                    if let subtitle {
                        Text(subtitle)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                Spacer()
                Image(systemName: "plus.circle")
                    .foregroundStyle(Theme.accent)
            }
        }
    }
}
