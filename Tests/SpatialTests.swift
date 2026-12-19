import AVFAudio
import CoreAudio

extension Tests {
    static func spatialTests() throws {
        let app = AudioApp(id: "com.example.player", name: "Test", url: URL(fileURLWithPath: "/Music.app"))
        let procs = [
            AudioProcess(object: 1, pid: 100, bundle: "app.xm6relay.Relay", executable: nil),
            AudioProcess(object: 2, pid: 200, bundle: app.id, executable: nil),
            AudioProcess(object: 3, pid: 300, bundle: nil, executable: "/Music.app/Contents/Helpers/Audio"),
            AudioProcess(object: 4, pid: 400, bundle: app.id + ".other", executable: "/Music.app2/Contents/Test")
        ]
        func resolve(_ scope: AudioScope, _ list: [AudioProcess]) throws -> TapTargets {
            try TapTargets.resolve(scope, processes: list, apps: [app], selfPID: 100)
        }
        let system = try resolve(.system, procs)
        let single = try resolve(.apps([app.id]), procs)
        let empty = try resolve(.apps([]), procs)
        let absent = try resolve(.apps([app.id]), [procs[0], procs[3]])
        let relaunched = try resolve(.apps([app.id]), [
            AudioProcess(object: 7, pid: 251, bundle: app.id, executable: nil)])
        precondition(system == .excluding([1]) && single == .including([2,3]))
        precondition(empty == .waiting && absent == .waiting && relaunched == .including([7]))
        do { _ = try resolve(.system, []); preconditionFailure() } catch SpatialFailure.capture {}
        precondition(Route.Audio.classify("WH-1000XM6", 16000) == .call)
        precondition(Route.Audio.classify("Built-in", 44100) == .other)
        precondition(SensorState.readiness(route: .stereo, count: 2) == .ambiguous)
        precondition(Motion.timeout(elapsed: 4, age: nil) == nil)
        precondition(Motion.timeout(elapsed: 8, age: nil) == .failed)
        precondition(Motion.timeout(elapsed: 9, age: 0.05) == nil)
        precondition(Motion.timeout(elapsed: 10, age: 0.58) == .waiting)
        precondition(Motion.timeout(elapsed: 11, age: 1.55) == .stale)
        precondition(SpatialScene(mode: .tracked, pose: Angles(yaw: .nan)).listener == .center)
        precondition(SpatialScene(mode: .fixed, pose: Angles(yaw: 45)).listener == .center)
        if #available(macOS 14.2, *) {
            let output = StereoOutput(id: 1, uid: "unit-test", rate: 48000)
            let all = try system.description(for: output)
            let some = try single.description(for: output)
            precondition(all.isExclusive && !some.isExclusive && all.isPrivate && some.isPrivate)
            precondition(all.muteBehavior == .mutedWhenTapped && some.muteBehavior == .mutedWhenTapped)
            precondition(all.deviceUID == output.uid && some.deviceUID == output.uid)
            do { _ = try TapTargets.including([]).description(for: output); preconditionFailure() }
            catch SpatialFailure.capture {}
        }
        calibrationTests()
        try pipeTests()
        widthTests()
        for rate in [44100.0, 48000.0] {
            let right = try spatialRender(rate, 55)
            let left = try spatialRender(rate, -55)
            let fixed = try spatialRender(rate, nil)
            print("Spatial stereo", rate, "right", right, "left", left, "fixed", fixed)
            precondition(right[0] > right[1] && left[1] > left[0])
            precondition(fixed.min()! > 0.001 && fixed.max()! / fixed.min()! < 1.001)
        }
    }

    private static func calibrationTests() {
        let suite = "local.xmdial.test." + UUID().uuidString
        let prefs = UserDefaults(suiteName: suite)!
        defer { prefs.removePersistentDomain(forName: suite) }
        let a = OutputCalibration(uid: "headset-a", rate: 44100, classicBluetooth: true)!
        precondition(a.seconds(in: prefs) == nil && !a.key.contains("headset-a"))
        precondition(a.save(308, in: prefs))
        precondition(!a.save(351, in: prefs) && !a.save(19, in: prefs))
        precondition(a.seconds(in: prefs) == 0.308)
        precondition(OutputCalibration(uid: "headset-b", rate: 44100, classicBluetooth: true)?.seconds(in: prefs) == nil)
        precondition(OutputCalibration(uid: "headset-a", rate: 48000, classicBluetooth: true)?.seconds(in: prefs) == nil)
        precondition(OutputCalibration(uid: "headset-a", rate: 44100, classicBluetooth: false) == nil)
        precondition(a.save(nil, in: prefs) && a.seconds(in: prefs) == nil)
        precondition(a.save(20, in: prefs) && a.milliseconds(in: prefs) == 20)
        precondition(a.save(350, in: prefs) && a.milliseconds(in: prefs) == 350)
        prefs.set(10000, forKey: a.key)
        precondition(a.seconds(in: prefs) == nil)
    }

    private static func pipeTests() throws {
        let p = StereoBuffer()
        let format = AVAudioFormat(commonFormat: .pcmFormatFloat32, sampleRate: 48000, channels: 2, interleaved: true)!
        let mono = AVAudioFormat(standardFormatWithSampleRate: 48000, channels: 1)!
        let input = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: 512)!
        let stereo = AVAudioFormat(standardFormatWithSampleRate: 48000, channels: 2)!
        let output = AVAudioPCMBuffer(pcmFormat: stereo, frameCapacity: 256)!
        input.frameLength = 512
        output.frameLength = 256
        if #available(macOS 14.2, *) {
            try SpatialSession.validate(format.streamDescription.pointee, rate: 48000)
            do { try SpatialSession.validate(mono.streamDescription.pointee, rate: 48000); preconditionFailure() }
            catch SpatialFailure.render {}
        }
        let floats = input.floatChannelData![0]
        for i in 0..<512 {
            floats[2*i] = 0.1
            floats[2*i+1] = -0.25
        }
        func read(_ l: Float, _ r: Float) {
            pipeRender(p.pointer, 256, output.mutableAudioBufferList)
            precondition((0..<256).allSatisfy {
                output.floatChannelData![0][$0] == l && output.floatChannelData![1][$0] == r
            })
        }
        read(0, 0)
        pipeWrite(p.pointer, input.audioBufferList)
        read(0, 0)
        pipeWrite(p.pointer, input.audioBufferList)
        for _ in 0..<100 {
            read(0.1, -0.25)
            read(0.1, -0.25)
            pipeWrite(p.pointer, input.audioBufferList)
        }
        precondition(pipeReceivedSignal(p.pointer))
        precondition(pipeOutputFrames(p.pointer) == 51200 && !pipeFailed(p.pointer))
        let badInput = AVAudioPCMBuffer(pcmFormat: mono, frameCapacity: 256)!
        badInput.frameLength = 256
        pipeWrite(p.pointer, badInput.audioBufferList)
        precondition(pipeFailed(p.pointer))
        for rate in [44100.0,48000.0,96000.0] {
            // A centered impulse and broadband signal must survive at unity,
            // independent of the width control. Side content must change.
            for wide in [false,true] {
                let q = StereoBuffer()
                pipeScene(q.pointer, rate, 1, 0)
                for i in 0..<512 {
                    let v: Float = i == 0 ? 0.5 : Float(0.2*sin(Double(i)*0.77))
                    floats[2*i] = v
                    floats[2*i+1] = wide ? -v : v
                }
                pipeWrite(q.pointer,input.audioBufferList)
                pipeWrite(q.pointer,input.audioBufferList)
                pipeRender(q.pointer,256,output.mutableAudioBufferList)
                let l = output.floatChannelData![0], r = output.floatChannelData![1]
                for i in 0..<256 {
                    if wide { precondition(l[i] == -r[i]) }
                    else { precondition(l[i] == floats[2*i] && r[i] == l[i]) }
                }
                if wide { precondition(l[0] > floats[0]) }
            }
        }
    }

    private static func widthTests() {
        let format = AVAudioFormat(standardFormatWithSampleRate: 48000, channels: 2)!
        let input = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: 512)!
        let output = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: 512)!
        input.frameLength = 512
        output.frameLength = 512
        func gain(_ hz: Double, _ width: Double, peak: Bool = false) -> Double {
            let buffer = StereoBuffer()
            pipeScene(buffer.pointer, 48000, width, 0)
            let src = input.floatChannelData!, dst = output.floatChannelData!
            for i in 0..<512 {
                let t = Double(i) * 2 * Double.pi / 48000
                let voice = 0.16 * sin(t * 310)
                let side = (peak ? 0.84 : 0.14) * sin(t * hz)
                src[0][i] = Float(voice + side)
                src[1][i] = Float(voice - side)
            }
            for _ in 0..<2 { pipeWrite(buffer.pointer, input.audioBufferList) }
            pipeRender(buffer.pointer, 512, output.mutableAudioBufferList)
            var dry = 0.0, wet = 0.0
            for i in 0..<512 {
                let l = dst[0][i], r = dst[1][i]
                precondition(abs(l) <= 1 && abs(r) <= 1)
                precondition(abs((l+r) - (src[0][i]+src[1][i])) < 0.000001)
                if width == 0 { precondition(l == src[0][i] && r == src[1][i]) }
                if i < 128 { continue }
                let a = Double(src[0][i]-src[1][i]), b = Double(l-r)
                dry += a*a
                wet += b*b
            }
            return (wet/dry).squareRoot()
        }
        let normal = gain(3200, 0.31)
        precondition(gain(3200, 0) == 1 && normal > 1.25 && gain(3200, 1) > normal)
        let halfway = gain(3200, 0.50)
        let wide = gain(3200, 0.70)
        precondition((1.5...1.6).contains(halfway) && wide > 2 && gain(3200, 1) > wide * 1.2)
        precondition(gain(40, 0.31) < 1.08 && gain(40, 1) < 1.15)
        precondition(gain(1000, 1, peak: true) > 1)
    }

    private static func spatialRender(_ rate: Double, _ yaw: Double?) throws -> [Double] {
        let renderer = try SpatialRenderer(rate: rate)
        try renderer.start(SpatialScene(mode: yaw == nil ? .fixed : .tracked,
                                        width: 0.31, pose: yaw.map { Angles(yaw: $0) }))
        defer { renderer.stop() }
        let format = AVAudioFormat(standardFormatWithSampleRate: rate, channels: 2)!
        let src = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: 512)!
        let dst = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: 512)!
        var energy = [0.0, 0.0]
        src.frameLength = 512
        var reference = [Float]()
        for n in 0..<96 {
            for i in 0..<512 {
                let phase = Double(n*512+i) / rate * 2 * .pi
                let sample = Float(0.12 * sin(phase*997) + 0.07 * sin(phase*3087))
                for side in 0..<2 { src.floatChannelData![side][i] = sample }
            }
            pipeWrite(renderer.buffer.pointer, src.audioBufferList)
            guard try renderer.engine.renderOffline(512, to: dst) == .success else { throw SpatialFailure.render }
            for side in 0..<2 {
                for i in 0..<Int(dst.frameLength) {
                    let sample = Double(dst.floatChannelData![side][i])
                    precondition(sample.isFinite && abs(sample) < 1)
                    if n > 8 {
                        energy[side] += sample * sample
                        if yaw == nil { precondition(abs(sample-Double(reference[i])) < 0.00001) }
                    }
                }
            }
            reference = Array(UnsafeBufferPointer(start: src.floatChannelData![0], count: 512))
        }
        precondition(!pipeFailed(renderer.buffer.pointer))
        return energy
    }
}
