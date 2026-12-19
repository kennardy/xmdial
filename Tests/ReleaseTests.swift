import Foundation
import AppKit
import CoreBluetooth

private struct Replay: Decodable {
    let profile: String
    struct Frame: Decodable { let kind: UInt8; let body: [UInt8]; let expect: String }
    let frames: [Frame]
    func run() {
        let adapter = DeviceProfile.match(profile)!.adapter
        var sound = Sound(), playback = Playback(), decoder = Decoder()
        for (i,frame) in frames.enumerated() {
            let bytes = Packet(kind:frame.kind,seq:UInt8(i%2),body:frame.body).bytes
            let packet = bytes.compactMap { decoder.push($0) }.first!
            sound.process(packet.body)
            playback.receive(packet)
            switch frame.expect {
            case "battery": precondition(BatteryReading(packet.body)?.level == 62)
            case "firmware": precondition(adapter.firmware(from:packet) == "3.1.5")
            case "anc": precondition(sound.noise?.mode == .anc)
            case "lounge": precondition(playback.acoustic.room == .lounge)
            case "bgm": precondition(playback.modesReady && playback.acoustic.mode == .bgm)
            case "timer": precondition(HardwareOff(reply:packet.body) == .standard)
            case "toggle": precondition(packet.action == .tap)
            default: preconditionFailure("Неизвестный сценарий фикстуры")
            }
        }
    }
}

extension Tests {
    static func releaseTests() throws {
        let files = try FileManager.default.contentsOfDirectory(atPath:"Tests/Fixtures").filter { $0.hasSuffix(".json") }
        precondition(!files.isEmpty)
        for file in files {
            let data = try Data(contentsOf:URL(fileURLWithPath:"Tests/Fixtures/"+file))
            try JSONDecoder().decode(Replay.self,from:data).run()
        }
        let transport = Sony()
        var probes = 0, closed = 0
        transport.connectedDevices = { probes += 1; return [] }
        transport.onClose = { closed += 1 }
        transport.updateRadio(.unauthorized)
        transport.retry()
        precondition(transport.denied && probes == 0 && !transport.listening)
        transport.updateRadio(.poweredOn)
        precondition(probes == 1 && !transport.denied)
        let beforeSleep = transport.generation
        transport.sleep(Notification(name:NSWorkspace.willSleepNotification))
        transport.updateRadio(.poweredOn)
        precondition(probes == 1 && transport.generation > beforeSleep)
        transport.wake(Notification(name:NSWorkspace.didWakeNotification))
        precondition(probes == 2)
        transport.suspend()
        transport.sleep(Notification(name:NSWorkspace.willSleepNotification))
        transport.wake(Notification(name:NSWorkspace.didWakeNotification))
        precondition(probes == 2 && transport.suspended)
        transport.retry()
        precondition(probes == 3 && !transport.suspended)
        let beforeDisconnect = closed
        transport.updateRadio(.poweredOff)
        precondition(closed == beforeDisconnect+1 && !transport.listening && transport.features.isEmpty)
        transport.retry()
        precondition(probes == 3 && transport.status == L("Bluetooth unavailable"))
        transport.stop()
        let profile = DeviceProfile.xm6
        precondition(DeviceProfile.choose(["unverified",nil]) == nil)
        precondition(DeviceProfile.choose([profile.model,profile.model]) == nil)
        precondition(DeviceProfile.choose([nil,profile.model]) == 1)
        var baseline: Set<Feature> = [.gestures, .statistics]
        if #available(macOS 14.2, *) { baseline.insert(.spatial) }
        precondition(profile.supported(sound:Sound(),playback:Playback(),power:PowerState(),sensor:nil,battery:nil) == baseline)
        var gate = ConnectionGate()
        precondition(!gate.canOpen && !gate.canSend(profile,connected:true))
        gate.poweredOn = true
        precondition(gate.canOpen && !gate.canSend(nil,connected:true))
        precondition(gate.canSend(profile,connected:true) && !gate.canSend(profile,connected:false))
        gate.sleeping = true
        precondition(!gate.canOpen && !gate.canSend(profile,connected:true))
        gate.sleeping = false
        precondition(gate.canOpen)
        gate.paused = true
        precondition(!gate.canOpen)
        gate.poweredOn = false
        gate.paused = false
        precondition(!gate.canOpen)
        for invalid in ["track","1.2.3/","00123","1..2","1.2.3\n","1.2.3.4"] {
            let data = Array(invalid.utf8)
            precondition(profile.adapter.firmware(from:Packet(kind:12,seq:1,body:[5,2,UInt8(data.count)]+data)) == nil)
        }
        let suite = "app.xmdial.tests."+UUID().uuidString
        let db = UserDefaults(suiteName:suite)!
        defer { db.removePersistentDomain(forName:suite) }
        let prefs = Preferences(db)
        let first = Preferences.key("first"), second = Preferences.key("second")
        var saved = UsageHistory()
        saved.sessions = [ListeningSession(start:Date().addingTimeInterval(-120),end:Date())]
        saved.record(seconds:2700,drop:3,off:false)
        let encoded = try PropertyListEncoder().encode(saved)
        let power = "offMinutes."+first
        prefs.migrateLegacy(["disableAutoPause":true,"disableResume":true,power:49,
                             "listening.v1":encoded,"arbitrary":"skip"])
        precondition(db.integer(forKey:power) == 49 && db.object(forKey:"arbitrary") == nil)
        let model = XMDialModel(preferences:prefs)
        precondition(model.usage.history.sessions.count == 1)
        model.selectPair(first)
        precondition(db.object(forKey:"listening.v1") == nil)
        precondition(!model.autoPause && !model.resume && model.usage.history.sessions.count == 1)
        precondition(model.usage.forecast(50).personalized)
        model.enabled = false
        model.resume = true
        model.selectPair(second)
        precondition(model.enabled && model.autoPause && model.resume && model.usage.history.sessions.isEmpty)
        precondition(!model.usage.forecast(50).personalized)
        prefs.migrateLegacy([power:2])
        model.selectPair(first)
        precondition(!model.enabled && model.resume && db.integer(forKey:power) == 49)
        let restarted = XMDialModel(preferences:prefs)
        precondition(restarted.usage.history.sessions.count == 1)
        let event = Record(time:Date(timeIntervalSince1970:0),action:.next,result:.relayed(.next))
        restarted.history = [event]
        let report = Report(restarted).text
        precondition(report.contains(event.action.title) && report.contains(event.detail))
        precondition(!report.contains(first) && !report.contains("1970") && !report.contains(event.id.uuidString))
        precondition(!report.contains(NSHomeDirectory()) && !report.contains("skip"))
        let data = Data("""
        [
          {"tag_name":"v0.7.1","draft":false,"prerelease":false},
          {"tag_name":"v0.10.0","draft":false,"prerelease":false},
          {"tag_name":"v9.0.0","draft":true,"prerelease":false},
          {"tag_name":"v2.0.0","draft":false,"prerelease":true},
          {"tag_name":"v1.2.3/extra","draft":false,"prerelease":false}
        ]
        """.utf8)
        let next = try Release.newer(data,current:"0.7.0")
        let same = try Release.newer(data,current:"0.10.0")
        precondition(next == "v0.10.0" && same == nil)
        let locales = ["en","hi","zh-Hans","zh-Hant","pt-BR","es"]
        for (locale,result) in ["zh-CN":"zh-Hans","zh-Hant-HK":"zh-Hant","zh-TW":"zh-Hant","zh-Hans-TW":"zh-Hans",
                              "pt-PT":"pt-BR","es-419":"es","hi_IN":"hi","pl":"en"] {
            precondition(I18n.resolve("system",preferred:[locale],available:locales) == result)
        }
        let options = I18n.languageOptions(["en","ru","Base","en","ru","system"])
        precondition(["system"] + options == ["system","en","ru"])
        precondition(I18n.resolve("system",preferred:["ru-LT"],available:["en","ru"]) == "ru")
        precondition(I18n.resolve("system",preferred:["lt-LT","ru"],available:["en","ru"]) == "en")
        precondition(I18n.resolve("ru",preferred:["en"],available:["en","ru"]) == "ru")
        print("Проверены профиль, события, запрет записи, доступ, сон, изоляция пар, миграция, диагностика и обновления.")
    }
}
