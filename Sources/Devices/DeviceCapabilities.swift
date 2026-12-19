import Foundation

enum Feature: String, CaseIterable {
    case gestures, sensor, noise, speech, dsee, modes, equalizer, sources, power, battery, statistics, spatial
}

extension DeviceProfile {
    func supported(sound: Sound, playback: Playback, power: PowerState, sensor: UInt8?,
                   battery: BatteryReading?) -> Set<Feature> {
        features.filter { feature in
            switch feature {
            case .spatial:
                if #available(macOS 14.2, *) { return true }
                return false
            case .sensor: return sensor != nil
            case .noise: return sound.noise != nil
            case .speech: return sound.speech != nil
            case .dsee: return sound.dsee != nil
            case .modes: return playback.modesReady
            case .equalizer: return playback.eq != nil && !playback.presets.isEmpty
            case .sources: return playback.sources != nil
            case .power: return power.hardware != nil
            case .battery: return battery != nil
            case .gestures, .statistics: return true
            }
        }
    }
}
