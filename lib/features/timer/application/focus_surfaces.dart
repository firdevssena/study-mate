import 'dart:async';
import 'dart:convert';
import 'dart:io' show Platform;

import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n_x.dart';
import '../../../core/providers.dart';
import '../../stats/presentation/stats_screen.dart' show statsProvider;
import '../data/notification_service.dart';
import '../domain/pomodoro.dart';
import 'timer_controller.dart';

/// The timer outside the app: the lock screen (a Live Activity on iPhone, an
/// ongoing countdown notification on Android) and the home screen widgets.
/// Native code draws them from what [FocusSurfacesHost] sends here.
class FocusSurfaces {
  static const _channel = MethodChannel('study_mate/surfaces');
  static const _lockId = 77;

  static bool get _supported =>
      !Platform.environment.containsKey('FLUTTER_TEST') && (Platform.isIOS || Platform.isAndroid);

  /// [data] is stored for the widgets and, while a session runs, shown on
  /// the lock screen.
  static Future<void> update(Map<String, Object?> data) async {
    if (!_supported) return;
    try {
      await _channel.invokeMethod('update', jsonEncode(data));
    } catch (_) {
      // An older phone without widgets or Live Activities: nothing to show.
    }
    if (Platform.isAndroid) await _androidLock(data);
  }

  static Future<void> _androidLock(Map<String, Object?> d) async {
    final plugin = FlutterLocalNotificationsPlugin();
    try {
      final ends = d['endsAt'] as int?;
      final paused = d['paused'] == true;
      if (d['active'] != true) {
        await plugin.cancel(id: _lockId);
        return;
      }
      await plugin.show(
        id: _lockId,
        title: d['title'] as String?,
        body: paused ? d['pausedText'] as String? : d['subtitle'] as String?,
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            // Silent ("low") notifications are hidden on the lock screen,
            // so this one is default importance, without sound or buzz.
            'focus_timer',
            'Focus timer',
            importance: Importance.defaultImportance,
            priority: Priority.defaultPriority,
            ongoing: true,
            autoCancel: false,
            onlyAlertOnce: true,
            playSound: false,
            enableVibration: false,
            visibility: NotificationVisibility.public,
            showWhen: !paused && ends != null,
            when: ends,
            usesChronometer: !paused && ends != null,
            chronometerCountDown: true,
            category: AndroidNotificationCategory.progress,
          ),
        ),
      );
    } catch (_) {}
  }
}

/// Keeps [FocusSurfaces] in step with the timer and today's stats.
class FocusSurfacesHost extends ConsumerStatefulWidget {
  const FocusSurfacesHost({super.key, required this.child});
  final Widget child;

  @override
  ConsumerState<FocusSurfacesHost> createState() => _FocusSurfacesHostState();
}

class _FocusSurfacesHostState extends ConsumerState<FocusSurfacesHost> {
  String? _last;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      // Android needs the notification channel set up before posting.
      await ref.read(sessionNotifierProvider).init().catchError((_) {});
      _push();
    });
  }

  void _push() {
    if (!mounted) return;
    final l = context.l10n;
    final now = ref.read(clockProvider)();
    final a = ref.read(timerControllerProvider).active;
    final stats = ref.read(statsProvider).value;
    final title = switch (a?.phase) {
      Phase.shortBreak => l.phaseShortBreak,
      Phase.longBreak => l.phaseLongBreak,
      _ => l.phaseFocus,
    };
    final remaining = a?.remainingSeconds(now) ?? 0;
    final data = <String, Object?>{
      'active': a != null,
      'focus': a?.phase == Phase.focus,
      'paused': a?.isPaused ?? false,
      'endsAt': a == null || a.isPaused ? null : now.add(Duration(seconds: remaining)).millisecondsSinceEpoch,
      'startedAt': a?.startedAt.millisecondsSinceEpoch,
      'remaining': remaining,
      'total': a?.plannedSeconds,
      'title': title,
      'subtitle': 'Study Mate',
      'pausedText': l.widgetPaused,
      'idleText': l.widgetIdle,
      'todayLabel': l.statsToday,
      'todayMinutes': stats?.todayMinutes ?? 0,
      'streakText': l.widgetStreak(stats?.currentStreak ?? 0),
    };
    // endsAt moves by a second or so between calls; compare without it.
    final key = jsonEncode({...data, 'endsAt': (data['endsAt'] as int?)?.let((v) => v ~/ 5000)});
    if (key == _last) return;
    _last = key;
    unawaited(FocusSurfaces.update(data));
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(timerControllerProvider.select((t) => (t.active?.id, t.active?.phase, t.active?.isPaused)),
        (_, _) => _push());
    ref.listen(statsProvider, (_, _) => _push());
    return widget.child;
  }
}

extension<T> on T {
  R let<R>(R Function(T) f) => f(this);
}
