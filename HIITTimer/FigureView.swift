import CoreGraphics
import Foundation

extension FigureLibrary {
    /// Picks an animation from the exercise name, so renamed or custom
    /// exercises with a recognisable name still get the right figure.
    static func animation(for name: String) -> FigureAnimation {
        let n = name.lowercased().replacingOccurrences(of: "-", with: " ")
        func has(_ words: String...) -> Bool { words.contains { n.contains($0) } }

        let isPushup = has("push", "press up")
        if has("diamond") { return diamondPushups }
        if has("wide") && isPushup { return widePushups }
        if isPushup { return pushups }
        if has("pull", "chin up", "chinup") { return pullUps }
        if has("squat") { return squats }
        if has("calf") { return calfRaises }
        if has("wall sit") { return wallSits }
        if has("side plank") { return has("left") ? sidePlankLeft : sidePlankRight }
        if has("plank") { return planks }
        if has("burpee") { return burpees }
        if has("mountain") { return mountainClimbers }
        if has("lunge") { return lunges }
        if has("twist") { return russianTwists }
        if has("bicycle", "crunch") { return bicycleCrunches }
        return generic
    }
}

extension FigureAnimation {
    /// The pose at a point in time, easing smoothly between key poses.
    func pose(at time: Double) -> [CGFloat] {
        guard frames.count > 1 else { return frames.first ?? [] }
        let position = time / segment
        let index = Int(position.rounded(.down))
        let fraction = position - Double(index)
        let eased = CGFloat(0.5 - 0.5 * cos(Double.pi * fraction))
        let from = frames[((index % frames.count) + frames.count) % frames.count]
        let to = frames[(((index + 1) % frames.count) + frames.count) % frames.count]
        return zip(from, to).map { $0 + ($1 - $0) * eased }
    }

    /// A pose that shows the exercise at a glance, for still thumbnails.
    var keyPose: [CGFloat] {
        frames[min(1, frames.count - 1)]
    }
}
