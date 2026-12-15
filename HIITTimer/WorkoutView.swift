import SwiftUI
import UIKit

struct WorkoutView: View {
    @ObservedObject var engine: WorkoutEngine
    let style: FigureStyle
    @Environment(\.dismiss) private var dismiss

    private var phaseColor: Color {
        if engine.isFinished { return Color(red: 0.36, green: 0.22, blue: 0.78) }
        switch engine.currentStep?.kind {
        case .work: return Color(red: 0.90, green: 0.22, blue: 0.22)
        case .rest: return Color(red: 0.10, green: 0.42, blue: 0.85)
        default: return Color(red: 0.93, green: 0.52, blue: 0.08)
        }
    }

    private var phaseKey: String { "\(engine.index)-\(engine.isFinished)" }

    var body: some View {
        ZStack {
            phaseColor
                .ignoresSafeArea()
                .animation(.easeInOut(duration: 0.6), value: phaseKey)
            LinearGradient(colors: [.white.opacity(0.14), .clear, .black.opacity(0.4)],
                           startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()
            if engine.isFinished {
                ConfettiView()
                    .ignoresSafeArea()
                    .allowsHitTesting(false)
            }
            VStack(spacing: 16) {
                header
                if !engine.isFinished {
                    ProgressView(value: engine.overallProgress)
                        .tint(.white)
                }
                Spacer(minLength: 0)
                if engine.isFinished {
                    finished
                } else if let step = engine.currentStep {
                    active(step)
                }
                Spacer(minLength: 0)
                if !engine.isFinished {
                    controls
                }
            }
            .padding()
            .foregroundStyle(.white)
        }
        .preferredColorScheme(.dark)
        .onAppear { UIApplication.shared.isIdleTimerDisabled = true }
        .onDisappear { UIApplication.shared.isIdleTimerDisabled = false }
    }

    // MARK: Pieces

    private var header: some View {
        HStack {
            glassButton("xmark", label: "End workout") { dismiss() }
            Spacer()
            if !engine.isFinished {
                Text("\(formatTime(engine.totalSecondsLeft)) left")
                    .font(.system(.headline, design: .rounded))
                    .monospacedDigit()
                Spacer()
                glassButton(engine.isMuted ? "speaker.slash.fill" : "speaker.wave.2.fill",
                            label: engine.isMuted ? "Unmute voice" : "Mute voice") { engine.toggleMute() }
            }
        }
    }

    private func glassButton(_ icon: String, label: String, action: @escaping () -> Void) -> some View {
        Button {
            Haptics.select()
            action()
        } label: {
            Image(systemName: icon)
                .font(.title3.weight(.semibold))
                .frame(width: 46, height: 46)
                .background(.ultraThinMaterial, in: Circle())
        }
        .buttonStyle(PressableStyle())
        .accessibilityLabel(label)
    }

    private func active(_ step: WorkoutStep) -> some View {
        let counting = (1...3).contains(engine.secondsLeft)
        return VStack(spacing: 14) {
            Text(step.kind == .prepare ? "GET READY" : "ROUND \(step.round) · EXERCISE \(step.exerciseNumber)")
                .font(.caption.weight(.bold))
                .tracking(1.5)
                .opacity(0.8)
            Text(step.title)
                .font(.system(size: 42, weight: .heavy, design: .rounded))
                .multilineTextAlignment(.center)
                .minimumScaleFactor(0.5)
                .lineLimit(2)

            ZStack {
                Circle()
                    .fill(.white.opacity(0.1))
                Circle()
                    .stroke(.white.opacity(0.22), lineWidth: 14)
                // The ring is driven by the clock rather than by published state, so it
                // sweeps smoothly without re-rendering the rest of the screen.
                TimelineView(.animation(paused: engine.isPaused)) { timeline in
                    Circle()
                        .trim(from: 0, to: 1 - engine.progress(at: timeline.date))
                        .stroke(.white, style: StrokeStyle(lineWidth: 14, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                        .shadow(color: .white.opacity(0.6), radius: 8)
                }
                // Shows the current exercise, or a preview of the next one while resting.
                Figure3DView(animation: FigureLibrary.animation(for: figureName(for: step)),
                             style: style, paused: engine.isPaused)
                    .clipShape(Circle())
                    .padding(16)
                    .allowsHitTesting(false)
                    .opacity(step.kind == .work ? 1 : 0.6)
                if engine.isPaused {
                    Text("PAUSED")
                        .font(.system(.title3, design: .rounded).weight(.heavy))
                        .tracking(2)
                        .padding(.horizontal, 18)
                        .padding(.vertical, 8)
                        .background(.ultraThinMaterial, in: Capsule())
                }
            }
            .aspectRatio(1, contentMode: .fit)
            .frame(maxWidth: 300, maxHeight: 300)
            .scaleEffect(counting ? 1.05 : 1)
            .animation(.spring(response: 0.3, dampingFraction: 0.45), value: engine.secondsLeft)
            .contentShape(Circle())
            .onTapGesture {
                Haptics.tap()
                engine.togglePause()
            }

            Text("\(engine.secondsLeft)")
                .font(.system(size: 84, weight: .bold, design: .rounded))
                .monospacedDigit()
                .lineLimit(1)
                .contentTransition(.numericText())
                .scaleEffect(counting ? 1.12 : 1)
                .animation(.spring(response: 0.3, dampingFraction: 0.6), value: engine.secondsLeft)

            upNext(for: step)
        }
    }

    @ViewBuilder
    private func upNext(for step: WorkoutStep) -> some View {
        if engine.upcoming.isEmpty {
            Text("Last one!")
                .font(.title3.weight(.bold))
        } else {
            VStack(spacing: 8) {
                Text("UP NEXT")
                    .font(.caption2.weight(.bold))
                    .tracking(1.5)
                    .opacity(0.7)
                HStack(spacing: 8) {
                    ForEach(Array(engine.upcoming.enumerated()), id: \.offset) { _, name in
                        Text(name)
                            .font(.caption.weight(.semibold))
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 7)
                            .background(.white.opacity(0.18), in: Capsule())
                    }
                }
            }
        }
    }

    private func figureName(for step: WorkoutStep) -> String {
        step.kind == .work ? step.figure : (step.nextFigure ?? step.figure)
    }

    private var finished: some View {
        VStack(spacing: 20) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 100))
                .symbolRenderingMode(.hierarchical)
            Text("Workout Complete")
                .font(.system(size: 36, weight: .heavy, design: .rounded))
            Text("\(formatTime(engine.workoutSeconds)) total")
                .font(.title3.weight(.semibold))
                .opacity(0.9)
            Button {
                Haptics.tap()
                dismiss()
            } label: {
                Text("Done")
                    .font(.headline)
                    .padding(.horizontal, 56)
                    .padding(.vertical, 15)
                    .background(.ultraThinMaterial, in: Capsule())
            }
            .buttonStyle(PressableStyle())
            .padding(.top, 12)
        }
    }

    private var controls: some View {
        VStack(spacing: 18) {
            if engine.currentStep?.kind == .rest {
                Button {
                    Haptics.select()
                    engine.addTime(10)
                } label: {
                    Label("10 s rest", systemImage: "plus")
                        .font(.subheadline.weight(.semibold))
                        .padding(.horizontal, 18)
                        .padding(.vertical, 9)
                        .background(.ultraThinMaterial, in: Capsule())
                }
                .buttonStyle(PressableStyle())
            }
            HStack(spacing: 30) {
                controlButton("backward.fill", label: "Previous", size: 22) { engine.skipBack() }
                controlButton(engine.isPaused ? "play.fill" : "pause.fill",
                              label: engine.isPaused ? "Resume" : "Pause", size: 34) { engine.togglePause() }
                controlButton("forward.fill", label: "Skip", size: 22) { engine.skipForward() }
            }
        }
        .padding(.bottom, 12)
    }

    private func controlButton(_ icon: String, label: String, size: CGFloat,
                               action: @escaping () -> Void) -> some View {
        Button {
            Haptics.tap()
            action()
        } label: {
            Image(systemName: icon)
                .font(.system(size: size, weight: .bold))
                .frame(width: size * 2.5, height: size * 2.5)
                .background(.ultraThinMaterial, in: Circle())
        }
        .buttonStyle(PressableStyle())
        .accessibilityLabel(label)
    }
}
