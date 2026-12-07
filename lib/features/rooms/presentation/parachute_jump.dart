import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n_x.dart';
import '../../avatar/application/character_controller.dart';
import '../../avatar/presentation/character_view.dart';
import 'room_screen.dart' show Avatar;

/// Leaving a flight early: a short scene of you jumping out of the plane,
/// falling, opening a parachute and drifting down to the ground. A tap
/// skips it; it closes by itself after [ParachuteJump.length]. The [crew]
/// (fellow passengers' avatars) wave from the plane; on landing a note says
/// what leaving cost.
Future<void> playParachuteJump(BuildContext context, {List<String> crew = const []}) {
  if (MediaQuery.disableAnimationsOf(context)) return Future.value();
  return Navigator.of(context, rootNavigator: true).push(PageRouteBuilder<void>(
    opaque: true,
    transitionDuration: const Duration(milliseconds: 250),
    reverseTransitionDuration: const Duration(milliseconds: 350),
    pageBuilder: (_, _, _) => ParachuteJump(crew: crew),
    transitionsBuilder: (_, a, _, child) => FadeTransition(opacity: a, child: child),
  ));
}

class ParachuteJump extends ConsumerStatefulWidget {
  const ParachuteJump({super.key, this.crew = const []});

  final List<String> crew;

  static const length = Duration(milliseconds: 5200);

  @override
  ConsumerState<ParachuteJump> createState() => _ParachuteJumpState();
}

class _ParachuteJumpState extends ConsumerState<ParachuteJump> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: ParachuteJump.length);
  var _done = false;
  var _opened = false;

  @override
  void initState() {
    super.initState();
    _c.addListener(() {
      if (!_opened && _c.value >= _Jump.open) {
        _opened = true;
        HapticFeedback.mediumImpact();
      }
    });
    _c.forward().whenComplete(_close);
  }

  void _close() {
    if (_done || !mounted) return;
    _done = true;
    Navigator.of(context).pop();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final me = ref.watch(characterProvider);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _close,
      child: Material(
        color: const Color(0xFF7EC8F2),
        child: LayoutBuilder(builder: (context, box) {
          final size = box.biggest;
          final figure = math.min(size.width, size.height) * 0.2;
          return AnimatedBuilder(
            animation: _c,
            builder: (context, _) {
              final t = _c.value;
              final j = _Jump(t, size);
              final plane = _Plane.at(t, size);
              final ps = size.width * 0.32;
              final face = ps * 0.13;
              return Stack(
                children: [
                  Positioned.fill(child: CustomPaint(painter: _SkyPainter(t))),
                  // Friends lean out over the plane and wave goodbye.
                  if (t < 0.5)
                    for (final (i, a) in widget.crew.take(4).indexed)
                      Positioned(
                        left: plane.dx + ps * (-0.18 + i * 0.12) - face / 2,
                        top: plane.dy - ps * 0.07 - face,
                        width: face * 1.8,
                        height: face,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Avatar(a, size: face),
                            Transform.rotate(
                              angle: 0.5 * math.sin(t * 60 + i),
                              alignment: Alignment.bottomCenter,
                              child: Text('👋', style: TextStyle(fontSize: face * 0.6)),
                            ),
                          ],
                        ),
                      ),
                  // The jumper: tumbling while falling, upright under the canopy.
                  Positioned(
                    left: j.pos.dx - figure / 2,
                    top: j.pos.dy - figure / 2,
                    width: figure,
                    height: figure,
                    child: Opacity(
                      opacity: t < _Jump.exit ? 0 : 1,
                      child: Transform.rotate(
                        angle: j.spin,
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Positioned.fill(child: CustomPaint(painter: _CanopyPainter(j.canopy, j.sway))),
                            Positioned.fill(child: CharacterPortrait(me, size: figure)),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 24,
                    right: 24,
                    bottom: MediaQuery.paddingOf(context).bottom + 32,
                    child: Opacity(
                      opacity: ((t - 0.4) / 0.12).clamp(0.0, 1.0),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            context.l10n.parachuteBye,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              shadows: [Shadow(blurRadius: 8, color: Color(0x66000000))],
                            ),
                          ),
                          const SizedBox(height: 12),
                          // After landing: a gentle reminder of the cost.
                          Opacity(
                            opacity: ((t - _Jump.land + 0.06) / 0.08).clamp(0.0, 1.0),
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.92),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                child: Text(
                                  context.l10n.parachuteCost,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(color: Color(0xFF5A3A2E), fontSize: 15, fontWeight: FontWeight.w600),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          );
        }),
      ),
    );
  }
}

/// Where the jumper is at time t (0–1) of the scene.
class _Jump {
  _Jump(double t, Size s) {
    final w = s.width, h = s.height;
    final door = _Plane.at(exit, s) + Offset(-w * 0.04, h * 0.04);
    if (t < open) {
      // Free fall: out of the door, down fast, tumbling.
      final k = ((t - exit) / (open - exit)).clamp(0.0, 1.0);
      pos = Offset.lerp(door, Offset(w * 0.5, h * 0.42), Curves.easeIn.transform(k))!;
      spin = k * math.pi * 1.6;
      canopy = 0;
      sway = 0;
    } else {
      // Under the canopy: drifting down, swaying, landing at the end.
      final k = ((t - open) / (land - open)).clamp(0.0, 1.0);
      final settle = Curves.easeOut.transform(((t - open) / 0.08).clamp(0.0, 1.0));
      sway = math.sin((t - open) * 18) * 0.12 * (1 - k);
      spin = math.pi * 1.6 * (1 - settle) + sway;
      canopy = Curves.elasticOut.transform(((t - open) / 0.12).clamp(0.0, 1.0));
      pos = Offset(w * 0.5 + math.sin((t - open) * 9) * w * 0.06 * (1 - k), h * (0.42 + 0.33 * k));
    }
  }

  static const exit = 0.13, open = 0.31, land = 0.78;

  late final Offset pos;
  late final double spin, canopy, sway;
}

/// The plane crossing the top of the sky.
class _Plane {
  static Offset at(double t, Size s) =>
      Offset(s.width * (-0.25 + t * 2.4), s.height * (0.14 - t * 0.12));
}

class _SkyPainter extends CustomPainter {
  _SkyPainter(this.t);
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color.lerp(const Color(0xFF3F8FD8), const Color(0xFF6DB8EC), t)!,
            Color.lerp(const Color(0xFFBFE4FA), const Color(0xFFE9F6FF), t)!,
          ],
        ).createShader(Offset.zero & size),
    );

    // Clouds rush up while falling and slow down under the canopy.
    final travel = t < _Jump.open ? t * 3.2 : _Jump.open * 3.2 + (t - _Jump.open) * 0.9;
    final cloud = Paint()..color = Colors.white.withValues(alpha: 0.9);
    final rnd = math.Random(4);
    for (var i = 0; i < 9; i++) {
      final x = rnd.nextDouble() * w;
      final base = rnd.nextDouble();
      final r = w * (0.08 + rnd.nextDouble() * 0.1);
      final y = ((base - travel * (0.6 + 0.4 * (i % 3) / 2)) % 1.4 + 1.4) % 1.4 * h - r;
      for (final (dx, dy, k) in [(-0.8, 0.2, 0.7), (0.0, 0.0, 1.0), (0.85, 0.15, 0.75), (0.4, -0.35, 0.65)]) {
        canvas.drawCircle(Offset(x + dx * r, y + dy * r), r * k, cloud);
      }
    }

    // The plane flies on; the door is open while it passes.
    if (t < 0.5) {
      final p = _Plane.at(t, size);
      final s = w * 0.32;
      canvas.save();
      canvas.translate(p.dx, p.dy);
      canvas.rotate(-0.05);
      final body = Paint()..color = const Color(0xFFF7F7F2);
      final accent = Paint()..color = const Color(0xFF2E6FB8);
      canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset.zero, width: s, height: s * 0.16), Radius.circular(s * 0.08)), body);
      canvas.drawPath(
          Path()
            ..moveTo(-s * 0.05, 0)
            ..lineTo(-s * 0.22, s * 0.28)
            ..lineTo(-s * 0.12, s * 0.28)
            ..lineTo(s * 0.12, 0)
            ..close(),
          body);
      canvas.drawPath(
          Path()
            ..moveTo(-s * 0.42, -s * 0.04)
            ..lineTo(-s * 0.52, -s * 0.22)
            ..lineTo(-s * 0.4, -s * 0.22)
            ..lineTo(-s * 0.3, -s * 0.04)
            ..close(),
          accent);
      canvas.drawRect(Rect.fromLTWH(-s * 0.45, -s * 0.005, s * 0.85, s * 0.025), accent);
      for (var i = 0; i < 7; i++) {
        canvas.drawCircle(Offset(-s * 0.25 + i * s * 0.07, -s * 0.03), s * 0.014, Paint()..color = const Color(0xFF29425E));
      }
      // open door
      canvas.drawRect(Rect.fromLTWH(-s * 0.36, -s * 0.06, s * 0.05, s * 0.1), Paint()..color = const Color(0xFF29425E));
      canvas.restore();
    }

    // The ground comes up at the end.
    final g = ((t - 0.5) / 0.28).clamp(0.0, 1.0);
    if (g > 0) {
      final top = h * (1.05 - 0.27 * Curves.easeOut.transform(g));
      canvas.drawPath(
          Path()
            ..moveTo(0, top + h * 0.03)
            ..quadraticBezierTo(w * 0.3, top - h * 0.03, w * 0.6, top + h * 0.01)
            ..quadraticBezierTo(w * 0.85, top + h * 0.04, w, top)
            ..lineTo(w, h)
            ..lineTo(0, h)
            ..close(),
          Paint()..color = const Color(0xFF7CC26A));
      canvas.drawRect(Rect.fromLTWH(0, top + h * 0.06, w, h), Paint()..color = const Color(0xFF66AE55));
    }
  }

  @override
  bool shouldRepaint(_SkyPainter old) => old.t != t;
}

/// A striped canopy with its lines, drawn above the jumper's head.
class _CanopyPainter extends CustomPainter {
  _CanopyPainter(this.open, this.sway);
  final double open, sway;

  @override
  void paint(Canvas canvas, Size size) {
    if (open <= 0.01) return;
    final w = size.width;
    final head = Offset(w / 2, size.height * 0.22);
    final top = head - Offset(0, w * 1.15 * open);
    final half = w * 0.95 * open;
    final rect = Rect.fromCenter(center: top, width: half * 2, height: w * 0.9 * open);
    final lines = Paint()
      ..color = const Color(0xFF5B5B5B)
      ..strokeWidth = 1.2;
    for (final k in [-1.0, -0.5, 0.5, 1.0]) {
      canvas.drawLine(top + Offset(k * half * 0.95, 0), head + Offset(k * w * 0.12, 0), lines);
    }
    const colors = [Color(0xFFE4572E), Color(0xFFF3A712), Color(0xFF29BF12), Color(0xFF2E86DE), Color(0xFF9B5DE5)];
    final dome = Path()..addArc(rect, math.pi, math.pi);
    canvas.save();
    canvas.clipPath(dome..close());
    for (var i = 0; i < 5; i++) {
      canvas.drawRect(Rect.fromLTWH(rect.left + rect.width * i / 5, rect.top, rect.width / 5 + 1, rect.height),
          Paint()..color = colors[i]);
    }
    canvas.restore();
    canvas.drawPath(
        Path()
          ..addArc(rect, math.pi, math.pi)
          ..close(),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..color = Colors.black.withValues(alpha: 0.15));
  }

  @override
  bool shouldRepaint(_CanopyPainter old) => old.open != open || old.sway != sway;
}
