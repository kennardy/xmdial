import Foundation

enum ListeningMode: String, CaseIterable {
    case standard = "Standard", bgm = "BGM", cinema = "Cinema"
}
enum Room: UInt8, CaseIterable {
    case room, lounge, cafe
    var title: String { [L("My Room"),L("Living Room"),L("Café")][Int(rawValue)] }
    var icon: String { ["bed.double","sofa","cup.and.saucer"][Int(rawValue)] }
}

struct AcousticMode: Equatable {
    var bgm = false
    var room: Room = .room
    var cinema = false
    var mode: ListeningMode { bgm ? .bgm : cinema ? .cinema : .standard }

    // Сначала освобождаем предыдущий эффект. Две функции имеют разные параметры.
    func writes(to mode: ListeningMode, room target: Room) -> [[UInt8]] {
        var packets = [[UInt8]]()
        if bgm && mode != .bgm { packets.append([0xe8,9,1,room.rawValue]) }
        if cinema && mode != .cinema { packets.append([0xe8,4,1]) }
        if mode == .bgm && (!bgm || room != target) { packets.append([0xe8,9,0,target.rawValue]) }
        if mode == .cinema && !cinema { packets.append([0xe8,4,0]) }
        return packets
    }
}

enum Preset: UInt8, CaseIterable {
    case off = 0, heavy = 0x30, clear, hard, soft, custom = 0xa0, one, two
    var title: String {
        switch self {
        case .off: return L("Off")
        case .heavy: return "Heavy"
        case .clear: return "Clear"
        case .hard: return "Hard"
        case .soft: return "Soft"
        case .custom: return "Custom"
        case .one: return "Custom 1"
        case .two: return "Custom 2"
        }
    }
    var editable: Bool { self == .custom || self == .one || self == .two }

    // Запрашиваем реально доступные слоты. Неизвестные профили (например, игровой)
    // не превращаем в доступные для записи пользовательские слоты.
    static func supported(_ a: [UInt8]) -> [Preset]? {
        guard a.count >= 5, a.starts(with:[0x51,4,10,13]), (1...64).contains(a[4]) else { return nil }
        var i = 5, codes = Set<UInt8>()
        for _ in 0..<a[4] {
            guard i+2 <= a.count else { return nil }
            codes.insert(a[i]); i += 2 + Int(a[i+1])
        }
        guard i == a.count else { return nil }
        return allCases.filter { codes.contains($0.rawValue) }
    }
}

struct Curve: Equatable {
    static let frequencies = ["31","63","125","250","500","1k","2k","4k","8k","16k"]
    static let flat = Curve(Array(repeating:0,count:10))!
    private(set) var values: [Int]
    init?(_ gains:[Int]) {
        guard gains.count == 10 && gains.allSatisfy({ (-6...6).contains($0) }) else { return nil }
        values = gains
    }
    func changing(_ i:Int, to n:Int) -> Curve {
        var result = self
        if values.indices.contains(i) { result.values[i] = min(6,max(-6,n)) }
        return result
    }
    // У XM6 нет отдельной полосы Clear Bass. Сдвигаем три нижние частоты
    // относительно начала жеста без накопления ошибок округления.
    var bass: Int { values[0] }
    func changingBass(to n:Int) -> Curve {
        let shift = min(6,max(-6,n)) - bass
        return changing(0,to:n).changing(1,to:values[1]+shift)
            .changing(2,to:values[2]+Int((Double(shift)*0.5).rounded()))
    }
}

struct Equalizer: Equatable {
    let code: UInt8
    var preset: Preset? { Preset(rawValue:code) }
    let curve: Curve?
    init?(reply a: [UInt8]) {
        guard a.count >= 4, a[0] == 0x57 || a[0] == 0x59, a[1] == 4,
              Int(a[3]) + 4 == a.count else { return nil }
        code = a[2]
        if a[3] == 0 { curve = code == 0 ? .flat : nil }
        else {
            guard let bands = Curve(a.dropFirst(4).map { Int($0) - 6 }) else { return nil }
            curve = bands
        }
    }
}

// Черновик живёт до подтверждения записи, отмены или закрытия канала Sony.
// Из заводского профиля нельзя молча выбрать первый доступный слот.
struct EqualizerDraft {
    private(set) var original: Equalizer?
    private(set) var curve: Curve?
    private var bassBase: Curve?
    private var destination: Preset?
    var pending: Bool { curve != nil }
    var target: Preset? {
        guard pending else { return nil }
        if let destination { return destination }
        guard let preset = original?.preset, preset.editable else { return nil }
        return preset
    }

    mutating func edit(_ value: Curve, from current: Equalizer, bass: Bool = false) {
        if original == nil { original = current }
        if !bass { bassBase = nil }
        curve = value
        if value == original?.curve && destination == nil { self = EqualizerDraft() }
    }

    mutating func setBass(_ n: Int, from current: Equalizer) {
        guard let base = bassBase ?? curve ?? current.curve else { return }
        bassBase = base
        edit(base.changingBass(to:n),from:current,bass:true)
    }

    mutating func choose(_ slot: Preset, from current: Equalizer) {
        guard slot.editable, let value = curve ?? current.curve else { return }
        destination = slot == (original ?? current).preset ? nil : slot
        edit(value,from:current)
    }

    func write(for playback: Playback) -> PlaybackChange? {
        guard let target, let curve, playback.expected == nil, playback.eq != nil,
              playback.presets.contains(target) else { return nil }
        return .eq(target,curve)
    }
}

struct Source: Identifiable, Equatable {
    let id: String
    let name: String
    let deviceClass: UInt8
    let active: Bool
    var icon: String {
        switch deviceClass {
        case 1: return "laptopcomputer"
        case 2: return "iphone"
        case 4: return "hifispeaker"
        default: return "wave.3.right"
        }
    }
    static func address(_ bytes: ArraySlice<UInt8>) -> String? {
        guard bytes.count == 17 else { return nil }
        for (i,b) in bytes.enumerated() {
            if i % 3 == 2 { guard b == 58 else { return nil } }
            else if !(48...57 ~= b || 65...70 ~= b || 97...102 ~= b) { return nil }
        }
        return String(decoding:bytes,as:UTF8.self)
    }
    // В ответ входят также ранее сопряжённые устройства. В памяти оставляем
    // только подключённые. Последний байт указывает номер активного соединения.
    static func connected(_ a:[UInt8]) -> [Source]? {
        guard a.count >= 4, a[0] == 0x37 || a[0] == 0x39, a[1] == 2, a[2] <= 16 else { return nil }
        let end = a.count - 1
        var rows = [Source](), i = 3
        for _ in 0..<a[2] {
            guard i+22 <= end else { return nil }
            let slot = a[i+17], major = a[i+19] & 31
            let next = i+22+Int(a[i+21])
            guard next <= end else { return nil }
            if slot != 0 {
                guard let address = address(a[i..<(i+17)]),
                      !rows.contains(where: { $0.id.uppercased() == address.uppercased() }) else { return nil }
                let name = String(decoding:a[(i+22)..<next],as:UTF8.self)
                    .components(separatedBy:.controlCharacters).joined().trimmingCharacters(in:.whitespacesAndNewlines)
                rows.append(Source(id:address,name:name.isEmpty ? L("Device {0}",slot) : name,
                                   deviceClass:major,active:slot == a[end]))
            }
            i = next
        }
        guard i == end, rows.filter({$0.active}).count <= 1 else { return nil }
        return rows
    }
}

enum PlaybackChange: Equatable {
    case mode(ListeningMode,Room)
    case eq(Preset,Curve?)
    case source(String)
    var isSource: Bool { if case .source = self { return true }; return false }
}

struct Playback {
    typealias Command = (UInt8,[UInt8])
    static let queries: [Command] = [(12,[0xe6,9]),(12,[0xe6,4]),(12,[0x50,4,1]),(12,[0x56,4]),(14,[0x36,2])]
    private(set) var presets: [Preset] = []
    private(set) var eq: Equalizer?
    private(set) var sources: [Source]?
    private(set) var acoustic = AcousticMode()
    private var bgmKnown = false, cinemaKnown = false
    var modesReady: Bool { bgmKnown && cinemaKnown }
    private(set) var expected: PlaybackChange?
    private var received = Set<UInt8>()
    private(set) var error: String?
    private(set) var revision = 0

    // На переходе Cinema ↔ BGM XM6 сначала выключают старый эффект.
    // Держим выбранный режим до сверки обоих ответов, без промежуточного Standard.
    var displayedMode: (ListeningMode,Room) {
        if case let .mode(mode,room) = expected { return (mode,room) }
        return (acoustic.mode,acoustic.room)
    }

    func otherPlayer(_ local: String?) -> Bool {
        guard let sources, sources.count > 1 else { return false }
        guard let local, let active = sources.first(where: { $0.active }) else { return true }
        return local.replacingOccurrences(of:"-",with:":").uppercased() != active.id.uppercased()
    }
    mutating func begin(_ action: PlaybackChange) -> [Command] {
        guard expected == nil else { return [] }
        let requests: [Command]
        switch action {
        case let .mode(mode,room):
            guard modesReady else { return [] }
            let writes = acoustic.writes(to:mode,room:room)
            guard !writes.isEmpty else { return [] }
            // Данные EQ и DSEE запрашиваем до финальной сверки режима, чтобы
            // их ответы не подтвердили следующую пользовательскую команду.
            requests = writes.map { (12,$0) } + [(12,[0xe6,1]),(12,[0x56,4]),(12,[0xe6,9]),(12,[0xe6,4])]
        case let .eq(preset,curve):
            guard eq != nil, presets.contains(preset) else { return [] }
            var data:[UInt8] = [0x58,4,preset.rawValue]
            if let curve {
                guard preset.editable else { return [] }
                data.append(10)
                data += curve.values.map { UInt8($0+6) }
            } else { data.append(0) }
            requests = [(12,data),(12,[0x56,4])]
        case let .source(id):
            guard let sources, sources.count > 1, sources.contains(where:{ $0.id == id && !$0.active }) else { return [] }
            requests = [(14,[0x3c,1] + Array(id.utf8)),(14,[0x36,2])]
        }
        expected = action; revision += 1; error = nil; received.removeAll()
        return requests
    }
    mutating func finish(_ problem:String? = nil) {
        expected = nil; error = problem
    }

    mutating func receive(_ packet: Packet) {
        let b = packet.body
        guard b.count >= 2 else { return }
        let mismatch = K("The headphones returned a different value. Showing device settings.")
        switch packet.kind {
        case 12:
            if let available = Preset.supported(b) { presets = available; return }
            if let current = Equalizer(reply:b) {
                eq = current
                if case let .eq(preset,curve) = expected, b[0] == 0x57 {
                    finish(current.preset == preset && (curve == nil || current.curve == curve) ? nil : mismatch)
                }
                return
            }
            guard b[0] == 0xe7 || b[0] == 0xe9 else { return }
            if b.count == 4, b[1] == 9, b[2] <= 1, let room = Room(rawValue:b[3]) {
                acoustic.room = room; acoustic.bgm = b[2] == 0; bgmKnown = true
            } else if b.count == 3, b[1] == 4, b[2] <= 1 {
                acoustic.cinema = b[2] == 0; cinemaKnown = true
            } else { return }
            guard case let .mode(mode,room) = expected, b[0] == 0xe7 else { return }
            received.insert(b[1])
            if received == [4,9] {
                let matches = acoustic.bgm == (mode == .bgm) && acoustic.cinema == (mode == .cinema)
                    && (mode != .bgm || acoustic.room == room)
                finish(matches ? nil : mismatch)
            }
        case 14:
            if let list = Source.connected(b) {
                sources = list
                if case let .source(id) = expected {
                    if list.contains(where: { $0.active && $0.id == id }) { finish() }
                    else if !list.contains(where: { $0.id == id }) { finish(K("The source disconnected.")) }
                }
            } else if b.count == 20, b.starts(with:[0x3d,1]), b[2] != 0,
                      case let .source(id) = expected, Source.address(b[3...]) == id {
                finish(b[2] == 2 ? K("Cannot switch sources during a call.") : K("The headphones declined the source change."))
            }
        default: return
        }
    }
}
