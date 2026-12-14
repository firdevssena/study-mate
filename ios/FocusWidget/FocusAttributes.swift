import ActivityKit
import Foundation

/// Shared by the app (which starts and updates the Live Activity) and the
/// widget extension (which draws it), so both must compile this file.
@available(iOS 16.1, *)
struct FocusAttributes: ActivityAttributes {
  struct ContentState: Codable, Hashable {
    /// When the countdown reaches zero; nil while paused.
    var endsAt: Date?
    /// Seconds left, shown as-is while paused.
    var remaining: Int
    var total: Int
    var paused: Bool
    var focus: Bool
    var title: String
    var pausedText: String
  }
}

/// What the app last sent, kept in the shared app group for the widgets.
/// A friend on the friends widget: name, what they are doing, and
/// `inRoom` / `focusing` / `online` / `offline`.
struct FriendRow: Codable, Hashable {
  var name: String
  var status: String
  var state: String
  var avatar: String?
}

struct SurfaceData: Codable {
  var active: Bool
  var focus: Bool?
  var paused: Bool?
  var endsAt: Double?
  var startedAt: Double?
  var remaining: Int?
  var total: Int?
  var title: String?
  var pausedText: String?
  var idleText: String?
  var todayLabel: String?
  var todayMinutes: Int?
  var streakText: String?
  var friendsTitle: String?
  var friendsEmpty: String?
  var friends: [FriendRow]?

  static let group = "group.app.studymate.studyMate"
  static let key = "surfaces"

  static func load() -> SurfaceData? {
    guard let json = UserDefaults(suiteName: group)?.string(forKey: key),
          let data = json.data(using: .utf8) else { return nil }
    return try? JSONDecoder().decode(SurfaceData.self, from: data)
  }

  var endDate: Date? { endsAt.map { Date(timeIntervalSince1970: $0 / 1000) } }
}
