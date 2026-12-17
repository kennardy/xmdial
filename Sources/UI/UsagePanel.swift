import SwiftUI

struct UsagePanel: View {
    @ObservedObject var model: XMDialModel
    let tint: Color
    private var usage: Usage { model.usage }
    private var sessions: [ListeningSession] { usage.history.sessions }
    private static var time: DateFormatter { formatter("HH:mm") }
    private static var date: DateFormatter { formatter("d MMM") }
    private static var weekday: DateFormatter { formatter("EE") }
    private static func formatter(_ pattern: String) -> DateFormatter {
        let f = DateFormatter()
        f.locale = Locale(identifier:I18n.code)
        f.timeZone = .autoupdatingCurrent
        if pattern == "d MMM" { f.setLocalizedDateFormatFromTemplate("MMMd") }
        else { f.dateFormat = pattern }
        return f
    }

    private func duration(_ seconds: TimeInterval) -> String {
        if seconds <= 0 { return L("0 min") }
        if seconds < 60 { return L("< 1 min") }
        let minutes = Int(seconds / 60)
        if minutes < 60 { return L("{0} min",minutes) }
        if minutes % 60 == 0 { return L("{0} h",minutes / 60) }
        return L("{0} h {1} min",minutes / 60,minutes % 60)
    }
    private func estimate(_ b: BatteryReading) -> String {
        if b.charging == true { return b.level == 100 ? L("Fully charged") : L("Charging") }
        if b.level == 0 { return L("Charge soon") }
        let f = usage.forecast(b.level)
        let step: Double = f.seconds < 3600 ? 300 : 900
        let rounded = (f.seconds / step).rounded(.down) * step
        guard rounded > 0 else { return L("Under 5 min") }
        return f.personalized ? "≈ " + duration(rounded) : L("Up to {0}",duration(rounded))
    }
    private var forecast: some View {
        HStack(spacing:16) {
            if let b = model.sony.battery {
                let ink = b.level < 20 ? Color.orange : tint
                let learned = usage.forecast(b.level).personalized
                ZStack {
                    Circle().stroke(ink.opacity(0.17),lineWidth:5)
                    Circle().trim(from:0,to:CGFloat(b.level)/100)
                        .stroke(ink,style:StrokeStyle(lineWidth:5,lineCap:.round))
                        .rotationEffect(.degrees(-90))
                    Text("\(b.level)%").font(.system(size:15,weight:.semibold)).monospacedDigit()
                }.frame(width:58,height:58).padding(3)
                VStack(alignment:.leading,spacing:3) {
                    Text(b.charging == true ? L("Battery") : L("Estimated play time")).font(.system(size:12)).foregroundStyle(.secondary)
                    Text(estimate(b)).font(.system(size:22,weight:.semibold)).monospacedDigit()
                        .lineLimit(1).minimumScaleFactor(0.73)
                    if b.charging != true && b.level > 0 {
                        Text(learned ? L("Based on your usage") : L("Based on Sony’s AAC figures"))
                            .font(.system(size:11.5)).foregroundStyle(tint)
                    }
                }
            } else {
                Image(systemName:"battery.0percent").font(.title2).foregroundStyle(.secondary)
                Text(L("Connect your headphones for an estimate."))
                    .foregroundStyle(.secondary).fixedSize(horizontal:false,vertical:true)
            }
        }.frame(maxWidth:.infinity,alignment:.leading).padding(14)
            .background(tint.opacity(0.085),in:RoundedRectangle(cornerRadius:13))
            .help(L("Time depends on battery level and mode. EQ and DSEE can reduce it. XMDial learns from your usage."))
            .accessibilityElement(children:.combine)
    }

    private func total(_ title: String, _ amount: TimeInterval) -> some View {
        VStack(spacing:5) {
            Text(title).font(.system(size:12)).foregroundStyle(.secondary)
            Text(duration(amount)).font(.system(size:15,weight:.semibold)).monospacedDigit()
                .lineLimit(1).minimumScaleFactor(0.7)
        }.frame(maxWidth:.infinity).accessibilityElement(children:.combine)
    }

    private func weekChart(_ days: [ListeningSummary.Day]) -> some View {
        let peak = max(60,days.map(\.seconds).max() ?? 0)
        return HStack(alignment:.bottom,spacing:2) {
            ForEach(days) { day in
                let today = day.id == days.last?.id
                let label = Self.date.string(from:day.id) + " · " + duration(day.seconds)
                VStack(spacing:5) {
                    ZStack(alignment:.bottom) {
                        RoundedRectangle(cornerRadius:4).fill(Color.primary.opacity(0.055))
                        if day.seconds > 0 {
                            RoundedRectangle(cornerRadius:4).fill(tint.opacity(today ? 1 : 0.53))
                                .frame(height:max(3,CGFloat(day.seconds / peak) * 51))
                        }
                    }.frame(width:21,height:51)
                    Text(Self.weekday.string(from:day.id).capitalized)
                        .font(.system(size:11.5,weight:today ? .semibold : .regular))
                        .foregroundStyle(today ? tint : Color.secondary)
                }.frame(maxWidth:.infinity).contentShape(Rectangle())
                    .help(label).accessibilityElement(children:.ignore).accessibilityLabel(label)
            }
        }
    }

    private func row(_ session: ListeningSession, live: Bool) -> some View {
        let cal = Calendar.autoupdatingCurrent
        let start = session.start
        let day = cal.isDateInToday(start) ? L("Today") : (cal.isDateInYesterday(start) ? L("Yesterday") : Self.date.string(from:start))
        let end = live ? L("now") : Self.time.string(from:session.end)
        let interval = Self.time.string(from:start) + " – " + end
        let dayChange = !live && !cal.isDate(start,inSameDayAs:session.end)
        return HStack(spacing:7) {
            Text(day).foregroundStyle(.secondary).frame(width:72,alignment:.leading)
            Text(interval + (dayChange ? " +1" : "")).foregroundStyle(live ? tint : .primary)
            Spacer(minLength:0)
            Text(session.duration < 60 ? L("{0} sec",Int(session.duration)) : duration(session.duration)).fontWeight(.medium)
        }.font(.system(size:12)).monospacedDigit().lineLimit(1).minimumScaleFactor(0.73)
            .frame(height:33).accessibilityElement(children:.combine)
    }

    var body: some View {
        let summary = ListeningSummary(sessions,now:Date())
        VStack(alignment:.leading,spacing:15) {
            forecast
            HStack(spacing:2) {
                total(L("Today"),summary.today)
                Divider().frame(height:28)
                total(L("7 days"),summary.week)
                Divider().frame(height:28)
                total(L("30 days"),summary.month)
            }.help(L("Including today, in local time"))
            if summary.week > 0 { weekChart(summary.days) }
            Divider()
            HStack {
                Text(L("Sessions")).font(.system(size:13,weight:.semibold))
                Spacer()
                Text(L("Last 30 days")).font(.system(size:11.5)).foregroundStyle(.secondary)
            }
            if sessions.isEmpty {
                VStack(spacing:8) {
                    Image(systemName:"waveform").font(.system(size:22,weight:.medium)).foregroundStyle(tint)
                    Text(L("No sessions yet")).font(.system(size:13,weight:.medium))
                    Text(L("Put on your headphones and play music on your Mac.\nXMDial will start tracking automatically."))
                        .font(.system(size:12)).multilineTextAlignment(.center).foregroundStyle(.secondary)
                        .fixedSize(horizontal:false,vertical:true)
                }.frame(maxWidth:.infinity).padding(.vertical,17)
                    .background(Color.primary.opacity(0.045),in:RoundedRectangle(cornerRadius:12))
            } else {
                ScrollView {
                    LazyVStack(spacing:0) {
                        ForEach(sessions.reversed()) { session in
                            row(session,live:usage.active && session.id == sessions.last?.id)
                            if session.id != sessions.first?.id { Divider() }
                        }
                    }.padding(.horizontal,10)
                }.frame(height:CGFloat(min(4,sessions.count)) * 33.5)
                    .background(Color.primary.opacity(0.045),in:RoundedRectangle(cornerRadius:12))
                    .clipShape(RoundedRectangle(cornerRadius:12))
                Text(L("Counts playback on this Mac while the headphones are worn and XMDial is active."))
                    .font(.system(size:11.5)).foregroundStyle(.secondary).fixedSize(horizontal:false,vertical:true)
            }
        }
    }
}
