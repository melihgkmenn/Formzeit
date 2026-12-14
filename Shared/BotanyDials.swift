import SwiftUI

extension DialModel {
  func botanySurface(_ c: GraphicsContext) {
    func leaf(_ ctx: GraphicsContext, _ length: Double, _ width: Double, bend: Double = 0, tone: Double = 0) {
      let tip = CGPoint(x: bend,y: -length)
      var p = Path()
      p.move(to: .zero)
      p.addQuadCurve(to: tip,control: CGPoint(x: -width,y: -length*0.48))
      p.addQuadCurve(to: .zero,control: CGPoint(x: width,y: -length*0.78))
      bevel(ctx,p,tone: tone)
      var vein = Path()
      vein.move(to: .zero)
      vein.addQuadCurve(to: tip,control: CGPoint(x: 0,y: -length*0.67))
      ctx.stroke(vein,with: .color(shade(0.39)),lineWidth: 1.9)
    }
    switch form {
    case .daisy:
      radial(c,count: 12) { petal,_ in
        let p = Path(ellipseIn: CGRect(x: -31,y: -187,width: 62,height: 154))
        bevel(petal,p,tone: 0.21)
      }
      sphere(c,.zero,57,tone: -0.2)
    case .agave:
      for ring in 0...2 {
        radial(c,count: 10,phase: Double(ring)*0.31) { blade,i in
          leaf(blade,168-Double(ring)*49,66-Double(ring)*12,bend: 53-Double(ring)*15,tone: 0.11*Double(ring)-0.18+0.09*sin(Double(i)))
        }
      }
    case .ginkgo:
      radial(c,count: 3,phase: 0.36) { fan,i in
        var shape = Path()
        shape.move(to: .zero)
        shape.addArc(center: .zero,radius: 172,startAngle: .degrees(-144),endAngle: .degrees(-36),clockwise: false)
        shape.closeSubpath()
        bevel(fan,shape,tone: Double(i)*0.18-0.22)
        for j in -8...8 {
          var rib = Path()
          rib.addLines([.zero,polar(Double(j)*0.109,166)])
          fan.stroke(rib,with: .color(shade(0.37)),lineWidth: 2)
        }
      }
    case .sunflower:
      radial(c,count: 24) { petal,i in
        leaf(petal,187,49,tone: i.isMultiple(of: 2) ? 0.08 : -0.09)
      }
      bevel(c,disc(109),tone: -0.43)
      for i in 1...79 {
        let p = polar(Double(i)*2.39996, sqrt(Double(i))*11)
        c.fill(disc(7,at: p),with: .color(shade(-0.13+0.13*sin(Double(i)))))
      }
    case .tulip:
      bevel(c,box(11,208,4,y: 87))
      for d in [-1.0,1.0] {
        leaf(at(c,0,162,angle: d*0.68),186,62,tone: -0.23)
      }
      leaf(at(c,0,45),211,153,tone: 0.28)
      for d in [-1.0,1.0] {
        leaf(at(c,0,46,angle: d*0.38),194,112,bend: d*23,tone: d*0.12)
      }
    case .oliveBranch:
      for d in [-1.0,1.0] {
        var stem = Path()
        stem.move(to: CGPoint(x: 0,y: 153))
        stem.addQuadCurve(to: CGPoint(x: 0,y: -154),control: CGPoint(x: 194*d,y: 0))
        tube(c,stem,width: 6)
        for i in 1...5 {
          let t = Double(i)/6
          let x = d*388*t*(1-t)
          let y = 153-307*t
          leaf(at(c,x,y,angle: d*(1.15-1.7*t)),77,35,bend: d*22,tone: 0.09)
          sphere(c,CGPoint(x: x-d*14,y: y),12,tone: -0.24)
        }
      }
    case .waterlily:
      for i in 0...2 {
        let angle = Double(i)*0.31
        radial(c,count: 9,phase: angle) { petal,_ in
          let h = 188-Double(i)*53
          let w = 96-Double(i)*25
          bevel(petal,box(w,h,0.5*w,y: -h/2),tone: 0.17*Double(i)-0.21)
        }
      }
    case .palm:
      var trunk = Path()
      trunk.move(to: CGPoint(x: -23,y: 193))
      trunk.addQuadCurve(to: CGPoint(x: 0,y: -54),control: CGPoint(x: 43,y: 67))
      tube(c,trunk,width: 19)
      for i in -3...3 {
        let a = Double(i)*0.68
        leaf(at(c,0,-54,angle: a),121+Double(abs(i))*12,53,bend: a*19,tone: Double(i)*0.068)
      }
    case .dandelion:
      radial(c,count: 28) { seed,i in
        let h = 134+17*sin(Double(i)*3.7)
        seed.fill(box(2,h,1,y: -h/2),with: .color(shade(0.63)))
        let plume = at(seed,0,-h)
        for n in -2...2 {
          at(plume,0,0,angle: Double(n)*0.46).fill(box(3,24,1.5,y: -12),with: .color(shade(0.78)))
        }
        sphere(plume,.zero,6)
      }
      sphere(c,.zero,49)
    case .iris:
      radial(c,count: 3) { petal,_ in
        bevel(petal,Path(ellipseIn: CGRect(x: -72,y: -184,width: 144,height: 175)),tone: -0.13)
        leaf(at(petal,0,0,angle: .pi/3),181,93,tone: 0.21)
        leaf(petal,118,43,bend: 24,tone: 0.29)
      }
    default: break
    }
  }

  func decoSurface(_ c: GraphicsContext) {
    func gild(_ ctx: GraphicsContext, _ path: Path, _ width: Double = 5) {
      ctx.stroke(path,with: gradient([gold,.white,gold,gold.mix(with: .black,by: 0.38)],polar(-0.6,160),polar(2.54,168)),
                 style: StrokeStyle(lineWidth: width,lineCap: .round,lineJoin: .round))
    }
    switch form {
    case .chevron:
      for i in -4...4 {
        let level = at(c,0,Double(i)*49)
        var stripe = Path()
        stripe.addLines([CGPoint(x: -183,y: 32),CGPoint(x: 0,y: -68),CGPoint(x: 183,y: 32)])
        tube(level,stripe,width: 27,tone: i.isMultiple(of: 2) ? 0.23 : -0.21)
        gild(at(level,0,19),stripe,3)
      }
    case .sunrise:
      let horizon = at(c,0,58)
      for i in -7...7 {
        let sun = at(horizon,0,0,angle: Double(i)*0.206)
        bevel(sun,closed([.zero,polar(-0.055,253),polar(0.055,253)]),tone: 0.28)
      }
      sphere(horizon,.zero,89,tone: 0.19)
      bevel(c,box(380,133,0,y: 123),tone: -0.31)
      for y in [68.0,87,113,146] { gild(c,box(335,2,1,y: y),2) }
    case .piano:
      for i in -3...3 {
        let key = at(c,Double(i)*49,0)
        bevel(key,box(46,337,8),tone: 0.35)
        if i != -1 && i != 3 { bevel(key,box(27,179,4,x: 24,y: -92),tone: -0.42,depth: 10) }
      }
      gild(c,box(353,6,2,y: 113))
    case .jewel:
      radial(c,count: 8,phase: .pi/8) { cut,i in
        let a = Double.pi/4
        let p = closed([polar(0,184),polar(a,184),polar(a/2,94)])
        bevel(cut,p,tone: i.isMultiple(of: 2) ? 0.2 : -0.26)
        gild(cut,p,3)
      }
      bevel(c,polygon(8,94),tone: -0.19)
      gild(c,polygon(8,86))
    case .labrys:
      for d in [-1.0,1.0] {
        for i in 0..<6 {
          let rib = at(c,0,Double(i)*34-55)
          let w = 176-Double(i)*13
          let panel = closed([CGPoint(x: 0,y: 12),CGPoint(x: w*d,y: -54),CGPoint(x: (w-12)*d,y: -19),CGPoint(x: 0,y: 42)])
          bevel(rib,panel,tone: 0.18-Double(i)*0.08)
          gild(rib,panel,2)
        }
      }
      gild(c,box(13,304,6))
    case .monument:
      for i in -3...3 {
        let tower = at(c,Double(i)*43,0)
        let h = 336-Double(abs(i))*61
        bevel(tower,box(42,h,6),tone: Double(i)*0.08)
        gild(tower,box(14,h-32,6),3)
      }
    case .harlequin:
      for x in -2...2 {
        for y in -3...3 {
          let tile = at(c,Double(x)*98+(y.isMultiple(of: 2) ? 0 : 49),Double(y)*57)
          let diamond = closed([polar(0,57),polar(.pi/2,49),polar(.pi,57),polar(-.pi/2,49)])
          bevel(tile,diamond,tone: y.isMultiple(of: 2) ? 0.24 : -0.29)
          gild(tile,diamond,2)
        }
      }
    case .fountain:
      for side in [-1.0,1.0] {
        for i in 0..<4 {
          let r = 30.0+Double(i)*28
          let y = Double(i)*45-117
          var stream = Path()
          stream.move(to: CGPoint(x: 0,y: 145))
          stream.addCurve(to: CGPoint(x: side*r,y: y+58),control1: CGPoint(x: 0,y: y-76),control2: CGPoint(x: r*side,y: y-43))
          tube(c,stream,width: 14)
          gild(c,stream,3)
          sphere(c,CGPoint(x: side*r,y: y+69),10)
        }
      }
      bevel(c,box(167,23,9,y: 131))
    case .medallion:
      radial(c,count: 16) { unit,i in
        let tile = at(unit,0,-132)
        let gem = closed([polar(0,52),polar(.pi/2,25),polar(.pi,46),polar(-.pi/2,25)])
        bevel(tile,gem,tone: i.isMultiple(of: 2) ? 0.14 : -0.26)
        gild(tile,gem,3)
        sphere(tile,.zero,9)
      }
      gild(c,disc(86))
      gild(c,disc(70),3)
    default: break
    }
  }
}
