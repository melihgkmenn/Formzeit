import SwiftUI

struct BackgroundPalette: View {
  @Binding var rgb: UInt32?
  let automatic: Color
  @Environment(\.self) private var environment

  var body: some View {
    HStack(spacing: 12) {
      ColorPicker("Arka plan", selection: Binding(
        get: { rgb.map(Color.init(hex:)) ?? automatic },
        set: { rgb = $0.rgb(in: environment) }
      ), supportsOpacity: false)
      .font(.headline)
      Button("Otomatik") { rgb = nil }
        .buttonStyle(.bordered)
        .disabled(rgb == nil)
    }
    .frame(minHeight: 44)
  }
}
