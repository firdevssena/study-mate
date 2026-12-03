/// Pure, side-effect-free pomodoro logic.
///
/// Time is never counted by a ticking timer. Everything is derived from
/// timestamps (start, pause start, total paused time), so the result stays
/// correct when the app is backgrounded, suspended or killed.
library;

import 'dart:math' as math;

enum Phase { focus, shortBreak, longBreak }

class TimerConfig {
  const TimerConfig({
    this.focusMinutes = 25,
    this.shortBreakMinutes = 5,
    this.longBreakMinutes = 15,
    this.longBreakEvery = 4,
    this.maxPausesPerSession = 2,
    this.maxPauseSeconds = 5 * 60,
    this.graceCancelSeconds = 10,
  });

  final int focusMinutes;
  final int shortBreakMinutes;
  final int longBreakMinutes;

  /// A long break follows every N-th completed focus session.
  final int longBreakEvery;

  /// Gentle penalty rules: a few short pauses are fine; a pause that is too
  /// long counts as giving up.
  final int maxPausesPerSession;
  final int maxPauseSeconds;

  /// Cancelling within the first seconds ("oops, wrong button") never wilts.
  final int graceCancelSeconds;

  int minutesFor(Phase phase) => switch (phase) {
        Phase.focus => focusMinutes,
        Phase.shortBreak => shortBreakMinutes,
        Phase.longBreak => longBreakMinutes,
      };

  /// Which break comes after [completedFocusCount] finished focus sessions.
  Phase breakAfter(int completedFocusCount) =>
      completedFocusCount > 0 && completedFocusCount % longBreakEvery == 0
          ? Phase.longBreak
          : Phase.shortBreak;

  TimerConfig copyWith({
    int? focusMinutes,
    int? shortBreakMinutes,
    int? longBreakMinutes,
    int? longBreakEvery,
  }) =>
      TimerConfig(
        focusMinutes: focusMinutes ?? this.focusMinutes,
        shortBreakMinutes: shortBreakMinutes ?? this.shortBreakMinutes,
        longBreakMinutes: longBreakMinutes ?? this.longBreakMinutes,
        longBreakEvery: longBreakEvery ?? this.longBreakEvery,
        maxPausesPerSession: maxPausesPerSession,
        maxPauseSeconds: maxPauseSeconds,
        graceCancelSeconds: graceCancelSeconds,
      );
}

/// A session that is currently running or paused.
class ActiveSession {
  const ActiveSession({
    required this.id,
    required this.phase,
    required this.startedAt,
    required this.plannedSeconds,
    this.pausedAt,
    this.pausedSeconds = 0,
    this.pauseCount = 0,
  });

  factory ActiveSession.start({
    required String id,
    required Phase phase,
    required DateTime now,
    required TimerConfig config,
  }) =>
      ActiveSession(
        id: id,
        phase: phase,
        startedAt: now,
        plannedSeconds: config.minutesFor(phase) * 60,
      );

  final String id;
  final Phase phase;
  final DateTime startedAt;
  final int plannedSeconds;
  final DateTime? pausedAt;

  /// Total seconds spent in *finished* pauses.
  final int pausedSeconds;
  final int pauseCount;

  bool get isPaused => pausedAt != null;

  int elapsedSeconds(DateTime now) {
    final reference = pausedAt ?? now;
    final raw = reference.difference(startedAt).inSeconds - pausedSeconds;
    // Guards against the device clock being moved backwards.
    return raw.clamp(0, plannedSeconds);
  }

  int remainingSeconds(DateTime now) =>
      math.max(0, plannedSeconds - elapsedSeconds(now));

  double progress(DateTime now) =>
      plannedSeconds == 0 ? 1 : elapsedSeconds(now) / plannedSeconds;

  bool isComplete(DateTime now) => !isPaused && remainingSeconds(now) == 0;

  /// When the session will (or did) end, if it keeps running.
  DateTime get endsAt =>
      startedAt.add(Duration(seconds: plannedSeconds + pausedSeconds));

  bool canPause(TimerConfig config) =>
      !isPaused && pauseCount < config.maxPausesPerSession;

  bool pauseExpired(DateTime now, TimerConfig config) =>
      isPaused && now.difference(pausedAt!).inSeconds > config.maxPauseSeconds;

  /// Cancelling now should wilt something (focus only, after grace period).
  bool cancelIsPenalized(DateTime now, TimerConfig config) =>
      phase == Phase.focus && elapsedSeconds(now) > config.graceCancelSeconds;

  ActiveSession pause(DateTime now) {
    if (isPaused) return this;
    return _copy(pausedAt: now, pauseCount: pauseCount + 1);
  }

  ActiveSession resume(DateTime now) {
    if (!isPaused) return this;
    final pausedFor = math.max(0, now.difference(pausedAt!).inSeconds);
    return _copy(clearPausedAt: true, pausedSeconds: pausedSeconds + pausedFor);
  }

  ActiveSession _copy({
    DateTime? pausedAt,
    bool clearPausedAt = false,
    int? pausedSeconds,
    int? pauseCount,
  }) =>
      ActiveSession(
        id: id,
        phase: phase,
        startedAt: startedAt,
        plannedSeconds: plannedSeconds,
        pausedAt: clearPausedAt ? null : (pausedAt ?? this.pausedAt),
        pausedSeconds: pausedSeconds ?? this.pausedSeconds,
        pauseCount: pauseCount ?? this.pauseCount,
      );

  Map<String, Object?> toJson() => {
        'id': id,
        'phase': phase.name,
        'startedAt': startedAt.toUtc().toIso8601String(),
        'plannedSeconds': plannedSeconds,
        'pausedAt': pausedAt?.toUtc().toIso8601String(),
        'pausedSeconds': pausedSeconds,
        'pauseCount': pauseCount,
      };

  factory ActiveSession.fromJson(Map<String, Object?> json) => ActiveSession(
        id: json['id']! as String,
        phase: Phase.values.byName(json['phase']! as String),
        startedAt: DateTime.parse(json['startedAt']! as String).toLocal(),
        plannedSeconds: json['plannedSeconds']! as int,
        pausedAt: json['pausedAt'] == null
            ? null
            : DateTime.parse(json['pausedAt']! as String).toLocal(),
        pausedSeconds: json['pausedSeconds']! as int,
        pauseCount: json['pauseCount']! as int,
      );
}
