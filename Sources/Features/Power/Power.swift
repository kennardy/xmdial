import Foundation

// У WH-1000XM6 обе настройки сохраняются в наушниках. Свой интервал отсчитывает Mac.
enum HardwareOff: UInt8 {
    case standard = 0x10, never = 0x11
    var write: [UInt8] { [0x28, 5, rawValue, 0] }
    static let read: [UInt8] = [0x26, 5]
    static let switchOff: [UInt8] = [0x24, 3, 1]

    init?(reply a: [UInt8]) {
        guard a.count == 4, a[1] == 5, a[0] == 0x27 || a[0] == 0x29 else { return nil }
        self.init(rawValue:a[2])
    }
}

enum OffChoice { case standard, timer, never }

struct PowerPlan {
    static let range = 1...1440
    static func parse(_ text: String) -> Int? {
        guard text.utf8.allSatisfy({ (48...57).contains($0) }),
              let n = Int(text), range.contains(n) else { return nil }
        return n
    }

    private(set) var choice: OffChoice = .standard
    private(set) var minutes = 15
    private(set) var deadline: TimeInterval?
    private var extendAt: TimeInterval?
    private(set) var extended = false
    private(set) var firstCheck: TimeInterval?
    private(set) var request: TimeInterval?
    private(set) var sentAt: TimeInterval?
    private(set) var attempts = 0

    mutating func select(_ mode: OffChoice, minutes value: Int, sensor: UInt8?, now: TimeInterval) {
        guard Self.range.contains(value) else { return }
        self = PowerPlan()
        choice = mode == .timer && value == 15 ? .standard : mode
        minutes = choice == .standard ? 15 : value
        observe(sensor, now: now)
        // Если XM6 уже сняты, неизвестно, сколько осталось до отключения Sony.
        if deadline != nil && minutes > 15 { extendAt = now }
    }

    mutating func observe(_ sensor: UInt8?, now: TimeInterval) {
        guard choice == .timer && sensor == 4 else {
            deadline = nil; extendAt = nil; request = nil; firstCheck = nil; sentAt = nil
            extended = false; attempts = 0
            return
        }
        if deadline == nil && sentAt == nil {
            deadline = now + Double(minutes * 60)
            if minutes > 15 { extendAt = now + 480 }
        }
    }
    mutating func cancel() { observe(nil,now:0) }

    var wanted: HardwareOff {
        choice == .never || (choice == .timer && extended) ? .never : .standard
    }

    // Короткое снятие не вызывает записей в настройки. Через восемь минут
    // запрашиваем датчик, пока ещё действует штатный интервал Sony.
    mutating func beginCheck(now: TimeInterval) -> Bool {
        guard let deadline, choice == .timer, sentAt == nil, attempts < 3 else { return false }
        guard now >= deadline || now >= (extendAt ?? .infinity) else { return false }
        if let t = request, now - t < 3 { return false }
        if let t = firstCheck, now - t < 1 { return false }
        attempts += 1
        request = now
        return true
    }

    func timedOut(at now: TimeInterval) -> Bool {
        if let sentAt { return now - sentAt > 6 }
        return attempts >= 3 && now - (request ?? 0) >= 3
    }

    // Для выключения нужны два свежих ответа на GET после истечения срока.
    // События ношения отменяют отсчёт даже между запросом и ответом.
    mutating func acceptReading(_ value: UInt8, now: TimeInterval, direct: Bool,
                                hardware: HardwareOff?, idle: Bool) -> Bool {
        observe(value, now: now)
        guard direct, value == 4, let start = request, let deadline else { return false }
        request = nil
        guard (0...2.5).contains(now - start) else { return false }
        if start < deadline {
            extended = true; extendAt = nil; attempts = 0
            return false
        }
        if now - (firstCheck ?? -.infinity) > 10 {
            firstCheck = now; extended = false; attempts = 0
            return false
        }
        guard hardware == .standard && idle else { return false }
        self.deadline = nil
        sentAt = now
        return true
    }
}

// Отделяем намерение пользователя от подтверждённого ответа XM6.
struct PowerState {
    private(set) var plan = PowerPlan()
    private(set) var hardware: HardwareOff?
    private(set) var expected: HardwareOff?
    private(set) var error: String?
    private(set) var startedAt: TimeInterval?
    private(set) var remembered: Int?
    var readingBack = false
    var unlimited: Bool { hardware == .never && plan.choice == .never && expected == nil }

    // Ввод отделён от подтверждённого режима. Без явного ввода даже Return
    // не должен превращать ∞ в сохранённое ранее число минут.
    static let editDelay: TimeInterval = 1
    private(set) var draft: String?
    private var saveAt: TimeInterval?
    var minuteText: String { draft ?? (unlimited ? "" : String(plan.minutes)) }
    var draftMinutes: Int? { draft.flatMap(PowerPlan.parse) }
    func validDraft(sensor: UInt8?) -> Int? {
        guard let minutes = draftMinutes, minutes == 15 || [0,2,3,4].contains(sensor) else { return nil }
        return minutes
    }

    @discardableResult
    mutating func editMinutes(_ text: String, now: TimeInterval) -> Bool {
        // При смене фокуса SwiftUI возвращает в Binding и программные
        // изменения поля. Не запускаем таймер в ответ на такое обновление.
        guard expected == nil, plan.sentAt == nil, text != minuteText else { return false }
        draft = text
        saveAt = now + Self.editDelay
        return true
    }

    mutating func discardDraft() {
        draft = nil
        saveAt = nil
    }

    mutating func saveDraft(sensor: UInt8?, now: TimeInterval, immediately: Bool = false) -> Bool {
        guard let saveAt, immediately || now >= saveAt, let minutes = validDraft(sensor:sensor),
              hardware != nil, expected == nil, plan.sentAt == nil else { return false }
        // Повторный ввод действующего интервала не перезапускает отсчёт.
        if error == nil && plan.choice != .never && plan.minutes == minutes {
            discardDraft()
        } else {
            select(.timer, minutes:minutes, sensor:sensor, now:now)
        }
        return true
    }

    mutating func load(minutes: Int) {
        if PowerPlan.range.contains(minutes) && minutes != 15 { remembered = minutes }
    }

    mutating func select(_ mode: OffChoice, minutes: Int, sensor: UInt8?, now: TimeInterval) {
        guard hardware != nil, expected == nil, PowerPlan.range.contains(minutes) else { return }
        discardDraft()
        error = nil
        plan.select(mode, minutes:minutes, sensor:sensor, now:now)
        if hardware == plan.wanted { remember() }
    }

    private mutating func remember() {
        remembered = plan.choice == .timer ? plan.minutes : nil
    }

    mutating func receive(_ data: [UInt8], sensor: UInt8?, now: TimeInterval) {
        guard let value = HardwareOff(reply:data) else { return }
        if let expected {
            guard readingBack, data[0] == 0x27 else { return }
            self.expected = nil; startedAt = nil; readingBack = false
            hardware = value
            if value != expected {
                fail(K("Change declined. Check power settings."))
            } else { remember() }
            return
        }
        if hardware == nil {
            guard data[0] == 0x27 else { return }
            hardware = value
            if let remembered {
                plan.select(.timer, minutes:remembered, sensor:sensor, now:now)
                return
            }
        } else if value == hardware { return }
        // Внешнее изменение, например в Sound Connect, имеет приоритет.
        discardDraft()
        hardware = value
        plan.select(value == .never ? .never : .standard, minutes:plan.minutes, sensor:sensor, now:now)
        remember()
    }

    mutating func beginWrite(now: TimeInterval) -> HardwareOff? {
        guard let hardware, hardware != plan.wanted, expected == nil, error == nil else { return nil }
        expected = plan.wanted; startedAt = now; readingBack = false
        return expected
    }

    mutating func cancel() { plan.cancel() }
    mutating func beginCheck(now: TimeInterval) -> Bool {
        guard error == nil, hardware != nil, expected == nil else { return false }
        return plan.beginCheck(now:now)
    }
    mutating func sensor(_ value: UInt8, direct: Bool, now: TimeInterval, idle: Bool) -> Bool {
        guard error == nil else { return false }
        return plan.acceptReading(value,now:now,direct:direct,hardware:hardware,idle:idle && expected == nil)
    }

    mutating func fail(_ message: String) {
        discardDraft()
        error = message; startedAt = nil; expected = nil; readingBack = false
        plan.cancel()
    }
    mutating func stopAfterTimeout() {
        discardDraft()
        plan.cancel()
        error = K("Timer stopped. Check the connection and power settings.")
    }
    var needsRestore: Bool {
        plan.choice == .timer && (hardware == .never || expected == .never)
    }
}
