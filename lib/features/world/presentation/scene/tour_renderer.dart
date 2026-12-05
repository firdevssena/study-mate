import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../../../catalog/domain/catalog.dart';
import '../../domain/motion.dart';
import '../../domain/tour.dart';
import '../../domain/world_scene.dart';
import 'free_renderer.dart';
import 'scene_kit.dart';
import 'scene_renderer.dart';

/// World Tour map: a warm, old-paper world map with soft continents, a
/// compass rose and a dashed flight route. Visited cities glow with their
/// landmark; locked ones are faint. During a focus session a little plane
/// flies the current leg, its progress tied to the timer.
class TourRenderer extends FreeRenderer {
  TourRenderer({
    required super.scene,
    required super.sprites,
    required super.emoji,
    required super.labels,
  });

  static final _land = <int, ui.Picture>{};

  /// Simplified coastlines (lon, lat), hand-drawn on purpose.
  static const _continents = <List<(double, double)>>[
    // North America
    [(-168, 66), (-140, 70), (-95, 72), (-75, 62), (-60, 52), (-66, 44), (-75, 35), (-81, 25), (-90, 29),
     (-97, 26), (-105, 20), (-92, 16), (-83, 9), (-79, 8), (-88, 15), (-105, 22), (-115, 30), (-124, 40),
     (-125, 48), (-135, 58), (-152, 58), (-165, 60)],
    // Greenland
    [(-55, 80), (-25, 81), (-20, 70), (-42, 60), (-55, 66)],
    // South America
    [(-80, 10), (-62, 10), (-50, 0), (-35, -6), (-40, -22), (-48, -28), (-58, -38), (-66, -55), (-72, -50),
     (-74, -40), (-71, -18), (-81, -5)],
    // Europe
    [(-10, 36), (-9, 44), (-2, 48), (-5, 58), (5, 62), (10, 70), (30, 71), (40, 66), (45, 55), (40, 45),
     (28, 41), (26, 38), (20, 40), (15, 38), (12, 44), (5, 43), (-2, 37)],
    // Great Britain
    [(-6, 50), (2, 51), (0, 53), (-3, 58), (-6, 56)],
    // Africa
    [(-17, 21), (-10, 35), (10, 37), (32, 31), (43, 12), (51, 12), (40, -5), (35, -25), (20, -35), (12, -18),
     (9, 4), (-8, 4), (-17, 14)],
    // Asia
    [(28, 41), (40, 45), (45, 55), (40, 66), (60, 70), (100, 77), (140, 72), (179, 68), (170, 60), (140, 50),
     (130, 42), (122, 30), (110, 20), (105, 10), (100, 13), (95, 16), (90, 22), (80, 13), (77, 8), (72, 20),
     (60, 25), (57, 25), (50, 30), (56, 17), (44, 12), (35, 30), (36, 36)],
    // Japan
    [(130, 31), (136, 35), (141, 38), (142, 45), (140, 41), (135, 33)],
    // Australia
    [(113, -22), (122, -17), (130, -12), (137, -12), (142, -11), (146, -18), (153, -25), (150, -37), (140, -38),
     (131, -31), (115, -34)],
    // New Zealand
    [(172, -35), (178, -38), (174, -41), (168, -46), (167, -44)],
  ];

  Offset geo(double lon, double lat) => Offset((lon + 180) / 360 * w, (75 - lat) / 133 * h);
  Offset pt(Pt q) => Offset(q.$1 * w, q.$2 * h);
  Color c(String n, int f) => color(n, Color(f));

  PlotView? get _selected => scene.plots.where((p) => p.isSelected).firstOrNull;

  @override
  List<Color> get backdrop => [c('ocean', 0xFF8FD3D8), c('oceanDeep', 0xFF5FB4C2)];

  @override
  double get initialZoom => 1.1;

  /// Open centred on the city we are flying to.
  @override
  (double, double) get focus {
    final p = _selected?.level.place;
    return p == null ? (0.55, 0.35) : (p.x, p.y);
  }

  @override
  CustomPainter background(SceneFrame f) =>
      FnPainter((cv, s) => _paintMap(cv, f), key: paintKey, repaint: f.animate ? f.clock : null);

  @override
  CustomPainter foreground(SceneFrame f) =>
      FnPainter((cv, s) => _paintTour(cv, f), key: paintKey, repaint: f.repaint);

  void _paintMap(Canvas canvas, SceneFrame f) {
    canvas.drawPicture(_land[spec.seed] ??= _recordLand());
    final t = f.animate ? f.t : 0.0;
    for (final (i, (x0, y0, s)) in Motion.scatter(spec.seed + 4, 6).indexed) {
      final x = ((x0 + Motion.drift(t, 0.002 + s * 0.002)) % 1.1 - 0.05) * w;
      final o = Offset(x, h * (0.05 + y0 * 0.7));
      for (final (dx, dy, k) in [(-0.6, 0.1, 0.5), (0.0, -0.1, 0.7), (0.6, 0.1, 0.5)]) {
        canvas.drawCircle(o + Offset(dx * 50, dy * 50), 30 * k + i % 3 * 4,
            Paint()..color = Colors.white.withValues(alpha: 0.55));
      }
    }
  }

  ui.Picture _recordLand() {
    final rec = ui.PictureRecorder();
    final canvas = Canvas(rec);
    final rect = Offset.zero & size;
    canvas.drawRect(rect,
        Paint()..shader = ui.Gradient.radial(rect.center, w * 0.6, [c('ocean', 0xFF8FD3D8), c('oceanDeep', 0xFF5FB4C2)]));
    // Paper grain and little waves.
    for (final (x, y, s) in Motion.scatter(spec.seed + 1, 90)) {
      final o = Offset(x * w, y * h);
      final wave = Path()
        ..moveTo(o.dx - 12, o.dy)
        ..quadraticBezierTo(o.dx - 6, o.dy - 5, o.dx, o.dy)
        ..quadraticBezierTo(o.dx + 6, o.dy - 5, o.dx + 12, o.dy);
      canvas.drawPath(wave, Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = Colors.white.withValues(alpha: 0.25 + 0.2 * s));
    }
    // Faint graticule.
    final grid = Paint()
      ..color = c('paper', 0xFFF6EBD2).withValues(alpha: 0.25)
      ..strokeWidth = 1.5;
    for (var lon = -150; lon <= 150; lon += 30) {
      canvas.drawLine(geo(lon.toDouble(), 75), geo(lon.toDouble(), -58), grid);
    }
    for (var lat = -45; lat <= 60; lat += 15) {
      canvas.drawLine(geo(-180, lat.toDouble()), geo(180, lat.toDouble()), grid);
    }
    for (final poly in _continents) {
      final path = Path();
      for (final (i, (lon, lat)) in poly.indexed) {
        final o = geo(lon, lat);
        i == 0 ? path.moveTo(o.dx, o.dy) : path.lineTo(o.dx, o.dy);
      }
      path.close();
      canvas.drawPath(path.shift(const Offset(4, 6)), Paint()..color = Colors.black.withValues(alpha: 0.08));
      canvas.drawPath(path, Paint()..color = c('land', 0xFFF2D6A2));
      canvas.drawPath(path, Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..strokeJoin = StrokeJoin.round
        ..color = c('landEdge', 0xFFC9A46B));
    }
    // Compass rose (kept in the upper band, away from the timer panel).
    final cr = Offset(w * 0.1, h * 0.55);
    for (var i = 0; i < 8; i++) {
      final a = i * math.pi / 4;
      final len = i.isEven ? 70.0 : 40.0;
      final tip = cr + Offset(math.cos(a), math.sin(a)) * len;
      final side = Offset(math.cos(a + math.pi / 2), math.sin(a + math.pi / 2)) * 10;
      canvas.drawPath(Path()..addPolygon([cr + side, tip, cr - side], true),
          Paint()..color = i == 6 ? c('route', 0xFFB5523B) : const Color(0xFF8A6D45));
    }
    canvas.drawCircle(cr, 12, Paint()..color = c('paper', 0xFFF6EBD2));
    return rec.endRecording();
  }

  void _paintTour(Canvas canvas, SceneFrame f) {
    final t = f.animate ? f.t : 0.0;
    final plots = scene.plots.where((p) => p.level.place != null).toList();

    // Dashed route through the cities, in tour order.
    final route = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..color = c('route', 0xFFB5523B).withValues(alpha: 0.7);
    for (var i = 1; i < plots.length; i++) {
      final a = plots[i - 1].level.place!, b = plots[i].level.place!;
      final path = Path();
      for (var k = 0; k <= 30; k++) {
        final q = pt(TourRules.planeAt((a.x, a.y), (b.x, b.y), k / 30));
        k == 0 ? path.moveTo(q.dx, q.dy) : path.lineTo(q.dx, q.dy);
      }
      for (final m in path.computeMetrics()) {
        for (double d = 0; d < m.length; d += 22) {
          canvas.drawPath(m.extractPath(d, math.min(d + 11, m.length)), route);
        }
      }
    }

    final e = f.evening.value;
    if (e > 0.001) {
      canvas.drawRect(Offset.zero & size, Paint()..color = const Color(0xFF0E1A3A).withValues(alpha: 0.45 * e));
    }

    for (final p in plots) {
      final pl = p.level.place!;
      final o = pt((pl.x, pl.y));
      final visited = p.stars > 0 && p.status != PlotStatus.construction || p.isRebuilding;
      canvas.save();
      final s = f.popScale(p.level.id);
      if (s != 1) {
        canvas.translate(o.dx, o.dy);
        canvas.scale(s, s);
        canvas.translate(-o.dx, -o.dy);
      }
      if (visited) {
        final glow = 0.6 + 0.4 * math.sin(t * 2 + pl.x * 10);
        canvas.drawCircle(o, 34, Paint()
          ..shader = ui.Gradient.radial(o, 34, [const Color(0xFFFFE08A).withValues(alpha: 0.8 * glow), const Color(0x00FFE08A)]));
        emoji.paintCentered(canvas, p.level.emoji, o.dx, o.dy - 46, 40);
      }
      _pin(canvas, o, faded: p.status == PlotStatus.locked, color: visited ? c('route', 0xFFB5523B) : const Color(0xFF7D8A96));
      if (p.isSelected && p.status != PlotStatus.locked) {
        canvas.drawCircle(o, 26 + 3 * math.sin(t * 3), Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..color = Colors.white);
      }
      canvas.restore();
      final name = labels['name:${p.level.id}'] ?? p.level.name.of('en');
      if (p.status == PlotStatus.locked) {
        final label = labels[p.level.id];
        if (label != null) drawPill(canvas, emoji, label, o.dx, o.dy + 30, fontSize: 18);
      } else {
        drawPill(canvas, emoji, name, o.dx, o.dy + 30, fontSize: 18);
      }
    }

    // The plane, flying the current leg while a session runs.
    final dest = scene.plots.where((p) => p.status == PlotStatus.construction).firstOrNull;
    final progress = scene.progress;
    if (dest != null && progress != null) {
      final from = scene.plotFor(TourRules.origin(scene, dest.level.id))!.level.place!;
      final to = dest.level.place!;
      final a = (from.x, from.y), b = (to.x, to.y);
      final trail = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..color = Colors.white.withValues(alpha: 0.85);
      final path = Path();
      for (var k = 0; k <= 20; k++) {
        final q = pt(TourRules.planeAt(a, b, progress * k / 20));
        k == 0 ? path.moveTo(q.dx, q.dy) : path.lineTo(q.dx, q.dy);
      }
      canvas.drawPath(path, trail);
      final q = pt(TourRules.planeAt(a, b, progress));
      canvas.save();
      canvas.translate(q.dx, q.dy + math.sin(t * 2) * 3);
      // The emoji points north-east; turn it to the flight direction.
      canvas.rotate(TourRules.headingAt(a, b, progress) + math.pi / 4);
      final img = sprites['plane'];
      if (img != null) {
        drawSpriteCentered(canvas, img, 0, 0, 56);
      } else {
        emoji.paintCentered(canvas, '✈️', 0, 0, 46);
      }
      canvas.restore();
    }

    final cel = f.celebration;
    if (cel != null) {
      final pl = scene.plotFor(cel.levelId)?.level.place;
      if (pl != null) {
        final o = pt((pl.x, pl.y));
        paintCelebration(canvas, f, o.dx, o.dy - 60);
      }
    }
  }

  void _pin(Canvas canvas, Offset o, {required bool faded, required Color color}) {
    final a = faded ? 0.45 : 1.0;
    final head = o - const Offset(0, 22);
    canvas.drawPath(
        Path()
          ..moveTo(o.dx, o.dy)
          ..quadraticBezierTo(o.dx - 14, o.dy - 14, head.dx - 13, head.dy)
          ..arcToPoint(Offset(head.dx + 13, head.dy), radius: const Radius.circular(13))
          ..quadraticBezierTo(o.dx + 14, o.dy - 14, o.dx, o.dy)
          ..close(),
        Paint()..color = color.withValues(alpha: a));
    canvas.drawCircle(head, 5, Paint()..color = Colors.white.withValues(alpha: a));
  }

  PlotView? _nearest(Offset q) {
    PlotView? best;
    var bestD = double.infinity;
    for (final p in scene.plots) {
      final pl = p.level.place;
      if (pl == null) continue;
      final d = (pt((pl.x, pl.y)) - const Offset(0, 16) - q).distance;
      if (d < bestD) {
        best = p;
        bestD = d;
      }
    }
    return bestD < 60 ? best : null;
  }

  @override
  PlotView? hitTest(Offset p, SceneFrame f) => _nearest(p);

  @override
  Rect homeRect(PlotView p) {
    final pl = p.level.place;
    if (pl == null) return Rect.zero;
    return Rect.fromCenter(center: pt((pl.x, pl.y)) - const Offset(0, 16), width: 64, height: 64);
  }
}
