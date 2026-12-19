import Foundation
import CoreBluetooth

extension Feature {
    var label: String {
        switch self {
        case .noise: return L("Noise control")
        case .speech: return "Speak-to-Chat"
        case .dsee: return "DSEE Extreme"
        case .modes: return L("Listening mode")
        case .sensor: return L("Wear sensor")
        case .equalizer: return L("Equalizer")
        case .sources: return L("Sources")
        case .power: return L("Power")
        case .battery: return L("Battery")
        case .spatial: return L("Spatial Audio")
        case .statistics: return L("Statistics")
        case .gestures: return L("Gestures")
        }
    }
}

// Отчёт строится по белому списку. Не передаём сырые пакеты, системный журнал,
// локальное имя, идентификаторы, время жестов, адреса и тексты системных ошибок.
struct Report {
    let rows: [(String,String)]
    var text: String { rows.map { $0 + " — " + $1 }.joined(separator:"\n") + "\n" }
    init(_ model: XMDialModel) {
        let device = model.sony
        let system = ProcessInfo.processInfo.operatingSystemVersion
        let unknown = L("Unavailable")
        let radio: String
        switch device.bluetoothState {
        case .poweredOn: radio = L("Enabled")
        case .poweredOff: radio = L("Disabled")
        case .resetting: radio = L("Resetting")
        case .unauthorized: radio = L("Bluetooth access denied")
        case .unsupported: radio = L("Unsupported")
        default: radio = unknown
        }
        let avrcp: String
        if !device.listening || !model.monitor.ready || model.monitor.stream?.isRunning != true { avrcp = unknown }
        else if model.monitor.state.subscribed { avrcp = L("Subscribed") }
        else if model.monitor.state.missing(Date()) { avrcp = L("Missing subscription") }
        else { avrcp = L("Waiting") }
        let enabled = Feature.allCases.filter { device.features.contains($0) }.map(\.label)
        var values: [(String,String)] = [
            ("XMDial",Release.version),
            ("macOS","\(system.majorVersion).\(system.minorVersion).\(system.patchVersion)"),
            (L("Model"),device.profile?.model ?? (device.unknown ? L("Unknown headphones") : unknown)),
            (L("Firmware"),device.firmware ?? unknown),
            ("Bluetooth",radio),
            (L("Sony channel"),device.status),
            ("AVRCP",avrcp),
            (L("Wear sensor"),model.worn),
            ("RSSI",device.rssi.map { L("{0} dBm",$0) } ?? unknown),
            (L("Invalid frames"),String(device.malformed)),
            (L("Timeouts"),String(device.timeouts)),
            (L("Features"),enabled.isEmpty ? "—" : enabled.joined(separator:", "))]
        for issue in [device.playback.error, device.sound.error, device.power.error].compactMap({$0}) {
            values.append((L("Protocol error"),L(issue)))
        }
        if model.history.isEmpty { values.append((L("Recent actions"),"—")) }
        else {
            for event in model.history { values.append((event.action.title,event.result.text)) }
        }
        rows = values
    }
}
