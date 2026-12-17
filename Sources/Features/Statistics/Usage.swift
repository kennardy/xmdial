import Foundation

struct BatteryReading {
    let level: Int
    let charging: Bool?

    init?(_ bytes: [UInt8]) {
        guard bytes.count >= 4, [0x23,0x25].contains(bytes[0]),
              bytes[1] == 0, bytes[2] <= 100 else { return nil }
        level = Int(bytes[2])
        switch bytes[3] {
        case 0: charging = false
        case 1,3: charging = true
        default: charging = nil
        }
    }
}

struct ListeningSession: Codable, Identifiable {
    let start: Date
    var end: Date
    var id: Date { start }
    var duration: TimeInterval { max(0,end.timeIntervalSince(start)) }

    func overlap(from lower: Date, until upper: Date) -> TimeInterval {
        max(0,min(end,upper).timeIntervalSince(max(start,lower)))
    }
}

struct BatteryForecast {
    let seconds: TimeInterval
    let personalized: Bool
}

struct UsageHistory: Codable {
    var sessions: [ListeningSession] = []
    // Секунды на один процент отдельно для ANC/прозрачности и выключенных эффектов.
    private var processed: [Double] = []
    private var plain: [Double] = []

    mutating func record(seconds: TimeInterval, drop: Int, off: Bool) {
        guard (1...10).contains(drop) else { return }
        let rate = seconds / Double(drop)
        guard (180...2400).contains(rate) else { return }
        let samples = Array(repeating:rate,count:drop)
        if off { plain = Array((plain + samples).suffix(20)) }
        else { processed = Array((processed + samples).suffix(20)) }
    }

    func forecast(level: Int, off: Bool) -> BatteryForecast {
        let rates = off ? plain : processed
        let baseline = (off ? 40.0 : 30.0) * 36
        let learned = rates.count >= 3
        let rate = learned ? min(baseline,rates.reduce(0,+) / Double(rates.count)) : baseline
        return BatteryForecast(seconds:rate * Double(level),personalized:learned)
    }
}

struct ListeningSummary {
    struct Day: Identifiable {
        let id: Date
        let seconds: TimeInterval
    }
    let days: [Day]
    let month: TimeInterval
    var today: TimeInterval { days.last?.seconds ?? 0 }
    var week: TimeInterval { days.reduce(0) { $0 + $1.seconds } }

    init(_ sessions: [ListeningSession], now: Date, calendar: Calendar = .autoupdatingCurrent) {
        let midnight = calendar.startOfDay(for:now)
        func day(_ offset: Int) -> Date { calendar.date(byAdding:.day,value:offset,to:midnight)! }
        func total(_ start: Date, _ end: Date) -> TimeInterval {
            sessions.reduce(0) { $0 + $1.overlap(from:start,until:end) }
        }
        days = (-6...0).map { offset in
            let start = day(offset)
            return Day(id:start,seconds:total(start,min(day(offset+1),now)))
        }
        month = total(day(-29),now)
    }
}

struct Usage {
    private(set) var history: UsageHistory
    private(set) var active = false
    private var lastSave: Date = .distantPast
    private var lastDay: Date?
    private var lastOff: Bool?
    private var previousLevel: Int?
    private var dropAt: Date?
    private var dirty = false
    init(history: UsageHistory = UsageHistory()) { self.history = history }

    func forecast(_ level: Int) -> BatteryForecast {
        history.forecast(level:level,off:lastOff == true)
    }

    // Записываем только наблюдавшееся воспроизведение. После запуска последний
    // сохранённый интервал считается завершённым, даже если XMDial вышел аварийно.
    @discardableResult
    mutating func observe(playing: Bool, level: Int?, charging: Bool?, noiseOff: Bool?,
                          now: Date, calendar: Calendar = .autoupdatingCurrent) -> Bool {
        let today = calendar.startOfDay(for:now)
        if today != lastDay {
            let since = calendar.date(byAdding:.day,value:-29,to:today)!
            let count = history.sessions.count
            history.sessions.removeAll { $0.end <= since }
            if count != history.sessions.count { dirty = true }
            lastDay = today
        }
        let wasActive = active
        if active, let last = history.sessions.last {
            let gap = now.timeIntervalSince(last.end)
            if (0...90).contains(gap) {
                history.sessions[history.sessions.count-1].end = now
                dirty = true
            } else {
                // Отбрасываем время сна, зависания и перевода часов.
                active = false
            }
        } else { active = false }
        if !active && playing {
            history.sessions.append(ListeningSession(start:now,end:now))
        }
        if !playing, wasActive, let last = history.sessions.last, last.duration < 1 {
            history.sessions.removeLast()
        }

        // Первое падение уровня даёт только точку отсчёта. Повторный ответ
        // с тем же процентом не сдвигает её. Разрыв связи сбрасывает измерение.
        if !active || !playing || charging != false || noiseOff == nil || noiseOff != lastOff {
            previousLevel = nil
            dropAt = nil
        }
        if let noiseOff { lastOff = noiseOff }
        if level == nil { lastOff = nil }
        if playing, charging == false, let off = noiseOff, let level {
            if let previous = previousLevel, previous != level {
                if previous > level {
                    if let anchor = dropAt {
                        history.record(seconds:now.timeIntervalSince(anchor),drop:previous-level,off:off)
                    }
                    dropAt = now
                } else { dropAt = nil }
            }
            previousLevel = level
        }
        active = playing
        let elapsed = now.timeIntervalSince(lastSave)
        if dirty && (!playing || !wasActive || elapsed >= 60 || elapsed < 0) {
            lastSave = now
            dirty = false
            return true
        }
        return false
    }
}

struct UsageStore {
    private let defaults: UserDefaults
    private let key: String
    init(_ defaults: UserDefaults, pair: String?) {
        self.defaults = defaults
        self.key = pair.map { "listening.v1." + $0 } ?? "listening.v1"
    }
    func load() -> UsageHistory {
        guard let data = defaults.data(forKey:key),
              let history = try? PropertyListDecoder().decode(UsageHistory.self,from:data)
        else { return UsageHistory() }
        return history
    }
    func save(_ history: UsageHistory) {
        if let data = try? PropertyListEncoder().encode(history) { defaults.set(data,forKey:key) }
    }
}
