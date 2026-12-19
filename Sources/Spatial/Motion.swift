import CoreAudio
import Foundation

enum Route {
  static func property<T>(
    _ id: AudioObjectID, _ selector: AudioObjectPropertySelector, _ fallback: T
  ) -> T {
    var address = AudioObjectPropertyAddress(
      mSelector: selector, mScope: kAudioObjectPropertyScopeGlobal, mElement: 0)
    var v = fallback
    var size = UInt32(MemoryLayout<T>.size)
    let result = withUnsafeMutablePointer(to: &v) {
      AudioObjectGetPropertyData(id, &address, 0, nil, &size, $0)
    }
    return result == 0 ? v : fallback
  }
  enum Audio: Equatable {
    case other, call, stereo
    static func classify(_ name: String, _ rate: Double) -> Audio {
      guard name == "WH-1000XM6" || name == "LE_WH-1000XM6" else { return .other }
      return rate >= 40000 ? .stereo : .call
    }
  }
  static var current: Audio {
    let id = property(
      AudioObjectID(kAudioObjectSystemObject), kAudioHardwarePropertyDefaultOutputDevice,
      AudioObjectID(0))
    guard id != 0,
      let ref = property(id, kAudioObjectPropertyName, Optional<Unmanaged<CFString>>.none)
    else { return .other }
    let name = ref.takeRetainedValue() as String
    return Audio.classify(name, property(id, kAudioDevicePropertyNominalSampleRate, Double(0)))
  }
}

enum SensorState: Equatable {
  case idle, wrongRoute, call, missing, ambiguous, connecting, waiting, streaming,
    failed, stale
  static func readiness(route: Route.Audio, count: Int) -> SensorState {
    if route != .stereo { return route == .call ? .call : .wrongRoute }
    if count < 0 { return .failed }
    if count == 0 { return .missing }
    if count > 1 { return .ambiguous }
    return .connecting
  }
}

final class Motion {
  private let queue = DispatchQueue(label: "app.xmdial.spatial.sensor", qos: .userInitiated)
  private var generation = 0
  private var lastTime: TimeInterval = 0
  private var lastSequence: UInt64 = 0
  private var began: TimeInterval = 0
  private var now: TimeInterval { ProcessInfo.processInfo.systemUptime }
  private(set) var pose: Angles?
  private(set) var state: SensorState = .idle
  var busy: Bool { state == .connecting || state == .waiting || state == .streaming }
  func look(route: Route.Audio) {
    guard !busy else { return }
    guard route == .stereo else {
      state = .readiness(route: route, count: 0)
      return
    }
    state = .connecting
    generation += 1
    let attempt = generation
    let ticket = trackerReset()
    began = now
    queue.async { [weak self] in
      let count = Int(sensorCount())
      let readiness = SensorState.readiness(route: route, count: count)
      let result = readiness == .connecting ? trackerStart(ticket) : 0
      DispatchQueue.main.async { [weak self] in
        guard let self, self.generation == attempt else { return }
        guard readiness == .connecting else { self.stop(readiness); return }
        switch result {
        case 1:
          if self.state == .connecting { self.state = .waiting }
        case -1: self.stop(.ambiguous)
        case 0: self.stop(.missing)
        default: self.stop(.failed)
        }
      }
    }
  }
  func center() {
    guard state == .streaming else { return }
    trackerCenter()
    pose = .center
  }
  func poll() {
    guard busy else { return }
    // Reports can arrive before macOS finishes verifying HID feature values.
    var p = Pose()
    if trackerRead(&p) == 1 && p.sequence != lastSequence {
      lastSequence = p.sequence
      lastTime = now - p.age
      state = .streaming
      pose = Angles(yaw: p.yaw, pitch: p.pitch, roll: p.roll)
    }
    if let transition = Self.timeout(elapsed: now - began, age: lastTime > 0 ? now - lastTime : nil) {
      if transition == .waiting {
        // The renderer has already faded to the fixed scene. Keep the HID
        // session and calibration alive through short Bluetooth gaps.
        state = .waiting
        pose = nil
      } else {
        stop(transition)
      }
    }
  }
  static func timeout(elapsed: TimeInterval, age: TimeInterval?) -> SensorState? {
    guard let age else { return elapsed > 7 ? .failed : nil }
    if age > 1.5 { return .stale }
    return age > 0.4 ? .waiting : nil
  }
  func stop(_ reason: SensorState = .idle) {
    generation += 1
    if busy {
      _ = trackerReset()
      queue.async { trackerStop() }
    }
    state = reason
    pose = nil
    lastSequence = 0
    lastTime = 0
  }
  func shutdown() {
    stop()
    queue.sync { trackerStop() }
  }
}
