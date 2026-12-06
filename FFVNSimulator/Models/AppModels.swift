import SwiftUI
import simd

// MARK: - Codable Color Helper

struct CodableColor: Codable, Equatable {
    var red: Double
    var green: Double
    var blue: Double
    var alpha: Double

    init(red: Double, green: Double, blue: Double, alpha: Double = 1.0) {
        self.red = red
        self.green = green
        self.blue = blue
        self.alpha = alpha
    }

    init(_ color: Color) {
        let ui = UIColor(color)
        var r: CGFloat = 1, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 1
        ui.getRed(&r, green: &g, blue: &b, alpha: &a)
        self.red = Double(r)
        self.green = Double(g)
        self.blue = Double(b)
        self.alpha = Double(a)
    }

    var swiftUIColor: Color {
        Color(red: red, green: green, blue: blue, opacity: alpha)
    }

    var uiColor: UIColor {
        UIColor(red: red, green: green, blue: blue, alpha: alpha)
    }
}

// MARK: - Aim Configuration

enum TargetPriority: String, Codable, CaseIterable, Identifiable {
    case nearest = "Nearest"
    case headPriority = "Head Priority"
    case lowestHealth = "Lowest Health"

    var id: String { rawValue }
}

enum TrainingDifficulty: String, Codable, CaseIterable, Identifiable {
    case easy = "Easy"
    case medium = "Medium"
    case hard = "Hard"

    var id: String { rawValue }

    var speedMultiplier: Float {
        switch self {
        case .easy: return 0.7
        case .medium: return 1.0
        case .hard: return 1.55
        }
    }

    var enemyCount: Int {
        switch self {
        case .easy: return 4
        case .medium: return 6
        case .hard: return 9
        }
    }
}

struct AimConfig: Codable, Equatable {
    var headTrainingEnabled: Bool = true
    var trackingModeEnabled: Bool = true
    var showPredictionLead: Bool = true
    var showFOVCircle: Bool = true

    var sensitivity: Double = 1.0
    var trackingSpeed: Double = 1.0
    var targetSize: Double = 1.0
    var fovDegrees: Double = 70.0
    var fovCircleRadius: Double = 90.0
    var targetPriority: TargetPriority = .headPriority
    var difficulty: TrainingDifficulty = .medium
}

// MARK: - ESP Configuration

enum NamePosition: String, Codable, CaseIterable, Identifiable {
    case top = "Above Box"
    case bottom = "Below Box"

    var id: String { rawValue }
}

struct ESPConfig: Codable, Equatable {
    var enableBox: Bool = true
    var enableHead: Bool = true
    var enableHealth: Bool = true
    var enableDistance: Bool = true
    var enableSkeleton: Bool = true
    var enableName: Bool = true
    var enableVisibilityFilter: Bool = true

    var boxThickness: Double = 2.0
    var boxColor: CodableColor = CodableColor(red: 1.0, green: 0.16, blue: 0.22)

    var headMarkerSize: Double = 6.0
    var headColor: CodableColor = CodableColor(red: 1.0, green: 0.85, blue: 0.1)

    var healthHighColor: CodableColor = CodableColor(red: 0.15, green: 0.9, blue: 0.35)
    var healthLowColor: CodableColor = CodableColor(red: 1.0, green: 0.2, blue: 0.2)

    var distanceTextSize: Double = 11.0
    var skeletonColor: CodableColor = CodableColor(red: 0.95, green: 0.95, blue: 0.95)
    var namePosition: NamePosition = .top
}

struct ESPPreset: Codable, Identifiable, Equatable {
    var id: UUID = UUID()
    var name: String
    var config: ESPConfig
}

struct AppSettings: Codable, Equatable {
    var preferredFPS: Int = 60
    var showPerformanceHUD: Bool = true
    var compactControls: Bool = false
}

// MARK: - Aim Statistics

struct AimStats: Equatable {
    var shotsFired: Int = 0
    var shotsHit: Int = 0
    var headshots: Int = 0
    var reactionTimesMs: [Double] = []
    var trackingFramesOnTarget: Int = 0
    var trackingFramesTotal: Int = 0

    var accuracyPercent: Double {
        guard shotsFired > 0 else { return 0 }
        return (Double(shotsHit) / Double(shotsFired)) * 100.0
    }

    var headshotRatePercent: Double {
        guard shotsHit > 0 else { return 0 }
        return (Double(headshots) / Double(shotsHit)) * 100.0
    }

    var averageReactionMs: Double {
        guard !reactionTimesMs.isEmpty else { return 0 }
        return reactionTimesMs.reduce(0, +) / Double(reactionTimesMs.count)
    }

    var trackingPerformancePercent: Double {
        guard trackingFramesTotal > 0 else { return 0 }
        return (Double(trackingFramesOnTarget) / Double(trackingFramesTotal)) * 100.0
    }

    var headshotScore: Int {
        headshots * 150 + (shotsHit - headshots) * 50
    }
}

// MARK: - 3D Simulation Entities

struct Obstacle3D: Identifiable {
    let id: UUID = UUID()
    let minBounds: SIMD3<Float>
    let maxBounds: SIMD3<Float>
}

struct SimulatedEnemy: Identifiable {
    let id: UUID = UUID()
    var name: String
    var position: SIMD3<Float>
    var velocity: SIMD3<Float>
    var health: Float
    var maxHealth: Float = 100
    var isMoving: Bool
    var patrolOrigin: SIMD3<Float>
    var patrolRadius: Float
    var phase: Float
    var spawnTimestamp: TimeInterval
    var height: Float = 1.75
    var radius: Float = 0.35

    var headWorldPosition: SIMD3<Float> {
        position + SIMD3<Float>(0, height * 0.88, 0)
    }

    var chestWorldPosition: SIMD3<Float> {
        position + SIMD3<Float>(0, height * 0.58, 0)
    }
}

struct ProjectedEnemy: Identifiable {
    let id: UUID
    let name: String
    let healthRatio: Float
    let distanceMeters: Float
    let boundingBox: CGRect
    let headPoint: CGPoint
    let headRadiusPt: CGFloat
    let predictedHeadPoint: CGPoint?
    let skeletonSegments: [(CGPoint, CGPoint)]
    let isLockedTarget: Bool
}
