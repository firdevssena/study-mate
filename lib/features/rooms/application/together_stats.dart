import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../../progress/application/progress_service.dart';
import '../../social/application/social_controller.dart';
import '../../social/domain/ranking.dart';
import '../../social/domain/social.dart';
import '../../social/presentation/leaderboard_screen.dart' show mySessionsProvider;

/// Shared streaks with each friend and the group's weekly goal.
class TogetherStats {
  const TogetherStats({this.streaks = const {}, this.weekMinutes = 0, this.goalPaid = false});

  /// Days in a row both of us studied, per friend id.
  final Map<String, int> streaks;

  /// My minutes this week plus every friend's.
  final int weekMinutes;
  final bool goalPaid;

  static const goalMinutes = 600;
  static const goalCoins = 50;
  bool get goalDone => weekMinutes >= goalMinutes;
  double get goalProgress => (weekMinutes / goalMinutes).clamp(0, 1).toDouble();
}

class TogetherRules {
  const TogetherRules._();

  /// Extra coins for a session finished together with at least one friend.
  static int bonusFor(int coins) => (coins / 4).ceil();

  static String dayKey(DateTime d) => '${d.year}-${d.month}-${d.day}';

  /// Days in a row up to today (or up to yesterday, while today is still open).
  static int streak(Set<String> days, DateTime now) {
    var d = DateTime(now.year, now.month, now.day);
    if (!days.contains(dayKey(d))) d = d.subtract(const Duration(days: 1));
    var n = 0;
    while (days.contains(dayKey(d))) {
      n++;
      d = d.subtract(const Duration(days: 1));
    }
    return n;
  }
}

class TogetherController extends Notifier<TogetherStats> {
  static const _daysKey = 'together.days';
  static const _paidKey = 'together.goalPaid';

  @override
  TogetherStats build() {
    final social = ref.watch(socialProvider);
    final sessions = ref.watch(mySessionsProvider).value ?? const [];
    final prefs = ref.read(sharedPreferencesProvider);
    final now = DateTime.now();
    final dayStart = DateTime(now.year, now.month, now.day);
    final weekStart = RankRules.start(RankPeriod.week, now)!;

    int friendToday(Friend f) =>
        f.today ?? RankRules.sampleMinutesBetween(f.id, dayStart, now);
    int friendWeek(Friend f) =>
        f.week ?? RankRules.sampleMinutes(f.id, RankPeriod.week, now);

    final myToday = sessions.where((s) => !s.endedAt.isBefore(dayStart)).fold<int>(0, (a, s) => a + s.minutes);
    final myWeek = RankRules.minutesIn(sessions, RankPeriod.week, now);

    final raw = prefs.getString(_daysKey);
    final days = <String, Set<String>>{
      if (raw != null)
        for (final e in (jsonDecode(raw) as Map<String, dynamic>).entries)
          e.key: {for (final d in e.value as List) d as String},
    };
    var changed = false;
    final today = TogetherRules.dayKey(now);
    if (myToday > 0) {
      for (final f in social.friends) {
        if (friendToday(f) > 0 && (days[f.id] ??= {}).add(today)) changed = true;
      }
    }
    if (changed) {
      prefs.setString(_daysKey, jsonEncode({
        for (final e in days.entries) e.key: (e.value.toList()..sort()).reversed.take(60).toList(),
      }));
    }

    final week = myWeek + social.friends.fold<int>(0, (a, f) => a + friendWeek(f));
    final weekRef = 'goal-${TogetherRules.dayKey(weekStart)}';
    final paid = prefs.getString(_paidKey) == weekRef;
    final stats = TogetherStats(
      streaks: {for (final f in social.friends) f.id: TogetherRules.streak(days[f.id] ?? const {}, now)},
      weekMinutes: social.friends.isEmpty ? myWeek : week,
      goalPaid: paid,
    );
    if (stats.goalDone && !paid && social.friends.isNotEmpty) {
      Future.microtask(() async {
        await ref.read(progressServiceProvider).awardPrize(TogetherStats.goalCoins, weekRef);
        await prefs.setString(_paidKey, weekRef);
        ref.invalidateSelf();
      });
    }
    return stats;
  }
}

final togetherProvider = NotifierProvider<TogetherController, TogetherStats>(TogetherController.new);
