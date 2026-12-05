import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n_x.dart';
import '../../progress/application/progress_service.dart';
import '../../settings/application/settings_controller.dart';
import '../application/timer_controller.dart';
import '../data/notification_service.dart';
import '../domain/pomodoro.dart';
import 'package:go_router/go_router.dart';

import '../../catalog/domain/catalog.dart' show SceneType;
import '../../world/presentation/building_sheet.dart';
import '../../world/presentation/themed_panel.dart';
import '../../world/presentation/world_picker_sheet.dart';
import '../../world/presentation/world_scene_view.dart';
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
  var _collapsed = false;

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
      final tour = ref.read(progressProvider).value?.theme.sceneType == SceneType.worldTour;
      Future<void>.delayed(const Duration(milliseconds: 1300), () {
        if (!mounted) return;
        if (tour) {
          // The plane lands: a stamp, then the new city opens.
          context.push('/city/${reward.builtLevelId}?stamp=1');
          Future<void>.delayed(const Duration(milliseconds: 2300), () {
            if (mounted) showSessionResultSheet(context, event, onStartNext: _start);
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
          final panelH = collapsed ? 76.0 : fullH;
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
              Text(
                level != null && phase == Phase.focus
                    ? l.growing(level.name.of(context.lang))
                    : ' ',
                style: Theme.of(context).textTheme.titleMedium,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              _TimerRing(
                remainingSeconds: remaining,
                fraction: fraction,
                size: ring,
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
                        child: _ThemePill(
                          label:
                              '${progress.theme.emoji} ${progress.theme.name.of(context.lang)}',
                          hint: l.tapThemeToChange,
                          onTap: _openPicker,
                        ),
                      ),
                    const SizedBox(width: 8),
                    _PhaseChip(label: l.phaseName(phase)),
                    if (type == SceneType.worldTour) ...[
                      const SizedBox(width: 8),
                      _PassportChip(label: l.passport),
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
                child: ThemedPanel(
                  type: type,
                  // Built inside the panel so text picks up its theme.
                  builder: (context) => Column(
                    children: [
                      _PanelHandle(
                        collapsed: collapsed,
                        label: collapsed ? l.panelExpand : l.panelCollapse,
                        onToggle: () =>
                            setState(() => _collapsed = !_collapsed),
                      ),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
                          child: collapsed
                              ? _CompactBar(
                                  remainingSeconds: remaining,
                                  fraction: fraction,
                                  active: active,
                                  onStart: _start,
                                  onPause: pause,
                                  onResume: resume,
                                )
                              : expanded(context),
                        ),
                      ),
                    ],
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

/// Grab bar on top of the panel: tap or swipe to shrink it to one line,
/// so the whole world is visible.
class _PanelHandle extends StatelessWidget {
  const _PanelHandle({
    required this.collapsed,
    required this.label,
    required this.onToggle,
  });
  final bool collapsed;
  final String label;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onToggle,
      onVerticalDragEnd: (d) {
        final v = d.primaryVelocity ?? 0;
        if ((v > 150 && !collapsed) || (v < -150 && collapsed)) onToggle();
      },
      child: SizedBox(
        height: collapsed ? 18 : 22,
        width: double.infinity,
        child: Center(
          child: Container(
            width: 40,
            height: 5,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.onSurface
                  .withValues(alpha: 0.35),
              borderRadius: BorderRadius.circular(3),
            ),
          ),
        ),
      ),
    ),
  );
}

/// The panel when shrunk: time, a thin progress bar and the main button.
class _CompactBar extends StatelessWidget {
  const _CompactBar({
    required this.remainingSeconds,
    required this.fraction,
    required this.active,
    required this.onStart,
    required this.onPause,
    required this.onResume,
  });

  final int remainingSeconds;
  final double fraction;
  final ActiveSession? active;
  final VoidCallback onStart, onPause, onResume;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final m = remainingSeconds ~/ 60, s = remainingSeconds % 60;
    final a = active;
    final (IconData icon, String label, VoidCallback onTap) = a == null
        ? (Icons.play_arrow_rounded, l.start, onStart)
        : a.isPaused
        ? (Icons.play_arrow_rounded, l.resume, onResume)
        : (Icons.pause_rounded, l.pause, onPause);
    return Row(
      children: [
        Semantics(
          label: l.semanticTimer(m, s),
          child: ExcludeSemantics(
            child: Text(
              '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: LinearProgressIndicator(
            value: fraction,
            minHeight: 6,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 12),
        FilledButton.icon(
          onPressed: onTap,
          icon: Icon(icon),
          label: Text(label),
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

class _PhaseChip extends StatelessWidget {
  const _PhaseChip({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Color.alphaBlend(
          cs.primary.withValues(alpha: 0.14),
          cs.surface.withValues(alpha: 0.92),
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(color: cs.primary, fontWeight: FontWeight.w600),
      ),
    );
  }
}

class _TimerRing extends StatelessWidget {
  const _TimerRing({
    required this.remainingSeconds,
    required this.fraction,
    required this.size,
  });
  final int remainingSeconds;
  final double fraction;
  final double size;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final m = remainingSeconds ~/ 60, s = remainingSeconds % 60;
    return Semantics(
      label: context.l10n.semanticTimer(m, s),
      liveRegion: false,
      child: SizedBox.square(
        dimension: size,
        child: Stack(
          fit: StackFit.expand,
          children: [
            CircularProgressIndicator(
              value: fraction,
              strokeWidth: 12,
              strokeCap: StrokeCap.round,
              backgroundColor: cs.primary.withValues(alpha: 0.15),
            ),
            Center(
              child: ExcludeSemantics(
                child: FittedBox(
                  child: Text(
                    '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}',
                    style: Theme.of(context).textTheme.displayMedium?.copyWith(
                      fontFeatures: const [FontFeature.tabularFigures()],
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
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
      return SizedBox(
        width: double.infinity,
        child: FilledButton.icon(
          onPressed: onStart,
          icon: const Icon(Icons.play_arrow_rounded),
          label: Text(l.start),
        ),
      );
    }
    final isBreak = a.phase != Phase.focus;
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: onCancel,
            child: Text(isBreak ? l.skipBreak : l.giveUp),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: a.isPaused
              ? FilledButton(onPressed: onResume, child: Text(l.resume))
              : FilledButton(
                  onPressed: a.canPause(config) ? onPause : null,
                  child: Text(l.pause),
                ),
        ),
      ],
    );
  }
}
