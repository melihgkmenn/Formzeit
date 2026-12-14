import SwiftUI

extension DialModel {
  func glassSurface(_ c: GraphicsContext) {
    let white = Color.white.opacity(night ? 0.38 : 0.85)
    func glass(_ ctx: GraphicsContext, _ shape: Path, tint strength: Double = 0) {
      let b = shape.boundingRect
      let a = CGPoint(x: b.minX + (0.22 + 0.21*sin(yaw))*b.width, y: b.minY)
      let z = CGPoint(x: b.maxX, y: b.maxY)
      var cast = ctx
      cast.addFilter(.shadow(color: .black.opacity(0.37),radius: 5,x: 2,y: 7))
      cast.fill(shape,with: gradient([white,shade(strength+0.13),shade(strength-0.41),shade(0.4)],a,z))
      ctx.stroke(shape,with: gradient([white,.clear,white,.clear,white],a,z),lineWidth: 3)
      var gloss = ctx
      gloss.clip(to: shape)
      let reflection = Path(ellipseIn: CGRect(x: b.minX-b.width*0.26,y: b.minY-b.height*0.45,
                                              width: b.width*1.21,height: b.height*0.89))
      gloss.fill(reflection,with: gradient([white.opacity(0.73),.clear],a,z))
    }
    func orb(_ ctx: GraphicsContext, _ r: Double) {
      glass(ctx,disc(r))
      ctx.stroke(arc(r*0.83,212,290),with: .color(white),style: StrokeStyle(lineWidth: max(2,r*0.045),lineCap: .round))
      ctx.stroke(arc(r*0.9,24,83),with: .color(white.opacity(0.56)),lineWidth: r*0.08)
    }
    switch form {
    case .lens:
      radial(c,count: 12) { ray,_ in bevel(ray,box(14,94,7,y: -119),tone: -0.24) }
      orb(c,132)
    case .droplets:
      for p in [(-61.0,-60.0,78.0),(84,-82,47),(-95,76,41),(42,69,86),(119,-14,18),(-9,-149,13)] {
        orb(at(c,p.0,p.1),p.2)
      }
    case .ice:
      for i in -1...1 {
        for j in -1...1 {
          let tile = at(c,Double(i)*114,Double(j)*114,angle: 0.06*Double(i-j))
          glass(tile,box(109,109,21),tint: 0.11*Double(i+j))
        }
      }
    case .porthole:
      tube(c,disc(159),width: 34)
      radial(c,count: 8,phase: .pi/8) { bolt,_ in bevel(at(bolt,0,-157),polygon(6,11),depth: 3) }
      glass(c,disc(136))
      for i in 0...2 {
        let p = at(c,0,Double(i)*22)
        p.stroke(arc(107,35,145),with: .color(white.opacity(0.5)),lineWidth: 4)
      }
    case .bubble:
      radial(c,count: 7) { cell,_ in orb(at(cell,0,-130),54) }
      orb(c,75)
    case .vitrail:
      radial(c,count: 8) { pane,i in
        let p = closed([polar(-.pi/8,78),polar(0,128),polar(.pi/8,78),polar(0,36)])
        glass(pane,p,tint: i.isMultiple(of: 2) ? 0.22 : -0.24)
        let q = closed([polar(0,135),polar(.pi/8,88),polar(.pi/4,135),polar(.pi/8,179)])
        glass(pane,q,tint: 0.14)
      }
    case .hourglass:
      radial(c,count: 2) { part,i in
        var shape = Path()
        shape.move(to: .zero)
        shape.addCurve(to: CGPoint(x: -99,y: -151),control1: CGPoint(x: 0,y: -40),control2: CGPoint(x: -118,y: -55))
        shape.addLine(to: CGPoint(x: 99,y: -151))
        shape.addCurve(to: .zero,control1: CGPoint(x: 118,y: -55),control2: CGPoint(x: 0,y: -40))
        glass(part,shape)
        bevel(part,box(225,14,7,y: -154))
        let h = i == 0 ? 78.0 : 129.0
        part.fill(closed([CGPoint(x: -61,y: -h),CGPoint(x: 61,y: -h),CGPoint(x: 0,y: i == 0 ? -19 : -82)]),with: .color(gold))
      }
    case .marble:
      radial(c,count: 5) { line,i in
        let balls = at(line,0,0,angle: Double(i)*0.12)
        for j in 0..<3 {
          let p = at(balls,0,0,angle: Double(j)*0.36)
          orb(at(p,0,-65-Double(j)*44),18+Double(j)*5)
        }
      }
      orb(c,39)
    case .glacier:
      for i in -3...3 {
        let y = 62 * sin(Double(i)*1.7) - 91
        let shard = at(c,Double(i)*54,0,angle: 0.22)
        let tip = CGPoint(x: 0,y: y)
        glass(shard,closed([tip,CGPoint(x: -32,y: y+52),CGPoint(x: -31,y: 210),CGPoint(x: 32,y: 210),CGPoint(x: 34,y: y+75)]))
        shard.stroke(closed([tip,CGPoint(x: -7,y: 162),CGPoint(x: 0,y: 156)]),with: .color(white.opacity(0.4)),lineWidth: 1)
      }
    case .optics:
      for i in -2...2 {
        let lens = at(c,Double(i)*61,0,angle: -0.38)
        let h = 340-Double(i*i)*43
        glass(lens,Path(ellipseIn: CGRect(x: -48,y: -h/2,width: 96,height: h)),tint: Double(i)*0.14)
      }
    default: break
    }
  }

  func architectureSurface(_ c: GraphicsContext) {
    func archway(_ ctx: GraphicsContext, _ r: Double, _ tone: Double) {
      var door = arc(r,180,360)
      door.addLine(to: CGPoint(x: r,y: 300))
      door.addLine(to: CGPoint(x: -r,y: 300))
      door.closeSubpath()
      bevel(ctx,door,tone: tone)
    }
    switch form {
    case .colonnade:
      for i in -2...2 {
        let col = at(c,Double(i)*63,0)
        bevel(col,box(40,256,8),tone: Double(i)*0.09)
        for y in [-126.0,126] { bevel(col,box(60,26,4,y: y),tone: 0.19) }
      }
      for y in [-149.0,149] { bevel(c,box(338,17,3,y: y),tone: -0.11) }
    case .dome:
      sphere(c,.zero,155)
      radial(c,count: 16) { rib,_ in
        rib.fill(box(5,125,2,y: -87),with: .color(shade(-0.36)))
      }
      for r in [48.0,95,130,154] { tube(c,disc(r),width: 6) }
      sphere(c,.zero,29,tone: 0.23)
    case .bridge:
      for x in [-86.0,86.0] {
        bevel(c,box(24,241,5,x: x,y: -10))
        for i in -3...3 {
          var line = Path()
          line.addLines([CGPoint(x: x,y: -124),CGPoint(x: x+Double(i)*27,y: 54)])
          c.stroke(line,with: .color(shade(0.57)),lineWidth: 3)
        }
      }
      bevel(c,box(399,23,6,y: 59),tone: -0.25)
      for i in 0...2 { bevel(c,box(283-Double(i)*48,9,4,y: 109+Double(i)*21)) }
    case .terrace:
      for i in 0...7 {
        let x = Double(i)*43-151
        let y = 51*cos(Double(i)*1.2)
        bevel(c,box(43,350,4,x: x,y: y+111),tone: Double(i)*0.071-0.27)
        bevel(c,box(43,20,3,x: x,y: y-61),tone: 0.24)
      }
    case .skyline:
      sphere(c,CGPoint(x: 63,y: -71),72,tone: 0.23)
      for i in -4...4 {
        let tower = at(c,Double(i)*40,0)
        let roof = Double((i*i*43+7*i)%162)-120
        bevel(tower,box(42,340,3,y: roof+170),tone: Double(i)*0.06-0.17)
        for j in 0..<10 {
          tower.fill(box(18,5,1,y: roof+15+Double(j)*22),with: .color(gold.opacity(0.68)))
        }
      }
    case .spiralStair:
      radial(c,count: 18) { step,i in
        let a = Double.pi/9
        let tread = closed([polar(0,55),polar(0,174),polar(a,174),polar(a,55)])
        bevel(step,tread,tone: Double(i)*0.044-0.39,depth: 7)
      }
      bevel(c,disc(54),tone: -0.34)
      tube(c,disc(46),width: 9)
    case .portal:
      for i in 0...5 {
        archway(at(c,0,-17),155-Double(i)*24,0.29-Double(i)*0.14)
      }
    case .pyramid:
      let top = CGPoint(x: 39*sin(yaw),y: -41)
      radial(c,count: 4) { side,i in
        let angle = Double(i) * .pi/2
        let tip = top.applying(CGAffineTransform(rotationAngle: -angle))
        bevel(side,closed([CGPoint(x: -180,y: -180),CGPoint(x: 180,y: -180),tip]),tone: [0.3,-0.15,-0.32,0.08][i],depth: 0)
      }
    case .viaduct:
      for i in -2...2 { archway(at(c,Double(i)*81,-64),33,-0.36) }
      bevel(c,box(399,245,0,y: 108),tone: 0.18)
      for i in -1...1 { archway(at(c,Double(i)*127,59),50,-0.23) }
      for y in [-107.0,-9] { bevel(c,box(374,14,2,y: y)) }
    case .pavilion:
      for i in 0...2 {
        let tier = at(c,0,Double(i)*82-126)
        let r = 78+Double(i)*32
        bevel(tier,box(1.26*r,80,4,y: 75),tone: -0.25)
        bevel(tier,closed([.zero,CGPoint(x: r,y: 52),CGPoint(x: 0,y: 66),CGPoint(x: -r,y: 52)]),tone: 0.19)
      }
    default: break
    }
  }
}
