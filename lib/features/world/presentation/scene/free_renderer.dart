import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../../../catalog/domain/catalog.dart';
import '../../domain/ambient.dart';
import '../../domain/free_scene.dart';
import '../../domain/world_scene.dart';
import 'scene_kit.dart';
import 'scene_renderer.dart';

/// Shared parts of the free (non-grid) worlds: scene size, actor
/// positions, hit testing, labels and sprite lookup.
abstract class FreeRenderer extends SceneRenderer {
  FreeRenderer({
    required super.scene,
    required super.sprites,
    required super.emoji,
    required super.labels,
  }) : spec = scene.theme.freeScene ?? const FreeSceneSpec();

  final FreeSceneSpec spec;

  double get w => spec.width;
  double get h => spec.height;

  @override
  Size get size => Size(w, h);


  Color color(String name, Color fallback) => hexColor(spec.colors[name], fallback);

  /// Actors at the frame's time (front-most last).
  List<Actor> actorsAt(SceneFrame f) =>
      FreeSceneRules.allActors(scene, f.animate ? f.t : 0, animate: f.animate);

  PlotView plotOf(Actor a) => scene.plotFor(a.levelId)!;

  Offset pos(Actor a) => Offset(a.x * w, a.y * h);

  /// Radius of an actor in scene units.
  double radius(Actor a) => a.size * w / 2;

  @override
  Offset ambientPoint(double x, double y) => Offset(x * w, y * h);

  @override
  double ambientWidth(AmbientPose a) => a.spec.size * a.scale * w;

  /// The far layer slides a quarter as much as the world when panned.
  @override
  Offset parallax(int layer, SceneFrame f) {
    if (layer != 0) return Offset.zero;
    final v = f.view?.call();
    if (v == null) return Offset.zero;
    return (v.center - Offset(w / 2, h / 2)) * 0.25;
  }

    ui.Image? sprite(PlotView p, [String suffix = '']) {
    final s = p.level.sprite;
    return s == null ? null : sprites['$s$suffix'];
  }

  @override
  Rect homeRect(PlotView p) {
    final place = p.level.place;
    if (place == null) return Rect.zero;
    final (x, y) = FreeSceneRules.home(place);
    final r = math.max(place.size * w * 0.6, 40.0);
    return Rect.fromCircle(center: Offset(x * w, y * h), radius: r);
  }

  @override
  PlotView? actorAt(Offset p, SceneFrame f) {
    for (final a in actorsAt(f).reversed) {
      if (!a.visible) continue;
      if ((pos(a) - p).distance <= math.max(radius(a) * 1.2, 36)) return plotOf(a);
    }
    return null;
  }

  /// The smallest habitat around [p], if any.
  @override
  String? regionAt(Offset p) {
    final (x, y) = (p.dx / w, p.dy / h);
    FreeRegion? best;
    for (final r in spec.regions) {
      final dx = (x - r.x) / r.rx, dy = (y - r.y) / r.ry;
      if (dx * dx + dy * dy > 1) continue;
      if (best == null || r.rx * r.ry < best.rx * best.ry) best = r;
    }
    return best?.id;
  }

  @override
  PlotView? hitTest(Offset p, SceneFrame f) {
    if (actorAt(p, f) case final hit?) return hit;
    for (final plot in scene.plots) {
      if (homeRect(plot).contains(p)) return plot;
    }
    return null;
  }

  /// Requirement label over a locked actor.
  void lockLabel(Canvas canvas, Actor a) {
    final label = labels[a.levelId];
    if (label == null || a.index != 0) return;
    final c = pos(a);
    drawLockTag(canvas, emoji, label, c.dx, c.dy - radius(a) - 28, fontSize: 16);
  }

  /// "★3" next to a level built several times.
  void starBadge(Canvas canvas, Actor a, PlotView p) {
    if (p.stars < 2 || a.index != 0 || !a.visible) return;
    final c = pos(a);
    drawPill(canvas, emoji, '★${p.stars}', c.dx + radius(a) * 0.9, c.dy - radius(a) * 0.9,
        fontSize: 20);
  }

  /// Applies the celebration pop around [c].
  void popAround(Canvas canvas, SceneFrame f, String levelId, Offset c) {
    final s = f.popScale(levelId);
    if (s == 1) return;
    canvas.translate(c.dx, c.dy);
    canvas.scale(s, s);
    canvas.translate(-c.dx, -c.dy);
  }

  /// Confetti over the celebrated level.
  void celebration(Canvas canvas, SceneFrame f, List<Actor> actors) {
    final c = f.celebration;
    if (c == null) return;
    for (final a in actors) {
      if (a.levelId == c.levelId && a.index == 0) {
        final p = pos(a);
        paintCelebration(canvas, f, p.dx, p.dy - radius(a));
        return;
      }
    }
  }
}
