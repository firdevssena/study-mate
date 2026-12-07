import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../../progress/application/progress_service.dart';
import '../../settings/application/settings_controller.dart';
import '../data/notification_service.dart';
import '../domain/pomodoro.dart';

/// One-shot outcome the UI shows (reward sheet, wilt message, …).
sealed class SessionEvent {
  const SessionEvent();
}

class FocusCompleted extends SessionEvent {
  const FocusCompleted(this.reward);
  final Reward reward;
}

class BreakCompleted extends SessionEvent {
  const BreakCompleted();
}

/// Why a session ended early; [leftApp] = strict mode, the app was left.
enum AbandonReason { cancelled, pauseTooLong, leftApp }

class SessionAbandoned extends SessionEvent {
  const SessionAbandoned({required this.reason, required this.wilted});
  final AbandonReason reason;
  final bool wilted;
}

class TimerState {
  const TimerState({
    this.active,
    this.nextPhase = Phase.focus,
    this.completedFocusCount = 0,
    this.event,
  });

  final ActiveSession? active;
  final Phase nextPhase;

  /// Completed focus sessions in the current cycle (long-break counter).
  final int completedFocusCount;
  final SessionEvent? event;

  TimerState copyWith({
    ActiveSession? active,
    bool clearActive = false,
    Phase? nextPhase,
    int? completedFocusCount,
    SessionEvent? event,
    bool clearEvent = false,
  }) =>
      TimerState(
        active: clearActive ? null : (active ?? this.active),
        nextPhase: nextPhase ?? this.nextPhase,
        completedFocusCount: completedFocusCount ?? this.completedFocusCount,
        event: clearEvent ? null : (event ?? this.event),
      );
}

/// Localized notification text, provided by the UI layer.
typedef NotificationText = ({String title, String body});

class TimerController extends Notifier<TimerState> {
  static const _activeKey = 'timer.active',
      _nextKey = 'timer.next',
      _countKey = 'timer.count';

  /// Set by the UI so the notification is in the user's language.
  NotificationText Function(Phase phase)? notificationText;

  var _finishing = false;

  DateTime _now() => ref.read(clockProvider)();
  TimerConfig get _config => ref.read(settingsProvider).timer;

  @override
  TimerState build() {
    final p = ref.read(sharedPreferencesProvider);
    final raw = p.getString(_activeKey);
    return TimerState(
      // Restores a session that was running when the app was killed.
      active: raw == null
          ? null
          : ActiveSession.fromJson(jsonDecode(raw) as Map<String, Object?>),
      nextPhase: Phase.values.asNameMap()[p.getString(_nextKey)] ?? Phase.focus,
      completedFocusCount: p.getInt(_countKey) ?? 0,
    );
  }

  Future<void> _persist() async {
    final p = ref.read(sharedPreferencesProvider);
    final a = state.active;
    a == null
        ? await p.remove(_activeKey)
        : await p.setString(_activeKey, jsonEncode(a.toJson()));
    await p.setString(_nextKey, state.nextPhase.name);
    await p.setInt(_countKey, state.completedFocusCount);
  }

  String _newId() {
    final r = Random.secure().nextInt(1 << 32).toRadixString(36);
    return '${_now().microsecondsSinceEpoch.toRadixString(36)}-$r';
  }

  Future<void> _schedule(ActiveSession s) async {
    final text = notificationText?.call(s.phase);
    if (text == null) return;
    try {
      await ref.read(sessionNotifierProvider).scheduleSessionEnd(
            at: s.endsAt,
            title: text.title,
            body: text.body,
          );
    } catch (_) {
      // Notifications are a convenience; the timer works without them.
    }
  }

  Future<void> _cancelNotification() async {
    try {
      await ref.read(sessionNotifierProvider).cancelSessionEnd();
    } catch (_) {}
  }

  Future<void> start([Phase? phase]) async {
    if (state.active != null) return;
    final s = ActiveSession.start(
      id: _newId(),
      phase: phase ?? state.nextPhase,
      now: _now(),
      config: _config,
    );
    state = state.copyWith(active: s, clearEvent: true);
    await _persist();
    await _schedule(s);
  }

  Future<void> pause() async {
    final a = state.active;
    if (a == null || !a.canPause(_config)) return;
    state = state.copyWith(active: a.pause(_now()));
    await _persist();
    await _cancelNotification();
  }

  Future<void> resume() async {
    final a = state.active;
    if (a == null || !a.isPaused) return;
    if (a.pauseExpired(_now(), _config)) return refresh();
    final resumed = a.resume(_now());
    state = state.copyWith(active: resumed);
    await _persist();
    await _schedule(resumed);
  }

  /// Gives up the current session. Breaks can be skipped freely.
  Future<void> cancel() async {
    final a = state.active;
    if (a == null) return;
    await _abandon(a, AbandonReason.cancelled,
        penalize: a.cancelIsPenalized(_now(), _config));
  }

  /// Strict mode: the app was left during focus. Always counts as given up.
  Future<void> abandonLeftApp() async {
    final a = state.active;
    if (a == null || a.phase != Phase.focus || _finishing) return;
    await _abandon(a, AbandonReason.leftApp, penalize: true);
  }

  /// Call periodically and when the app returns to the foreground.
  Future<void> refresh() async {
    final a = state.active;
    if (a == null || _finishing) return;
    final now = _now();
    if (a.isComplete(now)) {
      await _complete(a);
    } else if (a.pauseExpired(now, _config)) {
      await _abandon(a, AbandonReason.pauseTooLong,
          penalize: a.phase == Phase.focus);
    }
  }

  void consumeEvent() => state = state.copyWith(clearEvent: true);

  Future<void> _complete(ActiveSession a) async {
    _finishing = true;
    try {
      if (a.phase == Phase.focus) {
        Reward? reward;
        try {
          reward = await ref.read(progressServiceProvider).recordCompletedFocus(
                sessionId: a.id,
                startedAt: a.startedAt,
                // The real end time, even if the app was closed for hours.
                endedAt: a.endsAt,
                plannedSeconds: a.plannedSeconds,
              );
        } catch (e, st) {
          // Never leave the user stuck at 00:00: end the session anyway.
          debugPrint('recordCompletedFocus failed: $e\n$st');
        }
        final count = state.completedFocusCount + 1;
        state = TimerState(
          nextPhase: _config.breakAfter(count),
          completedFocusCount: count % _config.longBreakEvery,
          event: reward == null ? null : FocusCompleted(reward),
        );
      } else {
        state = state.copyWith(
          clearActive: true,
          nextPhase: Phase.focus,
          event: const BreakCompleted(),
        );
      }
      await _persist();
    } finally {
      _finishing = false;
    }
  }

  Future<void> _abandon(
    ActiveSession a,
    AbandonReason reason, {
    required bool penalize,
  }) async {
    _finishing = true;
    try {
      await _cancelNotification();
      final now = _now();
      final wilted = await ref.read(progressServiceProvider).recordAbandoned(
            sessionId: a.id,
            phase: a.phase.name,
            startedAt: a.startedAt,
            endedAt: a.pausedAt ?? now,
            plannedSeconds: a.plannedSeconds,
            penalize: penalize,
          );
      state = state.copyWith(
        clearActive: true,
        // A skipped break goes straight to focus.
        nextPhase: Phase.focus,
        event: a.phase == Phase.focus || reason == AbandonReason.pauseTooLong
            ? SessionAbandoned(reason: reason, wilted: wilted)
            : null,
      );
      await _persist();
    } finally {
      _finishing = false;
    }
  }
}

final timerControllerProvider =
    NotifierProvider<TimerController, TimerState>(TimerController.new);
