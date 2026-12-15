import AVFoundation
import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var store: SettingsStore
    @EnvironmentObject private var history: HistoryStore
    @StateObject private var engine = WorkoutEngine()
    @State private var showingWorkout = false
    @State private var showingHistory = false
    @State private var confirmingReset = false
    @State private var addingExercise = false
    @State private var newExerciseName = ""
    @State private var expanded: UUID?

    private var settings: WorkoutSettings { store.settings }

    private var currentVoiceName: String {
        guard let id = settings.voiceID else { return "Auto" }
        return VoiceCatalog.voice(id: id)?.name ?? "Auto"
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    hero
                    presetChips
                }
                .listRowInsets(EdgeInsets(top: 6, leading: 16, bottom: 6, trailing: 16))
                .listRowBackground(Color.clear)
                .listRowSeparator(.hidden)

                workoutSection
                voiceSection
                exerciseSection

                Section {
                    Button("Reset to defaults", role: .destructive) {
                        confirmingReset = true
                    }
                }
                .listRowBackground(Theme.card)
            }
            .scrollContentBackground(.hidden)
            .background(Theme.background.ignoresSafeArea())
            .navigationTitle("HIIT Timer")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button {
                        showingHistory = true
                    } label: {
                        Image(systemName: "clock.arrow.circlepath")
                    }
                    .accessibilityLabel("History")
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    EditButton()
                }
            }
            .safeAreaInset(edge: .bottom) { startButton }
            .alert("New Exercise", isPresented: $addingExercise) {
                TextField("Name", text: $newExerciseName)
                Button("Add") {
                    let name = newExerciseName.trimmingCharacters(in: .whitespacesAndNewlines)
                    if !name.isEmpty {
                        let exercise = Exercise(name: name, duration: WorkoutSettings.defaultDuration)
                        store.settings.exercises.append(exercise)
                        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                            expanded = exercise.id
                        }
                    }
                }
                Button("Cancel", role: .cancel) {}
            }
            .confirmationDialog("Reset all settings to defaults?", isPresented: $confirmingReset,
                                titleVisibility: .visible) {
                Button("Reset", role: .destructive) {
                    store.settings = .standard
                }
            }
            .fullScreenCover(isPresented: $showingWorkout, onDismiss: { engine.stop() }) {
                WorkoutView(engine: engine)
            }
            .sheet(isPresented: $showingHistory) {
                HistoryView()
                    .preferredColorScheme(.dark)
            }
            .onAppear {
                engine.onFinish = { [history] settings in
                    history.add(WorkoutRecord(date: Date(), seconds: settings.totalSeconds,
                                              exercises: settings.activeExercises.count,
                                              rounds: settings.rounds))
                }
            }
        }
        .tint(Theme.accent)
        .preferredColorScheme(.dark)
    }

    // MARK: Header

    private var hero: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Your workout")
                        .font(.subheadline.weight(.semibold))
                        .opacity(0.85)
                    Text(formatTime(settings.totalSeconds))
                        .font(.system(size: 56, weight: .heavy, design: .rounded))
                        .monospacedDigit()
                        .contentTransition(.numericText())
                        .animation(.spring(response: 0.4, dampingFraction: 0.8), value: settings.totalSeconds)
                }
                Spacer()
                Image(systemName: "flame.fill")
                    .font(.system(size: 46))
                    .opacity(0.9)
            }
            HStack(spacing: 8) {
                pill("\(settings.activeExercises.count) exercises", icon: "figure.strengthtraining.traditional")
                pill("\(settings.rounds) round\(settings.rounds == 1 ? "" : "s")", icon: "repeat")
                pill(settings.rest == 0 ? "No rest" : "\(settings.rest)s rest", icon: "pause.circle")
            }
        }
        .padding(20)
        .foregroundStyle(.white)
        .background(Theme.gradient, in: RoundedRectangle(cornerRadius: 28, style: .continuous))
        .shadow(color: Theme.accent2.opacity(0.35), radius: 18, y: 10)
    }

    private func pill(_ text: String, icon: String) -> some View {
        Label(text, systemImage: icon)
            .font(.caption.weight(.semibold))
            .lineLimit(1)
            .minimumScaleFactor(0.7)
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(.white.opacity(0.2), in: Capsule())
    }

    private var presetChips: some View {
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
                            .padding(.vertical, 9)
                            .background(selected ? AnyShapeStyle(Theme.gradient) : AnyShapeStyle(Color.white.opacity(0.1)),
                                        in: Capsule())
                            .foregroundStyle(.white)
                    }
                    .buttonStyle(PressableStyle())
                }
            }
            .padding(.vertical, 4)
        }
    }

    private func isSelected(_ preset: Preset) -> Bool {
        settings.rest == preset.rest && settings.exercises.allSatisfy { $0.duration == preset.work }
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
            .padding(.vertical, 17)
            .foregroundStyle(.white)
            .background(Theme.gradient, in: Capsule())
            .shadow(color: Theme.accent2.opacity(0.45), radius: 14, y: 6)
            .opacity(disabled ? 0.4 : 1)
        }
        .buttonStyle(PressableStyle())
        .disabled(disabled)
        .padding(.horizontal, 20)
        .padding(.vertical, 10)
        .background(.ultraThinMaterial)
    }

    // MARK: Sections

    private var workoutSection: some View {
        Section("Workout") {
            CounterRow(title: "Rounds", icon: "repeat", valueText: "\(settings.rounds)",
                       value: $store.settings.rounds, range: 1...20)
            CounterRow(title: "Rest", icon: "pause.circle",
                       valueText: settings.rest == 0 ? "Off" : "\(settings.rest)s",
                       value: $store.settings.rest, range: 0...300, step: 5)
            CounterRow(title: "Get ready", icon: "hourglass", valueText: "\(settings.prepareSeconds)s",
                       value: $store.settings.prepareSeconds, range: 3...60)
            CounterRow(title: "All exercises", icon: "timer", valueText: allDurationsLabel,
                       value: allDurations, range: 5...600, step: 5)
        }
        .listRowBackground(Theme.card)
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

    private var voiceSection: some View {
        Section {
            Toggle(isOn: $store.settings.voiceEnabled) {
                Label("Voice", systemImage: "speaker.wave.2.fill")
            }
            if settings.voiceEnabled {
                NavigationLink {
                    VoicePickerView()
                } label: {
                    HStack {
                        Label("Voice type", systemImage: "waveform")
                        Spacer()
                        Text(currentVoiceName)
                            .foregroundStyle(.secondary)
                    }
                }
                VStack(alignment: .leading, spacing: 6) {
                    Label("Speed", systemImage: "gauge.with.needle")
                    Slider(value: $store.settings.voiceRate, in: 0.4...0.6, step: 0.02) {
                        Text("Voice speed")
                    } minimumValueLabel: {
                        Image(systemName: "tortoise.fill")
                    } maximumValueLabel: {
                        Image(systemName: "hare.fill")
                    }
                }
                Toggle(isOn: $store.settings.halfwayCallout) {
                    Label("Call out halfway", systemImage: "flag.checkered")
                }
            }
            Toggle(isOn: $store.settings.hapticsEnabled) {
                Label("Haptics", systemImage: "iphone.radiowaves.left.and.right")
            }
            Toggle(isOn: $store.settings.keepRunningLocked) {
                Label("Keep running when locked", systemImage: "lock.fill")
            }
        } header: {
            Text("Voice & Feedback")
        } footer: {
            Text("Keep running lets the timer and voice continue with the screen locked or the app in the background.")
        }
        .listRowBackground(Theme.card)
    }

    private var exerciseSection: some View {
        Section {
            ForEach($store.settings.exercises) { $exercise in
                ExerciseRow(exercise: $exercise, isExpanded: expanded == exercise.id) {
                    Haptics.select()
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                        expanded = expanded == exercise.id ? nil : exercise.id
                    }
                }
            }
            .onMove { from, to in
                store.settings.exercises.move(fromOffsets: from, toOffset: to)
            }
            .onDelete { offsets in
                store.settings.exercises.remove(atOffsets: offsets)
            }
            Button {
                Haptics.tap()
                newExerciseName = ""
                addingExercise = true
            } label: {
                Label("Add Exercise", systemImage: "plus.circle.fill")
                    .font(.headline)
            }
        } header: {
            Text("Exercises")
        } footer: {
            Text("Tap an exercise to preview it and set its length. Use the circle to skip it, swipe to delete, or tap Edit to reorder.")
        }
        .listRowBackground(Theme.card)
    }
}

struct ExerciseRow: View {
    @Binding var exercise: Exercise
    let isExpanded: Bool
    let onTap: () -> Void

    private let quickDurations = [20, 30, 40, 45, 60]

    private var durationSlider: Binding<Double> {
        Binding(get: { Double(exercise.duration) }, set: { exercise.duration = Int($0) })
    }

    var body: some View {
        VStack(spacing: 14) {
            HStack(spacing: 12) {
                Button {
                    Haptics.select()
                    withAnimation { exercise.enabled.toggle() }
                } label: {
                    Image(systemName: exercise.enabled ? "checkmark.circle.fill" : "circle")
                        .font(.title2)
                        .foregroundStyle(exercise.enabled ? Theme.accent : Color.secondary)
                }
                .buttonStyle(PressableStyle())
                Text(exercise.name)
                    .font(.system(.body, design: .rounded).weight(.semibold))
                    .foregroundStyle(exercise.enabled ? Color.primary : Color.secondary)
                Spacer()
                Text("\(exercise.duration)s")
                    .font(.system(.body, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(.secondary)
                Image(systemName: "chevron.down")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(.secondary)
                    .rotationEffect(.degrees(isExpanded ? 180 : 0))
            }
            .contentShape(Rectangle())
            .onTapGesture(perform: onTap)

            if isExpanded {
                HStack(spacing: 16) {
                    FigureView(animation: FigureLibrary.animation(for: exercise.name))
                        .padding(8)
                        .frame(width: 96, height: 96)
                        .background(Theme.gradient, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                    VStack(spacing: 12) {
                        HStack(spacing: 6) {
                            ForEach(quickDurations, id: \.self) { seconds in
                                Button {
                                    Haptics.select()
                                    exercise.duration = seconds
                                } label: {
                                    Text("\(seconds)")
                                        .font(.footnote.weight(.semibold))
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 7)
                                        .background(exercise.duration == seconds
                                                    ? AnyShapeStyle(Theme.gradient)
                                                    : AnyShapeStyle(Color.white.opacity(0.12)),
                                                    in: Capsule())
                                        .foregroundStyle(.white)
                                }
                                .buttonStyle(PressableStyle())
                            }
                        }
                        Slider(value: durationSlider, in: 5...300, step: 5)
                    }
                }
                .transition(.opacity.combined(with: .scale(scale: 0.95, anchor: .top)))
            }
        }
        .padding(.vertical, 4)
    }
}

struct VoicePickerView: View {
    @EnvironmentObject private var store: SettingsStore
    private let voices = VoiceCatalog.voices()

    var body: some View {
        List {
            Section {
                row(title: "Automatic", subtitle: "Best voice installed", id: nil)
                ForEach(voices, id: \.identifier) { voice in
                    row(title: voice.name,
                        subtitle: "\(VoiceCatalog.qualityLabel(voice)) · \(voice.language)",
                        id: voice.identifier)
                }
            } footer: {
                Text("Tap a voice to hear it. For a clearer, more natural sound, download an Enhanced or Premium voice in Settings > Accessibility > Spoken Content > Voices > English, then reopen this screen.")
            }
            .listRowBackground(Theme.card)
        }
        .scrollContentBackground(.hidden)
        .background(Theme.background.ignoresSafeArea())
        .navigationTitle("Voice")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func row(title: String, subtitle: String, id: String?) -> some View {
        Button {
            Haptics.select()
            store.settings.voiceID = id
            VoicePreviewer.shared.play(identifier: id, rate: Float(store.settings.voiceRate))
        } label: {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.system(.body, design: .rounded).weight(.semibold))
                        .foregroundStyle(Color.primary)
                    Text(subtitle)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                if store.settings.voiceID == id {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(Theme.accent)
                }
            }
        }
    }
}

struct HistoryView: View {
    @EnvironmentObject private var history: HistoryStore
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                if history.records.isEmpty {
                    Text("No workouts yet. Finish one and it shows up here.")
                        .foregroundStyle(.secondary)
                        .listRowBackground(Theme.card)
                } else {
                    Section {
                        HStack {
                            stat("\(history.records.count)", "Workouts")
                            stat("\(history.totalSeconds / 60)", "Minutes")
                            stat("\(history.currentStreak)", "Day streak")
                        }
                        .padding(.vertical, 6)
                    }
                    .listRowBackground(Theme.card)
                    Section("Completed") {
                        ForEach(history.records) { record in
                            VStack(alignment: .leading, spacing: 2) {
                                Text(record.date.formatted(date: .abbreviated, time: .shortened))
                                    .font(.headline)
                                Text("\(formatTime(record.seconds)) · \(record.exercises) exercises · \(record.rounds) round\(record.rounds == 1 ? "" : "s")")
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                            }
                        }
                        .onDelete { history.delete(at: $0) }
                    }
                    .listRowBackground(Theme.card)
                }
            }
            .scrollContentBackground(.hidden)
            .background(Theme.background.ignoresSafeArea())
            .navigationTitle("History")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
        .tint(Theme.accent)
    }

    private func stat(_ value: String, _ label: String) -> some View {
        VStack {
            Text(value)
                .font(.system(size: 32, weight: .heavy, design: .rounded))
                .foregroundStyle(Theme.gradient)
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}
