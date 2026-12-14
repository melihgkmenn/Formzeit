import SwiftUI

struct ContentView: View {
  @AppStorage("watchForm") private var form: DialForm = .spiral
  @AppStorage("watchDial") private var style: DialStyle = .solar
  @AppStorage("watchNight") private var night = false
  @AppStorage("watchCity") private var city: ClockCity = .local
  @AppStorage("watchLume") private var lume: LumeColor = .mint
  @AppStorage("watchLanguage") private var language: AppLanguage = .system
  @AppStorage("watchMovement") private var movement: ClockMovement = .quartz
  @AppStorage("watchShowSeconds") private var showSeconds = true
  @Environment(\.isLuminanceReduced) private var luminanceReduced
  @Environment(\.accessibilityReduceMotion) private var reduceMotion
  @Environment(\.scenePhase) private var scenePhase
  @State private var settingsVisible = false
  private var activeMovement: ClockMovement { reduceMotion && movement == .mechanical ? .quartz : movement }
  private var snapshot: ClockWidgetSettings {
    ClockWidgetSettings(primary: DialDesign(form: form, style: style), city: city, night: night, lume: lume, language: language)
  }
  var body: some View {
    TimelineView(.animation(minimumInterval: luminanceReduced ? 60 : activeMovement.interval, paused: scenePhase == .background)) { context in
      Button {
        settingsVisible = true
      } label: {
        SculptedDial(date: context.date, style: style, city: city, night: night || luminanceReduced, movement: luminanceReduced ? .silent : activeMovement, showSeconds: showSeconds, lume: lume.color, form: luminanceReduced ? .classic : form)
          .frame(maxWidth: .infinity, maxHeight: .infinity)
          .contentShape(Rectangle())
      }
      .buttonStyle(.plain)
      .accessibilityHint("Saat ayarlarını açmak için dokun.")
    }
      .frame(maxWidth: .infinity, maxHeight: .infinity)
      .background(.black)
      .ignoresSafeArea()
      .sheet(isPresented: $settingsVisible) {
        NavigationStack {
          Form {
            Picker(selection: $form) {
              ForEach(DialCollection.allCases) { group in
                Section {
                  ForEach(DialForm.allCases.filter { $0.collection == group }) { item in
                    DialChoice(form: item, style: style, night: night, lume: lume.color, title: item.title).tag(item)
                  }
                } header: {
                  Text(group.title)
                }
              }
            } label: {
              Text("Biçim")
            }
            Picker(selection: $style) {
              ForEach(DialStyle.allCases) { item in
                DialChoice(form: form, style: item, night: night, lume: lume.color, title: item.title).tag(item)
              }
            } label: {
              Text("Kadran")
            }
            Toggle("Gece modu", isOn: $night)
            Picker("Gece fosforu", selection: $lume) { ForEach(LumeColor.allCases) { Text($0.title).tag($0) } }
            Picker("Hareket", selection: $movement) { ForEach(ClockMovement.selectable) { Text($0.title).tag($0) } }
            if movement.showsSeconds { Toggle("Saniye ibresi", isOn: $showSeconds) }
            Picker("Şehir", selection: $city) { ForEach(ClockCity.allCases) { Text($0.title).tag($0) } }
            Picker("Uygulama dili", selection: $language) { ForEach(AppLanguage.allCases) { Text($0.title).tag($0) } }
          }
          .navigationTitle("Görünüm")
        }
      }
    .onChange(of: snapshot, initial: true) { _, value in value.publish() }
    .environment(\.locale, language.locale)
    .environment(\.layoutDirection, language.layoutDirection)
  }
}

/// A row that shows the dial it selects, so choices are made by look rather than name.
private struct DialChoice: View {
  let form: DialForm
  let style: DialStyle
  let night: Bool
  let lume: Color
  let title: LocalizedStringResource
  private static let tenTen = Calendar.current.date(bySettingHour: 10, minute: 9, second: 30, of: .now) ?? .now

  var body: some View {
    HStack(spacing: 10) {
      SculptedDial(date: Self.tenTen, style: style, city: .local, night: night, movement: .quartz,
                   showSeconds: false, lume: lume, form: form, tilt: -18)
        .frame(width: 40, height: 40)
        .accessibilityHidden(true)
      Text(title).lineLimit(2)
    }
  }
}
