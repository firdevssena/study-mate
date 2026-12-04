import 'package:flutter_test/flutter_test.dart';
import 'package:study_mate/features/world/domain/viewport.dart';

void main() {
  // Logical sizes (points) of the devices we target, both orientations.
  const devices = <String, Size2>{
    'iPhone SE': (width: 375, height: 667),
    'iPhone 16 Pro': (width: 402, height: 874),
    'iPhone 16 Pro Max': (width: 440, height: 956),
    'iPad Pro 11': (width: 834, height: 1210),
    'iPad Pro 13': (width: 1032, height: 1376),
    'Android Pixel': (width: 412, height: 915),
  };
  const canvases = <String, Size2>{
    'town (wide iso)': (width: 1152, height: 761),
    'space / sea': (width: 1000, height: 1100),
    'world map': (width: 2400, height: 1350),
  };

  final cases = [
    for (final d in devices.entries) ...[
      (d.key, d.value),
      ('${d.key} landscape', (width: d.value.height, height: d.value.width)),
    ],
  ];

  for (final (name, viewport) in cases) {
    for (final c in canvases.entries) {
      test('$name · ${c.key}: canvas always covers the screen', () {
        final canvas = c.value;
        final fit = ViewportRules.fit(
          canvas: canvas,
          viewport: viewport,
          obscured: (left: 0, top: 0, right: 0, bottom: viewport.height * 0.4),
          focus: (0.5, 0.9),
          zoom: 1.3,
        );
        expect(fit.maxScale, greaterThanOrEqualTo(fit.minScale));
        expect(fit.scale, inInclusiveRange(fit.minScale, fit.maxScale));

        // At minimum zoom the canvas is at least as big as the screen…
        expect(canvas.width * fit.minScale, greaterThanOrEqualTo(viewport.width - 1e-9));
        expect(canvas.height * fit.minScale, greaterThanOrEqualTo(viewport.height - 1e-9));
        // …and one side fits exactly (no wasted zoom).
        final fitsW = (canvas.width * fit.minScale - viewport.width).abs() < 1e-6;
        final fitsH = (canvas.height * fit.minScale - viewport.height).abs() < 1e-6;
        expect(fitsW || fitsH, isTrue);

        // The initial view shows no edge.
        void noEdge(double s, double dx, double dy) {
          expect(dx, lessThanOrEqualTo(1e-9));
          expect(dy, lessThanOrEqualTo(1e-9));
          expect(dx + canvas.width * s, greaterThanOrEqualTo(viewport.width - 1e-6));
          expect(dy + canvas.height * s, greaterThanOrEqualTo(viewport.height - 1e-6));
        }

        noEdge(fit.scale, fit.dx, fit.dy);

        // Any pan, clamped, at any allowed zoom: still no edge.
        for (final s in [fit.minScale, fit.scale, fit.maxScale]) {
          for (final (px, py) in [(-1e5, -1e5), (1e5, 1e5), (-1e5, 1e5), (37.0, -12.0)]) {
            final (dx, dy) = ViewportRules.clamp(canvas, viewport, s, px, py);
            noEdge(s, dx, dy);
          }
        }
      });
    }
  }

  test('focus point lands in the middle of the visible area when there is room', () {
    const canvas = (width: 1000.0, height: 1100.0);
    const viewport = (width: 402.0, height: 874.0);
    final fit = ViewportRules.fit(canvas: canvas, viewport: viewport, focus: (0.5, 0.5), zoom: 1.5);
    final cx = fit.dx + 0.5 * canvas.width * fit.scale;
    final cy = fit.dy + 0.5 * canvas.height * fit.scale;
    expect(cx, closeTo(viewport.width / 2, 1e-6));
    expect(cy, closeTo(viewport.height / 2, 1e-6));
  });

  test('zoom stops before artwork pixelates, but never below 1.5× cover', () {
    const canvas = (width: 1000.0, height: 1100.0);
    const viewport = (width: 402.0, height: 874.0);
    final min = ViewportRules.coverScale(canvas, viewport);
    // @3x art on a 3x screen allows 1 canvas unit → 1 point; 1.5× cover
    // (≈1.19) is the floor, so a little zoom is always possible.
    expect(ViewportRules.maxScale(canvas, viewport), closeTo(min * 1.5, 1e-9));
    // On a 1x screen the same art stays crisp up to 3 points per unit.
    expect(ViewportRules.maxScale(canvas, viewport, devicePixelRatio: 1), closeTo(min * 3, 1e-9));
    expect(ViewportRules.maxScale(canvas, viewport, devicePixelRatio: 1.5),
        closeTo(2.0, 1e-9), reason: '3 / 1.5 = 2, between 1.5× and 3× cover');
    // Low-res art: still allow a little zoom.
    expect(ViewportRules.maxScale(canvas, viewport, assetDensity: 0.5), closeTo(min * 1.5, 1e-9));
    // Huge art: capped at 3× cover.
    expect(ViewportRules.maxScale(canvas, viewport, assetDensity: 30), closeTo(min * 3, 1e-9));
  });
}
