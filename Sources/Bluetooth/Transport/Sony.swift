import Foundation
import AppKit
import CoreBluetooth
import IOBluetooth

// Канал Sony для уже подключённого устройства. Здесь нет управления соединением Bluetooth Mac.
final class Sony: NSObject, CBCentralManagerDelegate, IOBluetoothRFCOMMChannelDelegate {
    private var central: CBCentralManager?
    private var device: IOBluetoothDevice?
    private var channel: IOBluetoothRFCOMMChannel?
    private var decoder = Decoder()
    private var nextSeq: UInt8 = 0
    private var lastSeq: UInt8?
    private var pending = [(UInt8,[UInt8])]()
    private var waiting = false, opening = false
    private var sentAt = Date.distantPast
    private var nextCheck = Date.distantPast
    private var gate = ConnectionGate()
    var suspended: Bool { gate.paused }
    private var sleeping: Bool { gate.sleeping }
    private(set) var profile: DeviceProfile?
    private(set) var unknown = false
    private(set) var firmware: String?
    private(set) var rssi: Int?
    private(set) var malformed = 0
    private(set) var timeouts = 0
    var denied: Bool { bluetoothState == .unauthorized }
    private(set) var bluetoothState: CBManagerState = .unknown
    var connectedDevices: () -> [IOBluetoothDevice] = {
        (IOBluetoothDevice.pairedDevices() as? [IOBluetoothDevice] ?? []).filter { $0.isConnected() }
    }
    var features: Set<Feature> {
        guard listening, let profile else { return [] }
        return profile.supported(sound:sound,playback:playback,power:power,sensor:sensor,battery:battery)
    }
    func inspect() {
        let signal = device.map { Int($0.rawRSSI()) }
        if let n = signal, (-126 ... -1).contains(n) { rssi = n } else { rssi = nil }
        if listening, idle, firmware == nil, profile?.adapter is XM6Protocol {
            request(12,XM6Protocol.firmwareQuery)
        }
        onState()
    }
    private(set) var power = PowerState()
    private var storageKey: String?
    private var now: TimeInterval { ProcessInfo.processInfo.systemUptime }
    private var idle: Bool { !waiting && pending.isEmpty && channel?.isOpen() == true }
    var canSetPower: Bool { listening && idle && power.hardware != nil && power.expected == nil && power.plan.sentAt == nil }
    var canPause: Bool { !listening || (idle && power.expected == nil && playback.expected == nil && sound.expected == nil) }
    private(set) var canRetryChannel = false
    private(set) var playback = Playback()
    private(set) var localAddress: String?
    var otherPlayer: Bool { playback.otherPlayer(localAddress) }
    var canPlayChange: Bool {
        listening && playback.expected == nil && sound.expected == nil && power.expected == nil &&
            channel?.isOpen() == true && pending.count <= 3
    }
    private var timer: Timer?
    private(set) var sound = Sound()
    private(set) var listening = false
    private(set) var generation = 0
    var status: String { L(statusKey) }
    private var statusKey = K("Looking for headphones")
    private(set) var battery: BatteryReading?
    var charge: Int? { battery?.level }
    private(set) var sensor: UInt8?
    private(set) var pauseEnabled: Bool?
    var onState: () -> Void = {}
    var onHeartbeat: () -> Void = {}
    var onAction: (Action) -> Void = { _ in }
    var onConnect: (String) -> Void = { _ in }
    var onClose: () -> Void = {}

    func start() {
        let notices = NSWorkspace.shared.notificationCenter
        notices.addObserver(self,selector:#selector(sleep),name:NSWorkspace.willSleepNotification,object:nil)
        notices.addObserver(self,selector:#selector(wake),name:NSWorkspace.didWakeNotification,object:nil)
        central = CBCentralManager(delegate: self, queue: .main, options:[CBCentralManagerOptionShowPowerAlertKey:false])
        timer = Timer.scheduledTimer(withTimeInterval: 2, repeats: true) { [weak self] _ in self?.check() }
        timer?.tolerance = 0.25
    }
    func centralManagerDidUpdateState(_ central: CBCentralManager) {
        updateRadio(central.state)
    }
    func updateRadio(_ state: CBManagerState) {
        bluetoothState = state
        gate.poweredOn = state == .poweredOn
        guard !suspended && !sleeping else { return }
        if state != .poweredOn {
            close(state == .unauthorized ? K("Bluetooth access denied") : K("Bluetooth unavailable"))
        } else { nextCheck = .distantPast; check() }
    }
    @objc func sleep(_ note: Notification) {
        gate.sleeping = true
        if !suspended { close(K("Mac going to sleep")) }
    }
    @objc func wake(_ note: Notification) {
        gate.sleeping = false
        if !suspended { updateRadio(central?.state ?? bluetoothState) }
    }
    func suspend() {
        guard canPause else { return }
        gate.paused = true
        close(K("Sony channel paused"))
    }
    func retry() {
        guard canPause else { return }
        gate.paused = false
        close(K("Checking again"))
        updateRadio(central?.state ?? bluetoothState)
    }
    func stop() {
        NSWorkspace.shared.notificationCenter.removeObserver(self)
        timer?.invalidate(); close(K("Stopped"))
    }
    private func check() {
        guard gate.canOpen, (central?.state ?? bluetoothState) == .poweredOn else { return }
        if let c = channel {
            if device?.isConnected() != true || (!opening && !c.isOpen()) ||
                ((opening || waiting) && Date().timeIntervalSince(sentAt) > 7) {
                if device?.isConnected() == true && (opening || waiting) {
                    timeouts += 1
                    close(K("Sony channel timed out"),retryable:true)
                } else { close(K("Sony channel closed"),retryable:true) }
            } else if listening {
                tickPower()
                onHeartbeat()
            }
            return
        }
        guard Date() >= nextCheck else { return }
        nextCheck = Date().addingTimeInterval(6)
        let devices = connectedDevices()
        canRetryChannel = false
        let names = devices.map { $0.name }
        guard let index = DeviceProfile.choose(names), let selected = DeviceProfile.match(names[index]) else {
            let multiple = names.contains { DeviceProfile.match($0) != nil }
            // Класс Audio/Video, без чтения адресов и открытия канала для неизвестной модели.
            let audio = devices.filter { (Int($0.classOfDevice) >> 8) & 31 == 4 }
            let previousStatus = statusKey
            unknown = !multiple && !audio.isEmpty
            profile = nil
            let passive = unknown && audio.count == 1 ? audio.first : nil
            if passive != device { rssi = nil }
            device = passive
            statusKey = multiple ? K("Multiple headphones connected") : unknown ? K("Diagnostics only") : K("Connect headphones")
            if statusKey != previousStatus { onState() }
            return
        }
        let d = devices[index]
        guard let addr = d.addressString, !addr.isEmpty else { return }
        unknown = false
        rssi = nil
        profile = selected
        let bytes = selected.adapter.service
        let uuid = bytes.withUnsafeBufferPointer { IOBluetoothSDPUUID(bytes:$0.baseAddress,length:$0.count) }
        var number: BluetoothRFCOMMChannelID = 0
        guard let service = d.getServiceRecord(for: uuid), service.getRFCOMMChannelID(&number) == 0,
              number > 0, d.isConnected() else { close(K("Sony channel unavailable"),retryable:true); return }
        device = d
        localAddress = IOBluetoothHostController.default()?.addressAsString()?.replacingOccurrences(of:"-",with:":").uppercased()
        opening = true; sentAt = Date()
        statusKey = K("Opening Sony channel"); onState()
        var c: IOBluetoothRFCOMMChannel?
        let r = d.openRFCOMMChannelAsync(&c, withChannelID: number, delegate: self)
        guard r == 0, let c else { close(K("Sony channel busy"),retryable:true); return }
        channel = c
        let key = "offMinutes." + Preferences.key(addr)
        storageKey = key
        power.load(minutes:UserDefaults.standard.integer(forKey:key))
        onConnect(addr)
        if c.isOpen() { begin(c) }
    }
    func rfcommChannelOpenComplete(_ c: IOBluetoothRFCOMMChannel, status r: IOReturn) {
        guard c == channel else { return }
        if r == 0 { begin(c) } else { close(K("Could not open Sony channel"),retryable:true) }
    }
    private func begin(_ c: IOBluetoothRFCOMMChannel) {
        guard opening, gate.canOpen, profile != nil else { return }
        opening = false
        let ticket = generation
        DispatchQueue.main.asyncAfter(deadline: .now()+0.65) { [weak self] in
            guard let self, self.generation == ticket else { return }
            self.pending = self.profile?.adapter.setup ?? []
            self.flush()
        }
    }
    func refreshCharge() {
        if features.contains(.battery) && idle && power.expected == nil { request(12,[0x22,0]) }
    }
    func refreshSources() {
        if canPlayChange && features.contains(.sources) { request(14,[0x36,2]) }
    }
    func change(_ action: PlaybackChange) {
        guard canPlayChange else { return }
        switch action {
        case .mode: guard features.contains(.modes) else { return }
        case .eq: guard features.contains(.equalizer) else { return }
        case .source: guard features.contains(.sources) else { return }
        }
        let packets = playback.begin(action)
        guard !packets.isEmpty else { return }
        let version = playback.revision, ticket = generation
        pending += packets
        onState()
        flush()
        if case .source = action {
            DispatchQueue.main.asyncAfter(deadline:.now()+1.4) { [weak self] in
                guard let self, self.generation == ticket, self.playback.revision == version,
                      self.playback.expected == action else { return }
                self.request(14,[0x36,2])
            }
        }
        DispatchQueue.main.asyncAfter(deadline:.now()+4) { [weak self] in
            guard let self, self.generation == ticket, self.playback.revision == version,
                  self.playback.expected == action else { return }
            self.playback.finish(K("No confirmation. Refresh the device status."))
            self.onState()
        }
    }
    func editPowerMinutes(_ text: String) {
        guard listening, power.hardware != nil, power.editMinutes(text,now:now) else { return }
        onState()
        guard power.draftMinutes != nil else { return }
        // Ввод переживает закрытие меню, но не переподключение наушников.
        let ticket = generation
        DispatchQueue.main.asyncAfter(deadline:.now() + PowerState.editDelay) { [weak self] in
            guard let self, self.generation == ticket, self.power.draft != nil else { return }
            self.syncPower()
        }
    }
    func finishPowerEdit() {
        guard power.draft != nil else { return }
        guard power.validDraft(sensor:sensor) != nil else {
            power.discardDraft()
            onState()
            return
        }
        syncPower(immediately:true)
    }
    func setPower(_ choice: HardwareOff) {
        guard features.contains(.power), canSetPower else { return }
        power.select(choice == .never ? .never : .standard,minutes:power.plan.minutes,sensor:sensor,now:now)
        saveMinutes()
        syncPower()
        onState()
    }
    private func saveMinutes() {
        guard let storageKey, power.hardware != nil else { return }
        let defaults = UserDefaults.standard
        if let n = power.remembered {
            if defaults.integer(forKey:storageKey) != n { defaults.set(n,forKey:storageKey) }
        } else { defaults.removeObject(forKey:storageKey) }
    }
    private func syncPower(immediately: Bool = false) {
        guard listening, idle else { return }
        let edited = power.saveDraft(sensor:sensor,now:now,immediately:immediately)
        if edited { saveMinutes() }
        defer { if edited { onState() } }
        guard let target = power.beginWrite(now:now) else { return }
        pending += [(12,target.write),(12,HardwareOff.read)]
        flush()
    }
    private func tickPower() {
        if let start = power.startedAt, now - start > 5 {
            close(K("No response. Checking power settings again."),retryable:true)
            return
        }
        guard power.error == nil, idle, power.expected == nil else { return }
        if power.plan.timedOut(at:now) {
            if power.needsRestore {
                power.cancel()
                syncPower()
            }
            power.stopAfterTimeout()
            onState(); return
        }
        syncPower()
        if idle && power.beginCheck(now:now) { request(14,[0xf2,0]) }
    }
    func apply(_ value: SoundSetting) {
        guard listening, sound.expected == nil, playback.expected == nil, channel?.isOpen() == true, pending.count <= 6 else { return }
        switch value {
        case .dsee: guard features.contains(.dsee) else { return }
        case .speech: guard features.contains(.speech) else { return }
        case .noise: guard features.contains(.noise), sensor != 4 else { return }
        }
        sound.error = nil
        sound.revision += 1
        let version = sound.revision, ticket = generation
        sound.expected = value
        pending += [(12,value.write), (12,value.query)]
        onState()
        flush()
        DispatchQueue.main.asyncAfter(deadline:.now()+2.8) { [weak self] in
            guard let self, self.generation == ticket, self.sound.revision == version, self.sound.expected != nil else {return}
            self.sound.expected = nil
            self.sound.error = K("No confirmation. Check the connection.")
            self.onState()
        }
    }
    private func request(_ kind: UInt8, _ body: [UInt8]) {
        if pending.count < 10 { pending.append((kind,body)); flush() }
    }
    private func flush() {
        guard !waiting, let c = channel, gate.canSend(profile,connected:c.isOpen()) else { return }
        if pending.isEmpty {
            if !listening { listening = true; statusKey = K("Headphones connected"); onState() }
            syncPower()
            return
        }
        let (kind, body) = pending.removeFirst()
        if kind == 12 && body == HardwareOff.read && power.expected != nil { power.readingBack = true }
        waiting = true; sentAt = Date()
        if !write(Packet(kind:kind, seq:nextSeq, body:body), to:c) { close(K("No response from Sony"),retryable:true) }
    }
    private func write(_ p: Packet, to c: IOBluetoothRFCOMMChannel) -> Bool {
        var bytes = p.bytes
        return bytes.withUnsafeMutableBytes { c.writeSync($0.baseAddress!,length:UInt16($0.count)) == 0 }
    }
    func rfcommChannelData(_ c: IOBluetoothRFCOMMChannel, data raw: UnsafeMutableRawPointer, length n: Int) {
        guard c == channel else { return }
        for b in UnsafeRawBufferPointer(start: raw, count: n) {
            guard channel == c else { return }
            if let p = decoder.push(b) { receive(p,c) }
            if decoder.rejected { malformed += 1 }
        }
    }
    private func receive(_ p: Packet, _ c: IOBluetoothRFCOMMChannel) {
        if p.kind == 1 {
            guard waiting, p.seq != nextSeq else { return }
            waiting = false; nextSeq = p.seq
            let ticket = generation
            DispatchQueue.main.asyncAfter(deadline: .now()+0.16) { [weak self] in
                if self?.generation == ticket { self?.flush() }
            }
            return
        }
        guard write(Packet(kind:1, seq:p.seq ^ 1, body:[]), to:c) else { close(K("No response from Sony"),retryable:true); return }
        guard lastSeq != p.seq else { return }
        lastSeq = p.seq
        let a = p.body
        guard a.count >= 2 else { return }
        if let value = profile?.adapter.firmware(from:p) { firmware = value }
        playback.receive(p)
        if p.kind == 12 {
            sound.process(a)
            if HardwareOff(reply:a) != nil {
                power.receive(a,sensor:sensor,now:now)
                saveMinutes()
            }
        }
        if let action = p.action, features.contains(.gestures) {
            if action == .remove || action == .wear {
                sensor = nil
                if action == .wear { power.cancel() }
                request(14,[0xf2,0])
            }
            onAction(action)
        } else if p.kind == 14 && [0xf3,0xf5].contains(a[0]) && a[1] == 0 && a.count >= 3 {
            sensor = a[2]
            if power.sensor(a[2],direct:a[0] == 0xf3,now:now,idle:idle && listening && !sleeping && !suspended) {
                // Только немедленная отправка. Не оставляем выключение в очереди.
                request(12,HardwareOff.switchOff)
            }
        } else if p.kind == 12, let reading = BatteryReading(a) {
            battery = reading
        } else if p.kind == 12 && [0xf7,0xf9].contains(a[0]) && a[1] == 1 && a.count >= 3 {
            pauseEnabled = a[2] == 0
        }
        syncPower()
        onState()
    }
    func rfcommChannelClosed(_ c: IOBluetoothRFCOMMChannel) {
        if c == channel { close(K("Sony channel closed"),retryable:true) }
    }
    private func close(_ message: String, retryable: Bool = false) {
        canRetryChannel = retryable
        let c = channel
        channel = nil
        generation += 1
        if let c, c.isOpen() && listening && !waiting {
            // Сначала возвращаем штатное выключение, если запрет был временным.
            let last: [UInt8] = power.needsRestore ? HardwareOff.standard.write : [0xc4,1,1]
            _ = write(Packet(kind:12,seq:nextSeq,body:last),to:c)
        }
        _ = c?.close()
        device = nil; profile = nil; firmware = nil; rssi = nil; unknown = false
        nextCheck = Date().addingTimeInterval(15)
        pending.removeAll(); nextSeq = 0; lastSeq = nil; decoder = Decoder()
        waiting = false; opening = false; listening = false
        sensor = nil; battery = nil; pauseEnabled = nil; sound = Sound()
        storageKey = nil; power = PowerState(); playback = Playback(); localAddress = nil
        statusKey = message
        onClose(); onState()
    }
}
