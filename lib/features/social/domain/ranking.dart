/// Player levels (from all focus minutes ever) and the friends' leaderboard
/// for a week, a month or all time.
library;

/// A level earned with focus minutes. Each level asks 30 minutes more than
/// the one before: level 2 at 30 min, 3 at 90, 5 at 300, 10 at 1350.
class PlayerLevel {
  const PlayerLevel._(this.level, this.into, this.span);

  final int level;

  /// Minutes earned inside this level, and how many it takes.
  final int into, span;

  double get progress => span == 0 ? 0 : into / span;
  int get toNext => span - into;

  /// Total minutes needed to reach [level].
  static int minutesFor(int level) => 15 * level * (level - 1);

  factory PlayerLevel.of(int minutes) {
    var l = 1;
    while (minutesFor(l + 1) <= minutes) {
      l++;
    }
    return PlayerLevel._(l, minutes - minutesFor(l), minutesFor(l + 1) - minutesFor(l));
  }

  /// A badge that grows with the level.
  String get badge => switch (level) {
        < 5 => '🌱',
        < 10 => '🌿',
        < 20 => '🌳',
        < 35 => '⭐',
        < 50 => '🏅',
        _ => '👑',
      };
}

enum RankPeriod { week, month, all }

class RankRules {
  const RankRules._();

  /// When [period] began, as of [now] (weeks start on Monday).
  static DateTime? start(RankPeriod period, DateTime now) {
    final day = DateTime(now.year, now.month, now.day);
    return switch (period) {
      RankPeriod.week => day.subtract(Duration(days: now.weekday - 1)),
      RankPeriod.month => DateTime(now.year, now.month),
      RankPeriod.all => null,
    };
  }

  /// Minutes of the sessions that ended inside [period].
  static int minutesIn(Iterable<({DateTime endedAt, int minutes})> sessions, RankPeriod period, DateTime now) {
    final from = start(period, now);
    var sum = 0;
    for (final s in sessions) {
      if (from == null || !s.endedAt.isBefore(from)) sum += s.minutes;
    }
    return sum;
  }

  static int _hash(String s) => s.codeUnits.fold(11, (h, c) => (h * 37 + c) & 0x7fffffff);

  /// A sample friend's minutes in [period]: a steady personal pace
  /// (20–140 min a day) with day-to-day swings, so the board moves as the
  /// week goes on.
  static int sampleMinutes(String friendId, RankPeriod period, DateTime now) =>
      sampleMinutesBetween(friendId, start(period, now), now);

  /// The same between [from] (null: since they joined) and [until].
  static int sampleMinutesBetween(String friendId, DateTime? from, DateTime until) {
    final h = _hash(friendId);
    final perDay = 20 + h % 121;
    // Sample friends started using the app 10–60 days ago.
    final joined = DateTime(until.year, until.month, until.day).subtract(Duration(days: 10 + h % 51));
    final begin = from == null || from.isBefore(joined) ? joined : from;
    final last = DateTime(until.year, until.month, until.day);
    var sum = 0;
    for (var d = begin; !d.isAfter(last); d = DateTime(d.year, d.month, d.day + 1)) {
      final swing = _hash('$friendId${d.year}-${d.month}-${d.day}') % 100; // 0–99
      final dayShare = d == last ? (until.hour * 60 + until.minute) / 1440 : 1.0;
      sum += (perDay * (0.4 + swing / 82) * dayShare).round();
    }
    return sum;
  }

  /// Coins for finishing last week on the podium.
  static int weeklyPrize(int place) => switch (place) { 1 => 100, 2 => 50, 3 => 25, _ => 0 };

  /// Monday 00:00 of the week before [now]'s, and of [now]'s.
  static (DateTime, DateTime) lastWeek(DateTime now) {
    final thisWeek = start(RankPeriod.week, now)!;
    return (DateTime(thisWeek.year, thisWeek.month, thisWeek.day - 7), thisWeek);
  }
}

/// When the app may tell you about the leaderboard: never during focus,
/// never at night, and at most once a day for being overtaken.
class NudgeRules {
  const NudgeRules._();

  static const gap = Duration(hours: 24);

  static bool quietHours(DateTime now) => now.hour >= 22 || now.hour < 9;

  static bool mayNudge({required DateTime now, required bool focusing, DateTime? lastNudge}) =>
      !focusing && !quietHours(now) && (lastNudge == null || now.difference(lastNudge) >= gap);

  /// The friend who just passed you, if your place got worse.
  static String? overtakenBy(List<RankEntry> board, int? lastPlace) {
    final i = board.indexWhere((e) => e.isMe);
    if (i <= 0 || lastPlace == null || i + 1 <= lastPlace) return null;
    return board[i - 1].id;
  }
}

class RankEntry {
  const RankEntry({required this.id, required this.minutes, required this.level, this.isMe = false});
  final String id;
  final int minutes;
  final PlayerLevel level;
  final bool isMe;
}

/// Most minutes first; on a tie, you come first (you just did the work).
List<RankEntry> rankBoard(List<RankEntry> entries) => [...entries]
  ..sort((a, b) {
    final c = b.minutes.compareTo(a.minutes);
    if (c != 0) return c;
    if (a.isMe != b.isMe) return a.isMe ? -1 : 1;
    return a.id.compareTo(b.id);
  });
