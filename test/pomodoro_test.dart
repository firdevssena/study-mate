import 'package:flutter_test/flutter_test.dart';
import 'package:study_mate/features/timer/domain/pomodoro.dart';

void main() {
  const config = TimerConfig();
  final t0 = DateTime(2026, 12, 3, 10);
  ActiveSession focus() => ActiveSession.start(
      id: 'a', phase: Phase.focus, now: t0, config: config);

  test('remaining time is derived from timestamps', () {
    final s = focus();
    expect(s.remainingSeconds(t0), 25 * 60);
    expect(s.remainingSeconds(t0.add(const Duration(minutes: 10))), 15 * 60);
    expect(s.isComplete(t0.add(const Duration(minutes: 25))), isTrue);
  });

  test('app closed for hours: completes with the real end time', () {
    final s = focus();
    final later = t0.add(const Duration(hours: 5));
    expect(s.isComplete(later), isTrue);
    expect(s.endsAt, t0.add(const Duration(minutes: 25)));
    expect(s.elapsedSeconds(later), 25 * 60);
  });

  test('pause freezes time and extends the end', () {
    var s = focus().pause(t0.add(const Duration(minutes: 5)));
    expect(s.remainingSeconds(t0.add(const Duration(minutes: 8))), 20 * 60);
    s = s.resume(t0.add(const Duration(minutes: 8)));
    expect(s.pausedSeconds, 180);
    expect(s.endsAt, t0.add(const Duration(minutes: 28)));
    expect(s.remainingSeconds(t0.add(const Duration(minutes: 18))), 10 * 60);
  });

  test('pause limits', () {
    var s = focus();
    for (var i = 0; i < config.maxPausesPerSession; i++) {
      expect(s.canPause(config), isTrue);
      s = s.pause(t0).resume(t0);
    }
    expect(s.canPause(config), isFalse);
  });

  test('a too-long pause expires', () {
    final s = focus().pause(t0);
    expect(s.pauseExpired(t0.add(const Duration(minutes: 4)), config), isFalse);
    expect(s.pauseExpired(t0.add(const Duration(minutes: 6)), config), isTrue);
  });

  test('grace period: cancelling right away is not penalized', () {
    final s = focus();
    expect(s.cancelIsPenalized(t0.add(const Duration(seconds: 5)), config),
        isFalse);
    expect(s.cancelIsPenalized(t0.add(const Duration(minutes: 2)), config),
        isTrue);
    final b = ActiveSession.start(
        id: 'b', phase: Phase.shortBreak, now: t0, config: config);
    expect(b.cancelIsPenalized(t0.add(const Duration(minutes: 3)), config),
        isFalse);
  });

  test('clock moved backwards never yields negative elapsed', () {
    expect(focus().elapsedSeconds(t0.subtract(const Duration(hours: 1))), 0);
  });

  test('long break every 4th focus', () {
    expect(config.breakAfter(1), Phase.shortBreak);
    expect(config.breakAfter(3), Phase.shortBreak);
    expect(config.breakAfter(4), Phase.longBreak);
  });

  test('json round trip', () {
    final s = focus().pause(t0.add(const Duration(minutes: 1)));
    final r = ActiveSession.fromJson(s.toJson());
    expect(r.startedAt, s.startedAt);
    expect(r.pausedAt, s.pausedAt);
    expect(r.pauseCount, 1);
    expect(r.phase, Phase.focus);
  });
}
