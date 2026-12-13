import 'dart:ui' as ui;
import 'dart:async';

import '../../progress/presentation/account_badge.dart';

import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/app_theme.dart';
import '../../../core/widgets/polish.dart';
import '../../../core/l10n_x.dart';
import '../../progress/application/progress_service.dart';
import '../../settings/application/settings_controller.dart';
import '../application/timer_controller.dart';
import '../data/notification_service.dart';
import '../domain/pomodoro.dart';

import 'package:go_router/go_router.dart';

import '../../catalog/domain/catalog.dart' show SceneType;
import '../../world/domain/layout.dart';
import '../../world/presentation/building_sheet.dart';
import '../../world/presentation/themed_panel.dart';
import '../../world/presentation/world_picker_sheet.dart';
import '../../world/presentation/world_scene_view.dart';
import 'focus_mode_screen.dart';
import 'session_result_sheet.dart';

class FocusScreen extends ConsumerStatefulWidget {
  const FocusScreen({super.key});

  @override
  ConsumerState<FocusScreen> createState() => _FocusScreenState();
}

class _FocusScreenState extends ConsumerState<FocusScreen>
    with WidgetsBindingObserver {
  Timer? _ticker;
  SceneCelebration? _celebration;
  // The panel stays a slim glass bar so the world stays in view.
  final _collapsed = true;

  /// The focus session full-screen mode was last opened for, and whether it
  /// is showing now. Closing it keeps the session going in the world view.
  /// The session already shown full screen once. Static, so leaving the
  /// full screen stays left even when this tab is rebuilt from scratch.
  static String? _modeFor;
  var _modeOpen = false;

  void _openMode(ActiveSession a) {
    _modeFor = a.id;
    setState(() => _modeOpen = true);
    void pause() => ref.read(timerControllerProvider.notifier).pause();
    void resume() => ref.read(timerControllerProvider.notifier).resume();
    openFocusMode(
      context,
      onPause: pause,
      onResume: resume,
      onGiveUp: () {
        final now = ref.read(timerControllerProvider).active;
        if (now != null) _confirmCancel(now);
      },
    ).whenComplete(() {
      if (mounted) setState(() => _modeOpen = false);
    });
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Only repaints the UI; the time itself comes from timestamps.
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      ref.read(timerControllerProvider.notifier).refresh();
      if (mounted) setState(() {});
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(timerControllerProvider.notifier).refresh();
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ref.read(timerControllerProvider.notifier).refresh();
    }
  }

  @override
  void dispose() {
    _ticker?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  Future<void> _start() async {
    final l = context.l10n;
    final c = ref.read(timerControllerProvider.notifier)
      ..notificationText = (phase) => phase == Phase.focus
          ? (title: l.notifFocusTitle, body: l.notifFocusBody)
          : (title: l.notifBreakTitle, body: l.notifBreakBody);
    unawaited(
      ref.read(sessionNotifierProvider).requestPermission().catchError((_) {}),
    );
    await c.start();
  }

  Future<void> _confirmCancel(ActiveSession a) async {
    final l = context.l10n;
    final c = ref.read(timerControllerProvider.notifier);
    if (a.phase != Phase.focus) return c.cancel();
    final penalized = a.cancelIsPenalized(
      DateTime.now(),
      ref.read(settingsProvider).timer,
    );
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.giveUpTitle),
        content: Text(penalized ? l.giveUpBody : l.giveUpGraceBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l.giveUpConfirm),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l.keepGoing),
          ),
        ],
      ),
    );
    if (ok ?? false) await c.cancel();
  }

  /// Shows the finished session: the new building pops into the world,
  /// then the result sheet opens.
  void _onEvent(SessionEvent event) {
    final motion =
        !ref.read(settingsProvider).reduceMotion &&
        !MediaQuery.disableAnimationsOf(context);
    if (event case FocusCompleted(:final reward)
        when reward.builtLevelId != null && motion) {
      setState(
        () => _celebration = SceneCelebration(
          levelId: reward.builtLevelId!,
          coins: reward.coins,
        ),
      );
      final tour =
          ref.read(progressProvider).value?.theme.sceneType ==
          SceneType.worldTour;
      Future<void>.delayed(const Duration(milliseconds: 1300), () {
        if (!mounted) return;
        if (tour) {
          // The plane lands: a stamp, then the new city opens.
          context.push('/city/${reward.builtLevelId}?stamp=1');
          Future<void>.delayed(const Duration(milliseconds: 2300), () {
            if (mounted) {
              showSessionResultSheet(context, event, onStartNext: _start);
            }
          });
          return;
        }
        showSessionResultSheet(context, event, onStartNext: _start);
      });
      return;
    }
    showSessionResultSheet(context, event, onStartNext: _start);
  }

  void _openPicker() {
    if (ref.read(timerControllerProvider).active != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.lockedDuringSession)));
      return;
    }
    showWorldPicker(context);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final timer = ref.watch(timerControllerProvider);
    final config = ref.watch(settingsProvider).timer;
    final progress = ref.watch(progressProvider).value;

    ref.listen(timerControllerProvider.select((s) => s.event), (_, event) {
      if (event == null) return;
      ref.read(timerControllerProvider.notifier).consumeEvent();
      _onEvent(event);
    });

    final now = DateTime.now();
    final active = timer.active;
    final phase = active?.phase ?? timer.nextPhase;
    final remaining =
        active?.remainingSeconds(now) ?? config.minutesFor(phase) * 60;
    final fraction = active?.progress(now) ?? 0.0;
    final level = progress?.selectedLevel;
    final building = active != null && phase == Phase.focus;
    final scene = progress == null
        ? null
        : sceneFromSnapshot(
            progress,
            constructionFraction: building ? fraction : null,
          );

    // A focus session that just began (or was running when the app opened)
    // goes full screen once; the world view stays one tap away.
    final fullscreen = ref.watch(settingsProvider).focusFullscreen;
    if (fullscreen &&
        active != null &&
        active.phase == Phase.focus &&
        _modeFor != active.id &&
        !_modeOpen) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final a = ref.read(timerControllerProvider).active;
        if (mounted && a != null && a.id == active.id && !_modeOpen) {
          _openMode(a);
        }
      });
    }
    final canReturn =
        active != null && active.phase == Phase.focus && !_modeOpen;

    final type = progress?.theme.sceneType ?? SceneType.isoGrid;
    void pause() => ref.read(timerControllerProvider.notifier).pause();
    void resume() => ref.read(timerControllerProvider.notifier).resume();

    return Scaffold(
      body: LayoutBuilder(
        builder: (context, box) {
          // With the tab bar drawn over the body, its height arrives here as
          // bottom padding; the status bar as top padding.
          final pad = MediaQuery.paddingOf(context);
          final w = box.maxWidth, h = box.maxHeight;
          const gap = 12.0;
          final landscape = w > h * 1.15;
          final collapsed = _collapsed;

          // Panel geometry: a floating card over the full-screen world.
          final panelW = landscape
              ? math.min(360.0, w * 0.42)
              // Phones: full width; tablets: a centred card, not a banner.
              : math.min(520.0, w - 2 * gap - pad.left - pad.right);
          final fullH = landscape
              ? h - pad.top - pad.bottom - 2 * gap
              : math.min(h * 0.4, 360.0);
          final panelH = collapsed ? 80.0 : fullH;
          final ring = math.min(panelW * 0.55, fullH - 180).clamp(90.0, 210.0);
          final obscured = landscape
              ? EdgeInsets.only(
                  right: panelW + 2 * gap + pad.right,
                  top: pad.top,
                )
              : EdgeInsets.only(
                  bottom: panelH + gap + pad.bottom,
                  top: pad.top,
                );

          // Takes the panel's own context, so text uses the panel's theme
          // (light text on the dark space glass).
          Widget expanded(BuildContext context) => Column(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _GrowingChip(
                label: level != null && phase == Phase.focus
                    ? l.growing(level.name.of(context.lang))
                    : null,
              ),
              _TimerRing(
                remainingSeconds: remaining,
                fraction: fraction,
                size: ring,
                caption: l.phaseName(phase).toUpperCase(),
                running: active != null && !active.isPaused,
                isBreak: phase != Phase.focus,
              ),
              if (active?.isPaused ?? false)
                Text(
                  l.pausedHint(config.maxPauseSeconds ~/ 60),
                  textAlign: TextAlign.center,
                )
              else if (active != null && active.phase == Phase.focus)
                Text(
                  active.canPause(config)
                      ? l.pausesLeft(
                          config.maxPausesPerSession - active.pauseCount,
                        )
                      : l.noPausesLeft,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              _Controls(
                active: active,
                config: config,
                onStart: _start,
                onPause: pause,
                onResume: resume,
                onCancel: () => _confirmCancel(active!),
              ),
            ],
          );

          return Stack(
            children: [
              // The world fills the whole screen: under the status bar, behind
              // the tab bar and the floating panels.
              Positioned.fill(
                child: scene == null
                    ? const SizedBox.shrink()
                    : WorldSceneView(
                        key: ValueKey(scene.theme.id),
                        scene: scene,
                        evening: phase == Phase.focus ? 0 : 1,
                        obscured: obscured,
                        celebration: _celebration,
                        onPlotTap: (p, plantedAt) => showBuildingSheet(
                          context,
                          plot: p,
                          themeId: scene.theme.id,
                          plantedAt: plantedAt,
                        ),
                      ),
              ),
              Positioned(
                top: pad.top + 8,
                left: 16 + pad.left,
                right: (landscape ? panelW + 2 * gap : 16) + pad.right,
                child: Row(
                  children: [
                    if (progress != null)
                      Flexible(
                        flex: 100,
                        child: _ThemePill(
                          label:
                              '${progress.theme.emoji} ${progress.theme.name.of(context.lang)}',
                          hint: l.tapThemeToChange,
                          onTap: _openPicker,
                        ),
                      ),
                    if (type == SceneType.worldTour && active == null) ...[
                      const SizedBox(width: 8),
                      _PassportChip(label: l.passport),
                    ],
                    if (canReturn) ...[
                      const SizedBox(width: 8),
                      Material(
                        color: Theme.of(context).colorScheme.primary,
                        shape: const StadiumBorder(),
                        elevation: 2,
                        child: IconButton(
                          tooltip: l.backToFocus,
                          color: Theme.of(context).colorScheme.onPrimary,
                          icon: const Icon(Icons.fullscreen_rounded),
                          onPressed: () => _openMode(active),
                        ),
                      ),
                    ],
                    const Spacer(),
                    if (active == null &&
                        progress != null &&
                        (progress.theme.freeBuild ||
                            LayoutRules.canRenovate(progress.theme))) ...[
                      const SizedBox(width: 8),
                      Material(
                        color: Theme.of(
                          context,
                        ).colorScheme.surface.withValues(alpha: 0.92),
                        shape: const StadiumBorder(),
                        elevation: 2,
                        child: IconButton(
                          tooltip: l.editWorld,
                          icon: const Icon(Icons.handyman_rounded),
                          onPressed: () => context.push('/world?edit=1'),
                        ),
                      ),
                    ],
                    // While focusing, coins and profile step aside.
                    if (active == null) ...[
                      const SizedBox(width: 8),
                      const AccountBadge(),
                    ],
                  ],
                ),
              ),
              AnimatedPositioned(
                duration: const Duration(milliseconds: 250),
                curve: Curves.easeOutCubic,
                right: landscape ? gap + pad.right : (w - panelW) / 2,
                bottom: gap + pad.bottom,
                width: panelW,
                height: panelH,
                child: collapsed
                    ? _GlassBar(
                        child: _CompactBar(
                          remainingSeconds: remaining,
                          fraction: fraction,
                          active: active,
                          caption: level != null && phase == Phase.focus
                              ? l.growing(level.name.of(context.lang))
                              : l.phaseName(phase),
                          isBreak: phase != Phase.focus,
                          onStart: _start,
                          onPause: pause,
                          onResume: resume,
                          onCancel: () => _confirmCancel(active!),
                        ),
                      )
                    : ThemedPanel(
                        type: type,
                        builder: (context) => Padding(
                          padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
                          child: expanded(context),
                        ),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Frosted glass, like the tab bar: the world shows through, softened.
class _GlassBar extends StatelessWidget {
  const _GlassBar({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: dark ? 0.35 : 0.12),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: 22, sigmaY: 22),
          child: Container(
            padding: const EdgeInsets.fromLTRB(12, 10, 10, 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(28),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: dark
                    ? [
                        Colors.white.withValues(alpha: 0.16),
                        Colors.black.withValues(alpha: 0.30),
                      ]
                    : [
                        Colors.white.withValues(alpha: 0.62),
                        Colors.white.withValues(alpha: 0.38),
                      ],
              ),
              border: Border.all(
                color: Colors.white.withValues(alpha: dark ? 0.18 : 0.7),
              ),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// The focus bar: a small progress ring, the time and what is growing, and
/// the main button.
class _CompactBar extends StatelessWidget {
  const _CompactBar({
    required this.remainingSeconds,
    required this.fraction,
    required this.active,
    required this.caption,
    required this.isBreak,
    required this.onStart,
    required this.onPause,
    required this.onResume,
    required this.onCancel,
  });

  final int remainingSeconds;
  final double fraction;
  final ActiveSession? active;
  final String caption;
  final bool isBreak;
  final VoidCallback onStart, onPause, onResume, onCancel;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = Theme.of(context);
    final cs = t.colorScheme;
    final m = remainingSeconds ~/ 60, s = remainingSeconds % 60;
    final a = active;
    final (IconData icon, String label, VoidCallback onTap) = a == null
        ? (Icons.play_arrow_rounded, l.start, onStart)
        : a.isPaused
        ? (Icons.play_arrow_rounded, l.resume, onResume)
        : (Icons.pause_rounded, l.pause, onPause);
    final accent = isBreak ? const Color(0xFF3FA796) : cs.primary;
    return Row(
      children: [
        SizedBox(
          width: 50,
          height: 50,
          child: Stack(
            alignment: Alignment.center,
            children: [
              SizedBox.expand(
                child: CircularProgressIndicator(
                  value: a == null ? 0 : fraction,
                  strokeWidth: 4.5,
                  strokeCap: StrokeCap.round,
                  backgroundColor: accent.withValues(alpha: 0.16),
                  color: accent,
                ),
              ),
              Icon(
                isBreak ? Icons.local_cafe_rounded : Icons.spa_rounded,
                size: 20,
                color: accent,
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                label: l.semanticTimer(m, s),
                child: ExcludeSemantics(
                  child: Text(
                    '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}',
                    style: TextStyle(
                      fontSize: 23,
                      fontWeight: FontWeight.w700,
                      height: 1.1,
                      color: const Color(0xFF1F2A24),
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ),
              Text(
                caption,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  height: 1.2,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF1F2A24).withValues(alpha: 0.62),
                ),
              ),
            ],
          ),
          ),
        ),
        if (a != null)
          IconButton(
            tooltip: isBreak ? l.skipBreak : l.giveUp,
            onPressed: onCancel,
            icon: Icon(
              isBreak ? Icons.skip_next_rounded : Icons.close_rounded,
              color: const Color(0xFF1F2A24).withValues(alpha: 0.55),
            ),
          ),
        const SizedBox(width: 4),
        DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            gradient: LinearGradient(
              colors: [Color.lerp(accent, Colors.white, 0.18)!, accent],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(
                color: accent.withValues(alpha: 0.35),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              borderRadius: BorderRadius.circular(22),
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(icon, color: Colors.white, size: 22),
                    const SizedBox(width: 6),
                    Text(
                      label,
                      style: t.textTheme.titleSmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ThemePill extends StatelessWidget {
  const _ThemePill({
    required this.label,
    required this.hint,
    required this.onTap,
  });
  final String label, hint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    hint: hint,
    child: Material(
      color: Theme.of(context).colorScheme.surface.withValues(alpha: 0.92),
      shape: const StadiumBorder(),
      elevation: 2,
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 8, 8, 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
              const Icon(Icons.expand_more),
            ],
          ),
        ),
      ),
    ),
  );
}

class _PassportChip extends StatelessWidget {
  const _PassportChip({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) => Material(
    color: Theme.of(context).colorScheme.surface.withValues(alpha: 0.92),
    shape: const StadiumBorder(),
    elevation: 2,
    child: IconButton(
      tooltip: label,
      icon: const Icon(Icons.menu_book),
      onPressed: () => context.push('/passport'),
    ),
  );
}

/// The timer: a drawn ring with minute ticks, a soft gradient arc and a
/// glowing tip that breathes while time runs; big tabular digits inside.
class _TimerRing extends StatefulWidget {
  const _TimerRing({
    required this.remainingSeconds,
    required this.fraction,
    required this.size,
    required this.caption,
    required this.running,
    required this.isBreak,
  });
  final int remainingSeconds;
  final double fraction;
  final double size;
  final String caption;
  final bool running, isBreak;

  @override
  State<_TimerRing> createState() => _TimerRingState();
}

class _TimerRingState extends State<_TimerRing>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(_TimerRing old) {
    super.didUpdateWidget(old);
    _sync();
  }

  void _sync() {
    if (widget.running && !reduceMotion(context)) {
      if (!_pulse.isAnimating) _pulse.repeat(reverse: true);
    } else {
      _pulse.stop();
      _pulse.value = 0;
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final m = widget.remainingSeconds ~/ 60, s = widget.remainingSeconds % 60;
    final accent = widget.isBreak ? AppColors.terracotta : cs.primary;
    final textTheme = Theme.of(context).textTheme;
    return Semantics(
      label: context.l10n.semanticTimer(m, s),
      liveRegion: false,
      child: SizedBox.square(
        dimension: widget.size,
        child: AnimatedBuilder(
          animation: _pulse,
          builder: (context, child) => CustomPaint(
            painter: _RingPainter(
              fraction: widget.fraction,
              accent: accent,
              track: Color.lerp(
                cs.onSurface.withValues(alpha: 0.07),
                accent.withValues(alpha: 0.16),
                0.5,
              )!,
              tick: cs.onSurface.withValues(alpha: 0.22),
              glow: Curves.easeInOut.transform(_pulse.value),
            ),
            child: child,
          ),
          child: Center(
            child: ExcludeSemantics(
              child: Padding(
                padding: EdgeInsets.all(widget.size * 0.18),
                child: FittedBox(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}',
                        style: textTheme.displayMedium?.copyWith(
                          fontFeatures: const [FontFeature.tabularFigures()],
                          fontWeight: FontWeight.w700,
                          letterSpacing: -1,
                          height: 1,
                        ),
                      ),
                      const SizedBox(height: 4),
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 300),
                        child: Text(
                          widget.caption,
                          key: ValueKey(widget.caption),
                          style: textTheme.labelLarge?.copyWith(
                            color: accent,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.2,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({
    required this.fraction,
    required this.accent,
    required this.track,
    required this.tick,
    required this.glow,
  });
  final double fraction, glow;
  final Color accent, track, tick;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final stroke = size.width * 0.065;
    final r = size.width / 2 - stroke * 0.9;

    // Minute ticks just outside the ring; every fifth is longer.
    for (var i = 0; i < 60; i++) {
      final a = -math.pi / 2 + i * math.pi / 30;
      final long = i % 5 == 0;
      final r0 = r + stroke * 0.75,
          r1 = r0 + (long ? stroke * 0.42 : stroke * 0.22);
      final dir = Offset(math.cos(a), math.sin(a));
      canvas.drawLine(
        c + dir * r0,
        c + dir * r1,
        Paint()
          ..color = tick.withValues(alpha: tick.a * (long ? 1 : 0.6))
          ..strokeWidth = long ? 2 : 1.2
          ..strokeCap = StrokeCap.round,
      );
    }

    // Soft inner disc so the digits sit on something.
    canvas.drawCircle(
      c,
      r - stroke * 0.5,
      Paint()
        ..shader = RadialGradient(
          colors: [
            accent.withValues(alpha: 0.07),
            accent.withValues(alpha: 0.0),
          ],
        ).createShader(Rect.fromCircle(center: c, radius: r)),
    );

    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(c, r, ring..color = track);

    final f = fraction.clamp(0.0, 1.0);
    if (f <= 0) return;
    final rect = Rect.fromCircle(center: c, radius: r);
    final sweep = 2 * math.pi * f;
    ring.shader = SweepGradient(
      startAngle: 0,
      endAngle: math.max(sweep, 0.01),
      colors: [Color.lerp(accent, Colors.white, 0.45)!, accent],
      transform: const GradientRotation(-math.pi / 2),
    ).createShader(rect);
    canvas.drawArc(rect, -math.pi / 2, sweep, false, ring);

    // The tip: a bright dot with a breathing halo.
    final a = -math.pi / 2 + sweep;
    final tip = c + Offset(math.cos(a), math.sin(a)) * r;
    canvas.drawCircle(
      tip,
      stroke * (0.9 + 0.5 * glow),
      Paint()..color = accent.withValues(alpha: 0.18 + 0.12 * glow),
    );
    canvas.drawCircle(tip, stroke * 0.42, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(_RingPainter o) =>
      o.fraction != fraction ||
      o.glow != glow ||
      o.accent != accent ||
      o.track != track;
}

class _Controls extends StatelessWidget {
  const _Controls({
    required this.active,
    required this.config,
    required this.onStart,
    required this.onPause,
    required this.onResume,
    required this.onCancel,
  });

  final ActiveSession? active;
  final TimerConfig config;
  final VoidCallback onStart, onPause, onResume, onCancel;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final a = active;
    if (a == null) {
      return PressableScale(
        child: SizedBox(
          width: double.infinity,
          height: 56,
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(28),
              gradient: LinearGradient(
                colors: [
                  Color.lerp(
                    Theme.of(context).colorScheme.primary,
                    Colors.white,
                    0.18,
                  )!,
                  Theme.of(context).colorScheme.primary,
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.sage.withValues(alpha: 0.35),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: FilledButton.icon(
              onPressed: onStart,
              style: FilledButton.styleFrom(
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
                foregroundColor: Colors.white,
                shape: const StadiumBorder(),
                textStyle: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              icon: const Icon(Icons.play_arrow_rounded, size: 28),
              label: Text(l.start),
            ),
          ),
        ),
      );
    }
    final isBreak = a.phase != Phase.focus;
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(50),
              shape: const StadiumBorder(),
            ),
            onPressed: onCancel,
            child: Text(isBreak ? l.skipBreak : l.giveUp),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: a.isPaused
              ? PressableScale(
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(50),
                      shape: const StadiumBorder(),
                    ),
                    onPressed: onResume,
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: Text(l.resume),
                  ),
                )
              : PressableScale(
                  enabled: a.canPause(config),
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(50),
                      shape: const StadiumBorder(),
                    ),
                    onPressed: a.canPause(config) ? onPause : null,
                    icon: const Icon(Icons.pause_rounded),
                    label: Text(l.pause),
                  ),
                ),
        ),
      ],
    );
  }
}

/// What this session grows, as a quiet pill with a sprout.
class _GrowingChip extends StatelessWidget {
  const _GrowingChip({required this.label});
  final String? label;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = label;
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 250),
      child: text == null
          ? const SizedBox(height: 32)
          : Container(
              key: ValueKey(text),
              height: 32,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: cs.primary.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.spa_rounded, size: 16, color: cs.primary),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      text,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleSmall
                          ?.copyWith(fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
