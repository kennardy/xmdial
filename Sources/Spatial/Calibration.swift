import AVFoundation
import Combine
import CoreAudio

extension StereoOutput {
    var calibration: OutputCalibration? {
        let transport = Route.property(id, kAudioDevicePropertyTransportType, UInt32(0))
        return OutputCalibration(uid: uid, rate: rate, classicBluetooth: transport == kAudioDeviceTransportTypeBluetooth)
    }
    var systemMilliseconds: Int? {
        var address = AudioObjectPropertyAddress(mSelector: kAudioDevicePropertyLatency,
            mScope: kAudioObjectPropertyScopeOutput, mElement: 0)
        var frames: UInt32 = 0
        var size = UInt32(MemoryLayout.size(ofValue: frames))
        guard AudioObjectGetPropertyData(id, &address, 0, nil, &size, &frames) == noErr,
              frames > 0, rate > 0 else { return nil }
        return Int((Double(frames) * 1000 / rate).rounded())
    }
}

// One instance per user action. The worker retains its storage until both I/O
// callbacks are detached. A cancelled job can never publish to the next job.
private final class ProbeJob: @unchecked Sendable {
    let probe = probeCreate()!
    func cancel() { probeCancel(probe) }
    deinit { probeDestroy(probe) }
}

final class Calibration: ObservableObject {
    enum Phase { case idle, permission, measuring, saved, denied, weak, unavailable }
    @Published private(set) var phase: Phase = .idle
    @Published private(set) var custom: Int?
    @Published private(set) var system: Int?
    @Published private(set) var supported = false
    private static let queue = DispatchQueue(label: "app.xmdial.acoustic", qos: .userInitiated)
    private var output: StereoOutput?
    private var setting: OutputCalibration?
    private var job: ProbeJob?
    private let defaults: UserDefaults
    var onUpdate: ((StereoOutput, Double?) -> Void)?
    var busy: Bool { job != nil }
    var value: Int? { custom ?? system }

    init(defaults: UserDefaults = .standard) { self.defaults = defaults }

    func refresh() {
        let current = StereoOutput.current
        if current != output {
            cancel()
            output = current
            setting = current?.calibration
            supported = setting != nil
            custom = setting?.milliseconds(in: defaults)
            system = current?.systemMilliseconds
        }
    }

    func adjust(_ ms: Int?) {
        guard !busy, let output, output == StereoOutput.current, let setting,
              setting.save(ms, in: defaults) else { refresh(); return }
        custom = ms
        phase = .idle
        onUpdate?(output, setting.seconds(in: defaults))
    }

    func start() {
        guard !busy else { return }
        refresh()
        guard let output, supported else { phase = .unavailable; return }
        let job = ProbeJob()
        self.job = job
        // Request permission only from the explicit measurement button.
        phase = .permission
        AVCaptureDevice.requestAccess(for: .audio) { [weak self, weak job] granted in
            DispatchQueue.main.async { [weak self, weak job] in
                guard let self, let job, self.job === job else { return }
                guard granted else { self.job = nil; self.phase = .denied; return }
                guard output == StereoOutput.current else { self.refresh(); return }
                self.phase = .measuring
                // XMDial is excluded from its own taps. These probes go straight
                // to the pinned XM6 output even during spatial playback.
                Self.queue.async { [weak self] in
                    let ms = Int(probeMeasure(job.probe, output.id, output.rate))
                    DispatchQueue.main.async { [weak self] in
                        guard let self, self.job === job else { return }
                        self.job = nil
                        guard output == StereoOutput.current else { self.refresh(); return }
                        guard ms > 0 else { self.phase = ms == 0 ? .weak : .unavailable; return }
                        self.adjust(ms)
                        if self.output == output && self.custom == ms { self.phase = .saved }
                    }
                }
            }
        }
    }
    func cancel() {
        job?.cancel()
        job = nil
        if phase != .idle { phase = .idle }
    }
    func shutdown() {
        cancel()
        Self.queue.sync {}
    }
    deinit { job?.cancel() }
}
