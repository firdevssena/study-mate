import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n_x.dart';
import '../../timer/data/notification_service.dart';
import '../application/social_controller.dart';
import '../domain/social.dart';
import 'social_widgets.dart';

/// Shows what friends send: a snack bar while the app is open, a system
/// notification while it is in the background. With accounts (Phase 3) the
/// background case becomes a push notification from the server instead.
class SocialEventsHost extends ConsumerStatefulWidget {
  const SocialEventsHost({super.key, required this.child});
  final Widget child;

  @override
  ConsumerState<SocialEventsHost> createState() => _SocialEventsHostState();
}

class _SocialEventsHostState extends ConsumerState<SocialEventsHost> with WidgetsBindingObserver {
  var _seen = 0;
  var _resumed = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(socialProvider.notifier).start();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) =>
      _resumed = state == AppLifecycleState.resumed;

  void _onChange(SocialState? before, SocialState now) {
    final fresh = now.events.where((e) => e.incoming && e.id > _seen).toList().reversed;
    for (final e in fresh) {
      _seen = e.id;
      final f = now.friend(e.friendId);
      if (f == null || e.kind == EventKind.friendAdded) continue;
      final text = eventText(context.l10n, e, f.nickname);
      if (_resumed) {
        _snack(e, f, text);
      } else {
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
        title: 'Study Mate',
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
    return widget.child;
  }
}
