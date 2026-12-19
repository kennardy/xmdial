import Foundation
import ServiceManagement
@main struct Tests {
    static func main() throws {
        try releaseTests()
        try spatialTests()
        powerTests()
        loginTests()
        playbackTests()
        usageTests()
        var decoder = Decoder()
        func decode(_ stream: [UInt8]) -> [Packet] { stream.compactMap { decoder.push($0) } }
        let bytes = Packet(kind:12,seq:1,body:[60,61,62,0xC9,0xFF]).bytes
        precondition(decode(Array(bytes.prefix(4))).isEmpty)
        precondition(decode(Array(bytes.dropFirst(4))).first?.body == [60,61,62,0xC9,0xFF])
        var corrupt = bytes
        corrupt[2] ^= 1
        precondition(decode([62,1,1]+corrupt+bytes+bytes).count == 2)
        for action in [Action.tap,.next,.prev,.wear,.remove] {
            let utf = Array(action.rawValue.utf8)
            let p = Packet(kind:12,seq:0,body:[0xC9,1,UInt8(utf.count)] + utf + [0,0])
            precondition(decode(p.bytes).first?.action == action)
        }
        let op = Packet(kind:12,seq:1,body:[0xC9,1,0,6]+Array("opNext".utf8)+[0])
        precondition(op.action == nil)
        precondition(Packet(kind:12,seq:0,body:[0xc9,1,30,1,1]).action == nil)
        let t = Date()
        var g = GuardState()
        func when(_ seconds: Double) -> Date { t.addingTimeInterval(seconds) }
        func ask(_ a:Action, _ at:Double, _ sensor:UInt8 = 0, _ auto:Bool = true, _ resume:Bool = true) -> Media? {
            g.command(for:a,at:when(at),now:when(at+0.38),sensor:sensor,autoPause:auto,resume:resume)
        }
        precondition(ask(.tap,0)==nil)
        let reg = "Registering 'playback status changed' event"
        let change = "Sending final notification for playback state"
        let state = "[RemoteMediaInfoMac] playbackState is "
        g.ingest(reg,at: t)
        g.ingest(state+"1", at:t)
        g.ingest(change,at:when(1))
        precondition(ask(.next,1.05) == nil)
        g.ingest(reg,at:when(1.09))
        precondition(ask(.next,2) == nil)
        g.ingest(change, at:when(3))
        precondition(ask(.next,4) == .next && ask(.prev,5) == .prev && ask(.tap,6) == .toggle)
        precondition(ask(.remove,7,0) == nil && ask(.remove,7,4,false) == nil)
        precondition(ask(.remove,7,4) == .pause)
        g.sent(.pause,at:when(7.38))
        var saved = g
        precondition(ask(.wear,9) == nil)
        g = saved
        g.ingest(state+"2",at:when(7.4))
        saved = g
        precondition(ask(.wear,10) == .play && ask(.wear,11) == nil)
        g = saved
        precondition(ask(.wear,130) == nil)
        g = saved
        precondition(ask(.wear,9,0,true,false) == nil)
        g = saved
        g.ingest(state+"1",at:when(10))
        g.ingest(state+"2",at:when(11))
        precondition(ask(.wear,13)==nil)
        g.ingest("Received AVRCP Pause command",at:when(14))
        precondition(ask(.tap,14.1)==nil && ask(.prev,17)==nil)
        g.ingest("RemoteClient connect confirm",at:when(18))
        precondition(ask(.tap,20)==nil && g.playing==nil)
        var sound = Sound()
        let input: [UInt8] = [0x67,0x19,1,1,0,0,14,1,2]
        sound.process(input)
        var ambient = sound.noise!
        precondition(ambient.mode == .anc && !ambient.voice && ambient.adaptive)
        ambient.mode = .ambient
        ambient.voice = true
        ambient.level = 19
        let setting = SoundSetting.noise(ambient)
        precondition(setting.write == [0x68,0x19,1,1,1,1,19,1,2])
        sound.expected = setting
        sound.process([0x69,0x19,1,1,1,1,19,1,2])
        precondition(sound.expected != nil)
        sound.process(input)
        precondition(sound.error != nil && sound.expected == nil && sound.noise?.mode == .anc)
        sound.expected = setting
        sound.process([0x67,0x19,1,1,1,1,19,1,2])
        precondition(sound.error == nil && sound.expected == nil && sound.noise == ambient)
        ambient.mode = .off
        sound.expected = .noise(ambient)
        sound.process([0x67,0x19,1,0,0,1,19,1,2])
        precondition(sound.error == nil && sound.noise?.mode == .off)
        sound.process([0xf7,1,0])
        precondition(sound.speech == nil)
        sound.process([0xf7,12,1,1])
        sound.process([0xe7,1,1])
        precondition(sound.speech == false && sound.dsee == true)
        precondition(SoundSetting.speech(true).write == [0xf8,12,0,1] && SoundSetting.dsee(false).write == [0xe8,1,0])
        precondition(Noise([0x67,0x19,1,1,1,1,21,0,0]) == nil)
        print("Проверены режимы, запись параметров без сброса смежных настроек и ответ устройства.")
        print("Проверены пакеты, фильтрация дублей, автопауза, возобновление и смена сеанса.")
    }
}

extension Tests {
    static func powerTests() {
        for s in ["", "0", "-1", "1.5", "15x", "1441", "100000000000000000000"] {
            precondition(PowerPlan.parse(s) == nil)
        }
        precondition(PowerPlan.parse("1") == 1 && PowerPlan.parse("1440") == 1440)
        precondition(HardwareOff.never.write == [0x28,5,0x11,0])
        precondition(HardwareOff.standard.write == [0x28,5,0x10,0])
        precondition(HardwareOff.switchOff == [0x24,3,1])
        precondition(HardwareOff(reply:[0x27,5,0x12,0]) == nil)
        precondition(HardwareOff(reply:[0x29,5,0x11]) == nil)
        precondition(HardwareOff(reply:[0x27,4,0x11,0]) == nil)
        let normal: [UInt8] = [0x27,5,0x10,0]
        let never: [UInt8] = [0x27,5,0x11,0]
        var editor = PowerState()
        editor.receive(normal,sensor:4,now:0)
        editor.editMinutes("4",now:1)
        editor.editMinutes("45",now:1.8)
        precondition(!editor.saveDraft(sensor:4,now:2.1) && editor.plan.choice == .standard)
        precondition(editor.saveDraft(sensor:4,now:2.9) && editor.remembered == 45)
        let originalDeadline = editor.plan.deadline
        precondition(!editor.editMinutes("45",now:3))
        editor.editMinutes("4",now:3)
        editor.editMinutes("45",now:3)
        precondition(editor.saveDraft(sensor:4,now:3,immediately:true) && editor.plan.deadline == originalDeadline)

        // Снятые XM6: нажатие ∞ отменяет отложенную запись. Ни закрытие панели,
        // ни Return, ни опоздавший обработчик не возвращают старый таймер.
        editor.editMinutes("15",now:4)
        editor.select(.never,minutes:45,sensor:4,now:4.1)
        precondition(editor.beginWrite(now:4.1) == .never && !editor.unlimited)
        precondition(!editor.editMinutes("45",now:4.2) && !editor.editMinutes("15",now:4.3))
        editor.readingBack = true
        editor.receive(never,sensor:4,now:4.4)
        precondition(editor.minuteText.isEmpty && !editor.editMinutes("",now:4.4))
        precondition(editor.unlimited && editor.remembered == nil && editor.draft == nil)
        editor.select(.never,minutes:45,sensor:4,now:4.45)
        precondition(editor.unlimited && editor.beginWrite(now:4.45) == nil)
        precondition(!editor.saveDraft(sensor:4,now:4.5,immediately:true))
        precondition(!editor.saveDraft(sensor:4,now:6) && editor.beginWrite(now:6) == nil)
        precondition(!editor.beginCheck(now:1000) && editor.unlimited)
        for invalid in ["", "0", "1441", "3.1", "45x"] {
            editor.editMinutes("1",now:1001)
            editor.editMinutes(invalid,now:1001.1)
            precondition(!editor.saveDraft(sensor:4,now:1003) && editor.unlimited)
        }
        editor.editMinutes("120",now:1004)
        precondition(!editor.saveDraft(sensor:nil,now:1006))
        precondition(editor.saveDraft(sensor:0,now:1006) && editor.beginWrite(now:1006) == .standard)
        precondition(editor.remembered == nil)
        editor.readingBack = true
        editor.receive(normal,sensor:0,now:1007)
        precondition(editor.remembered == 120 && !editor.unlimited)
        editor.editMinutes("25",now:1008)
        editor.select(.standard,minutes:15,sensor:4,now:1008.1)
        precondition(!editor.saveDraft(sensor:4,now:1010) && editor.plan.choice == .standard)
        editor.editMinutes("25",now:1011)
        editor.receive([0x29,5,0x11,0],sensor:4,now:1011.2)
        precondition(!editor.saveDraft(sensor:4,now:1013) && editor.unlimited)
        editor.editMinutes("15",now:1014)
        precondition(editor.saveDraft(sensor:nil,now:1015) && editor.beginWrite(now:1015) == .standard)

        var p = PowerState()
        p.receive(normal,sensor:0,now:0)
        precondition(p.plan.choice == .standard && p.beginWrite(now:0) == nil)
        p.select(.never,minutes:60,sensor:0,now:1)
        precondition(p.beginWrite(now:1) == .never)
        p.receive([0x29,5,0x11,0],sensor:0,now:2)
        precondition(p.expected == .never && p.hardware == .standard)
        p.readingBack = true
        p.receive(normal,sensor:0,now:3)
        precondition(p.error != nil && p.beginWrite(now:4) == nil)
        p.select(.never,minutes:60,sensor:0,now:5)
        precondition(p.beginWrite(now:5) == .never)
        p.readingBack = true
        p.receive(never,sensor:4,now:6)
        precondition(p.error == nil && p.hardware == .never && !p.needsRestore)
        precondition(!p.sensor(4,direct:true,now:10,idle:true) && !p.beginCheck(now:86400))
        p.select(.timer,minutes:60,sensor:0,now:10)
        precondition(p.beginWrite(now:10) == .standard && p.remembered == nil)
        p.readingBack = true
        p.receive(normal,sensor:0,now:11)
        precondition(p.remembered == 60)
        precondition(!p.sensor(4,direct:true,now:20,idle:true))
        precondition(!p.sensor(4,direct:false,now:50,idle:true))
        precondition(p.plan.deadline == 3620 && !p.beginCheck(now:499))
        precondition(p.beginCheck(now:500))
        precondition(!p.sensor(4,direct:false,now:500.01,idle:true) && p.beginWrite(now:500.02) == nil)
        precondition(!p.sensor(4,direct:true,now:500.1,idle:true))
        precondition(p.beginWrite(now:500.1) == .never && p.needsRestore)
        p.readingBack = true
        p.receive(never,sensor:4,now:501)
        var worn = p
        for reading: UInt8 in [0,1,2,3,255] {
            worn = p
            precondition(!worn.sensor(reading,direct:false,now:530,idle:true))
            precondition(worn.plan.deadline == nil && worn.beginWrite(now:530) == .standard)
        }
        precondition(!p.beginCheck(now:3619) && p.beginCheck(now:3620))
        precondition(!p.sensor(4,direct:true,now:3620.1,idle:true))
        precondition(p.beginWrite(now:3620.1) == .standard)
        precondition(!p.beginCheck(now:3622))
        p.readingBack = true
        p.receive(normal,sensor:4,now:3622.1)
        precondition(!p.needsRestore && p.beginCheck(now:3623))
        var cancelled = p
        cancelled.cancel()
        precondition(!cancelled.sensor(4,direct:true,now:3623.1,idle:true))
        var stale = p
        precondition(!stale.sensor(4,direct:true,now:3627,idle:true))
        var busy = p
        precondition(!busy.sensor(4,direct:true,now:3623.1,idle:false))
        precondition(p.sensor(4,direct:true,now:3623.1,idle:true))
        precondition(!p.sensor(4,direct:true,now:3623.2,idle:true) && !p.beginCheck(now:3640))
        var short = PowerState()
        short.load(minutes:1)
        short.receive(normal,sensor:4,now:0)
        precondition(short.plan.deadline == 60 && short.beginWrite(now:1) == nil)
        precondition(short.beginCheck(now:60) && !short.beginCheck(now:61))
        precondition(short.beginCheck(now:64) && short.beginCheck(now:68) && short.plan.timedOut(at:72))
        short.stopAfterTimeout()
        precondition(!short.beginCheck(now:80))
        short.select(.timer,minutes:15,sensor:4,now:82)
        precondition(short.plan.choice == .standard && short.remembered == nil && short.plan.deadline == nil)
        var reconnect = PowerState()
        reconnect.load(minutes:120)
        reconnect.receive(never,sensor:0,now:0)
        precondition(reconnect.plan.deadline == nil && reconnect.beginWrite(now:0) == .standard)
        reconnect.readingBack = true
        reconnect.receive(normal,sensor:0,now:1)
        reconnect.select(.timer,minutes:120,sensor:4,now:2)
        precondition(reconnect.beginCheck(now:2))
        reconnect.receive([0x29,5,0x11,0],sensor:4,now:3)
        precondition(reconnect.plan.choice == .never && reconnect.remembered == nil)
        print("Проверены таймер, ∞, повторное надевание, ответы датчика и отмена при сбое.")
    }

    static func loginTests() {
        final class FakeLogin: LoginService {
            var status: SMAppService.Status = .notRegistered
            var next: SMAppService.Status = .requiresApproval
            var changes = 0
            func register() throws {
                changes += 1
                if next == .notFound { throw CocoaError(.fileNoSuchFile) }
                status = next
            }
            func unregister() { changes += 1; status = .notRegistered }
        }
        let service = FakeLogin()
        var login = LoginItem(service:service)
        login.refresh()
        precondition(service.changes == 0)
        login.set(true)
        precondition(login.status == .requiresApproval && service.changes == 1)
        login.set(true)
        precondition(service.changes == 1)
        service.status = .enabled
        login.refresh()
        precondition(login.status == .enabled && !login.failed)
        login.set(false)
        precondition(login.status == .notRegistered && service.changes == 2)
        service.next = .notFound
        login.set(true)
        precondition(login.status != .enabled && login.failed)
        service.next = .enabled
        login.set(true)
        precondition(login.status == .enabled && !login.failed)
        print("Проверены согласование автозапуска с macOS и отказ регистрации на имитации системной службы.")
    }
}

extension Tests {
    static func playbackTests() {
        var p = Playback()
        func receive(_ a:[UInt8], kind:UInt8 = 12) {
            p.receive(Packet(kind:kind,seq:0,body:a))
        }
        let cap:[UInt8] = [0x51,4,10,13,9,0,0,0x30,0,0x31,0,0x32,0,0x33,0,0x20,0,0xa0,0,0xa1,0,0xa2,0]
        let custom:[UInt8] = [0x57,4,0xa0,10,10,10,8,7,7,7,7,8,8,9]
        for n in 0..<cap.count { precondition(Preset.supported(Array(cap.prefix(n))) == nil) }
        for n in 0..<custom.count { precondition(Equalizer(reply:Array(custom.prefix(n))) == nil) }
        precondition(Equalizer(reply:Array(custom.dropLast())+[13]) == nil)
        precondition(p.begin(.eq(.heavy,nil)).isEmpty)
        receive(cap); receive(custom)
        precondition(p.presets == Preset.allCases && p.eq?.preset == .custom)
        let curve = p.eq!.curve!
        precondition(curve.values == [4,4,2,1,1,1,1,2,2,3])
        precondition(curve.changingBass(to:6).values == [6,6,3,1,1,1,1,2,2,3])
        precondition(curve.changingBass(to:-6).values == [-6,-6,-3,1,1,1,1,2,2,3])
        precondition(curve.changing(7,to:30).values[7] == 6 && curve.changing(5,to:-18).values[5] == -6)
        var draft = EqualizerDraft()
        let current = p.eq!
        draft.setBass(5,from:current)
        precondition(draft.write(for:p) == .eq(.custom,curve.changingBass(to:5)))
        draft.setBass(4,from:current)
        precondition(!draft.pending && draft.write(for:p) == nil)
        let changed = curve.changing(8,to:-2)
        draft.edit(changed,from:current)
        draft.setBass(6,from:current)
        draft.setBass(4,from:current)
        precondition(draft.curve == changed && draft.pending)
        draft.edit(curve,from:current)
        precondition(!draft.pending)
        var heavy = custom
        heavy[2] = Preset.heavy.rawValue
        receive(heavy)
        let factory = p.eq!
        precondition(draft.write(for:p) == nil)
        draft.edit(.flat,from:factory)
        precondition(draft.pending && draft.write(for:p) == nil)
        draft.edit(curve,from:factory)
        draft.choose(.clear,from:factory)
        precondition(!draft.pending)
        draft.choose(.two,from:factory)
        precondition(draft.write(for:p) == .eq(.two,curve))
        draft.setBass(5,from:factory)
        draft.setBass(4,from:factory)
        precondition(draft.write(for:p) == .eq(.two,curve))
        receive(custom)
        precondition(p.begin(.eq(.clear,curve)).isEmpty)
        let eqPackets = p.begin(.eq(.custom,curve))
        precondition(eqPackets.map{$0.1} == [[0x58]+custom.dropFirst(),[0x56,4]])
        receive([0x59]+custom.dropFirst())
        precondition(p.expected != nil && p.begin(.eq(.one,nil)).isEmpty)
        receive(custom)
        precondition(p.error == nil && p.expected == nil)
        precondition(p.begin(.eq(.off,nil)).first?.1 == [0x58,4,0,0])
        receive(custom)
        precondition(p.error != nil && p.eq?.curve == curve)
        receive([0xe7,9,1,0])
        precondition(p.begin(.mode(.bgm,.lounge)).isEmpty)
        receive([0xe7,4,0])
        let modes = p.begin(.mode(.bgm,.lounge)).map{$0.1}
        precondition(modes.prefix(2) == [[0xe8,4,1],[0xe8,9,0,1]])
        // Во время переключения сначала приходит отключение Cinema, затем
        // BGM со старой комнатой. На экране уже должен оставаться выбор пользователя.
        receive([0xe9,4,1])
        precondition(p.acoustic.mode == .standard && p.displayedMode == (.bgm,.lounge))
        receive([0xe9,9,0,0])
        precondition(p.displayedMode == (.bgm,.lounge))
        receive([0xe9,9,0,1]); receive([0xe7,4,1])
        precondition(p.expected != nil)
        receive([0xe7,9,0,1])
        precondition(p.expected == nil && p.error == nil && p.acoustic.mode == .bgm && p.acoustic.room == .lounge)
        precondition(p.begin(.mode(.bgm,.cafe)).first?.1 == [0xe8,9,0,2])
        receive([0xe7,9,0,1]); receive([0xe7,4,1])
        precondition(p.error != nil && p.acoustic.room == .lounge && p.displayedMode == (.bgm,.lounge))
        precondition(p.begin(.mode(.cinema,.room)).prefix(2).map{$0.1} == [[0xe8,9,1,1],[0xe8,4,0]])
        receive([0xe9,9,1,1])
        precondition(p.displayedMode.0 == .cinema)
        receive([0xe7,4,0]); receive([0xe7,9,1,1])
        precondition(p.expected == nil && p.error == nil && p.acoustic.mode == .cinema)

        func address(_ n: Int) -> String {
            (0..<6).map { String(format:"%02x",2*n + $0) }.joined(separator:":")
        }
        let mac = address(1), phone = address(2)
        func row(_ address:String,_ status:UInt8,_ major:UInt8,_ name:String) -> [UInt8] {
            return Array(address.utf8) + [status,0,major,0,UInt8(name.utf8.count)] + Array(name.utf8)
        }
        let computer = row(mac,1,1,"Компьютер")
        let mobile = row(phone,2,2,"Телефон")
        let offline = row(address(3),0,2,"Планшет")
        let data:[UInt8] = [0x37,2,3] + computer + offline + mobile + [2]
        for n in 0..<data.count { precondition(Source.connected(Array(data.prefix(n))) == nil) }
        var invalid = data
        invalid[5] = 65
        precondition(Source.connected(invalid) == nil)
        precondition(Source.connected(data+[0]) == nil)
        receive(data)
        precondition(p.sources == nil)
        receive(data,kind:14)
        precondition(p.sources?.map{$0.name} == ["Компьютер","Телефон"])
        precondition(p.otherPlayer(mac) && !p.otherPlayer(phone) && p.otherPlayer(nil))
        precondition(p.begin(.source(phone)).isEmpty && p.begin(.source(address(3))).isEmpty)
        let request = p.begin(.source(mac))
        precondition(request.first?.0 == 14 && request.first?.1 == [0x3c,1]+Array(mac.utf8))
        var decode = Decoder()
        let frame = Packet(kind:14,seq:1,body:request[0].1)
        precondition(frame.bytes.compactMap({decode.push($0)}).first?.body == frame.body)
        receive(data,kind:14)
        precondition(p.expected == .source(mac))
        receive([0x39,2,2]+computer+mobile+[1],kind:14)
        precondition(p.expected == nil && !p.otherPlayer(mac.replacingOccurrences(of:":",with:"-").uppercased()))
        _ = p.begin(.source(phone))
        receive([0x3d,1,2]+Array(phone.utf8),kind:14)
        precondition(p.error != nil && p.expected == nil)
        receive([0x37,2,1]+computer+[1],kind:14)
        precondition(p.sources?.count == 1 && p.begin(.source(phone)).isEmpty && !p.otherPlayer(nil))
        print("Проверены десять полос EQ, выбор профилей, BGM, Cinema, Multipoint и смена источника.")
    }
    static func usageTests() {
        let reply = BatteryReading([0x23,0,62,0])
        precondition(reply?.level == 62 && reply?.charging == false)
        precondition(BatteryReading([0x25,0,62,1])?.charging == true)
        precondition(BatteryReading([0x25,0,62,2])?.charging == nil)
        for bytes: [UInt8] in [[0x13,0,0,1],[0x23,1,80,0],[0x23,0,255,1],[0x25,0,50]] {
            precondition(BatteryReading(bytes) == nil)
        }
        var cal = Calendar(identifier:.gregorian)
        cal.timeZone = TimeZone(identifier:"Europe/Vilnius")!
        let midnight = cal.date(from:DateComponents(year:2026,month:12,day:17))!
        func date(_ seconds: Double) -> Date { midnight.addingTimeInterval(seconds) }
        var usage = Usage()
        @discardableResult
        func sample(_ seconds: Double, _ play: Bool, level: Int? = 62,
                    charging: Bool? = false, off: Bool? = false) -> Bool {
            usage.observe(playing:play,level:level,charging:charging,noiseOff:off,now:date(seconds),calendar:cal)
        }
        precondition(!sample(-30,false) && usage.history.sessions.isEmpty)
        sample(-20,true)
        sample(0,true)
        sample(0,true)
        precondition(sample(40,false))
        sample(60,true)
        sample(70,false,level:nil,charging:nil,off:nil)
        precondition(usage.history.sessions.count == 2 && !usage.active)
        let summary = ListeningSummary(usage.history.sessions,now:date(70),calendar:cal)
        precondition(summary.today == 50 && summary.week == 70 && summary.month == 70 && summary.days[5].seconds == 20)
        // После сна или перезапуска не засчитываем промежуток с неизвестным статусом.
        sample(100,true)
        sample(120,true)
        sample(1000,true)
        sample(1015,false)
        precondition(usage.history.sessions.suffix(2).map(\.duration) == [20,15])
        sample(1100,true)
        precondition(sample(1160,true))
        let encoded = try! PropertyListEncoder().encode(usage.history)
        usage = Usage(history:try! PropertyListDecoder().decode(UsageHistory.self,from:encoded))
        precondition(!usage.active)
        sample(1400,true)
        sample(1430,false)
        precondition(usage.history.sessions.suffix(2).map(\.duration) == [60,30])
        sample(31*86400,false)
        precondition(usage.history.sessions.isEmpty)

        // Границы считаются по местным датам, в том числе в короткие дни.
        let spring = cal.date(from:DateComponents(year:2026,month:3,day:30))!
        func daysBack(_ n: Int) -> Date { cal.date(byAdding:.day,value:-n,to:spring)! }
        let sessions = [ListeningSession(start:daysBack(30),end:daysBack(29).addingTimeInterval(30)),
                        ListeningSession(start:daysBack(6).addingTimeInterval(-90),end:daysBack(6).addingTimeInterval(60)),
                        ListeningSession(start:daysBack(1),end:spring.addingTimeInterval(60))]
        let dst = ListeningSummary(sessions,now:spring.addingTimeInterval(60),calendar:cal)
        precondition(dst.today == 60 && dst.days[5].seconds == 23*3600)
        precondition(dst.week == 23*3600+120 && dst.month == dst.week+120)

        // Первая неполная ступень, одинаковые ответы, отдельные профили и зарядка.
        usage = Usage()
        precondition(!usage.forecast(62).personalized && usage.forecast(100).seconds == 30*3600)
        sample(0,true,level:63)
        for minute in 1...31 { sample(Double(minute*60),true,level:62 - (minute-1)/15) }
        precondition(!usage.forecast(60).personalized)
        for minute in 32...46 { sample(Double(minute*60),true,level:62 - (minute-1)/15) }
        precondition(usage.forecast(59).personalized && usage.forecast(59).seconds == 59*900)
        sample(2800,true,level:59,off:true)
        precondition(!usage.forecast(59).personalized && usage.forecast(59).seconds == 59*1440)
        sample(2810,false,level:59,off:nil)
        precondition(usage.forecast(59).seconds == 59*1440)
        sample(2815,true,level:59)
        let saved = try! PropertyListDecoder().decode(UsageHistory.self,from:PropertyListEncoder().encode(usage.history))
        precondition(Usage(history:saved).forecast(50).seconds == 50*900)
        usage = Usage()
        sample(0,true,level:80)
        sample(60,true,level:79)
        for minute in 2...12 { sample(Double(minute*60),true,level:79,charging:minute == 5) }
        sample(750,true,level:76)
        precondition(!usage.forecast(76).personalized)
        for minute in 13...25 { sample(Double(minute*60),true,level:minute == 15 ? 80 : 76) }
        sample(1550,false,level:73)
        precondition(!usage.forecast(73).personalized)
        print("Проверены сессии, паузы, сон, смена дня, переход на летнее время, хранение и прогноз заряда.")
    }
}
