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
      _globeReady ? const [Color(0xFF060A22), Color(0xFF1A1440)] : [c('oceanDeep', 0xFF3F7EA6), c('oceanDeep', 0xFF3F7EA6)];

  @override
  double get initialZoom => _globeReady ? 1.0 : 1.1;

  /// Open centred on the globe, or on the city we are flying to (flat map).
  @override
  (double, double) get focus {
    if (_globeReady) return (0.5, _globeY);
    final p = _selected?.level.place;
    return p == null ? (0.55, 0.4) : (p.x, p.y);
  }

  @override
  CustomPainter background(SceneFrame f) => FnPainter(
      (cv, s) => _globeReady ? _paintGlobe(cv, f) : _paintMap(cv, f),
      key: paintKey,
      repaint: f.animate ? f.clock : null);

  @override
  CustomPainter foreground(SceneFrame f) => FnPainter(
      (cv, s) => _globeReady ? _paintGlobeTour(cv, f) : _paintTour(cv, f),
      key: paintKey,
      repaint: f.animate ? f.clock : f.repaint);

  // ------------------------------------------------------------------ globe

  static ui.FragmentProgram? _program;
  static var _loading = false;

  /// The shader loads once; until then (or if it can't) the flat map shows.
  static void _loadProgram() {
    if (_loading) return;
    _loading = true;
    ui.FragmentProgram.fromAsset('shaders/globe.frag').then((p) => _program = p, onError: (Object _) {});
  }

  bool get _globeReady {
    _loadProgram();
    return _program != null && sprites['earth'] != null;
  }

  static const _globeY = 0.47;
  Offset get _globeC => Offset(w * 0.5, h * _globeY);
  double get _globeR => h * 0.2;

  /// Seconds the globe has been turning; kept for taps between frames.
  double _t = 0;

  /// The view centre: the city being flown to (or the plane), swaying a
  /// little east and west so the globe always feels alive.
  (double, double) _view() {
    final dest = scene.plots.where((p) => p.status == PlotStatus.construction).firstOrNull;
    (double, double)? at;
    final progress = scene.progress;
    if (dest != null && progress != null) {
      final from = scene.plotFor(TourRules.origin(scene, dest.level.id))?.level.place;
      final to = dest.level.place;
      if (from != null && to != null) at = _slerp(_lonLat(from.x, from.y), _lonLat(to.x, to.y), progress);
    }
    final sel = _selected?.level.place;
    at ??= sel == null ? (20.0, 35.0) : _lonLat(sel.x, sel.y);
    final lon = at.$1 + 14 * math.sin(_t * 0.06);
    final lat = (at.$2 * 0.75).clamp(-35.0, 45.0);
    return (lon * math.pi / 180, lat * math.pi / 180);
  }

  /// Map point (0–1) back to (lon, lat) in degrees; inverse of TourRules.project.
  static (double, double) _lonLat(double x, double y) {
    double mill(double lat) => 1.25 * math.log(math.tan(math.pi / 4 + 0.4 * lat * math.pi / 180));
    final yTop = mill(TourRules.mapNorth);
    const ySpan = 2 * math.pi / TourRules.mapAspect;
    final m = yTop - y * ySpan;
    final lat = (math.atan(math.exp(m / 1.25)) - math.pi / 4) / 0.4 * 180 / math.pi;
    return (x * 360 - 180, lat);
  }

  static (double, double, double) _vec(double lon, double lat) {
    final lo = lon * math.pi / 180, la = lat * math.pi / 180;
    return (math.cos(la) * math.sin(lo), math.sin(la), math.cos(la) * math.cos(lo));
  }

  /// Along the great circle from [a] to [b] (lon, lat in degrees).
  static (double, double) _slerp((double, double) a, (double, double) b, double t) {
    final (ax, ay, az) = _vec(a.$1, a.$2);
    final (bx, by, bz) = _vec(b.$1, b.$2);
    final d = (ax * bx + ay * by + az * bz).clamp(-1.0, 1.0);
    final om = math.acos(d);
    final s = math.sin(om);
    final ka = s < 1e-6 ? 1 - t : math.sin((1 - t) * om) / s;
    final kb = s < 1e-6 ? t : math.sin(t * om) / s;
    final x = ax * ka + bx * kb, y = ay * ka + by * kb, z = az * ka + bz * kb;
    return (math.atan2(x, z) * 180 / math.pi, math.asin(y.clamp(-1.0, 1.0)) * 180 / math.pi);
  }

  /// A point on (or [lift] above) the globe: screen position and depth
  /// (z > 0 faces us).
  (Offset, double) _proj(double lon, double lat, (double, double) view, {double lift = 1}) {
    final (lon0, lat0) = view;
    final lo = lon * math.pi / 180 - lon0, la = lat * math.pi / 180;
    final x = math.cos(la) * math.sin(lo), y = math.sin(la), z = math.cos(la) * math.cos(lo);
    final y2 = y * math.cos(lat0) - z * math.sin(lat0);
    final z2 = y * math.sin(lat0) + z * math.cos(lat0);
    final r = _globeR * lift;
    return (_globeC + Offset(x * r, -y2 * r), z2);
  }

  /// The sun's direction in view space, from the real date and time.
  (double, double, double) _sunView((double, double) view) {
    final now = DateTime.now().toUtc();
    final doy = now.difference(DateTime.utc(now.year)).inHours / 24;
    final decl = 23.44 * math.sin(2 * math.pi * (doy - 81) / 365);
    final hours = now.hour + now.minute / 60;
    final lon = -15 * (hours - 12);
    final (o, z) = _proj(lon, decl, view);
    final d = (o - _globeC) / _globeR;
    return (d.dx, -d.dy, z);
  }

  void _paintGlobe(Canvas canvas, SceneFrame f) {
    _t = f.animate ? f.t : 0;
    final rect = Offset.zero & size;
    canvas.drawRect(
        rect,
        Paint()
          ..shader = ui.Gradient.radial(_globeC, w * 0.6,
              [const Color(0xFF1B2456), const Color(0xFF0A0E2A), const Color(0xFF05071A)], [0, 0.45, 1]));
    // Stars, twinkling gently, and a faint band of the Milky Way.
    canvas.drawOval(
        Rect.fromCenter(center: Offset(w * 0.5, h * 0.2), width: w * 1.4, height: h * 0.25),
        Paint()
          ..color = const Color(0xFF8C7CFF).withValues(alpha: 0.06)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 60));
    for (final (i, (x, y, s)) in Motion.scatter(spec.seed + 91, 260).indexed) {
      final tw = 0.55 + 0.45 * math.sin(_t * (0.8 + s * 2) + i);
      canvas.drawCircle(Offset(x * w, y * h), 0.8 + s * 1.8, Paint()..color = Colors.white.withValues(alpha: 0.25 + 0.55 * s * tw));
    }

    final view = _view();
    final (sx, sy, sz) = _sunView(view);
    final r = _globeR;
    final shader = _program!.fragmentShader()
      ..setFloat(0, _globeC.dx)
      ..setFloat(1, _globeC.dy)
      ..setFloat(2, r)
      ..setFloat(3, view.$1)
      ..setFloat(4, view.$2)
      ..setFloat(5, sx)
      ..setFloat(6, sy)
      ..setFloat(7, sz)
      ..setFloat(8, _t)
      ..setImageSampler(0, sprites['earth']!);
    canvas.drawRect(Rect.fromCircle(center: _globeC, radius: r * 1.25), Paint()..shader = shader);
    shader.dispose();
  }

  void _paintGlobeTour(Canvas canvas, SceneFrame f) {
    _t = f.animate ? f.t : 0;
    final t = _t;
    final view = _view();
    final plots = scene.plots.where((p) => p.level.place != null).toList();
    (double, double) ll(PlotView p) => _lonLat(p.level.place!.x, p.level.place!.y);

    // Golden arcs between the cities, lifted off the surface.
    final arc = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    for (var i = 1; i < plots.length; i++) {
      final a = ll(plots[i - 1]), b = ll(plots[i]);
      final visited = plots[i].stars > 0;
      for (var k = 0; k < 40; k++) {
        final p0 = _slerp(a, b, k / 40), p1 = _slerp(a, b, (k + 1) / 40);
        final (o0, z0) = _proj(p0.$1, p0.$2, view, lift: 1 + 0.07 * math.sin(math.pi * k / 40));
        final (o1, z1) = _proj(p1.$1, p1.$2, view, lift: 1 + 0.07 * math.sin(math.pi * (k + 1) / 40));
        if (z0 < 0 || z1 < 0) continue;
        if (!visited && k.isOdd) continue; // dashed until flown
        arc.color = (visited ? const Color(0xFFFFD27A) : Colors.white).withValues(alpha: 0.85 * math.min(1, z0 * 3));
        canvas.drawLine(o0, o1, arc);
      }
    }

    for (final p in plots) {
      final (lon, lat) = ll(p);
      final (o, z) = _proj(lon, lat, view);
      if (z < 0.08) continue; // behind the globe
      final fade = math.min(1.0, (z - 0.08) * 4);
      final visited = p.stars > 0 && p.status != PlotStatus.construction || p.isRebuilding;
      if (visited) {
        final glow = 0.6 + 0.4 * math.sin(t * 2 + lon);
        canvas.drawCircle(o, 26, Paint()
          ..shader = ui.Gradient.radial(o, 26, [const Color(0xFFFFE08A).withValues(alpha: 0.8 * glow * fade), const Color(0x00FFE08A)]));
        final mark = sprites['landmark_${p.level.id.split('.').last}'];
        if (mark != null && z > 0.35) drawSprite(canvas, mark, o.dx, o.dy - 10, 48 * z);
      }
      canvas.drawCircle(o, 6, Paint()..color = (visited ? const Color(0xFFFFD27A) : Colors.white).withValues(alpha: (p.status == PlotStatus.locked ? 0.45 : 1) * fade));
      canvas.drawCircle(o, 6, Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = Colors.white.withValues(alpha: fade));
      if (p.isSelected && p.status != PlotStatus.locked) {
        canvas.drawCircle(o, 14 + 3 * math.sin(t * 3), Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5
          ..color = Colors.white.withValues(alpha: fade));
      }
      if (z > 0.3) {
        final name = labels['name:${p.level.id}'] ?? p.level.name.of('en');
        final text = p.status == PlotStatus.locked ? labels[p.level.id] : name;
        if (text != null) drawPill(canvas, emoji, text, o.dx, o.dy + 22, fontSize: 15);
      }
    }

    // The plane, flying the current leg while a session runs.
    final dest = scene.plots.where((p) => p.status == PlotStatus.construction).firstOrNull;
    final progress = scene.progress;
    if (dest != null && progress != null) {
      final from = ll(scene.plotFor(TourRules.origin(scene, dest.level.id))!);
      final to = ll(dest);
      final trail = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round;
      for (var k = 0; k < 30; k++) {
        final p0 = _slerp(from, to, progress * k / 30), p1 = _slerp(from, to, progress * (k + 1) / 30);
        final (o0, z0) = _proj(p0.$1, p0.$2, view, lift: 1.07);
        final (o1, _) = _proj(p1.$1, p1.$2, view, lift: 1.07);
        if (z0 < 0) continue;
        trail.color = Colors.white.withValues(alpha: 0.3 + 0.6 * k / 30);
        canvas.drawLine(o0, o1, trail);
      }
      final here = _slerp(from, to, progress), ahead = _slerp(from, to, math.min(1, progress + 0.02));
      final (q, z) = _proj(here.$1, here.$2, view, lift: 1.08);
      final (q2, _) = _proj(ahead.$1, ahead.$2, view, lift: 1.08);
      if (z > 0) {
        canvas.save();
        canvas.translate(q.dx, q.dy + math.sin(t * 2) * 2);
        // The sprite points north-east; turn it to the flight direction.
        canvas.rotate(math.atan2(q2.dy - q.dy, q2.dx - q.dx) + math.pi / 4);
        final img = sprites['plane'];
        if (img != null) {
          drawSpriteCentered(canvas, img, 0, 0, 44);
        } else {
          emoji.paintCentered(canvas, '✈️', 0, 0, 36);
        }
        canvas.restore();
      }
    }

    final cel = f.celebration;
    if (cel != null) {
      final p = scene.plotFor(cel.levelId);
      if (p?.level.place != null) {
        final (lon, lat) = ll(p!);
        final (o, z) = _proj(lon, lat, view);
        if (z > 0) paintCelebration(canvas, f, o.dx, o.dy - 40);
      }
    }
  }

  /// Where a city sits on screen right now (null when behind the globe).
  Offset? _globeAt(PlotView p) {
    final pl = p.level.place;
    if (pl == null) return null;
    final (lon, lat) = _lonLat(pl.x, pl.y);
    final (o, z) = _proj(lon, lat, _view());
    return z < 0.08 ? null : o;
  }

  void _paintMap(Canvas canvas, SceneFrame f) {
    final map = TourMap.current ?? const TourMap();
    final lang = labels['map:lang'] ?? 'en';
    canvas.drawPicture(_land['$lang/${identityHashCode(map)}'] ??= _recordLand(map));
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

  ui.Picture _recordLand(TourMap map) {
    final rec = ui.PictureRecorder();
    final canvas = Canvas(rec);
    final rect = Offset.zero & size;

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

    // Ocean and continent names.
    for (final (key, lon, lat, ocean) in TourMap.labels) {
      final text = labels['map:$key'];
      if (text == null) continue;
      final tp = TextPainter(
        text: TextSpan(
          text: ocean ? text : text.toUpperCase(),
          style: TextStyle(
            fontSize: ocean ? 24 : 20,
            fontStyle: ocean ? FontStyle.italic : FontStyle.normal,
            fontWeight: ocean ? FontWeight.w500 : FontWeight.w800,
            letterSpacing: ocean ? 6 : 8,
            color: ocean ? Colors.white.withValues(alpha: 0.6) : const Color(0xFF3D4A30).withValues(alpha: 0.42),
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final o = geo(lon, lat);
      tp.paint(canvas, o - Offset(tp.width / 2, tp.height / 2));
      tp.dispose();
    }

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
        final mark = sprites['landmark_${p.level.id.split('.').last}'];
        if (mark != null) {
          drawSprite(canvas, mark, o.dx, o.dy - 18, 64);
        } else {
          emoji.paintCentered(canvas, p.level.emoji, o.dx, o.dy - 46, 40);
        }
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
      final at = _globeReady ? _globeAt(p) : pt((pl.x, pl.y)) - const Offset(0, 16);
      if (at == null) continue;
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
    if (_globeReady) {
      final at = _globeAt(p);
      return at == null ? Rect.zero : Rect.fromCenter(center: at, width: 48, height: 48);
    }
    return Rect.fromCenter(center: pt((pl.x, pl.y)) - const Offset(0, 16), width: 64, height: 64);
  }
}
