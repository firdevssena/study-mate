import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../../../catalog/domain/catalog.dart';
import '../../domain/ambient.dart';
import '../../domain/world_scene.dart';
import 'ambient_painter.dart';
import 'iso_renderer.dart';
import 'orchard_renderer.dart';
import 'park_renderer.dart';
import 'tour_renderer.dart';
import 'scene_kit.dart';
import 'space_renderer.dart';
import 'underwater_renderer.dart';

/// Draws one kind of world. The shell (WorldSceneView) owns zoom, time,
/// lifecycle, reduced motion and taps; a renderer only paints and answers
/// "what is at this point".
abstract class SceneRenderer {
  SceneRenderer({
    required this.scene,
    required this.sprites,
    required this.emoji,
    required this.labels,
  });

  factory SceneRenderer.of({
    required WorldScene scene,
    required Map<String, ui.Image> sprites,
    required EmojiCache emoji,
    required Map<String, String> labels,
  }) =>
      switch (scene.type) {
        SceneType.isoGrid =>
          IsoRenderer(scene: scene, sprites: sprites, emoji: emoji, labels: labels),
        SceneType.space =>
          SpaceRenderer(scene: scene, sprites: sprites, emoji: emoji, labels: labels),
        SceneType.worldTour =>
          TourRenderer(scene: scene, sprites: sprites, emoji: emoji, labels: labels),
        SceneType.orchard =>
          OrchardRenderer(scene: scene, sprites: sprites, emoji: emoji, labels: labels),
        SceneType.park =>
          ParkRenderer(scene: scene, sprites: sprites, emoji: emoji, labels: labels),
        SceneType.underwater =>
          UnderwaterRenderer(scene: scene, sprites: sprites, emoji: emoji, labels: labels),
      };

  final WorldScene scene;
  final Map<String, ui.Image> sprites;
  final EmojiCache emoji;

  /// Locked-plot labels by level id ("60 dk|50": time and coin price).
  final Map<String, String> labels;

  /// Scene size in scene units.
  Size get size;

  /// Canvas point (0–1) the first view is centred on.
  (double, double) get focus => (0.5, 0.5);

  /// First zoom, relative to "just covers the screen".
  double get initialZoom => 1;

  /// How far out people may pinch, relative to "just covers the screen".
  /// Below 1 the [backdrop] shows around the world.
  double get minZoom => 1;

  /// Behind the world when zoomed out (top, bottom).
  List<Color> get backdrop;

  /// Break-light overlay drawn by the shell; null when the renderer
  /// paints its own night (so lights can glow on top of it).
  List<Color>? get eveningTint => null;

  /// Drawn over the whole viewport (not zoomed), e.g. the water surface
  /// ripple at the screen edges.
  Widget? viewportOverlay(SceneFrame f) => null;

  CustomPainter background(SceneFrame f);
  CustomPainter foreground(SceneFrame f);

  /// The level at [p] (scene units), front-most first.
  PlotView? hitTest(Offset p, SceneFrame f);

  /// Where each padlock was last drawn, by level id, so a tap on the
  /// padlock (or its video mark) opens that item even when it sits over a
  /// neighbour.
  final lockTagHits = <String, Rect>{};

  /// The locked level whose padlock is at [p], if any.
  PlotView? lockTagAt(Offset p) {
    for (final plot in scene.plots) {
      if (plot.status != PlotStatus.locked) continue;
      if (lockTagHits[plot.level.id]?.contains(p) ?? false) return plot;
    }
    return null;
  }

  /// The planting date of the item at [p], when items have one (trees).
  DateTime? itemDateAt(Offset p, SceneFrame f) => null;

  /// A stable rectangle per level for screen readers.
  Rect homeRect(PlotView p);

  // ------------------------------------------------------- ambient life

  late final ambientArtist = AmbientArtist(sprites: sprites, emoji: emoji);
  (double, bool, bool, int, List<AmbientPose>)? _ambientMemo;

  /// Ambient creatures at the frame's time (empty for worlds without).
  List<AmbientPose> ambientPoses(SceneFrame f) {
    if (scene.theme.ambient.isEmpty) return const [];
    final t = f.animate ? f.t : 0.0;
    final night = f.night;
    final taps = Object.hashAll(f.ambientTaps.values);
    final m = _ambientMemo;
    if (m != null && m.$1 == t && m.$2 == night && m.$3 == f.animate && m.$4 == taps) return m.$5;
    final poses = AmbientRules.poses(scene, t, animate: f.animate, night: night, taps: f.ambientTaps);
    _ambientMemo = (t, night, f.animate, taps, poses);
    return poses;
  }

  /// A point of the scene's ambient coordinates in scene units.
  Offset ambientPoint(double x, double y) => Offset.zero;

  /// Where a creature's feet are, in scene units (far ones shifted for
  /// parallax).
  Offset ambientGround(AmbientPose a, SceneFrame f) => ambientPoint(a.x, a.y) + parallax(a.layer, f);

  /// Far layers move less when the world is panned.
  Offset parallax(int layer, SceneFrame f) => Offset.zero;

  /// Its body width, in scene units (before the depth scale).
  double ambientWidth(AmbientPose a) => 30;

  /// Far creatures are smaller and fainter.
  static double depthScale(int layer) => layer == 0 ? 0.6 : 1;

  /// Shadows on the ground (not in water or space).
  bool get ambientShadows => true;

  /// Heading right on screen (art faces left).
  bool ambientFacesRight(AmbientPose a) => a.dx > 0;

  /// Suffix of a sprite variant for this heading (e.g. `_toward`), if any.
  String ambientVariant(AmbientPose a) => '';

  /// Seconds since this creature was tapped, while it still reacts.
  double? ambientTapAge(AmbientPose a, SceneFrame f) {
    if (!f.animate) return null;
    final at = f.ambientTaps[a.id];
    return at == null ? null : f.t - at;
  }

  /// Draws [a] (skipped when off screen).
  void paintAmbient(Canvas canvas, AmbientPose a, SceneFrame f) {
    if (!a.visible) return;
    final g = ambientGround(a, f);
    final w = ambientWidth(a) * depthScale(a.layer);
    if (!f.onScreen(g - Offset(0, a.lift), w * 2)) return;
    final alpha = a.spec.alpha * (a.layer == 0 ? 0.6 : 1);
    if (alpha < 1) {
      canvas.saveLayer(Rect.fromCircle(center: g, radius: w * 3),
          Paint()..color = Colors.black.withValues(alpha: alpha));
    }
    final anchor = a.anchor;
    ambientArtist.paint(canvas, a,
        ground: g,
        width: w,
        faceRight: ambientFacesRight(a),
        variant: ambientVariant(a),
        t: f.animate ? f.t : 0,
        tapAge: ambientTapAge(a, f),
        shadow: ambientShadows,
        anchor: anchor == null ? null : ambientPoint(anchor.$1, anchor.$2) + parallax(a.layer, f));
    if (alpha < 1) canvas.restore();
  }

  /// Glows that shine through the night overlay (jellyfish).
  void paintAmbientGlow(Canvas canvas, List<AmbientPose> poses, SceneFrame f) {
    for (final a in poses) {
      if (!a.visible || !a.glow) continue;
      final w = ambientWidth(a) * depthScale(a.layer);
      ambientArtist.glowOver(canvas, a, ground: ambientGround(a, f), width: w, t: f.animate ? f.t : 0);
    }
  }

  /// The ambient creature at [p] (its id), front-most first. A tap on it
  /// only makes it react; it never opens a level.
  String? ambientAt(Offset p, SceneFrame f) {
    final poses = [...ambientPoses(f)]..sort((a, b) => a.layer.compareTo(b.layer));
    for (final a in poses.reversed) {
      if (!a.visible) continue;
      final w = ambientWidth(a) * depthScale(a.layer);
      final c = AmbientArtist.bodyCenter(ambientGround(a, f), w, a);
      if ((c - p).distance <= (w * 0.7 < 26 ? 26 : w * 0.7)) return a.id;
    }
    return null;
  }

  /// Values that decide whether a repaint is needed besides the frame.
  Object get paintKey => (scene, sprites, labels.length, labels.values.join());
}

/// A CustomPainter from a function; repaints when [key] changes.
class FnPainter extends CustomPainter {
  FnPainter(this.fn, {required this.key, super.repaint});
  final void Function(Canvas canvas, Size size) fn;
  final Object key;

  @override
  void paint(Canvas canvas, Size size) => fn(canvas, size);

  @override
  bool shouldRepaint(FnPainter old) => old.key != key;
}
