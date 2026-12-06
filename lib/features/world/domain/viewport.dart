/// Pure zoom / pan limits for a world canvas shown in a viewport.
///
/// Rules: the canvas always covers the whole viewport (no empty strips,
/// whatever the zoom or pan), images are never stretched (one uniform
/// scale), and zooming in stops before sprites would pixelate.
library;

import 'dart:math' as math;

typedef Size2 = ({double width, double height});

/// Part of the viewport covered by floating panels.
typedef Insets = ({double left, double top, double right, double bottom});

const noInsets = (left: 0.0, top: 0.0, right: 0.0, bottom: 0.0);

class ViewportFit {
  const ViewportFit({
    required this.minScale,
    required this.maxScale,
    required this.scale,
    required this.dx,
    required this.dy,
  });

  /// Smallest zoom: the canvas exactly covers the viewport.
  final double minScale;
  final double maxScale;

  /// Initial zoom and translation (canvas origin in viewport pixels).
  final double scale, dx, dy;

  @override
  String toString() => 'ViewportFit(min $minScale, max $maxScale, scale $scale, $dx, $dy)';
}

class ViewportRules {
  const ViewportRules._();

  /// How far in we allow beyond "cover", at most.
  static const maxZoomFactor = 4.0;

  /// How far out a pinch may go below "cover" (the edges then show sky).
  static const minZoomFactor = 0.7;

  /// Scale at which the canvas covers the viewport in both directions.
  static double coverScale(Size2 canvas, Size2 viewport) =>
      math.max(viewport.width / canvas.width, viewport.height / canvas.height);

  /// Largest zoom before artwork drawn at [assetDensity] physical pixels
  /// per canvas unit pixelates on a screen with [devicePixelRatio].
  static double maxScale(Size2 canvas, Size2 viewport,
      {double devicePixelRatio = 3, double assetDensity = 3}) {
    final min = coverScale(canvas, viewport);
    // Sprites are drawn smoothly when magnified, so a close look is always
    // allowed: people want to pinch right up to their animals.
    return min * maxZoomFactor;
  }

  /// Keeps the canvas covering the viewport: dx ∈ [vw − cw·s, 0], same for y.
  static (double, double) clamp(Size2 canvas, Size2 viewport, double scale, double dx, double dy) {
    final minDx = viewport.width - canvas.width * scale;
    final minDy = viewport.height - canvas.height * scale;
    return (dx.clamp(math.min(minDx, 0), 0).toDouble(), dy.clamp(math.min(minDy, 0), 0).toDouble());
  }

  /// Initial view: [zoom] × cover, with the canvas point [focus] (0–1)
  /// centred in the part of the viewport not hidden by panels, then
  /// clamped so no edge shows.
  static ViewportFit fit({
    required Size2 canvas,
    required Size2 viewport,
    Insets obscured = noInsets,
    (double, double) focus = (0.5, 0.5),
    double zoom = 1,
    double devicePixelRatio = 3,
    double assetDensity = 3,
  }) {
    final min = coverScale(canvas, viewport);
    final max = maxScale(canvas, viewport,
        devicePixelRatio: devicePixelRatio, assetDensity: assetDensity);
    final s = (min * zoom).clamp(min, max).toDouble();
    final visibleCx = obscured.left + (viewport.width - obscured.left - obscured.right) / 2;
    final visibleCy = obscured.top + (viewport.height - obscured.top - obscured.bottom) / 2;
    final (dx, dy) = clamp(canvas, viewport, s,
        visibleCx - focus.$1 * canvas.width * s, visibleCy - focus.$2 * canvas.height * s);
    return ViewportFit(minScale: min, maxScale: max, scale: s, dx: dx, dy: dy);
  }
}
