import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../../../catalog/domain/catalog.dart';
import '../../domain/motion.dart';
import '../../domain/orchard.dart';
import '../../domain/world_scene.dart';
import 'free_renderer.dart';
import 'scene_kit.dart';
import 'scene_renderer.dart';

/// A wide orchard over the four seasons, left to right: a blossoming
/// spring meadow, a summer field by the sea, an autumn farm and a snowy
/// winter grove, each with its own fruit. Each completed session plants
/// one tree in neat rows (see domain/orchard.dart); every ten trees merge
/// into a grove. Locked zones stay under fog until their first fruit
/// opens. Light follows the real time of day.
class OrchardRenderer extends FreeRenderer {
  OrchardRenderer({
    required super.scene,
    required super.sprites,
    required super.emoji,
    required super.labels,
  });

  /// Harvests (tree key → wall time). Visual only, kept while the app runs.
  static final _harvested = <String, DateTime>{};
  static double? _lastTapHandled;

  static const _fruitColor = {
    'apple': Color(0xFFE53935),
    'orange': Color(0xFFFB8C00),
    'cherry': Color(0xFFB71C1C),
    'pear': Color(0xFFC0CA33),
    'peach': Color(0xFFFFAB91),
    'lemon': Color(0xFFFDD835),
    'mango': Color(0xFFFFB300),
    'coconut': Color(0xFF795548),
    'apricot': Color(0xFFF9A23B),
    'plum': Color(0xFF5E2A6E),
    'fig': Color(0xFF6A3A5C),
    'pomegranate': Color(0xFFC62828),
    'mandarin': Color(0xFFF57C00),
  };

  @override
  List<Color> get backdrop => [const Color(0xFF9FD3F2), c('grass', 0xFF8CC86A)];

  /// Open on the fruit being grown (its own zone), else the first orchard.
  @override
  (double, double) get focus {
    final pl = scene.plots.where((p) => p.isSelected).firstOrNull?.level.place;
    return pl == null ? (0.14, 0.5) : (pl.x + 0.05, pl.y);
  }

  Color c(String name, int fallback) => color(name, Color(fallback));

  Offset pt(Pt q) => Offset(q.$1 * w, q.$2 * h);

  double get treeSize => 0.03 * w;

  Season _season(SceneFrame f) => f.realSeasons
      ? OrchardRules.seasonFor(f.now, southern: f.southern)
      : Season.summer;

  /// Each zone is one season all year; any other zone follows the calendar.
  Season _seasonOf(String zone, SceneFrame f) => switch (zone) {
        'spring' => Season.spring,
        'summer' || 'tropical' => Season.summer,
        'autumn' => Season.autumn,
        'winter' => Season.winter,
        _ => _season(f),
      };

  List<OrchardTree> _trees(SceneFrame f) {
    final growing = scene.plots.where((pl) => pl.status == PlotStatus.construction).firstOrNull;
    return OrchardRules.layout(scene, scene.history, f.now,
        growingFraction: growing == null ? null : _fractionOf(growing));
  }

  /// The construction stage tells us roughly how far the session is.
  double _fractionOf(PlotView p) => switch (p.stage) {
        BuildStage.foundation => 0.15,
        BuildStage.half => 0.5,
        _ => 0.9,
      };

  @override
  CustomPainter background(SceneFrame f) =>
      FnPainter((cv, s) => _paintLand(cv, f), key: (paintKey, _season(f), OrchardRules.dayLightAt(f.now)),
          repaint: f.animate ? f.clock : null);

  @override
  CustomPainter foreground(SceneFrame f) =>
      FnPainter((cv, s) => _paintTrees(cv, f), key: (paintKey, _season(f)), repaint: f.repaint);

  // ------------------------------------------------------------------ land

  void _paintLand(Canvas canvas, SceneFrame f) {
    final t = f.animate ? f.t : 0.0;
    final light = OrchardRules.dayLightAt(f.now);
    final skyH = h * 0.32;
    final sky = switch (light) {
      DayLight.morning => [const Color(0xFFBDE3F7), const Color(0xFFFFE7C2)],
      DayLight.noon => [const Color(0xFF7FC6F2), const Color(0xFFD9F0FF)],
      DayLight.sunset => [const Color(0xFF7A5BA6), const Color(0xFFF49A73), const Color(0xFFFFD39B)],
    };
    canvas.drawRect(Rect.fromLTWH(0, 0, w, skyH),
        Paint()..shader = ui.Gradient.linear(Offset.zero, Offset(0, skyH), sky, evenStops(sky.length)));
    final sun = switch (light) {
      DayLight.morning => Offset(w * 0.15, h * 0.12),
      DayLight.noon => Offset(w * 0.5, h * 0.06),
      DayLight.sunset => Offset(w * 0.85, h * 0.24),
    };
    canvas.drawCircle(sun, h * 0.1,
        Paint()..shader = ui.Gradient.radial(sun, h * 0.1, [const Color(0xAAFFF6D0), const Color(0x00FFF6D0)]));
    canvas.drawCircle(sun, h * 0.03, Paint()..color = const Color(0xFFFFF1B8));
    for (final (i, (x0, y0, s)) in Motion.scatter(spec.seed + 2, 7).indexed) {
      final x = ((x0 + Motion.drift(t, 0.002 + s * 0.002)) % 1.1 - 0.05) * w;
      _cloud(canvas, Offset(x, h * (0.05 + y0 * 0.14)), 60 + s * 50, i);
    }

    // Four seasons side by side, left to right: spring, summer, autumn,
    // winter. Each zone keeps its season all year, whatever the calendar.
    final spring = spec.region('spring')!, summer = spec.region('summer')!;
    final autumn = spec.region('autumn')!, winter = spec.region('winter')!;
    double x0(FreeRegion z) => (z.x - z.rx) * w;
    double x1(FreeRegion z) => (z.x + z.rx) * w;
    final seaColor = c('sea', 0xFF3FB7D6);

    // Far away: blossoming hills, the summer sea, rust-red hills, snowy peaks.
    void hills(double a, double b, Color col, double amp, double base) {
      final p = Path()..moveTo(a, skyH + 4);
      for (var x = a; x <= b; x += 20) {
        p.lineTo(x, skyH - base - amp * (0.5 + 0.5 * math.sin(x / 150)) - amp * 0.4 * math.sin(x / 57));
      }
      p
        ..lineTo(b, skyH + 4)
        ..close();
      canvas.drawPath(p, Paint()..color = col);
    }

    hills(0, x1(spring), const Color(0xFF9CCB8A), 26, 10);
    for (final (x, y, s) in Motion.scatter(spec.seed + 3, 26)) {
      canvas.drawCircle(Offset(x * x1(spring), skyH - 6 - y * 30), 3 + s * 4,
          Paint()..color = (s > 0.5 ? const Color(0xFFF6C1D6) : Colors.white).withValues(alpha: 0.85));
    }
    // The summer sea: a calm band whose ends slope into the shores, so no
    // hard corner shows next to the hills.
    final sa = x0(summer) - 40, sb = x1(summer) + 40, shore = (sb - sa) * 0.12;
    canvas.drawPath(
      Path()
        ..moveTo(sa, skyH + 4)
        ..quadraticBezierTo(sa + shore * 0.5, skyH - 22, sa + shore, skyH - 22)
        ..lineTo(sb - shore, skyH - 22)
        ..quadraticBezierTo(sb - shore * 0.5, skyH - 22, sb, skyH + 4)
        ..close(),
      Paint()
        ..shader = ui.Gradient.linear(Offset(0, skyH - 22), Offset(0, skyH + 4),
            [Color.lerp(seaColor, Colors.white, 0.25)!, seaColor]),
    );
    hills(x0(autumn), x1(autumn), const Color(0xFFC9874A), 28, 8);
    hills(x0(autumn), x1(autumn), const Color(0xFFAD5F35), 14, 0);
    final peaks = Path()..moveTo(x0(winter), skyH + 4);
    for (var i = 0; i <= 8; i++) {
      final x = x0(winter) + (x1(winter) - x0(winter)) * i / 8;
      peaks.lineTo(x, skyH - (i.isEven ? 20 : 70 + 20 * math.sin(i * 1.7)));
    }
    peaks
      ..lineTo(x1(winter), skyH + 4)
      ..close();
    canvas.drawPath(peaks, Paint()..color = const Color(0xFFB8C7D9));
    canvas.save();
    canvas.clipPath(peaks);
    canvas.drawRect(Rect.fromLTRB(x0(winter), 0, x1(winter), skyH - 40), Paint()..color = Colors.white);
    canvas.restore();

    // The ground blends from one season into the next.
    final grounds = [
      const Color(0xFF93D16F), const Color(0xFFC7D46A), const Color(0xFFC79A55), const Color(0xFFEFF4F9),
    ];
    final stops = [for (final z in [spring, summer, autumn, winter]) z.x];
    canvas.drawRect(Rect.fromLTRB(0, skyH, w, h),
        Paint()..shader = ui.Gradient.linear(Offset.zero, Offset(w, 0), grounds, stops));
    canvas.drawRect(Rect.fromLTRB(0, skyH, w, h),
        Paint()
          ..shader = ui.Gradient.linear(Offset(0, skyH), Offset(0, h),
              [Colors.transparent, Colors.black.withValues(alpha: 0.12)]));

    // Spring: wild flowers and drifting petals.
    for (final (i, (x, y, s)) in Motion.scatter(spec.seed + 11, 70).indexed) {
      final o = Offset(x0(spring) + x * (x1(spring) - x0(spring)), skyH + 20 + y * (h - skyH - 20));
      final col = [const Color(0xFFFFFFFF), const Color(0xFFF48FB1), const Color(0xFFFFE082), const Color(0xFFCE93D8)][i % 4];
      canvas.drawCircle(o, 3 + s * 3, Paint()..color = col);
    }
    for (final (i, (x, y, s)) in Motion.scatter(spec.seed + 12, 14).indexed) {
      final k = (t * (0.03 + s * 0.02) + y) % 1;
      final o = Offset(x0(spring) + ((x + k * 0.3) % 1) * (x1(spring) - x0(spring)), h * (0.1 + k * 0.7));
      canvas.drawOval(Rect.fromCenter(center: o, width: 9, height: 6),
          Paint()..color = (i.isEven ? const Color(0xFFF8BBD0) : Colors.white).withValues(alpha: 0.9));
    }
    // Summer: sunflowers and ripe wheat.
    for (final (i, (x, y, s)) in Motion.scatter(spec.seed + 21, 50).indexed) {
      final o = Offset(x0(summer) + x * (x1(summer) - x0(summer)), skyH + 30 + y * (h - skyH - 30));
      if (i % 3 == 0) {
        canvas.drawLine(o, o - Offset(0, 18 + s * 10), Paint()..color = const Color(0xFF558B2F)..strokeWidth = 3);
        canvas.drawCircle(o - Offset(0, 20 + s * 10), 7 + s * 3, Paint()..color = const Color(0xFFFFC107));
        canvas.drawCircle(o - Offset(0, 20 + s * 10), 3 + s, Paint()..color = const Color(0xFF6D4C41));
      } else {
        for (var k = -1; k <= 1; k++) {
          canvas.drawLine(o + Offset(k * 3.0, 0), o + Offset(k * 5.0, -14 - s * 8),
              Paint()
                ..color = const Color(0xFFD4B455)
                ..strokeWidth = 2
                ..strokeCap = StrokeCap.round);
        }
      }
    }
    // Autumn: fallen leaves and a few pumpkins.
    for (final (i, (x, y, s)) in Motion.scatter(spec.seed + 31, 90).indexed) {
      final o = Offset(x0(autumn) + x * (x1(autumn) - x0(autumn)), skyH + 20 + y * (h - skyH - 20));
      final col = [const Color(0xFFD84315), const Color(0xFFF9A825), const Color(0xFF8D6E63), const Color(0xFFBF360C)][i % 4];
      canvas.drawOval(Rect.fromCenter(center: o, width: 8 + s * 6, height: 5 + s * 3), Paint()..color = col);
    }
    for (final (x, y, s) in Motion.scatter(spec.seed + 32, 6)) {
      final o = Offset(x0(autumn) + (0.1 + x * 0.8) * (x1(autumn) - x0(autumn)), h * (0.7 + y * 0.25));
      canvas.drawOval(Rect.fromCenter(center: o, width: 26 + s * 10, height: 18 + s * 6), Paint()..color = const Color(0xFFEF6C00));
      canvas.drawLine(o - Offset(0, 9 + s * 3), o - Offset(-3, 15 + s * 3), Paint()..color = const Color(0xFF4E342E)..strokeWidth = 3);
    }
    // Winter: soft drifts, tufts of grass through the snow, falling snow.
    for (final (i, (x, y, s)) in Motion.scatter(spec.seed + 41, 18).indexed) {
      final k = (t * (0.04 + s * 0.03) + y) % 1;
      final o = Offset(x0(winter) + ((x + math.sin(k * 6 + i) * 0.02) % 1) * (x1(winter) - x0(winter)), h * k);
      canvas.drawCircle(o, 2.5 + s * 2, Paint()..color = Colors.white.withValues(alpha: 0.9));
    }
    {
      final tx1 = x1(winter) - x0(winter);
      for (final (x, y, s) in Motion.scatter(spec.seed + 40, 40)) {
        // Soft blue drifts and a few tufts of grass poking through the snow.
        final o = Offset(x0(winter) + x * tx1, skyH + y * (h - skyH));
        canvas.drawOval(Rect.fromCenter(center: o, width: 60 + s * 80, height: 14 + s * 12),
            Paint()
              ..color = const Color(0xFFBFD3E6).withValues(alpha: 0.55)
              ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6));
        if (s > 0.6) {
          for (var k = -1; k <= 1; k++) {
            canvas.drawLine(o + Offset(k * 4.0, 0), o + Offset(k * 7.0, -10 - s * 6),
                Paint()
                  ..color = const Color(0xFF7FA36A)
                  ..strokeWidth = 2
                  ..strokeCap = StrokeCap.round);
          }
        }
      }
    }
    // A little sailboat crosses the summer sea.
    final bx = x0(summer) + ((t * 0.004) % 1) * (x1(summer) - x0(summer));
    final by = skyH - 14;
    canvas.drawPath(
        Path()
          ..moveTo(bx - 16, by)
          ..lineTo(bx + 16, by)
          ..lineTo(bx + 10, by + 7)
          ..lineTo(bx - 10, by + 7)
          ..close(),
        Paint()..color = const Color(0xFF6D4C41));
    canvas.drawPath(
        Path()
          ..moveTo(bx, by - 2)
          ..lineTo(bx, by - 30)
          ..lineTo(bx + 14, by - 4)
          ..close(),
        Paint()..color = Colors.white);

    // Paths and lanterns.
    for (final line in spec.paths) {
      final path = Path()..moveTo(pt(line.first).dx, pt(line.first).dy);
      for (var i = 1; i < line.length; i++) {
        final a = pt(line[i - 1]), b = pt(line[i]);
        final m = (a + b) / 2;
        path.quadraticBezierTo(a.dx, a.dy, m.dx, m.dy);
      }
      path.lineTo(pt(line.last).dx, pt(line.last).dy);
      canvas.drawPath(
          path,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 30
            ..strokeCap = StrokeCap.round
            ..color = const Color(0xFFD9B98A));
    }
    for (final l in spec.lanterns) {
      final o = pt(l);
      canvas.drawLine(o, o - const Offset(0, 40),
          Paint()
            ..color = const Color(0xFF4A3B2C)
            ..strokeWidth = 4);
      canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: o - const Offset(0, 46), width: 14, height: 16), const Radius.circular(3)),
          Paint()..color = const Color(0xFFFFE3A3));
    }

    for (final d in spec.decorations) {
      _decoration(canvas, d, t, f);
    }
  }

  void _cloud(Canvas canvas, Offset c0, double r, int i) {
    final paint = Paint()..color = Colors.white.withValues(alpha: 0.8);
    for (final (dx, dy, k) in [(-0.6, 0.1, 0.55), (0.0, -0.15, 0.75), (0.6, 0.1, 0.5)]) {
      canvas.drawCircle(c0 + Offset(dx * r, dy * r), r * k * 0.6, paint);
    }
  }

  void _decoration(Canvas canvas, FreeDecoration d, double t, SceneFrame f) {
    final o = pt((d.x, d.y));
    final s = d.size * w;
    switch (d.type) {
      case 'windmill':
        canvas.drawPath(
            Path()
              ..moveTo(o.dx - s * 0.25, o.dy)
              ..lineTo(o.dx + s * 0.25, o.dy)
              ..lineTo(o.dx + s * 0.15, o.dy - s * 1.2)
              ..lineTo(o.dx - s * 0.15, o.dy - s * 1.2)
              ..close(),
            Paint()..color = const Color(0xFFEFE6D8));
        final hub = o - Offset(0, s * 1.2);
        canvas.save();
        canvas.translate(hub.dx, hub.dy);
        canvas.rotate(Motion.spin(t, 6));
        for (var i = 0; i < 4; i++) {
          canvas.rotate(math.pi / 2);
          canvas.drawRect(Rect.fromLTWH(-6, 0, 12, s * 0.75), Paint()..color = const Color(0xFF8D6E63));
          canvas.drawRect(Rect.fromLTWH(-4, s * 0.15, 18, s * 0.55), Paint()..color = const Color(0xFFF5F0E6));
        }
        canvas.restore();
        canvas.drawCircle(hub, 8, Paint()..color = const Color(0xFF5D4037));
      case 'barn':
        final body = Rect.fromLTRB(o.dx - s * 0.6, o.dy - s * 0.8, o.dx + s * 0.6, o.dy);
        canvas.drawRect(body, Paint()..color = const Color(0xFFC0392B));
        canvas.drawPath(
            Path()
              ..moveTo(body.left - 10, body.top)
              ..lineTo(o.dx, body.top - s * 0.5)
              ..lineTo(body.right + 10, body.top)
              ..close(),
            Paint()..color = const Color(0xFF7B241C));
        canvas.drawRect(Rect.fromCenter(center: Offset(o.dx, o.dy - s * 0.25), width: s * 0.4, height: s * 0.5),
            Paint()..color = const Color(0xFFF5F0E6));
        final win = Rect.fromCenter(center: Offset(o.dx, body.top - s * 0.1), width: s * 0.22, height: s * 0.18);
        final e = f.evening.value;
        canvas.drawRect(win, Paint()..color = Color.lerp(const Color(0xFF5D4037), const Color(0xFFFFD27A), e)!);
      case 'hive':
        for (var i = 0; i < 3; i++) {
          canvas.drawRRect(
              RRect.fromRectAndRadius(Rect.fromCenter(center: o - Offset(0, i * s * 0.55), width: s * (1.4 - i * 0.25), height: s * 0.6),
                  Radius.circular(s * 0.3)),
              Paint()..color = Color.lerp(const Color(0xFFF2B33D), const Color(0xFFE0A030), i / 3)!);
        }
      case 'well':
        canvas.drawOval(Rect.fromCenter(center: o, width: s * 1.6, height: s * 0.7), Paint()..color = const Color(0xFF9E9E9E));
        canvas.drawOval(Rect.fromCenter(center: o - Offset(0, 4), width: s * 1.1, height: s * 0.4), Paint()..color = const Color(0xFF37474F));
        canvas.drawLine(o + Offset(-s * 0.7, 0), o + Offset(-s * 0.7, -s * 1.3), Paint()..color = const Color(0xFF6D4C41)..strokeWidth = 5);
        canvas.drawLine(o + Offset(s * 0.7, 0), o + Offset(s * 0.7, -s * 1.3), Paint()..color = const Color(0xFF6D4C41)..strokeWidth = 5);
        canvas.drawPath(
            Path()
              ..moveTo(o.dx - s, o.dy - s * 1.25)
              ..lineTo(o.dx, o.dy - s * 1.8)
              ..lineTo(o.dx + s, o.dy - s * 1.25)
              ..close(),
            Paint()..color = const Color(0xFF8D6E63));
      case 'fence':
        final rail = Paint()
          ..color = const Color(0xFF8D6E63)
          ..strokeWidth = 5;
        canvas.drawLine(o - Offset(s / 2, 20), o + Offset(s / 2, -20), rail);
        canvas.drawLine(o - Offset(s / 2, 8), o + Offset(s / 2, -8), rail);
        for (var x = -s / 2; x <= s / 2; x += 28) {
          canvas.drawLine(o + Offset(x, 0), o + Offset(x, -30), rail..strokeWidth = 6);
        }
        // A bird on the fence.
        final bob = f.animate ? math.sin(f.t * 3).abs() * 3 : 0.0;
        canvas.drawOval(Rect.fromCenter(center: o + Offset(s * 0.2, -38 - bob), width: 22, height: 14), Paint()..color = const Color(0xFF5C6BC0));
        canvas.drawCircle(o + Offset(s * 0.2 + 10, -44 - bob), 6, Paint()..color = const Color(0xFF5C6BC0));
      case 'pot':
        canvas.drawPath(
            Path()
              ..moveTo(o.dx - s, o.dy - s * 1.4)
              ..lineTo(o.dx + s, o.dy - s * 1.4)
              ..lineTo(o.dx + s * 0.7, o.dy)
              ..lineTo(o.dx - s * 0.7, o.dy)
              ..close(),
            Paint()..color = const Color(0xFFC0673A));
      case 'palm':
        _palm(canvas, o, s, f.animate ? f.t : 0, Season.summer);
      case 'hammock':
        final a = o - Offset(s / 2, s * 0.4), b = o + Offset(s / 2, -s * 0.4);
        canvas.drawPath(
            Path()
              ..moveTo(a.dx, a.dy)
              ..quadraticBezierTo(o.dx, o.dy + s * 0.2, b.dx, b.dy),
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 10
              ..color = const Color(0xFFFF7043));
    }
  }

  // ----------------------------------------------------------------- trees

  void _paintTrees(Canvas canvas, SceneFrame f) {
    final t = f.animate ? f.t : 0.0;
    final trees = _trees(f);
    final tap = f.lastTap.value;
    final tapped = tap?.pos == null ? null : _nearest(trees, tap!.pos!);
    final tapAge = tap == null ? 99.0 : t - tap.at;

    // A tap on a ripe tree harvests it (visual only), once per tap.
    if (tap != null && tapped != null && _lastTapHandled != tap.at && _ripe(tapped, f)) {
      _lastTapHandled = tap.at;
      _harvested[_key(tapped)] = f.now;
    }

    // Signs for fruits that have no tree yet.
    for (final plot in scene.plots) {
      final pl = plot.level.place;
      if (pl == null || trees.any((tr) => tr.levelId == plot.level.id)) continue;
      final o = pt((pl.x, pl.y));
      if (plot.status == PlotStatus.locked) {
        final label = labels[plot.level.id];
        final ghost = OrchardTree(
            levelId: plot.level.id, slot: 0, x: pl.x, y: pl.y, count: 1,
            plantedAt: f.now, maturity: Maturity.full);
        paintGhost(canvas, null, () => _fullTree(canvas, plot.level.sprite ?? '',
            _seasonOf(plot.level.place!.region ?? 'temperate', f), o, treeSize * 0.55, 0,
            fruit: true, f: f, t: ghost));
        if (label != null) {
          drawLockTag(canvas, emoji, label, o.dx, o.dy - 64,
              fontSize: 18, hits: lockTagHits, id: plot.level.id);
        }
      } else {
        _prop(canvas, 'sprout', '🌱', o.dx, o.dy + 4, 30);
        if (plot.isSelected) {
          canvas.drawOval(Rect.fromCenter(center: o, width: 70, height: 26),
              Paint()
                ..style = PaintingStyle.stroke
                ..strokeWidth = 3
                ..color = Colors.white.withValues(alpha: 0.8));
        }
      }
    }

    // Butterflies and bees.
    if (f.animate) {
      for (var i = 0; i < 3; i++) {
        final m = Motion.swim(t: t, seed: 70 + i, xMin: 0.02, xMax: 0.42, yMin: 0.38, yMax: 0.7);
        final o = pt((m.x, m.y));
        final flap = math.sin(t * 14 + i).abs();
        final col = [const Color(0xFFFFB74D), const Color(0xFF64B5F6), const Color(0xFFF48FB1)][i];
        canvas.drawOval(Rect.fromCenter(center: o - Offset(6 * flap, 0), width: 10 * flap + 2, height: 12), Paint()..color = col);
        canvas.drawOval(Rect.fromCenter(center: o + Offset(6 * flap, 0), width: 10 * flap + 2, height: 12), Paint()..color = col);
      }
      for (final d in spec.decorations.where((d) => d.type == 'hive')) {
        for (var i = 0; i < 2; i++) {
          final a = t * (2 + i) + i * 3;
          final o = pt((d.x, d.y)) + Offset(math.cos(a) * 30, -30 + math.sin(a * 1.3) * 18);
          canvas.drawOval(Rect.fromCenter(center: o, width: 9, height: 6), Paint()..color = const Color(0xFF3E2723));
          canvas.drawOval(Rect.fromCenter(center: o, width: 5, height: 6), Paint()..color = const Color(0xFFFFD54F));
        }
      }
    }

    for (final tree in trees) {
      final plot = scene.plotFor(tree.levelId)!;
      final kind = plot.level.sprite ?? '';
      final zone = plot.level.place!.region ?? 'temperate';
      final base = pt((tree.x, tree.y));
      var shake = 0.0;
      if (identical(tree, tapped) && tapAge < 0.9) shake = math.sin(tapAge * 30) * 0.08 * (1 - tapAge / 0.9);
      canvas.save();
      final isNew = f.isCelebrating(tree.levelId) && tree == trees.lastWhere((x) => x.levelId == tree.levelId);
      if (isNew) {
        final s = f.popScale(tree.levelId);
        canvas.translate(base.dx, base.dy);
        canvas.scale(s, s);
        canvas.translate(-base.dx, -base.dy);
      }
      _tree(canvas, tree, kind, _seasonOf(zone, f), base, shake, f, sparkle: isNew);
      canvas.restore();
      if (identical(tree, tapped) && tapAge < 0.9) {
        for (var i = 0; i < 2; i++) {
          canvas.drawOval(
              Rect.fromCenter(center: base + Offset((i - 0.5) * 30, -treeSize + tapAge * 90), width: 10, height: 6),
              Paint()..color = const Color(0xFF6DAF4E).withValues(alpha: 1 - tapAge));
        }
      }
    }

    // Fog over zones that are not open yet (and lifting where one just opened).
    final open = OrchardRules.openZones(scene);
    for (final z in spec.regions) {
      final lifting = f.revealing.contains(z.id);
      if (open.contains(z.id) && !lifting) continue;
      final a = lifting ? (1 - f.reveal.value) : 1.0;
      if (a <= 0.001) continue;
      // A soft bank of mist: feathered edges, rolling puffs, the land still
      // faintly visible underneath so the locked zone reads as "to explore".
      final rect = Rect.fromLTRB((z.x - z.rx) * w, h * 0.14, (z.x + z.rx) * w, h);
      final soft = MaskFilter.blur(BlurStyle.normal, rect.width * 0.06);
      canvas.drawRRect(
          RRect.fromRectAndRadius(rect.deflate(rect.width * 0.04), Radius.circular(rect.width * 0.2)),
          Paint()
            ..maskFilter = soft
            ..shader = ui.Gradient.linear(rect.topCenter, rect.bottomCenter, [
              const Color(0xFFF4F7FA).withValues(alpha: 0.0),
              const Color(0xFFF4F7FA).withValues(alpha: 0.62 * a),
              const Color(0xFFEAF0F4).withValues(alpha: 0.7 * a),
            ], [0.0, 0.25, 1.0]));
      final puff = Paint()..maskFilter = MaskFilter.blur(BlurStyle.normal, 26);
      for (final (x, y, s) in Motion.scatter(z.id.hashCode, 18)) {
        final drift = f.animate ? math.sin(f.t * 0.25 + s * 6) * 24 : 0.0;
        final c = Offset(rect.left + (0.08 + x * 0.84) * rect.width + drift, rect.top + (0.08 + y * 0.9) * rect.height);
        canvas.drawCircle(c, 50 + s * 70, puff..color = Colors.white.withValues(alpha: (0.3 + 0.2 * s) * a));
      }
    }

    // Break: evening light, lanterns and fireflies.
    final e = f.evening.value;
    if (e > 0.001) {
      canvas.drawRect(Offset.zero & size, Paint()..color = const Color(0xFF1A1640).withValues(alpha: 0.5 * e));
      for (final l in spec.lanterns) {
        final o = pt(l) - const Offset(0, 46);
        canvas.drawCircle(o, 70,
            Paint()..shader = ui.Gradient.radial(o, 70, [const Color(0xFFFFD27A).withValues(alpha: 0.5 * e), const Color(0x00FFD27A)]));
      }
      for (final d in spec.decorations.where((d) => d.type == 'barn')) {
        final o = pt((d.x, d.y)) - Offset(0, d.size * w * 0.9);
        canvas.drawCircle(o, 50,
            Paint()..shader = ui.Gradient.radial(o, 50, [const Color(0xFFFFD27A).withValues(alpha: 0.6 * e), const Color(0x00FFD27A)]));
      }
      for (final (i, (x0, y0, s)) in Motion.scatter(spec.seed + 61, 30).indexed) {
        final o = pt((x0 * 0.46 + 0.01 * math.sin(t * (0.6 + s) + i), 0.36 + y0 * 0.34));
        final blink = 0.5 + 0.5 * math.sin(t * (2 + s * 3) + i);
        canvas.drawCircle(o, 8,
            Paint()..shader = ui.Gradient.radial(o, 8, [const Color(0xFFE8FF8A).withValues(alpha: 0.6 * e * blink), const Color(0x00E8FF8A)]));
      }
    }

    // Celebration over the newest tree.
    final cel = f.celebration;
    if (cel != null) {
      final mine = trees.where((x) => x.levelId == cel.levelId);
      if (mine.isNotEmpty) {
        final o = pt((mine.last.x, mine.last.y));
        paintCelebration(canvas, f, o.dx, o.dy - treeSize * 1.4);
      }
    }
  }

  String _key(OrchardTree t) => '${t.levelId}#${t.slot}';

  bool _ripe(OrchardTree t, SceneFrame f) =>
      t.stage == null &&
      !t.wilted &&
      (t.maturity == Maturity.full || t.maturity == Maturity.grand || t.isGrove);

  bool _hasFruit(OrchardTree t, SceneFrame f) {
    final when = _harvested[_key(t)];
    return when == null || f.now.difference(when) > const Duration(hours: 1);
  }

  OrchardTree? _nearest(List<OrchardTree> trees, Offset q) {
    OrchardTree? best;
    var bestD = double.infinity;
    for (final t in trees) {
      final d = (pt((t.x, t.y)) - Offset(0, treeSize * 0.6) - q).distance;
      if (d < bestD) {
        best = t;
        bestD = d;
      }
    }
    return bestD <= treeSize * 1.1 ? best : null;
  }

  @override
  PlotView? hitTest(Offset p, SceneFrame f) {
    final t = _nearest(_trees(f), p);
    if (t != null) return scene.plotFor(t.levelId);
    for (final plot in scene.plots) {
      if (homeRect(plot).contains(p)) return plot;
    }
    return null;
  }

  @override
  DateTime? itemDateAt(Offset p, SceneFrame f) {
    final t = _nearest(_trees(f), p);
    return t == null || t.stage != null ? null : t.plantedAt;
  }

  @override
  Rect homeRect(PlotView p) {
    final pl = p.level.place;
    if (pl == null) return Rect.zero;
    final (cols, rows, dx, dy) = pl.grid;
    final a = pt((pl.x, pl.y)), b = pt((pl.x + (cols - 0.5) * dx, pl.y + (rows - 1) * dy));
    return Rect.fromPoints(a - Offset(treeSize * 0.6, treeSize * 1.4), b + Offset(treeSize * 0.6, 10));
  }

  void _tree(Canvas canvas, OrchardTree t, String kind, Season season, Offset base, double shake,
      SceneFrame f, {bool sparkle = false}) {
    final grow = switch (t.maturity) {
      Maturity.young => 0.7,
      Maturity.growing => 0.85,
      Maturity.full => 1.0,
      Maturity.grand => 1.15,
    };
    final r = treeSize * 0.55 * grow;
    canvas.drawOval(Rect.fromCenter(center: base + const Offset(0, 4), width: r * 2.2, height: r * 0.5),
        Paint()..color = Colors.black.withValues(alpha: 0.15));

    // Growing in the current session.
    if (t.stage case final stage?) {
      switch (stage) {
        case TreeStage.pit:
          canvas.drawOval(Rect.fromCenter(center: base, width: r * 1.6, height: r * 0.6), Paint()..color = const Color(0xFF6D4C41));
        case TreeStage.seed:
          canvas.drawOval(Rect.fromCenter(center: base, width: r * 1.6, height: r * 0.6), Paint()..color = const Color(0xFF6D4C41));
          canvas.drawOval(Rect.fromCenter(center: base - const Offset(0, 4), width: 12, height: 8), Paint()..color = const Color(0xFFD7B98E));
        case TreeStage.sprout:
          canvas.drawOval(Rect.fromCenter(center: base, width: r * 1.4, height: r * 0.5), Paint()..color = const Color(0xFF8D6E63));
          canvas.drawLine(base, base - Offset(0, r * 0.7), Paint()..color = const Color(0xFF4CAF50)..strokeWidth = 3);
          for (final s in [-1.0, 1.0]) {
            canvas.drawOval(Rect.fromCenter(center: base - Offset(-s * 9, r * 0.7), width: 18, height: 9), Paint()..color = const Color(0xFF66BB6A));
          }
        case TreeStage.sapling:
          _trunk(canvas, base, r * 0.6);
          canvas.drawCircle(base - Offset(0, r * 1.0), r * 0.5, Paint()..color = const Color(0xFF7CB342));
        case TreeStage.tree:
          _fullTree(canvas, kind, season, base, r, shake, fruit: true, f: f, t: t);
      }
      return;
    }

    if (t.wilted) {
      // Dry and leafless, a bucket waiting next to it.
      _trunk(canvas, base, r * 0.8, color: const Color(0xFF8D6E63));
      final branch = Paint()
        ..color = const Color(0xFF8D6E63)
        ..strokeWidth = 3;
      canvas.drawLine(base - Offset(0, r * 1.1), base - Offset(r * 0.5, r * 1.6), branch);
      canvas.drawLine(base - Offset(0, r * 1.2), base - Offset(-r * 0.5, r * 1.7), branch);
      _prop(canvas, 'bucket', '🪣', base.dx + r * 0.9, base.dy + 2, 26);
      return;
    }

    if (t.isGrove) {
      for (final (dx, dy, k) in [(-0.7, -0.15, 0.85), (0.7, -0.1, 0.85), (0.0, 0.0, 1.0)]) {
        _fullTree(canvas, kind, season, base + Offset(dx * r, dy * r), r * k, shake,
            fruit: _hasFruit(t, f), f: f, t: t);
      }
      drawPill(canvas, emoji, '×${t.count}', base.dx + r * 1.2, base.dy - r * 2.2, fontSize: 18);
    } else {
      _fullTree(canvas, kind, season, base, r, shake, fruit: _hasFruit(t, f), f: f, t: t);
    }

    // Just harvested: a basket of fruit at the foot of the tree.
    final when = _harvested[_key(t)];
    if (when != null && f.now.difference(when) < const Duration(seconds: 4)) {
      _prop(canvas, 'basket', '🧺', base.dx + r * 1.1, base.dy + 6, 32);
    }
    if (sparkle) {
      for (var i = 0; i < 6; i++) {
        final a = f.celebrate.value * 6 + i;
        canvas.drawCircle(base - Offset(0, r * 1.4) + Offset(math.cos(a), math.sin(a)) * r * 1.3, 3,
            Paint()..color = const Color(0xFFFFF59D));
      }
    }
  }

  void _trunk(Canvas canvas, Offset base, double r, {Color color = const Color(0xFF795548)}) {
    canvas.drawLine(base, base - Offset(0, r * 1.4),
        Paint()
          ..color = color
          ..strokeWidth = math.max(4, r * 0.25)
          ..strokeCap = StrokeCap.round);
  }

  void _fullTree(Canvas canvas, String kind, Season season, Offset base, double r, double shake,
      {required bool fruit, required SceneFrame f, required OrchardTree t}) {
    final time = f.animate ? f.t : 0.0;
    final sway = math.sin(time * 1.3 + base.dx * 0.01) * 0.025 + shake;
    canvas.save();
    canvas.translate(base.dx, base.dy);
    canvas.rotate(sway);
    canvas.translate(-base.dx, -base.dy);
    // The palm is drawn by hand only if its rendered picture is missing.
    if (kind == 'coconut' && sprites['tree_coconut'] == null) {
      _palm(canvas, base, r * 2.2, time, season);
      if (fruit) {
        for (final dx in [-6.0, 4.0, 12.0]) {
          canvas.drawCircle(base - Offset(-dx + 4, r * 3.0), 6, Paint()..color = _fruitColor[kind]!);
        }
      }
      canvas.restore();
      return;
    }
    // A rendered tree for this fruit and season, when the app has one.
    // Grown trees bear their fruit in their own season: blossom while young
    // in spring, autumn leaves with fruit, citrus glowing in the snow.
    final ripe = fruit && t.maturity != Maturity.young;
    final img = sprites['tree_$kind${switch (season) {
          Season.spring => ripe ? '' : '_spring',
          Season.autumn => ripe ? '_harvest' : '_autumn',
          Season.winter => ripe ? '' : '_winter',
          Season.summer => ripe ? '' : '_leaf',
        }}'] ??
        sprites['tree_$kind${switch (season) {
          Season.spring => '_spring',
          Season.autumn => '_autumn',
          Season.winter => '_winter',
          Season.summer => '',
        }}'];
    if (img != null) {
      final h = r * 3.8;
      drawSprite(canvas, img, base.dx, base.dy + r * 0.05, h * img.width / img.height);
      if (season == Season.autumn && f.animate) _fallingLeaves(canvas, base - Offset(0, r * 2.0), r, time, t);
      canvas.restore();
      return;
    }
    if (kind == 'lemon') {
      canvas.drawPath(
          Path()
            ..moveTo(base.dx - r * 0.7, base.dy - r * 0.7)
            ..lineTo(base.dx + r * 0.7, base.dy - r * 0.7)
            ..lineTo(base.dx + r * 0.5, base.dy)
            ..lineTo(base.dx - r * 0.5, base.dy)
            ..close(),
          Paint()..color = const Color(0xFFC0673A));
      base = base - Offset(0, r * 0.6);
      r *= 0.85;
    }
    _trunk(canvas, base, r);
    final top = base - Offset(0, r * 1.6);
    final canopy = switch (season) {
      Season.autumn => const Color(0xFFE67E22),
      Season.winter => null,
      _ => kind == 'mango' ? const Color(0xFF2E7D32) : const Color(0xFF43A047),
    };
    if (canopy == null) {
      // Winter: bare branches with a little snow.
      final branch = Paint()
        ..color = const Color(0xFF6D4C41)
        ..strokeWidth = 3;
      for (final (dx, dy) in [(-0.7, -0.6), (0.7, -0.5), (0.0, -0.9), (-0.3, -0.4)]) {
        final end = top + Offset(dx * r, dy * r);
        canvas.drawLine(top + Offset(0, r * 0.3), end, branch);
        canvas.drawCircle(end, 4, Paint()..color = Colors.white);
      }
    } else {
      final wide = kind == 'mango' ? 1.3 : 1.0;
      for (final (dx, dy, k) in [(-0.45, 0.1, 0.7), (0.45, 0.1, 0.7), (0.0, -0.25, 0.85)]) {
        canvas.drawOval(
            Rect.fromCenter(center: top + Offset(dx * r * wide, dy * r), width: r * 1.6 * k * wide, height: r * 1.5 * k),
            Paint()..color = Color.lerp(canopy, Colors.white, dy < 0 ? 0.08 : 0)!);
      }
      final rnd = math.Random(t.slot * 13 + t.levelId.hashCode);
      if (season == Season.spring && kind != 'mango') {
        for (var i = 0; i < 12; i++) {
          canvas.drawCircle(top + Offset((rnd.nextDouble() - 0.5) * r * 1.8 * wide, (rnd.nextDouble() - 0.6) * r * 1.2), 3.5,
              Paint()..color = i.isEven ? const Color(0xFFFFFFFF) : const Color(0xFFF8BBD0));
        }
      } else if (fruit && t.maturity != Maturity.young) {
        final n = t.maturity == Maturity.growing ? 4 : 8;
        for (var i = 0; i < n; i++) {
          canvas.drawCircle(top + Offset((rnd.nextDouble() - 0.5) * r * 1.6 * wide, (rnd.nextDouble() - 0.5) * r * 1.1),
              kind == 'cherry' ? 4 : 6, Paint()..color = _fruitColor[kind] ?? Colors.red);
        }
      }
      if (season == Season.autumn && f.animate) _fallingLeaves(canvas, top, r, time, t);
    }
    canvas.restore();
  }

  void _fallingLeaves(Canvas canvas, Offset top, double r, double time, OrchardTree t) {
    for (var i = 0; i < 2; i++) {
      final k = (time * 0.25 + i * 0.5 + t.slot * 0.13) % 1;
      canvas.drawOval(Rect.fromCenter(center: top + Offset(math.sin(k * 8 + i) * r, k * r * 1.8), width: 9, height: 5),
          Paint()..color = const Color(0xFFD35400).withValues(alpha: 1 - k));
    }
  }

  void _palm(Canvas canvas, Offset base, double s, double t, Season season) {
    final top = base + Offset(s * 0.15, -s * 1.3);
    canvas.drawPath(
        Path()
          ..moveTo(base.dx, base.dy)
          ..quadraticBezierTo(base.dx - s * 0.05, base.dy - s * 0.7, top.dx, top.dy),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = math.max(5, s * 0.1)
          ..strokeCap = StrokeCap.round
          ..color = const Color(0xFF8D6E63));
    for (var i = 0; i < 6; i++) {
      final a = -math.pi / 2 + (i - 2.5) * 0.55 + math.sin(t * 1.4 + i) * 0.05;
      final end = top + Offset(math.cos(a) * s * 0.7, math.sin(a) * s * 0.35 + s * 0.18);
      canvas.drawPath(
          Path()
            ..moveTo(top.dx, top.dy)
            ..quadraticBezierTo((top.dx + end.dx) / 2, top.dy - s * 0.15, end.dx, end.dy),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = math.max(4, s * 0.08)
            ..strokeCap = StrokeCap.round
            ..color = const Color(0xFF388E3C));
    }
  }

  /// A rendered prop standing on [bottom], or the emoji when it is missing.
  void _prop(Canvas canvas, String sprite, String fallback, double cx, double bottom, double size) {
    final img = sprites[sprite];
    if (img != null) {
      drawSprite(canvas, img, cx, bottom, size);
    } else {
      emoji.paintCentered(canvas, fallback, cx, bottom - size * 0.5, size);
    }
  }
}
