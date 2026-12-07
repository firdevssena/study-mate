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
                  // Wisps and speed streaks rushing past in front of the jumper.
                  Positioned.fill(child: IgnorePointer(child: CustomPaint(painter: _FrontPainter(t)))),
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


/// One soft, shaded cumulus: a cluster of blurred puffs with a lit top and
/// a cool shadowed base.
void _cloud(Canvas canvas, Offset c, double r, double alpha, int seed) {
  final rnd = math.Random(seed);
  final puffs = <(Offset, double)>[];
  for (var i = 0; i < 7; i++) {
    final a = -math.pi + i * math.pi / 6;
    puffs.add((c + Offset(math.cos(a) * r * 0.95, math.sin(a) * r * 0.35 - r * 0.05), r * (0.42 + rnd.nextDouble() * 0.3)));
  }
  puffs.add((c + Offset(0, -r * 0.3), r * 0.7));
  final shade = Paint()
    ..color = const Color(0xFFB9C9DC).withValues(alpha: alpha)
    ..maskFilter = MaskFilter.blur(BlurStyle.normal, r * 0.12);
  final lit = Paint()
    ..color = Colors.white.withValues(alpha: alpha)
    ..maskFilter = MaskFilter.blur(BlurStyle.normal, r * 0.08);
  for (final (o, pr) in puffs) {
    canvas.drawCircle(o + Offset(0, pr * 0.18), pr, shade);
  }
  for (final (o, pr) in puffs) {
    canvas.drawCircle(o - Offset(pr * 0.08, pr * 0.1), pr * 0.88, lit);
  }
}

/// How far the clouds have scrolled: fast in free fall, gently under canopy.
double _travel(double t) => t < _Jump.open ? t * 3.2 : _Jump.open * 3.2 + (t - _Jump.open) * 0.8;

class _SkyPainter extends CustomPainter {
  _SkyPainter(this.t);
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    // High-altitude deep blue warming towards a hazy horizon as we descend.
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color.lerp(const Color(0xFF1B4F9C), const Color(0xFF4A93D9), t)!,
            Color.lerp(const Color(0xFF5FA4E6), const Color(0xFF9CCDF2), t)!,
            Color.lerp(const Color(0xFFCFE6F7), const Color(0xFFFBE9D2), t)!,
          ],
          stops: const [0, 0.55, 1],
        ).createShader(Offset.zero & size),
    );

    // Sun with a broad glow, upper right.
    final sun = Offset(w * 0.8, h * (0.12 + t * 0.05));
    canvas.drawCircle(
        sun,
        w * 0.6,
        Paint()
          ..shader = RadialGradient(colors: [
            const Color(0xFFFFF4D6).withValues(alpha: 0.75),
            const Color(0xFFFFF4D6).withValues(alpha: 0),
          ]).createShader(Rect.fromCircle(center: sun, radius: w * 0.6)));
    canvas.drawCircle(sun, w * 0.05, Paint()..color = const Color(0xFFFFFCF2));

    // Far, faint cloud deck and two nearer layers, each scrolling at its own speed.
    final travel = _travel(t);
    final rnd = math.Random(4);
    for (final (layer, count, speed, scale, alpha) in [
      (0, 6, 0.35, 0.09, 0.55),
      (1, 6, 0.7, 0.13, 0.85),
      (2, 4, 1.1, 0.18, 0.95),
    ]) {
      for (var i = 0; i < count; i++) {
        final x = rnd.nextDouble() * w;
        final base = rnd.nextDouble();
        final r = w * scale * (0.8 + rnd.nextDouble() * 0.5);
        final y = ((base - travel * speed) % 1.5 + 1.5) % 1.5 * h - r;
        _cloud(canvas, Offset(x, y), r, alpha, layer * 10 + i);
      }
    }

    // The ground rises at the end: hazy hills, a patchwork of fields, a river
    // and the landing target.
    final g = ((t - 0.48) / 0.3).clamp(0.0, 1.0);
    if (g > 0) _ground(canvas, size, h * (1.05 - 0.3 * Curves.easeOut.transform(g)));

    if (t < 0.5) _plane(canvas, _Plane.at(t, size), w * 0.34);
  }

  void _ground(Canvas canvas, Size size, double top) {
    final w = size.width, h = size.height;
    // distant blue hills
    canvas.drawPath(
        Path()
          ..moveTo(0, top)
          ..quadraticBezierTo(w * 0.2, top - h * 0.05, w * 0.42, top - h * 0.01)
          ..quadraticBezierTo(w * 0.7, top - h * 0.06, w, top - h * 0.015)
          ..lineTo(w, top + h * 0.05)
          ..lineTo(0, top + h * 0.05)
          ..close(),
        Paint()..color = const Color(0xFF8FB3C9));
    // fields: rows that widen towards the viewer
    final greens = [
      const Color(0xFF7DB36A), const Color(0xFFA8C46A), const Color(0xFF5E9E58),
      const Color(0xFFC9C77A), const Color(0xFF6FAE63), const Color(0xFF8CBB5E),
    ];
    var y = top + h * 0.012;
    var row = 0;
    while (y < h) {
      final rh = h * 0.018 * (1 + row * 0.9);
      var x = -w * 0.1 + (row * 37 % 11) * w * 0.01;
      var col = row;
      while (x < w) {
        final cw = w * (0.12 + ((col * 7 + row * 3) % 5) * 0.05) * (1 + row * 0.25);
        canvas.drawRect(Rect.fromLTWH(x, y, cw + 1, rh + 1), Paint()..color = greens[(col * 5 + row) % greens.length]);
        x += cw;
        col++;
      }
      // hedge line between rows
      canvas.drawRect(Rect.fromLTWH(0, y + rh - 1, w, 1.2 + row * 0.4), Paint()..color = const Color(0x33244A1E));
      y += rh;
      row++;
    }
    // haze over the horizon
    canvas.drawRect(
        Rect.fromLTWH(0, top - h * 0.07, w, h * 0.12),
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [const Color(0x00FBE9D2), const Color(0x99FBE9D2), const Color(0x00FBE9D2)],
          ).createShader(Rect.fromLTWH(0, top - h * 0.07, w, h * 0.12)));
    // river
    canvas.drawPath(
        Path()
          ..moveTo(w * 0.62, top + h * 0.01)
          ..cubicTo(w * 0.5, top + h * 0.06, w * 0.95, top + h * 0.1, w * 0.78, h)
          ..lineTo(w * 0.98, h)
          ..cubicTo(w * 1.08, top + h * 0.1, w * 0.58, top + h * 0.06, w * 0.64, top + h * 0.01)
          ..close(),
        Paint()..color = const Color(0xFF6FB2D8));
    // tree clusters
    final rnd = math.Random(9);
    final tree = Paint()..color = const Color(0xFF3F7A3A);
    for (var i = 0; i < 26; i++) {
      final ty = top + h * 0.02 + rnd.nextDouble() * (h - top);
      final depth = ((ty - top) / (h - top + 1)).clamp(0.0, 1.0);
      canvas.drawCircle(Offset(rnd.nextDouble() * w * 0.6, ty), w * (0.006 + 0.02 * depth), tree);
    }
    // landing target
    final c = Offset(w * 0.5, top + (h - top) * 0.3);
    for (final (rx, col) in [(0.2, const Color(0xFFF4F1E8)), (0.14, const Color(0xFFE0533A)), (0.08, const Color(0xFFF4F1E8)), (0.03, const Color(0xFFE0533A))]) {
      canvas.drawOval(Rect.fromCenter(center: c, width: w * rx * 2, height: w * rx * 0.7), Paint()..color = col);
    }
  }

  void _plane(Canvas canvas, Offset p, double s) {
    canvas.save();
    canvas.translate(p.dx, p.dy);
    canvas.rotate(-0.05);
    final body = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFFFFFFF), Color(0xFFDDE3EA), Color(0xFFB4BFCB)],
      ).createShader(Rect.fromCenter(center: Offset.zero, width: s, height: s * 0.17));
    const navy = Color(0xFF1F3A5F);
    // far wing
    canvas.drawPath(
        Path()
          ..moveTo(0, -s * 0.02)
          ..lineTo(s * 0.12, -s * 0.2)
          ..lineTo(s * 0.18, -s * 0.2)
          ..lineTo(s * 0.12, -s * 0.02)
          ..close(),
        Paint()..color = const Color(0xFFB4BFCB));
    // fuselage with tapered tail and rounded nose
    canvas.drawPath(
        Path()
          ..moveTo(-s * 0.5, -s * 0.03)
          ..quadraticBezierTo(-s * 0.3, -s * 0.085, s * 0.3, -s * 0.085)
          ..quadraticBezierTo(s * 0.5, -s * 0.08, s * 0.5, 0)
          ..quadraticBezierTo(s * 0.48, s * 0.075, s * 0.3, s * 0.075)
          ..lineTo(-s * 0.3, s * 0.075)
          ..quadraticBezierTo(-s * 0.45, s * 0.05, -s * 0.5, -s * 0.03)
          ..close(),
        body);
    // tail fin
    canvas.drawPath(
        Path()
          ..moveTo(-s * 0.32, -s * 0.07)
          ..lineTo(-s * 0.47, -s * 0.24)
          ..lineTo(-s * 0.38, -s * 0.24)
          ..lineTo(-s * 0.22, -s * 0.08)
          ..close(),
        Paint()..color = navy);
    // cheatline and windows
    canvas.drawRect(Rect.fromLTWH(-s * 0.42, s * 0.005, s * 0.86, s * 0.02), Paint()..color = const Color(0xFFFF6B3D));
    for (var i = 0; i < 9; i++) {
      canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(-s * 0.2 + i * s * 0.055, -s * 0.045, s * 0.022, s * 0.026), Radius.circular(s * 0.008)),
          Paint()..color = navy);
    }
    canvas.drawPath(
        Path()
          ..moveTo(s * 0.42, -s * 0.045)
          ..lineTo(s * 0.47, -s * 0.03)
          ..lineTo(s * 0.41, -s * 0.02)
          ..close(),
        Paint()..color = navy);
    // near wing with engine
    canvas.drawPath(
        Path()
          ..moveTo(-s * 0.02, s * 0.02)
          ..lineTo(-s * 0.2, s * 0.3)
          ..lineTo(-s * 0.1, s * 0.3)
          ..lineTo(s * 0.14, s * 0.03)
          ..close(),
        Paint()..color = const Color(0xFFE8ECF1));
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(-s * 0.06, s * 0.1, s * 0.1, s * 0.05), Radius.circular(s * 0.025)),
        Paint()..color = const Color(0xFF8E9AA8));
    // the open door, dark inside
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(-s * 0.36, -s * 0.06, s * 0.05, s * 0.11), Radius.circular(s * 0.01)),
        Paint()..color = const Color(0xFF15233A));
    canvas.restore();
  }

  @override
  bool shouldRepaint(_SkyPainter old) => old.t != t;
}

/// Near wisps and speed streaks drawn over the jumper while falling fast.
class _FrontPainter extends CustomPainter {
  _FrontPainter(this.t);
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final fall = t > _Jump.exit && t < _Jump.open + 0.04 ? 1.0 - ((t - _Jump.open) / 0.04).clamp(0.0, 1.0) : 0.0;
    if (fall > 0) {
      final rnd = math.Random(21);
      final streak = Paint()
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 1.6;
      for (var i = 0; i < 18; i++) {
        final x = rnd.nextDouble() * w;
        final len = h * (0.06 + rnd.nextDouble() * 0.1);
        final y = ((rnd.nextDouble() - t * 6) % 1.2 + 1.2) % 1.2 * h - len;
        streak.color = Colors.white.withValues(alpha: 0.35 * fall);
        canvas.drawLine(Offset(x, y), Offset(x, y + len), streak);
      }
    }
    // two big translucent wisps sweeping past in the foreground
    final travel = _travel(t);
    for (var i = 0; i < 2; i++) {
      final y = ((0.3 + i * 0.7 - travel * 1.8) % 1.8 + 1.8) % 1.8 * h - w * 0.3;
      _cloud(canvas, Offset(i == 0 ? w * 0.05 : w * 0.95, y), w * 0.3, 0.55, 40 + i);
    }
  }

  @override
  bool shouldRepaint(_FrontPainter old) => old.t != t;
}

/// A modern ram-air canopy: a curved rectangular wing of cells in navy,
/// white and coral, with suspension lines gathering to the risers.
class _CanopyPainter extends CustomPainter {
  _CanopyPainter(this.open, this.sway);
  final double open, sway;

  static const _cells = 9;
  static const _colors = [
    Color(0xFF1F3A5F), Color(0xFFF4F4F0), Color(0xFF1F3A5F), Color(0xFFFF6B3D), Color(0xFFFF6B3D),
    Color(0xFFFF6B3D), Color(0xFF1F3A5F), Color(0xFFF4F4F0), Color(0xFF1F3A5F),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    if (open <= 0.01) return;
    final w = size.width;
    final o = open.clamp(0.0, 1.2);
    final shoulders = Offset(w / 2, size.height * 0.3);
    final centre = shoulders - Offset(0, w * 1.25 * o);
    final radius = w * 1.6;
    final span = 0.72 * o.clamp(0.3, 1.0);
    final thick = w * 0.3 * o;

    // Point on the wing: u in -1..1 across the span, v 0 (top skin) .. 1 (bottom skin).
    Offset at(double u, double v) {
      final a = u * span;
      return Offset(centre.dx + math.sin(a) * radius * 0.85, centre.dy + (1 - math.cos(a)) * radius * 0.55 + v * thick);
    }

    // Lines from the bottom skin to left and right risers.
    final lines = Paint()
      ..color = const Color(0xFF3A3F47).withValues(alpha: 0.7)
      ..strokeWidth = 0.9;
    for (var i = 0; i <= _cells; i++) {
      final u = -1 + 2 * i / _cells;
      final riser = shoulders + Offset((u < 0 ? -1 : 1) * w * 0.1, 0);
      canvas.drawLine(at(u, 1), riser, lines);
    }

    for (var i = 0; i < _cells; i++) {
      final u0 = -1 + 2 * i / _cells, u1 = -1 + 2 * (i + 1) / _cells;
      final cell = Path()
        ..moveTo(at(u0, 0).dx, at(u0, 0).dy)
        ..lineTo(at(u1, 0).dx, at(u1, 0).dy)
        ..lineTo(at(u1, 1).dx, at(u1, 1).dy)
        ..lineTo(at(u0, 1).dx, at(u0, 1).dy)
        ..close();
      final base = _colors[i];
      // Light from upper right: cells on the right are brighter, each cell
      // billows (lighter in the middle, darker at the ribs).
      final light = 0.94 + 0.06 * (u0 + u1) / 2;
      final rect = cell.getBounds();
      canvas.drawPath(
          cell,
          Paint()
            ..shader = LinearGradient(colors: [
              Color.lerp(Colors.black, base, light * 0.86)!,
              Color.lerp(Colors.black, base, light)!,
              Color.lerp(Colors.black, base, light * 0.86)!,
            ]).createShader(rect));
      // dark nose opening along the bottom skin
      final mid = (u0 + u1) / 2;
      canvas.drawLine(at(u0 + 0.03, 0.82), at(u1 - 0.03, 0.82),
          Paint()
            ..color = const Color(0x55000000)
            ..strokeWidth = thick * 0.22
            ..strokeCap = StrokeCap.round);
      // a soft highlight on the top skin
      canvas.drawLine(at(mid - 0.04, 0.18), at(mid + 0.04, 0.18),
          Paint()
            ..color = Colors.white.withValues(alpha: 0.25)
            ..strokeWidth = thick * 0.12
            ..strokeCap = StrokeCap.round);
    }
    // outline
    final outline = Path()..moveTo(at(-1, 0).dx, at(-1, 0).dy);
    for (var k = 1; k <= 24; k++) {
      final p = at(-1 + 2 * k / 24, 0);
      outline.lineTo(p.dx, p.dy);
    }
    for (var k = 24; k >= 0; k--) {
      final p = at(-1 + 2 * k / 24, 1);
      outline.lineTo(p.dx, p.dy);
    }
    outline.close();
    canvas.drawPath(
        outline,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2
          ..color = const Color(0x55101820));
    // risers
    for (final s in [-1.0, 1.0]) {
      canvas.drawLine(shoulders + Offset(s * w * 0.1, 0), shoulders + Offset(s * w * 0.08, w * 0.08),
          Paint()
            ..color = const Color(0xFF22262C)
            ..strokeWidth = 2);
    }
  }

  @override
  bool shouldRepaint(_CanopyPainter old) => old.open != open || old.sway != sway;
}
