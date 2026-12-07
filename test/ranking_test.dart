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
}
