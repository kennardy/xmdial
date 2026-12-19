import SwiftUI

struct SpatialStage: View {
    @ObservedObject var direction: HeadDirection
    @Binding var width: Double
    let tracking: Bool
    let ready: Bool
    let tint: Color
    let center: () -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(spacing: 5) {
            HStack {
                Text(L("Scene width")).fontWeight(.medium)
                Spacer()
                Text(width, format: .percent.precision(.fractionLength(0)))
                    .foregroundStyle(.secondary).monospacedDigit()
            }
            StageDiagram(width: width, heading: ready && !reduceMotion ? direction.yaw : 0, tint: tint)
                .frame(height: 94).accessibilityHidden(true)
            Slider(value: $width, in: 0...1)
                .accessibilityLabel(L("Scene width"))
                .accessibilityHint(L("Move the two sound sources farther apart or closer together."))
                .tint(tint)
            if tracking {
                Divider().padding(.vertical, 2)
                HStack {
                    Image(systemName: "location.north.fill").foregroundStyle(tint)
                        .rotationEffect(.degrees(ready && !reduceMotion ? Double(direction.yaw) : 0))
                        .frame(width: 18)
                    Text(ready ? "\(direction.yaw)°" : "—").monospacedDigit()
                        .foregroundStyle(.secondary)
                    Spacer()
                    Button(L("Recenter"), action: center).disabled(!ready)
                }
            }
        }
        .padding(11).background(tint.opacity(0.08), in: RoundedRectangle(cornerRadius: 12))
    }
}

// A schematic stereo field. The two sources stay fixed in the room when
// the listener turns. Only measured yaw rotates the head, never the prediction.
private struct StageDiagram: View {
    let width: Double
    let heading: Int
    let tint: Color

    var body: some View {
        Canvas { context, size in
            let x = size.width / 2
            let listener = CGPoint(x: x, y: size.height - 22)
            let radius = x - 21
            let spread = 36 + (radius - 36) * CGFloat(width)
            let y = 16 + 28 * pow(spread / radius, 2)
            let left = CGPoint(x: x - spread, y: y)
            let right = CGPoint(x: x + spread, y: y)
            let control = CGPoint(x: x, y: 32 - y)

            func circle(_ center: CGPoint, _ r: CGFloat) -> Path {
                Path(ellipseIn: CGRect(x: center.x-r, y: center.y-r, width: r*2, height: r*2))
            }
            for offset in [0.0, 17.0, 34.0] {
                var guide = Path()
                guide.move(to: CGPoint(x: x-radius, y: 44+offset))
                guide.addQuadCurve(to: CGPoint(x: x+radius, y: 44+offset),
                                   control: CGPoint(x: x, y: -12+offset))
                context.stroke(guide, with: .color(tint.opacity(0.16)), lineWidth: 1)
            }
            var fan = Path()
            fan.move(to: left)
            fan.addQuadCurve(to: right, control: control)
            context.stroke(fan, with: .color(tint.opacity(0.85)), lineWidth: 2)
            fan.addLine(to: listener)
            fan.closeSubpath()
            context.fill(fan, with: .linearGradient(
                Gradient(colors: [tint.opacity(0.22), tint.opacity(0.025)]),
                startPoint: CGPoint(x: x, y: 16), endPoint: listener))
            var rays = Path()
            rays.move(to: left)
            rays.addLine(to: listener)
            rays.addLine(to: right)
            context.stroke(rays, with: .color(tint.opacity(0.6)), style: StrokeStyle(lineWidth: 1, dash: [3, 3]))

            for (point, channel) in [(left, "L"), (right, "R")] {
                context.fill(circle(point, 15), with: .color(tint.opacity(0.14)))
                context.fill(circle(point, 11), with: .color(tint))
                let text = Text(verbatim: channel).font(.system(size: 11, weight: .bold, design: .rounded))
                    .foregroundStyle(Color(nsColor: .windowBackgroundColor))
                context.draw(text, at: point)
            }
            context.translateBy(x: listener.x, y: listener.y)
            context.rotate(by: .degrees(Double(heading)))
            var beam = Path()
            beam.move(to: .zero)
            beam.addLine(to: CGPoint(x: -10, y: -38))
            beam.addLine(to: CGPoint(x: 10, y: -38))
            beam.closeSubpath()
            context.fill(beam, with: .linearGradient(
                Gradient(colors: [tint.opacity(0.65), tint.opacity(0)]),
                startPoint: .zero, endPoint: CGPoint(x: 0, y: -38)))
            context.fill(circle(.zero, 12), with: .color(Color(nsColor: .windowBackgroundColor)))
            context.stroke(circle(.zero, 12), with: .color(tint.opacity(0.8)), lineWidth: 1.5)
            for side in [-1.0, 1.0] {
                let cup = CGRect(x: side * 14 - 2.5, y: -6, width: 5, height: 12)
                context.fill(Path(roundedRect: cup, cornerRadius: 2.5), with: .color(tint))
            }
            var nose = Path()
            nose.move(to: CGPoint(x: 0, y: -18))
            nose.addLine(to: CGPoint(x: 4, y: -11))
            nose.addLine(to: CGPoint(x: -4, y: -11))
            nose.closeSubpath()
            context.fill(nose, with: .color(tint))
            let mark = Image(systemName: "headphones")
            var icon = context.resolve(mark)
            icon.shading = .color(.primary)
            context.draw(icon, in: CGRect(x: -7, y: -7, width: 14, height: 14))
        }
        .allowsHitTesting(false)
    }
}
