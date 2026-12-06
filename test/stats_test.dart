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

  test('12-week calendar, hours of the day, best day and average', () {
    final now = DateTime(2026, 12, 3, 20); // a Thursday
    final s = StudyStats.compute([
      CompletedFocus(endedAt: DateTime(2026, 12, 3, 9, 30), minutes: 25),
      CompletedFocus(endedAt: DateTime(2026, 12, 3, 9, 59), minutes: 25),
      CompletedFocus(endedAt: DateTime(2026, 12, 1, 21), minutes: 30),
      CompletedFocus(endedAt: DateTime(2026, 9, 1, 8), minutes: 99), // too old for the grid
    ], now);
    expect(s.heatmap.length, StudyStats.heatmapWeeks * 7);
    expect(s.heatmapStart!.weekday, DateTime.monday);
    // This week: Mon 30 Nov … Sun 6 Dec; Tue = 30, Thu = 50, Fri–Sun in the future.
    final week = s.heatmap.sublist(s.heatmap.length - 7);
    expect(week, [0, 30, 0, 50, -1, -1, -1]);
    expect(s.heatmap.where((v) => v == 99), isEmpty);
    expect(s.byHour[9], 50);
    expect(s.byHour[21], 30);
    expect(s.bestDayMinutes, 99);
    expect(s.activeDays, 3);
    expect(s.averagePerActiveDay, ((50 + 30 + 99) / 3).round());
  });
}
