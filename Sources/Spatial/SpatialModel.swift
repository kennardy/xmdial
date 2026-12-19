import AppKit
import Combine

// Keep high-frequency heading changes local to the scene, out of the
// application list, menu navigation and settings controls.
final class HeadDirection: ObservableObject {
    @Published var yaw = 0
}

final class SpatialModel: ObservableObject {
    @Published private(set) var mode: Listening = .off
    @Published private(set) var state: Processing = .off
    @Published private(set) var scope: AudioScope = .system
    @Published private(set) var apps = [AudioApp]()
    @Published private(set) var selected = [String: AudioApp]()
    @Published private(set) var sensor: SensorState = .idle
    let direction = HeadDirection()
    let calibration = Calibration()
    @Published var width: Double = 0.31 { didSet { driver?.update(scene) } }

    private let motion = Motion()
    private var driver: SpatialDriver?
    private var clock: Timer?
    private var sleep: NSObjectProtocol?
    private var nextLook: TimeInterval = 0
    private var nextList: TimeInterval = 0
    private var retryDelay = 0.5
    private var now: TimeInterval { ProcessInfo.processInfo.systemUptime }
    var all: Bool { scope == .system }
    var choices: [AudioApp] {
        (apps + selected.values.filter { item in !apps.contains { $0.id == item.id } })
            .sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
    }
    var scene: SpatialScene {
        SpatialScene(mode: mode, width: width, pose: motion.pose)
    }
    var summary: String {
        switch state {
        case .off: return L("Off")
        case .starting: return L("Checking…")
        case .waiting: return L("Waiting")
        case .failed: return L("Check")
        case .active: return mode == .tracked && sensor == .streaming ? L("Head Tracked") : L("Fixed")
        }
    }
    var message: String? {
        switch state {
        case .failed(.output): return L("Select the XM6 stereo output, then enable Spatial Audio again.")
        case .failed(.capture): return L("Check system audio access in Privacy & Security, then try again.")
        case .failed(.render): return L("Spatial Audio stopped. Check the stereo output and try again.")
        case .waiting: return L("Select an app and start playback.")
        case .starting: return L("Checking…")
        case .active where mode == .tracked && sensor != .streaming:
            switch sensor {
            case .connecting, .waiting, .idle: return L("Connecting to the XM6 motion sensor…")
            case .ambiguous: return L("Fixed for now. Waiting for one XM6 motion sensor.")
            default: return L("No motion data yet. The scene stays fixed while XMDial retries.")
            }
        default: return nil
        }
    }

    init() {
        calibration.onUpdate = { [weak self] output, delay in self?.driver?.recalibrate(output, delay: delay) }
        sleep = NSWorkspace.shared.notificationCenter.addObserver(
            forName: NSWorkspace.willSleepNotification, object: nil, queue: .main
        ) { [weak self] _ in self?.disable() }
    }
    func reload() {
        let list = AudioApp.running
        if list != apps {
            apps = list
            driver?.refresh(list)
        }
    }
    func changeScope(all: Bool) {
        guard self.all != all else { return }
        scope = all ? .system : .apps(Set(selected.keys))
        if !all { reload() }
        if mode != .off { activate() }
    }
    func toggle(_ app: AudioApp) {
        if selected[app.id] != nil { selected.removeValue(forKey: app.id) }
        else { selected[app.id] = app }
        scope = .apps(Set(selected.keys))
        if mode != .off { activate() }
    }
    func change(_ target: Listening) {
        guard target != mode else { return }
        if target == .off { disable(); return }
        mode = target
        if driver == nil { activate() }
        else {
            syncMotion()
            driver?.update(scene)
        }
    }
    private func activate() {
        driver?.stop()
        driver = nil
        state = .starting
        guard #available(macOS 14.2, *), let output = StereoOutput.current else {
            disable(.failed(.output))
            return
        }
        if !all { reload() }
        syncMotion()
        driver = SpatialWorker(output: output, scope: scope, apps: apps, scene: scene) { [weak self] value in
            guard let self else { return }
            if case .failed = value { self.disable(value); return }
            self.state = value
            self.syncMotion()
        }
    }
    private var tracking: Bool {
        mode == .tracked && (state == .active || (state == .starting && (all || !selected.isEmpty)))
    }
    private func syncMotion() {
        clock?.invalidate()
        clock = nil
        if !tracking {
            motion.stop()
            sensor = .idle
            retryDelay = 0.5
            direction.yaw = 0
        }
        guard mode != .off && (tracking || !all) else { return }
        nextLook = 0
        let pulse = Timer(timeInterval: tracking ? 1.0/30 : 1, repeats: true) { [weak self] _ in self?.tick() }
        RunLoop.main.add(pulse, forMode: .common)
        clock = pulse
        tick()
    }
    private func tick() {
        if !all && now >= nextList { nextList = now + 1.5; reload() }
        guard tracking else { return }
        if !motion.busy && now >= nextLook {
            nextLook = now + retryDelay
            retryDelay = min(3, retryDelay * 2)
            motion.look(route: Route.current)
        }
        motion.poll()
        if sensor != motion.state {
            sensor = motion.state
            if sensor == .streaming { retryDelay = 0.5 }
            if sensor == .stale { nextLook = now + retryDelay }
        }
        let angle = Int((motion.pose?.yaw ?? 0).rounded())
        if angle != direction.yaw { direction.yaw = angle }
    }
    func center() {
        motion.center()
        tick()
    }
    func disable(_ result: Processing = .off) {
        calibration.cancel()
        guard mode != .off || driver != nil else { return }
        driver?.stop()
        driver = nil
        mode = .off
        state = result
        syncMotion()
    }
    func shutdown() {
        disable()
        if #available(macOS 14.2, *) { SpatialWorker.drain() }
        calibration.shutdown()
        motion.shutdown()
    }
    deinit {
        clock?.invalidate()
        if let sleep { NSWorkspace.shared.notificationCenter.removeObserver(sleep) }
        driver?.stop()
    }
}
