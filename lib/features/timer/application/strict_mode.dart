import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../../core/l10n_x.dart';
import '../../settings/application/settings_controller.dart';
import '../data/notification_service.dart';
import '../domain/pomodoro.dart';
import 'timer_controller.dart';

/// Pure rule: did leaving the app break a strict session?
class StrictRules {
  const StrictRules._();

  /// A lock this close before (or any time after) leaving means the phone
  /// was locked, which is fine.
  static const lockSlack = Duration(milliseconds: 1500);

  static bool broke({
    required DateTime leftAt,
    required DateTime backAt,
    required int graceSeconds,
    DateTime? lockedAt,
  }) {
    if (lockedAt != null && !lockedAt.isBefore(leftAt.subtract(lockSlack))) return false;
    return backAt.difference(leftAt).inMilliseconds > graceSeconds * 1000;
  }
}

const _channel = MethodChannel('study_mate/strict');

Future<T?> _call<T>(String method) async {
  try {
    return await _channel.invokeMethod<T>(method);
  } catch (_) {
    return null; // Not on a phone (tests, desktop): no native help.
  }
}

/// Watches the app going to the background during a strict focus session:
/// warns with a notification right away, and on return ends the session if
/// the user stayed out longer than allowed. Locking the phone is not leaving.
/// On Android the app is pinned while a strict session runs.
class StrictModeGuard extends ConsumerStatefulWidget {
  const StrictModeGuard({super.key, required this.child});
  final Widget child;

  @override
  ConsumerState<StrictModeGuard> createState() => _StrictModeGuardState();
}

class _StrictModeGuardState extends ConsumerState<StrictModeGuard> with WidgetsBindingObserver {
  static const _warningId = 2;
  final _plugin = FlutterLocalNotificationsPlugin();
  DateTime? _leftAt;
  var _pinned = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  bool get _strictFocus {
    final a = ref.read(timerControllerProvider).active;
    return ref.read(settingsProvider).strictMode && a != null && a.phase == Phase.focus && !a.isPaused;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused || state == AppLifecycleState.hidden) {
      if (_leftAt == null && _strictFocus) unawaited(_left());
    } else if (state == AppLifecycleState.resumed) {
      unawaited(_back());
    }
  }

  Future<void> _left() async {
    _leftAt = DateTime.now();
    // Screen went off: the phone was locked, nothing to warn about.
    if (await _call<bool>('isScreenOn') == false) return;
    final grace = ref.read(settingsProvider).strictGraceSeconds;
    if (!mounted) return;
    final l = context.l10n;
    try {
      await ref.read(sessionNotifierProvider).init();
      await _plugin.zonedSchedule(
        id: _warningId,
        // A moment later, so a lock that follows can still cancel it.
        scheduledDate: tz.TZDateTime.from(DateTime.now().add(const Duration(seconds: 2)).toUtc(), tz.UTC),
        title: l.strictNotifTitle,
        body: l.strictNotifBody(grace),
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails('strict', 'Strict mode',
              importance: Importance.max, priority: Priority.max),
          iOS: DarwinNotificationDetails(presentSound: true, interruptionLevel: InterruptionLevel.timeSensitive),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    } catch (_) {
      // Without notifications the rule still applies on return.
    }
  }

  Future<void> _back() async {
    final left = _leftAt;
    _leftAt = null;
    try {
      await _plugin.cancel(id: _warningId);
    } catch (_) {}
    if (left == null || !_strictFocus) return;
    final lockMs = await _call<num>('lastLockAt');
    final lockedAt = lockMs == null || lockMs == 0 ? null : DateTime.fromMillisecondsSinceEpoch(lockMs.toInt());
    if (StrictRules.broke(
      leftAt: left,
      backAt: DateTime.now(),
      graceSeconds: ref.read(settingsProvider).strictGraceSeconds,
      lockedAt: lockedAt,
    )) {
      await ref.read(timerControllerProvider.notifier).abandonLeftApp();
    }
  }

  /// Android: pin the app while a strict focus session runs.
  void _syncPin(bool want) {
    if (want == _pinned || !Platform.isAndroid) return;
    _pinned = want;
    unawaited(_call<Object>(want ? 'pin' : 'unpin'));
  }

  @override
  Widget build(BuildContext context) {
    final strict = ref.watch(settingsProvider.select((s) => s.strictMode));
    final focusing = ref.watch(timerControllerProvider.select((s) => s.active?.phase == Phase.focus));
    WidgetsBinding.instance.addPostFrameCallback((_) => _syncPin(strict && focusing));
    return widget.child;
  }
}
