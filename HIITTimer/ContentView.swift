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

    private let durationRange = 5...600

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
        let durations = Set(store.settings.exercises.map(\.duration))
        if durations.count == 1, let only = durations.first {
            return "\(only)s"
        }
        return "Mixed"
    }

    var body: some View {
        NavigationStack {
            List {
                workoutSection
                durationSection
                voiceSection
                exerciseSection
                Section {
                    Button("Reset to defaults", role: .destructive) {
                        confirmingReset = true
                    }
                }
            }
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
            .safeAreaInset(edge: .bottom) {
                Button {
                    engine.start(with: store.settings)
                    showingWorkout = true
                } label: {
                    Text("Start Workout")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                }
                .buttonStyle(.borderedProminent)
                .tint(.orange)
                .disabled(store.settings.activeExercises.isEmpty)
                .padding()
                .background(.bar)
            }
            .alert("New Exercise", isPresented: $addingExercise) {
                TextField("Name", text: $newExerciseName)
                Button("Add") {
                    let name = newExerciseName.trimmingCharacters(in: .whitespacesAndNewlines)
                    if !name.isEmpty {
                        store.settings.exercises.append(
                            Exercise(name: name, duration: WorkoutSettings.defaultDuration))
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
            }
            .onAppear {
                engine.onFinish = { [history] settings in
                    history.add(WorkoutRecord(date: Date(), seconds: settings.totalSeconds,
                                              exercises: settings.activeExercises.count,
                                              rounds: settings.rounds))
                }
            }
        }
    }

    private var workoutSection: some View {
        Section {
            Menu {
                ForEach(WorkoutSettings.presets) { preset in
                    Button(preset.name) { store.settings.apply(preset) }
                }
            } label: {
                settingRow("Preset", value: "Choose…")
            }
            Stepper(value: $store.settings.rounds, in: 1...20) {
                settingRow("Rounds", value: "\(store.settings.rounds)")
            }
            Stepper(value: $store.settings.rest, in: 0...300, step: 5) {
                settingRow("Rest between exercises",
                           value: store.settings.rest == 0 ? "Off" : "\(store.settings.rest)s")
            }
            Stepper(value: $store.settings.prepareSeconds, in: 3...60) {
                settingRow("Get ready", value: "\(store.settings.prepareSeconds)s")
            }
        } header: {
            Text("Workout")
        } footer: {
            Text("Total time: \(formatTime(store.settings.totalSeconds))")
        }
    }

    private var durationSection: some View {
        Section {
            Stepper(value: allDurations, in: durationRange, step: 5) {
                settingRow("Set all exercises", value: allDurationsLabel)
            }
        } footer: {
            Text("Changes every exercise at once. Adjust individual lengths below.")
        }
    }

    private var voiceSection: some View {
        Section {
            Toggle("Voice announcements", isOn: $store.settings.voiceEnabled)
            if store.settings.voiceEnabled {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Voice speed")
                    Slider(value: $store.settings.voiceRate, in: 0.4...0.6, step: 0.02) {
                        Text("Voice speed")
                    } minimumValueLabel: {
                        Image(systemName: "tortoise.fill")
                    } maximumValueLabel: {
                        Image(systemName: "hare.fill")
                    }
                }
                Toggle("Call out halfway", isOn: $store.settings.halfwayCallout)
            }
            Toggle("Haptic feedback", isOn: $store.settings.hapticsEnabled)
            Toggle("Keep running when locked", isOn: $store.settings.keepRunningLocked)
        } header: {
            Text("Voice & Feedback")
        } footer: {
            Text("Keep running lets the timer and voice continue with the screen locked or the app in the background. For a better voice, download an Enhanced or Premium one in Settings > Accessibility > Spoken Content > Voices.")
        }
    }

    private var exerciseSection: some View {
        Section {
            ForEach($store.settings.exercises) { $exercise in
                Stepper(value: $exercise.duration, in: durationRange, step: 5) {
                    HStack {
                        Button {
                            exercise.enabled.toggle()
                        } label: {
                            Image(systemName: exercise.enabled ? "checkmark.circle.fill" : "circle")
                                .font(.title3)
                                .foregroundStyle(exercise.enabled ? Color.orange : Color.secondary)
                        }
                        .buttonStyle(.plain)
                        Text(exercise.name)
                            .foregroundStyle(exercise.enabled ? Color.primary : Color.secondary)
                        Spacer()
                        Text("\(exercise.duration)s")
                            .monospacedDigit()
                            .foregroundStyle(.secondary)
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
                newExerciseName = ""
                addingExercise = true
            } label: {
                Label("Add Exercise", systemImage: "plus.circle.fill")
            }
        } header: {
            Text("Exercises")
        } footer: {
            Text("Tap the circle to include or skip an exercise. Swipe left to delete. Tap Edit to reorder.")
        }
    }

    private func settingRow(_ title: String, value: String) -> some View {
        HStack {
            Text(title)
            Spacer()
            Text(value)
                .monospacedDigit()
                .foregroundStyle(.secondary)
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
                } else {
                    Section {
                        HStack {
                            stat("\(history.records.count)", "Workouts")
                            stat("\(history.totalSeconds / 60)", "Minutes")
                            stat("\(history.currentStreak)", "Day streak")
                        }
                    }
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
                }
            }
            .navigationTitle("History")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }

    private func stat(_ value: String, _ label: String) -> some View {
        VStack {
            Text(value)
                .font(.system(size: 30, weight: .bold, design: .rounded))
                .foregroundStyle(.orange)
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}
