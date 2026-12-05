import 'package:material_ui/material_ui.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/tour.dart';

/// Per-city copy and stamp colour (texts live in the ARB files).
class CityInfo {
  const CityInfo._();

  static String key(String levelId) => levelId.split('.').last;

  static String greeting(AppLocalizations l, String levelId) => switch (key(levelId)) {
        'istanbul' => l.greetingIstanbul,
        'paris' => l.greetingParis,
        'rome' => l.greetingRome,
        'tokyo' => l.greetingTokyo,
        'cairo' => l.greetingCairo,
        'new_york' => l.greetingNewYork,
        'rio' => l.greetingRio,
        'sydney' => l.greetingSydney,
        _ => '',
      };

  static String fact(AppLocalizations l, String levelId) => switch (key(levelId)) {
        'istanbul' => l.factIstanbul,
        'paris' => l.factParis,
        'rome' => l.factRome,
        'tokyo' => l.factTokyo,
        'cairo' => l.factCairo,
        'new_york' => l.factNewYork,
        'rio' => l.factRio,
        'sydney' => l.factSydney,
        _ => '',
      };

  static const _ink = [
    Color(0xFFB5523B), // istanbul
    Color(0xFF2F5D9E), // paris
    Color(0xFF8E3B5E), // rome
    Color(0xFFC0392B), // tokyo
    Color(0xFFB7862E), // cairo
    Color(0xFF2E7D6B), // new york
    Color(0xFF1E8449), // rio
    Color(0xFF6C4BA8), // sydney
  ];

  static Color ink(int order) => _ink[order % _ink.length];
}

/// A passport stamp: its own outline per city, the landmark in the middle,
/// the city name and date written by code (never baked into art).
class StampPainter extends CustomPainter {
  StampPainter({
    required this.shape,
    required this.ink,
    required this.icon,
    required this.name,
    this.date,
    this.faded = false,
  });

  final StampShape shape;
  final Color ink;
  final String icon, name;
  final String? date;
  final bool faded;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2 - 4;
    final col = ink.withValues(alpha: faded ? 0.25 : 0.9);
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..color = col;
    Path outline(double k) {
      final rr = r * k;
      switch (shape) {
        case StampShape.circle:
        case StampShape.double:
          return Path()..addOval(Rect.fromCircle(center: c, radius: rr));
        case StampShape.oval:
          return Path()..addOval(Rect.fromCenter(center: c, width: rr * 2, height: rr * 1.5));
        case StampShape.rounded:
          return Path()
            ..addRRect(RRect.fromRectAndRadius(Rect.fromCircle(center: c, radius: rr * 0.9), Radius.circular(rr * 0.25)));
        case StampShape.hexagon:
        case StampShape.octagon:
        case StampShape.diamond:
          final n = shape == StampShape.hexagon ? 6 : (shape == StampShape.octagon ? 8 : 4);
          return Path()
            ..addPolygon([
              for (var i = 0; i < n; i++)
                c + Offset.fromDirection(i * 2 * 3.14159265 / n - 3.14159265 / 2, rr),
            ], true);
        case StampShape.scalloped:
          final p = Path();
          for (var i = 0; i <= 36; i++) {
            final a = i * 2 * 3.14159265 / 36;
            final k2 = i.isEven ? 1.0 : 0.93;
            final o = c + Offset.fromDirection(a, rr * k2);
            i == 0 ? p.moveTo(o.dx, o.dy) : p.lineTo(o.dx, o.dy);
          }
          return p..close();
      }
    }

    canvas.drawPath(outline(1), stroke);
    canvas.drawPath(outline(shape == StampShape.double ? 0.82 : 0.88), stroke..strokeWidth = 1.5);

    final iconTp = TextPainter(
      text: TextSpan(text: icon, style: TextStyle(fontSize: r * 0.62, color: col)),
      textDirection: TextDirection.ltr,
    )..layout();
    canvas.saveLayer(null, Paint()..color = Colors.black.withValues(alpha: faded ? 0.25 : 1));
    iconTp.paint(canvas, c - Offset(iconTp.width / 2, iconTp.height * 0.72));
    canvas.restore();
    iconTp.dispose();

    final nameTp = TextPainter(
      text: TextSpan(
          text: name.toUpperCase(),
          style: TextStyle(fontSize: r * 0.17, fontWeight: FontWeight.w800, letterSpacing: 1.5, color: col)),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: r * 1.6);
    // Ovals are flatter: keep the words inside the rim.
    final k = shape == StampShape.oval ? 0.62 : 1.0;
    nameTp.paint(canvas, c + Offset(-nameTp.width / 2, r * 0.3 * k));
    nameTp.dispose();
    if (date case final d?) {
      final dateTp = TextPainter(
        text: TextSpan(text: d, style: TextStyle(fontSize: r * 0.13, color: col)),
        textDirection: TextDirection.ltr,
      )..layout();
      dateTp.paint(canvas, c + Offset(-dateTp.width / 2, r * 0.55 * k));
      dateTp.dispose();
    }
  }

  @override
  bool shouldRepaint(StampPainter old) =>
      old.shape != shape || old.ink != ink || old.name != name || old.date != date || old.faded != faded;
}
