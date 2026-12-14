import SwiftUI

struct DialGalleryView: View {
  @Bindable var settings: ClockSettings
  var night: Bool
  @Binding var slot: ClockSlot
  var showClock: () -> Void
  @State private var collection: DialCollection?
  private var visibleForms: [DialForm] {
    DialForm.allCases.filter { collection == nil || $0.collection == collection }
  }

  @State private var preview: DialDesign?
  @Environment(\.dynamicTypeSize) private var typeSize

  var body: some View {
    GeometryReader { geometry in
      let width = geometry.size.width
      let count = typeSize.isAccessibilitySize ? (width >= 600 ? 2 : 1) : (width >= 540 ? 3 : 2)
      gallery(columns: Array(repeating: GridItem(.flexible(), spacing: 14), count: count))
    }
  }

  private func gallery(columns: [GridItem]) -> some View {
    ScrollView {
      VStack(alignment: .leading, spacing: 18) {
        if settings.dual {
          Picker("Kadranı düzenle", selection: $slot) {
            ForEach(ClockSlot.allCases) { Text($0.title).tag($0) }
          }.pickerStyle(.segmented)
        }
        HStack {
          Picker("Koleksiyon", selection: $collection) {
            Text("Tümü").tag(nil as DialCollection?)
            ForEach(DialCollection.allCases) { group in
              Text(group.title).tag(Optional(group))
            }
          }
          .pickerStyle(.menu)
          .labelsHidden()
          .buttonStyle(.bordered)
          .controlSize(.large)
          Spacer()
          Text("\(visibleForms.count) kadran")
            .font(.subheadline.monospacedDigit().weight(.medium))
            .foregroundStyle(.secondary)
        }
        if collection == nil && !settings.favorites.isEmpty {
          Text("Favoriler").font(.title3.bold())
          ScrollView(.horizontal) {
            LazyHStack(spacing: 12) {
              ForEach(settings.favorites, id: \.self) { design in
                card(design, saved: true).frame(width: typeSize.isAccessibilitySize ? 240 : 138)
              }
            }
          }.scrollIndicators(.hidden)
          Text("Kadranlar").font(.title3.bold())
        }
        LazyVGrid(columns: columns, spacing: 16) {
          ForEach(visibleForms) { form in
            let active = settings.design(for: slot)
            let design = active.form == form ? active : DialDesign(form: form, style: form.signature)
            card(design, saved: false)
          }
        }
      }
      .padding(18)
      .frame(maxWidth: 900)
      .frame(maxWidth: .infinity)
    }
    .background(night ? Color(hex: 0x111214) : Color(hex: 0xF6F5F1))
    .toolbar {
      ToolbarItem(placement: .primaryAction) {
        Button(night ? LocalizedStringResource("Gündüz modu") : "Gece modu", systemImage: night ? "sun.max.fill" : "moon.fill") {
          settings.appearance = night ? .day : .night
        }
      }
    }
    .sheet(item: $preview) { design in
      NavigationStack {
        DialEditor(settings: settings, slot: slot, night: night, draft: design, backgroundRGB: settings.backgroundRGB) {
          preview = nil
          showClock()
        }
      }
      #if os(macOS)
      .frame(minWidth: 450, minHeight: 660)
      #endif
    }
  }

  private func card(_ design: DialDesign, saved: Bool) -> some View {
    let selected = design == settings.design(for: slot)
    let backdrop = night ? Color(hex: 0x222328) : .white
    return Button {
      preview = design
    } label: {
      VStack(spacing: 4) {
        TimelineView(.periodic(from: .now, by: 1)) { context in
          SculptedDial(date: context.date, style: design.style, city: slot == .primary ? settings.primaryCity : settings.secondCity,
                       night: night, movement: .quartz, showSeconds: settings.showSeconds && settings.movement.showsSeconds,
                       lume: slot == .primary ? settings.lume.color : settings.secondLume.color, form: design.form,
                       tilt: saved || selected ? design.tilt : -22, customColor: design.customColor)
        }
        .frame(maxWidth: 196)
        .padding(10)
        HStack(spacing: 4) {
          VStack(alignment: .leading, spacing: 4) {
            Text(design.form.title).font(.system(.headline, design: .rounded))
            Text(design.title).font(.caption).foregroundStyle(.secondary)
          }
          Spacer(minLength: 0)
          if selected {
            Image(systemName: "checkmark").font(.caption.bold())
              .foregroundStyle(.black).frame(width: 25, height: 25).background(Color(hex: 0xFFCB36), in: Circle())
          }
        }
        .padding(.horizontal, 14).padding(.bottom, 15)
      }
      .frame(maxWidth: .infinity)
      .background(LinearGradient(colors: [backdrop.mix(with: design.color, by: night ? 0.18 : 0.37), backdrop], startPoint: .topLeading, endPoint: .bottomTrailing), in: RoundedRectangle(cornerRadius: 25))
      .overlay { RoundedRectangle(cornerRadius: 25).strokeBorder(selected ? Color(hex: 0xEBA51A) : Color.primary.opacity(0.06), lineWidth: selected ? 2 : 1) }
      .contentShape(Rectangle())
    }
    .buttonStyle(.plain)
    .accessibilityElement(children: .ignore)
    .accessibilityLabel(Text("\(Text(design.form.title)) · \(Text(design.title))"))
    .accessibilityValue(Text("\(Int(design.tilt))°"))
    .accessibilityAddTraits(selected ? [.isSelected] : [])
  }
}

private struct DialEditor: View {
  @Bindable var settings: ClockSettings
  let slot: ClockSlot
  let night: Bool
  @State var draft: DialDesign
  @State var backgroundRGB: UInt32?
  var applied: () -> Void
  @Environment(\.dismiss) private var dismiss
  @Environment(\.accessibilityReduceMotion) private var reduceMotion
  private var previewMovement: ClockMovement {
    reduceMotion && settings.movement == .mechanical ? .quartz : settings.movement
  }
  @State private var separated = false
  @State private var dragStart: Double?
  private var favorite: Binding<Bool> {
    Binding(get: { settings.favorites.contains(draft) }, set: { save in
      settings.favorites.removeAll { $0 == draft }
      if save { settings.favorites.insert(draft, at: 0) }
    })
  }

  var body: some View {
    ScrollView {
      VStack(spacing: 18) {
        TimelineView(.animation(minimumInterval: previewMovement.interval)) { context in
          SculptedDial(date: context.date, style: draft.style, city: slot == .primary ? settings.primaryCity : settings.secondCity,
                       night: night, movement: previewMovement, showSeconds: settings.showSeconds,
                       lume: slot == .primary ? settings.lume.color : settings.secondLume.color, form: draft.form,
                       tilt: separated ? 58 : draft.tilt, separation: separated ? 1 : 0, customColor: draft.customColor)
        }
        .frame(maxWidth: 300)
        .background(backgroundRGB.map(Color.init(hex:)) ?? .clear, in: RoundedRectangle(cornerRadius: 30))
        .contentShape(Rectangle())
        .simultaneousGesture(DragGesture(minimumDistance: 10)
          .onChanged { value in
            guard !separated, abs(value.translation.width) > abs(value.translation.height) else { return }
            let start = dragStart ?? draft.tilt
            dragStart = start
            draft.tilt = max(-55, min(55, start + value.translation.width * 0.35)).rounded()
          }
          .onEnded { _ in dragStart = nil })
        Toggle("Katmanları ayır", systemImage: "square.stack.3d.up.fill", isOn: $separated)
          .toggleStyle(.button).buttonStyle(.bordered)
        HStack {
          Image(systemName: "rotate.3d").accessibilityHidden(true)
          Slider(value: Binding(get: { draft.tilt }, set: { draft.tilt = $0.rounded() }), in: -55...55) { Text("Bakış açısı") }
            .accessibilityValue(Text("\(Int(draft.tilt))°"))
          Button { draft.tilt = 0 } label: {
            Text("\(Int(draft.tilt))°").monospacedDigit().frame(minWidth: 46, minHeight: 44)
          }
          .accessibilityLabel("Açıyı sıfırla")
        }.disabled(separated)
        HStack {
          Text(draft.title).font(.title3.bold())
          Spacer()
          Toggle("Favoriler", systemImage: favorite.wrappedValue ? "heart.fill" : "heart", isOn: favorite)
            .toggleStyle(.button).buttonStyle(.bordered)
        }
        DialPalette(selection: $draft.style, customColor: $draft.customColor)
        BackgroundPalette(rgb: $backgroundRGB, automatic: night ? Color(hex: 0x090F0D) : draft.color.mix(with: .white, by: 0.78))
      }
      .padding(.horizontal, 22).padding(.vertical, 12)
      .frame(maxWidth: 520).frame(maxWidth: .infinity)
    }
    .safeAreaInset(edge: .bottom) {
      Button {
        settings.backgroundRGB = backgroundRGB
        settings.apply(draft, to: slot)
        applied()
      } label: {
        Text("Saate uygula").font(.headline).frame(maxWidth: .infinity, minHeight: 52)
          .foregroundStyle(.black).background(Color(hex: 0xFFCA32), in: Capsule())
      }.buttonStyle(.plain)
        .padding(.horizontal, 22).padding(.vertical, 8)
        .frame(maxWidth: 520)
    }
    .background(LinearGradient(colors: [draft.color.opacity(night ? 0.15 : 0.37), .clear], startPoint: .top, endPoint: .bottom))
    .navigationTitle(Text(draft.form.title))
    #if os(iOS)
    .navigationBarTitleDisplayMode(.inline)
    #endif
    .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Vazgeç") { dismiss() } } }
  }
}
