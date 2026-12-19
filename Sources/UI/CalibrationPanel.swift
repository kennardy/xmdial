import SwiftUI

struct CalibrationLink: View {
    @ObservedObject var calibration: Calibration
    let tint: Color
    let open: () -> Void
    var body: some View {
        Button(action: open) {
            HStack(spacing: 9) {
                Image(systemName: "waveform").foregroundStyle(tint)
                Text(L("Audio calibration")).fontWeight(.medium)
                Spacer(minLength: 2)
                Text(calibration.custom.map { L("{0} ms", $0) } ?? "macOS")
                    .monospacedDigit().foregroundStyle(.secondary)
                Image(systemName: "chevron.forward").font(.caption).foregroundStyle(.secondary)
            }.font(.callout).padding(10).frame(maxWidth: .infinity)
            .background(Color.primary.opacity(0.05), in: RoundedRectangle(cornerRadius: 10))
            .contentShape(Rectangle())
        }.buttonStyle(.plain).onAppear { calibration.refresh() }
        .onReceive(Timer.publish(every: 2, on: .main, in: .common).autoconnect()) { _ in calibration.refresh() }
    }
}

struct CalibrationPanel: View {
    @ObservedObject var calibration: Calibration
    let tint: Color
    let available: Bool
    let worn: Bool
    private var ready: Bool { available && calibration.supported }
    private var delay: Binding<Int> {
        let range = OutputCalibration.range
        return Binding(get: { min(range.upperBound, max(range.lowerBound, calibration.value ?? range.lowerBound)) },
                       set: { calibration.adjust($0) })
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            VStack(alignment: .leading, spacing: 7) {
                HStack {
                    Text(L("Output delay")).font(.headline)
                    Spacer()
                    if let value = calibration.value {
                        Text(L("{0} ms", value)).font(.title2.bold()).monospacedDigit().foregroundStyle(tint)
                    }
                }
                HStack {
                    Slider(value: Binding(get: { Double(delay.wrappedValue) },
                                          set: { delay.wrappedValue = Int($0.rounded()) }),
                           in: Double(OutputCalibration.range.lowerBound)...Double(OutputCalibration.range.upperBound))
                        .tint(tint).accessibilityLabel(L("Output delay"))
                    Stepper(L("Output delay"), value: delay, in: OutputCalibration.range).labelsHidden()
                }
                HStack {
                    Text(calibration.system.map { "macOS · " + L("{0} ms", $0) } ?? "macOS")
                        .foregroundStyle(.secondary).monospacedDigit()
                    Spacer()
                    Button(L("Use macOS")) { calibration.adjust(nil) }
                        .buttonStyle(.link).disabled(calibration.custom == nil)
                }.font(.callout)
            }.padding(12).background(tint.opacity(0.09), in: RoundedRectangle(cornerRadius: 12))
            .disabled(!ready || calibration.busy)
            Text(L("Helps predict head turns. Bluetooth delay stays the same."))
                .font(.callout).foregroundStyle(.secondary)
            Divider()
            Label(L("Automatic measurement"), systemImage: "waveform")
                .font(.headline).foregroundStyle(tint)
            Text(L("Pause playback. Take off the XM6 and hold one earcup over the built-in microphone on your Mac."))
            Text(L("Four tones in 4 seconds. No audio is saved or sent."))
                .font(.callout).foregroundStyle(.secondary)
            if calibration.busy {
                HStack {
                    ProgressView().controlSize(.small)
                    Text(calibration.phase == .permission ? L("Waiting for access…") : L("Measuring…"))
                        .font(.callout)
                    Spacer()
                    Button(L("Cancel")) { calibration.cancel() }
                }
            } else {
                if let note {
                    Label(note, systemImage: calibration.phase == .saved && ready ? "checkmark.circle" : "info.circle")
                        .font(.callout).foregroundStyle(calibration.phase == .saved && ready ? tint : .secondary)
                }
                Button { calibration.start() } label: {
                    Text(L("Measure delay")).frame(maxWidth: .infinity)
                }.buttonStyle(.borderedProminent).controlSize(.large).tint(tint).disabled(!ready || worn)
            }
        }.fixedSize(horizontal: false, vertical: true)
        .onAppear { calibration.refresh() }
        .onDisappear { calibration.cancel() }
        .onChange(of: available && !worn) { _, allowed in
            if !allowed && calibration.busy { calibration.cancel() }
        }
        .onReceive(Timer.publish(every: 1, on: .main, in: .common).autoconnect()) { _ in calibration.refresh() }
    }

    private var note: String? {
        guard ready else { return L("Select the XM6 stereo output, then enable Spatial Audio again.") }
        switch calibration.phase {
        case .denied: return L("Allow microphone access in System Settings or adjust the delay manually.")
        case .weak: return L("Inconsistent signals. Move the earcup closer and retry. Your setting is unchanged.")
        case .unavailable: return L("Check the built-in microphone and the XM6 output, or adjust manually.")
        case .saved: return L("Saved for these headphones at this sample rate.")
        default: return worn ? L("Take off the headphones to start.") : nil
        }
    }
}
