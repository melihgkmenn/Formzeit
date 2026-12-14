import SwiftUI
import Observation

@MainActor @Observable
final class ClockSettings {
  var backgroundRGB: UInt32? {
    didSet { defaults.set(backgroundRGB.map { Int($0) }, forKey: "backgroundRGB") }
  }
  var customColor: UInt32? { didSet { defaults.set(customColor.map { Int($0) }, forKey: "dialRGB") } }
  var secondCustomColor: UInt32? { didSet { defaults.set(secondCustomColor.map { Int($0) }, forKey: "secondDialRGB") } }
  var primaryForm: DialForm { didSet { save(primaryForm.rawValue, "primaryForm") } }
  var secondaryForm: DialForm { didSet { save(secondaryForm.rawValue, "secondaryForm") } }
  var primaryTilt: Double { didSet { save(primaryTilt, "primaryTilt") } }
  var secondaryTilt: Double { didSet { save(secondaryTilt, "secondaryTilt") } }
  var favorites: [DialDesign] {
    didSet {
      if let data = try? JSONEncoder().encode(favorites) { save(data, "favoriteDials") }
    }
  }

  func design(for slot: ClockSlot) -> DialDesign {
    slot == .primary
      ? DialDesign(form: primaryForm, style: style, tilt: primaryTilt, customColor: customColor)
      : DialDesign(form: secondaryForm, style: secondStyle, tilt: secondaryTilt, customColor: secondCustomColor)
  }

  func apply(_ design: DialDesign, to slot: ClockSlot) {
    if slot == .primary {
      primaryForm = design.form
      style = design.style
      primaryTilt = design.tilt
      customColor = design.customColor
    } else {
      secondaryForm = design.form
      secondStyle = design.style
      secondaryTilt = design.tilt
      secondCustomColor = design.customColor
    }
  }

  var style: DialStyle { didSet { customColor = nil; save(style.rawValue, "dial") } }
  var secondStyle: DialStyle { didSet { secondCustomColor = nil; save(secondStyle.rawValue, "secondDial") } }
  var appearance: ClockAppearance { didSet { save(appearance.rawValue, "appearance") } }
  var movement: ClockMovement { didSet { save(movement.rawValue, "movement") } }
  var showSeconds: Bool { didSet { save(showSeconds, "showSeconds") } }
  var city: ClockCity { didSet { save(city.rawValue, "city") } }
  var secondCity: ClockCity { didSet { save(secondCity.rawValue, "secondCity") } }
  var dual: Bool { didSet { save(dual, "dual") } }
  var landscapeFullScreen: Bool { didSet { save(landscapeFullScreen, "landscapeFullScreen") } }
  var keepAwake: Bool { didSet { save(keepAwake, "keepAwake") } }
  var inverted: Bool { didSet { save(inverted, "inverted") } }
  var lume: LumeColor { didSet { save(lume.rawValue, "lume") } }
  var secondLume: LumeColor { didSet { save(secondLume.rawValue, "secondLume") } }
  var language: AppLanguage { didSet { save(language.rawValue, "appLanguage") } }
  var followDeviceTimeZone: Bool { didSet { save(followDeviceTimeZone, "followDeviceTimeZone") } }
  var primaryCity: ClockCity { followDeviceTimeZone ? .local : city }
  private let defaults: UserDefaults
  init(defaults: UserDefaults = .standard) {
    self.defaults = defaults
    let d = defaults
    backgroundRGB = (d.object(forKey: "backgroundRGB") as? NSNumber)?.uint32Value
    customColor = (d.object(forKey: "dialRGB") as? NSNumber)?.uint32Value
    secondCustomColor = (d.object(forKey: "secondDialRGB") as? NSNumber)?.uint32Value
    primaryForm = DialForm(rawValue: d.string(forKey: "primaryForm") ?? "") ?? .spiral
    secondaryForm = DialForm(rawValue: d.string(forKey: "secondaryForm") ?? "") ?? .tide
    primaryTilt = d.double(forKey: "primaryTilt")
    secondaryTilt = d.double(forKey: "secondaryTilt")
    favorites = d.data(forKey: "favoriteDials").flatMap { try? JSONDecoder().decode([DialDesign].self, from: $0) } ?? []
    style = DialStyle(rawValue: d.string(forKey: "dial") ?? "") ?? .solar
    secondStyle = DialStyle(rawValue: d.string(forKey: "secondDial") ?? "") ?? .lagoon
    appearance = ClockAppearance(rawValue: d.string(forKey: "appearance") ?? "") ?? .day
    let savedMovement = ClockMovement(rawValue: d.string(forKey: "movement") ?? "") ?? .mechanical
    movement = savedMovement == .silent ? .mechanical : savedMovement
    showSeconds = d.object(forKey: "showSeconds") as? Bool ?? (savedMovement != .silent)
    city = ClockCity(rawValue: d.string(forKey: "city") ?? "") ?? .local
    secondCity = ClockCity(rawValue: d.string(forKey: "secondCity") ?? "") ?? .zurich
    dual = d.bool(forKey: "dual")
    landscapeFullScreen = d.object(forKey: "landscapeFullScreen") as? Bool ?? true
    keepAwake = d.object(forKey: "keepAwake") as? Bool ?? true
    inverted = d.bool(forKey: "inverted")
    let savedLume = LumeColor(rawValue: d.string(forKey: "lume") ?? "") ?? .mint
    lume = savedLume
    secondLume = LumeColor(rawValue: d.string(forKey: "secondLume") ?? "") ?? savedLume
    language = AppLanguage(rawValue: d.string(forKey: "appLanguage") ?? "") ?? .turkish
    followDeviceTimeZone = d.object(forKey: "followDeviceTimeZone") as? Bool ?? true
  }
  private func save(_ value: Any, _ key: String) { defaults.set(value, forKey: key) }
  func isNight(system: ColorScheme) -> Bool {
    appearance == .night || (appearance == .system && system == .dark)
  }
}

enum ClockAppearance: String, CaseIterable, Identifiable {
  case day, night, system
  var id: String { rawValue }
  var title: LocalizedStringResource {
    switch self { case .day: "Gündüz"; case .night: "Gece"; case .system: "Otomatik" }
  }
}
