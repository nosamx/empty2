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
        FigureChoice(key: "pushupRotation", title: "Push-up & rotation"),
        FigureChoice(key: "oneLegPushup", title: "Single-leg push-up"),
        FigureChoice(key: "upDownPlank", title: "Up-down plank"),
        FigureChoice(key: "plankTaps", title: "Plank shoulder taps"),
        FigureChoice(key: "highPlank", title: "Straight-arm plank"),
        FigureChoice(key: "sideArmRaise", title: "Side arm raises"),
        FigureChoice(key: "armCircles", title: "Arm circles"),
        FigureChoice(key: "punches", title: "Punches"),
        FigureChoice(key: "sumoSquats", title: "Sumo / plié squats"),
        FigureChoice(key: "sumoCalfRaises", title: "Sumo squat calf raises"),
        FigureChoice(key: "splitSquat", title: "Split squat"),
        FigureChoice(key: "sideLunges", title: "Side lunges"),
        FigureChoice(key: "curtsyLunges", title: "Curtsy lunges"),
        FigureChoice(key: "lungeKneeHop", title: "Lunge knee hops"),
        FigureChoice(key: "reverseLungeKick", title: "Reverse lunge & kick"),
        FigureChoice(key: "singleLegCalfRaise", title: "Single-leg calf raise"),
        FigureChoice(key: "oneLegBridge", title: "Single-leg bridge"),
        FigureChoice(key: "froggyLifts", title: "Froggy glute lifts"),
        FigureChoice(key: "fireHydrant", title: "Fire hydrant"),
        FigureChoice(key: "birdDog", title: "Bird dog"),
        FigureChoice(key: "reverseCrunches", title: "Reverse crunches"),
        FigureChoice(key: "sideLyingLegLift", title: "Side-lying leg lift"),
        FigureChoice(key: "sideLegCircles", title: "Side leg circles"),
        FigureChoice(key: "bottomLegLift", title: "Inner-thigh leg lift"),
        FigureChoice(key: "kneelingLungeStretch", title: "Kneeling lunge stretch"),
        FigureChoice(key: "calfStretch", title: "Calf stretch"),
        FigureChoice(key: "tricepsStretch", title: "Triceps stretch"),
        FigureChoice(key: "shoulderStretch", title: "Shoulder stretch"),
        FigureChoice(key: "catCow", title: "Cat-cow"),
        FigureChoice(key: "cobra", title: "Cobra stretch"),
        FigureChoice(key: "childsPose", title: "Child's pose"),
        FigureChoice(key: "spinalTwist", title: "Lying spinal twist"),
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
        case "sideArmRaise": return sideArmRaise
        case "armCircles": return armCircles
        case "sumoSquats": return sumoSquats
        case "sumoCalfRaises": return sumoCalfRaises
        case "sideLunges": return sideLunges
        case "curtsyLunges": return curtsyLunges
        case "shoulderStretch": return shoulderStretch
        case "punches": return punches
        case "tricepsStretch": return tricepsStretch
        case "splitSquat": return splitSquat
        case "lungeKneeHop": return lungeKneeHop
        case "reverseLungeKick": return reverseLungeKick
        case "singleLegCalfRaise": return singleLegCalfRaise
        case "calfStretch": return calfStretch
        case "highPlank": return highPlank
        case "plankTaps": return plankTaps
        case "upDownPlank": return upDownPlank
        case "pushupRotation": return pushupRotation
        case "oneLegPushup": return oneLegPushup
        case "birdDog": return birdDog
        case "fireHydrant": return fireHydrant
        case "reverseCrunches": return reverseCrunches
        case "oneLegBridge": return oneLegBridge
        case "froggyLifts": return froggyLifts
        case "cobra": return cobra
        case "catCow": return catCow
        case "childsPose": return childsPose
        case "kneelingLungeStretch": return kneelingLungeStretch
        case "spinalTwist": return spinalTwist
        case "sideLyingLegLift": return sideLyingLegLift
        case "sideLegCircles": return sideLegCircles
        case "bottomLegLift": return bottomLegLift
        default: return nil
        }
    }

    /// Resolves a figure id: either "key:<animation>" for a picked animation, or an exercise
    /// name, which is matched by keywords so custom exercises still get a sensible figure.
    static func animation(for figureID: String) -> FigureAnimation {
        animation(key: key(for: figureID)) ?? march
    }

    /// The animation key for a figure id. Order matters: specific phrases come before
    /// the general words they contain ("side plank" before "plank").
    static func key(for figureID: String) -> String {
        if figureID.hasPrefix("key:") {
            let picked = String(figureID.dropFirst(4))
            if animation(key: picked) != nil { return picked }
        }
        let n = " " + figureID.lowercased()
            .replacingOccurrences(of: "-", with: " ")
            .replacingOccurrences(of: "’", with: "'") + " "
        func has(_ words: String...) -> Bool { words.contains { n.contains($0) } }

        // Stretches and mobility
        if has("triceps stretch", "tricep stretch", "overhead stretch") { return "tricepsStretch" }
        if has("shoulder stretch", "cross body", "crossbody") { return "shoulderStretch" }
        if has("calf stretch") { return "calfStretch" }
        if has("kneeling lunge", "hip flexor") { return "kneelingLungeStretch" }
        if has("cat cow", "cat camel") { return "catCow" }
        if has("cobra", "upward dog", "up dog") { return "cobra" }
        if has("child's pose", "childs pose", "child pose") { return "childsPose" }
        if has("spine", "spinal", "lumbar") { return "spinalTwist" }
        // Upper body
        if has("diamond") { return "diamondPushups" }
        let isPushup = has("push", "press up")
        if isPushup && has("rotation", "rotate", "t push") { return "pushupRotation" }
        if isPushup && has("one leg", "single leg", "1 leg") { return "oneLegPushup" }
        if has("wide") && isPushup { return "widePushups" }
        if has(" dip") { return "tricepDips" }
        if isPushup { return "pushups" }
        if has("pull", "chin up", "chinup") { return "pullUps" }
        if has("arm circle") { return "armCircles" }
        if has("arm raise", "lateral raise", "side raise") { return "sideArmRaise" }
        if has("punch", "boxing", "jab", "shadow box") { return "punches" }
        if has("up and down plank", "up down plank", "up & down plank", "plank up") { return "upDownPlank" }
        if has("plank tap", "shoulder tap") { return "plankTaps" }
        // Legs and glutes
        if has("jump squat", "jumping squat", "squat jump") { return "jumpSquats" }
        if has("wall sit") { return "wallSits" }
        if has("sumo squat calf", "plie calf", "plié calf") { return "sumoCalfRaises" }
        if has("split squat", "bulgarian") { return "splitSquat" }
        if has("sumo", "plie", "plié") { return "sumoSquats" }
        if has("squat") { return "squats" }
        if has("calf") { return has("single", "one leg", "left", "right") ? "singleLegCalfRaise" : "calfRaises" }
        if has("one leg bridge", "single leg bridge", "one leg glute", "single leg glute") { return "oneLegBridge" }
        if has("frog") { return "froggyLifts" }
        if has("bridge", "hip thrust", "hip raise") { return "gluteBridges" }
        if has("donkey", "kickback", "kick back") { return "donkeyKicks" }
        if has("fire hydrant", "hydrant") { return "fireHydrant" }
        if has("bird dog") { return "birdDog" }
        if has("curtsy") { return "curtsyLunges" }
        if has("side lunge", "lateral lunge", "cossack") { return "sideLunges" }
        if has("knee hop", "lunge hop") { return "lungeKneeHop" }
        if has("lunge") && has("kick") { return "reverseLungeKick" }
        if has("bottom leg", "inner thigh", "inner leg", "adductor") { return "bottomLegLift" }
        if has("leg circle") { return "sideLegCircles" }
        if has("side leg", "side lying", "side lying leg", "lateral leg", "clam") { return "sideLyingLegLift" }
        // Core
        if has("side plank") { return has("left") ? "sidePlankLeft" : "sidePlankRight" }
        if has("mountain") { return "mountainClimbers" }
        if has("straight arm plank", "high plank", "straight-arm plank") { return "highPlank" }
        if has("plank") { return "planks" }
        if has("burpee") { return "burpees" }
        if has("jumping jack", "star jump") { return "jumpingJacks" }
        if has("high knee", "high step") { return "highKnees" }
        if has("butt kick", "heel kick") { return "buttKicks" }
        if has("step up", "box step") { return "stepUps" }
        if has("lunge") { return "lunges" }
        if has("twist") { return "russianTwists" }
        if has("bicycle") { return "bicycleCrunches" }
        if has("reverse crunch") { return "reverseCrunches" }
        if has("sit up", "situp") { return "sitUps" }
        if has("crunch") { return "crunches" }
        if has("leg raise", "leg lift") { return "legRaises" }
        if has("flutter", "scissor") { return "flutterKicks" }
        if has("superman", "back extension") { return "superman" }
        if has("jog", "run", "march", "skip") { return "highKnees" }
        return "march"
    }
}

extension FigureAnimation {
    /// The pose at a point in time, easing smoothly between key poses.
    /// Values are 26 joint coordinates, followed by 13 joint depths when the animation has them.
    func pose(at time: Double) -> [CGFloat] {
        guard frames.count > 1 else { return keyFrame(0) }
        let position = time / segment
        let index = Int(position.rounded(.down))
        let fraction = position - Double(index)
        let eased = CGFloat(0.5 - 0.5 * cos(Double.pi * fraction))
        let from = keyFrame(((index % frames.count) + frames.count) % frames.count)
        let to = keyFrame((((index + 1) % frames.count) + frames.count) % frames.count)
        return zip(from, to).map { $0 + ($1 - $0) * eased }
    }

    /// A pose that shows the exercise at a glance, for still thumbnails.
    var keyPose: [CGFloat] {
        keyFrame(min(1, frames.count - 1))
    }

    private func keyFrame(_ i: Int) -> [CGFloat] {
        guard frames.indices.contains(i) else { return [] }
        guard depth.indices.contains(i), depth[i].count == 13 else { return frames[i] }
        return frames[i] + depth[i]
    }
}
}
