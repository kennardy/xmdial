import Foundation
import CryptoKit

struct Preferences {
    let defaults: UserDefaults
    init(_ defaults: UserDefaults = .standard) { self.defaults = defaults }
    static func key(_ address: String) -> String {
        Data(SHA256.hash(data:Data(address.utf8))).base64EncodedString()
    }

    // Переносится только известный набор из локальной сборки. Старый домен остаётся нетронутым.
    func migrateLegacy(_ old: [String:Any]) {
        guard !defaults.bool(forKey:"migration.060") else { return }
        for (key,value) in old where defaults.object(forKey:key) == nil {
            if ["disableAutoPause","disableResume"].contains(key), let flag = value as? Bool {
                defaults.set(flag,forKey:key)
            } else if key.hasPrefix("offMinutes."), Data(base64Encoded:String(key.dropFirst(11)))?.count == 32,
                      let minutes = value as? Int, PowerPlan.range.contains(minutes) {
                defaults.set(minutes,forKey:key)
            } else if key == "listening.v1", let data = value as? Data,
                      let history = try? PropertyListDecoder().decode(UsageHistory.self,from:data),
                      let clean = try? PropertyListEncoder().encode(history) {
                defaults.set(clean,forKey:key)
            }
        }
        defaults.set(true,forKey:"migration.060")
    }

    func select(_ key: String) {
        if defaults.string(forKey:"lastPair") == nil {
            for field in ["disableAutoPause","disableResume","listening.v1"] {
                let destination = field + "." + key
                if defaults.object(forKey:destination) == nil, let value = defaults.object(forKey:field) {
                    defaults.set(value,forKey:destination)
                }
                // Убираем временную копию в новом домене. Настройки прежней сборки остаются.
                defaults.removeObject(forKey:field)
            }
        }
        defaults.set(key,forKey:"lastPair")
    }
    func flag(_ name: String, pair: String?) -> Bool {
        guard let pair else { return true }
        return !defaults.bool(forKey:name + "." + pair)
    }
    func set(_ value: Bool, name: String, pair: String?) {
        guard let pair else { return }
        defaults.set(!value,forKey:name + "." + pair)
    }
}
