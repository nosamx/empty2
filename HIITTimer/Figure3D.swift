import Metal
import SceneKit
import SwiftUI
import UIKit
import simd

/// Colours for the 3D athlete.
struct FigureStyle: Equatable {
    var skin: Int
    var outfit: Int

    static let skinTones: [UIColor] = [
        UIColor(red: 0.96, green: 0.80, blue: 0.69, alpha: 1),
        UIColor(red: 0.87, green: 0.66, blue: 0.51, alpha: 1),
        UIColor(red: 0.67, green: 0.46, blue: 0.33, alpha: 1),
        UIColor(red: 0.42, green: 0.27, blue: 0.19, alpha: 1),
    ]

    static let outfits: [UIColor] = [
        UIColor(red: 0.13, green: 0.14, blue: 0.18, alpha: 1),
        UIColor(red: 0.98, green: 0.98, blue: 0.98, alpha: 1),
        UIColor(red: 0.10, green: 0.75, blue: 0.55, alpha: 1),
        UIColor(red: 0.98, green: 0.80, blue: 0.10, alpha: 1),
        UIColor(red: 0.45, green: 0.35, blue: 0.95, alpha: 1),
    ]

    var skinColor: UIColor { Self.skinTones[max(0, min(skin, Self.skinTones.count - 1))] }
    var outfitColor: UIColor { Self.outfits[max(0, min(outfit, Self.outfits.count - 1))] }
    var key: String { "\(skin)-\(outfit)" }
}

/// A jointed 3D athlete built from rounded limbs, posed from the 2D key poses.
/// The pose data is a side view on a 100x100 grid; the near and far limbs are
/// pushed apart in depth to make a full body.
final class FigureRig {
    private struct Bone {
        let a: Int
        let b: Int
        let node: SCNNode
        let capA: SCNNode
        let capB: SCNNode
    }

    let root = SCNNode()
    private var bones: [Bone] = []
    private let head: SCNNode
    private let hair: SCNNode
    private let scenery = SCNNode()
    private let platform: SCNNode
    private var frontal = false

    init(style: FigureStyle) {
        let skin = Self.material(style.skinColor, roughness: 0.55)
        let top = Self.material(style.outfitColor, roughness: 0.7)
        let shorts = Self.material(UIColor(red: 0.16, green: 0.17, blue: 0.22, alpha: 1), roughness: 0.75)
        let shoes = Self.material(UIColor(white: 0.97, alpha: 1), roughness: 0.4)
        let hairMaterial = Self.material(UIColor(red: 0.12, green: 0.09, blue: 0.07, alpha: 1), roughness: 0.8)

        head = SCNNode(geometry: Self.sphere(0.25, skin))
        hair = SCNNode(geometry: Self.sphere(0.235, hairMaterial))
        let disc = SCNCylinder(radius: 1.9, height: 0.03)
        disc.radialSegmentCount = 64
        let discMaterial = SCNMaterial()
        discMaterial.lightingModel = .constant
        discMaterial.diffuse.contents = UIColor.white
        discMaterial.transparency = 0.14
        disc.materials = [discMaterial]
        platform = SCNNode(geometry: disc)
        platform.position = SCNVector3(0, -0.02, 0)
        platform.castsShadow = false

        root.addChildNode(head)
        root.addChildNode(hair)

        // Joint ids: 0 head, 1 neck, 2 hip, 3/4 shoulders, 5/6 hips, 7/8 near elbow & hand,
        // 9/10 far elbow & hand, 11/12/13 near knee, ankle, toe, 14/15/16 far knee, ankle, toe.
        let specs: [(Int, Int, CGFloat, CGFloat, SCNMaterial)] = [
            (2, 1, 0.17, 0.21, top),       // torso
            (1, 0, 0.08, 0.08, skin),      // neck
            (4, 3, 0.11, 0.11, top),       // shoulders
            (6, 5, 0.15, 0.15, shorts),    // pelvis
            (3, 7, 0.085, 0.07, skin),     // near upper arm
            (7, 8, 0.07, 0.055, skin),     // near forearm
            (4, 9, 0.085, 0.07, skin),     // far upper arm
            (9, 10, 0.07, 0.055, skin),    // far forearm
            (5, 11, 0.125, 0.095, shorts), // near thigh
            (11, 12, 0.09, 0.065, skin),   // near shin
            (12, 13, 0.075, 0.06, shoes),  // near foot
            (6, 14, 0.125, 0.095, shorts), // far thigh
            (14, 15, 0.09, 0.065, skin),   // far shin
            (15, 16, 0.075, 0.06, shoes),  // far foot
        ]
        for (a, b, ra, rb, material) in specs {
            let cone = SCNCone(topRadius: rb, bottomRadius: ra, height: 1)
            cone.radialSegmentCount = 24
            cone.materials = [material]
            let node = SCNNode(geometry: cone)
            let capA = SCNNode(geometry: Self.sphere(ra, material))
            let capB = SCNNode(geometry: Self.sphere(rb, material))
            [node, capA, capB].forEach(root.addChildNode)
            bones.append(Bone(a: a, b: b, node: node, capA: capA, capB: capB))
        }

        root.addChildNode(scenery)
        root.addChildNode(platform)
    }

    func setScenery(for animation: FigureAnimation) {
        scenery.childNodes.forEach { $0.removeFromParentNode() }
        platform.isHidden = !animation.showsGround
        // Figures facing the camera spread shoulders and hips sideways instead of in depth.
        frontal = animation.frontal
        let material = Self.material(UIColor(white: 0.92, alpha: 1), roughness: 0.3)
        for prop in animation.props where prop.count == 4 {
            // Props drawn below the floor are 2D-only hints, like hand-position marks.
            if prop[1] > 91 || prop[3] > 91 { continue }
            let a = Self.point(prop[0], prop[1], 0)
            let b = Self.point(prop[2], prop[3], 0)
            let d = b - a
            let length = simd_length(d)
            guard length > 0.01 else { continue }
            if abs(d.x) < 0.05 && length > 2 {
                let wall = SCNBox(width: 0.12, height: CGFloat(length), length: 3.2, chamferRadius: 0.03)
                let wallMaterial = Self.material(UIColor.white, roughness: 0.9)
                wallMaterial.transparency = 0.35
                wall.materials = [wallMaterial]
                let node = SCNNode(geometry: wall)
                node.simdPosition = (a + b) / 2 - simd_float3(0.06, 0, 0)
                scenery.addChildNode(node)
            } else {
                let bar = SCNCylinder(radius: 0.045, height: 1)
                bar.materials = [material]
                let node = SCNNode(geometry: bar)
                Self.place(node, from: a, to: b)
                scenery.addChildNode(node)
            }
        }
    }

    func apply(_ values: [CGFloat]) {
        guard values.count >= 26 else { return }
        let joints = Self.joints(from: values, frontal: frontal)
        for bone in bones {
            let a = joints[bone.a]
            let b = joints[bone.b]
            Self.place(bone.node, from: a, to: b)
            bone.capA.simdPosition = a
            bone.capB.simdPosition = b
        }
        let headPosition = joints[0]
        head.simdPosition = headPosition
        let up = simd_normalize(headPosition - joints[1])
        hair.simdPosition = headPosition + up * 0.06
    }

    // MARK: Helpers

    static func point(_ x: CGFloat, _ y: CGFloat, _ z: Float) -> simd_float3 {
        simd_float3((Float(x) - 50) / 25, (91 - Float(y)) / 25, z)
    }

    /// The 17 rig points. Side-on figures spread their left and right limbs in depth;
    /// figures that face the camera place shoulders and hips sideways across the body.
    private static func joints(from v: [CGFloat], frontal: Bool) -> [simd_float3] {
        let pose = Skeleton(v).joints
        func rig(_ g: SIMD3<Float>, _ dz: Float = 0) -> simd_float3 {
            simd_float3((g.x - 50) / 25, (91 - g.y) / 25, g.z / 25 + dz)
        }
        let shoulder: Float = 0.21
        let hip: Float = 0.13
        if frontal {
            let side = Skeleton(joints: pose).side
            let sw = side * Skeleton.shoulderHalfWidth, hw = side * Skeleton.hipHalfWidth
            return [
                rig(pose[0]), rig(pose[1]), rig(pose[2]),
                rig(pose[1] + sw), rig(pose[1] - sw),
                rig(pose[2] + hw), rig(pose[2] - hw),
                rig(pose[5]), rig(pose[6]), rig(pose[3]), rig(pose[4]),
                rig(pose[10]), rig(pose[11]), rig(pose[12]),
                rig(pose[7]), rig(pose[8]), rig(pose[9]),
            ]
        }
        return [
            rig(pose[0]), rig(pose[1]), rig(pose[2]),
            rig(pose[1], shoulder), rig(pose[1], -shoulder),
            rig(pose[2], hip), rig(pose[2], -hip),
            rig(pose[5], shoulder), rig(pose[6], shoulder),
            rig(pose[3], -shoulder), rig(pose[4], -shoulder),
            rig(pose[10], hip), rig(pose[11], hip), rig(pose[12], hip),
            rig(pose[7], -hip), rig(pose[8], -hip), rig(pose[9], -hip),
        ]
    }

    /// Stretches a unit-height, Y-aligned node so it runs from `a` to `b`.
    private static func place(_ node: SCNNode, from a: simd_float3, to b: simd_float3) {
        let d = b - a
        let length = simd_length(d)
        node.simdPosition = (a + b) / 2
        if length > 0.0001 {
            node.simdOrientation = simd_quatf(from: simd_float3(0, 1, 0), to: d / length)
        }
        node.simdScale = simd_float3(1, max(length, 0.001), 1)
    }

    private static func sphere(_ radius: CGFloat, _ material: SCNMaterial) -> SCNSphere {
        let sphere = SCNSphere(radius: radius)
        sphere.segmentCount = 32
        sphere.materials = [material]
        return sphere
    }

    private static func material(_ color: UIColor, roughness: CGFloat) -> SCNMaterial {
        let material = SCNMaterial()
        material.lightingModel = .physicallyBased
        material.diffuse.contents = color
        material.roughness.contents = roughness
        material.metalness.contents = 0.0
        return material
    }
}

/// A lit scene holding one athlete, with soft shadows and a transparent background.
final class FigureStage {
    let scene = SCNScene()
    let rig: FigureRig
    let camera = SCNNode()

    init(animation: FigureAnimation, style: FigureStyle) {
        rig = FigureRig(style: style)
        scene.background.contents = UIColor.clear
        scene.rootNode.addChildNode(rig.root)
        rig.setScenery(for: animation)
        rig.apply(animation.keyPose)

        let ambient = SCNLight()
        ambient.type = .ambient
        ambient.intensity = 450
        let ambientNode = SCNNode()
        ambientNode.light = ambient
        scene.rootNode.addChildNode(ambientNode)

        let key = SCNLight()
        key.type = .directional
        key.intensity = 1200
        key.castsShadow = true
        key.shadowMode = .deferred
        key.shadowColor = UIColor(white: 0, alpha: 0.4)
        key.shadowRadius = 6
        key.shadowSampleCount = 16
        key.shadowMapSize = CGSize(width: 1024, height: 1024)
        key.automaticallyAdjustsShadowProjection = true
        let keyNode = SCNNode()
        keyNode.light = key
        keyNode.simdEulerAngles = simd_float3(-1.05, 0.55, 0)
        scene.rootNode.addChildNode(keyNode)

        let rim = SCNLight()
        rim.type = .directional
        rim.intensity = 650
        rim.color = UIColor(red: 1, green: 0.85, blue: 0.75, alpha: 1)
        let rimNode = SCNNode()
        rimNode.light = rim
        rimNode.simdEulerAngles = simd_float3(-0.35, 2.7, 0)
        scene.rootNode.addChildNode(rimNode)

        let floor = SCNPlane(width: 10, height: 10)
        let shadowCatcher = SCNMaterial()
        shadowCatcher.lightingModel = .shadowOnly
        floor.materials = [shadowCatcher]
        let floorNode = SCNNode(geometry: floor)
        floorNode.simdEulerAngles = simd_float3(-.pi / 2, 0, 0)
        floorNode.simdPosition = simd_float3(0, 0.001, 0)
        scene.rootNode.addChildNode(floorNode)

        let lens = SCNCamera()
        lens.fieldOfView = 30
        lens.zNear = 0.1
        lens.zFar = 60
        camera.camera = lens
        scene.rootNode.addChildNode(camera)
        Self.placeCamera(camera, azimuth: 0.5)
    }

    static func placeCamera(_ node: SCNNode, azimuth: Float) {
        let elevation: Float = 0.2
        let distance: Float = 8.4
        let target = simd_float3(0, 1.4, 0)
        node.simdPosition = target + distance * simd_float3(sin(azimuth) * cos(elevation),
                                                            sin(elevation),
                                                            cos(azimuth) * cos(elevation))
        node.simdLook(at: target)
    }
}

/// A live, animated 3D athlete. It never takes touches itself, so scrolling and
/// pull-to-dismiss keep working; callers rotate it by passing `yaw`.
struct Figure3DView: UIViewRepresentable {
    let animation: FigureAnimation
    var style: FigureStyle
    var paused = false
    /// Extra rotation around the athlete, in radians.
    var yaw: Float = 0
    /// Gently swings the camera back and forth.
    var autoOrbit = true

    func makeCoordinator() -> Coordinator { Coordinator() }

    func makeUIView(context: Context) -> SCNView {
        let view = SCNView(frame: .zero, options: nil)
        view.backgroundColor = .clear
        view.antialiasingMode = .multisampling4X
        view.preferredFramesPerSecond = 60
        view.rendersContinuously = true
        view.isUserInteractionEnabled = false
        context.coordinator.attach(to: view, animation: animation, style: style)
        view.delegate = context.coordinator
        view.isPlaying = true
        return view
    }

    func updateUIView(_ view: SCNView, context: Context) {
        context.coordinator.update(view: view, animation: animation, style: style,
                                   paused: paused, orbit: autoOrbit, yaw: yaw)
    }

    static func dismantleUIView(_ view: SCNView, coordinator: Coordinator) {
        view.isPlaying = false
        view.delegate = nil
    }

    final class Coordinator: NSObject, SCNSceneRendererDelegate {
        private let lock = NSLock()
        private var animation: FigureAnimation?
        private var style: FigureStyle?
        private var paused = false
        private var orbit = true
        private var yaw: Float = 0
        private var stage: FigureStage?
        private var clock: Double = 0
        private var lastTime: TimeInterval?

        func attach(to view: SCNView, animation: FigureAnimation, style: FigureStyle) {
            let stage = FigureStage(animation: animation, style: style)
            view.scene = stage.scene
            view.pointOfView = stage.camera
            lock.lock()
            self.stage = stage
            self.animation = animation
            self.style = style
            lock.unlock()
        }

        func update(view: SCNView, animation new: FigureAnimation, style newStyle: FigureStyle,
                    paused: Bool, orbit: Bool, yaw: Float) {
            if newStyle != style {
                attach(to: view, animation: new, style: newStyle)
            }
            lock.lock()
            self.paused = paused
            self.orbit = orbit
            self.yaw = yaw
            let changed = animation.map {
                $0.frames != new.frames || $0.props != new.props || $0.showsGround != new.showsGround
                    || $0.frontal != new.frontal || $0.depth != new.depth || $0.beats != new.beats
            } ?? true
            if changed { animation = new }
            let stage = self.stage
            lock.unlock()
            if changed { stage?.rig.setScenery(for: new) }
        }

        func renderer(_ renderer: SCNSceneRenderer, updateAtTime time: TimeInterval) {
            lock.lock()
            let animation = self.animation
            let paused = self.paused
            let orbit = self.orbit
            let yaw = self.yaw
            let stage = self.stage
            lock.unlock()
            let delta = lastTime.map { time - $0 } ?? 0
            lastTime = time
            if !paused { clock += min(max(delta, 0), 0.1) }
            guard let animation, let stage else { return }
            stage.rig.apply(animation.pose(at: clock))
            let sway: Float = orbit ? Float(sin(time * 0.35)) * 0.3 : 0
            FigureStage.placeCamera(stage.camera, azimuth: 0.5 + yaw + sway)
        }
    }
}

/// Still renders of each exercise's key pose, made once in the background and cached.
enum FigureThumbnails {
    private static let queue = DispatchQueue(label: "hiit.thumbnails", qos: .userInitiated)
    private static var cache: [String: UIImage] = [:]   // main thread only
    private static var renderer: SCNRenderer?           // thumbnail queue only

    static func cached(_ name: String, style: FigureStyle) -> UIImage? {
        cache[cacheKey(name, style)]
    }

    static func load(_ name: String, style: FigureStyle, completion: @escaping (UIImage?) -> Void) {
        let key = cacheKey(name, style)
        if let image = cache[key] {
            completion(image)
            return
        }
        queue.async {
            if renderer == nil {
                renderer = SCNRenderer(device: MTLCreateSystemDefaultDevice(), options: nil)
            }
            let animation = FigureLibrary.animation(for: name)
            let stage = FigureStage(animation: animation, style: style)
            renderer?.scene = stage.scene
            renderer?.pointOfView = stage.camera
            let image = renderer?.snapshot(atTime: 0, with: CGSize(width: 360, height: 360),
                                           antialiasingMode: .multisampling4X)
            DispatchQueue.main.async {
                if let image { cache[key] = image }
                completion(image)
            }
        }
    }

    private static func cacheKey(_ name: String, _ style: FigureStyle) -> String {
        "\(name.lowercased())|\(style.key)"
    }
}

/// A cached still of an exercise, shown while lists scroll (cheaper than live 3D).
struct FigureThumbnail: View {
    let name: String
    let style: FigureStyle
    @State private var image: UIImage?

    var body: some View {
        ZStack {
            if let image {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
                    .transition(.opacity)
            } else {
                ProgressView()
                    .tint(.white)
            }
        }
        .onAppear(perform: load)
        .onChange(of: style) { _ in load() }
        .onChange(of: name) { _ in load() }
    }

    private func load() {
        if let cached = FigureThumbnails.cached(name, style: style) {
            image = cached
            return
        }
        FigureThumbnails.load(name, style: style) { result in
            withAnimation(.easeOut(duration: 0.25)) { image = result }
        }
    }
}
