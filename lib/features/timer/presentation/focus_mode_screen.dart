import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/scheduler.dart' show Ticker;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/app_theme.dart';
import '../../../core/l10n_x.dart';
import '../../../core/providers.dart';
import '../../catalog/domain/catalog.dart';
import '../../progress/application/progress_service.dart';
import '../../settings/application/settings_controller.dart';
import '../application/focus_sound.dart';
import '../application/timer_controller.dart';
import '../domain/pomodoro.dart';

/// Opens the full-screen focus mode over everything (tab bar included).
Future<void> openFocusMode(
  BuildContext context, {
  required VoidCallback onPause,
  required VoidCallback onResume,
  required VoidCallback onGiveUp,
}) => Navigator.of(context, rootNavigator: true).push(
  PageRouteBuilder<void>(
    opaque: true,
    transitionDuration: const Duration(milliseconds: 450),
    reverseTransitionDuration: const Duration(milliseconds: 300),
    pageBuilder: (_, _, _) => FocusModeScreen(
      onPause: onPause,
      onResume: onResume,
      onGiveUp: onGiveUp,
    ),
    transitionsBuilder: (_, a, _, child) => FadeTransition(
      opacity: CurvedAnimation(parent: a, curve: Curves.easeOut),
      child: ScaleTransition(
        scale: Tween(
          begin: 1.04,
          end: 1.0,
        ).animate(CurvedAnimation(parent: a, curve: Curves.easeOutCubic)),
        child: child,
      ),
    ),
  ),
);

/// A calm full screen while focusing: the world's own animated backdrop, the
/// thing being earned slowly growing sharper, a large round timer whose
/// elapsed part fills with colour, and a speaker to pick the sound.
class FocusModeScreen extends ConsumerStatefulWidget {
  const FocusModeScreen({
    super.key,
    required this.onPause,
    required this.onResume,
    required this.onGiveUp,
  });
  final VoidCallback onPause, onResume, onGiveUp;

  /// How many are on screen; in-app notices stay quiet while one is.
  static int open = 0;

  @override
  ConsumerState<FocusModeScreen> createState() => _FocusModeScreenState();
}

class _FocusModeScreenState extends ConsumerState<FocusModeScreen>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  final _clock = ValueNotifier<double>(0);
  Timer? _second;
  var _closing = false;
  double _dragX = 0, _dragY = 0;

  @override
  void initState() {
    super.initState();
    FocusModeScreen.open++;
    _ticker = createTicker((d) => _clock.value = d.inMicroseconds / 1e6)
      ..start();
    _second = Timer.periodic(const Duration(seconds: 1), (_) {
      // Finish the session here too, whichever tab is under this screen.
      ref.read(timerControllerProvider.notifier).refresh();
      if (mounted) setState(() {});
    });
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  }

  @override
  void dispose() {
    FocusModeScreen.open--;
    _ticker.dispose();
    _second?.cancel();
    _clock.dispose();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  /// Removes exactly this screen, wherever it sits in the navigator stack
  /// (a sheet or dialog may have been pushed above or below it). A tap on
  /// the arrow always tries again, even if an automatic close went nowhere.
  void _close({bool force = false}) {
    if (_closing && !force) return;
    _closing = true;
    final route = ModalRoute.of(context);
    if (route == null || !route.isActive) return;
    final nav = Navigator.of(context);
    if (route.isCurrent) {
      nav.pop();
    } else {
      nav.removeRoute(route);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final timer = ref.watch(timerControllerProvider);
    final config = ref.watch(settingsProvider).timer;
    final reduce =
        ref.watch(settingsProvider).reduceMotion ||
        MediaQuery.disableAnimationsOf(context);
    final progress = ref.watch(progressProvider).value;
    final sound = ref.watch(focusSoundProvider);
    final active = timer.active;

    // The session ended (done, given up, a break began): back to the world.
    if (active == null || active.phase != Phase.focus) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _close();
      });
    }

    final now = ref.read(clockProvider)();
    final remaining = active?.remainingSeconds(now) ?? 0;
    final fraction = (active?.progress(now) ?? 1.0).clamp(0.0, 1.0);
    final theme = progress?.theme;
    final type = theme?.sceneType ?? SceneType.isoGrid;
    final level = progress?.selectedLevel;
    final paused = active?.isPaused ?? false;

    return FocusSoundPlayer(
      asset: sound.assetIn(type),
      child: PopScope(
        canPop: true,
        child: GestureDetector(
          // Back gestures: swipe right (as iOS "back") or swipe down,
          // anywhere on the screen, to get back to the world.
          behavior: HitTestBehavior.translucent,
          onHorizontalDragUpdate: (d) => _dragX += d.delta.dx,
          onHorizontalDragEnd: (d) {
            if ((d.primaryVelocity ?? 0) > 250 || _dragX > 80) _close();
            _dragX = 0;
          },
          onVerticalDragUpdate: (d) => _dragY += d.delta.dy,
          onVerticalDragEnd: (d) {
            if ((d.primaryVelocity ?? 0) > 250 || _dragY > 100) _close();
            _dragY = 0;
          },
          child: Scaffold(
            backgroundColor: Colors.black,
            body: Stack(
              children: [
                Positioned.fill(
                  child: RepaintBoundary(
                    child: CustomPaint(
                      painter: _Backdrop(
                        type: type,
                        clock: _clock,
                        still: reduce,
                      ),
                    ),
                  ),
                ),
                SafeArea(
                  child: LayoutBuilder(
                    builder: (context, box) {
                      final ring = math
                          .min(box.maxWidth * 0.82, box.maxHeight * 0.48)
                          .clamp(200.0, 420.0);
                      return Column(
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(8, 4, 8, 0),
                            child: Row(
                              children: [
                                _GlassIcon(
                                  icon: Icons.keyboard_arrow_down_rounded,
                                  tooltip: l.showWorld,
                                  onTap: () => _close(force: true),
                                ),
                                const Spacer(),
                                _GlassIcon(
                                  icon: sound == FocusSound.off
                                      ? Icons.volume_off_rounded
                                      : Icons.volume_up_rounded,
                                  tooltip: l.focusSoundTitle,
                                  onTap: () => showFocusSoundSheet(context),
                                ),
                              ],
                            ),
                          ),
                          const Spacer(),
                          if (level != null)
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24,
                              ),
                              child: Text(
                                l.growing(level.name.of(context.lang)),
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                  shadows: _shadow,
                                ),
                              ),
                            ),
                          const SizedBox(height: 18),
                          SizedBox.square(
                            dimension: ring,
                            child: ValueListenableBuilder<double>(
                              valueListenable: _clock,
                              builder: (context, t, child) => CustomPaint(
                                painter: _FocusRing(
                                  fraction: fraction,
                                  t: reduce ? 0 : t,
                                  paused: paused,
                                ),
                                child: child,
                              ),
                              child: Padding(
                                padding: EdgeInsets.all(ring * 0.16),
                                child: level == null || theme == null
                                    ? const SizedBox.shrink()
                                    : _Growing(
                                        theme: theme,
                                        level: level,
                                        progress: fraction,
                                      ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                          Semantics(
                            label: l.semanticTimer(
                              remaining ~/ 60,
                              remaining % 60,
                            ),
                            child: ExcludeSemantics(
                              child: Text(
                                '${(remaining ~/ 60).toString().padLeft(2, '0')}:${(remaining % 60).toString().padLeft(2, '0')}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 64,
                                  fontWeight: FontWeight.w300,
                                  letterSpacing: 2,
                                  height: 1,
                                  fontFeatures: [FontFeature.tabularFigures()],
                                  shadows: _shadow,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            paused
                                ? l.pausedHint(config.maxPauseSeconds ~/ 60)
                                : active != null && active.canPause(config)
                                ? l.pausesLeft(
                                    config.maxPausesPerSession -
                                        active.pauseCount,
                                  )
                                : l.noPausesLeft,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.8),
                              shadows: _shadow,
                            ),
                          ),
                          const Spacer(),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
                            child: Row(
                              children: [
                                Expanded(
                                  child: _GlassButton(
                                    label: l.giveUp,
                                    onTap: widget.onGiveUp,
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: _GlassButton(
                                    label: paused ? l.resume : l.pause,
                                    icon: paused
                                        ? Icons.play_arrow_rounded
                                        : Icons.pause_rounded,
                                    strong: true,
                                    onTap: paused
                                        ? widget.onResume
                                        : (active != null &&
                                                  active.canPause(config)
                                              ? widget.onPause
                                              : null),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

const _shadow = [
  Shadow(color: Color(0x66000000), blurRadius: 8, offset: Offset(0, 1)),
];

class _GlassIcon extends StatelessWidget {
  const _GlassIcon({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white.withValues(alpha: 0.16),
    shape: const CircleBorder(),
    child: IconButton(
      tooltip: tooltip,
      onPressed: onTap,
      icon: Icon(icon, color: Colors.white, size: 26),
    ),
  );
}

class _GlassButton extends StatelessWidget {
  const _GlassButton({
    required this.label,
    required this.onTap,
    this.icon,
    this.strong = false,
  });
  final String label;
  final IconData? icon;
  final bool strong;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return Opacity(
      opacity: enabled ? 1 : 0.45,
      child: Material(
        color: Colors.white.withValues(alpha: strong ? 0.92 : 0.16),
        shape: const StadiumBorder(),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: SizedBox(
            height: 54,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) ...[
                  Icon(icon, color: strong ? AppColors.ink : Colors.white),
                  const SizedBox(width: 6),
                ],
                Flexible(
                  child: Text(
                    label,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: strong ? AppColors.ink : Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The thing being earned. It starts small, grey and blurred and becomes
/// itself as the session runs: a tree grows up from the ground, an animal
/// comes into focus, a building rises floor by floor.
class _Growing extends StatelessWidget {
  const _Growing({
    required this.theme,
    required this.level,
    required this.progress,
  });
  final StudyTheme theme;
  final Level level;
  final double progress;

  String? get _asset {
    if (theme.sceneType == SceneType.worldTour) {
      return 'assets/worlds/countries/landmark_${level.id.split('.').last}.png';
    }
    final s = level.focusSprite ?? level.sprite;
    return theme.scene?.assetPath(s) ?? theme.freeScene?.assetPath(s);
  }

  @override
  Widget build(BuildContext context) {
    final p = Curves.easeInOutSine.transform(progress);
    final blur = (1 - p) * 9;
    final sat = 0.15 + 0.85 * p;
    final grows = theme.sceneType == SceneType.orchard;
    final rises = theme.sceneType == SceneType.isoGrid;
    final scale = grows ? 0.3 + 0.7 * p : (rises ? 1.0 : 0.62 + 0.38 * p);

    final path = _asset;
    Widget thing = path == null
        ? _emoji()
        : Image.asset(
            path,
            fit: BoxFit.contain,
            errorBuilder: (_, _, _) => _emoji(),
          );

    thing = ColorFiltered(colorFilter: _saturation(sat), child: thing);
    if (blur > 0.2) {
      thing = ImageFiltered(
        imageFilter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: thing,
      );
    }
    thing = Opacity(opacity: 0.45 + 0.55 * p, child: thing);

    if (rises) {
      // A pale outline of the finished building, the real one rising into it.
      final ghost = Opacity(
        opacity: 0.22,
        child: ColorFiltered(colorFilter: _saturation(0), child: _image(path)),
      );
      return Stack(
        fit: StackFit.expand,
        children: [
          ghost,
          ClipRect(
            child: Align(
              alignment: Alignment.bottomCenter,
              heightFactor: 0.08 + 0.92 * p,
              child: thing,
            ),
          ),
        ],
      );
    }
    return Transform.scale(
      scale: scale,
      alignment: grows ? Alignment.bottomCenter : Alignment.center,
      child: thing,
    );
  }

  Widget _image(String? path) => path == null
      ? _emoji()
      : Image.asset(
          path,
          fit: BoxFit.contain,
          errorBuilder: (_, _, _) => _emoji(),
        );

  Widget _emoji() => FittedBox(
    child: Text(level.emoji, style: const TextStyle(fontSize: 120)),
  );
}

ColorFilter _saturation(double s) {
  final r = 0.2126 * (1 - s), g = 0.7152 * (1 - s), b = 0.0722 * (1 - s);
  return ColorFilter.matrix([
    r + s, g, b, 0, 0, //
    r, g + s, b, 0, 0,
    r, g, b + s, 0, 0,
    0, 0, 0, 1, 0,
  ]);
}

/// The round timer: a faint track, and the time already focused painted in
/// a slowly shifting band of colour, with a glowing head.
class _FocusRing extends CustomPainter {
  _FocusRing({required this.fraction, required this.t, required this.paused});
  final double fraction, t;
  final bool paused;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final stroke = size.width * 0.055;
    final r = size.width / 2 - stroke;
    final rect = Rect.fromCircle(center: c, radius: r);

    // Soft glass disc behind the growing thing.
    canvas.drawCircle(
      c,
      r - stroke * 0.6,
      Paint()
        ..shader = RadialGradient(
          colors: [
            Colors.white.withValues(alpha: 0.16),
            Colors.white.withValues(alpha: 0.04),
          ],
        ).createShader(rect),
    );
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..color = Colors.white.withValues(alpha: 0.18),
    );

    // Minute dots on the track.
    for (var i = 0; i < 60; i += 5) {
      final a = -math.pi / 2 + i * math.pi / 30;
      canvas.drawCircle(
        c + Offset(math.cos(a), math.sin(a)) * r,
        stroke * 0.09,
        Paint()..color = Colors.white.withValues(alpha: 0.5),
      );
    }

    final sweep = 2 * math.pi * fraction;
    if (sweep <= 0.001) return;
    final p = AppPalette.current;
    final colors = [
      p.primaryLight,
      p.primary,
      const Color(0xFFE9A23B),
      p.secondary,
      const Color(0xFFD86A8A),
    ];
    final arc = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..shader = SweepGradient(
        colors: [...colors, colors.first],
        transform: GradientRotation(-math.pi / 2 + t * 0.15),
      ).createShader(rect);
    // A wide soft glow under the arc.
    canvas.drawArc(
      rect,
      -math.pi / 2,
      sweep,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke * 2.2
        ..strokeCap = StrokeCap.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10)
        ..shader = arc.shader,
    );
    canvas.drawArc(rect, -math.pi / 2, sweep, false, arc);

    final a = -math.pi / 2 + sweep;
    final head = c + Offset(math.cos(a), math.sin(a)) * r;
    final breathe = paused ? 0.0 : 0.5 + 0.5 * math.sin(t * 2.4);
    canvas.drawCircle(
      head,
      stroke * (0.95 + 0.35 * breathe),
      Paint()..color = Colors.white.withValues(alpha: 0.25 + 0.15 * breathe),
    );
    canvas.drawCircle(head, stroke * 0.38, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(_FocusRing o) =>
      o.fraction != fraction || o.t != t || o.paused != paused;
}

/// Each world's own moving background: petals over the orchard, clouds and
/// birds over the town, fireflies at the zoo, rising bubbles under the sea,
/// twinkling stars in space, clouds rushing past on a flight.
class _Backdrop extends CustomPainter {
  _Backdrop({required this.type, required this.clock, required this.still})
    : super(repaint: clock);
  final SceneType type;
  final ValueListenable<double> clock;
  final bool still;

  static const _skies = {
    SceneType.orchard: [
      Color(0xFF2F6B4F),
      Color(0xFF6FAF7A),
      Color(0xFFE8C98A),
    ],
    SceneType.park: [Color(0xFF3B5D3A), Color(0xFF8BA65A), Color(0xFFE3B868)],
    SceneType.isoGrid: [
      Color(0xFF3A6FA0),
      Color(0xFF7FB2D9),
      Color(0xFFF2C994),
    ],
    SceneType.underwater: [
      Color(0xFF052A4A),
      Color(0xFF0B5C86),
      Color(0xFF1C93A8),
    ],
    SceneType.space: [Color(0xFF05060F), Color(0xFF151A3B), Color(0xFF3A2357)],
    SceneType.worldTour: [
      Color(0xFF2E5C9A),
      Color(0xFF6FA1D8),
      Color(0xFFBFD9F0),
    ],
  };

  @override
  void paint(Canvas canvas, Size size) {
    final t = still ? 0.0 : clock.value;
    final w = size.width, h = size.height;
    final sky = _skies[type]!;
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: sky,
        ).createShader(Offset.zero & size),
    );
    final rnd = math.Random(3);
    switch (type) {
      case SceneType.space:
        for (var i = 0; i < 140; i++) {
          final x = rnd.nextDouble() * w, y = rnd.nextDouble() * h;
          final tw =
              0.4 +
              0.6 *
                  (0.5 + 0.5 * math.sin(t * (0.6 + rnd.nextDouble() * 2) + i));
          canvas.drawCircle(
            Offset(x, y),
            0.6 + rnd.nextDouble() * 1.4,
            Paint()..color = Colors.white.withValues(alpha: tw * 0.9),
          );
        }
        _glow(
          canvas,
          Offset(w * 0.8, h * 0.18),
          w * 0.6,
          const Color(0xFF7A4FB5),
          0.28,
        );
        _glow(
          canvas,
          Offset(w * 0.1, h * 0.8),
          w * 0.7,
          const Color(0xFF2C6FB5),
          0.22,
        );
        // A shooting star every twelve seconds.
        final k = (t % 12) / 1.2;
        if (k < 1) {
          final s = Offset(w * (0.2 + 0.6 * k), h * (0.1 + 0.2 * k));
          canvas.drawLine(
            s,
            s - const Offset(60, 20),
            Paint()
              ..strokeWidth = 2
              ..shader = LinearGradient(
                colors: [Colors.white, Colors.white.withValues(alpha: 0)],
              ).createShader(Rect.fromPoints(s, s - const Offset(60, 20))),
          );
        }
      case SceneType.underwater:
        for (var i = 0; i < 5; i++) {
          final x = w * (0.1 + i * 0.2) + math.sin(t * 0.2 + i) * 30;
          final path = Path()
            ..moveTo(x - 30, 0)
            ..lineTo(x + 30, 0)
            ..lineTo(x + 120, h)
            ..lineTo(x - 20, h)
            ..close();
          canvas.drawPath(
            path,
            Paint()
              ..shader = LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.white.withValues(alpha: 0.10),
                  Colors.white.withValues(alpha: 0),
                ],
              ).createShader(Rect.fromLTWH(x - 30, 0, 150, h)),
          );
        }
        for (var i = 0; i < 36; i++) {
          final speed = 30 + rnd.nextDouble() * 50;
          final x0 = rnd.nextDouble() * w;
          final y = h - ((t * speed + rnd.nextDouble() * h) % (h + 40));
          final x = x0 + math.sin(t * 1.5 + i) * 8;
          final r = 2 + rnd.nextDouble() * 5;
          canvas.drawCircle(
            Offset(x, y),
            r,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.2
              ..color = Colors.white.withValues(alpha: 0.45),
          );
        }
      case SceneType.worldTour:
        _clouds(canvas, size, t, rnd, speed: 90, count: 9, alpha: 0.55);
      case SceneType.isoGrid:
        _glow(
          canvas,
          Offset(w * 0.82, h * 0.12),
          w * 0.5,
          const Color(0xFFFFE3A3),
          0.35,
        );
        _clouds(canvas, size, t, rnd, speed: 12, count: 6, alpha: 0.7);
        for (var i = 0; i < 4; i++) {
          final x = (t * (18 + i * 4) + i * w / 4) % (w + 60) - 30;
          final y = h * (0.18 + 0.05 * i) + math.sin(t * 2 + i) * 6;
          final flap = math.sin(t * 9 + i) * 5;
          final bird = Path()
            ..moveTo(x - 8, y + flap)
            ..quadraticBezierTo(x - 4, y - 3, x, y)
            ..quadraticBezierTo(x + 4, y - 3, x + 8, y + flap);
          canvas.drawPath(
            bird,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.6
              ..color = const Color(0x99203040),
          );
        }
      case SceneType.orchard:
        _glow(
          canvas,
          Offset(w * 0.2, h * 0.1),
          w * 0.6,
          const Color(0xFFFFF1C2),
          0.3,
        );
        for (var i = 0; i < 28; i++) {
          final fall = 22 + rnd.nextDouble() * 30;
          final y = (t * fall + rnd.nextDouble() * h) % (h + 40) - 20;
          final x = rnd.nextDouble() * w + math.sin(t * 0.8 + i) * 26;
          final rot = t * (0.5 + rnd.nextDouble()) + i;
          final col = [
            const Color(0xFFFFD1DC),
            const Color(0xFFFFFFFF),
            const Color(0xFF9CCB7A),
          ][i % 3];
          canvas.save();
          canvas.translate(x, y);
          canvas.rotate(rot);
          canvas.drawOval(
            Rect.fromCenter(center: Offset.zero, width: 9, height: 5),
            Paint()..color = col.withValues(alpha: 0.8),
          );
          canvas.restore();
        }
      case SceneType.park:
        _glow(
          canvas,
          Offset(w * 0.75, h * 0.15),
          w * 0.55,
          const Color(0xFFFFD58A),
          0.35,
        );
        for (var i = 0; i < 26; i++) {
          final x = rnd.nextDouble() * w + math.sin(t * 0.5 + i * 1.7) * 30;
          final y =
              h * (0.3 + 0.7 * rnd.nextDouble()) + math.cos(t * 0.4 + i) * 20;
          final blink =
              0.5 + 0.5 * math.sin(t * (1 + rnd.nextDouble() * 2) + i);
          _glow(canvas, Offset(x, y), 10, const Color(0xFFF4FF9A), 0.6 * blink);
          canvas.drawCircle(
            Offset(x, y),
            1.8,
            Paint()..color = const Color(0xFFFCFFD8).withValues(alpha: blink),
          );
        }
    }
    // A gentle vignette keeps the middle calm and the text readable.
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = RadialGradient(
          radius: 0.95,
          colors: [Colors.transparent, Colors.black.withValues(alpha: 0.35)],
        ).createShader(Offset.zero & size),
    );
  }

  void _glow(Canvas canvas, Offset c, double r, Color col, double a) =>
      canvas.drawCircle(
        c,
        r,
        Paint()
          ..shader = RadialGradient(
            colors: [
              col.withValues(alpha: a),
              col.withValues(alpha: 0),
            ],
          ).createShader(Rect.fromCircle(center: c, radius: r)),
      );

  void _clouds(
    Canvas canvas,
    Size size,
    double t,
    math.Random rnd, {
    required double speed,
    required int count,
    required double alpha,
  }) {
    final w = size.width, h = size.height;
    for (var i = 0; i < count; i++) {
      final s = 0.6 + rnd.nextDouble() * 0.9;
      final y = h * rnd.nextDouble() * 0.9;
      final x =
          w +
          200 -
          ((t * speed * s + rnd.nextDouble() * (w + 400)) % (w + 400));
      final p = Paint()
        ..color = Colors.white.withValues(alpha: alpha * (0.5 + 0.5 * s))
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
      for (var j = 0; j < 4; j++) {
        canvas.drawCircle(
          Offset(x + j * 26 * s, y + (j.isOdd ? -10 : 0) * s),
          (22 + j % 2 * 10) * s,
          p,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_Backdrop o) => o.type != type || o.still != still;
}
