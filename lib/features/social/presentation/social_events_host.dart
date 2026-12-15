import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n_x.dart';
import '../../../core/providers.dart';
import '../../progress/application/progress_service.dart';
import '../../timer/application/timer_controller.dart';
import '../../timer/data/notification_service.dart';
import '../../timer/domain/pomodoro.dart';
import '../../timer/presentation/focus_mode_screen.dart';
import '../domain/ranking.dart';
import 'coffee_hand.dart';
import 'leaderboard_screen.dart';
import '../application/social_controller.dart';
import '../domain/social.dart';
import 'social_widgets.dart';

/// Shows what friends send: a snack bar while the app is open, a system
/// notification while it is in the background. With accounts (Phase 3) the
/// background case becomes a push notification from the server instead.
///
/// Never during focus: what arrives then waits, and one line says how much
/// came once the session is over. It also hands out last week's prizes on
/// a new week and says (at most once a day, not at night) when a friend
/// passes you on the weekly board.
class SocialEventsHost extends ConsumerStatefulWidget {
  const SocialEventsHost({super.key, required this.child});
  final Widget child;

  @override
  ConsumerState<SocialEventsHost> createState() => _SocialEventsHostState();
}

class _SocialEventsHostState extends ConsumerState<SocialEventsHost> with WidgetsBindingObserver {
  /// Only what arrives after this is news. Events are matched by time, not
  /// by position: the list is rebuilt (and renumbered) on every change.
  DateTime? _since;

  /// What was already shown, so each signal plays once.
  final _shown = <String>{};
  var _resumed = true;
  var _held = 0;
  var _checking = false;
  Timer? _rankTimer;

  static const _recapKey = 'rank.recapWeek';
  static const _placeKey = 'rank.place';
  static const _placeWeekKey = 'rank.placeWeek';
  static const _nudgeKey = 'rank.nudgeAt';

  /// No in-app notices while focusing, nor while the focus screen is up.
  bool get _focusing =>
      ref.read(timerControllerProvider).active?.phase == Phase.focus || FocusModeScreen.open > 0;

  @override
  void initState() {
    super.initState();
    _since = ref.read(clockProvider)();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(socialProvider.notifier).start();
      _checkRanks();
    });
    _rankTimer = Timer.periodic(const Duration(minutes: 15), (_) => _checkRanks());
  }

  @override
  void dispose() {
    _rankTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _resumed = state == AppLifecycleState.resumed;
    if (_resumed) _checkRanks();
  }

  /// After focus: one quiet line for everything that waited.
  void _focusEnded() {
    if (_held > 0 && mounted) {
      final l = context.l10n;
      ScaffoldMessenger.maybeOf(context)
        ?..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(
          content: Text(l.heldNotices(_held)),
          action: SnackBarAction(label: l.seeAll, onPressed: () => showActivity(context)),
          behavior: SnackBarBehavior.floating,
        ));
    }
    _held = 0;
    _checkRanks();
  }

  Future<void> _checkRanks() async {
    if (_checking || !mounted || _focusing) return;
    _checking = true;
    try {
      await _weeklyRecap();
      await _overtakes();
    } catch (_) {
      // The board can wait for the next check.
    } finally {
      _checking = false;
    }
  }

  /// On the first open of a new week: last week's place, and its prize.
  Future<void> _weeklyRecap() async {
    final prefs = ref.read(sharedPreferencesProvider);
    final now = ref.read(clockProvider)();
    final (lastStart, thisStart) = RankRules.lastWeek(now);
    final week = '${thisStart.year}-${thisStart.month}-${thisStart.day}';
    final seen = prefs.getString(_recapKey);
    if (seen == week || !_resumed) return;
    await prefs.setString(_recapKey, week);
    // Nothing to look back on the very first time.
    if (seen == null) return;
    final friends = ref.read(socialProvider).friends;
    final sessions = await ref.read(mySessionsProvider.future);
    var mine = 0;
    for (final s in sessions) {
      if (!s.endedAt.isBefore(lastStart) && s.endedAt.isBefore(thisStart)) mine += s.minutes;
    }
    if (mine == 0 || friends.isEmpty || !mounted) return;
    final lv = PlayerLevel.of(0);
    final board = rankBoard([
      RankEntry(id: 'me', isMe: true, minutes: mine, level: lv),
      // Last week's minutes are only known for the samples.
      for (final f in friends)
        if (f.total == null)
          RankEntry(id: f.id, minutes: RankRules.sampleMinutesBetween(f.id, lastStart, thisStart), level: lv),
    ]);
    final place = board.indexWhere((e) => e.isMe) + 1;
    final prize = RankRules.weeklyPrize(place);
    if (prize > 0) {
      await ref.read(progressServiceProvider).awardPrize(prize, 'week-$lastStart');
    }
    if (!mounted) return;
    HapticFeedback.mediumImpact();
    final l = context.l10n;
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: Text(switch (place) { 1 => '🏆', 2 => '🥈', 3 => '🥉', _ => '📅' }, style: const TextStyle(fontSize: 48)),
        title: Text(place == 1 ? l.weeklyChampion : place <= 3 ? l.weeklyPodium(place) : l.weeklyRecap,
            textAlign: TextAlign.center),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l.weeklyMinutes(mine), textAlign: TextAlign.center),
            if (prize > 0) ...[
              const SizedBox(height: 12),
              Text(l.weeklyPrize(prize),
                  style: Theme.of(ctx).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
            ],
            const SizedBox(height: 12),
            Text(l.weeklyGo, textAlign: TextAlign.center),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              context.push('/leaderboard');
            },
            child: Text(l.leaderboard),
          ),
          FilledButton(onPressed: () => Navigator.pop(ctx), child: Text(l.weeklyNice)),
        ],
      ),
    );
  }

  /// A friend passed you this week: say so, gently and rarely.
  Future<void> _overtakes() async {
    final prefs = ref.read(sharedPreferencesProvider);
    final now = ref.read(clockProvider)();
    await ref.read(mySessionsProvider.future);
    final board = ref.read(leaderboardProvider(RankPeriod.week));
    if (board == null || board.length < 2) return;
    final week = RankRules.start(RankPeriod.week, now)!.toIso8601String();
    final last = prefs.getString(_placeWeekKey) == week ? prefs.getInt(_placeKey) : null;
    final place = board.indexWhere((e) => e.isMe) + 1;
    await prefs.setString(_placeWeekKey, week);
    await prefs.setInt(_placeKey, place);
    final by = NudgeRules.overtakenBy(board, last);
    if (by == null) return;
    final lastNudge = DateTime.tryParse(prefs.getString(_nudgeKey) ?? '');
    if (!NudgeRules.mayNudge(now: now, focusing: _focusing, lastNudge: lastNudge)) return;
    final name = ref.read(socialProvider).friend(by)?.nickname;
    if (name == null || !mounted) return;
    await prefs.setString(_nudgeKey, now.toIso8601String());
    if (!mounted) return;
    final text = context.l10n.overtaken(name);
    if (_resumed) {
      ScaffoldMessenger.maybeOf(context)
        ?..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(
          content: Text(text),
          action: SnackBarAction(label: context.l10n.leaderboard, onPressed: () => context.push('/leaderboard')),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 6),
        ));
    } else {
      _notify(900000, text);
    }
  }

  void _onChange(SocialState? before, SocialState now) {
    // Times come from the server, the phone's clock may be a little off:
    // anything from the last two minutes not shown yet is news, matched by
    // what it is rather than by comparing clocks.
    final since = (_since ??= ref.read(clockProvider)()).subtract(const Duration(minutes: 2));
    final fresh = now.events
        .where((e) => e.incoming && e.at.isAfter(since) && _shown.add('${e.kind.name}|${e.friendId}|${e.at.millisecondsSinceEpoch}'))
        .toList()
      ..sort((a, b) => a.at.compareTo(b.at));
    for (final e in fresh) {
      final f = now.friend(e.friendId);
      if (f == null || e.kind == EventKind.friendAdded) continue;
      final social = ref.read(socialProvider.notifier);
      // Reading that chat already: the message is on screen.
      if (e.kind == EventKind.message && social.openChat == e.friendId) continue;
      if (_focusing) {
        _held++; // waits until the session is over
        continue;
      }
      final text = eventText(context.l10n, e, f.nickname);
      if (_resumed) {
        if (e.kind == EventKind.coffee) {
          // A friend's hand reaches in with the coffee.
          HapticFeedback.lightImpact();
          showCoffeeHand(context, fromRight: true, caption: text);
          continue;
        }
        _snack(e, f, text);
      } else if (!social.isRemote && !NudgeRules.quietHours(ref.read(clockProvider)())) {
        // Real friends reach a closed or backgrounded app by push from the
        // server; a local one as well would come twice.
        _notify(e.id, text);
      }
    }
  }

  void _snack(SocialEvent e, Friend f, String text) {
    final l = context.l10n;
    HapticFeedback.lightImpact();
    final action = switch (e.kind) {
      EventKind.poke => SnackBarAction(
        label: l.pokeBack,
        onPressed: () => pokeFriend(context, ref, f),
      ),
      EventKind.joinedRoom => SnackBarAction(
        label: l.join,
        onPressed: () => joinFriendRoom(context, ref, f),
      ),
      EventKind.message => SnackBarAction(
        label: l.messageFriend,
        onPressed: () => openChat(context, f),
      ),
      _ => null,
    };
    ScaffoldMessenger.maybeOf(context)
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(text),
          action: action,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 4),
        ),
      );
  }

  Future<void> _notify(int id, String text) async {
    try {
      await ref.read(sessionNotifierProvider).init();
      await FlutterLocalNotificationsPlugin().show(
        id: 1000 + id,
        title: 'Focus: Study Mate',
        body: text,
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            'friends',
            'Friends',
            importance: Importance.high,
            priority: Priority.high,
          ),
          iOS: DarwinNotificationDetails(presentSound: true),
        ),
      );
    } catch (_) {
      // A missed nudge is fine.
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(socialProvider, _onChange);
    ref.listen(timerControllerProvider.select((t) => t.active?.phase == Phase.focus), (was, now) {
      if (was == true && !now) _focusEnded();
    });
    return widget.child;
  }
}
