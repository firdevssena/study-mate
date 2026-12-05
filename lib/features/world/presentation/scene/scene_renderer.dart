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

  /// Locked-plot labels by level id ("🔒 60 dk · 50🪙").
  final Map<String, String> labels;

  /// Scene size in scene units.
  Size get size;

  /// Canvas point (0–1) the first view is centred on.
  (double, double) get focus => (0.5, 0.5);

  /// First zoom, relative to "just covers the screen".
  double get initialZoom => 1;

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

  /// The planting date of the item at [p], when items have one (trees).
  DateTime? itemDateAt(Offset p, SceneFrame f) => null;

  /// A stable rectangle per level for screen readers.
  Rect homeRect(PlotView p);

  // ------------------------------------------------------- ambient life

  late final ambientArtist = AmbientArtist(sprites: sprites, emoji: emoji);
  (double, bool, bool, List<AmbientPose>)? _ambientMemo;

  /// Ambient creatures at the frame's time (empty for worlds without).
  List<AmbientPose> ambientPoses(SceneFrame f) {
    if (scene.theme.ambient.isEmpty) return const [];
    final t = f.animate ? f.t : 0.0;
    final night = f.night;
    final m = _ambientMemo;
    if (m != null && m.$1 == t && m.$2 == night && m.$3 == f.animate) return m.$4;
    final poses = AmbientRules.poses(scene, t, animate: f.animate, night: night);
    _ambientMemo = (t, night, f.animate, poses);
    return poses;
  }

  /// Where a creature's feet are, in scene units.
  Offset ambientGround(AmbientPose a) => Offset.zero;

  /// Its body width, in scene units.
  double ambientWidth(AmbientPose a) => 30;

  /// Heading right on screen (art faces left).
  bool ambientFacesRight(AmbientPose a) => a.dx > 0;

  /// Seconds since this creature was tapped, while it still reacts.
  double? ambientTapAge(AmbientPose a, SceneFrame f) {
    final tap = f.lastTap.value;
    if (!f.animate || tap == null || tap.levelId != 'ambient:${a.id}') return null;
    return f.t - tap.at;
  }

  /// Draws [a] (skipped when off screen).
  void paintAmbient(Canvas canvas, AmbientPose a, SceneFrame f) {
    if (!a.visible) return;
    final g = ambientGround(a);
    if (!f.onScreen(g - Offset(0, a.lift))) return;
    ambientArtist.paint(canvas, a,
        ground: g,
        width: ambientWidth(a),
        faceRight: ambientFacesRight(a),
        t: f.animate ? f.t : 0,
        tapAge: ambientTapAge(a, f));
  }

  /// The ambient creature at [p] (its id), front-most first. A tap on it
  /// only makes it react; it never opens a level.
  String? ambientAt(Offset p, SceneFrame f) {
    final poses = ambientPoses(f);
    for (final a in poses.reversed) {
      if (!a.visible) continue;
      final w = ambientWidth(a);
      final c = AmbientArtist.bodyCenter(ambientGround(a), w, a);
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
