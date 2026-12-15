import 'dart:async';
import 'dart:convert';
import 'dart:io' show File, Platform;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n_x.dart';
import '../../../core/providers.dart';
import '../../progress/application/progress_service.dart';
import '../../social/application/social_controller.dart';
import '../../social/domain/social.dart';
import '../../social/presentation/social_widgets.dart' show friendStatus;
import '../../stats/presentation/stats_screen.dart' show statsProvider;
import '../data/notification_service.dart';
import '../domain/pomodoro.dart';
import 'timer_controller.dart';
import 'widget_avatars.dart';

/// The timer outside the app: the lock screen (a Live Activity on iPhone, an
/// ongoing countdown notification on Android) and the home screen widgets.
/// Native code draws them from what [FocusSurfacesHost] sends here.
class FocusSurfaces {
  static const _channel = MethodChannel('study_mate/surfaces');

  static bool get _supported =>
      !Platform.environment.containsKey('FLUTTER_TEST') && (Platform.isIOS || Platform.isAndroid);

  /// A folder the home screen widgets can read (the App Group on iPhone).
  static Future<String?> sharedDir() async {
    if (!_supported) return null;
    try {
      return await _channel.invokeMethod<String>('sharedDir');
    } catch (_) {
      return null;
    }
  }

  /// [data] is stored for the widgets and, while a session runs, shown on
  /// the lock screen.
  static Future<void> update(Map<String, Object?> data) async {
    if (!_supported) return;
    try {
      await _channel.invokeMethod('update', jsonEncode(data));
    } catch (_) {
      // An older phone without widgets or Live Activities: nothing to show.
    }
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
  String? _dir;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      // Android needs the notification channel set up before posting.
      await ref.read(sessionNotifierProvider).init().catchError((_) {});
      final dir = await FocusSurfaces.sharedDir();
      if (mounted) setState(() => _dir = dir);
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
    final level = ref.read(progressProvider).value?.selectedLevel;
    final data = <String, Object?>{
      'active': a != null,
      'focus': a?.phase == Phase.focus,
      'paused': a?.isPaused ?? false,
      'endsAt': a == null || a.isPaused ? null : now.add(Duration(seconds: remaining)).millisecondsSinceEpoch,
      'startedAt': a?.startedAt.millisecondsSinceEpoch,
      'remaining': remaining,
      'total': a?.plannedSeconds,
      'title': title,
      'subtitle': level != null && a?.phase == Phase.focus
          ? l.growing(level.name.of(context.lang))
          : 'Focus: Study Mate',
      'pausedText': l.widgetPaused,
      'idleText': l.widgetIdle,
      'todayLabel': l.statsToday,
      'todayMinutes': stats?.todayMinutes ?? 0,
      'streakText': l.widgetStreak(stats?.currentStreak ?? 0),
      // The friends widget: who is studying right now first.
      'friendsTitle': l.friendsTitle,
      'friendsEmpty': l.inviteEmptyBody,
      'friends': [
        for (final f in _friendsByPresence(ref.read(socialProvider).friends).take(4))
          {
            'name': f.nickname,
            'status': friendStatus(l, f),
            'state': f.presence.name,
            if (_dir case final d? when File(WidgetAvatarStage.fileFor(d, f.avatar)).existsSync())
              'avatar': WidgetAvatarStage.fileFor(d, f.avatar),
          },
      ],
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
    ref.listen(progressProvider, (_, _) => _push());
    ref.listen(socialProvider.select((s) => s.friends), (_, _) => _push());
    final friends = ref.watch(socialProvider.select((s) => s.friends));
    return Stack(
      children: [
        // Painted under the app, only to save friends' faces for the widget.
        Positioned(
          left: 0,
          top: 0,
          child: WidgetAvatarStage(
            dir: _dir,
            avatars: [for (final f in _friendsByPresence(friends).take(4)) f.avatar],
            onSaved: () {
              _last = null;
              _push();
            },
          ),
        ),
        Positioned.fill(child: widget.child),
      ],
    );
  }
}

/// Studying (in a room or focusing) first, then online, then offline.
List<Friend> _friendsByPresence(List<Friend> friends) {
  int rank(Friend f) => switch (f.presence) {
    Presence.inRoom || Presence.focusing => 0,
    Presence.online => 1,
    Presence.offline => 2,
  };
  return [...friends]..sort((a, b) => rank(a).compareTo(rank(b)));
}

extension<T> on T {
  R let<R>(R Function(T) f) => f(this);
}
