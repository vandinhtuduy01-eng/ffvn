import SwiftUI
import SpriteKit
import simd

enum ArenaMode {
    case aimTrainer
    case espSimulator
}

final class ArenaSpriteKitScene: SKScene {
    weak var engine: SimulationEngine?
    var mode: ArenaMode = .aimTrainer

    private let worldLayer = SKNode()
    private let espLayer = SKNode()
    private let hudLayer = SKNode()

    override func didMove(to view: SKView) {
        backgroundColor = UIColor(red: 0.05, green: 0.05, blue: 0.07, alpha: 1.0)
        scaleMode = .resizeFill
        if worldLayer.parent == nil {
            addChild(worldLayer)
            addChild(espLayer)
            addChild(hudLayer)
        }
    }

    override func update(_ currentTime: TimeInterval) {
        guard let engine else { return }
        engine.step(currentTime: currentTime, viewport: size)

        worldLayer.removeAllChildren()
        espLayer.removeAllChildren()
        hudLayer.removeAllChildren()

        drawFloorGrid(engine: engine)
        drawObstacles(engine: engine)
        drawEnemiesAndESP(engine: engine)
        drawCrosshairAndFOV(engine: engine)
    }

    func triggerHitFeedback(headshot: Bool) {
        let ring = SKShapeNode(circleOfRadius: headshot ? 18 : 11)
        ring.position = CGPoint(x: size.width * 0.5, y: size.height * 0.5)
        ring.strokeColor = headshot ? .systemYellow : .systemRed
        ring.lineWidth = 2.5
        addChild(ring)
        ring.run(.sequence([
            .group([.scale(to: 1.8, duration: 0.14), .fadeOut(withDuration: 0.14)]),
            .removeFromParent()
        ]))
    }

    private func drawFloorGrid(engine: SimulationEngine) {
        let path = CGMutablePath()
        for x in stride(from: -14, through: 14, by: 2) {
            if let a = engine.camera.worldToScreen(SIMD3(Float(x), 0, -22), viewport: size, requireInFrustum: false),
               let b = engine.camera.worldToScreen(SIMD3(Float(x), 0, 8), viewport: size, requireInFrustum: false) {
                path.move(to: a)
                path.addLine(to: b)
            }
        }
        for z in stride(from: -22, through: 8, by: 2) {
            if let a = engine.camera.worldToScreen(SIMD3(-14, 0, Float(z)), viewport: size, requireInFrustum: false),
               let b = engine.camera.worldToScreen(SIMD3(14, 0, Float(z)), viewport: size, requireInFrustum: false) {
                path.move(to: a)
                path.addLine(to: b)
            }
        }
        let grid = SKShapeNode(path: path)
        grid.strokeColor = UIColor(white: 1.0, alpha: 0.08)
        grid.lineWidth = 1.0
        worldLayer.addChild(grid)
    }

    private func drawObstacles(engine: SimulationEngine) {
        for obs in engine.obstacles {
            let minB = obs.minBounds
            let maxB = obs.maxBounds
            let corners: [SIMD3<Float>] = [
                SIMD3(minB.x, minB.y, maxB.z), SIMD3(maxB.x, minB.y, maxB.z),
                SIMD3(maxB.x, maxB.y, maxB.z), SIMD3(minB.x, maxB.y, maxB.z)
            ]
            let pts = corners.compactMap { engine.camera.worldToScreen($0, viewport: size, requireInFrustum: false) }
            guard pts.count == 4 else { continue }
            let path = CGMutablePath()
            path.move(to: pts[0])
            pts.dropFirst().forEach { path.addLine(to: $0) }
            path.closeSubpath()

            let wall = SKShapeNode(path: path)
            wall.fillColor = UIColor(red: 0.14, green: 0.15, blue: 0.19, alpha: 0.92)
            wall.strokeColor = UIColor(red: 0.35, green: 0.12, blue: 0.14, alpha: 0.8)
            wall.lineWidth = 1.5
            worldLayer.addChild(wall)
        }
    }

    private func drawEnemiesAndESP(engine: SimulationEngine) {
        let esp = engine.espConfig
        let showESP = (mode == .espSimulator)

        for target in engine.projectedEnemies {
            let bodyNode = SKShapeNode(rect: target.boundingBox.insetBy(dx: target.boundingBox.width * 0.22, dy: target.boundingBox.height * 0.12), cornerRadius: 4)
            bodyNode.fillColor = UIColor(white: 0.28, alpha: 0.65)
            bodyNode.strokeColor = .clear
            worldLayer.addChild(bodyNode)

            let headSilhouette = SKShapeNode(circleOfRadius: target.headRadiusPt)
            headSilhouette.position = target.headPoint
            headSilhouette.fillColor = target.isLockedTarget ? UIColor(red: 0.95, green: 0.2, blue: 0.2, alpha: 0.85) : UIColor(white: 0.45, alpha: 0.8)
            headSilhouette.strokeColor = .clear
            worldLayer.addChild(headSilhouette)

            if mode == .aimTrainer, let lead = target.predictedHeadPoint, target.isLockedTarget {
                let leadDot = SKShapeNode(circleOfRadius: 4.5)
                leadDot.position = lead
                leadDot.fillColor = .cyan
                leadDot.strokeColor = .white
                leadDot.lineWidth = 1.0
                espLayer.addChild(leadDot)
            }

            guard showESP || engine.aimConfig.headTrainingEnabled else { continue }

            if showESP && esp.enableSkeleton && !target.skeletonSegments.isEmpty {
                let path = CGMutablePath()
                for (a, b) in target.skeletonSegments {
                    path.move(to: a)
                    path.addLine(to: b)
                }
                let skel = SKShapeNode(path: path)
                skel.strokeColor = esp.skeletonColor.uiColor
                skel.lineWidth = 1.5
                espLayer.addChild(skel)
            }

            if showESP && esp.enableBox {
                let boxNode = SKShapeNode(rect: target.boundingBox)
                boxNode.strokeColor = target.isLockedTarget ? .systemYellow : esp.boxColor.uiColor
                boxNode.lineWidth = CGFloat(esp.boxThickness)
                espLayer.addChild(boxNode)
            }

            if (showESP && esp.enableHead) || (mode == .aimTrainer && engine.aimConfig.headTrainingEnabled) {
                let marker = SKShapeNode(circleOfRadius: CGFloat(esp.headMarkerSize))
                marker.position = target.headPoint
                marker.strokeColor = esp.headColor.uiColor
                marker.lineWidth = 1.8
                espLayer.addChild(marker)
            }

            if showESP && esp.enableHealth {
                let barWidth: CGFloat = 4.0
                let bgRect = CGRect(x: target.boundingBox.minX - 7, y: target.boundingBox.minY, width: barWidth, height: target.boundingBox.height)
                let bg = SKShapeNode(rect: bgRect)
                bg.fillColor = UIColor(white: 0.0, alpha: 0.7)
                bg.strokeColor = .clear
                espLayer.addChild(bg)

                let fillH = target.boundingBox.height * CGFloat(target.healthRatio)
                let fillRect = CGRect(x: bgRect.minX, y: bgRect.minY, width: barWidth, height: fillH)
                let fill = SKShapeNode(rect: fillRect)
                fill.fillColor = target.healthRatio > 0.4 ? esp.healthHighColor.uiColor : esp.healthLowColor.uiColor
                fill.strokeColor = .clear
                espLayer.addChild(fill)
            }

            if showESP && esp.enableName {
                let label = SKLabelNode(text: target.name)
                label.fontName = "Menlo-Bold"
                label.fontSize = 11
                label.fontColor = .white
                let yPos = (esp.namePosition == .top) ? target.boundingBox.maxY + 6 : target.boundingBox.minY - 14
                label.position = CGPoint(x: target.boundingBox.midX, y: yPos)
                espLayer.addChild(label)
            }

            if showESP && esp.enableDistance {
                let distLabel = SKLabelNode(text: String(format: "%.1fm", target.distanceMeters))
                distLabel.fontName = "Menlo"
                distLabel.fontSize = CGFloat(esp.distanceTextSize)
                distLabel.fontColor = UIColor(white: 0.85, alpha: 1.0)
                let yOffset: CGFloat = (esp.namePosition == .bottom && esp.enableName) ? -27 : -14
                distLabel.position = CGPoint(x: target.boundingBox.midX, y: target.boundingBox.minY + yOffset)
                espLayer.addChild(distLabel)
            }
        }
    }

    private func drawCrosshairAndFOV(engine: SimulationEngine) {
        let center = CGPoint(x: size.width * 0.5, y: size.height * 0.5)

        if engine.aimConfig.showFOVCircle {
            let fov = SKShapeNode(circleOfRadius: CGFloat(engine.aimConfig.fovCircleRadius))
            fov.position = center
            fov.strokeColor = UIColor(red: 1.0, green: 0.16, blue: 0.22, alpha: 0.55)
            fov.lineWidth = 1.4
            hudLayer.addChild(fov)
        }

        let crossPath = CGMutablePath()
        let gap: CGFloat = 5
        let len: CGFloat = 12
        crossPath.move(to: CGPoint(x: center.x - len, y: center.y))
        crossPath.addLine(to: CGPoint(x: center.x - gap, y: center.y))
        crossPath.move(to: CGPoint(x: center.x + gap, y: center.y))
        crossPath.addLine(to: CGPoint(x: center.x + len, y: center.y))
        crossPath.move(to: CGPoint(x: center.x, y: center.y - len))
        crossPath.addLine(to: CGPoint(x: center.x, y: center.y - gap))
        crossPath.move(to: CGPoint(x: center.x, y: center.y + gap))
        crossPath.addLine(to: CGPoint(x: center.x, y: center.y + len))

        let crosshair = SKShapeNode(path: crossPath)
        crosshair.strokeColor = .white
        crosshair.lineWidth = 1.8
        hudLayer.addChild(crosshair)
    }
}

struct ArenaViewportView: UIViewRepresentable {
    @ObservedObject var engine: SimulationEngine
    var mode: ArenaMode
    var preferredFPS: Int

    func makeCoordinator() -> Coordinator {
        Coordinator(engine: engine)
    }

    func makeUIView(context: Context) -> SKView {
        let view = SKView()
        view.preferredFramesPerSecond = preferredFPS
        view.ignoresSiblingOrder = true
        view.allowsTransparency = false

        let scene = ArenaSpriteKitScene(size: CGSize(width: 800, height: 600))
        scene.engine = engine
        scene.mode = mode
        context.coordinator.scene = scene
        view.presentScene(scene)

        let pan = UIPanGestureRecognizer(target: context.coordinator, action: #selector(Coordinator.handlePan(_:)))
        let tap = UITapGestureRecognizer(target: context.coordinator, action: #selector(Coordinator.handleTap(_:)))
        view.addGestureRecognizer(pan)
        view.addGestureRecognizer(tap)
        return view
    }

    func updateUIView(_ uiView: SKView, context: Context) {
        uiView.preferredFramesPerSecond = preferredFPS
        context.coordinator.scene?.mode = mode
    }

    final class Coordinator: NSObject {
        let engine: SimulationEngine
        weak var scene: ArenaSpriteKitScene?

        init(engine: SimulationEngine) {
            self.engine = engine
        }

        @objc func handlePan(_ gesture: UIPanGestureRecognizer) {
            guard let view = gesture.view else { return }
            let translation = gesture.translation(in: view)
            engine.rotateCamera(deltaX: translation.x, deltaY: -translation.y)
            gesture.setTranslation(.zero, in: view)
        }

        @objc func handleTap(_ gesture: UITapGestureRecognizer) {
            guard let scene else { return }
            let result = engine.fireShot(viewport: scene.size)
            if result.hit {
                scene.triggerHitFeedback(headshot: result.headshot)
            }
        }
    }
}
