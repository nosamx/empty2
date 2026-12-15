import SwiftUI
import UIKit

enum Theme {
    static let accent = Color(red: 1.0, green: 0.42, blue: 0.21)
    static let accent2 = Color(red: 1.0, green: 0.22, blue: 0.45)
    static let card = Color.white.opacity(0.07)

    static var gradient: LinearGradient {
        LinearGradient(colors: [accent, accent2], startPoint: .topLeading, endPoint: .bottomTrailing)
    }

    static var background: LinearGradient {
        LinearGradient(colors: [Color(red: 0.05, green: 0.06, blue: 0.11), Color(red: 0.13, green: 0.07, blue: 0.18)],
                       startPoint: .top, endPoint: .bottom)
    }
}

enum Haptics {
    static func tap() { UIImpactFeedbackGenerator(style: .light).impactOccurred() }
    static func select() { UISelectionFeedbackGenerator().selectionChanged() }
}

/// Springy press effect for buttons.
struct PressableStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.93 : 1)
            .opacity(configuration.isPressed ? 0.85 : 1)
            .animation(.spring(response: 0.25, dampingFraction: 0.6), value: configuration.isPressed)
    }
}

/// A row with a label and round minus / plus buttons.
struct CounterRow: View {
    let title: String
    let icon: String
    let valueText: String
    @Binding var value: Int
    let range: ClosedRange<Int>
    var step = 1

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundStyle(Theme.accent)
                .frame(width: 26)
            Text(title)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
            Spacer(minLength: 4)
            roundButton("minus", enabled: value > range.lowerBound) {
                value = max(range.lowerBound, value - step)
            }
            Text(valueText)
                .font(.system(.body, design: .rounded).weight(.semibold))
                .monospacedDigit()
                .frame(minWidth: 52)
                .contentTransition(.numericText())
                .animation(.spring(response: 0.3, dampingFraction: 0.8), value: value)
            roundButton("plus", enabled: value < range.upperBound) {
                value = min(range.upperBound, value + step)
            }
        }
    }

    private func roundButton(_ icon: String, enabled: Bool, action: @escaping () -> Void) -> some View {
        Button {
            Haptics.select()
            action()
        } label: {
            Image(systemName: icon)
                .font(.system(size: 14, weight: .bold))
                .frame(width: 32, height: 32)
                .background(Color.white.opacity(0.12), in: Circle())
                .opacity(enabled ? 1 : 0.35)
        }
        .buttonStyle(PressableStyle())
    }
}

/// Falling confetti for the finish screen.
struct ConfettiView: View {
    private func random(_ i: Int, _ k: Double) -> Double {
        let v = sin(Double(i) * 12.9898 + k * 78.233) * 43758.5453
        return v - floor(v)
    }

    var body: some View {
        TimelineView(.animation) { timeline in
            Canvas { context, size in
                let t = timeline.date.timeIntervalSinceReferenceDate
                for i in 0..<70 {
                    let x = random(i, 1) * size.width + sin(t * 2 + Double(i)) * 14
                    let speed = 70 + random(i, 2) * 130
                    let span = size.height + 40
                    let y = (t * speed + random(i, 3) * span).truncatingRemainder(dividingBy: span) - 20
                    let s = 6 + random(i, 4) * 8
                    let piece = Path(roundedRect: CGRect(x: -s / 2, y: -s * 0.3, width: s, height: s * 0.6),
                                     cornerRadius: 2)
                    let color = Color(hue: random(i, 5), saturation: 0.65, brightness: 1)
                    context.drawLayer { layer in
                        layer.translateBy(x: x, y: y)
                        layer.rotate(by: .radians(t * 3 + Double(i)))
                        layer.fill(piece, with: .color(color))
                    }
                }
            }
        }
    }
}

/// A card showing one setting's value, with large minus / plus buttons.
struct ValueTile: View {
    let title: String
    let icon: String
    let valueText: String
    @Binding var value: Int
    let range: ClosedRange<Int>
    var step = 1

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label(title, systemImage: icon)
                .font(.footnote.weight(.semibold))
                .foregroundStyle(.secondary)
                .lineLimit(1)
            Text(valueText)
                .font(.system(size: 30, weight: .bold, design: .rounded))
                .monospacedDigit()
                .contentTransition(.numericText())
                .animation(.spring(response: 0.3, dampingFraction: 0.8), value: value)
            HStack(spacing: 8) {
                stepButton("minus", delta: -step)
                stepButton("plus", delta: step)
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.card, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .stroke(Color.white.opacity(0.08), lineWidth: 1)
        )
    }

    private func stepButton(_ icon: String, delta: Int) -> some View {
        let enabled = delta < 0 ? value > range.lowerBound : value < range.upperBound
        return Button {
            Haptics.select()
            value = min(range.upperBound, max(range.lowerBound, value + delta))
        } label: {
            Image(systemName: icon)
                .font(.system(size: 14, weight: .bold))
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 34)
                .background(Color.white.opacity(0.1), in: Capsule())
                .opacity(enabled ? 1 : 0.35)
        }
        .buttonStyle(PressableStyle())
        .disabled(!enabled)
    }
}
