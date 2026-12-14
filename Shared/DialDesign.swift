import SwiftUI

struct DialDesign: Codable, Hashable, Identifiable, Sendable {
  let form: DialForm
  var style: DialStyle
  var tilt: Double = 0
  var customColor: UInt32?

  var id: Self { self }
  var color: Color { customColor.map(Color.init(hex:)) ?? style.color }
  var title: LocalizedStringResource { customColor == nil ? style.title : "Özel renk" }
  var ink: Color {
    guard let value = customColor else { return style.ink }
    let red = Double(value >> 16)
    let green = Double(value >> 8 & 255)
    let blue = Double(value & 255)
    return 0.299 * red + 0.587 * green + 0.114 * blue > 145 ? Color(hex: 0x202328) : .white
  }
}

extension Color {
  func rgb(in environment: EnvironmentValues) -> UInt32 {
    let c = resolve(in: environment)
    func byte(_ value: Float) -> UInt32 { UInt32((min(1, max(0, value)) * 255).rounded()) }
    return byte(c.red) << 16 | byte(c.green) << 8 | byte(c.blue)
  }
}
