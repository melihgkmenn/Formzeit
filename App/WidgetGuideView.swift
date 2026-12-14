import SwiftUI

struct WidgetGuideView: View {
  let settings: ClockWidgetSettings
  @Binding var backgroundRGB: UInt32?
  @Environment(\.colorScheme) private var colorScheme
  @Environment(\.openURL) private var openURL
  var body: some View {
    ScrollView {
      VStack(alignment: .leading, spacing: 30) {
        VStack(alignment: .leading, spacing: 12) {
          Text("Formzeit • Saat").font(.title2.bold())
          TimelineView(.everyMinute) { context in
            HStack(spacing: 12) {
              preview(settings.primary, night: settings.night, city: settings.city, lume: settings.lume, date: context.date)
              if settings.dual {
                preview(settings.secondary, night: settings.night, city: settings.secondCity, lume: settings.secondLume ?? settings.lume, date: context.date)
              }
            }
            .frame(maxWidth: .infinity)
            .padding(16)
            .background(settings.background, in: RoundedRectangle(cornerRadius: 28))
          }
          BackgroundPalette(rgb: $backgroundRGB, automatic: settings.night ? Color(hex: 0x090F0D) : settings.primary.color.mix(with: .white, by: 0.78))
          Text("Widget varsayılan olarak aktif kadranı gösterir. Ayrı ayarlar için widget’ı düzenleyip “Uygulamayı izle” seçeneğini kapat.")
            .font(.subheadline).foregroundStyle(.secondary)
          #if os(macOS)
          VStack(alignment: .leading, spacing: 12) {
            Label("Masaüstü pasifken macOS widget’ları tek renk gösterir. Renkli görmek için Sistem Ayarları › Masaüstü ve Dock › Widget stili › Tam renk’i seç.", systemImage: "paintpalette.fill")
              .font(.subheadline)
              .fixedSize(horizontal: false, vertical: true)
            Button("Masaüstü ve Dock ayarlarını aç", systemImage: "gearshape") {
              openURL(URL(string: "x-apple.systempreferences:com.apple.Desktop-Settings.extension")!)
            }
            .buttonStyle(.bordered)
          }
          .padding(16)
          .frame(maxWidth: .infinity, alignment: .leading)
          .background(Color(hex: 0xFFCB36).opacity(0.14), in: RoundedRectangle(cornerRadius: 18))
          #endif
        }
        VStack(alignment: .leading, spacing: 24) {
          guide("Apple Vision Pro", symbol: "vision.pro", text: "Widget’lar uygulamasında Formzeit’i bul. Boyut seçip masaya veya duvara yerleştir.")
          Divider()
          guide("Kilit Ekranı", symbol: "clock.fill", text: "Kilit Ekranı’na basılı tut. Özelleştir › Kilit Ekranı › Widget Ekle › Formzeit. Dairesel, dikdörtgen veya satır içi saati seç.")
          Divider()
          guide("Ana ekran", symbol: "square.grid.2x2", text: "Ana ekrana basılı tut. Düzenle › Widget Ekle › Formzeit. Widget’a basılı tutup Widget’ı Düzenle ile renk, şehir ve gece görünümünü seç.")
          Divider()
          guide("Mac masaüstü", symbol: "display", text: "Masaüstüne sağ tıkla. Widget’ları Düzenle’den Formzeit’i ekle. Küçük, orta ve büyük boyutlar hazır.")
          Text("Masaüstü pasifken macOS widget’ları tek renk gösterir. Renkli görmek için Sistem Ayarları › Masaüstü ve Dock › Widget stili › Tam renk’i seç.")
            .font(.footnote).foregroundStyle(.secondary)
          Divider()
          guide("Apple Watch", symbol: "applewatch", text: "Saat kadranına basılı tut. Düzenle › Komplikasyonlar’dan Formzeit’i seç. Akıllı Gruplama’ya da ekleyebilirsin.")
          Divider()
          guide("Denetim Merkezi", symbol: "moon.fill", text: "Denetim Merkezi’ne basılı tut. Denetim Ekle’den Formzeit’i seç. Saat uygulamasına tek dokunuşla ulaş.")
        }
        .padding(24)
        .background(.primary.opacity(0.035), in: RoundedRectangle(cornerRadius: 24))
      }
      .padding(24)
      .frame(maxWidth: 700)
      .frame(maxWidth: .infinity)
    }
    .background(colorScheme == .dark ? Color(hex: 0x0C1210) : Color(hex: 0xF5F3EC))
  }
  private func preview(_ design: DialDesign, night: Bool, city: ClockCity, lume: LumeColor, date: Date) -> some View {
    SculptedDial(date: date, style: design.style, city: city, night: night, movement: .digital,
                 showSeconds: false, lume: lume.color, form: design.form, tilt: design.tilt, customColor: design.customColor)
      .frame(maxWidth: 230)
  }

  private func guide(_ title: LocalizedStringResource, symbol: String, text: LocalizedStringResource) -> some View {
    HStack(alignment: .top, spacing: 16) {
      Image(systemName: symbol).font(.title3).frame(width: 28).foregroundStyle(Color(hex: 0x54735C))
      VStack(alignment: .leading, spacing: 7) {
        Text(title).font(.headline)
        Text(text).font(.subheadline).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
      }
    }
  }
}
