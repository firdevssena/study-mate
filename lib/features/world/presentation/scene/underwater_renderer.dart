import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:material_ui/material_ui.dart';

import '../../domain/ambient.dart';
import '../../domain/free_scene.dart';
import '../../domain/motion.dart';
import '../../domain/world_scene.dart';
import 'free_renderer.dart';
import 'scene_kit.dart';
import 'scene_renderer.dart';

/// Inside the sea: turquoise to deep blue, sun rays from a wavy surface,
/// sand, rocks, coral and swaying seaweed. Creatures live in their own
/// depth bands; locked ones wait as closed oysters on the sand. Ambient
/// life (a school of small fish, jellyfish, a clownfish in its anemone, a
/// seahorse, a stingray, a starfish and an urchin) is drawn in depth
/// layers: far ones smaller, fainter and with less parallax.
class UnderwaterRenderer extends FreeRenderer {
  UnderwaterRenderer({
    required super.scene,
    required super.sprites,
    required super.emoji,
    required super.labels,
  });

  Color get _top => color('top', const Color(0xFF4FD6E0));
  Color get _bottom => color('bottom', const Color(0xFF06305E));
  Color get _sand => color('sand', const Color(0xFFE8D2A0));
  Color get _sandDark => color('sandDark', const Color(0xFFC9AE78));
  Color get _rock => color('rock', const Color(0xFF5B6B7A));

  /// Sand line. Life stays in the top ~72% of the canvas: in portrait the
  /// canvas is exactly screen-high, and the bottom quarter sits behind the
  /// timer panel and tab bar.
  static const _floorY = 0.66;

  @override
  List<Color> get backdrop => [_top, _sandDark];

  @override
  Widget viewportOverlay(SceneFrame f) => WaterEdgeOverlay(frame: f);

  @override
  bool get ambientShadows => false;

  @override
  CustomPainter background(SceneFrame f) =>
      FnPainter((c, s) => _paintWater(c, f), key: paintKey, repaint: f.animate ? f.clock : null);

  @override
  CustomPainter foreground(SceneFrame f) =>
      FnPainter((c, s) => _paintLife(c, f), key: paintKey, repaint: f.repaint);

  // ----------------------------------------------------------------- water

  void _paintWater(Canvas canvas, SceneFrame f) {
    final t = f.animate ? f.t : 0.0;
    canvas.drawRect(Offset.zero & size,
        Paint()..shader = ui.Gradient.linear(Offset.zero, Offset(0, h), [_top, _bottom]));

    // Wavy surface with a bright band.
    final surface = Path()..moveTo(0, 0);
    for (var x = 0.0; x <= w; x += 20) {
      surface.lineTo(x, h * 0.03 + 8 * math.sin(x / 70 + t * 1.4) + 5 * math.sin(x / 31 - t));
    }
    surface
      ..lineTo(w, 0)
      ..close();
    canvas.drawPath(surface, Paint()..color = Colors.white.withValues(alpha: 0.35));

    // Sun rays from the surface, swaying slowly.
    for (var i = 0; i < 6; i++) {
      final x0 = w * (0.08 + i * 0.17) + 30 * math.sin(t * 0.3 + i);
      final spread = 60 + 25 * (i % 3);
      final ray = Path()
        ..moveTo(x0 - 18, 0)
        ..lineTo(x0 + 18, 0)
        ..lineTo(x0 + spread + 140, h * 0.8)
        ..lineTo(x0 - spread + 140, h * 0.8)
        ..close();
      canvas.drawPath(
          ray,
          Paint()
            ..shader = ui.Gradient.linear(Offset(x0, 0), Offset(x0 + 140, h * 0.8), [
              Colors.white.withValues(alpha: 0.14 + 0.05 * math.sin(t * 0.7 + i * 2)),
              Colors.white.withValues(alpha: 0),
            ]));
    }

    // Far reef: hazy silhouettes in two layers, fading into the blue.
    for (final (layer, base, amp, alpha) in [(0, 0.6, 70.0, 0.22), (1, 0.63, 50.0, 0.32)]) {
      final reef = Path()..moveTo(0, h * 0.75);
      final rnd = math.Random(spec.seed + layer * 17);
      var x = 0.0;
      while (x <= w) {
        final hump = 30 + rnd.nextDouble() * 90;
        final top = h * base - amp * (0.3 + rnd.nextDouble());
        reef.quadraticBezierTo(x + hump / 2, top, x + hump, h * base - amp * 0.2 * rnd.nextDouble());
        // now and then a coral tree or fan sticks up
        if (rnd.nextDouble() < 0.35) {
          final cx = x + hump / 2, ch = 40 + rnd.nextDouble() * 70;
          reef.moveTo(cx, top + 10);
          reef.lineTo(cx - 3, top - ch * 0.6);
          reef.lineTo(cx - 18, top - ch);
          reef.lineTo(cx, top - ch * 0.7);
          reef.lineTo(cx + 16, top - ch * 0.95);
          reef.lineTo(cx + 3, top - ch * 0.5);
          reef.lineTo(cx + 4, top + 10);
          reef.moveTo(x + hump, h * base);
        }
        x += hump;
      }
      reef
        ..lineTo(w, h * 0.75)
        ..close();
      canvas.drawPath(reef, Paint()..color = Color.lerp(_bottom, _top, 0.35)!.withValues(alpha: alpha));
    }

    // Marine snow drifting down, and bubble columns rising from the reef.
    for (final (i, (x0, y0, s)) in Motion.scatter(spec.seed + 21, 70).indexed) {
      final y = ((y0 + t * (0.004 + s * 0.006)) % 1.0) * h * _floorY;
      final x = x0 * w + 8 * math.sin(t * 0.5 + i);
      canvas.drawCircle(Offset(x, y), 0.8 + s * 1.6, Paint()..color = Colors.white.withValues(alpha: 0.18 + s * 0.2));
    }
    for (final bx in [0.11, 0.47, 0.83]) {
      for (var k = 0; k < 7; k++) {
        final q = ((t * 0.12 + k / 7 + bx) % 1.0);
        final o = Offset(bx * w + 6 * math.sin(t * 2 + k * 1.3), h * (_floorY - 0.02) * (1 - q));
        final r = 2.5 + 3.5 * q;
        canvas.drawCircle(o, r,
            Paint()
              ..color = Colors.white.withValues(alpha: 0.35 * (1 - q * 0.6))
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.4);
        canvas.drawCircle(o - Offset(r * 0.3, r * 0.3), r * 0.25, Paint()..color = Colors.white.withValues(alpha: 0.5 * (1 - q)));
      }
    }

    // Sand.
    final sand = Path()..moveTo(0, h);
    for (var x = 0.0; x <= w; x += 25) {
      sand.lineTo(x, h * _floorY + 14 * math.sin(x / 120) + 8 * math.sin(x / 47 + 1));
    }
    sand
      ..lineTo(w, h)
      ..close();
    canvas.drawPath(
        sand,
        Paint()
          ..shader = ui.Gradient.linear(Offset(0, h * _floorY), Offset(0, h), [_sand, _sandDark]));
    for (final (x, y, s) in Motion.scatter(spec.seed + 7, 60)) {
      canvas.drawCircle(Offset(x * w, h * (_floorY + 0.03 + y * 0.2)), 1.5 + s * 2.5,
          Paint()..color = _sandDark.withValues(alpha: 0.6));
    }

    // Ripples the current left in the sand.
    final ripple = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = _sandDark.withValues(alpha: 0.5);
    for (var row = 0; row < 9; row++) {
      final y0 = h * (_floorY + 0.05 + row * 0.035);
      final path = Path()..moveTo(0, y0);
      for (var x = 0.0; x <= w; x += 12) {
        path.lineTo(x, y0 + 4 * math.sin(x / (38 + row * 4) + row * 1.7) + 3 * math.sin(x / 140 + row));
      }
      canvas.drawPath(path, ripple);
    }

    // Caustics: a shifting net of sunlight on the sand.
    final glow = Paint()
      ..color = Colors.white.withValues(alpha: 0.22)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.5);
    for (final (i, (x, y, s)) in Motion.scatter(spec.seed + 13, 70).indexed) {
      final c = Offset(x * w + 10 * math.sin(t * 0.8 + i), h * (_floorY + 0.02 + y * 0.3) + 4 * math.cos(t * 0.6 + i));
      final r = 14 + s * 22;
      canvas.drawOval(Rect.fromCenter(center: c, width: r * 2, height: r * 0.7), glow);
    }

    final decos = [...spec.decorations]..sort((a, b) => a.y.compareTo(b.y));
    for (final d in decos) {
      final c = Offset(d.x * w, d.y * h);
      final r = d.size * w / 2;
      final img = d.sprite == null ? null : sprites[d.sprite];
      if (img != null) {
        if (d.type == 'kelp') {
          // Tall kelp leans with the current, pivoting at its holdfast.
          canvas.save();
          canvas.translate(c.dx, c.dy);
          canvas.transform(Matrix4.skewX(0.08 * math.sin(t * 0.9 + d.x * 9)).storage);
          canvas.translate(-c.dx, -c.dy);
          drawSprite(canvas, img, c.dx, c.dy, r * 2);
          canvas.restore();
        } else {
          drawSprite(canvas, img, c.dx, c.dy, r * 2);
        }
        continue;
      }
      switch (d.type) {
        case 'rock':
          _rockShape(canvas, c, r);
        case 'seaweed':
          _seaweed(canvas, c, r * 2, t, d.x);
        case 'anemone':
          break; // drawn with the life, so a clownfish can hide in it
        default:
          emoji.paintCentered(canvas, d.emoji ?? '•', c.dx, c.dy - r * 0.6, r * 2);
      }
    }
  }

  void _rockShape(Canvas canvas, Offset c, double r) {
    final rock = Path()
      ..moveTo(c.dx - r, c.dy)
      ..quadraticBezierTo(c.dx - r * 0.95, c.dy - r * 0.75, c.dx - r * 0.3, c.dy - r * 0.85)
      ..quadraticBezierTo(c.dx + r * 0.2, c.dy - r * 1.05, c.dx + r * 0.7, c.dy - r * 0.6)
      ..quadraticBezierTo(c.dx + r * 1.05, c.dy - r * 0.3, c.dx + r, c.dy)
      ..close();
    canvas.drawPath(
        rock,
        Paint()
          ..shader = ui.Gradient.linear(c - Offset(0, r), c,
              [Color.lerp(_rock, Colors.white, 0.25)!, _rock]));
  }

  void _seaweed(Canvas canvas, Offset base, double height, double t, double seed) {
    for (var s = 0; s < 3; s++) {
      final path = Path()..moveTo(base.dx + s * 10 - 10, base.dy);
      const n = 8;
      for (var i = 1; i <= n; i++) {
        final k = i / n;
        final sway = math.sin(t * 1.3 + k * 2.5 + seed * 7 + s) * 18 * k;
        path.lineTo(base.dx + s * 10 - 10 + sway, base.dy - height * k * (0.75 + 0.12 * s));
      }
      canvas.drawPath(
          path,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 9 - s * 2
            ..strokeCap = StrokeCap.round
            ..color = Color.lerp(const Color(0xFF2E8B57), const Color(0xFF6CCB5F), s / 3)!);
    }
  }

  // ------------------------------------------------------------------ life

  void _anemone(Canvas canvas, Offset base, double size, double t) {
    canvas.drawOval(Rect.fromCenter(center: base, width: size * 0.7, height: size * 0.18),
        Paint()..color = const Color(0xFFB84A7A));
    for (var i = 0; i < 11; i++) {
      final k = i / 10 - 0.5;
      final sway = math.sin(t * 1.6 + i * 0.7) * size * 0.06;
      final tip = base + Offset(k * size * 0.8 + sway, -size * (0.45 + 0.1 * math.cos(i * 1.3)));
      canvas.drawPath(
          Path()
            ..moveTo(base.dx + k * size * 0.5, base.dy)
            ..quadraticBezierTo(base.dx + k * size * 0.7, base.dy - size * 0.25, tip.dx, tip.dy),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = size * 0.07
            ..strokeCap = StrokeCap.round
            ..color = Color.lerp(const Color(0xFFFF7FB0), const Color(0xFFFFB86B), (i % 3) / 2)!);
      canvas.drawCircle(tip, size * 0.04, Paint()..color = const Color(0xFFFFE0EC));
    }
  }

  void _paintLife(Canvas canvas, SceneFrame f) {
    final t = f.animate ? f.t : 0.0;
    final actors = actorsAt(f);
    final ambient = ambientPoses(f);
    bool hiding(AmbientPose a) => a.spec.motion == 'nest' && a.act != AmbientAct.swim;

    // Far layer first, behind the level creatures.
    for (final a in ambient) {
      if (a.layer == 0) paintAmbient(canvas, a, f);
    }

    for (final a in actors) {
      final p = plotOf(a);
      if (p.status == PlotStatus.wilted && a.index == 0) _murk(canvas, pos(a), radius(a), t);
    }
    for (final a in actors) {
      if (!a.visible) continue;
      final p = plotOf(a);
      canvas.save();
      popAround(canvas, f, p.level.id, pos(a));
      _creature(canvas, a, p, t, f);
      canvas.restore();
    }

    // A clownfish at home sits inside its anemone; the rest swim in front.
    for (final a in ambient) {
      if (a.layer > 0 && hiding(a)) paintAmbient(canvas, a, f);
    }
    for (final d in spec.decorations) {
      if (d.type == 'anemone') _anemone(canvas, Offset(d.x * w, d.y * h), d.size * w, t);
    }
    for (final layer in [1, 2]) {
      for (final a in ambient) {
        if (a.layer == layer && !hiding(a)) paintAmbient(canvas, a, f);
      }
    }

    if (f.animate) {
      final ring = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = Colors.white.withValues(alpha: 0.55);
      for (var i = 0; i < FreeSceneRules.bubbleCount; i++) {
        final (x, y) = Motion.bubble(i, t, spec.seed);
        canvas.drawCircle(Offset(x * w, y * h), 4 + (i % 3) * 3, ring);
      }
    }

    // Break: night water with glowing plankton.
    final e = f.evening.value;
    if (e > 0.001) {
      canvas.drawRect(Offset.zero & size,
          Paint()..color = const Color(0xFF00122B).withValues(alpha: 0.6 * e));
      for (final (x, y, s) in Motion.scatter(spec.seed + 77, 45)) {
        final tw = 0.5 + 0.5 * math.sin(t * (1 + s * 2) + x * 20);
        final c = Offset(x * w, y * h * 0.95);
        final col = s > 0.5 ? const Color(0xFF6FFFE9) : const Color(0xFF9CFF7A);
        canvas.drawCircle(c, 10 + s * 8,
            Paint()..shader = ui.Gradient.radial(c, 10 + s * 8, [col.withValues(alpha: 0.5 * e * tw), col.withValues(alpha: 0)]));
        canvas.drawCircle(c, 2 + s * 1.5, Paint()..color = col.withValues(alpha: e * (0.4 + 0.6 * tw)));
      }
    }
    // Jellyfish shine through the dark.
    paintAmbientGlow(canvas, ambient, f);

    for (final a in actors) {
      final p = plotOf(a);
      if (p.status == PlotStatus.locked) lockLabel(canvas, a);
      starBadge(canvas, a, p);
    }
    celebration(canvas, f, actors);
  }


  void _creature(Canvas canvas, Actor a, PlotView p, double t, SceneFrame f) {
    final c = pos(a);
    final r = radius(a);
    final place = p.level.place!;

    switch (p.status) {
      case PlotStatus.locked:
        paintGhost(canvas, Rect.fromCircle(center: c, radius: r * 2.5), () => _body(canvas, p, c, r, t, f));
      case PlotStatus.empty:
        canvas.saveLayer(null, Paint()..color = Colors.black.withValues(alpha: 0.4));
        _egg(canvas, c, r, 0);
        canvas.restore();
        if (p.isSelected) {
          canvas.drawCircle(
              c,
              r * (1.1 + 0.06 * math.sin(t * 2)),
              Paint()
                ..style = PaintingStyle.stroke
                ..strokeWidth = 3
                ..color = Colors.white.withValues(alpha: 0.75));
        }
      case PlotStatus.construction:
        if (p.isRebuilding) {
          _body(canvas, p, c, r, t, f, wiggle: true);
          _sparkles(canvas, c, r, t);
          break;
        }
        switch (p.stage!) {
          case BuildStage.foundation:
            final img = sprite(p, '_foundation');
            img != null ? drawSpriteCentered(canvas, img, c.dx, c.dy, r * 1.2) : _egg(canvas, c, r, t);
          case BuildStage.half:
            final img = sprite(p, '_half');
            if (img != null) {
              drawSpriteCentered(canvas, img, c.dx, c.dy, r * 1.2);
            } else {
              canvas.save();
              canvas.translate(c.dx, c.dy);
              canvas.scale(0.5, 0.5);
              canvas.translate(-c.dx, -c.dy);
              _body(canvas, p, c, r, t, f, wiggle: true);
              canvas.restore();
            }
          case BuildStage.full:
            _body(canvas, p, c, r, t, f, wiggle: true);
        }
      case PlotStatus.built:
        if (!a.free && f.animate && place.motion != 'home') {
          // Not moving on its own (octopus on its rock): breathe a little.
          _body(canvas, p, c + Offset(0, 4 * math.sin(t * 1.2)), r, t, f, facing: a.facing);
        } else {
          _body(canvas, p, c, r, t, f, facing: a.facing, trail: place.motion == 'dash');
        }
      case PlotStatus.wilted:
        final img = sprite(p, '_wilted');
        if (img != null) {
          drawSpriteCentered(canvas, img, c.dx, c.dy, r * 2);
        } else {
          // Pale and hiding.
          canvas.saveLayer(
              null,
              Paint()
                ..colorFilter = grayscale
                ..color = Colors.black.withValues(alpha: 0.5));
          canvas.translate(c.dx, c.dy);
          canvas.scale(0.8, 0.8);
          canvas.translate(-c.dx, -c.dy);
          _body(canvas, p, c, r, t, f);
          canvas.restore();
        }
    }
  }

  /// The creature itself: sprite or emoji, facing its way, with the
  /// puffer's inflate-on-tap and the octopus's colour shifts.
  void _body(Canvas canvas, PlotView p, Offset c, double r, double t, SceneFrame f,
      {double facing = -1, bool wiggle = false, bool trail = false}) {
    final kind = p.level.sprite ?? '';
    var scale = 1.0;
    final tap = f.lastTap.value;
    if (kind == 'blowfish' && tap != null && tap.levelId == p.level.id) {
      final k = (t - tap.at) / 1.6;
      if (k >= 0 && k <= 1) scale = 1 + 0.5 * math.sin(math.pi * k);
    }
    if (trail) {
      for (var i = 1; i <= 5; i++) {
        canvas.drawCircle(c + Offset(-facing * r * (0.9 + i * 0.35), math.sin(t * 6 + i) * 6),
            3.0 + i, Paint()..color = Colors.white.withValues(alpha: 0.5 - i * 0.08));
      }
    }
    canvas.save();
    canvas.translate(c.dx, c.dy);
    if (wiggle) canvas.rotate(0.12 * math.sin(t * 4));
    // Emoji and side-view sprites face left; mirror when swimming right.
    canvas.scale(facing > 0 ? -scale : scale, scale);
    final img = sprite(p);
    final octopus = kind == 'octopus';
    if (octopus) {
      canvas.saveLayer(null, Paint()..colorFilter = hueRotate(Motion.spin(t, p.level.place!.period) / (2 * math.pi)));
    }
    final strip = f.animate && !octopus ? sprite(p, '_swim') : null;
    if (strip != null) {
      // Four swimming frames side by side.
      final fw = strip.width / 4;
      final frame = (t * 7 + p.level.order).floor() % 4;
      final w = r * 2, h = w * strip.height / fw;
      canvas.drawImageRect(strip, Rect.fromLTWH(fw * frame, 0, fw, strip.height.toDouble()),
          Rect.fromCenter(center: Offset.zero, width: w, height: h), Paint()..filterQuality = FilterQuality.medium);
    } else if (img != null) {
      drawSpriteCentered(canvas, img, 0, 0, r * 2);
    } else {
      emoji.paintCentered(canvas, p.level.emoji, 0, 0, r * 1.8);
    }
    if (octopus) canvas.restore();
    canvas.restore();
  }

  void _egg(Canvas canvas, Offset c, double r, double t) {
    final o = c + Offset(0, 2 * math.sin(t * 3));
    final egg = Rect.fromCenter(center: o, width: r * 0.8, height: r);
    canvas.drawOval(
        egg,
        Paint()
          ..shader = ui.Gradient.radial(o - Offset(r * 0.15, r * 0.2), r * 0.7,
              [const Color(0xFFFFF6E0), const Color(0xFFF2C9A0)]));
    for (final (x, y, s) in Motion.scatter(3, 4)) {
      canvas.drawCircle(o + Offset((x - 0.5) * r * 0.5, (y - 0.5) * r * 0.6), 2 + s * 3,
          Paint()..color = const Color(0xFFE39B6E).withValues(alpha: 0.7));
    }
  }


  void _murk(Canvas canvas, Offset c, double r, double t) {
    canvas.drawCircle(
        c,
        r * 2.4,
        Paint()
          ..shader = ui.Gradient.radial(c, r * 2.4, [
            const Color(0xFF6B6A3A).withValues(alpha: 0.55),
            const Color(0xFF6B6A3A).withValues(alpha: 0),
          ]));
    for (final (x, y, s) in Motion.scatter(c.dx.round(), 10)) {
      final d = Offset((x - 0.5) * r * 3, (y - 0.5) * r * 2 + math.sin(t + s * 6) * 6);
      canvas.drawCircle(c + d, 3 + s * 4, Paint()..color = const Color(0xFF55532C).withValues(alpha: 0.4));
    }
  }

  void _sparkles(Canvas canvas, Offset c, double r, double t) {
    for (var i = 0; i < 6; i++) {
      final a = t * 1.5 + i * math.pi / 3;
      canvas.drawCircle(c + Offset(math.cos(a), math.sin(a)) * r * 1.1, 3,
          Paint()..color = Colors.white.withValues(alpha: 0.8));
    }
  }
}

/// Edge ripple and caustics over the whole viewport (a fragment shader;
/// a light painted fallback where shaders are unavailable).
class WaterEdgeOverlay extends StatefulWidget {
  const WaterEdgeOverlay({super.key, required this.frame});
  final SceneFrame frame;

  @override
  State<WaterEdgeOverlay> createState() => _WaterEdgeOverlayState();
}

class _WaterEdgeOverlayState extends State<WaterEdgeOverlay> {
  static Future<ui.FragmentProgram?>? _program;
  ui.FragmentShader? _shader;

  @override
  void initState() {
    super.initState();
    _program ??= ui.FragmentProgram.fromAsset('shaders/water_edge.frag')
        .then<ui.FragmentProgram?>((p) => p)
        .catchError((Object _) => null);
    unawaited(_program!.then((p) {
      if (p != null && mounted) setState(() => _shader = p.fragmentShader());
    }));
  }

  @override
  void dispose() {
    _shader?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => CustomPaint(
        size: Size.infinite,
        painter: _WaterEdgePainter(
          shader: _shader,
          clock: widget.frame.clock,
          evening: widget.frame.evening,
          animate: widget.frame.animate,
        ),
      );
}

class _WaterEdgePainter extends CustomPainter {
  _WaterEdgePainter({
    required this.shader,
    required this.clock,
    required this.evening,
    required this.animate,
  }) : super(repaint: Listenable.merge([if (animate) clock, evening]));

  final ui.FragmentShader? shader;
  final ValueListenable<double> clock;
  final Animation<double> evening;
  final bool animate;

  @override
  void paint(Canvas canvas, Size size) {
    final t = animate ? clock.value : 0.0;
    final s = shader;
    if (s != null) {
      s
        ..setFloat(0, size.width)
        ..setFloat(1, size.height)
        ..setFloat(2, t)
        ..setFloat(3, evening.value);
      canvas.drawRect(Offset.zero & size, Paint()..shader = s);
      return;
    }
    // Fallback: a few soft wavy lines along the edges.
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = Colors.white.withValues(alpha: 0.18);
    for (final inset in [6.0, 14.0]) {
      final path = Path()..moveTo(inset, 0);
      for (var y = 0.0; y <= size.height; y += 16) {
        path.lineTo(inset + 4 * math.sin(y / 30 + t * 1.5), y);
      }
      canvas.drawPath(path, p);
      final right = Path()..moveTo(size.width - inset, 0);
      for (var y = 0.0; y <= size.height; y += 16) {
        right.lineTo(size.width - inset + 4 * math.sin(y / 30 - t * 1.5), y);
      }
      canvas.drawPath(right, p);
    }
  }

  @override
  bool shouldRepaint(_WaterEdgePainter old) => old.shader != shader || old.animate != animate;
}
