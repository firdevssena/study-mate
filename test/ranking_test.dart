import 'package:flutter_test/flutter_test.dart';
import 'package:study_mate/features/social/domain/ranking.dart';

void main() {
  test('levels need 30 more minutes each step', () {
    expect(PlayerLevel.of(0).level, 1);
    expect(PlayerLevel.of(29).level, 1);
    expect(PlayerLevel.of(30).level, 2);
    expect(PlayerLevel.of(90).level, 3);
    expect(PlayerLevel.of(1350).level, 10);
    final l = PlayerLevel.of(100); // level 3: 90..180
    expect(l.into, 10);
    expect(l.span, 90);
    expect(l.toNext, 80);
  });

  test('weeks start on Monday, months on the 1st', () {
    final now = DateTime(2026, 12, 10, 15); // Thursday
    expect(RankRules.start(RankPeriod.week, now), DateTime(2026, 12, 7));
    expect(RankRules.start(RankPeriod.month, now), DateTime(2026, 12));
    expect(RankRules.start(RankPeriod.all, now), isNull);
    final s = [
      (endedAt: DateTime(2026, 11, 30, 9), minutes: 25),
      (endedAt: DateTime(2026, 12, 3, 9), minutes: 50),
      (endedAt: DateTime(2026, 12, 8, 9), minutes: 25),
    ];
    expect(RankRules.minutesIn(s, RankPeriod.week, now), 25);
    expect(RankRules.minutesIn(s, RankPeriod.month, now), 75);
    expect(RankRules.minutesIn(s, RankPeriod.all, now), 100);
  });

  test('sample friends are stable and grow as the week goes on', () {
    final mon = DateTime(2026, 12, 7, 20), fri = DateTime(2026, 12, 11, 20);
    expect(RankRules.sampleMinutes('f1', RankPeriod.week, mon), RankRules.sampleMinutes('f1', RankPeriod.week, mon));
    expect(RankRules.sampleMinutes('f1', RankPeriod.week, fri), greaterThan(RankRules.sampleMinutes('f1', RankPeriod.week, mon)));
    expect(RankRules.sampleMinutes('f1', RankPeriod.all, fri),
        greaterThanOrEqualTo(RankRules.sampleMinutes('f1', RankPeriod.month, fri)));
  });

  test('the board puts most minutes first, you ahead on a tie', () {
    final lv = PlayerLevel.of(0);
    final b = rankBoard([
      RankEntry(id: 'a', minutes: 50, level: lv),
      RankEntry(id: 'me', minutes: 50, level: lv, isMe: true),
      RankEntry(id: 'b', minutes: 90, level: lv),
    ]);
    expect(b.map((e) => e.id), ['b', 'me', 'a']);
  });

  test('prizes go to the podium; last week runs Monday to Monday', () {
    expect([1, 2, 3, 4].map(RankRules.weeklyPrize), [100, 50, 25, 0]);
    final (from, to) = RankRules.lastWeek(DateTime(2026, 12, 9, 10));
    expect(from, DateTime(2026, 11, 30));
    expect(to, DateTime(2026, 12, 7));
  });

  test('nudges: never in focus, never at night, once a day', () {
    final noon = DateTime(2026, 12, 9, 12);
    expect(NudgeRules.mayNudge(now: noon, focusing: false), isTrue);
    expect(NudgeRules.mayNudge(now: noon, focusing: true), isFalse);
    expect(NudgeRules.mayNudge(now: DateTime(2026, 12, 9, 23), focusing: false), isFalse);
    expect(NudgeRules.mayNudge(now: DateTime(2026, 12, 9, 7), focusing: false), isFalse);
    expect(NudgeRules.mayNudge(now: noon, focusing: false, lastNudge: noon.subtract(const Duration(hours: 5))), isFalse);
    expect(NudgeRules.mayNudge(now: noon, focusing: false, lastNudge: noon.subtract(const Duration(hours: 25))), isTrue);
  });

  test('being passed is noticed only when your place drops', () {
    final lv = PlayerLevel.of(0);
    final board = rankBoard([
      RankEntry(id: 'me', minutes: 40, level: lv, isMe: true),
      RankEntry(id: 'a', minutes: 60, level: lv),
      RankEntry(id: 'b', minutes: 10, level: lv),
    ]);
    expect(NudgeRules.overtakenBy(board, 1), 'a');
    expect(NudgeRules.overtakenBy(board, 2), isNull);
    expect(NudgeRules.overtakenBy(board, 3), isNull);
    expect(NudgeRules.overtakenBy(board, null), isNull);
  });
}
