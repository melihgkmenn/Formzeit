import SwiftUI

extension DialModel {
  var outline: Path {
    switch form {
    case .saddle: return box(351, 363, 116)
    case .tuck, .colonnade, .piano: return box(346, 368, 66)
    case .patch, .ice, .terrace, .suedeFold: return box(350, 350, 42)
    case .lozenge, .portal, .jewel: return polygon(8, 190, phase: .pi/8)
    case .suedeBelt, .hourglass, .monument: return box(336, 374, 108)
    case .pyramid, .harlequin: return box(344, 344, 20)
    case .chevron, .pavilion: return polygon(6, 194)
    case .daisy, .sunflower, .iris, .suedePetal, .medallion, .waterlily, .bubble:
      let count: Double
      switch form {
      case .suedePetal: count = 4
      case .iris: count = 6
      case .medallion: count = 16
      case .daisy: count = 12
      case .sunflower: count = 24
      case .waterlily: count = 9
      default: count = 7
      }
      return closed((0..<240).map { n in
        let a = Double(n) * .pi / 120
        return polar(a, 179 + 11 * cos(count * a))
      })
    case .cushion: return box(360, 360, 89)
    case .hexagon: return polygon(6, 194)
    case .octagon: return polygon(8, 187, phase: .pi/8)
    case .gear: return cog(16, outer: 190, inner: 169)
    case .vault: return polygon(12, 186, phase: .pi/12)
    case .cube: return polygon(6, 194, phase: .pi/6)
    case .quilt: return box(346, 346, 55)
    case .steps: return box(350, 350, 22)
    case .flute: return box(338, 368, 145)
    case .lotus, .scallop, .shell, .nova, .pinwheel, .arcade:
      let lobes: Double
      switch form {
      case .lotus: lobes = 8
      case .scallop: lobes = 14
      case .shell: lobes = 5
      case .nova: lobes = 12
      case .pinwheel: lobes = 4
      default: lobes = 6
      }
      return closed((0..<240).map { i in
        let angle = Double(i) * .pi / 120
        return polar(angle, 179 + 11 * cos(lobes * angle))
      })
    default: return disc(radius)
    }
  }

  func closed(_ points: [CGPoint]) -> Path {
    var path = Path()
    path.addLines(points)
    path.closeSubpath()
    return path
  }

  func polygon(_ count: Int, _ r: Double, phase: Double = 0) -> Path {
    closed((0..<count).map { polar(phase + Double($0) * 2 * .pi / Double(count), r) })
  }

  func cog(_ count: Int, outer: Double, inner: Double) -> Path {
    let step = 2 * Double.pi / Double(count)
    return closed((0..<count).flatMap { i -> [CGPoint] in
      let a = Double(i) * step
      return [polar(a - 0.33*step, inner), polar(a - 0.21*step, outer),
              polar(a + 0.21*step, outer), polar(a + 0.33*step, inner)]
    })
  }

  func box(_ width: Double, _ height: Double, _ corner: Double, x: Double = 0, y: Double = 0) -> Path {
    Path(roundedRect: CGRect(x: x-width/2, y: y-height/2, width: width, height: height), cornerRadius: corner)
  }

  func at(_ c: GraphicsContext, _ x: Double, _ y: Double, angle: Double = 0) -> GraphicsContext {
    var result = c
    result.translateBy(x: x, y: y)
    result.rotate(by: .radians(angle))
    return result
  }

  func radial(_ c: GraphicsContext, count: Int, phase: Double = 0, draw: (GraphicsContext, Int) -> Void) {
    for i in 0..<count {
      draw(at(c, 0, 0, angle: phase + 2 * .pi * Double(i) / Double(count)), i)
    }
  }

  // Model-space highlights rotate with the viewing angle, independently of the clock hands.
  func bevel(_ c: GraphicsContext, _ path: Path, tone: Double = 0, depth: Double = 5) {
    let bounds = path.boundingRect
    let start = CGPoint(x: bounds.minX + (0.15 + 0.2 * sin(yaw)) * bounds.width, y: bounds.minY)
    let end = CGPoint(x: bounds.maxX, y: bounds.maxY)
    if depth > 0 {
      at(c, depth * (0.42 - sin(yaw)), depth).fill(path, with: .color(shade(-0.66)))
    }
    c.fill(path, with: gradient([shade(tone + 0.37), shade(tone), shade(tone - 0.32)], start, end))
    c.stroke(path, with: gradient([shade(0.7), .clear, shade(-0.48)], start, end), lineWidth: 2.3)
  }

  func sphere(_ c: GraphicsContext, _ p: CGPoint, _ r: Double, tone: Double = 0) {
    let focus = CGPoint(x: p.x - r * (0.32 + 0.22 * sin(yaw)), y: p.y - r * 0.41)
    c.fill(disc(r, at: CGPoint(x: p.x + 2, y: p.y + 4)), with: .color(.black.opacity(0.33)))
    c.fill(disc(r, at: p), with: .radialGradient(Gradient(colors: [shade(0.86), shade(tone + 0.2), shade(tone - 0.46), shade(tone)]),
      center: focus, startRadius: 0, endRadius: r * 1.58))
  }

  func tube(_ c: GraphicsContext, _ path: Path, width: Double, tone: Double = 0) {
    let line = StrokeStyle(lineWidth: width, lineCap: .round, lineJoin: .round)
    at(c, 2, 4).stroke(path, with: .color(.black.opacity(0.37)), style: line)
    let b = path.boundingRect
    let light = gradient([shade(tone + 0.52), shade(tone - 0.32), shade(tone + 0.23), shade(tone - 0.48)],
                         CGPoint(x: b.minX, y: b.minY), CGPoint(x: b.maxX, y: b.maxY))
    c.stroke(path, with: light, style: line)
    at(c, -1, -width * 0.21).stroke(path, with: .color(.white.opacity(night ? 0.13 : 0.36)),
                                  style: StrokeStyle(lineWidth: width * 0.17, lineCap: .round, lineJoin: .round))
  }

  func arc(_ radius: Double, _ from: Double, _ to: Double) -> Path {
    var path = Path()
    path.addArc(center: .zero, radius: radius, startAngle: .degrees(from), endAngle: .degrees(to), clockwise: false)
    return path
  }
}
