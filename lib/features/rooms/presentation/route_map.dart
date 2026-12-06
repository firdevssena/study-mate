import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../world/domain/tour.dart';
import '../../world/domain/tour_map.dart';
import '../domain/room.dart';

/// A small world map with the chosen route as a great-circle arc and the
/// plane at [progress] (0–1) along it.
class RouteMap extends StatelessWidget {
  const RouteMap({
    super.key,
    required this.map,
    this.from,
    this.to,
    this.progress,
  });
  final TourMap map;
  final Airport? from, to;
  final double? progress;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(20),
    child: AspectRatio(
      aspectRatio: TourRules.mapAspect,
      child: CustomPaint(painter: _RoutePainter(map, from, to, progress)),
    ),
  );
}

/// Points along the great circle between two airports, in map units.
List<(double, double)> greatCircle(Airport a, Airport b, [int steps = 64]) {
  double r(double d) => d * math.pi / 180;
  double g(double x) => x * 180 / math.pi;
  final la1 = r(a.lat), lo1 = r(a.lon), la2 = r(b.lat), lo2 = r(b.lon);
  final d =
      2 *
      math.asin(
        math.sqrt(
          math.pow(math.sin((la2 - la1) / 2), 2) +
              math.cos(la1) *
                  math.cos(la2) *
                  math.pow(math.sin((lo2 - lo1) / 2), 2),
        ),
      );
  if (d < 1e-9) return [TourRules.project(a.lon, a.lat)];
  return [
    for (var i = 0; i <= steps; i++)
      () {
        final f = i / steps;
        final p = math.sin((1 - f) * d) / math.sin(d),
            q = math.sin(f * d) / math.sin(d);
        final x =
            p * math.cos(la1) * math.cos(lo1) +
            q * math.cos(la2) * math.cos(lo2);
        final y =
            p * math.cos(la1) * math.sin(lo1) +
            q * math.cos(la2) * math.sin(lo2);
        final z = p * math.sin(la1) + q * math.sin(la2);
        return TourRules.project(
          g(math.atan2(y, x)),
          g(math.atan2(z, math.sqrt(x * x + y * y))),
        );
      }(),
  ];
}

class _RoutePainter extends CustomPainter {
  _RoutePainter(this.map, this.from, this.to, this.progress);
  final TourMap map;
  final Airport? from, to;
  final double? progress;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFFBFD8E6),
    );
    Offset o((double, double) p) =>
        Offset(p.$1 * size.width, p.$2 * size.height);
    final land = Paint()..color = const Color(0xFFE8E0C8);
    final coast = Paint()
      ..color = const Color(0xFF8FB39A)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.6;
    for (final s in map.land) {
      if (s.length < 3) continue;
      final path = Path()..addPolygon([for (final p in s) o(p)], true);
      canvas
        ..drawPath(path, land)
        ..drawPath(path, coast);
    }
    final a = from, b = to;
    void pin(Airport x, Color c) {
      final p = o(TourRules.project(x.lon, x.lat));
      canvas
        ..drawCircle(p, 6, Paint()..color = Colors.white)
        ..drawCircle(p, 4, Paint()..color = c);
    }

    if (a != null && b != null && a.id != b.id) {
      final pts = [for (final p in greatCircle(a, b)) o(p)];
      // Break the line where it wraps around the date line.
      final path = Path()..moveTo(pts.first.dx, pts.first.dy);
      for (var i = 1; i < pts.length; i++) {
        if ((pts[i].dx - pts[i - 1].dx).abs() > size.width / 2) {
          path.moveTo(pts[i].dx, pts[i].dy);
        } else {
          path.lineTo(pts[i].dx, pts[i].dy);
        }
      }
      canvas.drawPath(
        path,
        Paint()
          ..color = const Color(0xFFB8613A)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.4
          ..strokeCap = StrokeCap.round,
      );
      final f = progress;
      if (f != null) {
        final i = (f.clamp(0.0, 1.0) * (pts.length - 1)).round();
        final j = math.min(i + 1, pts.length - 1), k = math.max(0, j - 1);
        final dir = pts[j] - pts[k];
        canvas.save();
        canvas.translate(pts[i].dx, pts[i].dy);
        canvas.rotate(math.atan2(dir.dy, dir.dx) + math.pi / 4);
        final tp = TextPainter(
          text: const TextSpan(text: '✈️', style: TextStyle(fontSize: 22)),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, Offset(-tp.width / 2, -tp.height / 2));
        canvas.restore();
      }
    }
    if (a != null) pin(a, const Color(0xFF4A7559));
    if (b != null) pin(b, const Color(0xFFB8613A));
  }

  @override
  bool shouldRepaint(_RoutePainter old) =>
      old.map != map ||
      old.from != from ||
      old.to != to ||
      old.progress != progress;
}
