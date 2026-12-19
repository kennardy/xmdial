import Foundation

enum Mode: String, CaseIterable {
    case anc = "ANC", ambient = "Ambient", off = "Off"
    var icon: String {
        switch self {
        case .anc: return "waveform.slash"
        case .ambient: return "waveform"
        case .off: return "circle.dashed"
        }
    }
}

struct Noise: Equatable {
    private var data: [UInt8]
    init?(_ bytes: [UInt8]) {
        guard bytes.count == 9, [0x67,0x69].contains(bytes[0]), bytes[1] == 0x19,
              bytes[2...5].allSatisfy({ $0 <= 1 }), bytes[6] <= 20, bytes[7] <= 1, bytes[8] <= 2 else { return nil }
        data = bytes
        data[0] = 0x68
        data[2] = 1
    }
    var mode: Mode {
        get { data[3] == 0 ? .off : (data[4] == 1 ? .ambient : .anc) }
        set {
            data[3] = newValue == .off ? 0 : 1
            if newValue != .off { data[4] = newValue == .ambient ? 1 : 0 }
        }
    }
    var voice: Bool {
        get { data[5] == 1 }
        set { data[5] = newValue ? 1 : 0 }
    }
    var level: Int {
        get { Int(data[6]) }
        set { data[6] = UInt8(max(1, min(20, newValue))) }
    }
    var adaptive: Bool { data[7] == 1 }
    // Не меняем автокоррекцию прозрачности и её чувствительность.
    var payload: [UInt8] { data }
}

enum SoundSetting: Equatable {
    case noise(Noise), speech(Bool), dsee(Bool)
    func matches(_ received: SoundSetting) -> Bool {
        // XM6 нормализуют неактивные поля при выключении обоих режимов.
        if case .noise(let requested) = self, case .noise(let actual) = received {
            if requested.mode == .off { return actual.mode == .off }
        }
        return self == received
    }
    var query: [UInt8] {
        switch self {
        case .noise: return [0x66,0x19]
        case .speech: return [0xf6,0x0c]
        case .dsee: return [0xe6,0x01]
        }
    }
    var write: [UInt8] {
        switch self {
        case .noise(let n): return n.payload
        case .speech(let on): return [0xf8,0x0c,on ? 0 : 1,1]
        case .dsee(let on): return [0xe8,1,on ? 1 : 0]
        }
    }
    init?(reply a: [UInt8]) {
        if let n = Noise(a) { self = .noise(n) }
        else if a.count == 4, [0xf7,0xf9].contains(a[0]), a[1] == 0x0c, a[2] <= 1 {
            self = .speech(a[2] == 0)
        } else if a.count == 3, [0xe7,0xe9].contains(a[0]), a[1] == 1, a[2] <= 1 {
            self = .dsee(a[2] == 1)
        } else { return nil }
    }
}

struct Sound {
    var noise: Noise?
    var speech: Bool?
    var dsee: Bool?
    var expected: SoundSetting?
    var error: String?
    var revision = 0
    var ready: Bool { noise != nil && speech != nil && dsee != nil }
    mutating func process(_ bytes: [UInt8]) {
        guard let value = SoundSetting(reply:bytes) else { return }
        switch value {
        case .noise(let n): noise = n
        case .speech(let b): speech = b
        case .dsee(let b): dsee = b
        }
        // SET подтверждается ответом на новый GET. Одного ACK транспорта недостаточно.
        if let wanted = expected, bytes[0] == wanted.query[0] + 1, value.query == wanted.query {
            error = wanted.matches(value) ? nil : K("The headphones returned a different value. Showing device settings.")
            expected = nil
        }
    }
}
