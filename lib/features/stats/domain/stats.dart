/// Pure statistics over completed focus sessions.
library;

class CompletedFocus {
  const CompletedFocus({required this.endedAt, required this.minutes});
  final DateTime endedAt;
  final int minutes;
}

class StudyStats {
  const StudyStats({
    required this.todayMinutes,
    required this.weekMinutes,
    required this.totalMinutes,
    required this.currentStreak,
    required this.longestStreak,
    required this.sessionCount,
    required this.last7Days,
    this.heatmap = const [],
    this.heatmapStart,
    this.byHour = const [],
    this.bestDayMinutes = 0,
    this.activeDays = 0,
  });

  final int todayMinutes;
  final int weekMinutes;
  final int totalMinutes;
  final int currentStreak;
  final int longestStreak;
  final int sessionCount;

  /// Minutes per day, oldest first, ending today.
  final List<int> last7Days;

  /// Minutes per day for [heatmapWeeks] whole weeks (Monday first), oldest
  /// first, ending with the current week; days after today are -1.
  final List<int> heatmap;
  final DateTime? heatmapStart;
  static const heatmapWeeks = 12;

  /// Minutes finished in each hour of the day (0–23), all time.
  final List<int> byHour;

  final int bestDayMinutes;

  /// Days with at least one finished session.
  final int activeDays;

  int get averagePerActiveDay =>
      activeDays == 0 ? 0 : (totalMinutes / activeDays).round();

  static DateTime _day(DateTime d) {
    final l = d.toLocal();
    return DateTime(l.year, l.month, l.day);
  }

  factory StudyStats.compute(List<CompletedFocus> sessions, DateTime now) {
    final today = _day(now);
    // Week starts on Monday.
    final weekStart = today.subtract(Duration(days: today.weekday - 1));
    final perDay = <DateTime, int>{};
    var total = 0;
    final byHour = List.filled(24, 0);
    for (final s in sessions) {
      final d = _day(s.endedAt);
      perDay[d] = (perDay[d] ?? 0) + s.minutes;
      total += s.minutes;
      byHour[s.endedAt.toLocal().hour] += s.minutes;
    }
    final heatStart = DateTime(
      weekStart.year,
      weekStart.month,
      weekStart.day - 7 * (heatmapWeeks - 1),
    );
    final heat = [
      for (var i = 0; i < heatmapWeeks * 7; i++)
        () {
          final d = DateTime(
            heatStart.year,
            heatStart.month,
            heatStart.day + i,
          );
          return d.isAfter(today) ? -1 : (perDay[d] ?? 0);
        }(),
    ];
    var week = 0;
    perDay.forEach((d, m) {
      if (!d.isBefore(weekStart) && !d.isAfter(today)) week += m;
    });

    // Current streak: consecutive days ending today, or yesterday if
    // nothing was done yet today (the streak is not broken until midnight).
    var cursor = perDay.containsKey(today)
        ? today
        : DateTime(today.year, today.month, today.day - 1);
    var current = 0;
    while (perDay.containsKey(cursor)) {
      current++;
      cursor = DateTime(cursor.year, cursor.month, cursor.day - 1);
    }

    final days = perDay.keys.toList()..sort();
    var longest = 0, run = 0;
    DateTime? prev;
    for (final d in days) {
      final consecutive =
          prev != null && DateTime(prev.year, prev.month, prev.day + 1) == d;
      run = consecutive ? run + 1 : 1;
      if (run > longest) longest = run;
      prev = d;
    }

    final last7 = [
      for (var i = 6; i >= 0; i--)
        perDay[DateTime(today.year, today.month, today.day - i)] ?? 0,
    ];

    return StudyStats(
      todayMinutes: perDay[today] ?? 0,
      weekMinutes: week,
      totalMinutes: total,
      currentStreak: current,
      longestStreak: longest,
      sessionCount: sessions.length,
      last7Days: last7,
      heatmap: heat,
      heatmapStart: heatStart,
      byHour: byHour,
      bestDayMinutes: perDay.values.fold(0, (a, b) => b > a ? b : a),
      activeDays: perDay.length,
    );
  }
}
