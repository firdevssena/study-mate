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
import 'session_result_sheet.dart';

class FocusScreen extends ConsumerStatefulWidget {
  const FocusScreen({super.key});

  @override
  ConsumerState<FocusScreen> createState() => _FocusScreenState();
}

class _FocusScreenState extends ConsumerState<FocusScreen>
    with WidgetsBindingObserver {
  Timer? _ticker;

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

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final timer = ref.watch(timerControllerProvider);
    final config = ref.watch(settingsProvider).timer;
    final progress = ref.watch(progressProvider).value;

    ref.listen(timerControllerProvider.select((s) => s.event), (_, event) {
      if (event == null) return;
      ref.read(timerControllerProvider.notifier).consumeEvent();
      showSessionResultSheet(context, event, onStartNext: _start);
    });

    final now = DateTime.now();
    final active = timer.active;
    final phase = active?.phase ?? timer.nextPhase;
    final remaining =
        active?.remainingSeconds(now) ?? config.minutesFor(phase) * 60;
    final fraction = active?.progress(now) ?? 0.0;
    final level = progress?.selectedLevel;

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, box) => SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: box.maxHeight - 40),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _PhaseChip(label: l.phaseName(phase)),
                  const SizedBox(height: 12),
                  _Scene(
                    height: (box.maxHeight * 0.28).clamp(120.0, 220.0),
                    plantEmoji: level?.emoji ?? '🌱',
                    growth: phase == Phase.focus ? fraction : 1,
                    studying: active != null && !active.isPaused &&
                        phase == Phase.focus,
                  ),
                  if (level != null && phase == Phase.focus)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(l.growing(level.name.of(context.lang)),
                          style: Theme.of(context).textTheme.titleMedium),
                    ),
                  const SizedBox(height: 16),
                  _TimerRing(
                    remainingSeconds: remaining,
                    fraction: fraction,
                    size: [box.maxWidth * 0.6, box.maxHeight * 0.3, 240.0]
                        .reduce(math.min),
                  ),
                  const SizedBox(height: 16),
                  if (active?.isPaused ?? false)
                    Text(
                      l.pausedHint(config.maxPauseSeconds ~/ 60),
                      textAlign: TextAlign.center,
                    )
                  else if (active != null && active.phase == Phase.focus)
                    Text(
                      active.canPause(config)
                          ? l.pausesLeft(
                              config.maxPausesPerSession - active.pauseCount)
                          : l.noPausesLeft,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  const SizedBox(height: 16),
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
      ),
    );
  }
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
        color: cs.primary.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(label,
          style: TextStyle(color: cs.primary, fontWeight: FontWeight.w600)),
    );
  }
}

/// Placeholder scene: the venue, the desk, the character and the growing
/// item. Real art (Rive character, SVG venues) replaces it in phase 4.
class _Scene extends StatelessWidget {
  const _Scene({
    required this.height,
    required this.plantEmoji,
    required this.growth,
    required this.studying,
  });

  final double height;
  final String plantEmoji;
  final double growth;
  final bool studying;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return ExcludeSemantics(
      child: Container(
        height: height,
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28),
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [cs.surfaceContainerHighest, cs.primary.withValues(alpha: 0.18)],
          ),
        ),
        child: Stack(
          alignment: Alignment.bottomCenter,
          children: [
            const Positioned(top: 18, left: 24, child: Text('☕', style: TextStyle(fontSize: 28))),
            const Positioned(top: 18, right: 24, child: Text('🪟', style: TextStyle(fontSize: 28))),
            Positioned(
              bottom: 28,
              left: 40,
              child: _Bobbing(
                active: studying,
                child: Text('🧑‍💻', style: TextStyle(fontSize: height * 0.3)),
              ),
            ),
            Positioned(
              bottom: 28,
              right: 40,
              child: AnimatedScale(
                duration: const Duration(milliseconds: 600),
                scale: 0.4 + 0.6 * growth.clamp(0, 1),
                alignment: Alignment.bottomCenter,
                child: Text(plantEmoji, style: TextStyle(fontSize: height * 0.3)),
              ),
            ),
            Container(
              height: 28,
              decoration: BoxDecoration(
                color: const Color(0xFFB98B5E),
                borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Simple looping "typing" motion; stops when paused.
class _Bobbing extends StatefulWidget {
  const _Bobbing({required this.active, required this.child});
  final bool active;
  final Widget child;

  @override
  State<_Bobbing> createState() => _BobbingState();
}

class _BobbingState extends State<_Bobbing>
    with SingleTickerProviderStateMixin {
  late final _c = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 900));

  @override
  void initState() {
    super.initState();
    _sync();
  }

  @override
  void didUpdateWidget(covariant _Bobbing oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  void _sync() {
    final reduceMotion =
        WidgetsBinding.instance.platformDispatcher.accessibilityFeatures.disableAnimations;
    if (widget.active && !reduceMotion) {
      if (!_c.isAnimating) _c.repeat(reverse: true);
    } else {
      _c.stop();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _c,
        builder: (_, child) => Transform.translate(
            offset: Offset(0, -4 * Curves.easeInOut.transform(_c.value)),
            child: child),
        child: widget.child,
      );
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
