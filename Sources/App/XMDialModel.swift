import AppKit
import SwiftUI

enum GestureResult {
    case waiting, skipped, failed, native, relayed(Media)
    var text: String {
        switch self {
        case .waiting: return L("Checking…")
        case .skipped: return L("No command sent")
        case .failed: return L("Command failed")
        case .native: return L("Via macOS")
        case .relayed(let command): return "XMDial · " + command.title
        }
    }
}

struct Record: Identifiable {
    let id = UUID()
    let time: Date
    let action: Action
    var result: GestureResult
    var detail: String { result.text }
}

final class XMDialModel: ObservableObject {
    let sony = Sony()
    let monitor = Monitor()
    let spatial = SpatialModel()
    private let preferences: Preferences
    private var pair: String?
    private var store: UsageStore
    private(set) var usage: Usage
    private var lastRefresh = Date.distantPast
    init(preferences: Preferences = Preferences()) {
        self.preferences = preferences
        let last = preferences.defaults.string(forKey:"lastPair")
        pair = last
        store = UsageStore(preferences.defaults,pair:last)
        usage = Usage(history:store.load())
    }
    func selectPair(_ key: String) {
        preferences.select(key)
        if pair != key {
            pair = key
            store = UsageStore(preferences.defaults,pair:key)
            usage = Usage(history:store.load())
        }
        history.removeAll()
        enabled = preferences.flag("disableGestures",pair:key)
        autoPause = preferences.flag("disableAutoPause",pair:key)
        resume = preferences.flag("disableResume",pair:key)
    }
    @Published var equalizer = EqualizerDraft()
    private var savingEQ: PlaybackChange?

    func saveEqualizer() {
        guard sony.canPlayChange, let write = equalizer.write(for:sony.playback) else { return }
        sony.change(write)
        if sony.playback.expected == write { savingEQ = write }
    }

    @Published var history: [Record] = []
    @Published var route = false
    @Published var enabled = true {
        didSet { preferences.set(enabled,name:"disableGestures",pair:pair); if !enabled { monitor.state.pausedByUs = nil }; refresh() }
    }
    @Published var autoPause = true {
        didSet {
            preferences.set(autoPause,name:"disableAutoPause",pair:pair)
            if !autoPause { monitor.state.pausedByUs = nil }
        }
    }
    @Published var resume = true {
        didSet {
            preferences.set(resume,name:"disableResume",pair:pair)
            if !resume { monitor.state.pausedByUs = nil }
        }
    }
    private var lastAction: Action?
    private var lastTime = Date.distantPast
    private var lastStatus = ""
    private let diagnostics = CommandLine.arguments.contains("--diagnostics")
    private func debug(_ s: String) {
        if diagnostics {
            FileHandle.standardOutput.write(Data(("\(Date()) \(s)\n").utf8))
        }
    }
    var mode: String {
        if !enabled { return L("Gesture helper off") }
        if !sony.listening { return sony.status }
        if sony.otherPlayer { return L("Mac controls paused") }
        if !route { return L("Waiting for stereo output") }
        if Mac.send == nil { return L("Controls unavailable") }
        if monitor.stream == nil { return L("No data from macOS") }
        if !monitor.ready { return L("Checking controls") }
        if monitor.state.missing(Date()) { return L("Gestures via XMDial") }
        if monitor.state.subscribed { return L("Native controls") }
        return L("Waiting for the player")
    }
    var reason: String {
        if !enabled { return L("Actions appear in history. XMDial is not controlling playback.") }
        if !sony.listening {
            if sony.denied { return L("Allow Bluetooth for XMDial in Privacy & Security.") }
            return L("Connect your headphones and close any other apps using the Sony channel.")
        }
        if sony.otherPlayer { return L("Select this Mac under Sources.") }
        if !route { return L("Choose your headphones as the audio output. Controls pause during calls.") }
        if monitor.stream == nil || Mac.send == nil { return L("Commands are paused. Check the connection and try again.") }
        if !monitor.ready { return L("Comparing Bluetooth events with the player state.") }
        if monitor.state.missing(Date()) { return L("The Mac missed the player commands. XMDial is using the Sony channel.") }
        if monitor.state.subscribed { return L("The Mac receives headphone events. XMDial checks for duplicates.") }
        return L("Play music on this Mac to check the connection.")
    }
    var active: Bool { enabled && sony.features.contains(.gestures) && route && !sony.otherPlayer && sony.playback.expected?.isSource != true && monitor.ready && Mac.send != nil }
    var worn: String {
        guard sony.listening else { return L("Unavailable") }
        switch sony.sensor {
        case 0: return L("Worn")
        case 4: return L("Off head")
        case 2,3: return L("One earcup off")
        default: return L("Checking sensor")
        }
    }
    func start() {
        sony.onConnect = { [weak self] addr in
            self?.selectPair(Preferences.key(addr))
            self?.monitor.start(addr)
        }
        sony.onClose = { [weak self] in
            self?.spatial.disable()
            self?.monitor.stop()
            self?.savingEQ = nil
            self?.equalizer = EqualizerDraft()
        }
        sony.onState = { [weak self] in self?.refresh() }
        sony.onHeartbeat = { [weak self] in
            guard let self, self.monitor.state.playing == true, self.sony.sensor == 0,
                  abs(self.lastRefresh.timeIntervalSinceNow) >= 10 else { return }
            self.refresh()
        }
        sony.onAction = { [weak self] a in self?.handle(a) }
        monitor.update = { [weak self] in
            self?.refresh()
            if self?.monitor.state.pendingSince != nil {
                DispatchQueue.main.asyncAfter(deadline: .now()+0.75) { [weak self] in self?.refresh() }
            }
        }
        sony.start()
    }
    func refresh() {
        if case let .eq(slot,curve) = savingEQ, sony.playback.expected == nil {
            savingEQ = nil
            if sony.playback.error == nil, sony.playback.eq?.preset == slot, sony.playback.eq?.curve == curve {
                equalizer = EqualizerDraft()
            }
        }
        if sony.otherPlayer || sony.playback.expected?.isSource == true { monitor.state.pausedByUs = nil }
        let onHeadset = sony.listening && Mac.using(sony.profile)
        if !onHeadset || sony.otherPlayer { spatial.disable() }
        if route != onHeadset {
            route = onHeadset
            monitor.state.pausedByUs = nil
        }
        lastRefresh = Date()
        let wornNow = sony.listening && sony.sensor == 0
        let playing = sony.features.contains(.statistics) && wornNow && route && !sony.otherPlayer && sony.playback.expected?.isSource != true &&
            monitor.ready && monitor.stream?.isRunning == true && monitor.state.playing == true
        let noiseOff = wornNow ? sony.sound.noise.map { $0.mode == .off } : nil
        if usage.observe(playing:playing,level:sony.charge,charging:sony.battery?.charging,noiseOff:noiseOff,now:lastRefresh) {
            store.save(usage.history)
        }
        objectWillChange.send()
        guard diagnostics else { return }
        let p = sony.playback
        let status = "power=\(String(describing:sony.power.hardware)) • \(mode) • \(worn) • \(sony.charge ?? -1) • pause=\(String(describing:sony.pauseEnabled)) • play=\(String(describing:monitor.state.playing)) • mode=\(p.modesReady ? p.acoustic.mode.rawValue : "—") room=\(p.acoustic.room.rawValue) • EQ=\(p.eq?.preset?.title ?? "—") \(p.eq?.curve?.values ?? []) • sources=\(p.sources?.count ?? 0) • \(p.error ?? "")"
        if status != lastStatus {
            debug(status)
            lastStatus = status
        }
    }
    func handle(_ action: Action) {
        let now = Date()
        if lastAction == action && now.timeIntervalSince(lastTime) < 0.30 { return }
        lastAction = action; lastTime = now
        let record = Record(time:now,action:action,result:.waiting)
        history = [record] + history.prefix(2)
        let generation = sony.generation
        let allow = enabled && active
        debug("Sony \(action.rawValue)")
        DispatchQueue.main.asyncAfter(deadline:.now()+0.38) { [weak self] in
            guard let self else { return }
            self.refresh()
            let result: GestureResult
            if !allow || !self.active || self.sony.generation != generation || self.monitor.stream?.isRunning != true {
                result = .skipped
            } else if let cmd = self.monitor.state.command(for: action, at: now, now: Date(), sensor: self.sony.sensor,
                        autoPause: self.autoPause && self.sony.pauseEnabled == true, resume: self.resume) {
                if Mac.send?(cmd.rawValue, nil) == true {
                    self.monitor.state.sent(cmd,at:Date())
                    result = .relayed(cmd)
                } else { result = .failed }
            } else if now.timeIntervalSince(self.monitor.state.nativeAt) <= 0.8 { result = .native }
            else { result = .skipped }
            if let i = self.history.firstIndex(where: { $0.id == record.id }) { self.history[i].result = result }
            self.debug("\(action.rawValue) — \(result.text)")
        }
    }
}
