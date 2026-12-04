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
    unawaited(ref.read(sessionNotifierProvider).requestPermission().catchError((_) {}));
    await c.start();
  }

  Future<void> _confirmCancel(ActiveSession a) async {
    final l = context.l10n;
    final c = ref.read(timerControllerProvider.notifier);
    if (a.phase != Phase.focus) return c.cancel();
    final penalized =
        a.cancelIsPenalized(DateTime.now(), ref.read(settingsProvider).timer);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.giveUpTitle),
        content: Text(penalized ? l.giveUpBody : l.giveUpGraceBody),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(l.giveUpConfirm)),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(l.keepGoing)),
        ],
      ),
    );
    if (ok ?? false) await c.cancel();
  }

  /// Shows the finished session: the new building pops into the world,
  /// then the result sheet opens.
  void _onEvent(SessionEvent event) {
    final motion = !ref.read(settingsProvider).reduceMotion &&
        !MediaQuery.disableAnimationsOf(context);
    if (event case FocusCompleted(:final reward)
        when reward.builtLevelId != null && motion) {
      setState(() => _celebration = SceneCelebration(
          levelId: reward.builtLevelId!, coins: reward.coins));
      Future<void>.delayed(const Duration(milliseconds: 1300), () {
        if (mounted) showSessionResultSheet(context, event, onStartNext: _start);
      });
      return;
    }
    showSessionResultSheet(context, event, onStartNext: _start);
  }

  void _openPicker() {
    if (ref.read(timerControllerProvider).active != null) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.lockedDuringSession)));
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
        : sceneFromSnapshot(progress,
            constructionFraction: building ? fraction : null);

    return Scaffold(
      body: LayoutBuilder(builder: (context, box) {
        const overlap = 28.0;
        final h = box.maxHeight;
        final sceneH = math.min(h * 0.6, h - 290);
        final panelTop = sceneH - overlap;
        final ring = [box.maxWidth * 0.5, h - panelTop - 175, 220.0]
            .reduce(math.min)
            .clamp(96.0, 220.0);

        return Stack(
          children: [
            // The world runs behind the panel too (the glass panel in space
            // blurs it); the initial view centres on the part above it.
            Positioned.fill(
              child: scene == null
                  ? const SizedBox.shrink()
                  : WorldSceneView(
                      key: ValueKey(scene.theme.id),
                      scene: scene,
                      evening: phase == Phase.focus ? 0 : 1,
                      bottomInset: h - panelTop,
                      celebration: _celebration,
                      onPlotTap: (p) => showBuildingSheet(context,
                          plot: p, themeId: scene.theme.id),
                    ),
            ),
            Positioned(
              top: MediaQuery.paddingOf(context).top + 8,
              left: 16,
              right: 16,
              child: Row(
                children: [
                  if (progress != null)
                    Flexible(
                      child: _ThemePill(
                        label: '${progress.theme.emoji} '
                            '${progress.theme.name.of(context.lang)}',
                        hint: l.tapThemeToChange,
                        onTap: _openPicker,
                      ),
                    ),
                  const SizedBox(width: 8),
                  _PhaseChip(label: l.phaseName(phase)),
                ],
              ),
            ),
            Positioned(
              top: panelTop,
              left: 0,
              right: 0,
              bottom: 0,
              child: ThemedPanel(
                type: progress?.theme.sceneType ?? SceneType.isoGrid,
                // Built inside the panel so text picks up its theme.
                builder: (context) => Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Text(
                        level != null && phase == Phase.focus
                            ? l.growing(level.name.of(context.lang))
                            : ' ',
                        style: Theme.of(context).textTheme.titleMedium,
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
                              ? l.pausesLeft(config.maxPausesPerSession -
                                  active.pauseCount)
                              : l.noPausesLeft,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      _Controls(
                        active: active,
                        config: config,
                        onStart: _start,
                        onPause: () =>
                            ref.read(timerControllerProvider.notifier).pause(),
                        onResume: () =>
                            ref.read(timerControllerProvider.notifier).resume(),
                        onCancel: () => _confirmCancel(active!),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      }),
    );
  }
}

class _ThemePill extends StatelessWidget {
  const _ThemePill({required this.label, required this.hint, required this.onTap});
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
                    child: Text(label,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                  ),
                  const Icon(Icons.expand_more),
                ],
              ),
            ),
          ),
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
            cs.primary.withValues(alpha: 0.14), cs.surface.withValues(alpha: 0.92)),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(label,
          style: TextStyle(color: cs.primary, fontWeight: FontWeight.w600)),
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
                  child: Text(l.pause)),
        ),
      ],
    );
  }
}
