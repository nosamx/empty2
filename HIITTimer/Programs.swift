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

    var preset: CustomPreset {
        CustomPreset(name: name, exercises: exercises, rest: rest, rounds: rounds, prepareSeconds: prepare)
    }

    var totalSeconds: Int { preset.totalSeconds }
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
    /// The same workout, ignoring exercise ids.
    func isSameWorkout(_ preset: CustomPreset) -> Bool {
        rest == preset.rest && rounds == preset.rounds
            && exercises.map { [$0.name, "\($0.duration)", "\($0.enabled)"] }
                == preset.exercises.map { [$0.name, "\($0.duration)", "\($0.enabled)"] }
    }

    func isLoaded(_ program: WorkoutProgram) -> Bool {
        exercises.map(\.name) == program.items.map(\.name)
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
        apply(program.preset)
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
                FigureThumbnail(name: "key:" + (program.items.first?.key ?? "march"), style: style)
                    .frame(width: 76, height: 76)
                    .padding(.trailing, -6)
                    .padding(.top, -6)
            }
            Spacer(minLength: 0)
            Text(program.focus.uppercased())
                .font(.caption2.weight(.heavy))
                .opacity(0.8)
            Text(program.name)
                .font(.system(.headline, design: .rounded).weight(.bold))
                .lineLimit(1)
                .minimumScaleFactor(0.8)
            Text("\(program.items.count) moves · \(formatTime(program.totalSeconds))")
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
                    Text("Exercises")
                        .font(.system(.title3, design: .rounded).weight(.bold))
                    VStack(spacing: 10) {
                        ForEach(Array(program.items.enumerated()), id: \.offset) { index, item in
                            row(index: index, item: item)
                        }
                    }
                }
                .padding(20)
                .padding(.bottom, 120)
            }
            buttons
        }
        .preferredColorScheme(.dark)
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
                Figure3DView(animation: FigureLibrary.animation(for: "key:" + (preview ?? program.items[0].key)),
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
            stat(formatTime(program.totalSeconds), "Total")
            stat("\(program.items.count)", "Moves")
            stat("\(program.work)s / \(program.rest)s", "Work / rest")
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

    private func row(index: Int, item: WorkoutProgram.Item) -> some View {
        Button {
            Haptics.select()
            withAnimation { preview = item.key }
        } label: {
            HStack(spacing: 12) {
                FigureThumbnail(name: "key:" + item.key, style: style)
                    .frame(width: 58, height: 58)
                    .background(Color.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                VStack(alignment: .leading, spacing: 3) {
                    HStack {
                        Text("\(index + 1). \(item.name)")
                            .font(.subheadline.weight(.bold))
                            .foregroundStyle(.white)
                        Spacer()
                        Text("\(item.seconds ?? program.work)s")
                            .font(.caption.weight(.semibold))
                            .monospacedDigit()
                            .foregroundStyle(.secondary)
                    }
                    if let tip = FormTips.tip(for: item.key) {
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
                    .strokeBorder(preview == item.key ? program.colors[0] : Color.white.opacity(0.06), lineWidth: 1.5)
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
        }
        .padding(.horizontal, 20)
        .padding(.top, 12)
        .padding(.bottom, 8)
        .background(.ultraThinMaterial)
    }
}
