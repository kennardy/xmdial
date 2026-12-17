import Foundation

enum Support: String { case official = "Official", community = "Community", experimental = "Experimental" }

// Выбор происходит до открытия канала. Другому семейcтву команд нужен свой адаптер.
protocol DeviceProtocol {
    var service: [UInt8] { get }
    var setup: [Playback.Command] { get }
    func firmware(from packet: Packet) -> String?
}

struct DeviceProfile {
    let model: String
    let support: Support
    let features: Set<Feature>
    let adapter: any DeviceProtocol

    static let profiles = [DeviceProfile.xm6]
    static func match(_ name: String?) -> DeviceProfile? {
        profiles.first { $0.model == name }
    }

    static func choose(_ candidates: [String?]) -> Int? {
        let known = candidates.indices.filter { match(candidates[$0]) != nil }
        return known.count == 1 ? known.first : nil
    }
}

struct ConnectionGate {
    var sleeping = false
    var paused = false
    var poweredOn = false
    var canOpen: Bool { !sleeping && !paused && poweredOn }
    func canSend(_ profile: DeviceProfile?, connected: Bool) -> Bool {
        canOpen && connected && profile != nil
    }
}
