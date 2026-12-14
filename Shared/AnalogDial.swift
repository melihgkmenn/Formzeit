import SwiftUI

struct ClassicDialPlate: View, Equatable {
  var style: DialStyle = .solar
  var city: ClockCity = .local
  var night = false
  var movement: ClockMovement = .mechanical
  var showBrand = true
  var lume: Color = Color(hex: 0x8DE6CE)
  var customColor: UInt32?

  var body: some View {
    Canvas { context, size in
      let side = min(size.width, size.height)
      let center = CGPoint(x: size.width / 2, y: size.height / 2)
      let radius = side / 2
      let design = DialDesign(form: .classic, style: style, customColor: customColor)
      let ink = night ? lume : design.ink
      let face = night ? Color(hex: 0x090F0D) : design.color
      let dialRect = CGRect(x: center.x - radius, y: center.y - radius, width: side, height: side)
      context.fill(Path(ellipseIn: dialRect), with: .color(face))
      context.stroke(Path(ellipseIn: dialRect.insetBy(dx: side * 0.006, dy: side * 0.006)), with: .color(ink.opacity(night ? 0.08 : 0.12)), lineWidth: side * 0.002)
      func point(_ angle: Double, _ distance: Double) -> CGPoint {
        CGPoint(x: center.x + sin(angle) * distance, y: center.y - cos(angle) * distance)
      }
      for tick in 0..<60 {
        let angle = Double(tick) * .pi / 30
        let major = tick % 5 == 0
        var line = Path()
        line.move(to: point(angle, radius * (major ? 0.83 : 0.866)))
        line.addLine(to: point(angle, radius * 0.91))
        context.stroke(line, with: .color(ink.opacity(major ? 0.95 : (night ? 0.28 : 0.5))), style: StrokeStyle(lineWidth: side * (major ? 0.012 : 0.0035), lineCap: .round))
        if major && !night {
          var highlight = Path()
          highlight.move(to: point(angle, radius * 0.837))
          highlight.addLine(to: point(angle, radius * 0.903))
          context.stroke(highlight, with: .color(.white.opacity(0.8)), style: StrokeStyle(lineWidth: side * 0.005, lineCap: .round))
        }
      }
      for number in 1...12 {
        let position = point(Double(number) * .pi / 6, radius * 0.689)
        context.draw(Text("\(number)").font(.system(size: side * 0.071, weight: .regular, design: .rounded)).foregroundStyle(ink), at: position)
      }
      if showBrand {
        context.draw(Text("FORMZEIT").font(.system(size: side * 0.026, weight: .semibold, design: .monospaced)).tracking(side * 0.005).foregroundStyle(night ? FormzeitBrand.lightAmber : style.brandColor), at: CGPoint(x: center.x, y: center.y - side * 0.155))
        context.draw(Text(movement == .mechanical ? "M E C H A N I C A L" : "F O R M  &  T I M E").font(.system(size: side * 0.017, weight: .medium)).foregroundStyle(ink.opacity(0.55)), at: CGPoint(x: center.x, y: center.y + side * 0.19))
        context.draw(Text(city.title).font(.system(size: side * 0.019, weight: .medium)).tracking(side * 0.003).foregroundStyle(ink.opacity(0.6)), at: CGPoint(x: center.x, y: center.y + side * 0.225))
      }
    }
    .aspectRatio(1, contentMode: .fit)
    .accessibilityHidden(true)
  }
}
