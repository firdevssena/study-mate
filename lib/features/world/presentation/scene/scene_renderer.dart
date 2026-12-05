import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../../../catalog/domain/catalog.dart';
import '../../domain/world_scene.dart';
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
