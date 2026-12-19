import SwiftUI

struct SpatialSummary<Row: View>: View {
    @ObservedObject var spatial: SpatialModel
    let row: (String) -> Row
    var body: some View { row(spatial.summary) }
}

struct SpatialPanel: View {
    @ObservedObject var spatial: SpatialModel
    let tint: Color
    let available: Bool
    let openCalibration: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 6) {
                mode(.off, "power")
                mode(.fixed, "speaker.wave.2")
                    .help(L("Fixed widens the stereo image while keeping centered vocals in place. Mono stays unchanged."))
                mode(.tracked, "person.wave.2")
            }
            if let note = !available ? L("Select the XM6 stereo output, then enable Spatial Audio again.") : spatial.message {
                Label(note, systemImage: "info.circle")
                    .font(.callout).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
            }
            if spatial.mode != .off {
                SpatialStage(direction: spatial.direction, width: $spatial.width,
                             tracking: spatial.mode == .tracked, ready: spatial.sensor == .streaming,
                             tint: tint, center: spatial.center)
            }
            Picker(L("Audio source"), selection: Binding(get: { spatial.all }, set: spatial.changeScope)) {
                Text(L("All Mac audio")).tag(true)
                Text(L("Selected apps")).tag(false)
            }.pickerStyle(.segmented).labelsHidden().accessibilityLabel(L("Audio source"))
            if !spatial.all {
                let apps = spatial.choices
                ScrollView {
                    LazyVStack(spacing: 0) {
                        ForEach(apps) { app in
                            let checked = spatial.selected[app.id] != nil
                            Button { spatial.toggle(app) } label: {
                                HStack(spacing: 9) {
                                    Image(nsImage: NSWorkspace.shared.icon(forFile: app.url.path))
                                        .resizable().frame(width: 20, height: 20)
                                    Text(app.name).lineLimit(1).truncationMode(.middle)
                                    Spacer()
                                    if !spatial.apps.contains(app) {
                                        Text(L("Waiting")).font(.caption).foregroundStyle(.secondary)
                                    }
                                    Image(systemName: checked ? "checkmark.circle.fill" : "circle")
                                        .foregroundStyle(checked ? tint : Color.secondary).font(.title3)
                                }.padding(.horizontal, 10).frame(height: 34).contentShape(Rectangle())
                            }.buttonStyle(.plain).accessibilityAddTraits(checked ? .isSelected : [])
                        }
                    }
                }.frame(height: CGFloat(min(3, max(1, apps.count))) * 34).background(Color.primary.opacity(0.045), in: RoundedRectangle(cornerRadius: 12))
                .onAppear { spatial.reload() }
                .onReceive(Timer.publish(every: 2, on: .main, in: .common).autoconnect()) { _ in
                    if spatial.mode == .off { spatial.reload() }
                }
            }
            Text(spatial.all ? L("Includes alerts and calls routed to XM6.") : L("All sounds from each selected app are included."))
                .font(.callout).fixedSize(horizontal: false, vertical: true)
            CalibrationLink(calibration: spatial.calibration, tint: tint, open: openCalibration)
            Text(L("System audio stays on this Mac. Only automatic calibration uses the microphone."))
                .font(.caption).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
        }.frame(maxWidth: .infinity, alignment: .leading)
    }

    private func mode(_ choice: Listening, _ symbol: String) -> some View {
        let active = spatial.mode == choice
        return Button { spatial.change(choice) } label: {
            VStack(spacing: 5) {
                Image(systemName: symbol).font(.system(size: 16, weight: .medium))
                Text(L(choice.rawValue)).font(.system(size: 12, weight: .medium))
                    .lineLimit(2).minimumScaleFactor(0.85).multilineTextAlignment(.center)
            }.padding(.horizontal, 4).frame(maxWidth: .infinity).frame(height: 66)
                .foregroundStyle(active ? tint : Color.primary)
                .background(active ? tint.opacity(0.14) : Color.primary.opacity(0.05), in: RoundedRectangle(cornerRadius: 10))
                .overlay(RoundedRectangle(cornerRadius: 10).stroke(active ? tint.opacity(0.55) : .clear))
                .contentShape(Rectangle())
        }.buttonStyle(.plain).disabled(!available && choice != .off)
            .accessibilityAddTraits(active ? .isSelected : [])
    }
}
