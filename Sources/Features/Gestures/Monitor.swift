import AppKit
import CoreAudio

// В журнале нужны только признаки AVRCP и состояния, без названий треков.
final class Monitor {
    private let predicate = """
    subsystem == "com.apple.bluetooth" AND category == "Server.Remote" AND
    (eventMessage BEGINSWITH "RemoteClient connect confirm" OR
     eventMessage BEGINSWITH "Received AVRCP" OR
     eventMessage BEGINSWITH "Registering 'playback status changed'" OR
     eventMessage BEGINSWITH "Sending final notification for playback state" OR
     eventMessage BEGINSWITH "[RemoteMediaInfoMac] invalidate" OR
     eventMessage BEGINSWITH "[RemoteMediaInfoMac] playbackState is")
    """
    var stream: Process?
    var snapshot: Process?
    var serial = 0
    var ready = false
    var state = GuardState()
    var update: () -> Void = {}
    private var partial = Data()
    private var backlog: [String] = []
    private var address = ""
    private let formatter: DateFormatter = {
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.dateFormat = "yyyy-MM-dd HH:mm:ss.SSS"
        return f
    }()
    private func consume(_ line: String) {
        guard let range = line.range(of: "Server.Remote] "),
              let time = formatter.date(from: String(line.prefix(23))) else { return }
        let msg = String(line[range.upperBound...])
        if msg.contains("device ") && !msg.uppercased().replacingOccurrences(of: "-", with: ":").contains(address) { return }
        state.ingest(msg, at: time)
    }
    private func task(_ params: [String]) -> (Process, Pipe) {
        let p = Process(), pipe = Pipe()
        p.executableURL = URL(fileURLWithPath: "/usr/bin/log")
        p.arguments = params + ["--style","compact","--predicate",predicate]
        p.standardOutput = pipe
        p.standardError = FileHandle.nullDevice
        return (p, pipe)
    }
    func start(_ device: String) {
        stop()
        address = device.uppercased().replacingOccurrences(of: "-", with: ":")
        let ticket = serial
        let (live, pipe) = task(["stream","--level","default"])
        let (initial, history) = task(["show","--last","6h"])
        stream = live
        snapshot = initial
        do {
            try live.run()
            try initial.run()
        } catch { stop(); update(); return }
        DispatchQueue.global(qos: .utility).async { [weak self] in
            while true {
                let d = pipe.fileHandleForReading.availableData
                if d.isEmpty { break }
                DispatchQueue.main.async {
                    guard let self, self.serial == ticket else { return }
                    self.partial.append(d)
                    while let i = self.partial.firstIndex(of: 10) {
                        let line = String(decoding: self.partial[..<i], as: UTF8.self)
                        self.partial.removeSubrange(...i)
                        if self.ready { self.consume(line) } else { self.backlog.append(line) }
                    }
                    self.update()
                }
            }
            DispatchQueue.main.async {
                guard let self, self.serial == ticket else { return }
                self.stop(); self.update()
            }
        }
        DispatchQueue.global(qos: .utility).async { [weak self] in
            let data = history.fileHandleForReading.readDataToEndOfFile()
            initial.waitUntilExit()
            let lines = String(decoding: data, as: UTF8.self).components(separatedBy: "\n")
            DispatchQueue.main.async {
                guard let self, self.serial == ticket else { return }
                guard initial.terminationStatus == 0 else { self.stop(); self.update(); return }
                // Поток стартует раньше снимка. Исключаем повторы во время запуска.
                var seen = Set<String>()
                for l in (lines + self.backlog).sorted() where seen.insert(l).inserted { self.consume(l) }
                self.backlog.removeAll()
                self.ready = true
                self.snapshot = nil
                self.update()
            }
        }
    }
    func stop() {
        serial += 1
        for p in [stream, snapshot] { if p?.isRunning == true { p?.terminate() } }
        stream = nil; snapshot = nil; ready = false
        backlog.removeAll(); partial.removeAll(); state = GuardState()
    }
}

enum Mac {
    // Только отправка команд системному плееру. При отсутствии API нет эмуляции клавиатуры.
    typealias Send = @convention(c) (Int32, CFDictionary?) -> Bool
    static let send: Send? = {
        guard let framework = dlopen("/System/Library/PrivateFrameworks/MediaRemote.framework/MediaRemote",RTLD_LAZY),
              let f = dlsym(framework,"MRMediaRemoteSendCommand") else { return nil }
        return unsafeBitCast(f, to: Send.self)
    }()

    static func property<T>(_ id: AudioObjectID, _ selector: AudioObjectPropertySelector, _ fallback: T) -> T {
        var address = AudioObjectPropertyAddress(mSelector:selector, mScope:kAudioObjectPropertyScopeGlobal, mElement:0)
        var v = fallback, size = UInt32(MemoryLayout<T>.size)
        let result = withUnsafeMutablePointer(to: &v) { AudioObjectGetPropertyData(id,&address,0,nil,&size,$0) }
        return result == 0 ? v : fallback
    }
    static func using(_ profile: DeviceProfile?) -> Bool {
        guard let profile else { return false }
        let id = property(AudioObjectID(kAudioObjectSystemObject), kAudioHardwarePropertyDefaultOutputDevice, AudioObjectID(0))
        guard id != 0, let ref = property(id, kAudioObjectPropertyName, Optional<Unmanaged<CFString>>.none) else { return false }
        let name = ref.takeRetainedValue() as String
        let rate = property(id, kAudioDevicePropertyNominalSampleRate, Double(0))
        return name == profile.model && rate >= 40000
    }
}
