import SwiftUI

extension DialModel {
  func geometrySurface(_ c: GraphicsContext) {
    switch form {
    case .cushion:
      bevel(c, box(339, 339, 77), tone: -0.34)
      bevel(c, box(307, 307, 78), tone: 0.12)
      c.stroke(box(285, 285, 70), with: .color(ink.opacity(0.58)), style: StrokeStyle(lineWidth: 3, dash: [7,6]))
      for x in [-122.0,122.0] {
        for y in [-122.0,122.0] { sphere(c, CGPoint(x: x, y: y), 9) }
      }
    case .hexagon:
      radial(c, count: 6) { panel, i in
        let p = closed([polar(0, 194), polar(.pi/3,194), polar(.pi/3,94), polar(0,94)])
        bevel(panel, p, tone: i.isMultiple(of: 2) ? 0.21 : -0.24)
      }
      bevel(c, polygon(6, 93), tone: -0.18)
      bevel(c, polygon(6, 68), tone: 0.17)
    case .octagon:
      for i in 0..<5 {
        let r = 179 - Double(i)*13
        bevel(c, polygon(8, r, phase: .pi/8), tone: i.isMultiple(of: 2) ? 0.24 : -0.31)
      }
      for i in -3...3 {
        let x = Double(i)*28
        bevel(c, box(22, 207-Double(i*i)*7, 10, x: x), depth: 2)
      }
    case .cube:
      // Three faces meet at a shared vertex in the isometric projection.
      radial(c, count: 3, phase: .pi/6) { side, i in
        let surface = closed([.zero, polar(0,196), polar(.pi/3,196), polar(2 * .pi/3,196)])
        bevel(side, surface, tone: [-0.31, 0.03, 0.34][i], depth: 0)
        for j in 1...3 {
          let start = polar(0, Double(j)*49)
          let end = polar(2 * .pi/3, 196)
          var line = Path()
          line.addLines([start, CGPoint(x: start.x+end.x, y: start.y+end.y)])
          side.stroke(line, with: .color(ink.opacity(0.17)), lineWidth: 2)
        }
      }
    case .pinwheel:
      radial(c, count: 4) { wing, i in
        bevel(wing, closed([.zero, CGPoint(x: -106,y: -138), CGPoint(x: 0,y: -189), CGPoint(x: 101,y: -103)]),
              tone: i.isMultiple(of: 2) ? 0.11 : -0.05)
        bevel(wing, closed([.zero, CGPoint(x: 0,y: -189), CGPoint(x: 101,y: -103)]), tone: -0.21)
      }
    case .maze:
      for i in 0..<5 {
        let r = 44 + Double(i) * 28
        let gap = Double((i * 137) % 360)
        tube(c, arc(r, gap+15, gap+345), width: 13)
        for n in 0..<3 {
          let a = (gap + Double(n) * 90 + 60) * .pi / 180
          var divider = Path()
          divider.addLines([polar(a,r), polar(a,r-27)])
          tube(c, divider, width: 11)
        }
      }
    case .origami:
      let center = CGPoint(x: -23, y: 16)
      let vertices: [CGPoint] = [CGPoint(x: -195,y: -51), CGPoint(x: -52,y: -97), CGPoint(x: 79,y: -189),
                                 CGPoint(x: 131,y: -12), CGPoint(x: 196,y: 85), CGPoint(x: 12,y: 182),
                                 CGPoint(x: -68,y: 84), CGPoint(x: -184,y: 109)]
      for i in vertices.indices {
        let next = vertices[(i+1) % vertices.count]
        bevel(c, closed([center, vertices[i], next]), tone: [0.24,-0.32,0.07,-0.21,0.38,-0.09,0.12,-0.36][i])
      }
    default: break
    }
  }

  func skySurface(_ c: GraphicsContext) {
    switch form {
    case .saturn:
      let planet = at(c, 0, 0, angle: -0.4)
      let ring = Path(ellipseIn: CGRect(x: -175, y: -48, width: 350, height: 96))
      tube(planet, ring, width: 23, tone: -0.2)
      sphere(planet, .zero, 110)
      var front = planet
      front.clip(to: Path(CGRect(x: -200, y: 0, width: 400, height: 100)))
      tube(front, ring, width: 23, tone: 0.18)
      sphere(c, CGPoint(x: -106, y: -96), 19)
    case .constellation:
      for i in 1...50 {
        c.fill(disc(Double(i%3)+0.7, at: polar(Double(i)*2.4, sqrt(Double(i))*25)), with: .color(shade(0.67)))
      }
      let stars = [CGPoint(x: -140,y: -10), CGPoint(x: -91,y: -88), CGPoint(x: 0,y: -62),
                   CGPoint(x: 55,y: 22), CGPoint(x: 109,y: 109), CGPoint(x: 4,y: 125),
                   CGPoint(x: -42,y: 65), CGPoint(x: 55,y: 22), CGPoint(x: 128,y: -76)]
      var line = Path()
      line.addLines(stars)
      c.stroke(line, with: .color(gold), lineWidth: 3)
      for p in stars { sphere(c,p,11,tone: 0.38) }
    case .nova:
      radial(c, count: 12) { ray, i in
        let tip = polar(0, i.isMultiple(of: 3) ? 190 : 146)
        bevel(ray, closed([.zero,polar(-.pi/12,65),tip]),tone: 0.37)
        bevel(ray, closed([.zero,tip,polar(.pi/12,65)]),tone: -0.29)
      }
    case .crescent:
      sphere(c, CGPoint(x: -18,y: 7), 137, tone: 0.33)
      c.fill(disc(122, at: CGPoint(x: 42, y: -35)), with: gradient([shade(-0.53),shade(-0.13)],polar(0,130),polar(2.5,120)))
      for (x,y,r) in [(86.0,-78.0,36.0), (41,-99,14), (116,-15,16)] {
        let star = closed((0..<8).map { polar(Double($0) * .pi/4, $0.isMultiple(of: 2) ? r : r/4) })
        at(c,x,y).fill(star,with: .color(gold))
      }
    case .aurora:
      for i in 0..<6 {
        let x = Double(i)*65-187
        var band = Path()
        band.move(to: CGPoint(x: x+55,y: -204))
        band.addCurve(to: CGPoint(x: x-60,y: 205), control1: CGPoint(x: x-180,y: -33), control2: CGPoint(x: x+158,y: -48))
        let light = gradient([shade(-0.38),shade(0.59),tint,gold.opacity(0.62),shade(-0.26)],
                             CGPoint(x: x-70,y: -165),CGPoint(x: x+75,y: 168))
        c.stroke(band,with: light,lineWidth: 58)
        c.stroke(band,with: .color(.white.opacity(0.18)),lineWidth: 3)
      }
    case .lunar:
      radial(c, count: 8) { moon, i in
        var ball = at(moon, 0, -119, angle: -Double(i) * .pi/4)
        sphere(ball, .zero, 34, tone: -0.46)
        ball.clip(to: disc(34))
        let dx = Double(i-4) * 17
        ball.fill(disc(34, at: CGPoint(x: dx,y: 0)), with: .color(shade(0.75)))
      }
      bevel(c, disc(70))
    case .comet:
      for i in 0..<5 {
        let r = 80 + Double(i)*17
        var tail = Path()
        tail.addArc(center: .zero, radius: r, startAngle: .degrees(-60), endAngle: .degrees(120+Double(i)*22), clockwise: false)
        c.stroke(tail,with: gradient([.clear,shade(0.52),gold],CGPoint(x: -139,y: 7),CGPoint(x: 100,y: -92)),
                 style: StrokeStyle(lineWidth: 12,lineCap: .round))
      }
      sphere(c, polar(.pi/6, 114), 48, tone: 0.44)
    default: break
    }
  }
}
