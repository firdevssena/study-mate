import ActivityKit
import Foundation
import WidgetKit

/// Shows the running timer outside the app: stores it for the widgets and
/// starts, updates or ends the lock screen Live Activity.
enum FocusSurfaces {
  static func update(_ json: String) {
    UserDefaults(suiteName: SurfaceData.group)?.set(json, forKey: SurfaceData.key)
    if #available(iOS 14.0, *) { WidgetCenter.shared.reloadAllTimelines() }
    guard let data = json.data(using: .utf8),
          let d = try? JSONDecoder().decode(SurfaceData.self, from: data) else { return }
    if #available(iOS 16.2, *) { live(d) }
  }

  @available(iOS 16.2, *)
  private static func live(_ d: SurfaceData) {
    let running = Activity<FocusAttributes>.activities
    guard d.active else {
      for a in running {
        Task { await a.end(nil, dismissalPolicy: .immediate) }
      }
      return
    }
    let state = FocusAttributes.ContentState(
      endsAt: d.paused == true ? nil : d.endDate,
      remaining: d.remaining ?? 0,
      total: d.total ?? 0,
      paused: d.paused ?? false,
      focus: d.focus ?? true,
      title: d.title ?? "",
      pausedText: d.pausedText ?? ""
    )
    // Gone from the lock screen a little after it reaches zero.
    let stale = d.paused == true ? nil : d.endDate?.addingTimeInterval(60)
    let content = ActivityContent(state: state, staleDate: stale)
    if let a = running.first {
      Task { await a.update(content) }
      for extra in running.dropFirst() {
        Task { await extra.end(nil, dismissalPolicy: .immediate) }
      }
    } else if ActivityAuthorizationInfo().areActivitiesEnabled {
      _ = try? Activity.request(attributes: FocusAttributes(), content: content)
    }
  }
}
