import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../../../catalog/domain/catalog.dart';
import '../../domain/ambient.dart';
import '../../domain/free_scene.dart';
import '../../domain/motion.dart';
import '../../domain/world_scene.dart';
import 'free_renderer.dart';
import 'scene_kit.dart';
import 'scene_renderer.dart';

/// An open-range zoo at sunset: soft hills and drifting clouds;
/// habitats split by a stream, rocks and plants (no fences); visitor paths
/// with wooden bridges. Animals roam their habitat (see domain/park.dart)
/// and each has a small act of its own. Ambient life (ducks, a peacock,
/// squirrels, birds, butterflies, a turtle, the keeper) lives around them
/// (see domain/ambient.dart). Night brings fireflies and lanterns.
class ParkRenderer extends FreeRenderer {
  ParkRenderer({
    required super.scene,
    required super.sprites,
    required super.emoji,
    required super.labels,
  });

  /// The still ground (grass, habitats, stream, paths) is recorded once.
  static final _ground = <String, ui.Picture>{};

  Color c(String name, int fallback) => color(name, Color(fallback));

  @override
  List<Color> get backdrop => [c('skyTop', 0xFF6B4C9A), c('grass', 0xFF8CC46A)];

  /// Start on the savanna, a little zoomed in.
  @override
  double get initialZoom => 1.15;

  @override
  (double, double) get focus => (0.46, 0.47);

  @override
  CustomPainter background(SceneFrame f) =>
      FnPainter((cv, s) => _paintBackground(cv, f), key: paintKey, repaint: f.animate ? f.clock : null);

  @override
  CustomPainter foreground(SceneFrame f) =>
      FnPainter((cv, s) => _paintLife(cv, f), key: paintKey, repaint: f.repaint);

  Offset p(Pt q) => Offset(q.$1 * w, q.$2 * h);



  // ------------------------------------------------------------- background

  void _paintBackground(Canvas canvas, SceneFrame f) {
    final t = f.animate ? f.t : 0.0;
    // Sunset sky.
    canvas.drawRect(
        Rect.fromLTWH(0, 0, w, h * 0.3),
        Paint()
          ..shader = ui.Gradient.linear(Offset.zero, Offset(0, h * 0.3),
              [c('skyTop', 0xFF6B4C9A), c('skyMid', 0xFFF08A6C), c('skyLow', 0xFFFFD39B)], [0, 0.55, 1]));
    final sun = Offset(w * 0.78, h * 0.2);
    canvas.drawCircle(sun, h * 0.12,
        Paint()..shader = ui.Gradient.radial(sun, h * 0.12, [const Color(0xAAFFF1C1), const Color(0x00FFD39B)]));
    canvas.drawCircle(sun, h * 0.035, Paint()..color = const Color(0xFFFFE6A8));

    // Clouds and birds drift by.
    for (final (i, (x0, y0, s)) in Motion.scatter(spec.seed + 3, 4).indexed) {
      final x = ((x0 + Motion.drift(t, 0.004 + s * 0.004)) % 1.2 - 0.1) * w;
      _cloud(canvas, Offset(x, h * (0.05 + y0 * 0.12)), 60 + s * 60, i);
    }
    canvas.drawPicture(_ground[scene.theme.id] ??= _recordGround());

    // Glints on the water.
    if (f.animate) {
      for (final r in spec.regions.where((r) => r.type == 'pond' || r.type == 'waterhole')) {
        for (var i = 0; i < 4; i++) {
          final a = (math.sin(t * 2 + i * 1.7) + 1) / 2;
          canvas.drawOval(
              Rect.fromCenter(
                  center: p((r.x + (i - 1.5) * r.rx * 0.35, r.y + math.sin(i * 2.0) * r.ry * 0.3)),
                  width: 24,
                  height: 6),
              Paint()..color = Colors.white.withValues(alpha: 0.15 + 0.45 * a));
        }
      }
      // Bamboo sways a little.
      for (final r in spec.regions.where((r) => r.type == 'bamboo')) {
        _bamboo(canvas, r, t);
      }
    } else {
      for (final r in spec.regions.where((r) => r.type == 'bamboo')) {
        _bamboo(canvas, r, 0);
      }
    }
  }

  void _cloud(Canvas canvas, Offset c0, double r, int i) {
    final paint = Paint()..color = Colors.white.withValues(alpha: 0.75);
    for (final (dx, dy, k) in [(-0.6, 0.1, 0.55), (0.0, -0.15, 0.75), (0.6, 0.1, 0.5), (0.25, 0.2, 0.5)]) {
      canvas.drawCircle(c0 + Offset(dx * r, dy * r), r * k * 0.6, paint);
    }
  }

  ui.Picture _recordGround() {
    final rec = ui.PictureRecorder();
    final canvas = Canvas(rec);
    // Hills, far and near.
    void hills(double base, double amp, Color col, int seed) {
      final path = Path()..moveTo(0, h);
      final r = math.Random(seed);
      final f1 = 2 + r.nextDouble() * 2, ph = r.nextDouble() * 6;
      for (var x = 0.0; x <= w; x += 20) {
        path.lineTo(x, h * base - amp * (0.6 + 0.4 * math.sin(x / w * math.pi * f1 + ph)));
      }
      path
        ..lineTo(w, h)
        ..close();
      canvas.drawPath(path, Paint()..color = col);
    }

    hills(0.25, 40, c('hillsFar', 0xFFB8A6C8), spec.seed);
    hills(0.27, 30, c('hills', 0xFF8FAE7A), spec.seed + 1);

    // Meadow.
    final top = h * 0.26;
    canvas.drawRect(
        Rect.fromLTWH(0, top, w, h - top),
        Paint()
          ..shader = ui.Gradient.linear(Offset(0, top), Offset(0, h),
              [c('grass', 0xFF8CC46A), c('grassDark', 0xFF77B058)]));
    for (final (x, y, s) in Motion.scatter(spec.seed + 9, 260)) {
      final o = Offset(x * w, top + y * (h - top));
      canvas.drawLine(o, o + Offset(-2 + s * 4, -6 - s * 6),
          Paint()
            ..color = c('grassDark', 0xFF77B058).withValues(alpha: 0.6)
            ..strokeWidth = 2);
    }

    for (final r in spec.regions) {
      _habitat(canvas, r);
    }
    for (final r in spec.regions.where(_fenced)) {
      _fence(canvas, r, back: true);
    }

    // Visitor paths, the stream, bridges.
    final pathPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 26
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = c('path', 0xFFE3C88F);
    for (final line in spec.paths) {
      canvas.drawPath(_smooth(line), pathPaint);
    }
    if (spec.river.length > 1) {
      final river = _smooth(spec.river);
      canvas.drawPath(
          river,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 44
            ..strokeCap = StrokeCap.round
            ..color = Color.lerp(c('water', 0xFF69C3E0), Colors.black, 0.12)!);
      canvas.drawPath(
          river,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 34
            ..strokeCap = StrokeCap.round
            ..color = c('water', 0xFF69C3E0));
    }
    for (final b in spec.bridges) {
      final o = p(b);
      canvas.save();
      canvas.translate(o.dx, o.dy);
      canvas.rotate(-0.5);
      canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(-40, -16, 80, 32), const Radius.circular(6)),
          Paint()..color = const Color(0xFF9C6B3C));
      for (var i = -3; i <= 3; i++) {
        canvas.drawLine(Offset(i * 11.0, -16), Offset(i * 11.0, 16),
            Paint()
              ..color = const Color(0xFF7A522C)
              ..strokeWidth = 2);
      }
      canvas.restore();
    }
    for (final l in sprites['lamp'] == null ? spec.lanterns : const <Pt>[]) {
      final o = p(l);
      canvas.drawLine(o, o - const Offset(0, 34),
          Paint()
            ..color = const Color(0xFF4A3B2C)
            ..strokeWidth = 4);
      canvas.drawRRect(
          RRect.fromRectAndRadius(Rect.fromCenter(center: o - const Offset(0, 40), width: 14, height: 16),
              const Radius.circular(3)),
          Paint()..color = const Color(0xFFFFE3A3));
    }
    return rec.endRecording();
  }

  Path _smooth(List<Pt> pts) {
    final path = Path()..moveTo(p(pts.first).dx, p(pts.first).dy);
    for (var i = 1; i < pts.length; i++) {
      final a = p(pts[i - 1]), b = p(pts[i]);
      final mid = (a + b) / 2;
      path.quadraticBezierTo(a.dx, a.dy, mid.dx, mid.dy);
    }
    path.lineTo(p(pts.last).dx, p(pts.last).dy);
    return path;
  }

  void _habitat(Canvas canvas, FreeRegion r) {
    final rnd = math.Random(r.id.hashCode);
    switch (r.type) {
      case 'savanna':
        _soft(canvas, r, const Color(0xFFE8CF7E), const Color(0xFFCFAE58));
        // worn dirt patches where the animals walk
        for (var i = 0; i < 6; i++) {
          final o = p((r.x + (rnd.nextDouble() - 0.5) * r.rx * 1.2, r.y + (rnd.nextDouble() - 0.5) * r.ry * 1.1));
          canvas.drawOval(Rect.fromCenter(center: o, width: 40 + rnd.nextDouble() * 50, height: 14 + rnd.nextDouble() * 12),
              Paint()..color = const Color(0xFFC79F55).withValues(alpha: 0.22));
        }
        for (var i = 0; i < 40; i++) {
          final a = rnd.nextDouble() * math.pi * 2, d = math.sqrt(rnd.nextDouble()) * 0.9;
          final o = p((r.x + math.cos(a) * r.rx * d, r.y + math.sin(a) * r.ry * d));
          canvas.drawLine(o, o + const Offset(3, -10),
              Paint()
                ..color = const Color(0xFFC9A54A)
                ..strokeWidth = 2);
        }
      case 'pond':
      case 'waterhole':
        // sandy shore, deep water toward the middle, pebbles and reeds
        canvas.drawPath(_blob(r, 1.1), Paint()..color = const Color(0xFFDCC48F));
        final water = _blob(r, 1);
        final o = p((r.x, r.y));
        canvas.drawPath(
            water,
            Paint()
              ..shader = ui.Gradient.radial(o, r.rx * w, [
                Color.lerp(c('water', 0xFF69C3E0), const Color(0xFF1F6F99), 0.45)!,
                c('water', 0xFF69C3E0),
                Color.lerp(c('water', 0xFF69C3E0), Colors.white, 0.25)!,
              ], [0, 0.75, 1]));
        for (var i = 0; i < 14; i++) {
          final a = rnd.nextDouble() * math.pi * 2;
          final q = p((r.x + math.cos(a) * r.rx * 1.06, r.y + math.sin(a) * r.ry * 1.06));
          canvas.drawOval(Rect.fromCenter(center: q, width: 9 + rnd.nextDouble() * 8, height: 6),
              Paint()..color = const Color(0xFFA79C8C));
        }
        for (final a in [2.6, 3.0, 0.4]) {
          final q = p((r.x + math.cos(a) * r.rx * 0.98, r.y + math.sin(a) * r.ry * 0.98));
          for (var k = -2; k <= 2; k++) {
            canvas.drawLine(q + Offset(k * 3.0, 0), q + Offset(k * 5.0, -22 - (k.abs() * -4)),
                Paint()
                  ..color = const Color(0xFF5E8F3A)
                  ..strokeWidth = 2.4
                  ..strokeCap = StrokeCap.round);
          }
        }
        if (r.type == 'pond') {
          // An ice ledge for the penguins.
          final ledge = Rect.fromCenter(
              center: p((r.x - r.rx * 0.55, r.y - r.ry * 0.35)), width: r.rx * w * 0.5, height: r.ry * h * 0.45);
          canvas.drawOval(ledge, Paint()..color = const Color(0xFFEAF6FB));
        }
      case 'trees':
        _soft(canvas, r, const Color(0xFFA6D47E), const Color(0xFF86B860));
        for (final (dx, dy) in [(-0.7, -0.5), (0.65, -0.6), (0.1, -0.85), (-0.2, 0.55)]) {
          _acacia(canvas, p((r.x + dx * r.rx, r.y + dy * r.ry)));
        }
      case 'rocks':
        for (final (dx, dy, k) in [(-0.4, 0.2, 0.55), (0.35, 0.25, 0.5), (0.0, -0.1, 0.8), (0.55, -0.35, 0.4)]) {
          final o = p((r.x + dx * r.rx, r.y + dy * r.ry));
          final s = r.rx * w * k;
          final rock = Path()
            ..moveTo(o.dx - s, o.dy + s * 0.35)
            ..quadraticBezierTo(o.dx - s * 0.9, o.dy - s * 0.6, o.dx - s * 0.1, o.dy - s * 0.7)
            ..quadraticBezierTo(o.dx + s * 0.8, o.dy - s * 0.6, o.dx + s, o.dy + s * 0.35)
            ..close();
          canvas.drawPath(
              rock,
              Paint()
                ..shader = ui.Gradient.linear(o - Offset(0, s * 0.7), o + Offset(0, s * 0.35),
                    [const Color(0xFFB9AE9F), const Color(0xFF857A6C)]));
        }
      case 'bamboo':
        _soft(canvas, r, const Color(0xFF8CC468), const Color(0xFF6AA34C));
      case 'flowers':
        _soft(canvas, r, const Color(0xFFB0DC90), const Color(0xFF94C774));
        const colors = [Color(0xFFFF8FB1), Color(0xFFFFE066), Color(0xFFFFFFFF), Color(0xFFB794F6)];
        for (var i = 0; i < 36; i++) {
          final a = rnd.nextDouble() * math.pi * 2, d = math.sqrt(rnd.nextDouble()) * 0.9;
          canvas.drawCircle(p((r.x + math.cos(a) * r.rx * d, r.y + math.sin(a) * r.ry * d)), 4,
              Paint()..color = colors[i % colors.length]);
        }
    }
  }

  /// An organic outline around a region (a wobbly ellipse), so habitats
  /// do not look like stamped ovals.
  Path _blob(FreeRegion r, [double k = 1]) {
    final seed = r.id.hashCode % 100 / 10;
    final path = Path();
    for (var i = 0; i <= 64; i++) {
      final a = i / 64 * math.pi * 2;
      final wob = 1 + 0.06 * math.sin(a * 3 + seed) + 0.04 * math.sin(a * 5 + seed * 2);
      final o = p((r.x + math.cos(a) * r.rx * k * wob, r.y + math.sin(a) * r.ry * k * wob));
      i == 0 ? path.moveTo(o.dx, o.dy) : path.lineTo(o.dx, o.dy);
    }
    return path..close();
  }

  /// Ground that is lighter in the middle and darker toward a soft rim.
  void _soft(Canvas canvas, FreeRegion r, Color light, Color dark) {
    final o = p((r.x, r.y));
    canvas.drawPath(_blob(r, 1.04), Paint()..color = dark.withValues(alpha: 0.35));
    canvas.save();
    canvas.translate(o.dx, o.dy);
    canvas.scale(1, r.ry * h / (r.rx * w));
    canvas.translate(-o.dx, -o.dy);
    final g = ui.Gradient.radial(o, r.rx * w, [light, light, dark], [0, 0.55, 1]);
    canvas.restore();
    canvas.drawPath(_blob(r), Paint()..shader = g);
  }

  /// Animal habitats get a low wooden post-and-rail fence.
  bool _fenced(FreeRegion r) => const {'savanna', 'rocks', 'bamboo', 'trees'}.contains(r.type);

  /// Half a fence: the far side (drawn with the ground, behind the animals)
  /// or the near side (drawn in front of them).
  void _fence(Canvas canvas, FreeRegion r, {required bool back}) {
    const k = 1.12;
    final seed = r.id.hashCode % 100 / 10;
    Offset at(double a) {
      final wob = 1 + 0.06 * math.sin(a * 3 + seed) + 0.04 * math.sin(a * 5 + seed * 2);
      return p((r.x + math.cos(a) * r.rx * k * wob, r.y + math.sin(a) * r.ry * k * wob));
    }

    // Sides: angles in (pi, 2pi) are behind (smaller y); a gap at the
    // bottom is the keepers' gate.
    final from = back ? math.pi : 0.0, to = back ? math.pi * 2 : math.pi;
    final perimeter = (r.rx * w + r.ry * h) * math.pi;
    final n = math.max(8, (perimeter / 2 / 26).round());
    const post = 16.0;
    final wood = Paint()
      ..color = const Color(0xFF8A6038)
      ..strokeWidth = 3.2
      ..strokeCap = StrokeCap.round;
    final rail = Paint()
      ..color = const Color(0xFFA9774A)
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round;
    bool gate(double a) => !back && (a - math.pi / 2).abs() < 0.16;
    for (var i = 0; i < n; i++) {
      final a0 = from + (to - from) * i / n, a1 = from + (to - from) * (i + 1) / n;
      if (gate(a0) || gate(a1)) continue;
      final b0 = at(a0), b1 = at(a1);
      for (final hgt in [post * 0.45, post * 0.85]) {
        canvas.drawLine(b0 - Offset(0, hgt), b1 - Offset(0, hgt), rail);
      }
    }
    for (var i = 0; i <= n; i++) {
      final a = from + (to - from) * i / n;
      if (gate(a)) continue;
      final b = at(a);
      canvas.drawLine(b, b - const Offset(0, post), wood);
    }
  }

  void _acacia(Canvas canvas, Offset base) {
    canvas.drawLine(base, base - const Offset(0, 70),
        Paint()
          ..color = const Color(0xFF6B4A2E)
          ..strokeWidth = 8
          ..strokeCap = StrokeCap.round);
    canvas.drawOval(Rect.fromCenter(center: base - const Offset(0, 78), width: 120, height: 34),
        Paint()..color = const Color(0xFF5E9A3C));
    canvas.drawOval(Rect.fromCenter(center: base - const Offset(6, 86), width: 80, height: 20),
        Paint()..color = const Color(0xFF74B04E));
  }

  void _bamboo(Canvas canvas, FreeRegion r, double t) {
    final rnd = math.Random(7);
    for (var i = 0; i < 14; i++) {
      final x = r.x + (rnd.nextDouble() - 0.5) * r.rx * 1.8;
      final y = r.y + (rnd.nextDouble() - 0.6) * r.ry * 1.4;
      final base = p((x, y));
      final hgt = 90 + rnd.nextDouble() * 70;
      final sway = math.sin(t * 1.2 + i) * 6;
      final top = base + Offset(sway, -hgt);
      canvas.drawLine(base, top,
          Paint()
            ..color = const Color(0xFF6FA84A)
            ..strokeWidth = 7
            ..strokeCap = StrokeCap.round);
      for (var k = 1; k < 4; k++) {
        final o = Offset.lerp(base, top, k / 4)!;
        canvas.drawLine(o - const Offset(4, 0), o + const Offset(4, 0),
            Paint()
              ..color = const Color(0xFF4E8233)
              ..strokeWidth = 2);
      }
      canvas.drawOval(Rect.fromCenter(center: top + const Offset(8, 4), width: 22, height: 7),
          Paint()..color = const Color(0xFF8BC866));
    }
  }

  // ------------------------------------------------------------------ life

  void _paintLife(Canvas canvas, SceneFrame f) {
    final t = f.animate ? f.t : 0.0;
    final actors = actorsAt(f);

    void deco(FreeDecoration d) {
      final img = d.sprite == null ? null : sprites[d.sprite];
      if (img != null) {
        // Sits on the point the emoji was centred on, a touch lower.
        drawSprite(canvas, img, d.x * w, d.y * h + d.size * w * 0.45, d.size * w);
      } else {
        emoji.paintCentered(canvas, d.emoji ?? '•', d.x * w, d.y * h, d.size * w);
      }
    }

    final lamp = sprites['lamp'];

    // Animals and ambient life together, back to front; birds in flight
    // pass over everything.
    final drawn = <(double, void Function())>[
      // Plants and visitor props stand in depth order with the animals.
      for (final d in spec.decorations) (d.y + d.size * 0.45 * w / h, () => deco(d)),
      if (lamp != null)
        for (final l in spec.lanterns) (l.$2, () => drawSprite(canvas, lamp, l.$1 * w, l.$2 * h, w * 0.02)),
      for (final r in spec.regions.where(_fenced)) (r.y + r.ry * 1.12, () => _fence(canvas, r, back: false)),
      for (final a in actors)
        (a.y + a.size * 0.3, () {
          final plot = plotOf(a);
          canvas.save();
          popAround(canvas, f, plot.level.id, pos(a));
          _animal(canvas, a, plot, t, f);
          canvas.restore();
        }),
      for (final a in ambientPoses(f))
        if (a.visible)
          (a.act == AmbientAct.fly ? double.infinity : a.y, () => paintAmbient(canvas, a, f)),
    ]..sort((a, b) => a.$1.compareTo(b.$1));
    for (final d in drawn) {
      d.$2();
    }

    // Night: fireflies and lantern light.
    final e = f.evening.value;
    if (e > 0.001) {
      canvas.drawRect(Offset.zero & size, Paint()..color = const Color(0xFF14123A).withValues(alpha: 0.55 * e));
      for (final l in spec.lanterns) {
        final o = p(l) - const Offset(0, 40);
        canvas.drawCircle(o, 60,
            Paint()..shader = ui.Gradient.radial(o, 60, [const Color(0xFFFFD27A).withValues(alpha: 0.55 * e), const Color(0x00FFD27A)]));
        canvas.drawCircle(o, 6, Paint()..color = const Color(0xFFFFE9B0).withValues(alpha: e));
      }
      for (final (i, (x0, y0, s)) in Motion.scatter(spec.seed + 31, 30).indexed) {
        final x = x0 + 0.01 * math.sin(t * (0.6 + s) + i);
        final y = 0.3 + y0 * 0.45 + 0.01 * math.cos(t * (0.8 + s) + i * 2);
        final blink = 0.5 + 0.5 * math.sin(t * (2 + s * 3) + i);
        final o = p((x, y));
        canvas.drawCircle(o, 9,
            Paint()..shader = ui.Gradient.radial(o, 9, [const Color(0xFFE8FF8A).withValues(alpha: 0.6 * e * blink), const Color(0x00E8FF8A)]));
        canvas.drawCircle(o, 2.2, Paint()..color = const Color(0xFFF4FFB0).withValues(alpha: e * blink));
      }
    }

    for (final a in actors) {
      final plot = plotOf(a);
      if (plot.status == PlotStatus.locked) lockLabel(canvas, a);
      starBadge(canvas, a, plot);
    }
    celebration(canvas, f, actors);
  }

  void _animal(Canvas canvas, Actor a, PlotView plot, double t, SceneFrame f) {
    final o = pos(a);
    final r = radius(a);
    final kind = plot.level.sprite ?? '';
    final img = sprite(plot);

    switch (plot.status) {
      case PlotStatus.locked:
        paintGhost(canvas, Rect.fromCircle(center: o, radius: r * 2), () {
          if (img != null) {
            drawSpriteCentered(canvas, img, o.dx, o.dy, r * 2);
          } else {
            emoji.paintCentered(canvas, plot.level.emoji, o.dx, o.dy, r * 1.8);
          }
        });
        return;
      case PlotStatus.empty:
        emoji.paintCentered(canvas, '🪧', o.dx, o.dy, 40);
        if (plot.isSelected) {
          canvas.drawCircle(o, 34 + 3 * math.sin(t * 2),
              Paint()
                ..style = PaintingStyle.stroke
                ..strokeWidth = 3
                ..color = Colors.white.withValues(alpha: 0.8));
        }
        return;
      case PlotStatus.construction:
        // A youngster arrives and grows with the session.
        final k = plot.isRebuilding
            ? 1.0
            : switch (plot.stage!) {
                BuildStage.foundation => 0.45,
                BuildStage.half => 0.7,
                BuildStage.full => 1.0,
              };
        _body(canvas, plot, img, o, r * k, facing: -1, bob: f.animate ? math.sin(t * 3).abs() * 4 : 0);
        for (var i = 0; i < 5; i++) {
          final ang = t * 1.4 + i * 1.25;
          canvas.drawCircle(o + Offset(math.cos(ang), math.sin(ang) * 0.6) * r * 1.2, 3,
              Paint()..color = const Color(0xFFFFF3B0));
        }
        return;
      case PlotStatus.wilted:
        _shade(canvas, o, r);
        _sleeping(canvas, plot, img, o, r, t, gray: true);
        return;
      case PlotStatus.built:
        break;
    }

    // Built: act out the current state.
    final state = a.state ?? AnimalState.idle;
    final tap = f.lastTap.value;
    var jump = 0.0;
    if (tap != null && tap.levelId == plot.level.id) {
      final k = (t - tap.at) / 0.6;
      if (k >= 0 && k <= 1) jump = math.sin(math.pi * k) * r * 0.9;
    }
    switch (state) {
      case AnimalState.sleep:
        _sleeping(canvas, plot, img, o - Offset(0, jump), r, t);
      case AnimalState.walk:
        // Legs step through the rendered walk cycle; the penguin waddles
        // side to side and the rabbit hops.
        final strip = f.animate ? sprite(plot, '_walk') : null;
        final step = strip != null ? (t * 7 + a.index).floor() % 4 : 0;
        // The body rises softly once per footfall, in time with the frames,
        // instead of bouncing; rabbits still hop, penguins still waddle.
        final gait = t * 7 * math.pi / 2 + a.index;
        final hop = switch (kind) {
          'rabbit' => math.pow(math.sin(t * 6 + a.index).abs(), 2) * 6,
          'penguin' => math.sin(gait).abs() * 1.2,
          _ => math.sin(gait).abs() * (strip != null ? 0.6 : 1.2),
        };
        final waddle = kind == 'penguin'
            ? 0.1 * math.sin(gait / 2)
            : (strip != null ? 0.008 : 0.02) * math.sin(gait / 2);
        _body(canvas, plot, img, o, r, facing: a.facing, bob: hop + jump, tilt: waddle, strip: strip, frame: step);
      case AnimalState.eat when kind == 'giraffe':
        // Reaches up into a branch and nibbles: small tugs of the head.
        final tug = 0.04 * math.sin(t * 5).abs();
        _body(canvas, plot, img, o, r, facing: a.facing, tilt: tug * a.facing, bob: jump);
        _eatEffect(canvas, kind, o, r, a.facing, t);
      case AnimalState.eat:
        _body(canvas, plot, img, o, r, facing: a.facing, tilt: -0.18 * a.facing, bob: jump);
        _eatEffect(canvas, kind, o, r, a.facing, t);
      case AnimalState.special:
        _special(canvas, kind, plot, img, a, o, r, t, jump);
      case AnimalState.idle:
        final breathe = 1 + 0.02 * math.sin(t * 2 + a.index);
        _body(canvas, plot, img, o, r * breathe, facing: a.facing, bob: jump);
    }
  }

  void _body(Canvas canvas, PlotView plot, ui.Image? img, Offset o, double r,
      {double facing = -1, double bob = 0, double tilt = 0, Paint? layer, ui.Image? strip, int frame = 0}) {
    // A soft shadow keeps feet on the ground.
    canvas.drawOval(Rect.fromCenter(center: o + Offset(0, r * 0.75), width: r * 1.5, height: r * 0.35),
        Paint()..color = Colors.black.withValues(alpha: 0.18));
    canvas.save();
    canvas.translate(o.dx, o.dy - bob);
    if (tilt != 0) canvas.rotate(tilt);
    // Emoji and side-view art face left; mirror when heading right.
    if (facing > 0) canvas.scale(-1, 1);
    if (strip != null) {
      // Four walk frames side by side, each the size of the still.
      final fw = strip.width / 4;
      final w = r * 2, h = w * strip.height / fw;
      canvas.drawImageRect(strip, Rect.fromLTWH(fw * frame, 0, fw, strip.height.toDouble()),
          Rect.fromCenter(center: Offset.zero, width: w, height: h), layer ?? (Paint()..filterQuality = FilterQuality.medium));
    } else if (img != null) {
      drawSpriteCentered(canvas, img, 0, 0, r * 2, paint: layer);
    } else {
      emoji.paintCentered(canvas, plot.level.emoji, 0, 0, r * 1.8);
    }
    canvas.restore();
  }

  void _shade(Canvas canvas, Offset o, double r) => canvas.drawOval(
      Rect.fromCenter(center: o + Offset(0, r * 0.2), width: r * 3.2, height: r * 1.6),
      Paint()..color = const Color(0xFF2E4A2A).withValues(alpha: 0.35));

  void _sleeping(Canvas canvas, PlotView plot, ui.Image? img, Offset o, double r, double t,
      {bool gray = false}) {
    final sleepImg = sprite(plot, '_wilted');
    canvas.save();
    canvas.translate(o.dx, o.dy + r * 0.2);
    canvas.scale(1, 0.8); // curled up
    if (gray) canvas.saveLayer(null, Paint()..colorFilter = grayscale);
    if (sleepImg != null && gray) {
      drawSpriteCentered(canvas, sleepImg, 0, 0, r * 2);
    } else if (img != null) {
      drawSpriteCentered(canvas, img, 0, 0, r * 2);
    } else {
      emoji.paintCentered(canvas, plot.level.emoji, 0, 0, r * 1.8);
    }
    if (gray) canvas.restore();
    canvas.restore();
    for (var i = 0; i < 3; i++) {
      final k = (t * 0.4 + i / 3) % 1;
      final tp = emoji.get('z', 14 + i * 4.0, color: Colors.white.withValues(alpha: 0.9), weight: FontWeight.w800);
      canvas.save();
      canvas.translate(o.dx + r * 0.6 + k * 18, o.dy - r - k * 40);
      final a = (1 - k).clamp(0.0, 1.0);
      canvas.saveLayer(null, Paint()..color = Colors.black.withValues(alpha: a));
      tp.paint(canvas, Offset(-tp.width / 2, -tp.height / 2));
      canvas.restore();
      canvas.restore();
    }
  }

  void _eatEffect(Canvas canvas, String kind, Offset o, double r, double facing, double t) {
    final mouth = o + Offset(-facing * r * 0.7, r * 0.4);
    switch (kind) {
      case 'giraffe':
        // An acacia branch at head height, and leaves drifting from it.
        final head = o + Offset(-facing * r * 0.95, -r * 1.75);
        final twig = Paint()
          ..color = const Color(0xFF6B4A2B)
          ..strokeWidth = 4
          ..strokeCap = StrokeCap.round;
        canvas.drawLine(head + Offset(-facing * r * 0.9, -r * 0.35), head + Offset(facing * r * 0.05, r * 0.05), twig);
        for (var i = 0; i < 7; i++) {
          final along = i / 6;
          final c = head + Offset(-facing * r * (0.9 - along * 0.9), -r * (0.35 - along * 0.35)) +
              Offset(math.sin(i * 2.3) * 9, math.cos(i * 1.7) * 7 + math.sin(t * 2 + i) * 1.5);
          canvas.drawOval(Rect.fromCenter(center: c, width: 18, height: 10),
              Paint()..color = Color.lerp(const Color(0xFF4F8A31), const Color(0xFF7DB04A), (i % 3) / 2)!);
        }
        for (var i = 0; i < 4; i++) {
          final k = (t * 0.6 + i / 4) % 1;
          canvas.drawOval(
              Rect.fromCenter(
                  center: o + Offset(-facing * r * 0.5 + math.sin(k * 6 + i) * 10, -r * 1.2 + k * r),
                  width: 10,
                  height: 5),
              Paint()..color = const Color(0xFF5E9A3C).withValues(alpha: 1 - k));
        }
      case 'panda':
        emoji.paintCentered(canvas, '🎋', mouth.dx, mouth.dy - r * 0.3, r * 0.9);
      default:
        canvas.drawLine(mouth, mouth + const Offset(0, -10),
            Paint()
              ..color = const Color(0xFF4E8233)
              ..strokeWidth = 3);
    }
  }

  void _special(Canvas canvas, String kind, PlotView plot, ui.Image? img, Actor a, Offset o, double r,
      double t, double jump) {
    final k = a.k;
    switch (kind) {
      case 'elephant':
        // Trunk spray: an arc of droplets.
        _body(canvas, plot, img, o, r, facing: a.facing, bob: jump, tilt: 0.06 * a.facing);
        final start = o + Offset(-a.facing * r * 0.8, -r * 0.2);
        for (var i = 0; i < 12; i++) {
          final q = ((k * 3 + i / 12) % 1);
          final x = start.dx - a.facing * q * r * 2.2;
          final y = start.dy - math.sin(q * math.pi) * r * 1.4;
          canvas.drawCircle(Offset(x, y), 3.5,
              Paint()..color = const Color(0xFF9FDDF5).withValues(alpha: 1 - q * 0.6));
        }
      case 'penguin':
        // Slides into the water: dips under with a splash.
        final dip = math.sin(math.pi * k);
        canvas.save();
        canvas.clipRect(Rect.fromLTRB(o.dx - r * 2, o.dy - r * 3, o.dx + r * 2, o.dy + r * (0.9 - dip * 0.9)));
        _body(canvas, plot, img, o + Offset(0, dip * r * 0.8), r, facing: a.facing, bob: jump);
        canvas.restore();
        for (var i = 1; i <= 2; i++) {
          canvas.drawOval(
              Rect.fromCenter(center: o + Offset(0, r * 0.8), width: r * (1.2 + i * dip), height: r * (0.4 + i * 0.15 * dip)),
              Paint()
                ..style = PaintingStyle.stroke
                ..strokeWidth = 2
                ..color = Colors.white.withValues(alpha: 0.7 * dip));
        }
      case 'flamingo':
        // Stands on one leg: a gentle lean, one leg tucked (drawn).
        _body(canvas, plot, img, o, r, facing: a.facing, bob: jump, tilt: 0.08 * math.sin(t));
        canvas.drawLine(o + Offset(0, r * 0.7), o + Offset(0, r * 1.3),
            Paint()
              ..color = const Color(0xFFF48FB1)
              ..strokeWidth = 3);
      default:
        _body(canvas, plot, img, o, r, facing: a.facing, bob: jump + math.sin(math.pi * k) * 8);
    }
  }
}
