import Foundation

// Optional local measurement from output timestamp to acoustic playback.
// The device UID can contain a Bluetooth address, so never store it verbatim.
// A different headset, sample rate or transport must use its own estimate.
struct OutputCalibration {
    let key: String

    init?(uid: String, rate: Double, classicBluetooth: Bool) {
        guard classicBluetooth, !uid.isEmpty, (40000...96000).contains(rate), rate.rounded() == rate else { return nil }
        key = "spatial.classicDelayMs.\(Int(rate))." + Preferences.key(uid)
    }

    static let range = 20...350

    func milliseconds(in defaults: UserDefaults = .standard) -> Int? {
        guard let ms = defaults.object(forKey: key) as? Int, Self.range.contains(ms) else { return nil }
        return ms
    }
    func seconds(in defaults: UserDefaults = .standard) -> Double? {
        milliseconds(in: defaults).map { Double($0) / 1000 }
    }
    func save(_ value: Int?, in defaults: UserDefaults = .standard) -> Bool {
        if let value {
            guard Self.range.contains(value) else { return false }
            defaults.set(value, forKey: key)
        } else {
            defaults.removeObject(forKey: key)
        }
        return true
    }
}
