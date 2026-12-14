import SwiftUI

extension DialModel {
  func mechanicalSurface(_ c: GraphicsContext) {
    switch form {
    case .gear:
      bevel(c, disc(155), tone: -0.33)
      for (x,y,r) in [(-47.0,-38.0,90.0),(76,39,63),(-33,88,44)] {
        let wheel = at(c,x,y)
        bevel(wheel,cog(12,outer: r,inner: r*0.81),tone: 0.18)
        radial(wheel,count: 6) { spoke,_ in
          spoke.fill(disc(r*0.14, at: polar(0,r*0.52)), with: .color(shade(-0.58)))
        }
        sphere(wheel,.zero,r*0.21)
      }
    case .turbine:
      bevel(c,disc(164),tone: -0.45)
      radial(c,count: 18) { blade,_ in
        var fin = Path()
        fin.move(to: CGPoint(x: 0, y: -47))
        fin.addQuadCurve(to: CGPoint(x: 73, y: -134), control: CGPoint(x: 31,y: -72))
        fin.addLine(to: CGPoint(x: 115,y: -99))
        fin.addQuadCurve(to: CGPoint(x: 0,y: -47), control: CGPoint(x: 79,y: -57))
        bevel(blade,fin,tone: 0.14)
      }
      sphere(c,.zero,56)
    case .compass:
      tube(c,disc(133),width: 10)
      radial(c,count: 8) { spike,i in
        let tip = polar(0,i.isMultiple(of: 2) ? 157 : 93)
        let left = polar(-.pi/8,52)
        let right = polar(.pi/8,52)
        spike.fill(closed([left,tip,.zero]),with: .color(i == 0 ? gold : shade(0.57)))
        spike.fill(closed([right,tip,.zero]),with: .color(shade(-0.47)))
      }
    case .gimbal:
      sphere(c,.zero,69)
      radial(c,count: 3) { orbit,_ in
        tube(orbit, Path(ellipseIn: CGRect(x: -163,y: -62,width: 326,height: 124)), width: 14)
        sphere(orbit, CGPoint(x: 156, y: 0), 15, tone: 0.22)
      }
    case .rotor:
      radial(c,count: 3) { rotor,_ in
        var blade = Path()
        blade.move(to: .zero)
        blade.addCurve(to: CGPoint(x: 54,y: -153), control1: CGPoint(x: -95,y: -70), control2: CGPoint(x: -27,y: -180))
        blade.addCurve(to: .zero, control1: CGPoint(x: 142,y: -121),control2: CGPoint(x: 35,y: -96))
        bevel(rotor,blade,tone: 0.17,depth: 10)
      }
      sphere(c,.zero,39)
    case .vault:
      bevel(c,polygon(12,158,phase: .pi/12),tone: -0.33)
      radial(c,count: 6) { bolt,_ in
        bevel(bolt,box(32,94,7,y: -104),tone: 0.22)
        bevel(at(bolt,0,-124),polygon(6,13),tone: -0.28,depth: 2)
      }
      tube(c,disc(89),width: 19)
      bevel(c,polygon(6,68),tone: 0.26)
    case .record:
      c.fill(disc(173),with: .conicGradient(Gradient(colors: [shade(-0.74),shade(0.13),shade(-0.76),shade(0.16),shade(-0.74)]),center: .zero))
      for r in stride(from: 73.0, through: 170.0, by: 5.0) {
        c.stroke(disc(r),with: .color(.black.opacity(0.4)),lineWidth: 1.7)
      }
      bevel(c,disc(68),tone: 0.26)
      c.stroke(disc(53),with: .color(gold),lineWidth: 2)
    case .chronograph:
      tube(c,disc(153),width: 8)
      for (x,y,angle) in [(-72.0,-34.0,0.4),(72,-34,-0.85),(0,80,1.87)] {
        let dial = at(c,x,y)
        bevel(dial,disc(54),tone: -0.35)
        tube(dial,disc(50),width: 6)
        radial(dial,count: 12) { tick,_ in
          tick.fill(box(3,9,1,y: -39),with: .color(shade(0.74)))
        }
        at(dial,0,0,angle: angle).fill(box(4,40,2,y: -13),with: .color(gold))
      }
    default: break
    }
  }

  func textureSurface(_ c: GraphicsContext) {
    switch form {
    case .quilt:
      let grid = at(c,0,0,angle: .pi/4)
      for i in -3...3 {
        for j in -3...3 {
          let pad = at(grid,Double(i)*72,Double(j)*72)
          bevel(pad,box(71,71,15),tone: (i+j).isMultiple(of: 2) ? 0.1 : -0.04)
          pad.fill(disc(6,at: CGPoint(x: -36,y: -36)),with: .color(gold))
        }
      }
    case .pebble:
      for i in (0..<39).reversed() {
        let r = sqrt(Double(i))*29
        let p = polar(Double(i)*2.4,r)
        sphere(c,p,Double(i%5)*3+20,tone: sin(Double(i)*3.8)*0.22)
      }
    case .scallop:
      for row in -5...5 {
        for col in -3...3 {
          let px = Double(col)*68 + (row.isMultiple(of: 2) ? 0 : 34)
          let py = Double(row)*41
          let scale = at(c,px,-py)
          bevel(scale,disc(41),tone: Double(row)*0.06,depth: 3)
          scale.stroke(disc(33),with: .color(shade(0.38)),lineWidth: 2)
        }
      }
    case .flute:
      for i in -5...5 {
        let rib = at(c,Double(i)*31,0)
        rib.fill(box(31,390,0),with: gradient([shade(-0.51),shade(0.61),tint,shade(-0.48)],
                                             CGPoint(x: -15,y: 0),CGPoint(x: 15,y: 0)))
      }
      bevel(c,box(249,125,62),tone: 0.08)
    case .chain:
      radial(c,count: 12) { link,i in
        let ring = at(link,0,-122,angle: i.isMultiple(of: 2) ? 0.36 : -0.36)
        tube(ring,box(92,49,24),width: 15,tone: i.isMultiple(of: 2) ? 0.14 : -0.13)
      }
      bevel(c,disc(63),tone: 0.22)
    case .mosaic:
      // Jitter shared vertices deterministically so neighbouring tiles fit exactly.
      func vertex(_ i: Int, _ j: Int) -> CGPoint {
        let x = Double(i)*55 + 16*sin(Double(7*i+3*j))
        let y = Double(j)*55 + 16*cos(Double(2*i-5*j))
        return CGPoint(x: x,y: y)
      }
      for x in -4..<4 {
        for y in -4..<4 {
          let a = vertex(x,y), b = vertex(x+1,y), d = vertex(x,y+1), e = vertex(x+1,y+1)
          bevel(c,closed([a,b,e,d]),tone: 0.28*sin(Double(11*x+7*y)),depth: 0)
        }
      }
    case .ribbon:
      for i in 0..<3 {
        let bow = at(c,0,0,angle: Double(i) * .pi/3)
        var loop = Path()
        for j in 0...120 {
          let t = Double(j) * .pi/60
          let p = CGPoint(x: 152*cos(t),y: 48*sin(2*t))
          if j == 0 { loop.move(to: p) } else { loop.addLine(to: p) }
        }
        tube(bow,loop,width: 24,tone: Double(i)*0.13-0.1)
      }
    case .steps:
      for i in 0..<8 {
        let side = 343-Double(i)*40
        let offset = Double(i)*12
        bevel(c,box(side,side,12,x: offset,y: -offset),tone: Double(i)*0.08-0.29,depth: 7)
      }
    case .arcade:
      radial(c,count: 6) { arch,_ in
        for i in 0..<3 {
          let offset = Double(i)*20
          let frame = at(arch,0,-106)
          tube(frame,arc(70-offset,180,360),width: 13,tone: Double(i)*0.16-0.15)
          for side in [-1.0,1.0] {
            bevel(frame,box(13,80,5,x: (70-offset)*side,y: 40),depth: 2)
          }
        }
      }
      bevel(c,polygon(6,76),tone: 0.14)
    default: break
    }
  }
}
