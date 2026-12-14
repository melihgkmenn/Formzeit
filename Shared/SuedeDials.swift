import SwiftUI

// One deterministic nap sample for every dial, reused across frames and colors.
private enum Nap {
  static let image: CGImage? = {
    let n = 512
    var seed: UInt32 = 731
    var pixels = [UInt8](repeating: 0, count: n*n)
    for i in pixels.indices {
      seed = seed &* 1664525 &+ 1013904223
      let previous = i > n ? Int(pixels[i-n-1]) : 127
      pixels[i] = UInt8((Int(seed >> 24) * 3 + previous * 2) / 5)
    }
    guard let data = CGDataProvider(data: Data(pixels) as CFData) else { return nil }
    return CGImage(width: n, height: n, bitsPerComponent: 8, bitsPerPixel: 8, bytesPerRow: n,
      space: CGColorSpaceCreateDeviceGray(), bitmapInfo: [], provider: data, decode: nil,
      shouldInterpolate: true, intent: .defaultIntent)
  }()
}

extension DialModel {
  func suedeSurface(_ c: GraphicsContext) {
    func stitch(_ ctx: GraphicsContext, _ shape: Path) {
      let seam = StrokeStyle(lineWidth: 2.2, lineCap: .round, dash: [5,5])
      at(ctx,0,1.7).stroke(shape,with: .color(.black.opacity(0.55)),style: seam)
      ctx.stroke(shape,with: .color(shade(0.71)),style: seam)
    }
    func pad(_ ctx: GraphicsContext, _ shape: Path, _ level: Double) {
      let bounds = shape.boundingRect
      let a = CGPoint(x: bounds.minX + bounds.width*0.22*sin(yaw),y: bounds.minY)
      let b = CGPoint(x: bounds.maxX,y: bounds.maxY)
      var shadow = ctx
      shadow.addFilter(.shadow(color: .black.opacity(0.53),radius: 5,x: 2,y: 6))
      shadow.fill(shape,with: gradient([shade(level+0.22),shade(level),shade(level-0.18),shade(level+0.06)],a,b))
      var edge = ctx
      edge.clip(to: shape)
      edge.addFilter(.blur(radius: 4))
      edge.stroke(shape,with: gradient([shade(0.46),shade(-0.66)],a,b),lineWidth: 13)
    }
    switch form {
    case .saddle:
      pad(c,box(347,359,115),-0.21)
      stitch(c,box(323,335,105))
      pad(c,disc(139),0.02)
      stitch(c,disc(127))
      radial(c,count: 4,phase: .pi/4) { ctx,_ in
        sphere(ctx,polar(0,157),7,tone: 0.14)
      }
    case .tuck:
      for i in -3...3 {
        let rib = at(c,Double(i)*49,0)
        let h = 343 - Double(i*i)*6
        pad(rib,box(48,h,24),i.isMultiple(of: 2) ? -0.07 : 0.09)
        stitch(rib,box(34,h-16,17))
      }
    case .suedeFan:
      let fan = at(c,0,118)
      for i in -5...5 {
        let part = at(fan,0,0,angle: Double(i)*0.265)
        var panel = Path()
        panel.move(to: .zero)
        panel.addLine(to: CGPoint(x: -44,y: -306))
        panel.addQuadCurve(to: CGPoint(x: 44,y: -306),control: CGPoint(x: 0,y: -330))
        panel.closeSubpath()
        pad(part,panel,Double(i)*0.054)
        var line = Path()
        line.addLines([CGPoint(x: 0,y: -40),CGPoint(x: 29,y: -306)])
        stitch(part,line)
      }
      pad(fan,disc(54),-0.12)
      stitch(fan,disc(43))
    case .lozenge:
      let panel = at(c,0,0,angle: .pi/4)
      for i in -2...2 {
        for j in -2...2 {
          let tile = at(panel,Double(i)*89,Double(j)*89)
          pad(tile,box(88,88,21),i == j ? 0.07 : -0.1)
          stitch(tile,box(70,70,15))
        }
      }
    case .patch:
      let patches: [(Double,Double,Double,Double)] = [
        (-98,-120,153,110),(78,-94,194,162),(-127,21,96,169),(-29,47,96,219),
        (98,82,153,187),(-78,142,194,65)]
      for (i,p) in patches.enumerated() {
        let panel = at(c,p.0,p.1)
        pad(panel,box(p.2,p.3,13),0.24*sin(Double(i)*2))
        stitch(panel,box(p.2-17,p.3-17,9))
      }
    case .suedeWave:
      for i in 0..<5 {
        let angle = Double(i)*0.31
        let panel = at(c,0,Double(i)*55-132,angle: angle)
        let arc = Path(ellipseIn: CGRect(x: -246,y: -32,width: 492,height: 337))
        pad(panel,arc,0.19-Double(i)*0.098)
        stitch(at(panel,0,12),arc)
      }
    case .suedeBelt:
      pad(c,box(320,356,103),0.04)
      stitch(c,box(297,333,96))
      let strap = at(c,0,0,angle: -0.52)
      pad(strap,box(126,480,16),-0.19)
      stitch(strap,box(105,472,8))
      tube(strap,box(153,94,20,y: 57),width: 13,tone: 0.21)
    case .suedePetal:
      radial(c,count: 4) { petal,i in
        let p = at(petal,0,-92)
        pad(p,box(160,192,76),i.isMultiple(of: 2) ? 0.06 : -0.17)
        stitch(p,box(134,166,65))
      }
      pad(c,disc(46),-0.19)
    case .suedeLoop:
      for i in 0..<4 {
        let r = 183 - Double(i)*42
        pad(c,disc(r),0.12-Double(i)*0.092)
        stitch(c,disc(r-12))
      }
    case .suedeFold:
      for i in 0..<4 {
        let flap = at(c,0,0,angle: Double(i) * .pi/2)
        let points = [CGPoint(x: -190,y: -190),CGPoint(x: 190,y: -190),CGPoint(x: 0,y: 29)]
        pad(flap,closed(points),0.13-Double(i)*0.08)
        stitch(at(flap,0,-16),closed(points))
      }
    default: break
    }
    if let nap = Nap.image {
      var fibers = c
      fibers.opacity = night ? 0.30 : 0.46
      fibers.blendMode = .overlay
      fibers.draw(Image(decorative: nap,scale: 1),in: CGRect(x: -200,y: -200,width: 400,height: 400))
    }
  }
}
