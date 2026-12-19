import AppKit
import CoreAudio

struct StereoOutput: Equatable {
    let id: AudioObjectID
    let uid: String
    let rate: Double

    static var current: StereoOutput? {
        let id = Route.property(AudioObjectID(kAudioObjectSystemObject),
                                kAudioHardwarePropertyDefaultOutputDevice, AudioObjectID(0))
        let rate = Route.property(id, kAudioDevicePropertyNominalSampleRate, 0.0)
        guard id != 0, let name = string(id, kAudioObjectPropertyName),
              Route.Audio.classify(name, rate) == .stereo, rate <= 96000,
              let uid = string(id, kAudioDevicePropertyDeviceUID), !uid.isEmpty else { return nil }
        return Self(id: id, uid: uid, rate: rate)
    }

    static func string(_ id: AudioObjectID, _ key: AudioObjectPropertySelector) -> String? {
        Route.property(id, key, Optional<Unmanaged<CFString>>.none)?.takeRetainedValue() as String?
    }
}

struct AudioApp: Identifiable, Equatable {
    let id: String
    let name: String
    let url: URL
    static var running: [AudioApp] {
        var found = [String: AudioApp]()
        for app in NSWorkspace.shared.runningApplications {
            guard app.activationPolicy == .regular, !app.isTerminated,
                  let id = app.bundleIdentifier, id != Bundle.main.bundleIdentifier,
                  let url = app.bundleURL, let name = app.localizedName else { continue }
            found[id] = AudioApp(id: id, name: name, url: url)
        }
        return found.values.sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
    }
}

enum AudioScope: Equatable {
    case system
    case apps(Set<String>)
}

struct AudioProcess {
    let object: AudioObjectID
    let pid: pid_t
    let bundle: String?
    let executable: String?

    // Browser and Electron audio helpers can live inside a nested .app.
    // Never match by a partial bundle identifier or a substring of a path.
    func belongs(to app: AudioApp) -> Bool {
        bundle == app.id || executable?.hasPrefix(app.url.path + "/Contents/") == true
    }

    @available(macOS 14.2, *)
    static func list() throws -> [AudioProcess] {
        let system = AudioObjectID(kAudioObjectSystemObject)
        var address = AudioObjectPropertyAddress(mSelector: kAudioHardwarePropertyProcessObjectList,
                        mScope: kAudioObjectPropertyScopeGlobal, mElement: 0)
        var size: UInt32 = 0
        guard AudioObjectGetPropertyDataSize(system, &address, 0, nil, &size) == noErr,
              size > 0 else { throw SpatialFailure.capture }
        let stride = MemoryLayout<AudioObjectID>.stride
        var ids = [AudioObjectID](repeating: 0, count: Int(size) / stride)
        guard AudioObjectGetPropertyData(system, &address, 0, nil, &size, &ids) == noErr else {
            throw SpatialFailure.capture
        }
        return ids.prefix(Int(size)/stride).compactMap { object in
            let pid = Route.property(object, kAudioProcessPropertyPID, pid_t(-1))
            guard pid > 0 else { return nil }
            let app = NSRunningApplication(processIdentifier: pid)
            return AudioProcess(object: object, pid: pid,
                bundle: StereoOutput.string(object, kAudioProcessPropertyBundleID) ?? app?.bundleIdentifier,
                executable: app?.executableURL?.path)
        }
    }
}

enum TapTargets: Equatable {
    case excluding([AudioObjectID])
    case including([AudioObjectID])
    case waiting

    static func resolve(_ scope: AudioScope, processes: [AudioProcess], apps: [AudioApp],
                        selfPID: pid_t = getpid()) throws -> TapTargets {
        switch scope {
        case .system:
            let own = processes.filter { $0.pid == selfPID }.map(\.object).sorted()
            guard !own.isEmpty else { throw SpatialFailure.capture }
            return .excluding(own)
        case .apps(let ids):
            let selected = apps.filter { ids.contains($0.id) }
            let objects = processes.filter { process in
                process.pid != selfPID && selected.contains { process.belongs(to: $0) }
            }.map(\.object).sorted()
            return objects.isEmpty ? .waiting : .including(objects)
        }
    }

    @available(macOS 14.2, *)
    func description(for output: StereoOutput) throws -> CATapDescription {
        let tap: CATapDescription
        switch self {
        case .excluding(let ids) where !ids.isEmpty:
            tap = CATapDescription(excludingProcesses: ids, deviceUID: output.uid, stream: 0)
        case .including(let ids) where !ids.isEmpty:
            tap = CATapDescription(processes: ids, deviceUID: output.uid, stream: 0)
        default: throw SpatialFailure.capture
        }
        tap.name = "XMDial Spatial Audio"
        tap.isPrivate = true
        tap.muteBehavior = .mutedWhenTapped
        return tap
    }
}
