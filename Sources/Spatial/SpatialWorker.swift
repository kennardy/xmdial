import Foundation

enum Processing: Equatable {
    case off, starting, waiting, active, failed(SpatialFailure)
}

protocol SpatialDriver: AnyObject {
    func update(_ scene: SpatialScene)
    func recalibrate(_ output: StereoOutput, delay: Double?)
    func refresh(_ apps: [AudioApp])
    func stop()
}

// Keep creation, permission prompts, process discovery and teardown off the UI
// and the render threads. One queue serializes replacements across scope changes.
@available(macOS 14.2, *)
final class SpatialWorker: SpatialDriver {
    private static let queue = DispatchQueue(label: "app.xmdial.spatial.routing", qos: .userInitiated)
    private let timer = DispatchSource.makeTimerSource(queue: queue)
    private let lock = NSLock()
    private var cancelled = false
    private var stopped: Bool { lock.withLock { cancelled } }
    private let output: StereoOutput
    private let scope: AudioScope
    private var apps: [AudioApp]
    private var scene: SpatialScene
    private var session: SpatialSession?
    private let notify: (Processing) -> Void
    private var state: Processing = .starting
    private var nextScan: TimeInterval = 0

    init(output: StereoOutput, scope: AudioScope, apps: [AudioApp], scene: SpatialScene,
         notify: @escaping (Processing) -> Void) {
        self.output = output
        self.scope = scope
        self.apps = apps
        self.scene = scene
        self.notify = notify
        timer.schedule(deadline: .now(), repeating: .milliseconds(250), leeway: .milliseconds(30))
        timer.setEventHandler { [weak self] in self?.pulse() }
        timer.resume()
    }

    func refresh(_ apps: [AudioApp]) {
        Self.queue.async { [weak self] in
            self?.apps = apps
            self?.nextScan = 0
        }
    }
    func recalibrate(_ output: StereoOutput, delay: Double?) {
        Self.queue.async { [weak self] in
            guard let self, !self.stopped, self.output == output, let renderer = self.session?.renderer else { return }
            renderer.measuredDelay = delay
            renderer.set(self.scene)
        }
    }
    func update(_ scene: SpatialScene) {
        Self.queue.async { [weak self] in
            guard let self, !self.stopped else { return }
            self.scene = scene
            self.session?.renderer.set(scene)
        }
    }
    private func publish(_ value: Processing) {
        guard state != value else { return }
        state = value
        DispatchQueue.main.async { [weak self] in
            guard let self, !self.stopped else { return }
            self.notify(value)
        }
    }
    private func pulse() {
        guard !stopped else { return }
        do {
            guard output == StereoOutput.current else { throw SpatialFailure.output }
            try session?.check()
            let now = ProcessInfo.processInfo.systemUptime
            guard now >= nextScan else { return }
            nextScan = now + 1
            // The engine must be registered with Core Audio before resolving
            // the exclusion list. System taps follow new processes themselves.
            if case let .apps(ids) = scope, ids.isEmpty {
                publish(.waiting)
                return
            }
            if case .system = scope {
                if session != nil { return }
                session = try SpatialSession(output: output, scene: scene)
            }
            let targets = try TapTargets.resolve(scope, processes: AudioProcess.list(), apps: apps)
            guard !stopped else { return }
            if targets == .waiting {
                releaseSession()
                publish(.waiting)
                return
            }
            if session?.targets == targets { return }
            if session?.targets != .waiting { releaseSession() }
            if session == nil { session = try SpatialSession(output: output, scene: scene) }
            guard !stopped else { return }
            try session?.connect(targets, cancelled: { self.stopped })
            guard !stopped else { releaseSession(); return }
            publish(.active)
        } catch {
            timer.cancel()
            releaseSession()
            publish(.failed(error as? SpatialFailure ?? .render))
        }
    }
    private func releaseSession() {
        session?.stop()
        session = nil
    }
    func stop() {
        lock.withLock { cancelled = true }
        timer.cancel()
        Self.queue.async { self.releaseSession() }
    }
    static func drain() { queue.sync {} }
}
