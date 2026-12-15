import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../../../catalog/domain/catalog.dart';
import '../../domain/ambient.dart';
import '../../domain/world_scene.dart';
import 'scene_kit.dart';
import 'scene_renderer.dart';

/// Isometric grid worlds (Kasaba and the automatic layouts): ground,
/// paths and plots are painted once; buildings, decorations and ambient
/// life (villagers, a dog, hens, ducks, birds) are drawn back to front
/// every frame.
class IsoRenderer extends SceneRenderer {
  IsoRenderer({
    required super.scene,
    required super.sprites,
    required super.emoji,
    required super.labels,
  }) : _g = _Geometry(scene.spec!);

  final _Geometry _g;
  // ignore: library_private_types_in_public_api
  _Geometry get g => _g;

  @override
  Size get size => Size(g.width, g.height);

  /// Zoomed in a little at first, so the town (not the sky) fills the part
  /// of the screen above the timer panel; the user can zoom out.
  @override
  double get initialZoom => 1.3;

  /// The town can be seen whole, with grass around it.
  @override
  double get minZoom => 0.55;

  @override
  (double, double) get focus => (0.5, 0.6);

  @override
  List<Color> get backdrop => const [Color(0xFF7DB85E), Color(0xFF7DB85E)];

  @override
  List<Color> get eveningTint => const [Color(0x4DFF8A50), Color(0x523A2C6E)];

  @override
  CustomPainter background(SceneFrame f) =>
      FnPainter(_paintGround, key: paintKey);

  @override
  Offset ambientPoint(double x, double y) {
    final (cx, cy) = g.center(x, y);
    return Offset(cx, cy + g.tileH * 0.08);
  }

  @override
  double ambientWidth(AmbientPose a) => a.spec.size * a.scale * g.tileW;

  static bool _vehicle(AmbientPose a) => a.spec.kind == 'car' || a.spec.kind == 'bus';

  /// On screen, x - y grows to the right. Vehicles keep to a road axis:
  /// their art drives up-left (-x); mirrored it drives up-right (-y).
  @override
  bool ambientFacesRight(AmbientPose a) =>
      _vehicle(a) ? a.dy.abs() > a.dx.abs() : a.dx - a.dy > 0;

  /// Vehicles coming down the screen show their front (`_toward` art).
  @override
  String ambientVariant(AmbientPose a) {
    if (!_vehicle(a)) return '';
    final toward = a.dy.abs() > a.dx.abs() ? a.dy > 0 : a.dx > 0;
    return toward ? '_toward' : '';
  }

  @override
  CustomPainter foreground(SceneFrame f) => FnPainter(
    (c, s) => _paintObjects(c, f),
    key: paintKey,
    repaint: f.repaint,
  );

  /// Plots on the map (a free-build town keeps unplaced items off it).
  late final List<PlotView> _placed = [
    for (final p in scene.plots)
      if (!p.level.offMap) p,
  ];

  /// The grid tile under a point, or null outside the map.
  TilePos? tileAt(Offset p) {
    final (x, y) = g.proj.toTile(p.dx, p.dy);
    final tx = (x + 0.5).floor(), ty = (y + 0.5).floor();
    if (tx < 0 || ty < 0 || tx >= g.spec.gridW || ty >= g.spec.gridH) {
      return null;
    }
    return TilePos(tx, ty);
  }

  List<PlotView> get _byDepth => [..._placed]
    ..sort(
      (a, b) =>
          WorldSceneRules.depth(
            a.tile!.x.toDouble(),
            a.tile!.y.toDouble(),
          ).compareTo(
            WorldSceneRules.depth(b.tile!.x.toDouble(), b.tile!.y.toDouble()),
          ),
    );

  @override
  Rect homeRect(PlotView p) {
    final (cx, cy) = g.center(p.tile!.x.toDouble(), p.tile!.y.toDouble());
    final top = cy - g.buildingSize * 1.15;
    final w = g.tileW * 0.7;
    return Rect.fromLTRB(cx - w / 2, top, cx + w / 2, cy + g.tileH / 2);
  }

  @override
  PlotView? hitTest(Offset p, SceneFrame f) {
    for (final plot in _byDepth.reversed) {
      if (homeRect(plot).contains(p)) return plot;
    }
    return null;
  }

  // ---------------------------------------------------------------- ground

  void _paintGround(Canvas canvas, Size size) {
    final s = g.spec;
    final ground = hexColor(s.groundColor, const Color(0xFF8BC86A));
    final edge = hexColor(s.edgeColor, const Color(0xFF6FAE52));

    // Meadow to every edge of the canvas: zoomed all the way out the town
    // still fills the screen, with no island rim or sky strip showing.
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = Color.lerp(ground, edge, 0.3)!,
    );

    final groundSprite = sprites[s.groundSprite];
    // Grass tiles run on past the grid, so no seam frames the map when
    // zoomed all the way out.
    final pad = groundSprite == null ? 0 : 12;
    for (var y = -pad; y < s.gridH + pad; y++) {
      for (var x = -pad; x < s.gridW + pad; x++) {
        final (cx, cy) = g.center(x.toDouble(), y.toDouble());
        if (groundSprite != null) {
          _tileSprite(canvas, groundSprite, cx, cy);
        } else {
          final shade = (x + y).isEven
              ? ground
              : Color.lerp(ground, edge, 0.25)!;
          canvas.drawPath(g.diamond(cx, cy), Paint()..color = shade);
        }
      }
    }

    for (final d in s.decorations.where((d) => d.isGround)) {
      final img = sprites[d.sprite];
      final color = hexColor(d.color, const Color(0xFFC9A66B));
      for (final t in d.rect!.tiles) {
        final (cx, cy) = g.center(t.x.toDouble(), t.y.toDouble());
        if (img != null) {
          _tileSprite(canvas, img, cx, cy);
          continue;
        }
        canvas.drawPath(g.diamond(cx, cy), Paint()..color = color);
        if (d.type == 'water') {
          canvas.drawPath(
            g.diamond(cx, cy, 0.7),
            Paint()..color = Color.lerp(color, Colors.white, 0.18)!,
          );
        }
      }
    }

    for (final p in _placed) {
      final (cx, cy) = g.center(p.tile!.x.toDouble(), p.tile!.y.toDouble());
      final pad = g.diamond(cx, cy, 0.86);
      if (p.status == PlotStatus.locked) {
        canvas.drawPath(pad, Paint()..color = const Color(0x1F000000));
        _dashed(
          canvas,
          pad,
          Paint()
            ..color = Colors.white.withValues(alpha: 0.7)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2,
        );
      } else {
        canvas.drawPath(pad, Paint()..color = const Color(0xFFD9BE8F));
        canvas.drawPath(
          pad,
          Paint()
            ..color = const Color(0xFFB89A6A)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2,
        );
      }
      if (p.isSelected && p.status != PlotStatus.locked) {
        canvas.drawPath(
          g.diamond(cx, cy, 0.95),
          Paint()
            ..color = const Color(0xFFFFC94D)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 4,
        );
      }
    }
  }

  void _tileSprite(Canvas canvas, ui.Image img, double cx, double cy) =>
      drawSprite(canvas, img, cx, cy + g.tileH / 2, g.tileW);

  void _dashed(Canvas canvas, Path path, Paint paint) {
    for (final m in path.computeMetrics()) {
      for (double d = 0; d < m.length; d += 12) {
        canvas.drawPath(m.extractPath(d, math.min(d + 7, m.length)), paint);
      }
    }
  }

  // --------------------------------------------------------------- objects

  // Sized to the Blender buildings (tool/pack_town.py prints true scale;
  // these are a little larger so small things still read on a phone).
  static const _decoSize = {
    'tree': 0.3,
    'pine': 0.16,
    'flowers': 0.15,
    'fence': 0.18,
    'dock': 0.24,
    'rock': 0.14,
    'bench': 0.16,
    'kennel': 0.15,
  };

  void _paintObjects(Canvas canvas, SceneFrame f) {
    final t = f.animate ? f.t : 0.0;
    final spec = g.spec;
    final items = <(double, void Function())>[];

    // Water sparkles sit on the ground, under everything else.
    for (final d in spec.decorations) {
      if (d.isGround && d.anim == 'shimmer') {
        for (final tile in d.rect!.tiles) {
          final (cx, cy) = g.center(tile.x.toDouble(), tile.y.toDouble());
          final a = (math.sin(t * 2.2 + tile.x * 1.3 + tile.y * 0.7) + 1) / 2;
          canvas.drawOval(
            Rect.fromCenter(
              center: Offset(cx + math.sin(t + tile.y) * 10, cy - 4),
              width: 18,
              height: 5,
            ),
            Paint()..color = Colors.white.withValues(alpha: 0.15 + 0.5 * a),
          );
        }
      }
    }

    for (final d in spec.decorations) {
      final at = d.at;
      if (d.isGround || at == null) continue;
      final (cx, cy) = g.center(at.x.toDouble(), at.y.toDouble());
      items.add((
        WorldSceneRules.depth(at.x.toDouble(), at.y.toDouble()),
        () {
          final s = g.tileW * (_decoSize[d.type] ?? 0.4);
          final sway = d.anim == 'sway'
              ? math.sin(t * 1.4 + at.x + at.y * 0.6) * 0.04
              : 0.0;
          canvas.save();
          canvas.translate(cx, g.baseY(cy));
          canvas.rotate(sway);
          // A turned piece has its own render per quarter turn; without
          // one it is mirrored on odd turns. Renders keep the base's scale.
          final base = sprites[d.sprite];
          final turned =
              d.facing == 0 ? null : sprites['${d.sprite}_r${d.facing}'];
          var img = base;
          var size = s;
          if (turned != null) {
            img = turned;
            if (base != null) size = s * turned.width / base.width;
          } else if (d.facing.isOdd) {
            canvas.scale(-1, 1);
          }
          _thing(canvas, img, d.emoji ?? '•', 0, 0, size);
          canvas.restore();
        },
      ));
    }

    if (scene.editing) _grid(canvas);

    for (final p in _placed) {
      items.add((
        WorldSceneRules.depth(p.tile!.x.toDouble(), p.tile!.y.toDouble()),
        () => _plot(canvas, p, t, f),
      ));
    }

    for (final a in ambientPoses(f)) {
      if (!a.visible) continue;
      // Flying birds pass over everything; perched ones sit just in front.
      final depth = a.act == AmbientAct.fly
          ? double.infinity
          : WorldSceneRules.depth(a.x, a.y) + (a.lift > 0 ? 0.3 : 0.01);
      items.add((depth, () => paintAmbient(canvas, a, f)));
    }

    items.sort((a, b) => a.$1.compareTo(b.$1));
    for (final i in items) {
      i.$2();
    }

    final c = f.celebration;
    if (c != null) {
      final p = scene.plotFor(c.levelId);
      if (p != null) {
        final (cx, cy) = g.center(p.tile!.x.toDouble(), p.tile!.y.toDouble());
        paintCelebration(canvas, f, cx, g.baseY(cy) - g.buildingSize * 0.8);
      }
    }
  }

  /// Thin tile lines and the chosen tile, while building.
  void _grid(Canvas canvas) {
    final s = g.spec;
    final line = Paint()
      ..color = Colors.white.withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    for (var y = 0; y < s.gridH; y++) {
      for (var x = 0; x < s.gridW; x++) {
        final (cx, cy) = g.center(x.toDouble(), y.toDouble());
        canvas.drawPath(g.diamond(cx, cy), line);
      }
    }
    if (scene.cursor case final c?) {
      final (cx, cy) = g.center(c.x.toDouble(), c.y.toDouble());
      canvas.drawPath(
        g.diamond(cx, cy),
        Paint()..color = const Color(0x55FFE066),
      );
      canvas.drawPath(
        g.diamond(cx, cy),
        Paint()
          ..color = const Color(0xFFFFC94D)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4,
      );
    }
  }

  /// Draw the next things mirrored (an item the player turned around).
  bool _flip = false;

  /// A sprite (bottom-centred) or the emoji fallback.
  void _thing(
    Canvas canvas,
    ui.Image? img,
    String fallback,
    double cx,
    double baseY,
    double size,
  ) {
    if (_flip) {
      canvas.save();
      canvas.translate(cx, 0);
      canvas.scale(-1, 1);
      canvas.translate(-cx, 0);
      _flip = false;
      _thing(canvas, img, fallback, cx, baseY, size);
      _flip = true;
      canvas.restore();
      return;
    }
    if (img != null) {
      drawSprite(canvas, img, cx, baseY, size * 1.6);
      return;
    }
    final tp = emoji.get(fallback, size);
    tp.paint(canvas, Offset(cx - tp.width / 2, baseY - tp.height * 0.95));
  }

  void _plot(Canvas canvas, PlotView p, double t, SceneFrame f) {
    final (cx, cy) = g.center(p.tile!.x.toDouble(), p.tile!.y.toDouble());
    final plotArt =
        g.spec.plotSprites &&
        p.level.sprite != null &&
        sprites[p.level.sprite] != null;
    final base = plotArt ? cy + g.tileH / 2 : g.baseY(cy);
    final size = plotArt ? g.tileW * 0.98 / 1.6 : g.buildingSize;
    final sprite = p.level.sprite;
    // A building the player turned has its own render per quarter turn;
    // without one it is mirrored instead.
    final facing = p.level.facing;
    final turned = sprite == null || facing == 0
        ? null
        : sprites['${sprite}_r$facing'];
    ui.Image? img(String suffix) => sprite == null
        ? null
        : suffix.isEmpty && turned != null
        ? turned
        : sprites['$sprite$suffix'];

    _flip = turned == null && facing.isOdd;
    canvas.save();
    final s = f.popScale(p.level.id);
    if (s != 1) {
      canvas.translate(cx, base);
      canvas.scale(s, s);
      canvas.translate(-cx, -base);
    }

    switch (p.status) {
      case PlotStatus.locked:
        paintGhost(
          canvas,
          null,
          () => _thing(canvas, img(''), p.level.emoji, cx, base, size),
        );
        final label = labels[p.level.id];
        if (label != null) {
          drawLockTag(
            canvas,
            emoji,
            label,
            cx,
            base - size * 0.62,
            fontSize: 8,
            hits: lockTagHits,
            id: p.level.id,
          );
        }

      case PlotStatus.empty:
        // A faint ghost of what can be built here.
        canvas.saveLayer(null, Paint()..color = const Color(0x40000000));
        _thing(canvas, img(''), p.level.emoji, cx, base, size);
        canvas.restore();

      case PlotStatus.construction:
        if (p.isRebuilding) {
          _thing(canvas, img(''), p.level.emoji, cx, base, size);
          _scaffold(canvas, cx, base, size, 1);
        } else {
          switch (p.stage!) {
            case BuildStage.foundation:
              final fnd = img('_foundation');
              if (fnd != null) {
                _thing(canvas, fnd, '', cx, base, size);
              } else {
                _slab(canvas, cx, base);
                _thing(canvas, null, '🚧', cx + size * 0.25, base, size * 0.3);
              }
            case BuildStage.half:
              final h = img('_half');
              if (h != null) {
                _thing(canvas, h, '', cx, base, size);
              } else {
                _slab(canvas, cx, base);
                canvas.save();
                canvas.clipRect(
                  Rect.fromLTRB(
                    cx - size,
                    base - size * 0.5,
                    cx + size,
                    base + 4,
                  ),
                );
                _thing(canvas, null, p.level.emoji, cx, base, size);
                canvas.restore();
                _scaffold(canvas, cx, base, size, 0.55);
              }
            case BuildStage.full:
              _thing(canvas, img(''), p.level.emoji, cx, base, size);
              _scaffold(canvas, cx, base, size, 1);
          }
        }

      case PlotStatus.built:
        _thing(canvas, img(''), p.level.emoji, cx, base, size);
        if (f.animate) _effects(canvas, p.level, cx, base, size, t);
        _flip = false;
        if (p.stars > 1) {
          drawPill(
            canvas,
            emoji,
            '★${p.stars}',
            cx + size * 0.42,
            base - size * 0.9,
          );
        }

      case PlotStatus.wilted:
        final w = img('_wilted');
        if (w != null) {
          _thing(canvas, w, '', cx, base, size);
        } else {
          canvas.saveLayer(
            null,
            Paint()
              ..colorFilter = grayscale
              ..color = const Color(0xD0000000),
          );
          _thing(canvas, img(''), p.level.emoji, cx, base, size);
          canvas.restore();
          _thing(
            canvas,
            null,
            '🕸️',
            cx + size * 0.28,
            base - size * 0.45,
            size * 0.28,
          );
        }
    }
    _flip = false;
    canvas.restore();
  }

  void _slab(Canvas canvas, double cx, double base) {
    final top = g.diamond(cx, base - 8, 0.62);
    canvas.drawPath(
      top.shift(const Offset(0, 6)),
      Paint()..color = const Color(0xFF8C8C8C),
    );
    canvas.drawPath(top, Paint()..color = const Color(0xFFBDBDBD));
  }

  void _scaffold(Canvas canvas, double cx, double base, double size, double h) {
    final paint = Paint()
      ..color = const Color(0xFF8D6E63)
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    final l = cx - size * 0.48, r = cx + size * 0.48;
    final top = base - size * 0.98 * h;
    for (final x in [l, cx, r]) {
      canvas.drawLine(Offset(x, base), Offset(x, top), paint);
    }
    for (var i = 1; i <= 3; i++) {
      final y = base - (base - top) * i / 3;
      canvas.drawLine(Offset(l, y), Offset(r, y), paint);
    }
    canvas.drawLine(Offset(l, base), Offset(cx, top), paint..strokeWidth = 2);
    canvas.drawLine(Offset(cx, base), Offset(r, top), paint);
  }

  void _effects(
    Canvas canvas,
    Level level,
    double cx,
    double base,
    double size,
    double t,
  ) {
    if (level.effects.contains('smoke')) {
      for (var i = 0; i < 3; i++) {
        final k = (t * 0.45 + i / 3) % 1;
        canvas.drawCircle(
          Offset(
            cx + size * 0.2 + math.sin(k * 6 + i) * 4,
            base - size * 0.9 - k * 46,
          ),
          4 + k * 9,
          Paint()..color = Colors.white.withValues(alpha: 0.55 * (1 - k)),
        );
      }
    }
    if (level.effects.contains('fountain')) {
      for (var i = 0; i < 5; i++) {
        final k = (t * 1.1 + i / 5) % 1;
        final dir = i.isEven ? 1 : -1;
        canvas.drawCircle(
          Offset(
            cx + dir * k * 14,
            base - size * 0.5 - math.sin(k * math.pi) * 20,
          ),
          2.4,
          Paint()
            ..color = const Color(0xFF7FD3F7).withValues(alpha: 0.9 - 0.5 * k),
        );
      }
    }
  }
}

/// Scene-unit geometry of an isometric grid.
class _Geometry {
  _Geometry(this.spec)
    : tileW = spec.tileW.toDouble(),
      tileH = spec.tileH.toDouble(),
      proj = IsoProjection.of(spec, top: spec.tileW * 1.1);

  final SceneSpec spec;
  final double tileW, tileH;
  final IsoProjection proj;

  double get cliff => tileH * 0.4;
  double get width => proj.width;
  double get height => proj.height + cliff;
  double get buildingSize => tileW * 0.6;

  (double, double) center(double x, double y) => proj.toScene(x, y);

  /// Where standing things touch the ground.
  double baseY(double cy) => cy + tileH * 0.22;

  Path diamond(double cx, double cy, [double scale = 1]) {
    final hw = tileW / 2 * scale, hh = tileH / 2 * scale;
    return Path()
      ..moveTo(cx, cy - hh)
      ..lineTo(cx + hw, cy)
      ..lineTo(cx, cy + hh)
      ..lineTo(cx - hw, cy)
      ..close();
  }
}
