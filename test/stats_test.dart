import 'package:flutter_test/flutter_test.dart';
import 'package:study_mate/features/stats/domain/stats.dart';

void main() {
  // Thursday 3 Dec 2026, 18:00.
  final now = DateTime(2026, 12, 3, 18);
  CompletedFocus at(int day, int minutes, [int hour = 10]) =>
      CompletedFocus(endedAt: DateTime(2026, 12, day, hour), minutes: minutes);

  test('empty', () {
    final s = StudyStats.compute([], now);
    expect(s.totalMinutes, 0);
    expect(s.currentStreak, 0);
    expect(s.last7Days, List.filled(7, 0));
  });

  test('today, week (Monday start) and total', () {
    final s = StudyStats.compute(
        [at(3, 25), at(3, 25), at(1, 50), at(1, 0), at(2, 25)],
        now);
    expect(s.todayMinutes, 50);
    expect(s.weekMinutes, 125); // Mon 30 Nov is in the week, too
  });

  test('week boundary excludes previous Sunday', () {
    final sunday = CompletedFocus(endedAt: DateTime(2026, 11, 29, 12), minutes: 40);
    final monday = CompletedFocus(endedAt: DateTime(2026, 11, 30, 12), minutes: 10);
    final s = StudyStats.compute([sunday, monday], now);
    expect(s.weekMinutes, 10);
    expect(s.totalMinutes, 50);
  });

  test('streak continues when today has no session yet', () {
    final s = StudyStats.compute([at(1, 25), at(2, 25)], now);
    expect(s.currentStreak, 2);
  });

  test('streak breaks after a missed day', () {
    final s = StudyStats.compute([at(1, 25), at(3, 25)], now);
    expect(s.currentStreak, 1);
    expect(s.longestStreak, 1);
  });

  test('longest streak across months', () {
    final s = StudyStats.compute([
      CompletedFocus(endedAt: DateTime(2026, 11, 29), minutes: 25),
      CompletedFocus(endedAt: DateTime(2026, 11, 30), minutes: 25),
      at(1, 25),
      at(3, 25),
    ], now);
    expect(s.longestStreak, 3);
    expect(s.currentStreak, 1);
  });
}
