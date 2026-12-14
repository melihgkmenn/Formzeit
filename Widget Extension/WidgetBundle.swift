import SwiftUI
import WidgetKit

@main
struct WidgetBundleDefinition: WidgetBundle {
  var body: some Widget {
    ClockWidget()
    #if os(iOS)
    LockScreenClockWidget()
    #endif
    #if !os(visionOS)
    ClockControl()
    #endif
  }
}
