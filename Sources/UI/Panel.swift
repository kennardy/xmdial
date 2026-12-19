import SwiftUI
import AppKit
import ServiceManagement

enum AppPage: String {
    case calibration = "Audio calibration"
    case spatial = "Spatial Audio"
    case home = "XMDial", equalizer = "Equalizer", sources = "Sources"
    case gestures = "Gestures", power = "Power", settings = "XMDial Settings"
    case usage = "Statistics", diagnostics = "Diagnostics", about = "About"
}

struct Panel: View {
    @ObservedObject var model: XMDialModel
    @ObservedObject private var language = I18n.shared
    @State private var page: AppPage = .home
    @Environment(\.colorScheme) var theme
    private var sony: Sony { model.sony }
    private var tint: Color { theme == .dark ? Color(red:0.38,green:0.87,blue:0.79) : Color(red:0,green:0.42,blue:0.39) }
    private var product: String { sony.profile?.model ?? "XMDial" }
    private var playing: String {
        if sony.otherPlayer { return L("Other source") }
        guard model.route, let value = model.monitor.state.playing else { return L("Unavailable") }
        return value ? L("Playing") : L("Pause")
    }
    private var playbackSymbol: String {
        if sony.otherPlayer { return "hifispeaker" }
        guard model.route, let value = model.monitor.state.playing else { return "questionmark.circle" }
        return value ? "play.fill" : "pause.fill"
    }
    private var source: String {
        guard let list = sony.playback.sources else { return "—" }
        if let active = list.first(where: { $0.active }) { return active.name }
        return list.count == 1 ? list[0].name : (list.isEmpty ? L("No devices") : L("Choose"))
    }
    private var power: String {
        let state = sony.power
        guard state.hardware != nil else { return "—" }
        if state.error != nil { return L("Check") }
        if state.expected != nil || state.validDraft(sensor:sony.sensor) != nil { return L("Updating…") }
        if state.unlimited { return L("Never ∞") }
        if let end = state.plan.deadline {
            let left = Int(ceil((end - ProcessInfo.processInfo.systemUptime)/60))
            return left > 0 ? L("{0} min left",left) : L("Checking sensor")
        }
        return L("{0} min",state.plan.minutes)
    }
    private var gestures: String {
        guard model.enabled else { return L("Off") }
        guard sony.listening else { return "—" }
        guard model.active else { return L("Waiting") }
        if model.monitor.state.missing(Date()) { return L("Via XMDial") }
        return model.monitor.state.subscribed ? L("Via macOS") : L("Waiting")
    }

    var body: some View {
        VStack(alignment:.leading,spacing:15) {
            header
            if page == .settings {
                AppSettings(tint:tint)
                VStack(spacing:0) {
                    link(.diagnostics,"stethoscope","")
                    Divider().padding(.leading,42)
                    link(.about,"info.circle",Release.version)
                }.background(Color.primary.opacity(0.045),in:RoundedRectangle(cornerRadius:12))
            } else if page == .diagnostics {
                DiagnosticPanel(model:model,tint:tint)
            } else if page == .about {
                AboutPanel(tint:tint)
            } else if page == .usage {
                UsagePanel(model:model,tint:tint)
            } else if sony.suspended {
                paused
            } else if !sony.listening {
                VStack(alignment:.leading,spacing:9) {
                    Label(sony.status,systemImage:"headphones").font(.headline)
                    Text(sony.canRetryChannel ? L("Connect your headphones and close any other apps using the Sony channel.") :
                         sony.unknown ? L("XMDial cannot control this device. Only passive Bluetooth diagnostics are available.") :
                         L("Connect your headphones or check Bluetooth access in System Settings."))
                        .font(.system(size:12)).foregroundStyle(.secondary).fixedSize(horizontal:false,vertical:true)
                    if sony.canRetryChannel {
                        Button(L("Reconnect Sony channel")) { sony.retry() }
                            .buttonStyle(.borderedProminent).tint(tint)
                    }
                    Button(L("Diagnostics")) { page = .diagnostics }.buttonStyle(.link)
                }.frame(maxWidth:.infinity,alignment:.leading).padding(14)
                    .background(tint.opacity(0.08),in:RoundedRectangle(cornerRadius:13))
            } else {
                switch page {
                case .home:
                    SoundPanel(model:model,tint:tint)
                    navigation
                case .spatial:
                    SpatialPanel(spatial:model.spatial, tint:tint, available:model.route && !sony.otherPlayer) {
                        page = .calibration
                    }
                case .calibration:
                    CalibrationPanel(calibration: model.spatial.calibration, tint: tint,
                                     available: model.route && !sony.otherPlayer,
                                     worn: sony.sensor == 0 || sony.sensor == 2 || sony.sensor == 3)
                case .equalizer:
                    EqualizerPanel(model:model,tint:tint).id(sony.generation)
                case .sources:
                    SourcesPanel(model:model,tint:tint).id(sony.generation)
                case .gestures:
                    GesturePanel(model:model,tint:tint)
                case .power:
                    PowerPanel(model:model,tint:tint).id(sony.generation)
                case .settings,.usage,.about,.diagnostics: EmptyView()
                }
                if let problem = sony.playback.error, [.home,.equalizer,.sources].contains(page) {
                    Text(L(problem)).font(.caption).foregroundStyle(.orange).fixedSize(horizontal:false,vertical:true)
                }
            }
            Divider()
            footer
        }
        .padding(17).frame(width:354)
        .environment(\.locale,Locale(identifier:language.locale))
        .onChange(of:sony.generation) { _,_ in
            if [.gestures,.sources,.power,.equalizer,.spatial,.calibration].contains(page) { page = .home }
        }
        .onAppear { model.refresh() }
        .onReceive(Timer.publish(every:2,on:.main,in:.default).autoconnect()) { _ in
            if [.home,.usage,.gestures,.power,.diagnostics,.spatial,.calibration].contains(page) { model.refresh() }
        }
    }

    private var header: some View {
        HStack(spacing:11) {
            if page == .home {
                Image(systemName:"headphones")
                    .font(.system(size:23,weight:.medium)).foregroundStyle(.white)
                    .frame(width:41,height:41)
                    .background(LinearGradient(colors:[Color(red:0.21,green:0.36,blue:0.38),Color(red:0.06,green:0.1,blue:0.15)],startPoint:.topLeading,endPoint:.bottomTrailing),in:RoundedRectangle(cornerRadius:12))
                    .accessibilityHidden(true)
            } else {
                Button { page = page == .calibration ? .spatial : ([.about,.diagnostics].contains(page) ? .settings : .home) } label: {
                    Image(systemName:"chevron.backward").font(.system(size:15,weight:.semibold))
                        .foregroundStyle(tint).frame(width:31,height:31).background(tint.opacity(0.11),in:Circle())
                        .contentShape(Rectangle())
                }.buttonStyle(.plain).accessibilityLabel(L("Back")).help(L("Back"))
                    .keyboardShortcut("[",modifiers:.command)
            }
            VStack(alignment:.leading,spacing:3) {
                Text(page == .home ? product : L(page.rawValue)).font(.system(size:16,weight:.semibold)).lineLimit(1).minimumScaleFactor(0.82)
                Group {
                    if page == .home && sony.listening {
                        let description = model.worn + " · " + playing
                        ViewThatFits(in:.horizontal) {
                            Text(description).fixedSize()
                            HStack(spacing:4) {
                                Image(systemName:playbackSymbol).font(.system(size:10,weight:.medium))
                                Text(model.worn).minimumScaleFactor(0.82)
                            }
                        }.help(description).accessibilityElement(children:.ignore).accessibilityLabel(description)
                    } else {
                        Text(page == .home ? "Sony  ·  Bluetooth" : product)
                    }
                }.foregroundStyle(.secondary).font(.system(size:12)).lineLimit(1)
            }
            Spacer(minLength:0)
            if page == .home {
                Button { page = .usage } label: {
                    HStack(spacing:5) {
                        if let b = sony.charge { battery(b) }
                        else { Image(systemName:"chart.bar.fill").foregroundStyle(tint) }
                        Image(systemName:"chevron.right").font(.system(size:9,weight:.semibold)).foregroundStyle(.secondary)
                    }.padding(.horizontal,9).frame(height:28).background(tint.opacity(0.10),in:Capsule())
                        .contentShape(Capsule())
                }.buttonStyle(.plain).help(L("Battery forecast and listening history"))
                    .accessibilityLabel(L("Battery forecast and statistics"))
                    .accessibilityValue(sony.charge.map { "\($0)%" } ?? L("Battery level unavailable"))
                control("gearshape",L("Settings"),size:15) { page = .settings }
            } else if page != .usage, let b = sony.charge { battery(b) }
        }.frame(height:41)
    }

    private func battery(_ b: Int) -> some View {
        HStack(spacing:4) {
            Image(systemName:"battery.\(min(100,((b+12)/25)*25))percent").font(.system(size:16))
                .foregroundStyle(b < 20 ? Color.orange : tint)
            Text("\(b)%").font(.system(size:12,weight:.medium)).monospacedDigit()
        }.fixedSize()
    }

    private var paused: some View {
        VStack(alignment:.leading,spacing:9) {
            Label(L("Sony channel paused"),systemImage:"pause.circle").font(.headline)
            Text(L("Only macOS handles gestures. The XMDial timer is stopped."))
                .font(.system(size:12)).foregroundStyle(.secondary).fixedSize(horizontal:false,vertical:true)
            Button(L("Resume XMDial")) { sony.retry() }
                .buttonStyle(.borderedProminent).tint(tint)
        }.frame(maxWidth:.infinity,alignment:.leading).padding(14)
            .background(tint.opacity(0.08),in:RoundedRectangle(cornerRadius:13))
    }
    private var navigation: some View {
        let options: [(Feature,AppPage,String,String)] = [
            (.equalizer,.equalizer,"slider.horizontal.3",model.equalizer.pending ? L("Unsaved") : sony.playback.eq?.preset?.title ?? "—"),
            (.spatial,.spatial,"person.wave.2",""),
            (.sources,.sources,sony.playback.sources?.first(where: { $0.active })?.icon ?? "laptopcomputer",source),
            (.gestures,.gestures,"hand.tap",gestures),
            (.power,.power,"timer",power)
        ].filter { sony.features.contains($0.0) }
        return VStack(spacing:0) {
            ForEach(options.indices,id:\.self) { i in
                let option = options[i]
                if i > 0 { Divider().padding(.leading,42) }
                if option.1 == .spatial {
                    SpatialSummary(spatial:model.spatial) { value in link(.spatial,option.2,value) }
                } else { link(option.1,option.2,option.3) }
            }
        }.background(Color.primary.opacity(theme == .dark ? 0.065 : 0.045),in:RoundedRectangle(cornerRadius:12))
            .clipShape(RoundedRectangle(cornerRadius:12))
    }

    private func link(_ destination:AppPage,_ symbol:String,_ value:String) -> some View {
        Button { page = destination } label: {
            HStack(spacing:9) {
                Image(systemName:symbol).font(.system(size:14,weight:.medium)).foregroundStyle(tint).frame(width:21)
                Text(L(destination.rawValue)).font(.system(size:13,weight:.medium)).lineLimit(1).minimumScaleFactor(0.85).layoutPriority(1)
                Spacer(minLength:0)
                Text(value).font(.system(size:12)).foregroundStyle(.secondary).lineLimit(1).truncationMode(.middle)
                Image(systemName:"chevron.right").font(.system(size:10,weight:.semibold)).foregroundStyle(.tertiary)
            }.padding(.horizontal,12).frame(height:36).contentShape(Rectangle())
        }.buttonStyle(NavigationRowStyle()).accessibilityLabel(L(destination.rawValue)).accessibilityValue(value)
    }

    private func control(_ symbol:String,_ title:String,size:CGFloat = 13, action:@escaping () -> Void) -> some View {
        Button(action:action) {
            Image(systemName:symbol).font(.system(size:size,weight:.medium)).foregroundStyle(.secondary)
                .frame(width:24,height:22).contentShape(Rectangle())
        }.buttonStyle(.plain).accessibilityLabel(title).help(title)
    }
    private var footer: some View {
        HStack(spacing:6) {
            Circle().fill(sony.listening ? tint : Color.secondary).frame(width:6,height:6)
            Text(sony.listening ? L("XMDial active") : sony.status)
                .font(.system(size:11.5,weight:.medium)).foregroundStyle(.secondary).lineLimit(1).help(model.mode)
            Spacer(minLength:0)
            Menu {
                if !sony.suspended {
                    Button(L("Pause XMDial")) { page = .home; sony.suspend() }.disabled(!sony.canPause)
                    if sony.listening {
                        Button(L("Reconnect Sony channel")) { sony.retry() }.disabled(!sony.canPause)
                    }
                    Divider()
                }
                Button(L("Quit XMDial")) { NSApplication.shared.terminate(nil) }
            } label: {
                Image(systemName:"ellipsis.circle").font(.system(size:16,weight:.medium))
                    .frame(width:26,height:22).contentShape(Rectangle())
            }
            .menuStyle(.borderlessButton).menuIndicator(.hidden).fixedSize()
            .accessibilityLabel(L("More actions")).help(L("More actions"))
        }
    }
}

private struct NavigationRowStyle: ButtonStyle {
    func makeBody(configuration:Configuration) -> some View {
        RowContent(configuration:configuration)
    }
    private struct RowContent: View {
        let configuration: ButtonStyleConfiguration
        @State private var hovered = false
        var body: some View {
            configuration.label
                .background(Color.primary.opacity(configuration.isPressed ? 0.12 : (hovered ? 0.065 : 0)))
                .onHover { hovered = $0 }
        }
    }
}

private struct GesturePanel: View {
    @ObservedObject var model: XMDialModel
    let tint: Color
    @Environment(\.accessibilityReduceMotion) var reduceMotion
    private var ink: Color { model.active ? tint : .secondary }
    private var icon: String { model.active ? (model.monitor.state.missing(Date()) ? "waveform" : "checkmark") : "pause.fill" }
    var body: some View {
        VStack(alignment:.leading,spacing:15) {
            HStack(alignment:.top,spacing:11) {
                Image(systemName:icon).font(.system(size:13,weight:.bold)).foregroundStyle(ink)
                    .frame(width:28,height:28).background(ink.opacity(0.13),in:Circle())
                VStack(alignment:.leading,spacing:4) {
                    Text(model.mode).font(.system(size:14,weight:.semibold)).foregroundStyle(ink)
                    Text(model.reason).font(.system(size:12)).foregroundStyle(.secondary).lineSpacing(1.5).fixedSize(horizontal:false,vertical:true)
                }
                Spacer(minLength:0)
            }.padding(13).frame(maxWidth:.infinity,alignment:.leading).background(ink.opacity(0.085),in:RoundedRectangle(cornerRadius:13))
            VStack(spacing:11) {
                row(L("Recover missed gestures"),"hand.tap", $model.enabled)
                if model.enabled {
                    if model.sony.pauseEnabled == false {
                        Text(L("Enable pause on removal in Sony | Sound Connect to use auto-pause."))
                            .font(.caption).foregroundStyle(.secondary).fixedSize(horizontal:false,vertical:true)
                            .frame(maxWidth:.infinity,alignment:.leading)
                    } else {
                        row(L("Pause when removed"),"pause.circle", $model.autoPause)
                        if model.autoPause {
                            row(L("Resume when worn"),"play.circle", $model.resume)
                                .help(L("Within two minutes, only if XMDial paused playback."))
                        }
                    }
                }
            }.toggleStyle(.switch).controlSize(.small).tint(tint)
            Divider()
            VStack(alignment:.leading,spacing:9) {
                Text(L("Recent actions")).font(.system(size:12,weight:.semibold)).foregroundStyle(.secondary)
                if model.history.isEmpty {
                    Text(L("Double-tap the earcup or swipe to see the result here.")).foregroundStyle(.secondary)
                        .font(.system(size:12)).fixedSize(horizontal:false,vertical:true).frame(maxWidth:.infinity, minHeight:65, alignment:.leading)
                } else {
                    ForEach(model.history) { record in
                        HStack(spacing:9) {
                            Image(systemName:record.action.symbol).font(.system(size:14,weight:.medium)).foregroundStyle(tint).frame(width:20)
                            VStack(alignment:.leading,spacing:2) {
                                Text(record.action.title).font(.system(size:13,weight:.medium))
                                Text(record.detail).font(.system(size:11)).foregroundStyle(.secondary)
                            }
                            Spacer()
                            Text(record.time,style:.time).font(.system(size:11)).monospacedDigit().foregroundStyle(.secondary)
                        }.transition(.opacity)
                    }
                }
            }.frame(maxWidth:.infinity,minHeight:132,alignment:.topLeading)
                .animation(reduceMotion ? nil : .easeOut(duration:0.16),value:model.history.first?.id)
        }
    }

    private func row(_ title:String,_ symbol:String,_ binding:Binding<Bool>) -> some View {
        Toggle(isOn:binding) {
            HStack(spacing:10) {
                Image(systemName:symbol).font(.system(size:15)).foregroundStyle(.secondary).frame(width:19)
                    .accessibilityHidden(true)
                Text(title).font(.system(size:13)).fixedSize(horizontal:false,vertical:true)
                Spacer()
            }.contentShape(Rectangle())
        }.accessibilityLabel(title)
    }
}

struct AppSettings: View {
    @ObservedObject private var language = I18n.shared
    let tint: Color
    @State private var login = LoginItem()
    var body: some View {
        VStack(alignment:.leading,spacing:12) {
            HStack {
                Text(L("Language"))
                Spacer()
                Picker(L("Language"),selection:$language.selection) {
                    Text(L("System")).tag("system")
                    ForEach(I18n.supported,id:\.self) { code in
                        Text(I18n.displayName(code)).tag(code)
                    }
                }.pickerStyle(.menu).labelsHidden().fixedSize().accessibilityLabel(L("Language"))
                    .help(L("Permission prompts follow the macOS language."))
            }
            Divider()
            Toggle(isOn:Binding(
                get:{ login.status == .enabled },
                set:{ on in
                    if on && login.status == .requiresApproval { SMAppService.openSystemSettingsLoginItems() }
                    else { login.set(on) }
                }
            )) {
                Text(L("Open at login")).font(.system(size:13)).frame(maxWidth:.infinity,alignment:.leading)
                    .contentShape(Rectangle())
            }.toggleStyle(.switch).controlSize(.small).tint(tint)
                .help(L("Show the headphones icon in the menu bar when you sign in."))
            if login.status == .requiresApproval || login.failed {
                Text(login.status == .requiresApproval
                    ? L("Allow XMDial to open at login in System Settings.")
                    : L("Could not change login settings. Check Login Items in System Settings."))
                    .font(.system(size:12)).foregroundStyle(.secondary).fixedSize(horizontal:false,vertical:true)
                HStack {
                    Button(L("Login Items")) { SMAppService.openSystemSettingsLoginItems() }
                    if login.status == .requiresApproval {
                        Button(L("Cancel request")) { login.set(false) }
                    }
                }.controlSize(.small)
            }
        }.frame(maxWidth:.infinity,alignment:.leading)
        .onAppear { login.refresh() }
        .onReceive(NotificationCenter.default.publisher(for:NSApplication.didBecomeActiveNotification)) { _ in login.refresh() }
    }
}

struct PowerPanel: View {
    @ObservedObject var model: XMDialModel
    let tint: Color
    private var sony: Sony { model.sony }
    private var power: PowerState { sony.power }
    private var plan: PowerPlan { power.plan }
    private var unlimited: Bool { power.unlimited && power.draft == nil }
    private var sensorReady: Bool { [0,2,3,4].contains(sony.sensor) }
    private var invalid: Bool { power.draft != nil && power.draftMinutes == nil }

    private var status: String {
        if !sony.listening { return sony.status }
        if power.error != nil { return L("Check power settings") }
        if power.hardware == nil { return L("Power status unavailable") }
        if power.expected != nil { return L("Waiting for confirmation") }
        if power.validDraft(sensor:sony.sensor) != nil { return L("Updating…") }
        if power.unlimited { return L("Auto power off disabled") }
        if plan.choice == .standard { return L("After 15 min · Sony") }
        if plan.sentAt != nil { return L("Power-off command sent") }
        if let end = plan.deadline {
            let left = max(0,Int(ceil(end - ProcessInfo.processInfo.systemUptime)))
            if left == 0 { return L("Checking wear sensor") }
            return L("Time left {0}",String(format:"%d:%02d:%02d", left / 3600, (left / 60) % 60, left % 60))
        }
        return L("After {0} min · XMDial",plan.minutes)
    }

    var body: some View {
        VStack(alignment:.leading,spacing:14) {
            VStack(alignment:.leading,spacing:10) {
                Text(L("Power off after removal")).font(.system(size:13,weight:.semibold))
                HStack(spacing:8) {
                    HStack(spacing:5) {
                        TextField("—",text:Binding(get:{power.minuteText},set:sony.editPowerMinutes))
                            .textFieldStyle(.plain).multilineTextAlignment(.trailing)
                            .font(.system(size:18,weight:.medium)).monospacedDigit()
                            .accessibilityLabel(L("Minutes until power off after removal"))
                            .onSubmit { sony.finishPowerEdit() }
                        Text(L("min")).foregroundStyle(.secondary).font(.system(size:12))
                    }.padding(.horizontal,10).frame(width:106,height:37)
                        .background(Color.primary.opacity(0.055),in:RoundedRectangle(cornerRadius:9))
                        .overlay(RoundedRectangle(cornerRadius:9).stroke(invalid ? Color.orange : Color.secondary.opacity(0.22)))
                    Button {
                        if !unlimited { sony.setPower(.never) }
                    } label: {
                        Image(systemName:"infinity").font(.system(size:18,weight:.semibold))
                            .foregroundStyle(unlimited ? tint : Color.primary).frame(width:45,height:37)
                            .background(unlimited ? tint.opacity(0.15) : Color.primary.opacity(0.055),in:RoundedRectangle(cornerRadius:9))
                            .overlay(RoundedRectangle(cornerRadius:9).stroke(unlimited ? tint : .clear))
                            .contentShape(Rectangle())
                    }.buttonStyle(.plain)
                        .accessibilityLabel(L("Stay on after removal"))
                        .accessibilityAddTraits(unlimited ? .isSelected : [])
                        .accessibilityValue(unlimited ? L("Enabled") : L("Disabled"))
                        .help(L("Disable auto power off on the headphones"))
                    Spacer(minLength:0)
                }.disabled(!sony.canSetPower)
                if invalid {
                    Text(L("Enter a whole number from 1 to 1440.")).font(.caption).foregroundStyle(.orange)
                } else if !unlimited && !sensorReady && (power.draftMinutes ?? plan.minutes) != 15 {
                    Text(L("The timer requires wear sensor data.")).font(.caption).foregroundStyle(.orange)
                }
            }
            HStack(spacing:10) {
                Image(systemName:unlimited ? "infinity" : "timer").foregroundStyle(tint)
                    .font(.system(size:17,weight:.medium)).frame(width:24)
                Text(status).monospacedDigit().font(.system(size:13,weight:.semibold))
                    .fixedSize(horizontal:false,vertical:true)
                Spacer(minLength:0)
            }.padding(12).background(tint.opacity(0.09),in:RoundedRectangle(cornerRadius:12))
            if let error = power.error {
                Text(L(error)).font(.caption).foregroundStyle(.orange).fixedSize(horizontal:false,vertical:true)
            }
            VStack(alignment:.leading,spacing:9) {
                if !unlimited && (power.draftMinutes ?? plan.minutes) != 15 {
                    Label(L("Keep the Mac awake and XMDial connected. Put the headphones back on to cancel the timer."),systemImage:"laptopcomputer")
                }
                Label(L("The ∞ button disables auto power off on the headphones, even without your Mac."),systemImage:"infinity")
                if power.needsRestore {
                    Text(L("The Sony timer is temporarily disabled. If disconnected, check the setting after reconnecting.")).foregroundStyle(.orange)
                }
            }.font(.system(size:12)).foregroundStyle(.secondary).fixedSize(horizontal:false,vertical:true)
            if plan.choice != .standard || power.error != nil {
                Button(L("Restore Sony’s 15 minutes")) { sony.setPower(.standard) }
                    .buttonStyle(.link).disabled(!sony.canSetPower)
            }
        }
        .onDisappear { sony.finishPowerEdit() }
    }
}

struct SoundPanel: View {
    @ObservedObject var model: XMDialModel
    let tint: Color
    @State private var dragged: Double?
    @State private var applyLevel: DispatchWorkItem?
    private var state: Sound { model.sony.sound }
    private var noise: Noise? { state.noise }

    private func update(_ body: (inout Noise) -> Void) {
        guard var n = noise else { return }
        body(&n)
        if n != noise { model.sony.apply(.noise(n)) }
    }
    private func commitLevel() {
        applyLevel?.cancel()
        if let level = dragged, noise?.mode == .ambient, model.sony.sensor != 4 {
            update { $0.level = Int(level.rounded()) }
        }
        dragged = nil
    }
    private func feature(_ name: String, detail: String, value: Bool?, set: @escaping (Bool) -> Void) -> some View {
        HStack(spacing:5) {
            Text(name).font(.system(size:12.5,weight:.medium)).lineLimit(1).minimumScaleFactor(0.9)
            Spacer(minLength:0)
            if let value {
                Toggle(name,isOn:Binding(get:{value},set:set)).labelsHidden().accessibilityLabel(name)
                    .toggleStyle(.switch).controlSize(.small).tint(tint)
            } else { Text("—").foregroundStyle(.secondary) }
        }.frame(maxWidth:.infinity).help(detail)
    }

    var body: some View {
        VStack(alignment:.leading,spacing:15) {
            if model.sony.features.contains(.noise) {
                HStack(spacing:7) {
                    ForEach(Mode.allCases,id:\.self) { mode in
                        let selected = mode == noise?.mode
                        Button { update { $0.mode = mode } } label: {
                            VStack(spacing:7) {
                                Image(systemName:mode.icon).font(.system(size:18,weight:.medium)).frame(height:21)
                                Text(L(mode.rawValue)).font(.system(size:11.5,weight:.medium)).lineLimit(1).minimumScaleFactor(0.85)
                            }.frame(maxWidth:.infinity).frame(height:60)
                                .foregroundStyle(selected ? tint : Color.primary)
                                .background(selected ? tint.opacity(0.14) : Color.primary.opacity(0.045),in:RoundedRectangle(cornerRadius:12))
                                .overlay(RoundedRectangle(cornerRadius:12).stroke(selected ? tint.opacity(0.55) : Color.primary.opacity(0.06),lineWidth:1))
                                .contentShape(Rectangle())
                        }.buttonStyle(.plain).disabled(noise == nil || model.sony.sensor == 4)
                            .accessibilityValue(selected ? L("Selected") : "")
                            .help(mode == .anc ? L("The headphones adjust noise cancellation automatically.") : L(mode.rawValue))
                    }
                }
                if model.sony.sensor == 4 {
                    Text(L("Put the headphones on to change modes. Noise cancellation is off while they are off your head."))
                        .font(.system(size:12)).foregroundStyle(.secondary).fixedSize(horizontal:false,vertical:true)
                } else if let n = noise {
                    if n.mode == .ambient {
                        VStack(alignment:.leading,spacing:6) {
                            HStack {
                                Text(L("Ambient sound level")).font(.system(size:13,weight:.medium))
                                Spacer()
                                Text(L("{0} of 20",Int(dragged ?? Double(n.level)))).monospacedDigit().foregroundStyle(tint)
                            }
                            Slider(value:Binding(get:{dragged ?? Double(max(1,n.level))},set:{ value in
                                dragged = value
                                applyLevel?.cancel()
                                let ticket = model.sony.generation
                                let item = DispatchWorkItem {
                                    guard ticket == model.sony.generation else { dragged = nil; return }
                                    commitLevel()
                                }
                                applyLevel = item
                                DispatchQueue.main.asyncAfter(deadline:.now()+0.55,execute:item)
                            }),in:1...20,step:1,onEditingChanged:{ editing in if !editing { commitLevel() } })
                                .accessibilityLabel(L("Ambient sound level")).tint(tint)
                            if n.adaptive { Text(L("Automatic ambient sound adjustment is on.")).font(.caption).foregroundStyle(.secondary) }
                        }
                        feature(L("Focus on Voice"),detail:L("Let voices through while reducing background noise."),value:n.voice) { on in update { $0.voice = on } }
                    }
                }
            }
            if model.sony.features.contains(.modes) { ListeningPanel(model:model) }
            if model.sony.features.contains(.speech) || model.sony.features.contains(.dsee) {
                HStack(spacing:14) {
                    if model.sony.features.contains(.speech) {
                        feature("Speak-to-Chat",detail:L("Pause music while you speak."),value:state.speech) { model.sony.apply(.speech($0)) }
                    }
                    if model.sony.features.contains(.speech) && model.sony.features.contains(.dsee) { Divider().frame(height:17) }
                    if model.sony.features.contains(.dsee) {
                        feature("DSEE Extreme",detail:L("Automatically restore detail in compressed audio."),value:state.dsee) { model.sony.apply(.dsee($0)) }
                    }
                }.padding(.horizontal,2)
            }
            if let error = state.error {
                Text(L(error)).font(.caption).foregroundStyle(.orange).fixedSize(horizontal:false,vertical:true)
            } else if !model.sony.listening || !state.ready {
                Text(model.sony.listening ? L("Some settings are unavailable on this device.") : model.mode).font(.caption).foregroundStyle(.secondary)
            }
        }
        .disabled(!model.sony.listening || state.expected != nil || model.sony.playback.expected != nil)
        .onDisappear { applyLevel?.cancel(); dragged = nil }
    }
}
