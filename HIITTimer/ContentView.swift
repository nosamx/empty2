import SwiftUI

/// Every pop-up screen on the home page. A single `.sheet(item:)` drives them all, because
/// several `.sheet` modifiers on one view don't reliably present.
/// What the shared name prompt is asking for.
enum NamePrompt {
    case newExercise, newPreset, renamePreset(UUID)

    var title: String {
        switch self {
        case .newExercise: return "New Exercise"
        case .newPreset: return "Save as Preset"
        case .renamePreset: return "Rename Preset"
        }
    }

    var message: String {
        switch self {
        case .newExercise: return "Names like \"jump squats\" or \"push ups\" get a matching 3D animation."
        case .newPreset: return "Saves your exercises, their order and lengths, rest, rounds and get-ready time."
        case .renamePreset: return "Choose a new name."
        }
    }
}

enum ActiveSheet: Identifiable {
    case reorder, exercise(UUID), program(String)

    var id: String {
        switch self {
        case .reorder: return "reorder"
        case .exercise(let id): return id.uuidString
        case .program(let id): return "program-" + id
        }
    }
}

enum AppTab: Hashable {
    case workout, progress, settings
}

struct ContentView: View {
    @EnvironmentObject private var store: SettingsStore
    @EnvironmentObject private var history: HistoryStore
    @StateObject private var engine = WorkoutEngine()
    @State private var showingWorkout = false
    @State private var namePrompt: NamePrompt?
    @State private var promptText = ""
    @State private var sheet: ActiveSheet?
    @State private var tab = AppTab.workout

    private var settings: WorkoutSettings { store.settings }
    private let columns = [GridItem(.flexible(), spacing: 14), GridItem(.flexible(), spacing: 14)]

    var body: some View {
        TabView(selection: $tab) {
            home
                .tabItem { Label("Workout", systemImage: "flame.fill") }
                .tag(AppTab.workout)
            HistoryView()
                .tabItem { Label("Progress", systemImage: "chart.bar.fill") }
                .tag(AppTab.progress)
            SettingsView()
                .tabItem { Label("Settings", systemImage: "gearshape.fill") }
                .tag(AppTab.settings)
        }
        .tint(Theme.accent)
        .preferredColorScheme(.dark)
        .fullScreenCover(isPresented: $showingWorkout, onDismiss: { engine.stop() }) {
            WorkoutView(engine: engine, style: settings.figureStyle)
        }
        .onAppear {
            engine.onFinish = { [history] settings, seconds, completed in
                history.add(WorkoutRecord(date: Date(), seconds: seconds,
                                          exercises: settings.activeExercises.count,
                                          rounds: settings.rounds, completed: completed))
            }
        }
    }

    private var home: some View {
        ZStack {
            Theme.background.ignoresSafeArea()
            ScrollView {
                VStack(alignment: .leading, spacing: 26) {
                    topBar
                    hero
                    progressCard
                    programsRow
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
        .toolbarBackground(.visible, for: .tabBar)
        // One alert serves every name prompt; several .alert modifiers on one view are unreliable.
        .alert(namePrompt?.title ?? "", isPresented: promptShown, presenting: namePrompt) { prompt in
            TextField("Name", text: $promptText)
            Button("Save") { commitName(for: prompt) }
            Button("Cancel", role: .cancel) {}
        } message: { prompt in
            Text(prompt.message)
        }
        .sheet(item: $sheet) { sheet in
            switch sheet {
            case .reorder:
                ReorderView()
                    .environmentObject(store)
            case .exercise(let id):
                ExerciseDetailView(exercise: binding(for: id), style: settings.figureStyle) {
                    delete(id)
                }
            case .program(let id):
                if let program = WorkoutProgram.all.first(where: { $0.id == id }) {
                    ProgramDetailView(program: program, style: settings.figureStyle) {
                        load(program)
                    } onStart: {
                        load(program)
                        self.sheet = nil
                        // Let the sheet finish closing before the workout screen covers it.
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.45) {
                            engine.start(with: store.settings)
                            showingWorkout = true
                        }
                    }
                    .environmentObject(store)
                }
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
        let first = settings.activeExercises.first?.figureID ?? "Squats"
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

    private var progressCard: some View {
        let week = history.thisWeek
        let minutes = week.reduce(0) { $0 + $1.seconds } / 60
        return Button {
            Haptics.tap()
            tab = .progress
        } label: {
            HStack(spacing: 0) {
                progressStat("\(week.count)", "This week")
                Divider().frame(height: 34).overlay(Color.white.opacity(0.15))
                progressStat("\(minutes)", "Minutes")
                Divider().frame(height: 34).overlay(Color.white.opacity(0.15))
                progressStat("\(history.currentStreak)", "Day streak")
                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.bold))
                    .foregroundStyle(.secondary)
                    .padding(.trailing, 14)
            }
            .padding(.vertical, 14)
            .background(Theme.card, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .stroke(Color.white.opacity(0.08), lineWidth: 1)
            )
        }
        .buttonStyle(PressableStyle())
    }

    private func progressStat(_ value: String, _ label: String) -> some View {
        VStack(spacing: 2) {
            Text(value)
                .font(.system(size: 24, weight: .heavy, design: .rounded))
                .foregroundStyle(Theme.gradient)
                .monospacedDigit()
            Text(label)
                .font(.caption.weight(.medium))
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }

    private func heroStat(_ text: String, icon: String) -> some View {
        Label(text, systemImage: icon)
            .font(.subheadline.weight(.semibold))
            .lineLimit(1)
            .minimumScaleFactor(0.8)
    }

    private var programsRow: some View {
        VStack(alignment: .leading, spacing: 10) {
            sectionTitle("Programs")
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(WorkoutProgram.all) { program in
                        Button {
                            Haptics.tap()
                            sheet = .program(program.id)
                        } label: {
                            ProgramCard(program: program,
                                        exercises: settings.exercises(for: program),
                                        totalSeconds: settings.preset(for: program).totalSeconds,
                                        edited: settings.isEdited(program),
                                        selected: settings.isLoaded(program),
                                        style: settings.figureStyle)
                        }
                        .buttonStyle(PressableStyle())
                    }
                }
                .padding(.vertical, 2)
                .padding(.horizontal, 20)
            }
            .padding(.horizontal, -20)
        }
    }

    private func load(_ program: WorkoutProgram) {
        withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) {
            store.settings.load(program)
        }
    }

    private var presetChips: some View {
        VStack(alignment: .leading, spacing: 10) {
            sectionTitle("Presets")
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    Button {
                        Haptics.tap()
                        ask(.newPreset)
                    } label: {
                        Label("Save current", systemImage: "plus")
                            .font(.subheadline.weight(.semibold))
                            .padding(.horizontal, 14)
                            .padding(.vertical, 10)
                            .foregroundStyle(.white)
                            .overlay(
                                Capsule().strokeBorder(Color.white.opacity(0.35),
                                                       style: StrokeStyle(lineWidth: 1.5, dash: [5, 4]))
                            )
                    }
                    .buttonStyle(PressableStyle())

                    ForEach(settings.customPresets) { preset in
                        chip(preset.name, icon: "star.fill", selected: settings.matches(preset)) {
                            store.settings.apply(preset)
                        }
                        .contextMenu {
                            Text("\(preset.exercises.filter { $0.enabled }.count) exercises · \(formatTime(preset.totalSeconds))")
                            Button {
                                Haptics.select()
                                store.settings.updateCustomPreset(preset.id)
                            } label: {
                                Label("Update with current workout", systemImage: "arrow.triangle.2.circlepath")
                            }
                            Button {
                                ask(.renamePreset(preset.id), text: preset.name)
                            } label: {
                                Label("Rename", systemImage: "pencil")
                            }
                            Button(role: .destructive) {
                                withAnimation { store.settings.customPresets.removeAll { $0.id == preset.id } }
                            } label: {
                                Label("Delete", systemImage: "trash")
                            }
                        }
                    }

                    ForEach(WorkoutSettings.presets) { preset in
                        chip(preset.name, icon: nil, selected: isSelected(preset)) {
                            store.settings.apply(preset)
                        }
                    }
                }
                .padding(.vertical, 2)
            }
            if !settings.customPresets.isEmpty {
                Text("Press and hold a saved preset to update, rename or delete it.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
    }

    private func chip(_ title: String, icon: String?, selected: Bool, action: @escaping () -> Void) -> some View {
        Button {
            Haptics.tap()
            withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) { action() }
        } label: {
            HStack(spacing: 6) {
                if let icon {
                    Image(systemName: icon)
                        .font(.caption)
                }
                Text(title)
                    .lineLimit(1)
            }
            .font(.subheadline.weight(.semibold))
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background(selected ? AnyShapeStyle(Theme.gradient) : AnyShapeStyle(Theme.card), in: Capsule())
            .overlay(Capsule().stroke(Color.white.opacity(selected ? 0 : 0.08), lineWidth: 1))
            .foregroundStyle(.white)
        }
        .buttonStyle(PressableStyle())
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
                    sheet = .reorder
                } label: {
                    Label("Reorder", systemImage: "arrow.up.arrow.down")
                        .font(.subheadline.weight(.semibold))
                }
            }
            LazyVGrid(columns: columns, spacing: 14) {
                ForEach(settings.exercises) { exercise in
                    ZStack(alignment: .topTrailing) {
                        Button {
                            Haptics.tap()
                            sheet = .exercise(exercise.id)
                        } label: {
                            ExerciseCard(exercise: exercise, style: settings.figureStyle)
                        }
                        .buttonStyle(PressableStyle())
                        // A sibling of the card button (not inside it) so it gets its own taps.
                        Button {
                            toggle(exercise.id)
                        } label: {
                            Image(systemName: exercise.enabled ? "checkmark.circle.fill" : "circle")
                                .font(.system(size: 30, weight: .semibold))
                                .foregroundStyle(exercise.enabled ? Theme.accent : Color.white.opacity(0.85))
                                .background(Circle().fill(exercise.enabled ? Color.white : Color.black.opacity(0.35)).padding(2))
                                .frame(width: 48, height: 48)
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(PressableStyle())
                        .padding(8)
                        .accessibilityLabel(exercise.enabled ? "Skip \(exercise.name)" : "Include \(exercise.name)")
                    }
                    .contextMenu {
                        Button(role: .destructive) {
                            delete(exercise.id)
                        } label: {
                            Label("Delete", systemImage: "trash")
                        }
                    }
                }
                addCard
            }
            Text("Tap the circle to include or skip an exercise. Tap a card to see it in 3D and set its length. Press and hold to delete.")
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
    }

    private var addCard: some View {
        Button {
            Haptics.tap()
            ask(.newExercise)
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

    private var promptShown: Binding<Bool> {
        Binding(get: { namePrompt != nil }, set: { if !$0 { namePrompt = nil } })
    }

    private func ask(_ prompt: NamePrompt, text: String = "") {
        promptText = text
        namePrompt = prompt
    }

    private func commitName(for prompt: NamePrompt) {
        let name = promptText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty else { return }
        switch prompt {
        case .newExercise:
            let exercise = Exercise(name: name, duration: WorkoutSettings.defaultDuration)
            withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                store.settings.exercises.append(exercise)
            }
            // Let the alert finish closing before the detail sheet opens.
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                sheet = .exercise(exercise.id)
            }
        case .newPreset:
            Haptics.select()
            withAnimation { store.settings.saveCustomPreset(named: name) }
        case .renamePreset(let id):
            if let i = store.settings.customPresets.firstIndex(where: { $0.id == id }) {
                store.settings.customPresets[i].name = name
            }
        }
    }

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
            ZStack {
                FigureThumbnail(name: exercise.figureID, style: style)
                    .padding(4)
                    .frame(maxWidth: .infinity)
                    .aspectRatio(1, contentMode: .fit)
                    .background(
                        LinearGradient(colors: [Theme.accent.opacity(0.5), Theme.accent2.opacity(0.18)],
                                       startPoint: .topLeading, endPoint: .bottomTrailing),
                        in: RoundedRectangle(cornerRadius: 18, style: .continuous)
                    )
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
        .opacity(exercise.enabled ? 1 : 0.45)
        .contentShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
    }
}
