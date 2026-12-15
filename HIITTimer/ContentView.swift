import SwiftUI

struct ExerciseSelection: Identifiable {
    let id: UUID
}

struct ContentView: View {
    @EnvironmentObject private var store: SettingsStore
    @EnvironmentObject private var history: HistoryStore
    @StateObject private var engine = WorkoutEngine()
    @State private var showingWorkout = false
    @State private var showingHistory = false
    @State private var showingSettings = false
    @State private var showingReorder = false
    @State private var addingExercise = false
    @State private var newExerciseName = ""
    @State private var selected: ExerciseSelection?

    private var settings: WorkoutSettings { store.settings }
    private let columns = [GridItem(.flexible(), spacing: 14), GridItem(.flexible(), spacing: 14)]

    var body: some View {
        ZStack {
            Theme.background.ignoresSafeArea()
            ScrollView {
                VStack(alignment: .leading, spacing: 26) {
                    topBar
                    hero
                    presetChips
                    tiles
                    exercisesGrid
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)
                .padding(.bottom, 24)
            }
            .safeAreaInset(edge: .bottom) { startButton }
        }
        .tint(Theme.accent)
        .preferredColorScheme(.dark)
        .alert("New Exercise", isPresented: $addingExercise) {
            TextField("Name", text: $newExerciseName)
            Button("Add") {
                let name = newExerciseName.trimmingCharacters(in: .whitespacesAndNewlines)
                if !name.isEmpty {
                    let exercise = Exercise(name: name, duration: WorkoutSettings.defaultDuration)
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                        store.settings.exercises.append(exercise)
                    }
                    selected = ExerciseSelection(id: exercise.id)
                }
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Names like \"jump squats\" or \"push ups\" get a matching 3D animation.")
        }
        .fullScreenCover(isPresented: $showingWorkout, onDismiss: { engine.stop() }) {
            WorkoutView(engine: engine, style: settings.figureStyle)
        }
        .sheet(isPresented: $showingHistory) {
            HistoryView()
                .environmentObject(history)
                .preferredColorScheme(.dark)
        }
        .sheet(isPresented: $showingSettings) {
            SettingsView()
                .environmentObject(store)
        }
        .sheet(isPresented: $showingReorder) {
            ReorderView()
                .environmentObject(store)
        }
        .sheet(item: $selected) { selection in
            ExerciseDetailView(exercise: binding(for: selection.id), style: settings.figureStyle) {
                delete(selection.id)
            }
        }
        .onAppear {
            engine.onFinish = { [history] settings in
                history.add(WorkoutRecord(date: Date(), seconds: settings.totalSeconds,
                                          exercises: settings.activeExercises.count,
                                          rounds: settings.rounds))
            }
        }
    }

    // MARK: Header

    private var topBar: some View {
        HStack(alignment: .center, spacing: 10) {
            VStack(alignment: .leading, spacing: 2) {
                Text(Date().formatted(.dateTime.weekday(.wide).month(.wide).day()).uppercased())
                    .font(.caption.weight(.bold))
                    .tracking(1.2)
                    .foregroundStyle(.secondary)
                Text("Let's train")
                    .font(.system(size: 34, weight: .heavy, design: .rounded))
            }
            Spacer()
            if history.currentStreak > 0 {
                Label("\(history.currentStreak)", systemImage: "flame.fill")
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(Theme.accent)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 9)
                    .background(Theme.card, in: Capsule())
            }
            circleButton("clock.arrow.circlepath", label: "History") { showingHistory = true }
            circleButton("gearshape.fill", label: "Settings") { showingSettings = true }
        }
    }

    private func circleButton(_ icon: String, label: String, action: @escaping () -> Void) -> some View {
        Button {
            Haptics.tap()
            action()
        } label: {
            Image(systemName: icon)
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(.white)
                .frame(width: 42, height: 42)
                .background(Theme.card, in: Circle())
                .overlay(Circle().stroke(Color.white.opacity(0.08), lineWidth: 1))
        }
        .buttonStyle(PressableStyle())
        .accessibilityLabel(label)
    }

    private var hero: some View {
        let first = settings.activeExercises.first?.name ?? "Squats"
        return HStack(alignment: .center, spacing: 0) {
            VStack(alignment: .leading, spacing: 12) {
                Text("TODAY'S SESSION")
                    .font(.caption.weight(.bold))
                    .tracking(1.5)
                    .opacity(0.85)
                Text(formatTime(settings.totalSeconds))
                    .font(.system(size: 50, weight: .heavy, design: .rounded))
                    .monospacedDigit()
                    .contentTransition(.numericText())
                    .animation(.spring(response: 0.4, dampingFraction: 0.8), value: settings.totalSeconds)
                VStack(alignment: .leading, spacing: 6) {
                    heroStat("\(settings.activeExercises.count) exercises", icon: "figure.strengthtraining.traditional")
                    heroStat("\(settings.rounds) round\(settings.rounds == 1 ? "" : "s")", icon: "repeat")
                    heroStat(settings.rest == 0 ? "No rest" : "\(settings.rest)s rest", icon: "pause.circle.fill")
                }
            }
            Spacer(minLength: 0)
            Figure3DView(animation: FigureLibrary.animation(for: first), style: settings.figureStyle)
                .frame(width: 150, height: 180)
                .allowsHitTesting(false)
        }
        .padding(20)
        .foregroundStyle(.white)
        .background(
            ZStack {
                Theme.gradient
                Circle()
                    .fill(Color.white.opacity(0.14))
                    .frame(width: 240, height: 240)
                    .offset(x: 130, y: -90)
                Circle()
                    .fill(Color.black.opacity(0.08))
                    .frame(width: 180, height: 180)
                    .offset(x: -140, y: 110)
            }
        )
        .clipShape(RoundedRectangle(cornerRadius: 30, style: .continuous))
        .shadow(color: Theme.accent2.opacity(0.35), radius: 22, y: 12)
    }

    private func heroStat(_ text: String, icon: String) -> some View {
        Label(text, systemImage: icon)
            .font(.subheadline.weight(.semibold))
            .lineLimit(1)
            .minimumScaleFactor(0.8)
    }

    private var presetChips: some View {
        VStack(alignment: .leading, spacing: 10) {
            sectionTitle("Quick presets")
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(WorkoutSettings.presets) { preset in
                        let selected = isSelected(preset)
                        Button {
                            Haptics.tap()
                            withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                                store.settings.apply(preset)
                            }
                        } label: {
                            Text(preset.name)
                                .font(.subheadline.weight(.semibold))
                                .padding(.horizontal, 14)
                                .padding(.vertical, 10)
                                .background(selected ? AnyShapeStyle(Theme.gradient) : AnyShapeStyle(Theme.card),
                                            in: Capsule())
                                .overlay(Capsule().stroke(Color.white.opacity(selected ? 0 : 0.08), lineWidth: 1))
                                .foregroundStyle(.white)
                        }
                        .buttonStyle(PressableStyle())
                    }
                }
                .padding(.vertical, 2)
            }
        }
    }

    private func isSelected(_ preset: Preset) -> Bool {
        settings.rest == preset.rest && settings.exercises.allSatisfy { $0.duration == preset.work }
    }

    private var tiles: some View {
        LazyVGrid(columns: columns, spacing: 14) {
            ValueTile(title: "Rounds", icon: "repeat", valueText: "\(settings.rounds)",
                      value: $store.settings.rounds, range: 1...20)
            ValueTile(title: "Rest", icon: "pause.circle.fill",
                      valueText: settings.rest == 0 ? "Off" : "\(settings.rest)s",
                      value: $store.settings.rest, range: 0...300, step: 5)
            ValueTile(title: "Get ready", icon: "hourglass", valueText: "\(settings.prepareSeconds)s",
                      value: $store.settings.prepareSeconds, range: 3...60)
            ValueTile(title: "Each exercise", icon: "timer", valueText: allDurationsLabel,
                      value: allDurations, range: 5...600, step: 5)
        }
    }

    /// Reads the shared duration (if every exercise matches) and writes to all of them.
    private var allDurations: Binding<Int> {
        Binding(
            get: { store.settings.exercises.first?.duration ?? WorkoutSettings.defaultDuration },
            set: { newValue in
                for i in store.settings.exercises.indices {
                    store.settings.exercises[i].duration = newValue
                }
            }
        )
    }

    private var allDurationsLabel: String {
        let durations = Set(settings.exercises.map(\.duration))
        if durations.count == 1, let only = durations.first {
            return "\(only)s"
        }
        return "Mixed"
    }

    // MARK: Exercises

    private var exercisesGrid: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .firstTextBaseline) {
                sectionTitle("Exercises")
                Text("\(settings.activeExercises.count) of \(settings.exercises.count)")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Spacer()
                Button {
                    Haptics.tap()
                    showingReorder = true
                } label: {
                    Label("Reorder", systemImage: "arrow.up.arrow.down")
                        .font(.subheadline.weight(.semibold))
                }
            }
            LazyVGrid(columns: columns, spacing: 14) {
                ForEach(settings.exercises) { exercise in
                    Button {
                        Haptics.tap()
                        selected = ExerciseSelection(id: exercise.id)
                    } label: {
                        ExerciseCard(exercise: exercise, style: settings.figureStyle)
                    }
                    .buttonStyle(PressableStyle())
                    .contextMenu {
                        Button {
                            toggle(exercise.id)
                        } label: {
                            Label(exercise.enabled ? "Skip" : "Include",
                                  systemImage: exercise.enabled ? "minus.circle" : "checkmark.circle")
                        }
                        Button(role: .destructive) {
                            delete(exercise.id)
                        } label: {
                            Label("Delete", systemImage: "trash")
                        }
                    }
                }
                addCard
            }
            Text("Tap a card to see it in 3D and set its length. Press and hold to skip or delete.")
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
    }

    private var addCard: some View {
        Button {
            Haptics.tap()
            newExerciseName = ""
            addingExercise = true
        } label: {
            VStack(spacing: 10) {
                Image(systemName: "plus")
                    .font(.system(size: 26, weight: .bold))
                    .frame(width: 56, height: 56)
                    .background(Theme.gradient, in: Circle())
                Text("Add exercise")
                    .font(.system(.subheadline, design: .rounded).weight(.bold))
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity, minHeight: 200)
            .background(Theme.card.opacity(0.5), in: RoundedRectangle(cornerRadius: 24, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .strokeBorder(Color.white.opacity(0.2), style: StrokeStyle(lineWidth: 1.5, dash: [6, 5]))
            )
        }
        .buttonStyle(PressableStyle())
    }

    private func sectionTitle(_ text: String) -> some View {
        Text(text)
            .font(.system(.title3, design: .rounded).weight(.bold))
    }

    private var startButton: some View {
        let disabled = settings.activeExercises.isEmpty
        return Button {
            Haptics.tap()
            engine.start(with: store.settings)
            showingWorkout = true
        } label: {
            HStack(spacing: 10) {
                Image(systemName: "play.fill")
                Text("Start Workout")
                    .font(.headline)
                Text(formatTime(settings.totalSeconds))
                    .font(.subheadline.weight(.medium))
                    .monospacedDigit()
                    .opacity(0.8)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 18)
            .foregroundStyle(.white)
            .background(Theme.gradient, in: Capsule())
            .shadow(color: Theme.accent2.opacity(0.5), radius: 16, y: 6)
            .opacity(disabled ? 0.4 : 1)
        }
        .buttonStyle(PressableStyle())
        .disabled(disabled)
        .padding(.horizontal, 20)
        .padding(.top, 10)
        .padding(.bottom, 6)
        .background(.ultraThinMaterial)
    }

    // MARK: Editing

    private func binding(for id: UUID) -> Binding<Exercise> {
        Binding(
            get: {
                store.settings.exercises.first { $0.id == id }
                    ?? Exercise(name: "", duration: WorkoutSettings.defaultDuration)
            },
            set: { updated in
                if let i = store.settings.exercises.firstIndex(where: { $0.id == id }) {
                    store.settings.exercises[i] = updated
                }
            }
        )
    }

    private func toggle(_ id: UUID) {
        guard let i = store.settings.exercises.firstIndex(where: { $0.id == id }) else { return }
        Haptics.select()
        withAnimation { store.settings.exercises[i].enabled.toggle() }
    }

    private func delete(_ id: UUID) {
        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
            store.settings.exercises.removeAll { $0.id == id }
        }
    }
}

struct ExerciseCard: View {
    let exercise: Exercise
    let style: FigureStyle

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            ZStack(alignment: .topTrailing) {
                FigureThumbnail(name: exercise.name, style: style)
                    .padding(4)
                    .frame(maxWidth: .infinity)
                    .aspectRatio(1, contentMode: .fit)
                    .background(
                        LinearGradient(colors: [Theme.accent.opacity(0.5), Theme.accent2.opacity(0.18)],
                                       startPoint: .topLeading, endPoint: .bottomTrailing),
                        in: RoundedRectangle(cornerRadius: 18, style: .continuous)
                    )
                Image(systemName: exercise.enabled ? "checkmark.circle.fill" : "minus.circle.fill")
                    .font(.title3)
                    .foregroundStyle(exercise.enabled ? Theme.accent : Color.gray)
                    .background(Circle().fill(Color.white).padding(3))
                    .padding(8)
            }
            Text(exercise.name)
                .font(.system(.subheadline, design: .rounded).weight(.bold))
                .foregroundStyle(.white)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
            HStack(spacing: 4) {
                Image(systemName: "timer")
                Text("\(exercise.duration) sec")
                    .monospacedDigit()
            }
            .font(.caption.weight(.medium))
            .foregroundStyle(.secondary)
        }
        .padding(10)
        .background(Theme.card, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(Color.white.opacity(0.08), lineWidth: 1)
        )
        .saturation(exercise.enabled ? 1 : 0)
        .opacity(exercise.enabled ? 1 : 0.5)
        .contentShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
    }
}
