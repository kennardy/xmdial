import Foundation

// Кадр MDR v2 и разбор событий правой чашки.
struct Packet {
    let kind: UInt8
    let seq: UInt8
    let body: [UInt8]

    var bytes: [UInt8] {
        let n = UInt32(body.count)
        var p = [kind, seq] + (0..<4).reversed().map { UInt8(truncatingIfNeeded: n >> ($0*8)) } + body
        p.append(p.reduce(UInt8(0), &+))
        var framed: [UInt8] = [62]
        for b in p {
            if 60...62 ~= b { framed += [61, b ^ 16] } else { framed.append(b) }
        }
        return framed + [60]
    }

    var action: Action? {
        guard kind == 12, body.count >= 5, body.starts(with: [0xc9, 1]) else { return nil }
        let end = 3 + Int(body[2])
        guard end + 2 <= body.count, end + 2 + Int(body[end]) <= body.count else { return nil }
        // opPlay и opNext предшествуют физическому жесту. Пропускаем их, иначе получится дубль.
        return Action(rawValue: String(decoding: body[3..<end], as: UTF8.self))
    }
}

struct Decoder {
    private(set) var rejected = false
    private var buffer: [UInt8] = []
    private var escaped = false, capturing = false
    mutating func push(_ byte: UInt8) -> Packet? {
        rejected = false
        if byte == 62 {
            rejected = capturing && !buffer.isEmpty
            capturing = true
            buffer.removeAll(keepingCapacity: true)
            escaped = false
            return nil
        }
        guard capturing else { return nil }
        if byte == 60 {
            capturing = false
            guard !escaped, buffer.count >= 7, buffer[1] < 2,
                buffer.dropLast().reduce(UInt8(0), &+) == buffer.last,
                buffer[2...5].reduce(0, { $0 * 256 + Int($1) }) == buffer.count - 7
            else { rejected = true; return nil }
            return Packet(kind: buffer[0], seq: buffer[1], body: Array(buffer.dropFirst(6).dropLast()))
        }
        if byte == 61 { escaped = true; return nil }
        buffer.append(escaped ? (byte ^ 16) : byte)
        escaped = false
        if buffer.count > 65536 { capturing = false; rejected = true }
        return nil
    }
}

enum Action: String {
    case tap = "keyRDoubleTap", next = "keyRRightFlick", prev = "keyRLeftFlick"
    case remove = "unitRemove", wear = "unitWear"
    var title: String {
        switch self {
        case .tap: return L("Double tap")
        case .next: return L("Swipe forward")
        case .prev: return L("Swipe back")
        case .remove: return L("Headphones removed")
        case .wear: return L("Headphones put on")
        }
    }
    var symbol: String {
        switch self {
        case .tap: return "hand.tap.fill"
        case .next: return "arrow.right"
        case .prev: return "arrow.left"
        default: return "headphones"
        }
    }
}
enum Media: Int32 {
    case play = 0, pause = 1, toggle = 2, next = 4, prev = 5
    var title: String {
        switch self {
        case .play: return L("Play")
        case .pause: return L("Pause")
        case .toggle: return L("Play / Pause")
        case .next: return L("Next track")
        case .prev: return L("Previous track")
        }
    }
}

struct GuardState {
    var playing: Bool?
    var pendingSince: Date?
    var subscribed = false
    var nativeAt = Date.distantPast
    var changedAt = Date.distantPast
    var pausedByUs: Date?
    var confirmed = false

    mutating func ingest(_ line: String, at t: Date) {
        if line.contains("RemoteClient connect confirm") || line.contains("[RemoteMediaInfoMac] invalidate") {
            self = GuardState()
        } else if line.contains("Received AVRCP") {
            nativeAt = t
            pausedByUs = nil
        } else if line.contains("Registering 'playback status changed'") {
            subscribed = true
            pendingSince = nil
        } else if line.contains("Sending final notification for playback state") {
            subscribed = false
            pendingSince = t
        } else if line.contains("[RemoteMediaInfoMac] playbackState is ") {
            let code = line.split(separator: " ").last
            let newValue: Bool? = code == "1" ? true : (code == "2" ? false : nil)
            if let paused = pausedByUs {
                if newValue == false && !confirmed && t.timeIntervalSince(paused) < 2 {
                    confirmed = true
                } else if newValue != false || playing != false {
                    pausedByUs = nil
                }
            }
            if newValue != playing { changedAt = t }
            playing = newValue
        }
    }

    func missing(_ now: Date) -> Bool {
        guard let t = pendingSince else { return false }
        return now.timeIntervalSince(t) > 0.65 && nativeAt < t
    }

    mutating func command(for a: Action, at event: Date, now: Date, sensor: UInt8?,
                          autoPause: Bool, resume: Bool) -> Media? {
        defer { if a != .remove { pausedByUs = nil } }
        // Не повторяем доставленную команду и не догоняем жесты после сна.
        guard (0...1.4).contains(now.timeIntervalSince(event)),
              event.timeIntervalSince(nativeAt) > 0.8, event.timeIntervalSince(changedAt) > 0.32,
              !subscribed, missing(now) else { return nil }
        switch a {
        case .tap: return .toggle
        case .next: return .next
        case .prev: return .prev
        case .remove:
            guard autoPause, sensor == 4, playing == true else { return nil }
            return .pause
        case .wear:
            guard autoPause, resume, sensor == 0, playing == false, confirmed,
                  let t = pausedByUs, (0...120).contains(now.timeIntervalSince(t)) else { return nil }
            return .play
        }
    }

    mutating func sent(_ command: Media, at now: Date) {
        pausedByUs = command == .pause ? now : nil
        confirmed = false
    }
}
