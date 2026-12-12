import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../../domain/ambient.dart';
import '../../domain/free_scene.dart';
import '../../domain/motion.dart';
import '../../domain/world_scene.dart';
import 'free_renderer.dart';
import 'scene_kit.dart';
import 'scene_renderer.dart';

/// Deep space: a 3-layer parallax star field and nebula behind a small
/// station, with planets on their orbits, a comet, a pulsing star and a
/// spiral galaxy. Everything has a drawn fallback, so it works before art.
/// Ambient life floats in depth layers: tethered astronauts, a drone and
/// satellites on tilted orbits (behind the station for half a lap),
/// tumbling asteroids far away, and now and then a friendly saucer or a
/// faint star whale.
class SpaceRenderer extends FreeRenderer {
  SpaceRenderer({
    required super.scene,
    required super.sprites,
    required super.emoji,
    required super.labels,
  });

  /// Star layers are recorded once per seed and only translated per frame.
  static final _starLayers = <int, List<ui.Picture>>{};
  static final _galaxies = <int, ui.Picture>{};
  static const _layerSpeeds = [0.004, 0.009, 0.017];

  Color get _top => color('top', const Color(0xFF070720));
  Color get _bottom => color('bottom', const Color(0xFF24104A));
  Color get neon => color('neon', const Color(0xFF7CF5FF));

  @override
  List<Color> get backdrop => [_top, _bottom];

  /// Slightly zoomed in on the station, so it sits above the timer panel.
  @override
  double get initialZoom => 1.25;

  @override
  (double, double) get focus => (0.5, 0.47);

  @override
  CustomPainter background(SceneFrame f) => FnPainter(
        (c, s) => _paintSky(c, f),
        key: paintKey,
        repaint: f.animate ? f.clock : null,
      );

  @override
  CustomPainter foreground(SceneFrame f) =>
      FnPainter((c, s) => _paintObjects(c, f), key: paintKey, repaint: f.repaint);

  // ------------------------------------------------------------------- sky

  void _paintSky(Canvas canvas, SceneFrame f) {
    final rect = Offset.zero & size;
    canvas.drawRect(
        rect,
        Paint()
          ..shader = ui.Gradient.linear(Offset.zero, Offset(0, h), [_top, _bottom]));
    canvas.drawPicture(_nebulae[spec.seed] ??= _recordNebula());

    final t = f.animate ? f.t : 0.0;
    final layers = _starLayers[spec.seed] ??= [
      for (var i = 0; i < 3; i++) _recordStars(spec.seed * 10 + i, [70, 40, 18][i], 1.0 + i * 1.1),
    ];
    for (final (i, pic) in layers.indexed) {
      final dx = -Motion.drift(t, _layerSpeeds[i]) * w;
      for (final off in [dx, dx + w]) {
        canvas.save();
        canvas.translate(off, 0);
        canvas.drawPicture(pic);
        canvas.restore();
      }
    }

    if (f.animate) {
      final s = Motion.shootingStar(t, spec.seed);
      if (s.visible) {
        final head = Offset(s.x * w, s.y * h);
        final tail = head - const Offset(170, 68);
        canvas.drawLine(
            tail,
            head,
            Paint()
              ..strokeWidth = 3
              ..strokeCap = StrokeCap.round
              ..shader = ui.Gradient.linear(
                  tail, head, [Colors.white.withValues(alpha: 0), Colors.white]));
      }
    }

    // Faint orbit rings.
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..color = neon.withValues(alpha: 0.10);
    for (final p in scene.plots) {
      final o = p.level.place?.orbit;
      if (o == null) continue;
      canvas.drawOval(
          Rect.fromCenter(
              center: Offset(o.cx * w, o.cy * h), width: o.rx * 2 * w, height: o.ry * 2 * h),
          ring);
    }
  }

  static final _nebulae = <int, ui.Picture>{};

  /// Soft clouds of gas in three colours, a Milky Way band of dust and
  /// tiny stars across the sky, and dark lanes through it. Recorded once.
  ui.Picture _recordNebula() {
    final rec = ui.PictureRecorder();
    final c = Canvas(rec);
    final rnd = math.Random(spec.seed * 31);
    final cols = [
      color('nebula', const Color(0xFF7B4FD6)),
      color('nebula2', const Color(0xFF2EC5CE)),
      const Color(0xFFE05BA8),
    ];
    // Gas: many overlapping blurred puffs around a few centres.
    for (final (cx, cy, k) in [(0.22, 0.28, 0), (0.8, 0.6, 1), (0.42, 0.86, 2), (0.7, 0.18, 0)]) {
      for (var i = 0; i < 14; i++) {
        final o = Offset((cx + (rnd.nextDouble() - 0.5) * 0.35) * w, (cy + (rnd.nextDouble() - 0.5) * 0.22) * h);
        final r = (0.05 + rnd.nextDouble() * 0.12) * w;
        final col = Color.lerp(cols[k], cols[(k + 1) % 3], rnd.nextDouble() * 0.4)!;
        c.drawCircle(
            o,
            r,
            Paint()
              ..color = col.withValues(alpha: 0.07 + rnd.nextDouble() * 0.08)
              ..maskFilter = MaskFilter.blur(BlurStyle.normal, r * 0.6));
      }
    }
    // The Milky Way: a diagonal glow, dense dust, darker lanes.
    final a = Offset(-0.1 * w, 0.95 * h), b = Offset(1.1 * w, 0.05 * h);
    final dir = (b - a) / (b - a).distance;
    final nrm = Offset(-dir.dy, dir.dx);
    c.drawLine(
        a,
        b,
        Paint()
          ..strokeWidth = 0.16 * w
          ..color = const Color(0xFFBFD0FF).withValues(alpha: 0.06)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, 0.06 * w));
    final len = (b - a).distance;
    for (var i = 0; i < 1400; i++) {
      final along = rnd.nextDouble() * len;
      final g = (rnd.nextDouble() + rnd.nextDouble() + rnd.nextDouble() - 1.5) * 0.09 * w;
      final o = a + dir * along + nrm * g;
      c.drawCircle(o, 0.5 + rnd.nextDouble() * 0.9,
          Paint()..color = Colors.white.withValues(alpha: 0.15 + rnd.nextDouble() * 0.35));
    }
    for (var i = 0; i < 9; i++) {
      final o = a + dir * (len * (0.08 + i * 0.1)) + nrm * ((rnd.nextDouble() - 0.5) * 0.04 * w);
      c.drawOval(
          Rect.fromCenter(center: o, width: 0.12 * w, height: 0.025 * w),
          Paint()
            ..color = const Color(0xFF05040F).withValues(alpha: 0.35)
            ..maskFilter = MaskFilter.blur(BlurStyle.normal, 0.012 * w));
    }
    return rec.endRecording();
  }

  ui.Picture _recordStars(int seed, int count, double size) {
    final rec = ui.PictureRecorder();
    final c = Canvas(rec);
    const tints = [Color(0xFFFFFFFF), Color(0xFFCFE0FF), Color(0xFFFFE8C8), Color(0xFFFFD0D8)];
    for (final (i, (x, y, s)) in Motion.scatter(seed, count).indexed) {
      final o = Offset(x * w, y * h);
      final tint = tints[i % tints.length];
      c.drawCircle(o, size * (0.6 + s), Paint()..color = tint.withValues(alpha: 0.35 + 0.6 * s));
      if (s > 0.88) {
        // A bright star: soft halo and four diffraction spikes.
        final r = size * 6 * s;
        c.drawCircle(o, r,
            Paint()..shader = ui.Gradient.radial(o, r, [tint.withValues(alpha: 0.35), tint.withValues(alpha: 0)]));
        final spike = Paint()
          ..strokeWidth = 1.1
          ..strokeCap = StrokeCap.round;
        for (final d in [Offset(r * 1.6, 0), Offset(0, r * 1.6)]) {
          spike.shader = ui.Gradient.linear(o - d, o + d,
              [tint.withValues(alpha: 0), tint.withValues(alpha: 0.8), tint.withValues(alpha: 0)], [0, 0.5, 1]);
          c.drawLine(o - d, o + d, spike);
        }
      }
    }
    return rec.endRecording();
  }

  // --------------------------------------------------------------- objects

  static const _farMotions = {'spin', 'pulse'};

  @override
  bool get ambientShadows => false;

  void _paintObjects(Canvas canvas, SceneFrame f) {
    final t = f.animate ? f.t : 0.0;
    final actors = actorsAt(f);
    final ambient = ambientPoses(f);
    for (final a in ambient) {
      if (a.layer == 0) paintAmbient(canvas, a, f);
    }
    int layer(Actor a) {
      final m = plotOf(a).level.place!.motion;
      return _farMotions.contains(m) ? 0 : (m == 'pass' ? 1 : 2);
    }

    final ordered = [...actors]
      ..sort((a, b) => layer(a) != layer(b) ? layer(a) - layer(b) : a.y.compareTo(b.y));
    for (final a in ordered) {
      if (!a.visible) continue;
      final p = plotOf(a);
      canvas.save();
      popAround(canvas, f, p.level.id, pos(a));
      _actor(canvas, a, p, t, f);
      canvas.restore();
    }
    for (final layer in [1, 2]) {
      for (final a in ambient) {
        if (a.layer == layer) paintAmbient(canvas, a, f);
      }
    }

    // Break: the station slips into a planet's shadow; windows light up.
    final e = f.evening.value;
    if (e > 0.001) {
      canvas.drawRect(Offset.zero & size,
          Paint()..color = const Color(0xFF02020C).withValues(alpha: 0.55 * e));
      for (final a in ordered) {
        if (plotOf(a).level.place!.motion == 'station' && plotOf(a).status != PlotStatus.locked) {
          _windows(canvas, pos(a), radius(a), e, glowOnly: true);
          _crewInside(canvas, pos(a), radius(a), ambient, e);
        }
      }
    }

    for (final a in ordered) {
      final p = plotOf(a);
      if (p.status == PlotStatus.locked) lockLabel(canvas, a);
      starBadge(canvas, a, p);
    }
    celebration(canvas, f, actors);
  }

  void _actor(Canvas canvas, Actor a, PlotView p, double t, SceneFrame f) {
    final c = pos(a);
    final r = radius(a);
    final motion = p.level.place!.motion;

    void drawFull({double alpha = 1, bool dim = false}) {
      final img = sprite(p);
      final needsLayer = alpha < 1 || dim;
      if (needsLayer) {
        canvas.saveLayer(
            Rect.fromCircle(center: c, radius: r * 3),
            Paint()
              ..color = Colors.black.withValues(alpha: alpha)
              ..colorFilter = dim ? grayscale : null);
      }
      if (img != null) {
        drawSpriteCentered(canvas, img, c.dx, c.dy, r * 2);
      } else {
        _drawn(canvas, p, motion, c, r, t, f, dim: dim);
      }
      if (needsLayer) canvas.restore();
    }

    switch (p.status) {
      case PlotStatus.locked:
        paintGhost(canvas, Rect.fromCircle(center: c, radius: r * 3), () {
          final img = sprite(p);
          if (img != null) {
            drawSpriteCentered(canvas, img, c.dx, c.dy, r * 2);
          } else {
            _drawn(canvas, p, motion, c, r, t, f, still: true);
          }
        });

      case PlotStatus.empty when sprite(p) != null:
        // A faint ghost of the real thing, still to come.
        canvas.saveLayer(
            Rect.fromCircle(center: c, radius: r * 3),
            Paint()
              ..color = Colors.black.withValues(alpha: 0.72)
              ..colorFilter = grayscale);
        drawSpriteCentered(canvas, sprite(p)!, c.dx, c.dy, r * 2);
        canvas.restore();
        if (p.isSelected) _selectRing(canvas, c, r, t);

      case PlotStatus.empty:
        // Faint silhouette (a ghost of what is to come).
        canvas.saveLayer(
            Rect.fromCircle(center: c, radius: r * 3),
            Paint()
              ..colorFilter = const ColorFilter.mode(Color(0xFF9FA6E0), BlendMode.srcIn)
              ..color = Colors.black.withValues(alpha: 0.4));
        _drawn(canvas, p, motion, c, r, t, f, still: true);
        canvas.restore();
        if (p.isSelected && p.status == PlotStatus.empty) _selectRing(canvas, c, r, t);

      case PlotStatus.construction:
        if (p.isRebuilding) {
          drawFull();
          _wireframe(canvas, p, motion, c, r, t);
          break;
        }
        final planetLike = motion != 'station' && motion != 'docked';
        switch (p.stage!) {
          case BuildStage.foundation:
            final img = sprite(p, '_foundation');
            if (img != null) {
              drawSpriteCentered(canvas, img, c.dx, c.dy, r * 2);
            } else if (planetLike) {
              _dust(canvas, c, r, t, 1);
            } else {
              _wireframe(canvas, p, motion, c, r, t);
            }
          case BuildStage.half:
            final img = sprite(p, '_half');
            if (img != null) {
              drawSpriteCentered(canvas, img, c.dx, c.dy, r * 2);
            } else if (planetLike) {
              _dust(canvas, c, r, t, 0.5);
              drawFull(alpha: 0.45);
            } else {
              canvas.save();
              canvas.clipRect(Rect.fromLTRB(c.dx - r * 3, c.dy, c.dx + r * 3, c.dy + r * 3));
              drawFull();
              canvas.restore();
              _wireframe(canvas, p, motion, c, r, t);
            }
          case BuildStage.full:
            drawFull();
            _wireframe(canvas, p, motion, c, r, t, faint: true);
        }

      case PlotStatus.built:
        drawFull();

      case PlotStatus.wilted:
        final img = sprite(p, '_wilted');
        if (img != null) {
          drawSpriteCentered(canvas, img, c.dx, c.dy, r * 2);
        } else {
          // The light goes out.
          drawFull(alpha: 0.55, dim: true);
        }
    }
  }

  /// Drawn fallback for each kind of space object.
  void _drawn(Canvas canvas, PlotView p, String motion, Offset c, double r, double t,
      SceneFrame f, {bool still = false, bool dim = false}) {
    final kind = p.level.sprite ?? p.level.id.split('.').last;
    final tt = still ? 0.0 : t;
    switch (motion) {
      case 'station':
        _station(canvas, c, r, tt, f.evening.value, alert: scene.anyWilted && !still);
      case 'docked':
        _rocket(canvas, c, r, f, p.level.id, still: still);
      case 'spin':
        _galaxy(canvas, c, r, Motion.spin(tt, p.level.place!.period));
      case 'pulse':
        _star(canvas, c, r, Motion.pulse(tt, p.level.place!.period));
      case 'pass':
        _comet(canvas, c, r, still ? -1 : 1);
      default:
        _planet(canvas, kind, c, r, tt);
    }
  }

  // ---------------------------------------------------------------- pieces

  void _station(Canvas canvas, Offset c, double r, double t, double evening,
      {required bool alert}) {
    final bodyW = r * 1.0, bodyH = r * 0.52;
    // Truss and solar panels.
    final truss = Paint()
      ..color = const Color(0xFF9AA3B5)
      ..strokeWidth = r * 0.05;
    canvas.drawLine(c - Offset(r * 1.15, 0), c + Offset(r * 1.15, 0), truss);
    for (final side in [-1.0, 1.0]) {
      final panel = Rect.fromCenter(
          center: c + Offset(side * r * 0.95, 0), width: r * 0.55, height: r * 0.95);
      canvas.drawRRect(RRect.fromRectAndRadius(panel, Radius.circular(r * 0.04)),
          Paint()..color = const Color(0xFF2B4FA8));
      final grid = Paint()
        ..color = const Color(0xFF6E94F0).withValues(alpha: 0.7)
        ..strokeWidth = 1.5;
      for (var i = 1; i < 3; i++) {
        final x = panel.left + panel.width * i / 3;
        canvas.drawLine(Offset(x, panel.top), Offset(x, panel.bottom), grid);
      }
      for (var i = 1; i < 4; i++) {
        final y = panel.top + panel.height * i / 4;
        canvas.drawLine(Offset(panel.left, y), Offset(panel.right, y), grid);
      }
      // Blinking tip lights (red alert after a give-up).
      final on = alert ? (t * 3).floor().isEven : ((t * 1.2 + (side > 0 ? 0.5 : 0)) % 1) < 0.3;
      final lc = alert ? const Color(0xFFFF3B3B) : (side > 0 ? const Color(0xFF4CFF8F) : const Color(0xFFFF5A5A));
      final tip = c + Offset(side * r * 1.25, -r * 0.5);
      canvas.drawCircle(tip, r * 0.05, Paint()..color = on ? lc : lc.withValues(alpha: 0.25));
      if (on) {
        canvas.drawCircle(tip, r * 0.16,
            Paint()..shader = ui.Gradient.radial(tip, r * 0.16, [lc.withValues(alpha: 0.6), lc.withValues(alpha: 0)]));
      }
    }
    // Body.
    final body = RRect.fromRectAndRadius(
        Rect.fromCenter(center: c, width: bodyW, height: bodyH), Radius.circular(bodyH / 2));
    canvas.drawRRect(
        body,
        Paint()
          ..shader = ui.Gradient.linear(c - Offset(0, bodyH / 2), c + Offset(0, bodyH / 2),
              [const Color(0xFFF4F6FA), const Color(0xFFAEB6C6)]));
    canvas.drawCircle(c + Offset(0, -bodyH * 0.55), r * 0.14, Paint()..color = const Color(0xFFDDE2EC));
    _windows(canvas, c, r, evening);
    if (alert) {
      final a = 0.35 + 0.35 * math.sin(t * 6);
      canvas.drawRRect(
          body.inflate(r * 0.06),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = r * 0.04
            ..color = const Color(0xFFFF3B3B).withValues(alpha: a));
    }
  }

  /// Astronauts gone in for the night: their silhouettes in the windows.
  void _crewInside(Canvas canvas, Offset c, double r, List<AmbientPose> ambient, double evening) {
    final inside = ambient.where((a) => a.spec.kind == 'astronaut' && !a.visible).length;
    final paint = Paint()..color = const Color(0xFF1B2140).withValues(alpha: 0.85 * evening);
    for (var i = 0; i < inside && i < 2; i++) {
      final o = c + Offset((i == 0 ? -1 : 1) * r * 0.28, r * 0.02);
      canvas.drawCircle(o - Offset(0, r * 0.035), r * 0.03, paint);
      canvas.drawOval(Rect.fromCenter(center: o + Offset(0, r * 0.045), width: r * 0.09, height: r * 0.07), paint);
    }
  }

  void _windows(Canvas canvas, Offset c, double r, double evening, {bool glowOnly = false}) {
    for (var i = -1; i <= 1; i++) {
      final o = c + Offset(i * r * 0.28, 0);
      final lit = Color.lerp(const Color(0xFF26407A), const Color(0xFFFFD36B), evening)!;
      if (!glowOnly) {
        canvas.drawCircle(o, r * 0.09, Paint()..color = lit);
        canvas.drawCircle(o - Offset(r * 0.025, r * 0.025), r * 0.025,
            Paint()..color = Colors.white.withValues(alpha: 0.6));
      } else {
        canvas.drawCircle(o, r * 0.09, Paint()..color = lit);
        canvas.drawCircle(o, r * 0.3,
            Paint()..shader = ui.Gradient.radial(o, r * 0.3, [lit.withValues(alpha: 0.45 * evening), lit.withValues(alpha: 0)]));
      }
    }
  }

  void _rocket(Canvas canvas, Offset c, double r, SceneFrame f, String id, {required bool still}) {
    // Just unlocked: a short launch and docking loop.
    var lift = 0.0;
    if (!still && f.isCelebrating(id)) lift = math.sin(math.pi * f.celebrate.value) * h * 0.18;
    final o = c - Offset(0, lift);
    canvas.save();
    canvas.translate(o.dx, o.dy);
    final bw = r * 0.5, bh = r * 1.5;
    if (lift > 1) {
      final flame = Path()
        ..moveTo(-bw * 0.3, bh * 0.5)
        ..quadraticBezierTo(0, bh * 0.5 + r * 0.9 * (0.8 + 0.2 * math.sin(f.t * 40)), bw * 0.3, bh * 0.5)
        ..close();
      canvas.drawPath(flame, Paint()..color = const Color(0xFFFFA43B));
    }
    final fin = Paint()..color = const Color(0xFFFF7A3D);
    for (final s in [-1.0, 1.0]) {
      canvas.drawPath(
          Path()
            ..moveTo(s * bw * 0.45, bh * 0.15)
            ..lineTo(s * bw * 0.95, bh * 0.55)
            ..lineTo(s * bw * 0.45, bh * 0.45)
            ..close(),
          fin);
    }
    canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromCenter(center: Offset.zero, width: bw, height: bh),
            Radius.circular(bw / 2)),
        Paint()
          ..shader = ui.Gradient.linear(Offset(-bw / 2, 0), Offset(bw / 2, 0),
              [const Color(0xFFFFFFFF), const Color(0xFFC9CFDB)]));
    canvas.drawPath(
        Path()
          ..moveTo(-bw * 0.45, -bh * 0.28)
          ..quadraticBezierTo(0, -bh * 0.75, bw * 0.45, -bh * 0.28)
          ..close(),
        fin);
    canvas.drawCircle(Offset(0, -bh * 0.05), bw * 0.22, Paint()..color = const Color(0xFF5BC8F5));
    canvas.restore();
  }

  void _planet(Canvas canvas, String kind, Offset c, double r, double t) {
    final (base, light) = switch (kind) {
      'moon' => (const Color(0xFF9EA3AD), const Color(0xFFE6E8EC)),
      'mars' => (const Color(0xFFB5432B), const Color(0xFFF08A5D)),
      _ => (const Color(0xFFC99A4B), const Color(0xFFF6DCA0)),
    };
    final ringed = kind == 'saturn';
    final ringRect = Rect.fromCenter(center: c, width: r * 3.4, height: r * 1.0);
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = r * 0.16
      ..color = const Color(0xFFE9D3A0).withValues(alpha: 0.85);
    if (ringed) {
      canvas.save();
      canvas.translate(c.dx, c.dy);
      canvas.rotate(-0.25);
      canvas.translate(-c.dx, -c.dy);
      canvas.drawArc(ringRect, math.pi, math.pi, false, ring); // back half
      canvas.restore();
    }
    canvas.drawCircle(
        c,
        r,
        Paint()
          ..shader = ui.Gradient.radial(c - Offset(r * 0.35, r * 0.35), r * 1.4, [light, base]));
    if (kind == 'moon' || kind == 'mars') {
      final rnd = math.Random(kind.hashCode);
      for (var i = 0; i < 5; i++) {
        final a = rnd.nextDouble() * math.pi * 2, d = rnd.nextDouble() * r * 0.6;
        canvas.drawCircle(c + Offset(math.cos(a) * d, math.sin(a) * d), r * (0.08 + rnd.nextDouble() * 0.1),
            Paint()..color = base.withValues(alpha: 0.55));
      }
    } else {
      final band = Paint()..color = base.withValues(alpha: 0.35);
      canvas.save();
      canvas.clipPath(Path()..addOval(Rect.fromCircle(center: c, radius: r)));
      for (final dy in [-0.4, 0.05, 0.45]) {
        canvas.drawRect(Rect.fromCenter(center: c + Offset(0, dy * r), width: r * 2, height: r * 0.18), band);
      }
      canvas.restore();
    }
    if (ringed) {
      canvas.save();
      canvas.translate(c.dx, c.dy);
      canvas.rotate(-0.25);
      canvas.translate(-c.dx, -c.dy);
      canvas.drawArc(ringRect, 0, math.pi, false, ring); // front half
      // The ring turns: a bright speck runs around it.
      final a = Motion.spin(t, 6);
      final speck = Offset(c.dx + math.cos(a) * ringRect.width / 2, c.dy + math.sin(a) * ringRect.height / 2);
      canvas.drawCircle(speck, r * 0.07, Paint()..color = Colors.white.withValues(alpha: 0.8));
      canvas.restore();
    }
    // Night side.
    canvas.drawCircle(
        c,
        r,
        Paint()
          ..shader = ui.Gradient.radial(c + Offset(r * 0.6, r * 0.6), r * 1.3,
              [Colors.black.withValues(alpha: 0.45), Colors.black.withValues(alpha: 0)]));
  }

  void _star(Canvas canvas, Offset c, double r, double pulse) {
    final s = 0.9 + 0.15 * pulse;
    canvas.drawCircle(
        c,
        r * 1.6 * s,
        Paint()
          ..shader = ui.Gradient.radial(c, r * 1.6 * s,
              [const Color(0xFFFFE9A8).withValues(alpha: 0.7), const Color(0xFFFFC24D).withValues(alpha: 0)]));
    final ray = Paint()
      ..color = const Color(0xFFFFF2C4).withValues(alpha: 0.6)
      ..strokeWidth = r * 0.06
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 8; i++) {
      final a = i * math.pi / 4;
      final len = r * (i.isEven ? 1.5 : 1.0) * s;
      canvas.drawLine(c + Offset(math.cos(a), math.sin(a)) * r * 0.5,
          c + Offset(math.cos(a), math.sin(a)) * len, ray);
    }
    canvas.drawCircle(c, r * 0.5, Paint()..color = const Color(0xFFFFF6D6));
  }

  void _galaxy(Canvas canvas, Offset c, double r, double angle) {
    final pic = _galaxies[spec.seed] ??= () {
      final rec = ui.PictureRecorder();
      final g = Canvas(rec);
      final rnd = math.Random(spec.seed + 99);
      g.drawCircle(Offset.zero, 0.35,
          Paint()..shader = ui.Gradient.radial(Offset.zero, 0.35, [const Color(0xCCFFE7FF), const Color(0x00B07CF7)]));
      for (var arm = 0; arm < 3; arm++) {
        for (var i = 0; i < 70; i++) {
          final k = i / 70;
          final a = arm * math.pi * 2 / 3 + k * 4.2 + (rnd.nextDouble() - 0.5) * 0.3;
          final d = 0.08 + k * 0.92 + (rnd.nextDouble() - 0.5) * 0.06;
          final col = Color.lerp(const Color(0xFFE6C6FF), const Color(0xFF6FA8FF), k)!;
          g.drawCircle(Offset(math.cos(a) * d, math.sin(a) * d), 0.012 + 0.02 * (1 - k),
              Paint()..color = col.withValues(alpha: 0.85 - 0.5 * k));
        }
      }
      return rec.endRecording();
    }();
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.scale(r, r * 0.6); // tilted disc
    canvas.rotate(angle);
    canvas.drawPicture(pic);
    canvas.restore();
  }

  void _comet(Canvas canvas, Offset c, double r, double facing) {
    // Tail points away from the direction of travel.
    final back = Offset(-facing * r * 3.2, -r * 1.3);
    final tail = Path()
      ..moveTo(c.dx, c.dy - r * 0.55)
      ..lineTo(c.dx + back.dx, c.dy + back.dy)
      ..lineTo(c.dx, c.dy + r * 0.55)
      ..close();
    canvas.drawPath(
        tail,
        Paint()
          ..shader = ui.Gradient.linear(c, c + back,
              [const Color(0xFFBFF3FF).withValues(alpha: 0.85), const Color(0xFF7CF5FF).withValues(alpha: 0)]));
    canvas.drawCircle(
        c,
        r * 0.9,
        Paint()
          ..shader = ui.Gradient.radial(c, r * 0.9, [Colors.white, const Color(0x007CF5FF)]));
    canvas.drawCircle(c, r * 0.35, Paint()..color = const Color(0xFFE8FDFF));
  }

  /// Seeded dust swirling into a planet (first build stage).
  void _dust(Canvas canvas, Offset c, double r, double t, double amount) {
    final pts = Motion.scatter(spec.seed + 501, (60 * amount).round());
    for (final (a0, d0, s) in pts) {
      final a = a0 * math.pi * 2 + t * (0.25 + s * 0.3);
      final d = r * (0.2 + d0 * 1.1);
      canvas.drawCircle(c + Offset(math.cos(a) * d, math.sin(a) * d * 0.8), 2 + s * 3,
          Paint()..color = const Color(0xFFD9C8FF).withValues(alpha: 0.35 + 0.4 * s));
    }
  }

  /// Neon skeleton of a module / rocket being built.
  void _wireframe(Canvas canvas, PlotView p, String motion, Offset c, double r, double t,
      {bool faint = false}) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..color = neon.withValues(alpha: faint ? 0.35 : 0.5 + 0.3 * math.sin(t * 3));
    if (motion == 'station') {
      canvas.drawRRect(
          RRect.fromRectAndRadius(Rect.fromCenter(center: c, width: r, height: r * 0.52),
              Radius.circular(r * 0.26)),
          paint);
      for (final s in [-1.0, 1.0]) {
        canvas.drawRect(Rect.fromCenter(center: c + Offset(s * r * 0.95, 0), width: r * 0.55, height: r * 0.95), paint);
      }
      canvas.drawLine(c - Offset(r * 1.15, 0), c + Offset(r * 1.15, 0), paint);
    } else if (motion == 'docked') {
      canvas.drawRRect(
          RRect.fromRectAndRadius(Rect.fromCenter(center: c, width: r * 0.5, height: r * 1.5),
              Radius.circular(r * 0.25)),
          paint);
    } else {
      canvas.drawCircle(c, r, paint);
      canvas.drawOval(Rect.fromCenter(center: c, width: r * 2, height: r * 0.7), paint);
    }
  }

  void _selectRing(Canvas canvas, Offset c, double r, double t) {
    canvas.drawCircle(
        c,
        r * (1.25 + 0.05 * math.sin(t * 2)),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..color = neon.withValues(alpha: 0.7));
  }
}

