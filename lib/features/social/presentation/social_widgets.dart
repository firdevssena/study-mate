import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:material_ui/material_ui.dart';

import '../../avatar/application/character_controller.dart';
import '../../../core/app_theme.dart';
import '../../../core/l10n_x.dart';
import '../../../core/widgets/polish.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../rooms/data/room_service.dart' show roomServiceProvider;
import '../../rooms/presentation/room_screen.dart' show Avatar;
import '../application/social_controller.dart';
import '../domain/name_filter.dart';
import '../domain/social.dart';
import 'coffee_hand.dart';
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

/// "Online", "Focusing · 25 min today", "Studying · Room"...
String friendStatus(AppLocalizations l, Friend f) => switch (f.presence) {
  Presence.inRoom => l.friendInRoom(f.roomTitle ?? ''),
  Presence.focusing => l.friendFocusing(f.today ?? 0),
  Presence.online => (f.today ?? 0) > 0 ? l.friendOnlineToday(f.today!) : l.friendOnline,
  Presence.offline => l.friendOffline,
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
  // My hand holds the coffee out toward my friend.
  showCoffeeHand(context, fromRight: false, caption: context.l10n.coffeeSent(f.nickname));
}

/// The name to sit at a shared table with, or null when the player backed
/// out. Shared rooms live on the server, so a signed-out player first signs
/// in, or joins as a guest with just a name.
Future<String?> roomNickname(BuildContext context, WidgetRef ref, {bool guestOk = true}) async {
  final l = context.l10n;
  final social = ref.read(socialProvider);
  final c = ref.read(socialProvider.notifier);
  if (ref.read(socialBackendProvider) == null || social.account == Account.samples) return l.you;
  if (social.account == Account.signedIn) return social.nickname ?? l.you;
  if (social.account == Account.needsName) {
    _toast(context, l.roomNeedsNickname);
    return null;
  }
  if (guestOk && c.isGuest && c.guestName != null) return c.guestName;
  final name = await showModalBottomSheet<String>(
    context: context,
    useRootNavigator: true,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (_) => _RoomEntrySheet(guestOk: guestOk),
  );
  if (name == null || !context.mounted) return null;
  // Now signed in: rooms move from the local sample to the server.
  ref.invalidate(roomServiceProvider);
  if (name.isNotEmpty) return name;
  // Signed in for real: a new account still needs its nickname first.
  final now = ref.read(socialProvider);
  if (now.account == Account.signedIn) return now.nickname ?? l.you;
  _toast(context, l.roomNeedsNickname);
  return null;
}

/// Apple (on iPhone) and Google buttons, for the Together card and the room sheet.
class SignInButtons extends ConsumerStatefulWidget {
  const SignInButtons({super.key, this.onDone});

  /// Called after a successful sign-in.
  final VoidCallback? onDone;

  @override
  ConsumerState<SignInButtons> createState() => _SignInButtonsState();
}

class _SignInButtonsState extends ConsumerState<SignInButtons> {
  var _busy = false;

  Future<void> _go({required bool google}) async {
    setState(() => _busy = true);
    final ok = await ref.read(socialProvider.notifier).signIn(google: google);
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) {
      widget.onDone?.call();
    } else {
      _toast(context, context.l10n.signInFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final apple = Theme.of(context).platform == TargetPlatform.iOS;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (apple) ...[
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: Colors.black,
              foregroundColor: Colors.white,
              minimumSize: const Size.fromHeight(48),
            ),
            onPressed: _busy ? null : () => _go(google: false),
            icon: const Icon(Icons.apple, size: 22),
            label: Text(l.signInWithApple),
          ),
          const SizedBox(height: 10),
        ],
        OutlinedButton.icon(
          style: OutlinedButton.styleFrom(
            backgroundColor: Colors.white,
            foregroundColor: const Color(0xFF1F1F1F),
            minimumSize: const Size.fromHeight(48),
            side: const BorderSide(color: Color(0xFFDADCE0)),
          ),
          onPressed: _busy ? null : () => _go(google: true),
          icon: const Text('G', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Color(0xFF4285F4))),
          label: Text(l.signInWithGoogle),
        ),
        const SizedBox(height: 8),
        InkWell(
          onTap: () => launchUrl(
            Uri.parse('https://studymate-focus-app.web.app/terms'),
            mode: LaunchMode.externalApplication,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Text(
              l.signInAgree,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    decoration: TextDecoration.underline,
                  ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Sign in, or (for rooms) sit down as a guest with just a name. Pops the
/// guest name, or '' after a real sign-in.
class _RoomEntrySheet extends ConsumerStatefulWidget {
  const _RoomEntrySheet({required this.guestOk});
  final bool guestOk;

  @override
  ConsumerState<_RoomEntrySheet> createState() => _RoomEntrySheetState();
}

class _RoomEntrySheetState extends ConsumerState<_RoomEntrySheet> {
  late final _name = TextEditingController(text: ref.read(socialProvider.notifier).guestName ?? '');
  var _busy = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _guest() async {
    final n = _name.text.trim();
    if (n.isEmpty) return;
    if (!NameFilter.allowed(n)) return _toast(context, context.l10n.nameNotAllowed);
    setState(() => _busy = true);
    final ok = await ref.read(socialProvider.notifier).continueAsGuest(n);
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) {
      Navigator.pop(context, n);
    } else {
      _toast(context, context.l10n.signInFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = Theme.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l.roomSignInTitle, style: t.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            Text(widget.guestOk ? l.roomSignInBody : l.socialSignInBody, style: t.textTheme.bodyMedium),
            const SizedBox(height: 16),
            SignInButtons(onDone: () => Navigator.pop(context, '')),
            if (widget.guestOk) ...[
              const SizedBox(height: 16),
              Row(
                children: [
                  const Expanded(child: Divider()),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Text(l.orGuest, style: t.textTheme.bodySmall),
                  ),
                  const Expanded(child: Divider()),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _name,
                maxLength: 20,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(labelText: l.guestNameHint, border: const OutlineInputBorder()),
                onSubmitted: (_) => _guest(),
              ),
              FilledButton.tonal(
                style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(46)),
                onPressed: _busy ? null : _guest,
                child: Text(l.continueAsGuest),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

Future<void> joinFriendRoom(BuildContext context, WidgetRef ref, Friend f) async {
  final name = await roomNickname(context, ref);
  if (name == null || !context.mounted) return;
  final room = await ref
      .read(socialProvider.notifier)
      .joinFriend(f, nickname: name, avatar: ref.read(myAvatarProvider));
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
  useRootNavigator: true,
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
      Presence.inRoom || Presence.focusing => const Color(0xFFE0A33A),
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
    final account = ref.watch(socialProvider.select((s) => s.account));
    if (account == Account.signedOut) return const SignInCard();
    if (account == Account.needsName) return const NicknameCard();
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
            if (account == Account.signedIn) const AccountMenu(),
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
    final status = friendStatus(l, f);
    // Real friends' worlds are not shared yet; only the samples can be visited.
    final real = f.total != null || ref.read(socialProvider.notifier).isRemote;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.fromLTRB(10, 10, 4, 10),
      decoration: BoxDecoration(
        color: f.presence == Presence.inRoom || f.presence == Presence.focusing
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
          if (!real)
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
    final social = ref.read(socialProvider.notifier);
    final choice = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(friend.nickname),
        content: social.isRemote ? Text(l.blockFriendBody) : null,
        actionsOverflowDirection: VerticalDirection.up,
        actionsOverflowButtonSpacing: 4,
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, 'remove'), child: Text(l.removeFriend)),
          if (social.isRemote) ...[
            TextButton(onPressed: () => Navigator.pop(ctx, 'report'), child: Text(l.reportFriend)),
            TextButton(onPressed: () => Navigator.pop(ctx, 'block'), child: Text(l.blockFriend)),
          ],
          FilledButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(MaterialLocalizations.of(ctx).cancelButtonLabel),
          ),
        ],
      ),
    );
    switch (choice) {
      case 'remove':
        social.removeFriend(friend.id);
      case 'block':
        await social.block(friend.id);
      case 'report':
        await social.report(friend.id, 'user_report');
        await social.block(friend.id);
        if (context.mounted) _toast(context, l.reportSent);
    }
  }
}

Future<void> showAddFriend(BuildContext context) => showModalBottomSheet<void>(
  context: context,
  useRootNavigator: true,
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

  var _busy = false;

  Future<void> _add() async {
    final l = context.l10n;
    if (_busy) return;
    setState(() => _busy = true);
    final f = await ref.read(socialProvider.notifier).addFriendByCode(_code.text);
    if (!mounted) return;
    setState(() => _busy = false);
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
              FilledButton(onPressed: _busy ? null : _add, child: Text(l.addFriend)),
            ],
          ),
        ],
      ),
    );
  }
}

/// Shown on the Together tab before signing in: friends need an account,
/// the rest of the app does not.
class SignInCard extends ConsumerStatefulWidget {
  const SignInCard({super.key});

  @override
  ConsumerState<SignInCard> createState() => _SignInCardState();
}

class _SignInCardState extends ConsumerState<SignInCard> {
  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: _sage.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('👋', style: TextStyle(fontSize: 32), textAlign: TextAlign.center),
          const SizedBox(height: 8),
          Text(
            l.socialSignInTitle,
            textAlign: TextAlign.center,
            style: t.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          Text(l.socialSignInBody, textAlign: TextAlign.center, style: t.textTheme.bodyMedium),
          const SizedBox(height: 14),
          const SignInButtons(),
        ],
      ),
    );
  }
}

/// After the first sign-in: pick the name friends will see.
class NicknameCard extends ConsumerStatefulWidget {
  const NicknameCard({super.key});

  @override
  ConsumerState<NicknameCard> createState() => _NicknameCardState();
}

class _NicknameCardState extends ConsumerState<NicknameCard> {
  late final _name = TextEditingController(
    text: ref.read(socialProvider.notifier).suggestedName?.split(' ').first ?? '',
  );
  var _busy = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!NameFilter.allowed(_name.text)) return _toast(context, context.l10n.nameNotAllowed);
    setState(() => _busy = true);
    final ok = await ref.read(socialProvider.notifier).saveNickname(_name.text);
    if (!mounted) return;
    setState(() => _busy = false);
    if (!ok) _toast(context, context.l10n.actionFailed);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: _sage.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l.nicknameTitle, style: t.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          TextField(
            controller: _name,
            maxLength: 20,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(
              hintText: l.nicknameHint,
              border: const OutlineInputBorder(),
            ),
            onSubmitted: (_) => _save(),
          ),
          FilledButton(onPressed: _busy ? null : _save, child: Text(l.nicknameSave)),
        ],
      ),
    );
  }
}

/// Nickname, sign out and delete account.
class AccountMenu extends ConsumerWidget {
  const AccountMenu({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final social = ref.read(socialProvider.notifier);
    return PopupMenuButton<String>(
      tooltip: l.accountMenu,
      icon: const Icon(Icons.more_vert),
      onSelected: (v) async {
        switch (v) {
          case 'name':
            await _rename(context, ref);
          case 'out':
            await social.signOut();
          case 'delete':
            final ok = await showDialog<bool>(
              context: context,
              builder: (ctx) => AlertDialog(
                title: Text(l.deleteAccount),
                content: Text(l.deleteAccountBody),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(ctx, false),
                    child: Text(MaterialLocalizations.of(ctx).cancelButtonLabel),
                  ),
                  FilledButton(
                    style: FilledButton.styleFrom(backgroundColor: Colors.red.shade700),
                    onPressed: () => Navigator.pop(ctx, true),
                    child: Text(l.deleteAccount),
                  ),
                ],
              ),
            );
            if (ok != true) return;
            final done = await social.deleteAccount();
            if (context.mounted) _toast(context, done ? l.deleteAccountDone : l.actionFailed);
        }
      },
      itemBuilder: (_) => [
        PopupMenuItem(value: 'name', child: Text(l.nicknameTitle)),
        PopupMenuItem(value: 'out', child: Text(l.signOut)),
        PopupMenuItem(
          value: 'delete',
          child: Text(l.deleteAccount, style: TextStyle(color: Colors.red.shade700)),
        ),
      ],
    );
  }

  Future<void> _rename(BuildContext context, WidgetRef ref) async {
    final l = context.l10n;
    final c = TextEditingController(text: ref.read(socialProvider).nickname ?? '');
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.nicknameTitle),
        content: TextField(
          controller: c,
          autofocus: true,
          maxLength: 20,
          decoration: InputDecoration(hintText: l.nicknameHint),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(MaterialLocalizations.of(ctx).cancelButtonLabel),
          ),
          FilledButton(onPressed: () => Navigator.pop(ctx, c.text), child: Text(l.nicknameSave)),
        ],
      ),
    );
    c.dispose();
    if (name == null) return;
    if (!NameFilter.allowed(name)) {
      if (context.mounted) _toast(context, l.nameNotAllowed);
      return;
    }
    final ok = await ref.read(socialProvider.notifier).saveNickname(name);
    if (!ok && context.mounted) _toast(context, l.actionFailed);
  }
}
