import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/tour.dart';

/// Per-city copy and stamp colour (texts live in the ARB files).
class CityInfo {
  const CityInfo._();

  static String key(String levelId) => levelId.split('.').last;

  static String greeting(AppLocalizations l, String levelId) =>
      switch (key(levelId)) {
        'istanbul' => l.greetingIstanbul,
        'paris' => l.greetingParis,
        'rome' => l.greetingRome,
        'tokyo' => l.greetingTokyo,
        'cairo' => l.greetingCairo,
        'new_york' => l.greetingNewYork,
        'rio' => l.greetingRio,
        'sydney' => l.greetingSydney,
        'london' => l.greetingLondon,
        'moscow' => l.greetingMoscow,
        'dubai' => l.greetingDubai,
        'agra' => l.greetingAgra,
        'mecca' => l.greetingMecca,
        'beijing' => l.greetingBeijing,
        'cape_town' => l.greetingCapeTown,
        'antarctica' => l.greetingAntarctica,
        'machu_picchu' => l.greetingMachuPicchu,
        'mexico' => l.greetingMexico,
        'san_francisco' => l.greetingSanFrancisco,
        _ => '',
      };

  static String fact(AppLocalizations l, String levelId) =>
      switch (key(levelId)) {
        'istanbul' => l.factIstanbul,
        'paris' => l.factParis,
        'rome' => l.factRome,
        'tokyo' => l.factTokyo,
        'cairo' => l.factCairo,
        'new_york' => l.factNewYork,
        'rio' => l.factRio,
        'sydney' => l.factSydney,
        'london' => l.factLondon,
        'moscow' => l.factMoscow,
        'dubai' => l.factDubai,
        'agra' => l.factAgra,
        'mecca' => l.factMecca,
        'beijing' => l.factBeijing,
        'cape_town' => l.factCapeTown,
        'antarctica' => l.factAntarctica,
        'machu_picchu' => l.factMachuPicchu,
        'mexico' => l.factMexico,
        'san_francisco' => l.factSanFrancisco,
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

  /// Stamp ink per city, so a city keeps its colour when the tour order
  /// changes; [order] is the fallback for cities without their own.
  static const _cityInk = {
    'istanbul': Color(0xFFB5523B),
    'paris': Color(0xFF2F5D9E),
    'rome': Color(0xFF8E3B5E),
    'tokyo': Color(0xFFC0392B),
    'cairo': Color(0xFFB7862E),
    'new_york': Color(0xFF2E7D6B),
    'rio': Color(0xFF1E8449),
    'sydney': Color(0xFF6C4BA8),
    'london': Color(0xFF7A2E3B),
    'moscow': Color(0xFFA33B2E),
    'dubai': Color(0xFF9C7A2E),
    'agra': Color(0xFF3E6E8E),
    'mecca': Color(0xFF2E6B4A),
    'beijing': Color(0xFFB0302A),
    'cape_town': Color(0xFF2E6F8A),
    'antarctica': Color(0xFF3B7EA1),
    'machu_picchu': Color(0xFF4E7A3A),
    'mexico': Color(0xFFA0562A),
    'san_francisco': Color(0xFFC2482E),
  };

  static Color inkFor(String levelId, int order) => _cityInk[key(levelId)] ?? ink(order);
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
          return Path()..addOval(
            Rect.fromCenter(center: c, width: rr * 2, height: rr * 1.5),
          );
        case StampShape.rounded:
          return Path()..addRRect(
            RRect.fromRectAndRadius(
              Rect.fromCircle(center: c, radius: rr * 0.9),
              Radius.circular(rr * 0.25),
            ),
          );
        case StampShape.hexagon:
        case StampShape.octagon:
        case StampShape.diamond:
          final n = shape == StampShape.hexagon
              ? 6
              : (shape == StampShape.octagon ? 8 : 4);
          return Path()..addPolygon([
            for (var i = 0; i < n; i++)
              c +
                  Offset.fromDirection(
                    i * 2 * 3.14159265 / n - 3.14159265 / 2,
                    rr,
                  ),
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

    // Everything in one layer, so the worn-ink pass can bite into it.
    canvas.saveLayer(Offset.zero & size, Paint());
    canvas.drawPath(outline(1), stroke);
    canvas.drawPath(
      outline(shape == StampShape.double ? 0.82 : 0.88),
      stroke..strokeWidth = 1.5,
    );

    final iconTp = TextPainter(
      text: TextSpan(
        text: icon,
        style: TextStyle(fontSize: r * 0.56, color: col),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    canvas.saveLayer(
      null,
      Paint()..color = Colors.black.withValues(alpha: faded ? 0.25 : 0.92),
    );
    iconTp.paint(
      canvas,
      c - Offset(iconTp.width / 2, iconTp.height * (_round ? 0.55 : 0.72)),
    );
    canvas.restore();
    iconTp.dispose();

    final nameStyle = TextStyle(
      fontSize: r * 0.16,
      fontWeight: FontWeight.w800,
      letterSpacing: 1.2,
      color: col,
    );
    final k = shape == StampShape.oval ? 0.62 : 1.0;
    if (_round) {
      // Real rubber stamps write around the rim.
      _arcText(canvas, name.toUpperCase(), c, r * 0.72, nameStyle);
    } else {
      final nameTp = TextPainter(
        text: TextSpan(text: name.toUpperCase(), style: nameStyle),
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: r * 1.6);
      nameTp.paint(canvas, c + Offset(-nameTp.width / 2, r * 0.3 * k));
      nameTp.dispose();
    }
    if (date case final d?) {
      final dateTp = TextPainter(
        text: TextSpan(
          text: d,
          style: TextStyle(
            fontSize: r * 0.13,
            fontWeight: FontWeight.w600,
            color: col,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      dateTp.paint(
        canvas,
        c + Offset(-dateTp.width / 2, (_round ? r * 0.38 : r * 0.55 * k)),
      );
      dateTp.dispose();
    }

    // Worn ink: tiny gaps where the stamp didn't press evenly.
    if (!faded) {
      final rnd = math.Random(name.hashCode ^ shape.index);
      final bite = Paint()..blendMode = BlendMode.dstOut;
      for (var i = 0; i < 70; i++) {
        final o =
            c +
            Offset.fromDirection(
              rnd.nextDouble() * math.pi * 2,
              rnd.nextDouble() * r,
            );
        canvas.drawCircle(
          o,
          0.6 + rnd.nextDouble() * 1.6,
          bite
            ..color = Colors.black.withValues(
              alpha: 0.35 + rnd.nextDouble() * 0.5,
            ),
        );
      }
    }
    canvas.restore();
  }

  bool get _round => switch (shape) {
    StampShape.circle ||
    StampShape.double ||
    StampShape.scalloped ||
    StampShape.octagon => true,
    _ => false,
  };

  /// Writes [text] along the top of a circle, centred on 12 o'clock.
  static void _arcText(
    Canvas canvas,
    String text,
    Offset c,
    double radius,
    TextStyle style,
  ) {
    final glyphs = [
      for (final ch in text.characters)
        TextPainter(
          text: TextSpan(text: ch, style: style),
          textDirection: TextDirection.ltr,
        )..layout(),
    ];
    final total = glyphs.fold<double>(0, (a, g) => a + g.width);
    // Never wrap past ~200°; shrink spacing if the name is long.
    final sweep = math.min(total / radius, math.pi * 1.1);
    final scale = total == 0 ? 1.0 : sweep / (total / radius);
    var angle = -math.pi / 2 - sweep / 2;
    for (final g in glyphs) {
      final a = angle + g.width * scale / radius / 2;
      canvas.save();
      canvas.translate(
        c.dx + radius * math.cos(a),
        c.dy + radius * math.sin(a),
      );
      canvas.rotate(a + math.pi / 2);
      g.paint(canvas, Offset(-g.width / 2, -g.height / 2));
      canvas.restore();
      angle += g.width * scale / radius;
      g.dispose();
    }
  }

  @override
  bool shouldRepaint(StampPainter old) =>
      old.shape != shape ||
      old.ink != ink ||
      old.name != name ||
      old.date != date ||
      old.faded != faded;
}
