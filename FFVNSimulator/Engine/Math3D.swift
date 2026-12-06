import Foundation
import CoreGraphics
import simd

struct Camera3D {
    var position: SIMD3<Float> = SIMD3<Float>(0, 1.65, 14.0)
    var yaw: Float = 0
    var pitch: Float = 0
    var fovYDegrees: Float = 70
    var nearZ: Float = 0.2
    var farZ: Float = 120.0

    var forward: SIMD3<Float> {
        let cp = cos(pitch)
        return simd_normalize(SIMD3<Float>(-sin(yaw) * cp, sin(pitch), -cos(yaw) * cp))
    }

    var right: SIMD3<Float> {
        simd_normalize(simd_cross(forward, SIMD3<Float>(0, 1, 0)))
    }

    var up: SIMD3<Float> {
        simd_cross(right, forward)
    }

    func worldToScreen(_ worldPoint: SIMD3<Float>, viewport: CGSize, requireInFrustum: Bool = true) -> CGPoint? {
        guard viewport.width > 1, viewport.height > 1 else { return nil }
        let delta = worldPoint - position
        let zCam = simd_dot(delta, forward)
        guard zCam > nearZ, zCam < farZ else { return nil }

        let xCam = simd_dot(delta, right)
        let yCam = simd_dot(delta, up)

        let aspect = Float(viewport.width / viewport.height)
        let fovRad = fovYDegrees * (.pi / 180.0)
        let f = 1.0 / tan(fovRad * 0.5)

        let ndcX = (xCam * (f / aspect)) / zCam
        let ndcY = (yCam * f) / zCam

        if requireInFrustum {
            if abs(ndcX) > 1.05 || abs(ndcY) > 1.05 {
                return nil
            }
        }

        let sx = CGFloat((ndcX + 1.0) * 0.5) * viewport.width
        let sy = CGFloat((ndcY + 1.0) * 0.5) * viewport.height
        return CGPoint(x: sx, y: sy)
    }
}

enum Raycast3D {
    static func rayIntersectsAABB(
        origin: SIMD3<Float>,
        direction: SIMD3<Float>,
        maxDistance: Float,
        minB: SIMD3<Float>,
        maxB: SIMD3<Float>
    ) -> Bool {
        var tMin: Float = 0.001
        var tMax: Float = maxDistance

        for axis in 0..<3 {
            let d = direction[axis]
            if abs(d) < 1e-6 {
                if origin[axis] < minB[axis] || origin[axis] > maxB[axis] {
                    return false
                }
            } else {
                let invD = 1.0 / d
                var t1 = (minB[axis] - origin[axis]) * invD
                var t2 = (maxB[axis] - origin[axis]) * invD
                if t1 > t2 { swap(&t1, &t2) }
                tMin = max(tMin, t1)
                tMax = min(tMax, t2)
                if tMin > tMax { return false }
            }
        }
        return true
    }

    static func isVisible(from origin: SIMD3<Float>, to target: SIMD3<Float>, obstacles: [Obstacle3D]) -> Bool {
        let diff = target - origin
        let dist = simd_length(diff)
        guard dist > 0.05 else { return true }
        let dir = diff / dist
        for obs in obstacles {
            if rayIntersectsAABB(origin: origin, direction: dir, maxDistance: dist - 0.1, minB: obs.minBounds, maxB: obs.maxBounds) {
                return false
            }
        }
        return true
    }
}

enum SkeletonBuilder {
    static func worldSegments(for enemy: SimulatedEnemy, scale: Float) -> [(SIMD3<Float>, SIMD3<Float>)] {
        let base = enemy.position
        let h = enemy.height * scale
        let w = enemy.radius * scale

        let head = base + SIMD3<Float>(0, h * 0.88, 0)
        let neck = base + SIMD3<Float>(0, h * 0.76, 0)
        let pelvis = base + SIMD3<Float>(0, h * 0.45, 0)

        let lShoulder = neck + SIMD3<Float>(-w * 0.85, -h * 0.02, 0)
        let rShoulder = neck + SIMD3<Float>(w * 0.85, -h * 0.02, 0)
        let lHand = lShoulder + SIMD3<Float>(-w * 0.35, -h * 0.28, 0)
        let rHand = rShoulder + SIMD3<Float>(w * 0.35, -h * 0.28, 0)

        let lKnee = pelvis + SIMD3<Float>(-w * 0.45, -h * 0.23, 0)
        let rKnee = pelvis + SIMD3<Float>(w * 0.45, -h * 0.23, 0)
        let lFoot = base + SIMD3<Float>(-w * 0.48, 0, 0)
        let rFoot = base + SIMD3<Float>(w * 0.48, 0, 0)

        return [
            (head, neck),
            (neck, pelvis),
            (neck, lShoulder), (lShoulder, lHand),
            (neck, rShoulder), (rShoulder, rHand),
            (pelvis, lKnee), (lKnee, lFoot),
            (pelvis, rKnee), (rKnee, rFoot)
        ]
    }
}
