import Foundation

enum Listening: String, CaseIterable {
    case off = "Off"
    case fixed = "Fixed"
    case tracked = "Head Tracked"
}

struct Angles: Equatable {
    var yaw: Double = 0
    var pitch: Double = 0
    var roll: Double = 0
    static let center = Angles()
    var valid: Bool { yaw.isFinite && pitch.isFinite && roll.isFinite }
}

struct SpatialScene {
    var mode: Listening = .off
    var width: Double = 0.31
    var pose: Angles?
    var listener: Angles {
        if mode == .tracked, let pose, pose.valid { return pose }
        return .center
    }
    // Projection of the forward direction onto the listener's ear axis.
    // Turning right leaves the stage on the listener's left.
    var lateral: Double {
        let a = listener
        let radians = Double.pi / 180
        let yaw = a.yaw * radians, pitch = a.pitch * radians, roll = a.roll * radians
        return sin(yaw) * cos(roll) + cos(yaw) * sin(pitch) * sin(roll)
    }
}
