import AVFoundation
import SwiftUI

struct ExerciseDetailView: View {
    @Binding var exercise: Exercise
    let style: FigureStyle
    let onDelete: () -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var yaw: Float = 0
    @State private var dragStartYaw: Float?

    private let quickDurations = [20, 30, 40, 45, 60]

    /// Rotates the model on sideways drags only, so pulling down still closes the sheet.
    private var rotateGesture: some Gesture {
        DragGesture(minimumDistance: 12)
            .onChanged { value in
                guard abs(value.translation.width) > abs(value.translation.height) else { return }
                let start = dragStartYaw ?? yaw
                if dragStartYaw == nil { dragStartYaw = yaw }
                yaw = start + Float(value.translation.width / 110)
            }
            .onEnded { _ in dragStartYaw = nil }
    }

    private var durationSlider: Binding<Double> {
        Binding(get: { Double(exercise.duration) }, set: { exercise.duration = Int($0) })
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                ZStack(alignment: .bottom) {
                    Theme.gradient
                    Figure3DView(animation: FigureLibrary.animation(for: exercise.name), style: style,
                                 yaw: yaw, autoOrbit: false)
                    Label("Swipe sideways to rotate · double-tap to reset", systemImage: "hand.draw.fill")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 7)
                        .background(.ultraThinMaterial, in: Capsule())
                        .padding(.bottom, 14)
                        .allowsHitTesting(false)
                }
                .overlay(alignment: .topTrailing) {
                    Button {
                        Haptics.tap()
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 15, weight: .bold))
                            .foregroundStyle(.white)
                            .frame(width: 36, height: 36)
                            .background(.ultraThinMaterial, in: Circle())
                    }
                    .buttonStyle(PressableStyle())
                    .padding(12)
                    .accessibilityLabel("Close")
                }
                .contentShape(Rectangle())
                .simultaneousGesture(rotateGesture)
                .onTapGesture(count: 2) {
                    Haptics.select()
                    withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) { yaw = 0 }
                }
                .frame(height: 360)
                .clipShape(RoundedRectangle(cornerRadius: 30, style: .continuous))
                .shadow(color: Theme.accent2.opacity(0.3), radius: 20, y: 10)

                VStack(spacing: 4) {
                    Text(exercise.name)
                        .font(.system(size: 30, weight: .heavy, design: .rounded))
                        .multilineTextAlignment(.center)
                    Text(exercise.enabled ? "In your workout" : "Skipped")
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(.secondary)
                }

                VStack(spacing: 14) {
                    HStack {
                        Label("Duration", systemImage: "timer")
                            .font(.headline)
                        Spacer()
                        Text("\(exercise.duration)s")
                            .font(.system(size: 30, weight: .bold, design: .rounded))
                            .monospacedDigit()
                            .contentTransition(.numericText())
                            .animation(.spring(response: 0.3, dampingFraction: 0.8), value: exercise.duration)
                    }
                    HStack(spacing: 8) {
                        ForEach(quickDurations, id: \.self) { seconds in
                            Button {
                                Haptics.select()
                                exercise.duration = seconds
                            } label: {
                                Text("\(seconds)s")
                                    .font(.footnote.weight(.bold))
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 9)
                                    .background(exercise.duration == seconds
                                                ? AnyShapeStyle(Theme.gradient)
                                                : AnyShapeStyle(Color.white.opacity(0.1)),
                                                in: Capsule())
                                    .foregroundStyle(.white)
                            }
                            .buttonStyle(PressableStyle())
                        }
                    }
                    Slider(value: durationSlider, in: 5...300, step: 5)
                }
                .padding(16)
                .background(Theme.card, in: RoundedRectangle(cornerRadius: 22, style: .continuous))

                Toggle(isOn: $exercise.enabled) {
                    Label("Include in workout", systemImage: "checkmark.circle.fill")
                        .font(.headline)
                }
                .padding(16)
                .background(Theme.card, in: RoundedRectangle(cornerRadius: 22, style: .continuous))

                Button(role: .destructive) {
                    Haptics.tap()
                    onDelete()
                    dismiss()
                } label: {
                    Label("Delete exercise", systemImage: "trash")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 15)
                        .foregroundStyle(.red)
                        .background(Color.red.opacity(0.14), in: RoundedRectangle(cornerRadius: 22, style: .continuous))
                }
                .buttonStyle(PressableStyle())
            }
            .padding(20)
        }
        .background(Theme.background.ignoresSafeArea())
        .tint(Theme.accent)
        .preferredColorScheme(.dark)
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
    }
}

struct SettingsView: View {
    @EnvironmentObject private var store: SettingsStore
    @Environment(\.dismiss) private var dismiss
    @State private var confirmingReset = false

    private var currentVoiceName: String {
        guard let id = store.settings.voiceID else { return "Auto" }
        return VoiceCatalog.voice(id: id)?.name ?? "Auto"
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    HStack(spacing: 16) {
                        FigureThumbnail(name: "Squats", style: store.settings.figureStyle)
                            .padding(4)
                            .frame(width: 96, height: 96)
                            .background(Theme.gradient, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
                        VStack(alignment: .leading, spacing: 12) {
                            swatches("Skin tone", colors: FigureStyle.skinTones, selection: $store.settings.figureSkin)
                            swatches("Outfit", colors: FigureStyle.outfits, selection: $store.settings.figureOutfit)
                        }
                    }
                    .padding(.vertical, 6)
                } header: {
                    Text("Your Athlete")
                }
                .listRowBackground(Theme.card)

                Section {
                    Toggle(isOn: $store.settings.voiceEnabled) {
                        Label("Voice coach", systemImage: "speaker.wave.2.fill")
                    }
                    if store.settings.voiceEnabled {
                        NavigationLink {
                            VoicePickerView()
                        } label: {
                            HStack {
                                Label("Voice", systemImage: "waveform")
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

                Section {
                    Button("Reset everything to defaults", role: .destructive) {
                        confirmingReset = true
                    }
                }
                .listRowBackground(Theme.card)
            }
            .scrollContentBackground(.hidden)
            .background(Theme.background.ignoresSafeArea())
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") { dismiss() }
                        .fontWeight(.semibold)
                }
            }
            .confirmationDialog("Reset settings and exercises? Your saved presets are kept.", isPresented: $confirmingReset,
                                titleVisibility: .visible) {
                Button("Reset", role: .destructive) {
                    // Saved presets are kept; everything else goes back to the defaults.
                    var fresh = WorkoutSettings.standard
                    fresh.customPresets = store.settings.customPresets
                    store.settings = fresh
                }
            }
        }
        .tint(Theme.accent)
        .preferredColorScheme(.dark)
    }

    private func swatches(_ title: String, colors: [UIColor], selection: Binding<Int>) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
            HStack(spacing: 12) {
                ForEach(colors.indices, id: \.self) { i in
                    Button {
                        Haptics.select()
                        selection.wrappedValue = i
                    } label: {
                        Circle()
                            .fill(Color(uiColor: colors[i]))
                            .frame(width: 26, height: 26)
                            .overlay(
                                Circle()
                                    .stroke(Color.white, lineWidth: selection.wrappedValue == i ? 2.5 : 0)
                                    .padding(-4)
                            )
                    }
                    .buttonStyle(PressableStyle())
                }
            }
        }
    }
}

struct ReorderView: View {
    @EnvironmentObject private var store: SettingsStore
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                ForEach(store.settings.exercises) { exercise in
                    HStack(spacing: 12) {
                        FigureThumbnail(name: exercise.name, style: store.settings.figureStyle)
                            .frame(width: 44, height: 44)
                            .background(Theme.gradient, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                        Text(exercise.name)
                            .font(.system(.body, design: .rounded).weight(.semibold))
                        Spacer()
                        Text("\(exercise.duration)s")
                            .monospacedDigit()
                            .foregroundStyle(.secondary)
                    }
                    .listRowBackground(Theme.card)
                }
                .onMove { store.settings.exercises.move(fromOffsets: $0, toOffset: $1) }
                .onDelete { store.settings.exercises.remove(atOffsets: $0) }
            }
            .environment(\.editMode, .constant(.active))
            .scrollContentBackground(.hidden)
            .background(Theme.background.ignoresSafeArea())
            .navigationTitle("Reorder")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") { dismiss() }
                        .fontWeight(.semibold)
                }
            }
        }
        .tint(Theme.accent)
        .preferredColorScheme(.dark)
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
