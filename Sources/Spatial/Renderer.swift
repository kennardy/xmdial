import AVFAudio
import AudioToolbox

enum SpatialFailure: Error {
    case output, capture, render
}

final class StereoBuffer {
    let pointer = pipeCreate()!
    deinit { pipeDestroy(pointer) }
}

final class SpatialRenderer {
    let buffer = StereoBuffer()
    let engine = AVAudioEngine()
    private let systemDelay: Double?
    var measuredDelay: Double?
    private var outputDelay: Double? { measuredDelay ?? systemDelay }

    init(rate: Double, device: AudioDeviceID? = nil, measuredDelay: Double? = nil) throws {
        guard let stereo = AVAudioFormat(standardFormatWithSampleRate: rate, channels: 2)
        else { throw SpatialFailure.render }
        // Pin playback to the same device as the tap. Never change the Mac's default.
        if var id = device {
            guard let unit = engine.outputNode.audioUnit,
                  AudioUnitSetProperty(unit, kAudioOutputUnitProperty_CurrentDevice, kAudioUnitScope_Global,
                                       0, &id, UInt32(MemoryLayout.size(ofValue: id))) == noErr,
                  engine.outputNode.outputFormat(forBus: 0).channelCount == 2 else {
                throw SpatialFailure.output
            }
        }
        let engineOutput = device == nil ? nil : engine.outputNode
        self.measuredDelay = measuredDelay
        systemDelay = device.map { id in
            var address = AudioObjectPropertyAddress(mSelector: kAudioDevicePropertyLatency,
                mScope: kAudioObjectPropertyScopeOutput, mElement: 0)
            var frames: UInt32 = 0
            var size = UInt32(MemoryLayout.size(ofValue: frames))
            let status = AudioObjectGetPropertyData(id, &address, 0, nil, &size, &frames)
            let hardware = status == noErr ? Double(frames)/rate : 0
            // A measured delay replaces the device estimate. It excludes
            // the capture queue, whose audio has no head pose attached yet.
            return max(hardware, engineOutput?.presentationLatency ?? 0)
        }
        pipeScene(buffer.pointer, rate, 0, 0)
        let source = AVAudioSourceNode(format: stereo) { [buffer] _, _, count, output in
            pipeRender(buffer.pointer, count, output)
            return noErr
        }
        engine.attach(source)
        engine.connect(source, to: engine.mainMixerNode, format: stereo)
        if device == nil {
            try engine.enableManualRenderingMode(.offline, format: stereo, maximumFrameCount: 1024)
        }
        engine.prepare()
    }
    func set(_ scene: SpatialScene) {
        // Live orientation is consumed directly at render time. The UI only
        // sends mode and width. Offline tests may specify an explicit pose.
        pipeScene(buffer.pointer, 0, scene.mode == .off ? 0 : scene.width, outputDelay == nil ? scene.lateral : 0)
        pipeTracking(buffer.pointer, scene.mode == .tracked ? outputDelay ?? -1 : -1)
    }
    func start(_ scene: SpatialScene) throws {
        set(scene)
        try engine.start()
    }
    func stop() { engine.stop() }
    deinit { stop() }
}
