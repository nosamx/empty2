import CoreGraphics
import Foundation

struct FigureChoice: Identifiable {
    let key: String
    let title: String
    var id: String { key }
}

extension FigureLibrary {
    /// Every animation a person can pick for an exercise.
    static let catalog: [FigureChoice] = [
        FigureChoice(key: "pushups", title: "Push-ups"),
        FigureChoice(key: "diamondPushups", title: "Diamond push-ups"),
        FigureChoice(key: "widePushups", title: "Wide push-ups"),
        FigureChoice(key: "pullUps", title: "Pull-ups"),
        FigureChoice(key: "tricepDips", title: "Tricep dips"),
        FigureChoice(key: "squats", title: "Squats"),
        FigureChoice(key: "jumpSquats", title: "Jump squats"),
        FigureChoice(key: "lunges", title: "Lunges"),
        FigureChoice(key: "stepUps", title: "Step-ups"),
        FigureChoice(key: "calfRaises", title: "Calf raises"),
        FigureChoice(key: "wallSits", title: "Wall sit"),
        FigureChoice(key: "gluteBridges", title: "Glute bridge"),
        FigureChoice(key: "donkeyKicks", title: "Donkey kicks"),
        FigureChoice(key: "planks", title: "Plank"),
        FigureChoice(key: "sidePlankRight", title: "Side plank (right)"),
        FigureChoice(key: "sidePlankLeft", title: "Side plank (left)"),
        FigureChoice(key: "mountainClimbers", title: "Mountain climbers"),
        FigureChoice(key: "burpees", title: "Burpees"),
        FigureChoice(key: "jumpingJacks", title: "Jumping jacks"),
        FigureChoice(key: "highKnees", title: "High knees"),
        FigureChoice(key: "buttKicks", title: "Butt kicks"),
        FigureChoice(key: "crunches", title: "Crunches"),
        FigureChoice(key: "sitUps", title: "Sit-ups"),
        FigureChoice(key: "bicycleCrunches", title: "Bicycle crunches"),
        FigureChoice(key: "russianTwists", title: "Russian twists"),
        FigureChoice(key: "legRaises", title: "Leg raises"),
        FigureChoice(key: "flutterKicks", title: "Flutter kicks"),
        FigureChoice(key: "superman", title: "Superman"),
        FigureChoice(key: "march", title: "March in place"),
    ]

    static func animation(key: String) -> FigureAnimation? {
        switch key {
        case "pushups": return pushups
        case "diamondPushups": return diamondPushups
        case "widePushups": return widePushups
        case "pullUps": return pullUps
        case "tricepDips": return tricepDips
        case "squats": return squats
        case "jumpSquats": return jumpSquats
        case "lunges": return lunges
        case "stepUps": return stepUps
        case "calfRaises": return calfRaises
        case "wallSits": return wallSits
        case "gluteBridges": return gluteBridges
        case "donkeyKicks": return donkeyKicks
        case "planks": return planks
        case "sidePlankRight": return sidePlankRight
        case "sidePlankLeft": return sidePlankLeft
        case "mountainClimbers": return mountainClimbers
        case "burpees": return burpees
        case "jumpingJacks": return jumpingJacks
        case "highKnees": return highKnees
        case "buttKicks": return buttKicks
        case "crunches": return crunches
        case "sitUps": return sitUps
        case "bicycleCrunches": return bicycleCrunches
        case "russianTwists": return russianTwists
        case "legRaises": return legRaises
        case "flutterKicks": return flutterKicks
        case "superman": return superman
        case "march": return march
        default: return nil
        }
    }

    /// Resolves a figure id: either "key:<animation>" for a picked animation, or an exercise
    /// name, which is matched by keywords so custom exercises still get a sensible figure.
    static func animation(for figureID: String) -> FigureAnimation {
        if figureID.hasPrefix("key:"), let picked = animation(key: String(figureID.dropFirst(4))) {
            return picked
        }
        let n = " " + figureID.lowercased().replacingOccurrences(of: "-", with: " ") + " "
        func has(_ words: String...) -> Bool { words.contains { n.contains($0) } }

        let isPushup = has("push", "press up")
        if has("diamond") { return diamondPushups }
        if has("wide") && isPushup { return widePushups }
        if has("dip") { return tricepDips }
        if isPushup { return pushups }
        if has("pull", "chin up", "chinup") { return pullUps }
        if has("jump squat", "squat jump") { return jumpSquats }
        if has("wall sit") { return wallSits }
        if has("squat") { return squats }
        if has("calf") { return calfRaises }
        if has("bridge", "hip thrust", "hip raise") { return gluteBridges }
        if has("donkey", "kickback", "kick back") { return donkeyKicks }
        if has("side plank") { return has("left") ? sidePlankLeft : sidePlankRight }
        if has("mountain") { return mountainClimbers }
        if has("plank") { return planks }
        if has("burpee") { return burpees }
        if has("jumping jack", "star jump") { return jumpingJacks }
        if has("high knee") { return highKnees }
        if has("butt kick", "heel kick") { return buttKicks }
        if has("step up", "box step") { return stepUps }
        if has("lunge") { return lunges }
        if has("twist") { return russianTwists }
        if has("bicycle") { return bicycleCrunches }
        if has("sit up", "situp") { return sitUps }
        if has("crunch") { return crunches }
        if has("leg raise", "leg lift") { return legRaises }
        if has("flutter", "scissor") { return flutterKicks }
        if has("superman", "back extension") { return superman }
        if has("jog", "run", "march", "skip") { return highKnees }
        return march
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
