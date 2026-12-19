import CoreAudio
import Foundation

// One private, tap-only aggregate. No physical input or microphone in the device.
// All operations on this object are serialized by SpatialWorker.
@available(macOS 14.2, *)
final class SpatialSession {
    let output: StereoOutput
    let renderer: SpatialRenderer
    private(set) var targets: TapTargets = .waiting
    private var tap = AudioObjectID(0)
    private var aggregate = AudioObjectID(0)
    private var callback: AudioDeviceIOProcID?
    private var started = false
    private var lastRead: UInt64 = 0
    private var lastProgress: TimeInterval = 0

    init(output: StereoOutput, scene: SpatialScene) throws {
        self.output = output
        renderer = try SpatialRenderer(rate: output.rate, device: output.id, measuredDelay: output.calibration?.seconds())
        try renderer.start(scene)
    }

    func connect(_ targets: TapTargets, cancelled: () -> Bool = { false }) throws {
        guard StereoOutput.current == output, renderer.engine.isRunning else { throw SpatialFailure.output }
        let description = try targets.description(for: output)
        guard AudioHardwareCreateProcessTap(description, &tap) == noErr else { throw SpatialFailure.capture }
        do {
            let format = Route.property(tap, kAudioTapPropertyFormat, AudioStreamBasicDescription())
            try Self.validate(format, rate: output.rate)
            let config: [String: Any] = [
                kAudioAggregateDeviceNameKey: "XMDial Spatial Audio",
                kAudioAggregateDeviceUIDKey: "app.xmdial.tap." + UUID().uuidString,
                kAudioAggregateDeviceIsPrivateKey: true,
                kAudioAggregateDeviceTapAutoStartKey: true,
                kAudioAggregateDeviceTapListKey: [[kAudioSubTapUIDKey: description.uuid.uuidString,
                                                  kAudioSubTapDriftCompensationKey: true]]
            ]
            guard AudioHardwareCreateAggregateDevice(config as CFDictionary, &aggregate) == noErr,
                  Route.property(aggregate, kAudioDevicePropertyNominalSampleRate, 0.0) == output.rate,
                  AudioDeviceCreateIOProcID(aggregate, pipeCallback(), UnsafeMutableRawPointer(renderer.buffer.pointer),
                                            &callback) == noErr, let callback else { throw SpatialFailure.capture }
            guard StereoOutput.current == output, renderer.engine.isRunning else { throw SpatialFailure.output }
            guard !cancelled(), AudioDeviceStart(aggregate, callback) == noErr else { throw SpatialFailure.capture }
            started = true
            self.targets = targets
            lastProgress = ProcessInfo.processInfo.systemUptime
        } catch {
            stop()
            throw error
        }
    }

    static func validate(_ format: AudioStreamBasicDescription, rate: Double) throws {
        guard format.mFormatID == kAudioFormatLinearPCM, format.mFormatFlags & kAudioFormatFlagIsFloat != 0,
              format.mFormatFlags & kAudioFormatFlagIsBigEndian == 0, format.mBitsPerChannel == 32,
              format.mChannelsPerFrame == 2, format.mSampleRate == rate,
              format.mBytesPerFrame == (format.mFormatFlags & kAudioFormatFlagIsNonInterleaved == 0 ? 8 : 4)
        else { throw SpatialFailure.render }
    }

    func check() throws {
        guard output == StereoOutput.current, renderer.engine.isRunning else { throw SpatialFailure.output }
        let p = renderer.buffer.pointer
        let now = ProcessInfo.processInfo.systemUptime
        let read = pipeOutputFrames(p)
        if read != lastRead { lastRead = read; lastProgress = now }
        guard !pipeFailed(p), now - lastProgress < 1.5 else { throw SpatialFailure.capture }
    }

    func stop() {
        if let callback {
            if started { AudioDeviceStop(aggregate, callback) }
            AudioDeviceDestroyIOProcID(aggregate, callback)
            self.callback = nil
            started = false
        }
        if aggregate != 0 { AudioHardwareDestroyAggregateDevice(aggregate); aggregate = 0 }
        if tap != 0 { AudioHardwareDestroyProcessTap(tap); tap = 0 }
        renderer.stop()
    }
    deinit { stop() }
}
