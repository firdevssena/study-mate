import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';
import 'package:material_ui/material_ui.dart';

import '../../avatar/application/character_controller.dart';
import '../../../core/app_theme.dart';
import '../../../core/l10n_x.dart';
import '../../../core/widgets/polish.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../rooms/presentation/room_screen.dart' show Avatar;
import '../application/social_controller.dart';
import '../domain/social.dart';
import 'visit_screen.dart';

const _ink = Color(0xFF2E2A24);
Color get _sage => AppColors.sage;

/// What an event says, e.g. "Ela poked you 👉".
String eventText(AppLocalizations l, SocialEvent e, String name) => switch (e.kind) {
  EventKind.poke => e.incoming ? l.eventPoke(name) : l.eventMyPoke(name),
  EventKind.coffee => e.incoming ? l.eventCoffee(name) : l.eventMyCoffee(name),
  EventKind.joinedRoom => l.eventJoinedRoom(name, e.roomTitle ?? ''),
  EventKind.friendAdded => l.eventFriendAdded(name),
  EventKind.message => l.eventMessage(name),
};

void openChat(BuildContext context, Friend f) => context.push('/chat/${f.id}');

/// Shares my friend code through the system share sheet.
Future<void> inviteFriend(BuildContext context, String code) =>
    SharePlus.instance.share(ShareParams(text: context.l10n.inviteMessage(code)));

String timeAgo(AppLocalizations l, DateTime at, DateTime now) {
  final d = now.difference(at);
  if (d.inMinutes < 1) return l.justNow;
  if (d.inHours < 1) return l.minutesAgo(d.inMinutes);
  return l.hoursAgo(d.inHours);
}

void _toast(BuildContext context, String text) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(text),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
}

/// Poke with the cooldown, a buzz and a toast.
void pokeFriend(BuildContext context, WidgetRef ref, Friend f) {
  final l = context.l10n;
  final ok = ref.read(socialProvider.notifier).poke(f.id);
  HapticFeedback.mediumImpact();
  _toast(context, ok ? l.pokeSent(f.nickname) : l.pokeWait(f.nickname));
}

void coffeeFriend(BuildContext context, WidgetRef ref, Friend f) {
  ref.read(socialProvider.notifier).sendCoffee(f.id);
  HapticFeedback.lightImpact();
  _toast(context, context.l10n.coffeeSent(f.nickname));
}

Future<void> joinFriendRoom(BuildContext context, WidgetRef ref, Friend f) async {
  final room = await ref
      .read(socialProvider.notifier)
      .joinFriend(f, nickname: context.l10n.you, avatar: ref.read(myAvatarProvider));
  if (room != null && context.mounted) context.push('/room/${room.code}');
}

/// The bell in the Together header, with the unread count.
class ActivityBell extends ConsumerWidget {
  const ActivityBell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unread = ref.watch(socialProvider.select((s) => s.unread));
    return IconButton.filledTonal(
      tooltip: context.l10n.activityTitle,
      onPressed: () => showActivity(context),
      icon: Badge(
        isLabelVisible: unread > 0,
        label: Text('$unread'),
        child: const Icon(Icons.notifications_outlined),
      ),
    );
  }
}

Future<void> showActivity(BuildContext context) => showModalBottomSheet<void>(
  context: context,
  showDragHandle: true,
  isScrollControlled: true,
  builder: (_) => const _ActivitySheet(),
);

class _ActivitySheet extends ConsumerStatefulWidget {
  const _ActivitySheet();

  @override
  ConsumerState<_ActivitySheet> createState() => _ActivitySheetState();
}

class _ActivitySheetState extends ConsumerState<_ActivitySheet> {
  @override
  void dispose() {
    // Seen once the sheet closes, so the new ones stay bold while it is open.
    _markRead();
    super.dispose();
  }

  late final _markRead = ref.read(socialProvider.notifier).markAllRead;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = Theme.of(context);
    final s = ref.watch(socialProvider);
    final now = DateTime.now();
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.6,
      builder: (ctx, scroll) => ListView(
        controller: scroll,
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          Text(
            l.activityTitle,
            style: t.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          if (s.events.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 32),
              child: Text(
                l.activityEmpty,
                textAlign: TextAlign.center,
                style: t.textTheme.bodyMedium,
              ),
            ),
          for (final e in s.events)
            if (s.friend(e.friendId) case final f?) _EventTile(event: e, friend: f, now: now),
        ],
      ),
    );
  }
}

class _EventTile extends ConsumerWidget {
  const _EventTile({required this.event, required this.friend, required this.now});
  final SocialEvent event;
  final Friend friend;
  final DateTime now;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final t = Theme.of(context);
    final fresh = event.incoming && !event.read;
    Widget? action;
    if (event.incoming && event.kind == EventKind.poke) {
      action = TextButton(
        onPressed: () => pokeFriend(context, ref, friend),
        child: Text(l.pokeBack),
      );
    } else if (event.incoming && event.kind == EventKind.coffee) {
      action = IconButton(
        tooltip: l.sendCoffee,
        onPressed: () => coffeeFriend(context, ref, friend),
        icon: const Text('☕', style: TextStyle(fontSize: 20)),
      );
    } else if (event.incoming && event.kind == EventKind.message) {
      action = TextButton(
        onPressed: () {
          Navigator.pop(context);
          openChat(context, friend);
        },
        child: Text(l.messageFriend),
      );
    } else if (event.kind == EventKind.joinedRoom &&
        friend.roomCode == event.roomCode &&
        friend.presence == Presence.inRoom) {
      action = FilledButton.tonal(
        onPressed: () {
          Navigator.pop(context);
          joinFriendRoom(context, ref, friend);
        },
        child: Text(l.join),
      );
    }
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.fromLTRB(10, 8, 6, 8),
      decoration: BoxDecoration(
        color: fresh
            ? _sage.withValues(alpha: 0.16)
            : t.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          FriendFace(friend: friend, size: 40),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  eventText(l, event, friend.nickname),
                  style: t.textTheme.bodyMedium?.copyWith(
                    fontWeight: fresh ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(timeAgo(l, event.at, now), style: t.textTheme.bodySmall),
              ],
            ),
          ),
          ?action,
        ],
      ),
    );
  }
}

/// A round face with a presence dot.
class FriendFace extends StatelessWidget {
  const FriendFace({super.key, required this.friend, this.size = 48});
  final Friend friend;
  final double size;

  @override
  Widget build(BuildContext context) {
    final dot = switch (friend.presence) {
      Presence.inRoom => const Color(0xFFE0A33A),
      Presence.online => _sage,
      Presence.offline => const Color(0xFFBDB6AA),
    };
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: size,
            height: size,
            decoration: const BoxDecoration(color: Color(0xFFF3E9D8), shape: BoxShape.circle),
            clipBehavior: Clip.antiAlias,
            child: Avatar(friend.avatar, size: size),
          ),
          Positioned(
            right: -1,
            bottom: -1,
            child: Container(
              width: size * 0.3,
              height: size * 0.3,
              decoration: BoxDecoration(
                color: dot,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The friends list on the Together tab.
class FriendsSection extends ConsumerWidget {
  const FriendsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final t = Theme.of(context);
    final friends = SocialRules.sorted(ref.watch(socialProvider).friends);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: Text(l.friendsTitle, style: t.textTheme.titleMedium)),
            IconButton(
              tooltip: l.leaderboard,
              onPressed: () => context.push('/leaderboard'),
              icon: const Text('🏆', style: TextStyle(fontSize: 18)),
            ),
            IconButton(
              tooltip: l.inviteFriend,
              onPressed: () => inviteFriend(context, ref.read(socialProvider).myCode),
              icon: const Icon(Icons.ios_share_rounded, size: 20),
            ),
            TextButton.icon(
              onPressed: () => showAddFriend(context),
              icon: const Icon(Icons.person_add_alt_1, size: 18),
              label: Text(l.addFriend),
            ),
          ],
        ),
        const SizedBox(height: 4),
        if (friends.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Text(l.friendsEmpty, style: t.textTheme.bodyMedium),
          ),
        for (final f in friends) _FriendTile(friend: f),
      ],
    );
  }
}

class _FriendTile extends ConsumerWidget {
  const _FriendTile({required this.friend});
  final Friend friend;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final t = Theme.of(context);
    final f = friend;
    final unread = ref.watch(socialProvider.select((s) => s.unreadFrom(f.id)));
    final status = switch (f.presence) {
      Presence.inRoom => l.friendInRoom(f.roomTitle ?? ''),
      Presence.online => l.friendOnline,
      Presence.offline => l.friendOffline,
    };
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.fromLTRB(10, 10, 4, 10),
      decoration: BoxDecoration(
        color: f.presence == Presence.inRoom
            ? t.colorScheme.primary.withValues(alpha: 0.14)
            : t.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          GestureDetector(
            onLongPress: () => _confirmRemove(context, ref),
            child: FriendFace(friend: f),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => openChat(context, f),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    f.nickname,
                    style: t.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  Text(
                    status,
                    style: t.textTheme.bodySmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ),
          if (f.presence == Presence.inRoom)
            Padding(
              padding: const EdgeInsets.only(right: 2),
              child: PressableScale(
                child: GestureDetector(
                  onTap: () => joinFriendRoom(context, ref, f),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: _sage,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      l.join,
                      style: t.textTheme.labelLarge?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          IconButton(
            tooltip: l.visitWorld,
            onPressed: () => visitFriend(context, f.id),
            icon: const Text('🏡', style: TextStyle(fontSize: 20)),
          ),
          IconButton(
            tooltip: l.poke,
            onPressed: () => pokeFriend(context, ref, f),
            icon: const Text('👉', style: TextStyle(fontSize: 20)),
          ),
          IconButton(
            tooltip: l.messageFriend,
            onPressed: () => openChat(context, f),
            icon: Badge(
              isLabelVisible: unread > 0,
              label: Text('$unread'),
              child: const Text('💬', style: TextStyle(fontSize: 20)),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmRemove(BuildContext context, WidgetRef ref) async {
    final l = context.l10n;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(friend.nickname),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l.removeFriend)),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(MaterialLocalizations.of(ctx).cancelButtonLabel),
          ),
        ],
      ),
    );
    if (ok ?? false) ref.read(socialProvider.notifier).removeFriend(friend.id);
  }
}

Future<void> showAddFriend(BuildContext context) => showModalBottomSheet<void>(
  context: context,
  showDragHandle: true,
  isScrollControlled: true,
  builder: (_) => const _AddFriendSheet(),
);

class _AddFriendSheet extends ConsumerStatefulWidget {
  const _AddFriendSheet();

  @override
  ConsumerState<_AddFriendSheet> createState() => _AddFriendSheetState();
}

class _AddFriendSheetState extends ConsumerState<_AddFriendSheet> {
  final _code = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  void _add() {
    final l = context.l10n;
    final f = ref.read(socialProvider.notifier).addFriend(_code.text);
    if (f == null) {
      setState(() => _error = l.friendNotFound);
      return;
    }
    Navigator.pop(context);
    _toast(context, l.friendAdded(f.nickname));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = Theme.of(context);
    final myCode = ref.watch(socialProvider.select((s) => s.myCode));
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l.addFriend, style: t.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: _sage.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l.myFriendCode, style: t.textTheme.labelMedium),
                      Text(
                        myCode,
                        style: t.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          letterSpacing: 3,
                          color: _ink,
                        ),
                      ),
                      Text(l.myFriendCodeBody, style: t.textTheme.bodySmall),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.copy),
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: myCode));
                    _toast(context, l.codeCopied);
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: () => inviteFriend(context, myCode),
            icon: const Icon(Icons.ios_share_rounded),
            label: Text(l.inviteFriend),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _code,
                  autofocus: true,
                  textCapitalization: TextCapitalization.characters,
                  maxLength: 7,
                  decoration: InputDecoration(
                    hintText: l.friendCodeHint,
                    counterText: '',
                    errorText: _error,
                    border: const OutlineInputBorder(),
                  ),
                  onSubmitted: (_) => _add(),
                ),
              ),
              const SizedBox(width: 10),
              FilledButton(onPressed: _add, child: Text(l.addFriend)),
            ],
          ),
        ],
      ),
    );
  }
}
