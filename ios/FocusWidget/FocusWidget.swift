import ActivityKit
import SwiftUI
import WidgetKit

private let brand = Color(red: 0.18, green: 0.42, blue: 0.56)
private let breakTint = Color(red: 0.36, green: 0.62, blue: 0.45)

@main
struct FocusWidgetBundle: WidgetBundle {
  var body: some Widget {
    TodayWidget()
    FriendsWidget()
    FocusLiveActivity()
  }
}

// MARK: - Live Activity (lock screen and Dynamic Island while a session runs)

struct FocusLiveActivity: Widget {
  var body: some WidgetConfiguration {
    ActivityConfiguration(for: FocusAttributes.self) { ctx in
      LockScreenView(state: ctx.state)
        .padding(16)
        .activityBackgroundTint(Color.black.opacity(0.55))
        .activitySystemActionForegroundColor(.white)
    } dynamicIsland: { ctx in
      DynamicIsland {
        DynamicIslandExpandedRegion(.leading) {
          Label(ctx.state.title, systemImage: ctx.state.focus ? "timer" : "cup.and.saucer.fill")
            .font(.headline)
            .foregroundStyle(ctx.state.focus ? brand : breakTint)
        }
        DynamicIslandExpandedRegion(.trailing) {
          Countdown(state: ctx.state)
            .font(.title2.monospacedDigit().weight(.semibold))
            .frame(maxWidth: 110)
        }
        DynamicIslandExpandedRegion(.bottom) {
          Bar(state: ctx.state)
        }
      } compactLeading: {
        Image(systemName: ctx.state.focus ? "timer" : "cup.and.saucer.fill")
          .foregroundStyle(ctx.state.focus ? brand : breakTint)
      } compactTrailing: {
        Countdown(state: ctx.state)
          .monospacedDigit()
          .frame(maxWidth: 52)
      } minimal: {
        Image(systemName: "timer").foregroundStyle(brand)
      }
    }
  }
}

private struct LockScreenView: View {
  let state: FocusAttributes.ContentState

  var body: some View {
    VStack(alignment: .leading, spacing: 10) {
      HStack {
        Label(state.title, systemImage: state.focus ? "timer" : "cup.and.saucer.fill")
          .font(.headline)
        Spacer()
        if state.paused {
          Text(state.pausedText).font(.subheadline).foregroundStyle(.secondary)
        }
      }
      .foregroundStyle(.white)
      Countdown(state: state)
        .font(.system(size: 44, weight: .bold, design: .rounded).monospacedDigit())
        .foregroundStyle(.white)
      Bar(state: state)
    }
  }
}

/// Counts down by itself (no updates needed) unless paused.
private struct Countdown: View {
  let state: FocusAttributes.ContentState

  var body: some View {
    if let end = state.endsAt, !state.paused, end > Date() {
      Text(timerInterval: Date()...end, countsDown: true)
        .multilineTextAlignment(.trailing)
    } else {
      Text(format(state.remaining))
    }
  }
}

private struct Bar: View {
  let state: FocusAttributes.ContentState

  var body: some View {
    let tint = state.focus ? brand : breakTint
    if let end = state.endsAt, !state.paused, state.total > 0 {
      let start = end.addingTimeInterval(-Double(state.total))
      ProgressView(timerInterval: start...end, countsDown: false) { EmptyView() } currentValueLabel: { EmptyView() }
        .tint(tint)
    } else {
      ProgressView(value: Double(max(0, state.total - state.remaining)), total: Double(max(1, state.total)))
        .tint(tint)
    }
  }
}

private extension View {
  /// iOS 17 wants the background declared; earlier ones just draw it.
  @ViewBuilder func widgetBackground<B: View>(_ b: B) -> some View {
    if #available(iOS 17.0, *) {
      containerBackground(for: .widget) { b }
    } else {
      padding().background(b)
    }
  }
}

private func format(_ s: Int) -> String {
  String(format: "%d:%02d", max(0, s) / 60, max(0, s) % 60)
}

// MARK: - Home and lock screen widget

struct TodayEntry: TimelineEntry {
  let date: Date
  let data: SurfaceData?
}

struct TodayProvider: TimelineProvider {
  func placeholder(in context: Context) -> TodayEntry { TodayEntry(date: Date(), data: nil) }

  func getSnapshot(in context: Context, completion: @escaping (TodayEntry) -> Void) {
    completion(TodayEntry(date: Date(), data: SurfaceData.load()))
  }

  func getTimeline(in context: Context, completion: @escaping (Timeline<TodayEntry>) -> Void) {
    let data = SurfaceData.load()
    var entries = [TodayEntry(date: Date(), data: data)]
    // When the session ends, show the idle face without waiting for the app.
    if var d = data, d.active, d.paused != true, let end = d.endDate, end > Date() {
      d.active = false
      entries.append(TodayEntry(date: end, data: d))
    }
    completion(Timeline(entries: entries, policy: .after(Date().addingTimeInterval(60 * 30))))
  }
}

struct TodayWidget: Widget {
  var body: some WidgetConfiguration {
    StaticConfiguration(kind: "TodayWidget", provider: TodayProvider()) { entry in
      TodayView(entry: entry).widgetBackground(
        LinearGradient(colors: [brand, brand.opacity(0.75)], startPoint: .top, endPoint: .bottom)
      )
    }
    .configurationDisplayName("Focus: Study Mate")
    .supportedFamilies([.systemSmall, .systemMedium, .accessoryRectangular, .accessoryCircular])
  }
}

struct TodayView: View {
  @Environment(\.widgetFamily) var family
  let entry: TodayEntry

  private var d: SurfaceData? { entry.data }
  private var running: Bool {
    guard let d, d.active else { return false }
    if d.paused == true { return true }
    return (d.endDate ?? .distantPast) > entry.date
  }

  var body: some View {
    switch family {
    case .accessoryCircular:
      ZStack {
        AccessoryWidgetBackground()
        if running, let end = d?.endDate, d?.paused != true {
          Text(timerInterval: entry.date...end, countsDown: true)
            .font(.system(size: 13, weight: .semibold).monospacedDigit())
            .multilineTextAlignment(.center)
            .padding(4)
        } else {
          VStack(spacing: 0) {
            Image(systemName: "timer")
            Text("\(d?.todayMinutes ?? 0)").font(.headline)
          }
        }
      }
    case .accessoryRectangular:
      VStack(alignment: .leading, spacing: 2) {
        if running {
          Label(d?.title ?? "", systemImage: "timer").font(.headline)
          timer.font(.title3.monospacedDigit().weight(.semibold))
        } else {
          Label("Focus: Study Mate", systemImage: "timer").font(.headline)
          Text("\(d?.todayLabel ?? "") · \(d?.todayMinutes ?? 0) dk")
          Text(d?.streakText ?? "").foregroundStyle(.secondary)
        }
      }
    default:
      VStack(alignment: .leading, spacing: 6) {
        HStack {
          Image(systemName: "timer")
          Text(running ? (d?.title ?? "") : "Focus: Study Mate").font(.headline)
          Spacer()
        }
        Spacer(minLength: 0)
        if running {
          timer.font(.system(size: family == .systemSmall ? 34 : 40, weight: .bold, design: .rounded).monospacedDigit())
          if d?.paused == true { Text(d?.pausedText ?? "").font(.caption) }
        } else {
          Text("\(d?.todayMinutes ?? 0) dk")
            .font(.system(size: 34, weight: .bold, design: .rounded))
          Text(d?.todayLabel ?? "").font(.caption).opacity(0.85)
          if family == .systemMedium {
            Text(d?.idleText ?? "").font(.subheadline)
          }
        }
        Text(d?.streakText ?? "").font(.caption2).opacity(0.85)
      }
      .foregroundStyle(.white)
    }
  }

  @ViewBuilder private var timer: some View {
    if let end = d?.endDate, d?.paused != true, end > entry.date {
      Text(timerInterval: entry.date...end, countsDown: true)
    } else {
      Text(format(d?.remaining ?? 0))
    }
  }
}

// MARK: - Friends widget

struct FriendsWidget: Widget {
  var body: some WidgetConfiguration {
    StaticConfiguration(kind: "FriendsWidget", provider: TodayProvider()) { entry in
      FriendsView(entry: entry).widgetBackground(
        LinearGradient(
          colors: [Color(red: 0.18, green: 0.29, blue: 0.55), Color(red: 0.09, green: 0.14, blue: 0.29)],
          startPoint: .topLeading, endPoint: .bottomTrailing)
      )
    }
    .configurationDisplayName("Focus: Study Mate · Friends")
    .description("Who is studying right now.")
    .supportedFamilies([.systemMedium, .systemLarge])
  }
}

struct FriendsView: View {
  @Environment(\.widgetFamily) var family
  let entry: TodayEntry

  var body: some View {
    let d = entry.data
    let all = d?.friends ?? []
    let rows = Array(all.prefix(family == .systemLarge ? 4 : 3))
    VStack(alignment: .leading, spacing: family == .systemLarge ? 12 : 7) {
      HStack(spacing: 6) {
        Image(systemName: "person.2.fill")
        Text(d?.friendsTitle ?? "Focus: Study Mate").font(.headline)
        Spacer()
        let live = all.filter { $0.state == "focusing" || $0.state == "inRoom" }.count
        if live > 0 {
          Text("\(live)")
            .font(.caption.weight(.bold))
            .padding(.horizontal, 7).padding(.vertical, 2)
            .background(Capsule().fill(Color(red: 1, green: 0.76, blue: 0.3)))
            .foregroundStyle(Color(red: 0.12, green: 0.16, blue: 0.3))
        }
      }
      .foregroundStyle(Color(red: 1, green: 0.82, blue: 0.48))
      if rows.isEmpty {
        Spacer(minLength: 0)
        Text(d?.friendsEmpty ?? "").font(.subheadline).foregroundStyle(.white.opacity(0.85))
        Spacer(minLength: 0)
      } else {
        ForEach(rows, id: \.self) { f in
          HStack(spacing: 9) {
            ZStack(alignment: .bottomTrailing) {
              if let path = f.avatar, let img = UIImage(contentsOfFile: path) {
                Image(uiImage: img).resizable().scaledToFill()
                  .frame(width: 30, height: 30).clipShape(Circle())
              } else {
                Circle().fill(.white.opacity(0.16)).frame(width: 30, height: 30)
                  .overlay(Text(String(f.name.prefix(1)).uppercased()).font(.subheadline.weight(.bold)))
              }
              Circle().fill(dot(f.state)).frame(width: 9, height: 9)
                .overlay(Circle().stroke(Color(red: 0.12, green: 0.18, blue: 0.36), lineWidth: 1.5))
            }
            VStack(alignment: .leading, spacing: 0) {
              Text(f.name).font(.subheadline.weight(.semibold)).lineLimit(1)
              Text(f.status).font(.caption).opacity(0.8).lineLimit(1)
            }
            Spacer(minLength: 0)
          }
          .foregroundStyle(.white)
        }
        Spacer(minLength: 0)
      }
    }
  }

  private func dot(_ state: String) -> Color {
    switch state {
    case "focusing", "inRoom": return Color(red: 1, green: 0.76, blue: 0.3)
    case "online": return Color(red: 0.37, green: 0.83, blue: 0.54)
    default: return Color(red: 0.49, green: 0.54, blue: 0.66)
    }
  }
}
