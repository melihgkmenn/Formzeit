import SwiftUI

extension DialModel {
  func natureSurface(_ c: GraphicsContext) {
    switch form {
    case .mountain:
      sphere(c, CGPoint(x: 69, y: -88), 43, tone: 0.33)
      for (x, y, tone) in [(-65.0, -119.0, 0.14), (73, -60, -0.04), (-8, 13, -0.2)] {
        let peak = CGPoint(x: x, y: y)
        let foot = CGPoint(x: x - 25, y: 212)
        bevel(c, closed([CGPoint(x: x-264, y: 211), peak, foot]), tone: tone)
        bevel(c, closed([foot, peak, CGPoint(x: x+270, y: 211)]), tone: tone - 0.27)
        let snow = closed([peak, CGPoint(x: x+36,y: y+44), CGPoint(x: x+3,y: y+31), CGPoint(x: x-31,y: y+39)])
        c.fill(snow, with: .color(shade(0.69)))
      }
    case .lotus:
      for row in 0..<3 {
        let r = 185.0 - Double(row)*45
        radial(c, count: 8, phase: Double(row) * .pi / 8) { petal, _ in
          var leaf = Path()
          leaf.move(to: .zero)
          leaf.addQuadCurve(to: CGPoint(x: 0,y: -r), control: CGPoint(x: -r*0.54, y: -r*0.55))
          leaf.addQuadCurve(to: .zero, control: CGPoint(x: r*0.54, y: -r*0.55))
          bevel(petal, leaf, tone: Double(row)*0.17 - 0.16)
        }
      }
    case .dune:
      let sun = CGPoint(x: -48, y: -69)
      c.fill(disc(73, at: sun), with: .color(shade(0.64)))
      for i in 0..<5 {
        let side = i.isMultiple(of: 2) ? 1.0 : -1.0
        let y = -49.0 + 43 * Double(i)
        var hill = Path()
        hill.move(to: CGPoint(x: -210*side,y: y-54))
        hill.addCurve(to: CGPoint(x: 210*side,y: y+28), control1: CGPoint(x: -20*side,y: y-60), control2: CGPoint(x: 25*side,y: y+105))
        hill.addLines([CGPoint(x: 210*side,y: 250), CGPoint(x: -210*side,y: 250)])
        hill.closeSubpath()
        bevel(c, hill, tone: 0.31 - Double(i)*0.14)
      }
    case .fern:
      let stem = at(c, 0, 0, angle: 0.5)
      for i in -4...4 {
        let y = Double(i) * 40
        let span = 173.0 - Double(i*i) * 5
        for side in [-1.0, 1.0] {
          var leaf = Path()
          let root = CGPoint(x: 0, y: y+51)
          leaf.move(to: root)
          leaf.addQuadCurve(to: CGPoint(x: side*span,y: y-60), control: CGPoint(x: side*span*0.28,y: y-27))
          leaf.addQuadCurve(to: root, control: CGPoint(x: side*span*0.79,y: y+37))
          bevel(stem, leaf, tone: side * 0.1)
        }
      }
      bevel(stem, box(10, 390, 5), tone: 0.12)
    case .pinecone:
      for i in (1...90).reversed() {
        let r = sqrt(Double(i)) * 18
        let seed = at(c, 0, 0, angle: Double(i)*2.399963)
        let size = 9 + r*0.094
        bevel(seed, closed([CGPoint(x: 0,y: -r-size*1.45), CGPoint(x: size,y: -r),
                            CGPoint(x: 0,y: -r+size*1.45), CGPoint(x: -size,y: -r)]), tone: 0.32 - r/360, depth: 3)
      }
    case .honeycomb:
      for row in -4...4 {
        for col in -3...3 {
          let x = 60.0 * Double(col) + (row.isMultiple(of: 2) ? 0 : 30)
          let y = 52.0 * Double(row)
          guard hypot(x,y) < 220 else { continue }
          let cell = at(c, x, y)
          bevel(cell, polygon(6, 33), tone: 0.17)
          cell.fill(polygon(6, 24), with: gradient([shade(-0.46), shade(0.18)], polar(-0.55,24), polar(2.59,24)))
        }
      }
    case .shell:
      let fan = at(c, 0, 149)
      for i in -8...8 {
        let rib = at(fan, 0, 0, angle: Double(i)*0.163)
        let p = closed([.zero, CGPoint(x: -31,y: -352), CGPoint(x: 31,y: -352)])
        rib.fill(p, with: gradient([shade(-0.6), shade(0.48), shade(-0.45)], CGPoint(x: -21, y: 0), CGPoint(x: 21, y: 0)))
      }
      sphere(fan, .zero, 26)
    default: break
    }
  }
}
