import SwiftUI

private struct ChoiceTile<Content:View>: View {
    let selected: Bool
    let tint: Color
    let action: () -> Void
    @ViewBuilder var label: () -> Content
    var body: some View {
        Button(action:action) {
            label()
                .frame(maxWidth:.infinity)
                .foregroundStyle(selected ? tint : Color.primary)
                .background(selected ? tint.opacity(0.14) : Color.primary.opacity(0.05),in:RoundedRectangle(cornerRadius:9))
                .overlay(RoundedRectangle(cornerRadius:9).stroke(selected ? tint.opacity(0.55) : Color.clear,lineWidth:1))
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}

struct ListeningPanel: View {
    @ObservedObject var model: XMDialModel
    let tint: Color
    private var state: Playback { model.sony.playback }
    var body: some View {
        let (mode,room) = state.displayedMode
        VStack(alignment:.leading,spacing:6) {
            HStack(spacing:6) {
                Text(L("Listening mode")).font(.system(size:12,weight:.semibold)).foregroundStyle(.secondary).lineLimit(1).minimumScaleFactor(0.8)
                Spacer(minLength:0)
                if state.modesReady && mode == .bgm {
                    Picker(L("BGM room"),selection:Binding(
                        get:{ room },set:{ model.sony.change(.mode(.bgm,$0)) }
                    )) {
                        ForEach(Room.allCases,id:\.self) { item in
                            Label(item.title,systemImage:item.icon).tag(item)
                        }
                    }.labelsHidden().pickerStyle(.menu).controlSize(.small).fixedSize()
                        .accessibilityLabel(L("BGM room"))
                }
            }.frame(height:22)
            if state.modesReady {
                Picker(L("Listening mode"),selection:Binding(
                    get:{ mode },set:{ model.sony.change(.mode($0,room)) }
                )) {
                    ForEach(ListeningMode.allCases,id:\.self) { item in Text(L(item.rawValue)).tag(item) }
                }.pickerStyle(.segmented).labelsHidden()
            } else {
                Text(L("Waiting for listening modes.")).font(.caption).foregroundStyle(.secondary)
            }
        }.allowsHitTesting(model.sony.canPlayChange)
    }
}

struct SourcesPanel: View {
    @ObservedObject var model: XMDialModel
    let tint: Color
    private var sony: Sony { model.sony }
    var body: some View {
        VStack(alignment:.leading,spacing:12) {
            HStack {
                Text(L("Connected devices")).font(.system(size:14,weight:.semibold))
                Spacer()
                Button { sony.refreshSources() } label: { Image(systemName:"arrow.clockwise") }
                    .buttonStyle(.plain).help(L("Refresh devices")).accessibilityLabel(L("Refresh devices"))
                    .disabled(!sony.canPlayChange)
            }
            if let list = sony.playback.sources, !list.isEmpty {
                VStack(spacing:0) {
                    ForEach(list) { source in
                        if source.id != list.first?.id { Divider().padding(.leading,46) }
                        sourceRow(source, switchable:list.count > 1)
                    }
                }.padding(.horizontal,12).background(Color.primary.opacity(0.045),in:RoundedRectangle(cornerRadius:12))
                Text(list.count == 1
                    ? L("Connect a second device using Multipoint to switch sources.")
                    : L("Choose a source. If playback is paused, start it on that device."))
                    .font(.system(size:12)).foregroundStyle(.secondary).fixedSize(horizontal:false,vertical:true)
            } else {
                Text(!sony.listening ? sony.status : L("No connected sources reported."))
                    .font(.system(size:12)).foregroundStyle(.secondary)
            }
        }
        .onAppear { sony.refreshSources() }
    }

    private func sourceRow(_ source:Source, switchable:Bool) -> some View {
        let selected = source.active
        let pending = sony.playback.expected == .source(source.id)
        return HStack(spacing:11) {
            Image(systemName:source.icon).font(.system(size:20,weight:.medium))
                .foregroundStyle(selected ? tint : Color.secondary).frame(width:27)
            VStack(alignment:.leading,spacing:3) {
                Text(source.name).font(.system(size:13,weight:.medium)).lineLimit(2).truncationMode(.middle)
                Text(pending ? L("Switching…") : selected ? L("Audio source") : L("Connected"))
                    .font(.system(size:12)).foregroundStyle(selected ? tint : Color.secondary)
            }
            Spacer(minLength:0)
            if selected {
                Image(systemName:"speaker.wave.2.fill").foregroundStyle(tint)
            } else if switchable {
                Button(L("Play here")) { sony.change(.source(source.id)) }
                    .controlSize(.small).disabled(!sony.canPlayChange)
                    .accessibilityLabel(L("Play from {0}",source.name))
            }
        }.padding(.vertical,13)
    }
}

private func gain(_ n:Int) -> String { n > 0 ? "+\(n)" : String(n) }

private struct ResponseGraph: View {
    let curve: Curve
    let tint: Color
    let editing: Bool
    var set: (Int,Int) -> Void

    private func column(_ i:Int, height:CGFloat) -> some View {
        let value = curve.values[i]
        let y = height * CGFloat(6-value) / 12
        return ZStack(alignment:.top) {
            if editing { Capsule().fill(Color.primary.opacity(0.07)).frame(width:3,height:height) }
            Circle().fill(tint).frame(width:editing ? 13 : 5, height:editing ? 13 : 5)
                .overlay(Circle().stroke(.background,lineWidth:editing ? 1.5 : 0))
                .offset(y:y - (editing ? 6.5 : 2.5))
        }.frame(maxWidth:.infinity,minHeight:height,maxHeight:height,alignment:.top)
        .contentShape(Rectangle())
        .gesture(DragGesture(minimumDistance:0).onChanged { event in
            if editing { set(i,Int((6 - 12 * event.location.y / height).rounded())) }
        })
        .allowsHitTesting(editing)
        .accessibilityElement(children:.ignore)
        .accessibilityLabel(L("{0} Hz",Curve.frequencies[i].replacingOccurrences(of:"k",with:"000")))
        .accessibilityValue(gain(value))
        .accessibilityAdjustableAction { direction in
            if editing { set(i,value + (direction == .increment ? 1 : -1)) }
        }
    }

    var body: some View {
        let h:CGFloat = editing ? 113 : 56
        VStack(spacing:editing ? 12 : 8) {
            if editing {
                HStack(spacing:0) {
                    ForEach(0..<10,id:\.self) { i in
                        Text(gain(curve.values[i])).monospacedDigit().frame(maxWidth:.infinity)
                            .font(.system(size:11,weight:.medium)).foregroundStyle(tint)
                    }
                }
            }
            GeometryReader { geo in
                let step = geo.size.width / 10
                let points = curve.values.enumerated().map { index,v in
                    CGPoint(x:(CGFloat(index)+0.5)*step,y:h * CGFloat(6-v)/12)
                }
                ZStack {
                    Path { p in
                        p.move(to:CGPoint(x:0,y:h/2))
                        p.addLine(to:CGPoint(x:geo.size.width,y:h/2))
                    }.stroke(Color.secondary.opacity(0.4),style:StrokeStyle(lineWidth:1,dash:[3,4]))
                    Path { p in
                        p.addLines(points)
                        p.addLine(to:CGPoint(x:step*9.5,y:h))
                        p.addLine(to:CGPoint(x:step*0.5,y:h))
                        p.closeSubpath()
                    }.fill(LinearGradient(colors:[tint.opacity(0.17),tint.opacity(0.01)],startPoint:.top,endPoint:.bottom))
                    Path { $0.addLines(points) }.stroke(tint,style:StrokeStyle(lineWidth:2,lineCap:.round,lineJoin:.round))
                    HStack(spacing:0) {
                        ForEach(0..<10,id:\.self) { i in column(i,height:h) }
                    }
                }
            }.frame(height:h)
            HStack(spacing:0) {
                ForEach(Curve.frequencies,id:\.self) { value in
                    Text(value).frame(maxWidth:.infinity).font(.system(size:10,weight:.medium)).foregroundStyle(.secondary)
                }
            }
        }.padding(.vertical,12).padding(.horizontal,3)
            .background(Color.primary.opacity(0.04),in:RoundedRectangle(cornerRadius:12))
    }
}

struct EqualizerPanel: View {
    @ObservedObject var model: XMDialModel
    let tint: Color
    @State private var editing = false
    @State private var draft: Curve?
    @State private var bassBase: Curve?
    @State private var destination: Preset?
    @State private var submitted: PlaybackChange?
    private var sony: Sony { model.sony }
    private var state: Playback { sony.playback }
    private var slots: [Preset] { state.presets.filter(\.editable) }
    private var selected: Preset? { state.eq?.preset }
    private var target: Preset {
        if let destination, slots.contains(destination) { return destination }
        if let selected, slots.contains(selected) { return selected }
        return slots.first ?? .custom
    }
    private var curve: Curve? { draft ?? state.eq?.curve }
    private func clear() { draft = nil; bassBase = nil; destination = nil; submitted = nil }
    private func setBass(_ n:Int, curve:Curve) {
        if bassBase == nil { bassBase = curve }
        draft = (bassBase ?? curve).changingBass(to:n)
    }

    var body: some View {
        VStack(alignment:.leading,spacing:13) {
            HStack {
                Text(L("Preset")).font(.system(size:13,weight:.semibold))
                if let name = selected?.title {
                    Text(name).foregroundStyle(.secondary).font(.system(size:12))
                }
                Spacer()
                if !slots.isEmpty && curve != nil {
                    Button(editing ? L("Collapse") : L("Customize")) { editing.toggle() }
                        .buttonStyle(.link)
                }
            }
            if let curve {
                ResponseGraph(curve:curve,tint:tint,editing:editing) { i,n in
                    bassBase = nil; draft = curve.changing(i,to:n)
                }
            }
            if state.eq != nil && !state.presets.isEmpty {
                LazyVGrid(columns:Array(repeating:GridItem(.flexible(),spacing:6),count:4),spacing:6) {
                    ForEach(state.presets,id:\.self) { preset in
                        ChoiceTile(selected:selected == preset,tint:tint,action:{
                            guard preset != selected else {return}
                            sony.change(.eq(preset,nil))
                        }) {
                            Text(preset.title).font(.system(size:12,weight:.medium)).lineLimit(1).minimumScaleFactor(0.8)
                                .padding(.vertical,8)
                        }
                    }
                }.disabled(draft != nil)
                if let curve, !slots.isEmpty {
                    VStack(spacing:5) {
                        HStack {
                            Text(L("Bass")).font(.system(size:13,weight:.medium))
                            Spacer()
                            Text(gain(curve.bass)).monospacedDigit().foregroundStyle(tint)
                        }
                        HStack(spacing:9) {
                            Button { setBass(curve.bass-1,curve:curve) } label: {Image(systemName:"minus")}
                                .accessibilityLabel(L("Decrease bass")).disabled(curve.bass <= -6)
                            Slider(value:Binding(get:{ Double(curve.bass) },set:{setBass(Int($0.rounded()),curve:curve)}),in:-6...6,step:1)
                                .accessibilityLabel(L("Bass")).tint(tint)
                            Button { setBass(curve.bass+1,curve:curve) } label: {Image(systemName:"plus")}
                                .accessibilityLabel(L("Increase bass")).disabled(curve.bass >= 6)
                        }.buttonStyle(.plain)
                    }.help(L("The first band’s gain. Adjusts 31, 63 and 125 Hz together."))
                    if editing || draft != nil {
                        Divider()
                        HStack {
                            Picker(L("Save to"),selection:Binding(get:{target},set:{destination=$0})) {
                                ForEach(slots,id:\.self) { slot in Text(slot.title).tag(slot) }
                            }.fixedSize()
                            Spacer()
                            Button(L("Reset")) { bassBase = nil; draft = .flat }
                        }.controlSize(.small)
                        HStack(spacing:8) {
                            Text(L("This changes the preset on the headphones.")).font(.caption).foregroundStyle(.secondary)
                                .fixedSize(horizontal:false,vertical:true)
                            Spacer(minLength:0)
                            Button(L("Cancel")) { clear(); editing = false }
                            Button(L("Apply")) {
                                let write = PlaybackChange.eq(target,curve)
                                submitted = write; sony.change(write)
                            }.buttonStyle(.borderedProminent).tint(tint)
                                .disabled(curve == state.eq?.curve && selected == target)
                        }.controlSize(.small)
                    }
                } else if curve == nil {
                    Text(L("The headphones did not return this preset’s band values.")).font(.caption).foregroundStyle(.secondary)
                }
            } else {
                Text(sony.listening ? L("No EQ data. Use the refresh button below.") : sony.status)
                    .foregroundStyle(.secondary).fixedSize(horizontal:false,vertical:true)
            }
        }
        .disabled(!sony.canPlayChange)
        .onChange(of:state.expected) { old,new in
            if let submitted, submitted == old, new == nil {
                if state.error == nil { clear() } else { self.submitted = nil }
            }
        }
        .onChange(of:state.eq) { _,_ in
            if submitted == nil { clear() }
        }
    }
}
