import CoreGraphics
import Foundation
import simd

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
    /// The pose at a point in time: 26 joint coordinates followed by 13 joint depths.
    /// In-betweens turn each bone rather than sliding its ends, so limbs keep their length
    /// and swing in arcs; hands and feet that stay put between key poses are pinned with
    /// two-bone IK, and feet or hands that move along the floor lift in a small step.
    func pose(at time: Double) -> [CGFloat] {
        guard frames.count > 1 else { return keyFrame(0) }
        let weights = beats.count == frames.count ? beats : Array(repeating: 1.0, count: frames.count)
        let total = weights.reduce(0, +) * segment
        guard total > 0 else { return keyFrame(0) }
        var t = time.truncatingRemainder(dividingBy: total)
        if t < 0 { t += total }
        var i = 0
        while i < frames.count - 1 && t >= weights[i] * segment {
            t -= weights[i] * segment
            i += 1
        }
        let fraction = min(t / max(weights[i] * segment, 0.0001), 1)
        let a = Skeleton(keyFrame(i))
        let b = Skeleton(keyFrame((i + 1) % frames.count))
        return Skeleton.blend(a, b, Float(eased(fraction)), frontal: frontal, ground: showsGround).values
    }

    /// A pose that shows the exercise at a glance, for still thumbnails.
    var keyPose: [CGFloat] {
        keyFrame(min(max(thumb, 0), frames.count - 1))
    }

    private func keyFrame(_ i: Int) -> [CGFloat] {
        guard frames.indices.contains(i) else { return [] }
        let d = depth.indices.contains(i) && depth[i].count == 13 ? depth[i] : Array(repeating: 0, count: 13)
        return frames[i] + d
    }

    private func eased(_ t: Double) -> Double {
        switch motion {
        case .flow:
            return 0.65 * t + 0.35 * (0.5 - 0.5 * cos(Double.pi * t))
        case .hold:
            return 0.5 - 0.5 * cos(Double.pi * t)
        case .reps:
            let dwell = 0.12
            guard t > dwell else { return 0 }
            let x = (t - dwell) / (1 - dwell)
            return x * x * x * (x * (x * 6 - 15) + 10)
        }
    }
}

/// Joints in grid units (x right, y down, z toward the camera), in the order the poses list them.
struct Skeleton {
    static let head = 0, neck = 1, hip = 2
    /// (is an arm, is the near side, middle joint, end joint, toe or -1)
    static let limbs: [(arm: Bool, near: Bool, mid: Int, end: Int, tip: Int)] = [
        (true, false, 3, 4, -1), (true, true, 5, 6, -1),
        (false, false, 7, 8, 9), (false, true, 10, 11, 12),
    ]
    static let shoulderHalfWidth: Float = 5.25
    static let hipHalfWidth: Float = 3.25
    static let plantDistance: Float = 2.0
    static let floorLevel: Float = 86.0
    static let stepLift: Float = 4.0
    static let toeFloor: Float = 89.8

    var joints: [SIMD3<Float>]

    init(_ v: [CGFloat]) {
        joints = (0..<13).map { i in
            let z = v.count >= 39 ? Float(v[26 + i]) : 0
            return SIMD3(Float(v[i * 2]), Float(v[i * 2 + 1]), z)
        }
    }

    init(joints: [SIMD3<Float>]) { self.joints = joints }

    var values: [CGFloat] {
        joints.flatMap { [CGFloat($0.x), CGFloat($0.y)] } + joints.map { CGFloat($0.z) }
    }

    /// The figure's sideways direction when it faces the camera.
    var side: SIMD3<Float> {
        let t = joints[Self.neck] - joints[Self.hip]
        let p = SIMD3<Float>(-t.y, t.x, 0)
        let l = simd_length(p)
        return l > 1e-6 ? p / l : SIMD3(1, 0, 0)
    }

    func limbRoot(arm: Bool, near: Bool, frontal: Bool) -> SIMD3<Float> {
        let base = joints[arm ? Self.neck : Self.hip]
        guard frontal else { return base }
        let w = arm ? Self.shoulderHalfWidth : Self.hipHalfWidth
        return base + side * (near ? w : -w)
    }

    static func blend(_ a: Skeleton, _ b: Skeleton, _ u: Float, frontal: Bool, ground: Bool) -> Skeleton {
        let A = a.joints, B = b.joints
        var j = A
        func mix(_ x: Float, _ y: Float) -> Float { x + (y - x) * u }
        func bone(_ pa: SIMD3<Float>, _ pb: SIMD3<Float>, _ now: SIMD3<Float>, _ child: Int) -> SIMD3<Float> {
            let da = A[child] - pa, db = B[child] - pb
            let length = mix(simd_length(da), simd_length(db))
            return now + slerp(normal(da), normal(db), u) * length
        }
        j[hip] = simd_mix(A[hip], B[hip], SIMD3(repeating: u))
        j[neck] = bone(A[hip], B[hip], j[hip], neck)
        j[head] = bone(A[neck], B[neck], j[neck], head)
        var now = Skeleton(joints: j)
        for limb in limbs {
            let ra = a.limbRoot(arm: limb.arm, near: limb.near, frontal: frontal)
            let rb = b.limbRoot(arm: limb.arm, near: limb.near, frontal: frontal)
            let r = now.limbRoot(arm: limb.arm, near: limb.near, frontal: frontal)
            j[limb.mid] = bone(ra, rb, r, limb.mid)
            j[limb.end] = bone(A[limb.mid], B[limb.mid], j[limb.mid], limb.end)
            let l1 = mix(simd_length(A[limb.mid] - ra), simd_length(B[limb.mid] - rb))
            let l2 = mix(simd_length(A[limb.end] - A[limb.mid]), simd_length(B[limb.end] - B[limb.mid]))
            let moved = simd_length(A[limb.end] - B[limb.end])
            let tipsDown = limb.tip >= 0 && A[limb.tip].y > floorLevel && B[limb.tip].y > floorLevel
            let grounded = (A[limb.end].y > floorLevel && B[limb.end].y > floorLevel) || tipsDown
            if moved < plantDistance || grounded {
                var target = simd_mix(A[limb.end], B[limb.end], SIMD3(repeating: u))
                if moved >= plantDistance {
                    target.y -= stepLift * sin(Float.pi * u)
                }
                // Bend the way the key poses bend, so a straightening knee never flips.
                let pa = A[limb.mid] - (ra + A[limb.end]) * 0.5
                let pb = B[limb.mid] - (rb + B[limb.end]) * 0.5
                let pole = simd_mix(pa, pb, SIMD3(repeating: u)) + (j[limb.mid] - (r + j[limb.end]) * 0.5) * 0.25
                (j[limb.mid], j[limb.end]) = solve(root: r, target: target, l1, l2, pole: pole)
            }
            if limb.tip >= 0 {
                let ta = A[limb.tip] - A[limb.end], tb = B[limb.tip] - B[limb.end]
                if simd_length(A[limb.tip] - B[limb.tip]) < plantDistance && moved < plantDistance {
                    j[limb.tip] = simd_mix(A[limb.tip], B[limb.tip], SIMD3(repeating: u))
                } else {
                    j[limb.tip] = j[limb.end] + slerp(normal(ta), normal(tb), u) * mix(simd_length(ta), simd_length(tb))
                }
                // A toe never sinks below the floor.
                let cap = tipsDown ? max(A[limb.tip].y, B[limb.tip].y) : (ground ? toeFloor : .infinity)
                if j[limb.tip].y > cap { j[limb.tip].y = cap }
            }
            now = Skeleton(joints: j)
        }
        return Skeleton(joints: j)
    }

    /// Two-bone inverse kinematics: the middle joint bends toward `pole`.
    static func solve(root: SIMD3<Float>, target: SIMD3<Float>, _ l1: Float, _ l2: Float,
                      pole: SIMD3<Float>) -> (SIMD3<Float>, SIMD3<Float>) {
        let d = target - root
        var dist = simd_length(d)
        let u = dist > 1e-6 ? d / dist : SIMD3<Float>(0, 1, 0)
        dist = max(min(dist, (l1 + l2) * 0.9999), abs(l1 - l2) + 1e-3)
        let a = (l1 * l1 - l2 * l2 + dist * dist) / (2 * dist)
        let h = sqrt(max(l1 * l1 - a * a, 0))
        var p = pole - u * simd_dot(pole, u)
        if simd_length(p) < 1e-6 { p = simd_cross(u, SIMD3(0, 0, 1)) }
        p = normal(p)
        return (root + u * a + p * h, root + u * dist)
    }

    static func normal(_ v: SIMD3<Float>) -> SIMD3<Float> {
        let l = simd_length(v)
        return l > 1e-9 ? v / l : SIMD3(0, 0, 0)
    }

    /// Spherical interpolation between two unit vectors.
    static func slerp(_ a: SIMD3<Float>, _ b0: SIMD3<Float>, _ t: Float) -> SIMD3<Float> {
        var b = b0
        var d = max(-1, min(1, simd_dot(a, b)))
        if d > 0.9995 { return normal(a + (b - a) * t) }
        if d < -0.9995 {
            let axis = abs(a.z) < 0.9 ? normal(simd_cross(a, SIMD3(0, 0, 1))) : normal(simd_cross(a, SIMD3(1, 0, 0)))
            let angle = Float.pi * 0.999
            b = normal(a * cos(angle) + simd_cross(axis, a) * sin(angle))
            d = simd_dot(a, b)
        }
        let theta = acos(d)
        let s = sin(theta)
        return a * (sin((1 - t) * theta) / s) + b * (sin(t * theta) / s)
    }
}
