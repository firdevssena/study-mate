import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../../../catalog/domain/catalog.dart';
import '../../domain/motion.dart';
import '../../domain/tour.dart';
import '../../domain/tour_map.dart';
import '../../domain/world_scene.dart';
import 'free_renderer.dart';
import 'scene_kit.dart';
import 'scene_renderer.dart';

/// World Tour map: real geography (Natural Earth), biomes, relief, rivers,
/// borders, ocean names, a live day/night shadow and a dashed flight route. Visited cities glow with their
/// landmark; locked ones are faint. During a focus session a little plane
/// flies the current leg, its progress tied to the timer.
class TourRenderer extends FreeRenderer {
  TourRenderer({
    required super.scene,
    required super.sprites,
    required super.emoji,
    required super.labels,
  });

  /// Cached map pictures, by language (labels are drawn into them).
  static final _land = <String, ui.Picture>{};

  /// Day/night shadow, redrawn every 10 minutes.
  static (int, ui.Picture)? _night;

  Offset geo(double lon, double lat) => pt(TourRules.project(lon, lat));
  Offset pt(Pt q) => Offset(q.$1 * w, q.$2 * h);
  Color c(String n, int f) => color(n, Color(f));

  PlotView? get _selected => scene.plots.where((p) => p.isSelected).firstOrNull;

  @override
  List<Color> get backdrop =>
      [c('oceanDeep', 0xFF3F7EA6), c('oceanDeep', 0xFF3F7EA6)];

  @override
  double get initialZoom => 1.1;

  /// Open centred on the city we are flying to.
  @override
  (double, double) get focus {
    final p = _selected?.level.place;
    return p == null ? (0.55, 0.4) : (p.x, p.y);
  }

  @override
  CustomPainter background(SceneFrame f) => FnPainter(
      (cv, s) => _paintMap(cv, f),
      key: paintKey,
      repaint: f.animate ? f.clock : null);

  @override
  CustomPainter foreground(SceneFrame f) => FnPainter(
      (cv, s) => _paintTour(cv, f),
      key: paintKey,
      repaint: f.animate ? f.clock : f.repaint);

  void _paintMap(Canvas canvas, SceneFrame f) {
    final map = TourMap.current ?? const TourMap();
    final lang = labels['map:lang'] ?? 'en';
    canvas.drawPicture(_land['$lang/${identityHashCode(map)}/${sprites['world.jpg'] != null}'] ??= _recordLand(map));
    canvas.drawPicture(_nightPicture(DateTime.now().toUtc()));

    // A few soft clouds drifting over the oceans.
    final t = f.animate ? f.t : 0.0;
    for (final (i, (x0, y0, s)) in Motion.scatter(spec.seed + 4, 5).indexed) {
      final x = ((x0 + Motion.drift(t, 0.002 + s * 0.002)) % 1.1 - 0.05) * w;
      final o = Offset(x, h * (0.08 + y0 * 0.6));
      for (final (dx, dy, k) in [(-0.6, 0.1, 0.5), (0.0, -0.1, 0.7), (0.6, 0.1, 0.5)]) {
        canvas.drawCircle(o + Offset(dx * 46, dy * 46), 26 * k + i % 3 * 4,
            Paint()..color = Colors.white.withValues(alpha: 0.32));
      }
    }
  }

  Path _poly(List<(double, double)> s, {bool close = true}) {
    final p = Path();
    for (final (i, (x, y)) in s.indexed) {
      i == 0 ? p.moveTo(x * w, y * h) : p.lineTo(x * w, y * h);
    }
    if (close) p.close();
    return p;
  }

  Path _all(List<List<(double, double)>> shapes, {bool close = true}) {
    final p = Path()..fillType = PathFillType.nonZero;
    for (final s in shapes) {
      p.addPath(_poly(s, close: close), Offset.zero);
    }
    return p;
  }

  /// Land colour by latitude: ice, tundra, taiga, temperate, dry subtropics,
  /// green tropics, and back again in the south.
  Shader _biomes() {
    final stops = <(double, Color)>[
      (84, const Color(0xFFF4F7F6)),
      (70, const Color(0xFFC9D9A8)),
      (58, const Color(0xFF6FAE5E)),
      (45, const Color(0xFF8CC465)),
      (34, const Color(0xFFD9C97A)),
      (22, const Color(0xFFE8CF86)),
      (10, const Color(0xFF5FAE4E)),
      (-8, const Color(0xFF4FA145)),
      (-22, const Color(0xFFD6C27A)),
      (-36, const Color(0xFF8DC06A)),
      (-52, const Color(0xFFA9C79A)),
      (-64, const Color(0xFFF1F5F4)),
    ];
    final top = geo(0, 84).dy, bottom = geo(0, -64).dy;
    return ui.Gradient.linear(Offset(0, top), Offset(0, bottom), [for (final s in stops) s.$2],
        [for (final s in stops) ((geo(0, s.$1).dy - top) / (bottom - top)).clamp(0.0, 1.0)]);
  }

  /// A colour matrix that raises saturation [s] and contrast [k], so the
  /// muted satellite photo reads bright and lively.
  static List<double> _vivid(double s, double k) {
    const lr = 0.2126, lg = 0.7152, lb = 0.0722;
    final a = (1 - s) * lr, b = (1 - s) * lg, c = (1 - s) * lb;
    final off = 128 * (1 - k) + 6;
    return [
      k * (a + s), k * b, k * c, 0, off,
      k * a, k * (b + s), k * c, 0, off,
      k * a, k * b, k * (c + s), 0, off,
      0, 0, 0, 1, 0,
    ];
  }

  ui.Picture _recordLand(TourMap map) {
    final rec = ui.PictureRecorder();
    final canvas = Canvas(rec);
    final rect = Offset.zero & size;

    final photo = sprites['world.jpg'];
    if (photo != null) {
      // Realistic relief and sea-floor imagery, with soft white borders.
      canvas.drawImageRect(photo, Offset.zero & Size(photo.width.toDouble(), photo.height.toDouble()), rect,
          Paint()
            ..filterQuality = FilterQuality.medium
            ..colorFilter = ColorFilter.matrix(_vivid(1.5, 1.12)));
      canvas.drawPath(
          _all(map.borders, close: false),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.0
            ..strokeJoin = StrokeJoin.round
            ..color = Colors.white.withValues(alpha: 0.45));
      // Melt the top and bottom edges into the sea behind, so zooming all
      // the way out shows no hard line where the map ends.
      final sea = c('oceanDeep', 0xFF3F7EA6);
      final band = rect.height * 0.07;
      canvas.drawRect(
          Rect.fromLTWH(0, rect.bottom - band, rect.width, band),
          Paint()
            ..shader = ui.Gradient.linear(Offset(0, rect.bottom - band), rect.bottomLeft,
                [sea.withValues(alpha: 0), sea]));
      canvas.drawRect(
          Rect.fromLTWH(0, 0, rect.width, band),
          Paint()
            ..shader = ui.Gradient.linear(rect.topLeft, Offset(0, band), [sea, sea.withValues(alpha: 0)]));
    } else {
    // Ocean: deep in the middle of the basins, lighter towards the edges.
    canvas.drawRect(
        rect,
        Paint()
          ..shader = ui.Gradient.linear(rect.topCenter, rect.bottomCenter,
              [c('oceanDeep', 0xFF3F7EA6), c('ocean', 0xFF4F93BA), c('oceanDeep', 0xFF3F7EA6)], [0, 0.5, 1]));

    // Sunlit open water: a soft bright patch, then little wave marks.
    canvas.drawRect(
        rect,
        Paint()
          ..shader = ui.Gradient.radial(Offset(w * 0.35, h * 0.3), w * 0.7,
              [Colors.white.withValues(alpha: 0.14), Colors.white.withValues(alpha: 0)]));
    final wave = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..color = Colors.white.withValues(alpha: 0.28);
    for (final (x0, y0, k) in Motion.scatter(spec.seed + 11, 140)) {
      final o = Offset(x0 * w, y0 * h);
      final s = 7 + k * 6;
      canvas.drawPath(
          Path()
            ..moveTo(o.dx - s, o.dy)
            ..quadraticBezierTo(o.dx - s / 2, o.dy - s * 0.6, o.dx, o.dy)
            ..quadraticBezierTo(o.dx + s / 2, o.dy - s * 0.6, o.dx + s, o.dy),
          wave);
    }

    final land = _all(map.land);
    // Continental shelf: shallow, turquoise water hugging the coasts.
    canvas.drawPath(
        land,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 26
          ..strokeJoin = StrokeJoin.round
          ..color = c('shelf', 0xFF7FC3D3).withValues(alpha: 0.55)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10));
    canvas.drawPath(
        land,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 8
          ..strokeJoin = StrokeJoin.round
          ..color = c('shelf', 0xFF9AD3DE).withValues(alpha: 0.7)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3));

    // Graticule, with the equator and the tropics a little stronger.
    final grid = Paint()
      ..color = Colors.white.withValues(alpha: 0.12)
      ..strokeWidth = 1.2;
    for (var lon = -150; lon <= 150; lon += 30) {
      canvas.drawLine(geo(lon.toDouble(), 84), geo(lon.toDouble(), -72), grid);
    }
    for (final lat in [-60, -30, 30, 60]) {
      canvas.drawLine(geo(-180, lat.toDouble()), geo(180, lat.toDouble()), grid);
    }
    final special = Paint()
      ..color = Colors.white.withValues(alpha: 0.28)
      ..strokeWidth = 1.6;
    for (final lat in [0.0, 23.44, -23.44]) {
      final y = geo(0, lat).dy;
      for (double x = 0; x < w; x += 18) {
        canvas.drawLine(Offset(x, y), Offset(x + 9, y), special..strokeWidth = lat == 0 ? 2.2 : 1.4);
      }
    }

    // Land, its biomes and relief, clipped to the coastline.
    canvas.drawPath(land.shift(const Offset(3, 5)), Paint()..color = Colors.black.withValues(alpha: 0.18));
    canvas.drawPath(land, Paint()..shader = _biomes());
    canvas.save();
    canvas.clipPath(land);
    // Raised coasts: light from the top left, shade along the far edges.
    canvas.drawPath(
        land.shift(const Offset(-5, -6)),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 10
          ..color = Colors.black.withValues(alpha: 0.10)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6));
    canvas.drawPath(
        land.shift(const Offset(4, 5)),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 8
          ..color = Colors.white.withValues(alpha: 0.22)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5));
    canvas.drawPath(
        _all(map.deserts),
        Paint()
          ..color = c('desert', 0xFFE4CC97).withValues(alpha: 0.9)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 9));
    final peaks = _all(map.mountains);
    canvas.drawPath(
        peaks.shift(const Offset(4, 5)),
        Paint()
          ..color = const Color(0xFF3C3324).withValues(alpha: 0.22)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6));
    canvas.drawPath(
        peaks,
        Paint()
          ..color = c('mountain', 0xFF8C7352).withValues(alpha: 0.7)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4));
    canvas.drawPath(
        peaks.shift(const Offset(-2, -3)),
        Paint()
          ..color = Colors.white.withValues(alpha: 0.3)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5));
    canvas.drawPath(_all(map.glaciers), Paint()..color = const Color(0xFFF4F8FA));
    canvas.restore();

    // Rivers, lakes, borders, coastline.
    canvas.drawPath(
        _all(map.rivers, close: false),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.3
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..color = c('river', 0xFF5B9CC4).withValues(alpha: 0.75));
    final lakes = _all(map.lakes);
    canvas.drawPath(lakes, Paint()..color = c('ocean', 0xFF4F93BA));
    canvas.drawPath(
        _all(map.borders, close: false),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.1
          ..strokeJoin = StrokeJoin.round
          ..color = c('border', 0xFF6B5A43).withValues(alpha: 0.38));
    canvas.drawPath(
        land,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6
          ..strokeJoin = StrokeJoin.round
          ..color = c('coast', 0xFF4E6B4A).withValues(alpha: 0.75));
    }

    // Ocean and continent names.
    for (final (key, lon, lat, ocean) in TourMap.labels) {
      final text = labels['map:$key'];
      if (text == null) continue;
      final tp = TextPainter(
        text: TextSpan(
          text: ocean ? text : text.toUpperCase(),
          style: TextStyle(
            fontSize: ocean ? 20 : 18,
            fontStyle: ocean ? FontStyle.italic : FontStyle.normal,
            fontWeight: ocean ? FontWeight.w500 : FontWeight.w800,
            letterSpacing: ocean ? 3 : 6,
            color: ocean ? Colors.white.withValues(alpha: 0.5) : const Color(0xFF3D4A30).withValues(alpha: 0.38),
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final o = geo(lon, lat);
      tp.paint(canvas, o - Offset(tp.width / 2, tp.height / 2));
      tp.dispose();
    }

    // A compass rose out in the South Atlantic, like on a real chart.
    final rose = geo(-28, -42);
    const rr = 46.0;
    final ink = Paint()..color = const Color(0xFF2F3E4E).withValues(alpha: 0.55);
    final paper = Paint()..color = const Color(0xFFF6EFD9).withValues(alpha: 0.75);
    canvas.drawCircle(rose, rr * 0.82, Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..color = ink.color);
    for (var i = 0; i < 8; i++) {
      final a = i * math.pi / 4 - math.pi / 2;
      final len = i.isEven ? rr : rr * 0.55;
      final tip = rose + Offset(math.cos(a), math.sin(a)) * len;
      final side = Offset(math.cos(a + math.pi / 2), math.sin(a + math.pi / 2)) * (len * 0.16);
      canvas.drawPath(Path()..moveTo(rose.dx, rose.dy)..lineTo(tip.dx, tip.dy)..lineTo(rose.dx + side.dx, rose.dy + side.dy)..close(), ink);
      canvas.drawPath(Path()..moveTo(rose.dx, rose.dy)..lineTo(tip.dx, tip.dy)..lineTo(rose.dx - side.dx, rose.dy - side.dy)..close(), paper);
    }
    final north = TextPainter(
      text: const TextSpan(text: 'N', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Color(0xCC2F3E4E))),
      textDirection: TextDirection.ltr,
    )..layout();
    north.paint(canvas, rose - Offset(north.width / 2, rr + north.height + 2));
    north.dispose();

    // Compass rose in the South Pacific.
    final cr = geo(-128, -38);
    canvas.drawCircle(cr, 52, Paint()..color = Colors.white.withValues(alpha: 0.12));
    canvas.drawCircle(cr, 52, Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..color = Colors.white.withValues(alpha: 0.45));
    for (var i = 0; i < 8; i++) {
      final a = i * math.pi / 4 - math.pi / 2;
      final len = i.isEven ? 66.0 : 38.0;
      final tip = cr + Offset(math.cos(a), math.sin(a)) * len;
      final side = Offset(math.cos(a + math.pi / 2), math.sin(a + math.pi / 2)) * 9;
      canvas.drawPath(Path()..addPolygon([cr + side, tip, cr], true),
          Paint()..color = i == 0 ? c('route', 0xFFB5523B) : const Color(0xFFF6EBD2));
      canvas.drawPath(Path()..addPolygon([cr - side, tip, cr], true),
          Paint()..color = i == 0 ? const Color(0xFF8C3A28) : const Color(0xFFCDBB95));
    }
    final n = TextPainter(
      text: const TextSpan(
          text: 'N', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Color(0xFFF6EBD2))),
      textDirection: TextDirection.ltr,
    )..layout();
    n.paint(canvas, cr + Offset(-n.width / 2, -66 - n.height - 4));
    n.dispose();

    // Old-atlas warmth: a faint paper tint and darker edges.
    canvas.drawRect(rect, Paint()..color = c('paper', 0xFFF6EBD2).withValues(alpha: 0.03));
    canvas.drawRect(
        rect,
        Paint()
          ..shader = ui.Gradient.radial(rect.center, w * 0.62,
              [const Color(0x00000000), const Color(0x00000000), const Color(0x22152238)], [0, 0.75, 1]));
    return rec.endRecording();
  }

  /// The night side of the Earth right now, with a soft twilight edge.
  ui.Picture _nightPicture(DateTime utc) {
    final bucket = utc.millisecondsSinceEpoch ~/ 600000;
    final cached = _night;
    if (cached != null && cached.$1 == bucket && labels['map:night'] != 'off') return cached.$2;
    final rec = ui.PictureRecorder();
    final canvas = Canvas(rec);
    if (labels['map:night'] != 'off') {
      final (sunLon, decl) = TourRules.subsolar(utc);
      final edge = decl >= 0 ? h + 40 : -40.0;
      final path = Path()..moveTo(0, edge);
      for (var lon = -180.0; lon <= 180; lon += 2) {
        final o = geo(lon, TourRules.terminatorLat(lon, sunLon, decl));
        path.lineTo(o.dx, o.dy);
      }
      path
        ..lineTo(w, edge)
        ..close();
      canvas.drawPath(
          path,
          Paint()
            ..color = const Color(0xFF0B1733).withValues(alpha: 0.14)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 22));
    }
    final pic = rec.endRecording();
    _night = (bucket, pic);
    return pic;
  }

  void _paintTour(Canvas canvas, SceneFrame f) {
    final t = f.animate ? f.t : 0.0;
    final plots = scene.plots.where((p) => p.level.place != null).toList();

    // The route in tour order: legs already flown are a solid line with a
    // white casing, the next leg is dashed, the rest a faint dotted hint.
    bool been(PlotView p) => p.stars > 0 && p.status != PlotStatus.construction || p.isRebuilding;
    final routeColor = c('route', 0xFFB5523B);
    final next = plots.indexWhere((p) => !been(p));
    for (var i = 1; i < plots.length; i++) {
      final a = plots[i - 1].level.place!, b = plots[i].level.place!;
      final path = Path();
      for (var k = 0; k <= 30; k++) {
        final q = pt(TourRules.planeAt((a.x, a.y), (b.x, b.y), k / 30));
        k == 0 ? path.moveTo(q.dx, q.dy) : path.lineTo(q.dx, q.dy);
      }
      final flown = been(plots[i - 1]) && been(plots[i]);
      if (flown) {
        canvas.drawPath(path, Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 7
          ..strokeCap = StrokeCap.round
          ..color = Colors.white.withValues(alpha: 0.85));
        canvas.drawPath(path, Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4
          ..strokeCap = StrokeCap.round
          ..color = routeColor);
        continue;
      }
      final isNext = i == next;
      final dash = Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = isNext ? 3.5 : 2.2
        ..color = isNext ? routeColor.withValues(alpha: 0.85) : Colors.white.withValues(alpha: 0.45);
      for (final m in path.computeMetrics()) {
        final (on, gap) = isNext ? (12.0, 10.0) : (0.5, 9.0);
        for (double d = (t * 18) % (on + gap) * (isNext ? 1 : 0); d < m.length; d += on + gap) {
          canvas.drawPath(m.extractPath(d, math.min(d + on, m.length)), dash);
        }
      }
    }

    final e = f.evening.value;
    if (e > 0.001) {
      canvas.drawRect(Offset.zero & size, Paint()..color = const Color(0xFF0E1A3A).withValues(alpha: 0.45 * e));
    }

    final pills = <(String, Offset)>[];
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
      final mark = sprites['landmark_${p.level.id.split('.').last}'];
      if (visited) {
        final glow = 0.6 + 0.4 * math.sin(t * 2 + pl.x * 10);
        canvas.drawCircle(o + const Offset(0, -30), 62, Paint()
          ..shader = ui.Gradient.radial(o + const Offset(0, -30), 62,
              [const Color(0xFFFFE08A).withValues(alpha: 0.7 * glow), const Color(0x00FFE08A)]));
      }
      if (mark != null && p.status != PlotStatus.locked) {
        // The city's 3D landmark on a soft shadow: full colour once visited,
        // a faded grey model still to discover.
        final base = o + const Offset(0, -16);
        canvas.drawOval(Rect.fromCenter(center: base + const Offset(6, -2), width: 92, height: 26),
            Paint()
              ..color = Colors.black.withValues(alpha: visited ? 0.28 : 0.16)
              ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7));
        final bob = visited ? math.sin(t * 1.6 + pl.x * 7) * 2 : 0.0;
        drawSprite(canvas, mark, base.dx, base.dy + bob, visited ? 104 : 84,
            paint: visited
                ? (Paint()..filterQuality = FilterQuality.medium)
                : (Paint()
                  ..filterQuality = FilterQuality.medium
                  ..colorFilter = ColorFilter.matrix(<double>[
                    0.25, 0.6, 0.15, 0, 40, //
                    0.25, 0.6, 0.15, 0, 40,
                    0.25, 0.6, 0.15, 0, 50,
                    0, 0, 0, p.status == PlotStatus.locked ? 0.45 : 0.7, 0,
                  ])));
      } else if (visited) {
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
      final text = p.status == PlotStatus.locked
          ? labels[p.level.id]
          : labels['name:${p.level.id}'] ?? p.level.name.of('en');
      if (text != null) pills.add((text, o));
    }

    // Labels last, above every landmark; one that would overlap a label
    // already placed slides down below it.
    final placed = <Rect>[];
    pills.sort((a, b) => a.$2.dy.compareTo(b.$2.dy));
    for (final (text, o) in pills) {
      final lock = text.contains('|');
      final tp = emoji.get(lock ? text.replaceAll('|', '  ') : text, lock ? 16 : 18,
          color: const Color(0xFF3B3326), weight: FontWeight.w700);
      var r = Rect.fromCenter(
          center: o + const Offset(0, 32),
          width: tp.width + (lock ? 16 * 3.4 : 14),
          height: lock ? 16 * 1.9 : tp.height + 8);
      for (var guard = 0; guard < 6; guard++) {
        final hit = placed.where((q) => q.inflate(3).overlaps(r)).firstOrNull;
        if (hit == null) break;
        r = r.shift(Offset(0, hit.bottom + 4 - r.top));
      }
      placed.add(r);
      lock
          ? drawLockTag(canvas, emoji, text, r.center.dx, r.center.dy)
          : drawPill(canvas, emoji, text, r.center.dx, r.center.dy, fontSize: 18);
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
    canvas.drawOval(Rect.fromCenter(center: o + const Offset(3, 1), width: 16, height: 6),
        Paint()
          ..color = Colors.black.withValues(alpha: 0.3 * a)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2));
    canvas.drawPath(
        Path()
          ..moveTo(o.dx, o.dy)
          ..quadraticBezierTo(o.dx - 14, o.dy - 14, head.dx - 13, head.dy)
          ..arcToPoint(Offset(head.dx + 13, head.dy), radius: const Radius.circular(13))
          ..quadraticBezierTo(o.dx + 14, o.dy - 14, o.dx, o.dy)
          ..close(),
        Paint()
          ..shader = ui.Gradient.linear(head - const Offset(8, 12), o, [
            Color.lerp(color, Colors.white, 0.3)!.withValues(alpha: a),
            Color.lerp(color, Colors.black, 0.2)!.withValues(alpha: a),
          ]));
    canvas.drawCircle(head, 5, Paint()..color = Colors.white.withValues(alpha: a));
  }

  PlotView? _nearest(Offset q) {
    PlotView? best;
    var bestD = double.infinity;
    for (final p in scene.plots) {
      final pl = p.level.place;
      if (pl == null) continue;
      final at = pt((pl.x, pl.y)) - const Offset(0, 16);
      final d = (at - q).distance;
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
