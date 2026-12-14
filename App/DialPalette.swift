import SwiftUI

struct DialPalette: View {
  @Binding var selection: DialStyle
  @Binding var customColor: UInt32?
  @Environment(\.self) private var environment
  var body: some View {
    HStack(spacing: 6) {
      ColorPicker("Özel renk", selection: Binding(
        get: { customColor.map(Color.init(hex:)) ?? selection.color },
        set: { customColor = $0.rgb(in: environment) }
      ), supportsOpacity: false)
      .labelsHidden()
      .frame(minWidth: 44, minHeight: 44)
      .overlay { Circle().strokeBorder(Color.primary.opacity(customColor == nil ? 0 : 0.7), lineWidth: 1.5).allowsHitTesting(false) }
      Divider().frame(height: 26)
      presets
    }
  }
  private var presets: some View {
    ScrollView(.horizontal) {
      HStack(spacing: 4) {
        ForEach(DialStyle.allCases) { style in
          Button {
            customColor = nil
            selection = style
          } label: {
            Circle()
              .fill(style.color)
              .frame(width: 27, height: 27)
              .overlay { if customColor == nil && selection == style { Image(systemName: "checkmark").font(.system(size: 10, weight: .bold)).foregroundStyle(style.ink) } }
              .padding(5)
              .overlay { Circle().strokeBorder(customColor == nil && selection == style ? Color.primary.opacity(0.65) : .clear, lineWidth: 1) }
              .frame(width: 44, height: 44)
              .contentShape(Rectangle())
          }
          .buttonStyle(.plain)
          .accessibilityLabel(Text(style.title))
          .accessibilityAddTraits(customColor == nil && selection == style ? [.isSelected] : [])
        }
      }
    }
    .scrollIndicators(.hidden)
    .frame(maxWidth: .infinity)
  }
}
