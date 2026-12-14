import SwiftUI
import WidgetKit

/// A value snapshot of the edited intent, independent of App Intents parameter storage.
struct ClockWidgetSettings: Codable, Hashable, Sendable {
  var backgroundRGB: UInt32?
  var background: Color {
    backgroundRGB.map(Color.init(hex:)) ?? (night ? Color(hex: 0x090F0D) : primary.color.opacity(0.22))
  }

  var primary: DialDesign
  var secondary: DialDesign
  var dial: DialStyle { primary.style }
  var secondDial: DialStyle { secondary.style }
  var city: ClockCity
  var night: Bool
  var lume: LumeColor
  var language: AppLanguage
  var dual: Bool
  var secondCity: ClockCity
  var secondLume: LumeColor?

  init(primary: DialDesign, city: ClockCity, night: Bool, lume: LumeColor, language: AppLanguage,
       dual: Bool = false, secondCity: ClockCity = .zurich,
       secondary: DialDesign = DialDesign(form: .tide, style: .lagoon), secondLume: LumeColor? = nil,
       backgroundRGB: UInt32? = nil) {
    self.backgroundRGB = backgroundRGB
    self.primary = primary
    self.city = city
    self.night = night
    self.lume = lume
    self.language = language
    self.dual = dual
    self.secondCity = secondCity
    self.secondary = secondary
    self.secondLume = secondLume
  }

  init(_ configuration: ClockWidgetConfiguration) {
    #if os(macOS)
    let backdrop = configuration.backdrop.flatMap(DialStyle.init(rawValue:))
    #else
    let backdrop = configuration.backdrop
    #endif
    let override = backdrop?.color.rgb(in: EnvironmentValues())
    if configuration.followApp, let current = Self.saved {
      self = current
      if let override { backgroundRGB = override }
      return
    }
    #if os(macOS)
    let dial = DialStyle(rawValue: configuration.dial) ?? .solar
    city = ClockCity(rawValue: configuration.city) ?? .local
    lume = LumeColor(rawValue: configuration.lume) ?? .mint
    language = AppLanguage(rawValue: configuration.language) ?? .system
    secondCity = ClockCity(rawValue: configuration.secondCity) ?? .zurich
    let secondDial = DialStyle(rawValue: configuration.secondDial) ?? .lagoon
    secondLume = configuration.secondLume.flatMap(LumeColor.init(rawValue:))
    #else
    let dial = configuration.dial
    city = configuration.city
    lume = configuration.lume
    language = configuration.language
    secondCity = configuration.secondCity
    let secondDial = configuration.secondDial
    secondLume = configuration.secondLume
    #endif
    backgroundRGB = override
    primary = DialDesign(form: configuration.followApp ? .spiral : .classic, style: dial)
    secondary = DialDesign(form: configuration.followApp ? .tide : .classic, style: secondDial)
    night = configuration.night
    dual = configuration.dual
  }

  #if os(macOS)
  // Mac app groups prefixed with the team ID need no provisioning profile; "group." IDs do,
  // and the Mac's wildcard development profile can't carry them.
  private static let group = "3RQG7N49WW.app.bitrig.new.8a945682-55a5-4dce-bb90-fc7140a8fd5f"
  #else
  private static let group = "group.app.bitrig.new.8a945682-55a5-4dce-bb90-fc7140a8fd5f"
  #endif
  private static let key = "clockSnapshot.v1"
  private static var saved: Self? {
    guard let data = UserDefaults(suiteName: group)?.data(forKey: key) else { return nil }
    return try? JSONDecoder().decode(Self.self, from: data)
  }

  func publish() {
    guard self != Self.saved, let data = try? JSONEncoder().encode(self),
          let defaults = UserDefaults(suiteName: Self.group) else { return }
    defaults.set(data, forKey: Self.key)
    WidgetCenter.shared.reloadAllTimelines()
  }
}
