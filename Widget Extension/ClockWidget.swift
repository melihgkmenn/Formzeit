import SwiftUI
import WidgetKit
import AppIntents
import OSLog

struct ClockWidget: Widget {
  var body: some WidgetConfiguration {
    AppIntentConfiguration(kind: "Formzeit.Clock", intent: ClockWidgetConfiguration.self, provider: ClockWidgetProvider()) { entry in
      ClockWidgetView(entry: entry)
        .id(entry.configuration)
        .environment(\.locale, entry.configuration.language.locale)
        .environment(\.layoutDirection, entry.configuration.language.layoutDirection)
        .containerBackground(entry.configuration.background, for: .widget)
        .widgetURL(URL(string: "formzeit://clock"))
    }
    .configurationDisplayName("Formzeit • Saat")
    .description("Kendi rengin, kendi şehrin. Tek veya çift analog saat.")
    #if os(watchOS)
    .supportedFamilies([.accessoryCircular, .accessoryRectangular, .accessoryInline])
    #elseif os(visionOS)
    .supportedFamilies([.systemSmall, .systemMedium, .systemLarge, .systemExtraLarge, .systemExtraLargePortrait])
    .supportedMountingStyles([.elevated, .recessed])
    #elseif os(macOS)
    .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    #else
    .supportedFamilies([.systemSmall, .systemMedium, .systemLarge, .accessoryCircular, .accessoryRectangular, .accessoryInline])
    #endif
  }
}

struct ClockWidgetProvider: AppIntentTimelineProvider {
  func recommendations() -> [AppIntentRecommendation<ClockWidgetConfiguration>] {
    [AppIntentRecommendation(intent: ClockWidgetConfiguration(), description: "Formzeit • Yerel saat")]
  }
  func placeholder(in context: Context) -> ClockWidgetEntry {
    ClockWidgetEntry(date: .now, configuration: ClockWidgetSettings(ClockWidgetConfiguration()))
  }
  func snapshot(for configuration: ClockWidgetConfiguration, in context: Context) async -> ClockWidgetEntry {
    ClockWidgetEntry(date: .now, configuration: settings(for: configuration, phase: "snapshot"))
  }
  func timeline(for configuration: ClockWidgetConfiguration, in context: Context) async -> Timeline<ClockWidgetEntry> {
    let now = Date()
    let start = Calendar.current.dateInterval(of: .minute, for: now)?.start ?? now
    let settings = settings(for: configuration, phase: "timeline")
    let entries = (0..<60).map { ClockWidgetEntry(date: start.addingTimeInterval(Double($0) * 60), configuration: settings) }
    return Timeline(entries: entries, policy: .atEnd)
  }

  private func settings(for configuration: ClockWidgetConfiguration, phase: String) -> ClockWidgetSettings {
    let settings = ClockWidgetSettings(configuration)
    #if DEBUG
    Logger(subsystem: Bundle.main.bundleIdentifier ?? "Formzeit.Widget", category: "Configuration")
      .info("\(phase, privacy: .public): dial=\(settings.dial.rawValue, privacy: .public), secondDial=\(settings.secondDial.rawValue, privacy: .public), night=\(settings.night), lume=\(settings.lume.rawValue, privacy: .public)")
    #endif
    return settings
  }
}

struct ClockWidgetEntry: TimelineEntry {
  var date: Date
  var configuration: ClockWidgetSettings
}

private struct ClockWidgetView: View {
  var entry: ClockWidgetEntry
  @Environment(\.widgetFamily) private var family
  @Environment(\.locale) private var locale
  @Environment(\.widgetRenderingMode) private var renderingMode
  #if os(visionOS)
  @Environment(\.levelOfDetail) private var detail
  #endif
  private var compact: Bool {
    #if os(visionOS)
    detail == .simplified
    #else
    false
    #endif
  }
  private var labelColor: Color {
    guard renderingMode == .fullColor else { return .primary }
    return settings.backgroundRGB.map(Color.contrastingText(on:)) ?? (settings.night ? .white : .primary)
  }
  private var settings: ClockWidgetSettings { entry.configuration }

  var body: some View {
    switch family {
    #if os(iOS) || os(watchOS)
    case .accessoryInline:
      Text("\(Text(settings.city.title)) \(settings.city.time(entry.date, locale: locale))")
    case .accessoryCircular:
      face(settings.primary, city: settings.city, lume: settings.lume)
    case .accessoryRectangular:
      HStack {
        face(settings.primary, city: settings.city, lume: settings.lume)
        label(settings.city)
      }
    #endif
    default:
      #if os(watchOS)
      face(settings.primary, city: settings.city, lume: settings.lume)
      #else
      if settings.dual && family != .systemSmall {
        GeometryReader { proxy in
          let layout = proxy.size.height > proxy.size.width ? AnyLayout(VStackLayout()) : AnyLayout(HStackLayout())
          layout {
            clock(settings.primary, city: settings.city, lume: settings.lume)
            clock(settings.secondary, city: settings.secondCity, lume: settings.secondLume ?? settings.lume)
          }.frame(maxWidth: .infinity, maxHeight: .infinity)
        }
      } else if family == .systemMedium {
        HStack {
          face(settings.primary, city: settings.city, lume: settings.lume)
          label(settings.city)
        }
      } else {
        face(settings.primary, city: settings.city, lume: settings.lume)
      }
      #endif
    }
  }

  private func label(_ city: ClockCity) -> some View {
    VStack(alignment: .leading) {
      if !compact { Text(city.title).font(.caption).lineLimit(1) }
      Text(city.time(entry.date, locale: locale)).font(.system(compact ? .largeTitle : .title3, design: .rounded, weight: .semibold))
        .monospacedDigit().lineLimit(1).minimumScaleFactor(0.6)
    }.foregroundStyle(labelColor)
  }

  @ViewBuilder private func face(_ design: DialDesign, city: ClockCity, lume: LumeColor) -> some View {
    let dial = SculptedDial(date: entry.date, style: design.style, city: city, night: settings.night,
                            movement: .digital, showSeconds: false, lume: lume.color, form: design.form,
                            tilt: compact ? 0 : design.tilt, customColor: design.customColor)
    if renderingMode == .fullColor {
      dial
    } else if family.isSystem {
      // The inactive Mac desktop (and tinted Home Screens) repaint widgets in one color and keep
      // only opacity. Turning brightness into opacity keeps the selected form's relief readable.
      dial.compositingGroup().luminanceToAlpha()
    } else {
      WidgetAnalogDial(date: entry.date, style: design.style, city: city, night: settings.night, lume: lume)
    }
  }

  private func clock(_ design: DialDesign, city: ClockCity, lume: LumeColor) -> some View {
    VStack(spacing: 4) {
      face(design, city: city, lume: lume)
      Text(city.title).foregroundStyle(labelColor).font(compact ? .headline : .caption).lineLimit(1).minimumScaleFactor(0.6)
    }
  }
}

private extension WidgetFamily {
  var isSystem: Bool {
    #if os(watchOS)
    false
    #else
    switch self {
    case .systemSmall, .systemMedium, .systemLarge, .systemExtraLarge: true
    #if os(visionOS)
    case .systemExtraLargePortrait: true
    #endif
    default: false
    }
    #endif
  }
}
