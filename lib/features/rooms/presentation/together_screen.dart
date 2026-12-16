import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../avatar/application/character_controller.dart';
import '../../avatar/presentation/character_view.dart';
import '../../../core/l10n_x.dart';
import '../../social/presentation/social_widgets.dart';
import '../../../core/widgets/polish.dart';
import '../../social/application/social_controller.dart';
import '../../social/domain/name_filter.dart';
import '../../social/domain/social.dart';
import '../application/together_stats.dart';
import '../data/room_service.dart';
import '../domain/room.dart';

/// The "Together" tab: open a café table, plan a group flight, or join a
/// friend with their invite code.
class TogetherScreen extends ConsumerStatefulWidget {
  const TogetherScreen({super.key});

  @override
  ConsumerState<TogetherScreen> createState() => _TogetherScreenState();
}

class _TogetherScreenState extends ConsumerState<TogetherScreen> {
  final _code = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _openCafe() async {
    final l = context.l10n;
    final name = await roomNickname(context, ref);
    if (name == null || !mounted) return;
    final setup = await showDialog<(String, CafePlan)>(
      context: context,
      builder: (_) => const _RoomNameDialog(),
    );
    if (setup == null || !mounted) return;
    final (title, plan) = setup;
    final room = await ref
        .read(roomServiceProvider)
        .createCafe(
          nickname: name,
          avatar: ref.read(myAvatarProvider),
          title: title.trim().isEmpty ? l.myTable : title.trim(),
          plan: plan,
        );
    if (mounted) context.push('/room/${room.code}');
  }

  Future<void> _join() async {
    final l = context.l10n;
    final name = await roomNickname(context, ref);
    if (name == null || !mounted) return;
    final room = await ref
        .read(roomServiceProvider)
        .join(_code.text, nickname: name, avatar: ref.read(myAvatarProvider));
    if (!mounted) return;
    if (room == null) {
      setState(() => _error = l.codeNotFound);
      return;
    }
    setState(() => _error = null);
    _code.clear();
    context.push('/room/${room.code}');
  }

  Future<void> _openRoom() async {
    final l = context.l10n;
    final choice = await showModalBottomSheet<String>(
      context: context,
      useRootNavigator: true,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l.openRoom, style: Theme.of(ctx).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 14),
              _ModeCard(
                emoji: '☕',
                title: l.cafeCardTitle,
                body: l.cafeCardBody,
                action: l.openTable,
                colors: const [Color(0xFFE9D3B4), Color(0xFFC89B6D)],
                onTap: () => Navigator.pop(ctx, 'cafe'),
              ),
              const SizedBox(height: 12),
              _ModeCard(
                emoji: '✈️',
                title: l.flightCardTitle,
                body: l.flightCardBody,
                action: l.createFlight,
                colors: const [Color(0xFFBFD8E6), Color(0xFF6F9FBF)],
                onTap: () => Navigator.pop(ctx, 'flight'),
              ),
            ],
          ),
        ),
      ),
    );
    if (!mounted) return;
    if (choice == 'cafe') {
      await _openCafe();
    } else if (choice == 'flight') {
      if (await roomNickname(context, ref) == null || !mounted) return;
      context.push('/flight-plan');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = Theme.of(context);
    final social = ref.watch(socialProvider);
    final friends = SocialRules.sorted(social.friends);
    final ready = social.account == Account.signedIn || social.account == Account.samples;
    final stats = ref.watch(togetherProvider);
    final rooms = <String, List<Friend>>{};
    for (final f in friends) {
      if (f.presence == Presence.inRoom && f.roomCode != null) (rooms[f.roomCode!] ??= []).add(f);
    }
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: EdgeInsets.fromLTRB(20, 16, 20, 120 + MediaQuery.paddingOf(context).bottom),
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l.togetherTitle,
                    style: t.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
                const _MeButton(),
                const SizedBox(width: 8),
                const ActivityBell(),
              ],
            ),
            const SizedBox(height: 16),
            if (ready && friends.isNotEmpty) ...[
              _SectionTitle(l.liveNow),
              const SizedBox(height: 8),
              SizedBox(
                // Face, name and streak; the two text lines grow with large text.
                height: 64 + MediaQuery.textScalerOf(context).scale(36),
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: friends.length + 1,
                  separatorBuilder: (_, _) => const SizedBox(width: 14),
                  itemBuilder: (_, i) => i == friends.length
                      ? _InviteBubble(onTap: () => inviteFriend(context, social.myCode))
                      : _FriendBubble(friend: friends[i], streak: stats.streaks[friends[i].id] ?? 0),
                ),
              ),
              const SizedBox(height: 16),
            ] else if (ready)
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: _InviteCard(onTap: () => inviteFriend(context, social.myCode)),
              ),
            _OpenRoomButton(onTap: _openRoom),
            const SizedBox(height: 10),
            Text(
              '🎁 ${l.togetherBonusHint}',
              textAlign: TextAlign.center,
              style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: 22),
            _SectionTitle(l.openRooms),
            const SizedBox(height: 8),
            if (rooms.isEmpty)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: t.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Text(l.noOpenRooms, style: t.textTheme.bodyMedium),
              ),
            for (final e in rooms.entries) _LiveRoomCard(friends: e.value),
            const SizedBox(height: 22),
            _WeeklyGoalCard(stats: stats),
            const SizedBox(height: 22),
            const FriendsSection(),
            const SizedBox(height: 20),
            Text(l.joinWithCode, style: t.textTheme.titleSmall),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _code,
                    textCapitalization: TextCapitalization.characters,
                    maxLength: 7,
                    decoration: InputDecoration(
                      hintText: l.codeHint,
                      counterText: '',
                      errorText: _error,
                      isDense: true,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    onSubmitted: (_) => _join(),
                  ),
                ),
                const SizedBox(width: 10),
                FilledButton.tonal(onPressed: _join, child: Text(l.join)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
  );
}

const _brand = Color(0xFF3A6B50);

/// The one big call to action: open a café table or a flight.
class _OpenRoomButton extends StatelessWidget {
  const _OpenRoomButton({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = Theme.of(context);
    return PressableScale(
      child: Material(
        borderRadius: BorderRadius.circular(24),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Ink(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF4F8A68), _brand],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Row(
              children: [
                const Text('☕✈️', style: TextStyle(fontSize: 30)),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l.openRoom,
                        style: t.textTheme.titleLarge?.copyWith(color: Colors.white, fontWeight: FontWeight.w800),
                      ),
                      Text(
                        l.openRoomBody,
                        style: t.textTheme.bodyMedium?.copyWith(color: Colors.white.withValues(alpha: 0.85)),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.add_circle_rounded, color: Colors.white, size: 34),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A friend in the "Now" strip: face, name and our shared streak.
class _FriendBubble extends ConsumerWidget {
  const _FriendBubble({required this.friend, required this.streak});
  final Friend friend;
  final int streak;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Theme.of(context);
    final f = friend;
    final live = f.presence == Presence.inRoom;
    return GestureDetector(
      onTap: () => live ? joinFriendRoom(context, ref, f) : openChat(context, f),
      child: SizedBox(
        width: 64,
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(2.5),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: live || f.presence == Presence.focusing ? const Color(0xFFE0A33A) : Colors.transparent,
                  width: 2.5,
                ),
              ),
              child: FriendFace(friend: f, size: 52),
            ),
            const SizedBox(height: 4),
            Text(
              f.nickname,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: t.textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
            Text(
              streak > 1 ? '🔥$streak' : (live ? '☕' : ''),
              style: t.textTheme.labelSmall,
            ),
          ],
        ),
      ),
    );
  }
}

class _InviteBubble extends StatelessWidget {
  const _InviteBubble({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 64,
        child: Column(
          children: [
            Container(
              width: 57,
              height: 57,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: t.colorScheme.primary.withValues(alpha: 0.12),
                border: Border.all(color: t.colorScheme.primary.withValues(alpha: 0.4), width: 1.5),
              ),
              child: Icon(Icons.person_add_alt_1_rounded, color: t.colorScheme.primary),
            ),
            const SizedBox(height: 4),
            Text(
              context.l10n.inviteFriend,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: t.textTheme.labelMedium,
            ),
          ],
        ),
      ),
    );
  }
}

/// Shown when there is no one to study with yet.
class _InviteCard extends StatelessWidget {
  const _InviteCard({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF6EBDD),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          const Text('👯', style: TextStyle(fontSize: 38)),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l.inviteEmptyTitle,
                  style: t.textTheme.titleMedium?.copyWith(color: const Color(0xFF2E2A24), fontWeight: FontWeight.w700),
                ),
                Text(l.inviteEmptyBody, style: t.textTheme.bodySmall?.copyWith(color: const Color(0xFF2E2A24))),
              ],
            ),
          ),
          FilledButton.icon(
            onPressed: onTap,
            style: FilledButton.styleFrom(backgroundColor: _brand),
            icon: const Icon(Icons.ios_share_rounded, size: 18),
            label: Text(l.shareRoom),
          ),
        ],
      ),
    );
  }
}

/// A room friends are studying in right now, one tap to join.
class _LiveRoomCard extends ConsumerWidget {
  const _LiveRoomCard({required this.friends});
  final List<Friend> friends;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final t = Theme.of(context);
    final first = friends.first;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0xFFFFF4E2), Color(0xFFF3E1C6)]),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE0A33A).withValues(alpha: 0.45)),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 30.0 + 22 * (friends.length.clamp(1, 3) - 1),
            height: 34,
            child: Stack(
              children: [
                for (var i = 0; i < friends.length && i < 3; i++)
                  Positioned(left: 22.0 * i, child: FriendFace(friend: friends[i], size: 34)),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  first.roomTitle ?? first.nickname,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: t.textTheme.titleSmall?.copyWith(color: const Color(0xFF2E2A24), fontWeight: FontWeight.w700),
                ),
                Text(
                  '${friends.map((f) => f.nickname).join(', ')} · ${l.roomPeople(friends.length)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: t.textTheme.bodySmall?.copyWith(color: const Color(0xFF5A5045)),
                ),
              ],
            ),
          ),
          FilledButton(
            onPressed: () => joinFriendRoom(context, ref, first),
            style: FilledButton.styleFrom(backgroundColor: _brand, visualDensity: VisualDensity.compact),
            child: Text(l.sitNext),
          ),
        ],
      ),
    );
  }
}

/// Everyone's minutes this week against a shared goal.
class _WeeklyGoalCard extends StatelessWidget {
  const _WeeklyGoalCard({required this.stats});
  final TogetherStats stats;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = Theme.of(context);
    String h(int m) => (m / 60).toStringAsFixed(m % 60 == 0 ? 0 : 1);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: t.colorScheme.primary.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('🎯', style: TextStyle(fontSize: 22)),
              const SizedBox(width: 8),
              Expanded(
                child: Text(l.weeklyGoalTitle, style: t.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
              ),
              if (stats.goalDone) const Text('🏅', style: TextStyle(fontSize: 22)),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: stats.goalProgress,
              minHeight: 12,
              backgroundColor: t.colorScheme.surface.withValues(alpha: 0.7),
              color: stats.goalDone ? const Color(0xFFE0A33A) : t.colorScheme.primary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            stats.goalDone
                ? l.weeklyGoalDone(TogetherStats.goalCoins)
                : l.weeklyGoalBody(h(stats.weekMinutes), h(TogetherStats.goalMinutes)),
            style: t.textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}

class _ModeCard extends StatelessWidget {
  const _ModeCard({
    required this.emoji,
    required this.title,
    required this.body,
    required this.action,
    required this.colors,
    required this.onTap,
  });
  final String emoji, title, body, action;
  final List<Color> colors;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Material(
      borderRadius: BorderRadius.circular(24),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Ink(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: colors,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              Text(emoji, style: const TextStyle(fontSize: 46)),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: t.textTheme.titleLarge?.copyWith(
                        color: const Color(0xFF2E2A24),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      body,
                      style: t.textTheme.bodyMedium?.copyWith(
                        color: const Color(0xFF2E2A24),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      '$action  →',
                      style: t.textTheme.labelLarge?.copyWith(
                        color: const Color(0xFF2E2A24),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Name the café room: type anything or tap a suggestion.
/// One row of the table's plan: label, minus, value, plus.
class _PlanStepper extends StatelessWidget {
  const _PlanStepper({
    required this.label,
    required this.value,
    required this.onMinus,
    required this.onPlus,
  });
  final String label, value;
  final VoidCallback? onMinus, onPlus;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Row(
      children: [
        Expanded(child: Text(label, style: t.bodyLarge)),
        IconButton(
          tooltip: '$label −',
          onPressed: onMinus,
          icon: const Icon(Icons.remove_circle_outline_rounded),
        ),
        ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 52),
          child: Text(
            value,
            textAlign: TextAlign.center,
            style: t.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
        ),
        IconButton(
          tooltip: '$label +',
          onPressed: onPlus,
          icon: const Icon(Icons.add_circle_outline_rounded),
        ),
      ],
    );
  }
}

class _RoomNameDialog extends StatefulWidget {
  const _RoomNameDialog();

  @override
  State<_RoomNameDialog> createState() => _RoomNameDialogState();
}

class _RoomNameDialogState extends State<_RoomNameDialog> {
  final _name = TextEditingController();
  var _plan = const CafePlan();

  void _create() => Navigator.pop(context, (_name.text, _plan));

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final presets = [
      ('📚', l.roomPresetReading),
      ('📝', l.roomPresetExam),
      ('💻', l.roomPresetCode),
      ('🗣️', l.roomPresetLanguage),
      ('🤫', l.roomPresetQuiet),
    ];
    return AlertDialog(
      title: Text(l.roomNameTitle),
      scrollable: true,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _name,
            maxLength: 32,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              hintText: l.roomNameHint,
              border: const OutlineInputBorder(),
              errorText: NameFilter.allowed(_name.text) ? null : l.nameNotAllowed,
            ),
            onChanged: (_) => setState(() {}),
            onSubmitted: (v) {
              if (NameFilter.allowed(v)) _create();
            },
          ),
          const SizedBox(height: 4),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final (e, name) in presets)
                ChoiceChip(
                  label: Text('$e $name'),
                  selected: _name.text == name,
                  onSelected: (_) => setState(() {
                    _name.text = name;
                    _name.selection = TextSelection.collapsed(
                      offset: name.length,
                    );
                  }),
                ),
            ],
          ),
          const SizedBox(height: 12),
          _PlanStepper(
            label: l.roomFocus,
            value: l.minutesShort(_plan.focus),
            onMinus: _plan.focus > CafePlan.minFocus
                ? () => setState(() => _plan = _plan.copyWith(focus: _plan.focus - CafePlan.step))
                : null,
            onPlus: _plan.focus < CafePlan.maxFocus
                ? () => setState(() => _plan = _plan.copyWith(focus: _plan.focus + CafePlan.step))
                : null,
          ),
          _PlanStepper(
            label: l.roomBreak,
            value: l.minutesShort(_plan.rest),
            onMinus: _plan.rounds > 1 && _plan.rest > CafePlan.minRest
                ? () => setState(() => _plan = _plan.copyWith(rest: _plan.rest - CafePlan.step))
                : null,
            onPlus: _plan.rounds > 1 && _plan.rest < CafePlan.maxRest
                ? () => setState(() => _plan = _plan.copyWith(rest: _plan.rest + CafePlan.step))
                : null,
          ),
          _PlanStepper(
            label: l.roomRounds,
            value: '${_plan.rounds}',
            onMinus: _plan.rounds > CafePlan.minRounds
                ? () => setState(() => _plan = _plan.copyWith(rounds: _plan.rounds - 1))
                : null,
            onPlus: _plan.rounds < CafePlan.maxRounds
                ? () => setState(() => _plan = _plan.copyWith(rounds: _plan.rounds + 1))
                : null,
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
        ),
        FilledButton(
          onPressed: NameFilter.allowed(_name.text)
              ? _create
              : null,
          child: Text(l.roomCreate),
        ),
      ],
    );
  }
}

/// My character's face; opens the dress-up screen.
class _MeButton extends ConsumerWidget {
  const _MeButton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = ref.watch(characterProvider);
    return Tooltip(
      message: context.l10n.myCharacter,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: () => context.push('/character'),
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            border: Border.all(
              color: Theme.of(context).colorScheme.primary,
              width: 2,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: CharacterPortrait(c, size: 44, headshot: true),
        ),
      ),
    );
  }
}
