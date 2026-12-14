import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/ads.dart';
import '../../../core/l10n_x.dart';
import '../../../core/providers.dart';
import '../../avatar/application/character_controller.dart';
import '../../avatar/presentation/character_view.dart';
import '../../progress/application/progress_service.dart';
import '../../progress/presentation/account_badge.dart';
import '../application/social_controller.dart';
import '../domain/ranking.dart';
import '../domain/social.dart';
import 'social_widgets.dart';

/// Your finished focus sessions (when, how long), refreshed after each one.
final mySessionsProvider = FutureProvider<List<({DateTime endedAt, int minutes})>>((ref) async {
  await ref.watch(progressProvider.future);
  final rows = await ref.read(databaseProvider).completedFocusSessions();
  return [for (final r in rows) (endedAt: r.endedAt, minutes: r.creditedMinutes)];
});

/// Your level, from every focus minute so far; null while loading.
final myLevelProvider = Provider<PlayerLevel?>((ref) {
  final s = ref.watch(mySessionsProvider).value;
  if (s == null) return null;
  return PlayerLevel.of(RankRules.minutesIn(s, RankPeriod.all, ref.read(clockProvider)()));
});

/// The board for [period]: you and your friends, most minutes first.
final leaderboardProvider = Provider.family<List<RankEntry>?, RankPeriod>((ref, period) {
  final mine = ref.watch(mySessionsProvider).value;
  if (mine == null) return null;
  final friends = ref.watch(socialProvider.select((s) => s.friends));
  final now = ref.read(clockProvider)();
  return rankBoard([
    RankEntry(
      id: 'me',
      isMe: true,
      minutes: RankRules.minutesIn(mine, period, now),
      level: PlayerLevel.of(RankRules.minutesIn(mine, RankPeriod.all, now)),
    ),
    // Real friends share their own minutes; samples get made-up ones.
    for (final f in friends)
      RankEntry(
        id: f.id,
        minutes: (switch (period) {
              RankPeriod.week => f.week,
              RankPeriod.month => f.month,
              RankPeriod.all => f.total,
            }) ??
            RankRules.sampleMinutes(f.id, period, now),
        level: PlayerLevel.of(f.total ?? RankRules.sampleMinutes(f.id, RankPeriod.all, now)),
      ),
  ]);
});

class LeaderboardScreen extends ConsumerStatefulWidget {
  const LeaderboardScreen({super.key});

  @override
  ConsumerState<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends ConsumerState<LeaderboardScreen> {
  var _period = RankPeriod.week;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = Theme.of(context);
    final board = ref.watch(leaderboardProvider(_period));
    final level = ref.watch(myLevelProvider);
    final social = ref.watch(socialProvider);
    String name(RankEntry e) => e.isMe ? l.rankYou : social.friend(e.id)?.nickname ?? '';

    return Scaffold(
      appBar: AppBar(
        title: Text(l.leaderboard),
        actions: const [AccountBadge(), SizedBox(width: 12)],
      ),
      body: board == null || level == null
          ? Center(child: Text(l.loading))
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24) +
                  EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom),
              children: [
                LevelCard(level: level),
                const SizedBox(height: 16),
                SegmentedButton<RankPeriod>(
                  segments: [
                    ButtonSegment(value: RankPeriod.week, label: Text(l.rankWeek)),
                    ButtonSegment(value: RankPeriod.month, label: Text(l.rankMonth)),
                    ButtonSegment(value: RankPeriod.all, label: Text(l.rankAll)),
                  ],
                  selected: {_period},
                  showSelectedIcon: false,
                  onSelectionChanged: (s) => setState(() => _period = s.first),
                ),
                const SizedBox(height: 12),
                _Nudge(board: board, name: name),
                const SizedBox(height: 8),
                for (final (i, e) in board.indexed)
                  _Row(place: i + 1, entry: e, name: name(e), friend: e.isMe ? null : social.friend(e.id)),
                if (board.length == 1) ...[
                  const SizedBox(height: 16),
                  Text(l.friendsEmpty, textAlign: TextAlign.center, style: t.textTheme.bodyMedium),
                  const SizedBox(height: 8),
                  Center(
                    child: FilledButton.icon(
                      onPressed: () => showAddFriend(context),
                      icon: const Icon(Icons.person_add_alt_1),
                      label: Text(l.addFriend),
                    ),
                  ),
                ],
                const AdBanner(padding: EdgeInsets.only(top: 20)),
              ],
            ),
    );
  }
}

/// Your level with a bar to the next one.
class LevelCard extends StatelessWidget {
  const LevelCard({super.key, required this.level});
  final PlayerLevel level;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [
          t.colorScheme.primaryContainer,
          t.colorScheme.tertiaryContainer,
        ]),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Text(level.badge, style: const TextStyle(fontSize: 40)),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l.playerLevel(level.level),
                    style: t.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: level.progress),
                    duration: const Duration(milliseconds: 900),
                    curve: Curves.easeOutCubic,
                    builder: (_, v, _) => LinearProgressIndicator(value: v, minHeight: 10),
                  ),
                ),
                const SizedBox(height: 6),
                Text(l.levelToNext(level.toNext), style: t.textTheme.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// One line that makes you want to study: who to catch, or that you lead.
class _Nudge extends StatelessWidget {
  const _Nudge({required this.board, required this.name});
  final List<RankEntry> board;
  final String Function(RankEntry) name;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final i = board.indexWhere((e) => e.isMe);
    if (board.length < 2 || i < 0) return const SizedBox.shrink();
    final text = i == 0
        ? l.rankLeading
        : '${l.rankPlace(i + 1)} · ${l.rankBehind(board[i - 1].minutes - board[i].minutes + 1, name(board[i - 1]))}';
    return Text(text, textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleSmall);
  }
}

class _Row extends ConsumerWidget {
  const _Row({required this.place, required this.entry, required this.name, this.friend});
  final int place;
  final RankEntry entry;
  final String name;
  final Friend? friend;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final t = Theme.of(context);
    final medal = switch (place) { 1 => '🥇', 2 => '🥈', 3 => '🥉', _ => null };
    final face = entry.isMe
        ? ClipOval(
            child: ColoredBox(
              color: t.colorScheme.primaryContainer,
              child: CharacterPortrait(ref.watch(characterProvider), size: 44, headshot: true),
            ),
          )
        : FriendFace(friend: friend!);
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.fromLTRB(8, 8, 14, 8),
      decoration: BoxDecoration(
        color: entry.isMe
            ? t.colorScheme.primary.withValues(alpha: 0.16)
            : t.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(18),
        border: entry.isMe ? Border.all(color: t.colorScheme.primary, width: 1.5) : null,
      ),
      child: Row(
        children: [
          SizedBox(
            width: 36,
            child: Center(
              child: medal != null
                  ? Text(medal, style: const TextStyle(fontSize: 24))
                  : Text('$place', style: t.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
            ),
          ),
          face,
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: t.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                Text('${entry.level.badge} ${l.playerLevel(entry.level.level)}', style: t.textTheme.bodySmall),
              ],
            ),
          ),
          Text(l.minutesShort(entry.minutes),
              style: t.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
                fontFeatures: const [FontFeature.tabularFigures()],
              )),
        ],
      ),
    );
  }
}
