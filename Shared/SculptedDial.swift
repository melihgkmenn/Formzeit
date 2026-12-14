import SwiftUI

struct SculptedDial: View {
  let date: Date
  let style: DialStyle
  let city: ClockCity
  let night: Bool
  let movement: ClockMovement
  let showSeconds: Bool
  let lume: Color
  let form: DialForm
  var tilt: Double = 0
  var separation: Double = 0
  var customColor: UInt32?
  @Environment(\.locale) private var locale

  var body: some View {
    let model = DialModel(style: style, form: form, night: night, lume: lume, tilt: tilt, separation: separation, customColor: customColor)
    ZStack {
      DialBody(model: model).equatable()
      if form == .classic {
        ClassicDialPlate(style: style, city: city, night: night, movement: movement, lume: lume, customColor: customColor)
          .equatable()
          .scaleEffect(0.86)
          .scaleEffect(x: cos(tilt * .pi / 180), y: 1)
      }
      Canvas { context, size in
        model.prepare(&context, size)
        model.hands(&context, ClockReading(date: date, city: city, movement: movement), seconds: showSeconds && movement.showsSeconds)
      }
    }
    .aspectRatio(1, contentMode: .fit)
    .accessibilityElement(children: .ignore)
    .accessibilityLabel(Text("\(Text(form.title)) · \(Text(model.design.title))"))
    .accessibilityValue(Text("\(Text(city.title)), \(city.time(date, locale: locale))"))
  }
}

private struct DialBody: View, Equatable {
  let model: DialModel
  var body: some View {
    Canvas { context, size in
      model.prepare(&context, size)
      model.body(&context)
    }
  }
}

// Orthographic projection. Each layer has a physical height above the case.
// Rotate the viewing axis about Y, then project local XY paths at each Z.
struct DialModel: Equatable {
  let style: DialStyle
  let form: DialForm
  let night: Bool
  let lume: Color
  let tilt: Double
  let separation: Double
  let customColor: UInt32?
  var design: DialDesign { DialDesign(form: form, style: style, customColor: customColor) }
  var yaw: Double { tilt * .pi / 180 }
  var rise: Double { 104 * separation }
  var tint: Color { night ? design.color.mix(with: .black, by: 0.54) : design.color }
  var ink: Color { night ? lume : design.ink }
  var gold: Color { night ? lume : Color(hex: 0xFFBD31) }
  let radius = 184.0

  func prepare(_ c: inout GraphicsContext, _ size: CGSize) {
    let scale = min(size.width, size.height) / 400
    c.translateBy(x: size.width / 2, y: size.height / 2)
    c.scaleBy(x: scale, y: scale)
  }

  func layer(_ context: GraphicsContext, z: Double) -> GraphicsContext {
    var c = context
    c.translateBy(x: z * sin(yaw), y: 0)
    c.scaleBy(x: cos(yaw), y: 1)
    return c
  }

  func disc(_ r: Double, at p: CGPoint = .zero) -> Path {
    Path(ellipseIn: CGRect(x: p.x - r, y: p.y - r, width: 2*r, height: 2*r))
  }

  func polar(_ a: Double, _ r: Double) -> CGPoint {
    CGPoint(x: sin(a) * r, y: -cos(a) * r)
  }

  func shade(_ light: Double) -> Color {
    tint.mix(with: light < 0 ? .black : .white, by: abs(light) * (night && light > 0 ? 0.43 : 1))
  }

  func gradient(_ colors: [Color], _ start: CGPoint, _ end: CGPoint) -> GraphicsContext.Shading {
    .linearGradient(Gradient(colors: colors), startPoint: start, endPoint: end)
  }

  func body(_ context: inout GraphicsContext) {
    let top = CGPoint(x: -115, y: -155)
    let bottom = CGPoint(x: 110, y: 165)
    let face = outline
    let back = -26 - rise
    var shadow = layer(context, z: back)
    shadow.addFilter(.shadow(color: .black.opacity(0.32), radius: 11, x: 4, y: 10))
    shadow.fill(face, with: .color(shade(-0.62)))
    let metal = gradient([shade(-0.45), shade(0.24), shade(-0.25), shade(-0.62)],
                         CGPoint(x: 0, y: -radius), CGPoint(x: 0, y: radius))
    // Extrude the actual profile so scallops, teeth and corners continue along the case.
    let slices = max(1, Int(ceil(abs(sin(yaw)) * 10)))
    for i in 0..<slices {
      let z = back + 26 * Double(i) / Double(slices)
      layer(context, z: z).fill(face, with: metal)
    }
    if separation > 0 {
      let plate = layer(context, z: -rise)
      plate.fill(face, with: gradient([shade(0.52), shade(-0.52)], top, bottom))
      plate.fill(disc(166), with: .color(Color(hex: 0x26282B)))
      for ring in [46.0, 112, 150] {
        plate.stroke(disc(ring), with: .color(gold.opacity(0.55)), lineWidth: 3)
      }
      for i in 0..<60 {
        let a = Double(i) * .pi / 30
        plate.fill(disc(i.isMultiple(of: 5) ? 6 : 2, at: polar(a, 132)), with: .color(gold))
      }
      let shaft = CGRect(x: -rise * sin(yaw), y: -6, width: rise * sin(yaw) * 2, height: 12)
      context.fill(Path(shaft), with: gradient([gold, .white, gold, .brown], CGPoint(x: 0,y: -6), CGPoint(x: 0,y: 6)))
      // Front bearing and spindle appear above the dial, below the hands.
    }
    var c = layer(context, z: 0)
    c.fill(face, with: gradient([shade(0.5), tint, shade(-0.4)], top, bottom))
    c.clip(to: face)
    switch form {
    case .saddle, .tuck, .suedeFan, .lozenge, .patch, .suedeWave, .suedeBelt, .suedePetal, .suedeLoop, .suedeFold:
      suedeSurface(c)
    case .lens, .droplets, .ice, .porthole, .bubble, .vitrail, .hourglass, .marble, .glacier, .optics:
      glassSurface(c)
    case .colonnade, .dome, .bridge, .terrace, .skyline, .spiralStair, .portal, .pyramid, .viaduct, .pavilion:
      architectureSurface(c)
    case .daisy, .agave, .ginkgo, .sunflower, .tulip, .oliveBranch, .waterlily, .palm, .dandelion, .iris:
      botanySurface(c)
    case .chevron, .sunrise, .piano, .jewel, .labrys, .monument, .harlequin, .fountain, .medallion:
      decoSurface(c)
    case .spiral, .bloom: petals(&c)
    case .orbit:
      for i in 0..<6 {
        let r = radius - Double(i) * 27
        let p = CGPoint(x: Double(i) * -5, y: Double(i) * 4)
        let surface = disc(r, at: p)
        c.fill(surface, with: gradient([shade(0.5), tint, shade(-0.65)], polar(-0.6, r), polar(2.54, r)))
        c.fill(disc(r - 6, at: p), with: gradient([shade(-0.54), tint, shade(0.18)], polar(-0.6, r), polar(2.54, r)))
      }
    case .tide:
      for i in 0..<8 {
        let y = Double(i) * 49 - 159
        var band = Path()
        band.move(to: CGPoint(x: -200, y: y))
        band.addCurve(to: CGPoint(x: 200, y: y - 25), control1: CGPoint(x: -55, y: y - 156), control2: CGPoint(x: 50, y: y + 145))
        band.addLine(to: CGPoint(x: 200, y: 200))
        band.addLine(to: CGPoint(x: -200, y: 200))
        band.closeSubpath()
        let amount = 0.52 - Double(i) * 0.124
        var wave = c
        wave.addFilter(.shadow(color: .black.opacity(0.38), radius: 7, y: -5))
        wave.fill(band, with: gradient([shade(amount + 0.2), shade(amount), shade(amount - 0.2)], CGPoint(x: -175, y: y), CGPoint(x: 175, y: y)))
        c.stroke(band, with: .color(.white.opacity(0.44)), lineWidth: 2)
      }
    case .pleat:
      for i in 0..<48 {
        let a = Double(i) * .pi / 24
        let b = a + .pi / 24
        var fold = Path()
        fold.addLines([.zero, polar(a, 190), polar(b, 190)])
        fold.closeSubpath()
        let light = 0.22 * cos(a + 0.6 - yaw)
        let value = light + (i.isMultiple(of: 2) ? 0.23 : -0.27)
        c.fill(fold, with: gradient([shade(value - 0.22), shade(value + 0.16)], .zero, polar(a, 182)))
      }
    case .prism:
      // Alternating diamond facets share the same inner and outer vertices.
      for i in 0..<12 {
        let a = Double(i) * .pi / 6
        let left = polar(a - .pi/12, 109)
        let right = polar(a + .pi/12, 109)
        let end = polar(a, 196)
        let next = polar(a + .pi/6, 196)
        let intensity = cos(a - yaw) * 0.22
        for (points, value) in [([CGPoint.zero, left, end], intensity + 0.22),
                                ([CGPoint.zero, end, right], intensity - 0.28),
                                ([right, end, next], intensity + 0.08)] {
          var facet = Path()
          facet.addLines(points)
          facet.closeSubpath()
          c.fill(facet, with: gradient([shade(value - 0.2), shade(value + 0.24)], .zero, end))
        }
      }
    case .eclipse:
      let moon = CGPoint(x: 39 - yaw * 14, y: -31)
      c.fill(face, with: .radialGradient(Gradient(colors: [shade(-0.8), tint, shade(0.78), shade(-0.3)]),
                                        center: moon, startRadius: 80, endRadius: 229))
      c.fill(disc(150, at: moon), with: gradient([shade(-0.64), shade(-0.13), shade(0.28)], bottom, top))
      c.stroke(disc(150, at: moon), with: gradient([.clear, gold, .white], top, bottom), lineWidth: 3)
      c.fill(disc(10, at: CGPoint(x: -103, y: 95)), with: .color(gold))
    case .ripple:
      for i in 0..<7 {
        let r = 184 - Double(i) * 26
        let center = CGPoint(x: sin(Double(i) * 1.1) * 13, y: Double(i) * 7)
        let colors = [shade(0.25), shade(-0.4), tint, shade(0.62), shade(-0.3)]
        c.fill(disc(r, at: center), with: .radialGradient(Gradient(colors: colors), center: center,
                                                         startRadius: r - 27, endRadius: r))
      }
    case .solaris:
      for i in 0..<24 {
        var ray = c
        ray.rotate(by: .degrees(Double(i) * 15))
        let height = i.isMultiple(of: 2) ? 123.0 : 86.0
        let bar = Path(roundedRect: CGRect(x: -12, y: -181, width: 24, height: height), cornerRadius: 12)
        ray.addFilter(.shadow(color: .black.opacity(0.42), radius: 3, x: 3, y: 3))
        ray.fill(bar, with: gradient([shade(0.62), tint, shade(-0.47)], CGPoint(x: -12, y: 0), CGPoint(x: 12, y: 0)))
      }
      c.fill(disc(64), with: gradient([shade(0.6), tint, shade(-0.36)], polar(-0.6, 64), polar(2.54, 64)))
    case .weave:
      c.rotate(by: .degrees(35))
      for row in -4...4 {
        for column in -4...4 {
          var tile = c
          tile.translateBy(x: Double(column * 48), y: Double(row * 48))
          if (row + column).isMultiple(of: 2) { tile.rotate(by: .degrees(90)) }
          let strip = Path(roundedRect: CGRect(x: -24, y: -24, width: 48, height: 48), cornerRadius: 4)
          tile.fill(strip, with: gradient([shade(-0.64), tint, shade(0.38), tint, shade(-0.53)],
                                          CGPoint(x: 0,y: -24), CGPoint(x: 0, y: 24)))
        }
      }
      c.rotate(by: .degrees(-35))
    case .vortex:
      for i in 0..<12 {
        var step = c
        step.rotate(by: .degrees(Double(i) * 11 + yaw * 14))
        let r = 167 - Double(i) * 12
        let tile = Path(roundedRect: CGRect(x: -r, y: -r, width: r * 2, height: r * 2), cornerRadius: r * 0.27)
        step.addFilter(.shadow(color: .black.opacity(0.56), radius: 5, x: 2, y: 4))
        step.fill(tile, with: gradient([shade(0.52), tint, shade(-0.4)], polar(-0.62, r), polar(2.52, r)))
      }
    case .classic:
      c.fill(face, with: gradient([shade(-0.48), shade(0.76), shade(-0.38), shade(0.53), shade(-0.5)], top, bottom))
      c.stroke(disc(173), with: .color(shade(-0.58)), lineWidth: 4)
      return
    case .mountain, .lotus, .dune, .fern, .pinecone, .honeycomb, .shell:
      natureSurface(c)
    case .cushion, .hexagon, .octagon, .cube, .pinwheel, .maze, .origami:
      geometrySurface(c)
    case .saturn, .constellation, .nova, .crescent, .aurora, .lunar, .comet:
      skySurface(c)
    case .gear, .turbine, .compass, .gimbal, .rotor, .vault, .record, .chronograph:
      mechanicalSurface(c)
    case .quilt, .pebble, .scallop, .flute, .chain, .mosaic, .ribbon, .steps, .arcade:
      textureSurface(c)
    }
    c.stroke(face, with: gradient([.white.opacity(0.62), .clear, .black.opacity(0.3)], top, bottom), lineWidth: 4)
    for i in 0..<12 {
      let major = i.isMultiple(of: 3)
      c.fill(disc(major ? 3.8 : 2, at: polar(Double(i) * .pi / 6, 164)), with: .color(ink.opacity(major ? 0.84 : 0.58)))
    }
  }

  func petals(_ context: inout GraphicsContext) {
    let spiral = form == .spiral
    let count = spiral ? 12 : 8
    let step = 2 * Double.pi / Double(count)
    for i in 0..<count {
      let a = Double(i) * step
      let t = Double(i) / Double(count - 1)
      var c = context
      c.rotate(by: .radians(a))
      var blade = Path()
      blade.move(to: .zero)
      blade.addQuadCurve(to: polar(-step/2, 186), control: polar(spiral ? -0.64 : -0.57, 110))
      blade.addArc(center: .zero, radius: 186, startAngle: .radians(-.pi/2 - step/2), endAngle: .radians(-.pi/2 + step/2), clockwise: false)
      blade.addQuadCurve(to: .zero, control: polar(spiral ? step - 0.64 : 0.57, 110))
      blade.closeSubpath()
      let base = style == .solar && customColor == nil && !night
        ? Color(hex: 0xFFED8B).mix(with: Color(hex: 0xED7300), by: t)
        : shade(spiral ? 0.48 - 0.85 * t : 0.18 * cos(a + 0.5))
      let light = base.mix(with: .white, by: night ? 0.12 : 0.22 + 0.15*cos(a - yaw))
      let dark = base.mix(with: .black, by: 0.35)
      c.fill(blade, with: gradient([dark, base, light], .zero, polar(0, 187)))
      c.clip(to: blade)
      var seam = Path()
      seam.move(to: .zero)
      seam.addQuadCurve(to: polar(step/2, 186), control: polar(spiral ? step - 0.64 : 0.57, 110))
      var shadow = c
      shadow.addFilter(.blur(radius: 7))
      shadow.stroke(seam, with: .color(.black.opacity(0.46)), lineWidth: 20)
      c.stroke(blade, with: .color(.white.opacity(night ? 0.08 : 0.42)), lineWidth: 2.4)
    }
  }

  func hands(_ context: inout GraphicsContext, _ reading: ClockReading, seconds: Bool) {
    func hand(_ angle: Double, _ length: Double, _ width: Double, _ height: Double, _ color: Color) {
      var c = layer(context, z: height + rise)
      c.rotate(by: .radians(angle))
      let tail = width < 5 ? 35.0 : width / 2
      let rect = CGRect(x: -width/2, y: -length, width: width, height: length + tail)
      let path = Path(roundedRect: rect, cornerRadius: width/2)
      var shadow = c
      shadow.addFilter(.shadow(color: .black.opacity(0.46), radius: 4, x: 3, y: 6))
      let highlight = color.mix(with: .white, by: 0.38)
      shadow.fill(path, with: gradient([highlight, color, color, color.mix(with: .black, by: 0.4)],
                                      CGPoint(x: -width/2, y: 0), CGPoint(x: width/2, y: 0)))
    }
    if separation > 0 {
      let bearing = layer(context, z: 2)
      bearing.fill(disc(23), with: .color(.black.opacity(0.72)))
      bearing.stroke(disc(19), with: .color(gold), lineWidth: 4)
      let spindle = CGRect(x: 0, y: -6, width: (rise + 21) * sin(yaw), height: 12)
      context.fill(Path(spindle), with: gradient([gold, .white, gold, .brown], CGPoint(x: 0,y: -6), CGPoint(x: 0,y: 6)))
    }
    let classic = form == .classic
    hand(reading.hour.radians, classic ? 92 : 108, classic ? 11 : 25, 11, ink)
    hand(reading.minute.radians, classic ? 134 : 149, classic ? 8 : 18, 16, ink)
    if seconds { hand(reading.second.radians, 158, 2.7, 19, night ? lume : Color(hex: 0xCB3B21)) }
    let cap = layer(context, z: 21 + rise)
    cap.fill(disc(16), with: .color(.black.opacity(0.55)))
    cap.fill(disc(14), with: .radialGradient(Gradient(colors: [.white, gold, gold.mix(with: .black, by: 0.55), gold]), center: CGPoint(x: -5, y: -7), startRadius: 1, endRadius: 23))
  }
}
