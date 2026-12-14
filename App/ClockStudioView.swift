import SwiftUI

struct ClockStudioView: View {
  @Bindable var settings: ClockSettings
  var night: Bool
  @Binding var fullScreen: Bool
  @Binding var editingClock: ClockSlot
  var openGallery: () -> Void
  @State private var offsetMinutes = 0.0
  @Environment(\.accessibilityReduceMotion) private var reduceMotion
  @Environment(\.scenePhase) private var phase
  @Environment(\.locale) private var locale
  @Environment(\.dynamicTypeSize) private var typeSize
  private var movement: ClockMovement { reduceMotion && settings.movement == .mechanical ? .quartz : settings.movement }
  private var selectedStyle: Binding<DialStyle> { editingClock == .primary ? $settings.style : $settings.secondStyle }
  private var customColor: Binding<UInt32?> { editingClock == .primary ? $settings.customColor : $settings.secondCustomColor }
  private var selectedLume: Binding<LumeColor> { editingClock == .primary ? $settings.lume : $settings.secondLume }
  private var live: Bool { offsetMinutes == 0 }

  var body: some View {
    GeometryReader { geometry in
      ScrollView {
        let wide = geometry.size.width >= 800 && !typeSize.isAccessibilitySize
        let layout = wide ? AnyLayout(HStackLayout(spacing: 36)) : AnyLayout(VStackLayout(spacing: 24))
        layout {
          VStack(spacing: 14) {
            TimelineView(.animation(minimumInterval: movement.interval, paused: phase != .active)) { context in
              let date = context.date.addingTimeInterval(offsetMinutes * 60)
              let clocks = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(spacing: 18)) : AnyLayout(HStackLayout(spacing: 10))
              clocks {
                clock(.primary, date: date)
                if settings.dual { clock(.secondary, date: date) }
              }
            }
            timeExplorer
          }
          .frame(maxWidth: 600)
          controls.frame(maxWidth: wide ? 330 : 600)
        }
        .padding(.horizontal, 20).padding(.vertical, 16)
        .frame(maxWidth: .infinity)
      }
      .scrollIndicators(.hidden)
      .background {
        let surface = night ? Color(hex: 0x111214) : Color(hex: 0xF8F7F3)
        LinearGradient(colors: [surface.mix(with: settings.design(for: .primary).color, by: night ? 0.14 : 0.33), surface, surface], startPoint: .top, endPoint: .bottom)
          .ignoresSafeArea()
      }
    }
    .onDisappear { offsetMinutes = 0 }
  }

  private func clock(_ slot: ClockSlot, date: Date) -> some View {
    let city = slot == .primary ? settings.primaryCity : settings.secondCity
    let design = settings.design(for: slot)
    return VStack(spacing: 6) {
      Text(city.title).font(.headline).multilineTextAlignment(.center)
      Text(city.time(date, locale: locale))
        .font(.system(settings.dual ? .title : .largeTitle, design: .rounded, weight: .bold))
        .monospacedDigit().minimumScaleFactor(0.65).lineLimit(1)
      Text(city.dayLabel(date, locale: locale))
        .font(.subheadline).foregroundStyle(.secondary).multilineTextAlignment(.center)
      SculptedDial(date: date, style: design.style, city: city, night: night, movement: movement,
                   showSeconds: settings.showSeconds, lume: slot == .primary ? settings.lume.color : settings.secondLume.color,
                   form: design.form, tilt: design.tilt, customColor: design.customColor)
        .frame(maxWidth: 375)
        .background(settings.backgroundRGB.map(Color.init(hex:)) ?? .clear, in: RoundedRectangle(cornerRadius: 30))
      if settings.dual {
        Text(city.offset(at: date)).font(.caption.monospaced()).foregroundStyle(.secondary)
      }
    }
    .frame(maxWidth: .infinity)
  }

  private var timeExplorer: some View {
    VStack(spacing: 5) {
      HStack {
        Text("Zamanı keşfet").font(.subheadline.weight(.semibold))
        Spacer()
        if !live {
          Text(String(format: "%@%02d:%02d", offsetMinutes > 0 ? "+" : "−", Int(abs(offsetMinutes)) / 60, Int(abs(offsetMinutes)) % 60))
            .font(.subheadline.monospacedDigit())
        }
        Button {
          offsetMinutes = 0
        } label: {
          HStack(spacing: 6) {
            if live {
              Circle().fill(night ? settings.lume.color : Color(hex: 0x26754C)).frame(width: 7, height: 7)
            } else {
              Image(systemName: "arrow.counterclockwise")
            }
            Text("CANLI").font(.caption.bold())
          }
          .padding(.horizontal, 12).padding(.vertical, 7)
          .background(.primary.opacity(0.06), in: Capsule()).frame(minHeight: 44)
        }
        .buttonStyle(.plain).disabled(live)
      }
      Slider(value: Binding(get: { offsetMinutes }, set: { offsetMinutes = ($0 / 15).rounded() * 15 }), in: -720...720) {
        Text("Zamanı keşfet")
      } minimumValueLabel: {
        Text("−12").font(.caption.monospacedDigit())
      } maximumValueLabel: {
        Text("+12").font(.caption.monospacedDigit())
      }
      .accessibilityValue(Text(Duration.seconds(Int(offsetMinutes * 60)).formatted(.units(allowed: [.hours, .minutes]))))
    }
    .padding(.horizontal, 16).padding(.top, 5).padding(.bottom, 14)
    .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 24))
  }

  private var controls: some View {
    VStack(alignment: .leading, spacing: 16) {
      HStack {
        Toggle("Çift saat", isOn: $settings.dual).toggleStyle(.button).buttonStyle(.bordered)
        Spacer()
        Button("Tam ekrana geç", systemImage: "arrow.up.left.and.arrow.down.right") {
          offsetMinutes = 0
          fullScreen = true
        }.buttonStyle(.bordered)
      }.font(.subheadline)
      if settings.dual {
        Picker("Kadranı düzenle", selection: $editingClock) {
          ForEach(ClockSlot.allCases) { Text($0.title).tag($0) }
        }.pickerStyle(.segmented)
      }
      Button(action: openGallery) {
        HStack {
          VStack(alignment: .leading, spacing: 4) {
            Text(settings.design(for: editingClock).form.title).font(.system(.title2, design: .rounded, weight: .bold))
            Text(settings.design(for: editingClock).title).font(.subheadline).foregroundStyle(.secondary)
          }
          Spacer()
          Text("3B Galeri").font(.subheadline.bold())
          Image(systemName: "chevron.right").font(.caption.bold())
        }
        .padding(16).foregroundStyle(.black)
        .background(Color(hex: 0xFFCC3D).gradient, in: RoundedRectangle(cornerRadius: 20))
      }.buttonStyle(.plain)
      DialPalette(selection: selectedStyle, customColor: customColor)
      BackgroundPalette(rgb: $settings.backgroundRGB, automatic: night ? Color(hex: 0x090F0D) : selectedStyle.wrappedValue.color.mix(with: .white, by: 0.78))
      if night {
        Text("Gece fosforu").font(.headline)
        LumePalette(selection: selectedLume)
      }
      Picker("Görünüm", selection: $settings.appearance) {
        ForEach(ClockAppearance.allCases) { Text($0.title).tag($0) }
      }.pickerStyle(.segmented)
      Picker("Hareket", selection: $settings.movement) {
        ForEach(ClockMovement.selectable) { Text($0.title).tag($0) }
      }.pickerStyle(.segmented)
    }
  }
}
