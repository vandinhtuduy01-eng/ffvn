import Foundation
import CoreGraphics
import QuartzCore
import simd

final class SimulationEngine: ObservableObject {
    @Published private(set) var stats = AimStats()
    @Published private(set) var visibleCount: Int = 0
    @Published private(set) var currentFPS: Int = 60

    var aimConfig = AimConfig()
    var espConfig = ESPConfig()

    private(set) var camera = Camera3D()
    private(set) var obstacles: [Obstacle3D] = []
    private(set) var enemies: [SimulatedEnemy] = []
    private(set) var projectedEnemies: [ProjectedEnemy] = []
    private(set) var lockedEnemyID: UUID?

    private let botNames = ["VN_Kira", "FF_Long", "Sniper_99", "Booyah_VN", "Ghost_X", "TuanPro", "Minh_GG", "Raptor_VN", "Khai_07"]
    private var lastUpdateTime: TimeInterval = 0
    private var fpsAccumulator: Double = 0
    private var fpsFrames: Int = 0

    init() {
        setupArena()
    }

    func apply(aim: AimConfig, esp: ESPConfig) {
        let needRespawn = (aim.difficulty != aimConfig.difficulty) || enemies.isEmpty
        self.aimConfig = aim
        self.espConfig = esp
        self.camera.fovYDegrees = Float(aim.fovDegrees)
        if needRespawn {
            spawnEnemies(count: aim.difficulty.enemyCount)
        }
    }

    func resetSession() {
        stats = AimStats()
        camera.yaw = 0
        camera.pitch = 0
        spawnEnemies(count: aimConfig.difficulty.enemyCount)
    }

    func setupArena() {
        obstacles = [
            Obstacle3D(minBounds: SIMD3(-7.0, 0, -2.0), maxBounds: SIMD3(-3.5, 2.6, 0.5)),
            Obstacle3D(minBounds: SIMD3(3.0, 0, -5.0), maxBounds: SIMD3(6.8, 2.8, -2.5)),
            Obstacle3D(minBounds: SIMD3(-1.5, 0, -10.0), maxBounds: SIMD3(1.5, 2.2, -8.2))
        ]
        spawnEnemies(count: aimConfig.difficulty.enemyCount)
    }

    private func spawnEnemies(count: Int) {
        let now = CACurrentMediaTime()
        enemies = (0..<count).map { idx in
            let moving = (idx % 3 != 0)
            let x = Float.random(in: -11...11)
            let z = Float.random(in: -18...2)
            let origin = SIMD3<Float>(x, 0, z)
            return SimulatedEnemy(
                name: botNames[idx % botNames.count],
                position: origin,
                velocity: .zero,
                health: Float.random(in: 55...100),
                isMoving: moving,
                patrolOrigin: origin,
                patrolRadius: Float.random(in: 2.2...4.8),
                phase: Float.random(in: 0...(2 * .pi)),
                spawnTimestamp: now
            )
        }
    }

    func rotateCamera(deltaX: CGFloat, deltaY: CGFloat) {
        let sens = Float(aimConfig.sensitivity) * 0.0045
        camera.yaw -= Float(deltaX) * sens
        camera.pitch += Float(deltaY) * sens
        camera.pitch = max(-0.75, min(0.75, camera.pitch))
    }

    func step(currentTime: TimeInterval, viewport: CGSize) {
        guard viewport.width > 1, viewport.height > 1 else { return }
        let dt = lastUpdateTime == 0 ? 1.0 / 60.0 : min(0.05, max(0.001, currentTime - lastUpdateTime))
        lastUpdateTime = currentTime

        fpsAccumulator += dt
        fpsFrames += 1
        if fpsAccumulator >= 0.5 {
            let measured = Int(round(Double(fpsFrames) / fpsAccumulator))
            DispatchQueue.main.async { self.currentFPS = measured }
            fpsAccumulator = 0
            fpsFrames = 0
        }

        let speedFactor = Float(aimConfig.trackingSpeed) * aimConfig.difficulty.speedMultiplier
        let sizeScale = Float(aimConfig.targetSize)

        for i in enemies.indices {
            if enemies[i].isMoving && aimConfig.trackingModeEnabled {
                let prev = enemies[i].position
                enemies[i].phase += Float(dt) * 1.4 * speedFactor
                let offsetX = sin(enemies[i].phase) * enemies[i].patrolRadius
                let offsetZ = cos(enemies[i].phase * 0.6) * (enemies[i].patrolRadius * 0.35)
                enemies[i].position = enemies[i].patrolOrigin + SIMD3<Float>(offsetX, 0, offsetZ)
                enemies[i].velocity = (enemies[i].position - prev) / Float(dt)
            } else {
                enemies[i].velocity = .zero
            }
        }

        let screenCenter = CGPoint(x: viewport.width * 0.5, y: viewport.height * 0.5)
        var results: [ProjectedEnemy] = []

        for enemy in enemies {
            let headPos = enemy.position + SIMD3<Float>(0, enemy.height * sizeScale * 0.88, 0)
            let chestPos = enemy.position + SIMD3<Float>(0, enemy.height * sizeScale * 0.55, 0)

            if espConfig.enableVisibilityFilter {
                let headVis = Raycast3D.isVisible(from: camera.position, to: headPos, obstacles: obstacles)
                let chestVis = Raycast3D.isVisible(from: camera.position, to: chestPos, obstacles: obstacles)
                if !headVis && !chestVis { continue }
            }

            guard let headPt = camera.worldToScreen(headPos, viewport: viewport, requireInFrustum: true),
                  let feetPt = camera.worldToScreen(enemy.position, viewport: viewport, requireInFrustum: false) else {
                continue
            }

            let boxHeight = max(24, abs(headPt.y - feetPt.y) * 1.15)
            let boxWidth = boxHeight * 0.48
            let box = CGRect(
                x: headPt.x - boxWidth * 0.5,
                y: min(feetPt.y, headPt.y) - boxHeight * 0.04,
                width: boxWidth,
                height: boxHeight
            )

            let dist = simd_distance(camera.position, enemy.position)
            let headRadius = max(5.0, min(28.0, CGFloat(130.0 / max(dist, 2.0)) * CGFloat(sizeScale)))

            let predictedWorld = headPos + enemy.velocity * 0.18
            let predictedPt = aimConfig.showPredictionLead
                ? camera.worldToScreen(predictedWorld, viewport: viewport, requireInFrustum: false)
                : nil

            var skel2D: [(CGPoint, CGPoint)] = []
            if espConfig.enableSkeleton {
                for (a, b) in SkeletonBuilder.worldSegments(for: enemy, scale: sizeScale) {
                    if let pA = camera.worldToScreen(a, viewport: viewport, requireInFrustum: false),
                       let pB = camera.worldToScreen(b, viewport: viewport, requireInFrustum: false) {
                        skel2D.append((pA, pB))
                    }
                }
            }

            results.append(ProjectedEnemy(
                id: enemy.id,
                name: enemy.name,
                healthRatio: max(0, min(1, enemy.health / enemy.maxHealth)),
                distanceMeters: dist,
                boundingBox: box,
                headPoint: headPt,
                headRadiusPt: headRadius,
                predictedHeadPoint: predictedPt,
                skeletonSegments: skel2D,
                isLockedTarget: false
            ))
        }

        let fovRadius = CGFloat(aimConfig.fovCircleRadius)
        let inFOV = results.filter { item in
            let anchor = (aimConfig.targetPriority == .headPriority)
                ? item.headPoint
                : CGPoint(x: item.boundingBox.midX, y: item.boundingBox.midY)
            return hypot(anchor.x - screenCenter.x, anchor.y - screenCenter.y) <= fovRadius
        }

        let selected: ProjectedEnemy? = {
            switch aimConfig.targetPriority {
            case .nearest:
                return inFOV.min(by: { $0.distanceMeters < $1.distanceMeters })
            case .headPriority:
                return inFOV.min(by: {
                    hypot($0.headPoint.x - screenCenter.x, $0.headPoint.y - screenCenter.y) <
                    hypot($1.headPoint.x - screenCenter.x, $1.headPoint.y - screenCenter.y)
                })
            case .lowestHealth:
                return inFOV.min(by: { $0.healthRatio < $1.healthRatio })
            }
        }()

        lockedEnemyID = selected?.id
        projectedEnemies = results.map { item in
            ProjectedEnemy(
                id: item.id,
                name: item.name,
                healthRatio: item.healthRatio,
                distanceMeters: item.distanceMeters,
                boundingBox: item.boundingBox,
                headPoint: item.headPoint,
                headRadiusPt: item.headRadiusPt,
                predictedHeadPoint: item.predictedHeadPoint,
                skeletonSegments: item.skeletonSegments,
                isLockedTarget: item.id == lockedEnemyID
            )
        }

        if let target = selected {
            let distToHead = hypot(target.headPoint.x - screenCenter.x, target.headPoint.y - screenCenter.y)
            let onTarget = distToHead <= max(target.headRadiusPt * 1.4, 18)
            stats.trackingFramesTotal += 1
            if onTarget { stats.trackingFramesOnTarget += 1 }
        }

        if visibleCount != projectedEnemies.count {
            let count = projectedEnemies.count
            DispatchQueue.main.async { self.visibleCount = count }
        }
    }

    func fireShot(viewport: CGSize) -> (hit: Bool, headshot: Bool) {
        let center = CGPoint(x: viewport.width * 0.5, y: viewport.height * 0.5)
        stats.shotsFired += 1

        let sorted = projectedEnemies.sorted(by: { $0.distanceMeters < $1.distanceMeters })
        for target in sorted {
            let headDist = hypot(target.headPoint.x - center.x, target.headPoint.y - center.y)
            let isHeadshot = headDist <= target.headRadiusPt * 1.25
            let isBodyHit = target.boundingBox.contains(center)

            if isHeadshot || isBodyHit {
                stats.shotsHit += 1
                if isHeadshot { stats.headshots += 1 }
                applyDamage(to: target.id, amount: isHeadshot ? 100 : 35)
                return (true, isHeadshot)
            }
        }
        return (false, false)
    }

    private func applyDamage(to id: UUID, amount: Float) {
        guard let idx = enemies.firstIndex(where: { $0.id == id }) else { return }
        let now = CACurrentMediaTime()
        let reactionMs = min(2500.0, max(80.0, (now - enemies[idx].spawnTimestamp) * 1000.0))
        stats.reactionTimesMs.append(reactionMs)
        if stats.reactionTimesMs.count > 40 { stats.reactionTimesMs.removeFirst() }

        enemies[idx].health -= amount
        if enemies[idx].health <= 0 {
            let x = Float.random(in: -11...11)
            let z = Float.random(in: -18...2)
            enemies[idx].patrolOrigin = SIMD3<Float>(x, 0, z)
            enemies[idx].position = enemies[idx].patrolOrigin
            enemies[idx].health = 100
            enemies[idx].spawnTimestamp = now
        }
    }
}
