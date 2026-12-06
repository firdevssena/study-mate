import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../../domain/motion.dart';
import '../../domain/tour.dart';

/// Hand-drawn city views behind the café window: a layered sky, hazy far
/// hills, shaded landmarks lit from the sun's side, water with reflections
/// and street life. Everything is vector, so it is sharp on every screen.
class CityArt {
  CityArt(this.c, this.size, this.city, this.light, this.t);

  final Canvas c;
  final Size size;
  final String city;
  final CityLight light;
  final double t;

  double get w => size.width;
  double get h => size.height;
  double get horizon => h * 0.52;
  double get ground => h * 0.66;
  bool get night => light == CityLight.night;
  bool get sunset => light == CityLight.sunset;

  // ---------------------------------------------------------------- colour

  List<Color> get skyColors => switch (light) {
    CityLight.day => const [
      Color(0xFF5FA8E0),
      Color(0xFF9FD0F0),
      Color(0xFFE4F3FB),
    ],
    CityLight.sunset => const [
      Color(0xFF3E3A78),
      Color(0xFFB25C82),
      Color(0xFFF49A6C),
      Color(0xFFFFD596),
    ],
    CityLight.night => const [
      Color(0xFF070D24),
      Color(0xFF15204A),
      Color(0xFF2C3466),
    ],
  };

  Color get skyLow => skyColors.last;

  /// A daylight colour as it looks in the current light.
  Color tone(Color day) => switch (light) {
    CityLight.day => day,
    CityLight.sunset => Color.lerp(day, const Color(0xFF8A4F6A), 0.28)!,
    CityLight.night => Color.lerp(day, const Color(0xFF111734), 0.66)!,
  };

  /// Further things fade into the sky colour.
  Color haze(Color day, double depth) => Color.lerp(tone(day), skyLow, depth)!;

  Color shade(Color col, double k) => Color.lerp(col, Colors.black, k)!;
  Color tint(Color col, double k) => Color.lerp(col, Colors.white, k)!;

  Color get window => night ? const Color(0xFFFFD27A) : const Color(0x66FFFFFF);

  Paint fill(Color col) => Paint()
    ..color = col
    ..isAntiAlias = true;

  Paint stroke(Color col, double width) => Paint()
    ..color = col
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeCap = StrokeCap.round;

  /// Vertical gradient for a shape: lit at the top, a touch darker below.
  Paint grad(Rect r, Color top, Color bottom) => Paint()
    ..shader = ui.Gradient.linear(r.topCenter, r.bottomCenter, [top, bottom]);

  /// Horizontal gradient: the sun side lit, the other in shade.
  Paint side(Rect r, Color col, {double dark = 0.3}) =>
      Paint()
        ..shader = ui.Gradient.linear(
          r.centerLeft,
          r.centerRight,
          sunLeft
              ? [tint(col, 0.12), shade(col, dark)]
              : [shade(col, dark), tint(col, 0.12)],
        );

  bool get sunLeft => light == CityLight.sunset;

  double mover(double speed, double phase) =>
      ((t * speed + phase) % 1.3 - 0.15) * w;

  // ------------------------------------------------------------------ sky

  void sky() {
    final r = Rect.fromLTWH(0, 0, w, ground);
    final cols = skyColors;
    c.drawRect(
      r,
      Paint()
        ..shader = ui.Gradient.linear(r.topCenter, Offset(0, horizon), cols, [
          for (var i = 0; i < cols.length; i++) i / (cols.length - 1),
        ]),
    );
    if (night) {
      for (final (x, y, k) in Motion.scatter(city.hashCode, 90)) {
        final a = 0.35 + 0.55 * (0.5 + 0.5 * math.sin(t * 2 + x * 40));
        c.drawCircle(
          Offset(x * w, y * horizon * 0.85),
          0.6 + k * 1.4,
          fill(Colors.white.withValues(alpha: a)),
        );
      }
      final moon = Offset(w * 0.8, h * 0.11);
      c.drawCircle(
        moon,
        70,
        Paint()
          ..shader = ui.Gradient.radial(moon, 70, [
            const Color(0x44FFF4C9),
            const Color(0x00FFF4C9),
          ]),
      );
      c.drawCircle(moon, 22, fill(const Color(0xFFFFF4D6)));
      c.drawCircle(
        moon + const Offset(-6, -4),
        4,
        fill(const Color(0x22000000)),
      );
      c.drawCircle(moon + const Offset(7, 6), 3, fill(const Color(0x1A000000)));
    } else {
      final sun = light == CityLight.day
          ? Offset(w * 0.8, h * 0.1)
          : Offset(w * 0.22, horizon - 30);
      final glow = sunset ? 220.0 : 120.0;
      c.drawCircle(
        sun,
        glow,
        Paint()
          ..shader = ui.Gradient.radial(sun, glow, [
            const Color(0x88FFF0C0),
            const Color(0x00FFF0C0),
          ]),
      );
      c.drawCircle(
        sun,
        sunset ? 34 : 24,
        fill(sunset ? const Color(0xFFFFE0A0) : const Color(0xFFFFF6D0)),
      );
    }
    clouds();
  }

  void clouds() {
    final col = switch (light) {
      CityLight.day => Colors.white.withValues(alpha: 0.85),
      CityLight.sunset => const Color(0xFFFFC2A0).withValues(alpha: 0.8),
      CityLight.night => const Color(0xFF3A4373).withValues(alpha: 0.6),
    };
    for (final (x0, y0, k) in Motion.scatter(city.hashCode ^ 77, 5)) {
      final x = ((x0 + t * (0.004 + k * 0.004)) % 1.4 - 0.2) * w;
      final y = h * 0.05 + y0 * horizon * 0.45;
      final s = 0.6 + k * 0.8;
      final p = Path();
      for (final (dx, dy, r) in const [
        (0.0, 0.0, 22.0),
        (24.0, -10.0, 26.0),
        (52.0, -2.0, 20.0),
        (34.0, 8.0, 18.0),
        (10.0, 8.0, 16.0),
      ]) {
        p.addOval(
          Rect.fromCircle(
            center: Offset(x + dx * s, y + dy * s),
            radius: r * s,
          ),
        );
      }
      c.drawPath(p, fill(col));
      c.drawPath(
        p.shift(Offset(0, 6 * s)),
        fill(shade(col, 0.08).withValues(alpha: 0.25)),
      );
    }
  }

  void birds(int n, {double y0 = 0.2}) {
    if (night) return;
    for (var i = 0; i < n; i++) {
      final x = mover(0.045, i * 0.23),
          y = h * y0 + math.sin(t * 2 + i) * 12 + i * 11;
      final f = math.sin(t * 9 + i * 2) * 4;
      c.drawPath(
        Path()
          ..moveTo(x - 10, y - f)
          ..quadraticBezierTo(x - 4, y - 5, x, y)
          ..quadraticBezierTo(x + 4, y - 5, x + 10, y - f),
        stroke(tone(const Color(0xFF3A3F4A)), 2),
      );
    }
  }

  // ------------------------------------------------------------ landscape

  /// A soft ridge line at [base] with [amp] wiggle, faded by [depth].
  void ridge(
    double base,
    double amp,
    Color col,
    double depth, {
    int seed = 1,
    double freq = 1,
  }) {
    final r = math.Random(seed);
    final ph = r.nextDouble() * 10;
    final p = Path()..moveTo(0, horizon + 2);
    for (var x = 0.0; x <= w + 10; x += 8) {
      final y =
          base -
          amp *
              (0.55 +
                  0.25 * math.sin(x / 70 * freq + ph) +
                  0.2 * math.sin(x / 23 * freq + ph * 2));
      p.lineTo(x, y);
    }
    p
      ..lineTo(w, horizon + 2)
      ..close();
    final b = p.getBounds();
    c.drawPath(
      p,
      grad(b, haze(col, depth), haze(shade(col, 0.15), depth * 0.8)),
    );
  }

  /// Small far-off houses dotting a ridge.
  void townOnRidge(
    double base,
    double amp,
    Color roof,
    Color wall,
    double depth, {
    int seed = 3,
    int n = 26,
  }) {
    final r = math.Random(seed);
    for (var i = 0; i < n; i++) {
      final x = r.nextDouble() * w;
      final y = base - amp * (0.2 + r.nextDouble() * 0.5);
      final bw = 8 + r.nextDouble() * 10, bh = 6 + r.nextDouble() * 8;
      c.drawRect(
        Rect.fromLTWH(x, y, bw, bh + (horizon - y)),
        fill(haze(wall, depth)),
      );
      c.drawPath(
        Path()..addPolygon([
          Offset(x - 1, y),
          Offset(x + bw / 2, y - 5),
          Offset(x + bw + 1, y),
        ], true),
        fill(haze(roof, depth)),
      );
      if (night && r.nextDouble() < 0.6) {
        c.drawRect(Rect.fromLTWH(x + bw / 2 - 1.5, y + 3, 3, 3), fill(window));
      }
    }
  }

  /// A band of buildings with windows. [depth] fades it, [tall] scales.
  void skyline(
    double tall,
    double depth, {
    int seed = 1,
    Color base = const Color(0xFF7D8AA8),
    double minW = 26,
    double maxW = 60,
    bool roofs = false,
  }) {
    final r = math.Random(seed + city.hashCode);
    var x = -10.0;
    while (x < w) {
      final bw = minW + r.nextDouble() * (maxW - minW);
      final bh = (36 + r.nextDouble() * 90) * tall;
      final col = Color.lerp(base, shade(base, 0.25), r.nextDouble())!;
      final rect = Rect.fromLTWH(x, horizon - bh, bw - 3, bh);
      c.drawRect(rect, side(rect, haze(col, depth), dark: 0.18));
      if (roofs) {
        c.drawRect(
          Rect.fromLTWH(x - 2, horizon - bh - 3, bw + 1, 4),
          fill(haze(shade(col, 0.3), depth)),
        );
      }
      if (depth < 0.6) {
        for (var wy = horizon - bh + 7; wy < horizon - 6; wy += 11) {
          for (var wx = x + 4; wx < x + bw - 8; wx += 8) {
            final lit = night ? r.nextDouble() < 0.45 : r.nextDouble() < 0.7;
            if (lit) {
              c.drawRect(
                Rect.fromLTWH(wx, wy, 3.5, 5),
                fill(Color.lerp(window, skyLow, depth)!),
              );
            }
          }
        }
      }
      x += bw;
    }
  }

  void water(Color day, {double top = 0}) {
    final y0 = horizon + top;
    final r = Rect.fromLTWH(0, y0, w, ground - y0);
    c.drawRect(r, grad(r, tone(tint(day, 0.15)), tone(shade(day, 0.25))));
    // Sky glow on the water.
    if (!night) {
      final sx = light == CityLight.day ? w * 0.8 : w * 0.22;
      c.drawRect(
        r,
        Paint()
          ..shader = ui.Gradient.radial(Offset(sx, y0), w * 0.35, [
            Colors.white.withValues(alpha: 0.25),
            Colors.white.withValues(alpha: 0),
          ]),
      );
    }
    for (var i = 0; i < 14; i++) {
      final k = i / 14;
      final y = y0 + 4 + k * (r.height - 6);
      final x = ((i * 0.37 + t * (0.02 + k * 0.03)) % 1.2 - 0.1) * w;
      final len = 14 + 30 * k;
      c.drawLine(
        Offset(x, y),
        Offset(x + len, y),
        stroke(Colors.white.withValues(alpha: 0.18 + 0.2 * k), 1 + k * 1.5),
      );
    }
  }

  /// Night: lights shimmering down into the water.
  void reflections(List<double> xs, {Color? col}) {
    if (!night && !sunset) return;
    final cc =
        col ?? (night ? const Color(0xFFFFD27A) : const Color(0xFFFFC890));
    for (final x in xs) {
      for (var i = 0; i < 6; i++) {
        final y = horizon + 6 + i * 7.0;
        final wob = math.sin(t * 3 + i + x) * 4;
        c.drawLine(
          Offset(x - 6 + wob, y),
          Offset(x + 6 + wob, y),
          stroke(cc.withValues(alpha: 0.5 - i * 0.07), 2),
        );
      }
    }
  }

  void tree(Offset base, double s, {Color leaf = const Color(0xFF4E8B5A)}) {
    c.drawRect(
      Rect.fromCenter(
        center: base - Offset(0, 8 * s),
        width: 5 * s,
        height: 16 * s,
      ),
      fill(tone(const Color(0xFF6B4A30))),
    );
    final l = tone(leaf);
    for (final (dx, dy, r) in const [
      (0.0, -26.0, 13.0),
      (-9.0, -18.0, 10.0),
      (9.0, -18.0, 10.0),
    ]) {
      c.drawCircle(base + Offset(dx * s, dy * s), r * s, fill(l));
    }
    c.drawCircle(base + Offset(-4 * s, -30 * s), 5 * s, fill(tint(l, 0.15)));
  }

  void cypress(Offset base, double s) {
    final col = tone(const Color(0xFF2F5B3A));
    c.drawPath(
      Path()
        ..moveTo(base.dx, base.dy - 70 * s)
        ..quadraticBezierTo(
          base.dx + 12 * s,
          base.dy - 30 * s,
          base.dx + 5 * s,
          base.dy,
        )
        ..lineTo(base.dx - 5 * s, base.dy)
        ..quadraticBezierTo(
          base.dx - 12 * s,
          base.dy - 30 * s,
          base.dx,
          base.dy - 70 * s,
        ),
      fill(col),
    );
  }

  void palm(Offset base, double s, {bool lean = false}) {
    final trunk = tone(const Color(0xFF8A6A48));
    final top = base + Offset((lean ? 26 : 10) * s, -90 * s);
    final tp = Path()
      ..moveTo(base.dx - 4 * s, base.dy)
      ..quadraticBezierTo(
        base.dx + (lean ? 2 : 8) * s,
        base.dy - 50 * s,
        top.dx - 2 * s,
        top.dy,
      )
      ..lineTo(top.dx + 2 * s, top.dy)
      ..quadraticBezierTo(
        base.dx + (lean ? 8 : 12) * s,
        base.dy - 50 * s,
        base.dx + 4 * s,
        base.dy,
      )
      ..close();
    c.drawPath(tp, fill(trunk));
    for (var i = 0; i < 7; i++) {
      c.drawLine(
        base + Offset(-3 * s, -i * 12 * s),
        base + Offset(3 * s, -i * 12 * s - 3 * s),
        stroke(shade(trunk, 0.3), 1.2),
      );
    }
    final leaf = tone(const Color(0xFF3F8A4C));
    final sway = math.sin(t * 1.5) * 0.06;
    for (var i = 0; i < 7; i++) {
      final a = -math.pi + i * math.pi / 6 + sway;
      final tip =
          top + Offset(math.cos(a) * 46 * s, math.sin(a) * 20 * s + 18 * s);
      final mid =
          top + Offset(math.cos(a) * 24 * s, math.sin(a) * 26 * s - 6 * s);
      c.drawPath(
        Path()
          ..moveTo(top.dx, top.dy)
          ..quadraticBezierTo(mid.dx, mid.dy - 6 * s, tip.dx, tip.dy)
          ..quadraticBezierTo(mid.dx, mid.dy + 4 * s, top.dx, top.dy),
        fill(i.isEven ? leaf : shade(leaf, 0.15)),
      );
    }
  }

  /// A side-view boat. [kind]: 0 ferry, 1 sailboat, 2 felucca, 3 motorboat.
  void boat(Offset o, double s, int kind, {bool flip = false}) {
    c.save();
    c.translate(o.dx, o.dy + math.sin(t * 2 + o.dx) * 1.5);
    if (flip) c.scale(-1, 1);
    c.scale(s);
    final hull = Path()
      ..moveTo(-40, -6)
      ..lineTo(40, -6)
      ..lineTo(32, 6)
      ..lineTo(-34, 6)
      ..close();
    switch (kind) {
      case 0: // City ferry: white, a red band, a funnel with smoke.
        c.drawPath(hull, fill(tone(Colors.white)));
        c.drawRect(
          const Rect.fromLTWH(-38, -2, 76, 3),
          fill(tone(const Color(0xFFC0392B))),
        );
        c.drawRect(
          const Rect.fromLTWH(-28, -18, 50, 12),
          fill(tone(const Color(0xFFF2F2F2))),
        );
        for (var i = 0; i < 6; i++) {
          c.drawRect(
            Rect.fromLTWH(-25 + i * 8.0, -15, 5, 5),
            fill(night ? window : tone(const Color(0xFF34495E))),
          );
        }
        c.drawRect(
          const Rect.fromLTWH(-4, -28, 8, 10),
          fill(tone(const Color(0xFF2C3E50))),
        );
        c.drawRect(
          const Rect.fromLTWH(-4, -28, 8, 3),
          fill(tone(const Color(0xFFC0392B))),
        );
        for (var i = 0; i < 4; i++) {
          final k = (t * 0.6 + i / 4) % 1;
          c.drawCircle(
            Offset(-8 - k * 30, -32 - k * 14),
            3 + k * 6,
            fill(Colors.white.withValues(alpha: 0.4 * (1 - k))),
          );
        }
      case 1: // Sailboat.
        c.drawPath(hull, fill(tone(const Color(0xFF2E4A6B))));
        c.drawLine(
          const Offset(0, -6),
          const Offset(0, -64),
          stroke(tone(const Color(0xFF6B5B4B)), 2),
        );
        c.drawPath(
          Path()..addPolygon(const [
            Offset(2, -62),
            Offset(30, -10),
            Offset(2, -10),
          ], true),
          fill(tone(Colors.white)),
        );
        c.drawPath(
          Path()..addPolygon(const [
            Offset(-2, -54),
            Offset(-24, -10),
            Offset(-2, -10),
          ], true),
          fill(tone(const Color(0xFFEDE6D6))),
        );
      case 2: // Felucca: a long hull and one big slanted lateen sail.
        c.drawPath(
          Path()
            ..moveTo(-36, -4)
            ..quadraticBezierTo(0, 10, 36, -6)
            ..lineTo(30, 2)
            ..quadraticBezierTo(0, 12, -30, 2)
            ..close(),
          fill(tone(const Color(0xFF7A5230))),
        );
        c.drawLine(
          const Offset(-4, 0),
          const Offset(-4, -36),
          stroke(tone(const Color(0xFF5B3E24)), 2),
        );
        c.drawPath(
          Path()..addPolygon(const [
            Offset(-30, -8),
            Offset(26, -70),
            Offset(-2, -6),
          ], true),
          fill(tone(const Color(0xFFF4EEDF))),
        );
      default: // Motorboat with a wake.
        c.drawPath(hull, fill(tone(Colors.white)));
        c.drawRect(
          const Rect.fromLTWH(-10, -14, 22, 8),
          fill(tone(const Color(0xFF5DADE2))),
        );
        c.drawLine(
          const Offset(-40, 5),
          const Offset(-80, 7),
          stroke(Colors.white.withValues(alpha: 0.6), 3),
        );
    }
    c.restore();
  }

  void car(
    Offset o,
    Color body,
    double s, {
    bool flip = false,
    bool taxi = false,
  }) {
    c.save();
    c.translate(o.dx, o.dy);
    if (flip) c.scale(-1, 1);
    c.scale(s);
    final b = tone(body);
    c.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-24, -14, 48, 12),
        const Radius.circular(4),
      ),
      fill(b),
    );
    c.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-14, -24, 28, 12),
        const Radius.circular(5),
      ),
      fill(b),
    );
    c.drawRect(
      const Rect.fromLTWH(-11, -21, 10, 7),
      fill(tone(const Color(0xFFBFE3F2))),
    );
    c.drawRect(
      const Rect.fromLTWH(1, -21, 10, 7),
      fill(tone(const Color(0xFFBFE3F2))),
    );
    if (taxi) {
      c.drawRect(
        const Rect.fromLTWH(-5, -28, 10, 4),
        fill(tone(const Color(0xFFFFF3B0))),
      );
    }
    for (final x in [-14.0, 14.0]) {
      c.drawCircle(Offset(x, -2), 5, fill(const Color(0xFF222222)));
      c.drawCircle(Offset(x, -2), 2, fill(const Color(0xFF999999)));
    }
    if (night) {
      c.drawCircle(const Offset(24, -9), 2.5, fill(const Color(0xFFFFF3B0)));
      c.drawPath(
        Path()..addPolygon(const [
          Offset(24, -9),
          Offset(70, -18),
          Offset(70, 2),
        ], true),
        fill(const Color(0xFFFFF3B0).withValues(alpha: 0.15)),
      );
    }
    c.restore();
  }

  /// A low quay or promenade in front of the water.
  void quay(Color day, {double hgt = 14}) {
    final r = Rect.fromLTWH(0, ground - hgt, w, hgt);
    c.drawRect(r, grad(r, tone(tint(day, 0.1)), tone(shade(day, 0.2))));
    for (var x = 0.0; x < w; x += 28) {
      c.drawLine(
        Offset(x, ground - hgt),
        Offset(x, ground),
        stroke(tone(shade(day, 0.25)), 1),
      );
    }
    // Lamp posts.
    for (var x = w * 0.08; x < w; x += w * 0.28) {
      c.drawLine(
        Offset(x, ground - hgt),
        Offset(x, ground - hgt - 40),
        stroke(tone(const Color(0xFF2E3440)), 2.5),
      );
      final lamp = Offset(x, ground - hgt - 42);
      if (night) {
        c.drawCircle(
          lamp,
          18,
          Paint()
            ..shader = ui.Gradient.radial(lamp, 18, [
              const Color(0x88FFD27A),
              const Color(0x00FFD27A),
            ]),
        );
      }
      c.drawCircle(
        lamp,
        4,
        fill(night ? const Color(0xFFFFE6A8) : tone(const Color(0xFF2E3440))),
      );
    }
  }

  // ------------------------------------------------------------- cities

  void paint() {
    sky();
    switch (city) {
      case 'istanbul':
        _istanbul();
      case 'paris':
        _paris();
      case 'rome':
        _rome();
      case 'tokyo':
        _tokyo();
      case 'cairo':
        _cairo();
      case 'new_york':
        _newYork();
      case 'rio':
        _rio();
      case 'sydney':
        _sydney();
      default:
        ridge(horizon, 50, const Color(0xFF7D9A8A), 0.4);
        skyline(1, 0.2);
        water(const Color(0xFF3E8FB8));
    }
  }

  // Istanbul: the Asian shore and the Bosphorus Bridge far off, the Blue
  // Mosque and Hagia Sophia on the hill, Galata Tower, ferries and gulls.
  void _istanbul() {
    ridge(horizon - 6, 46, const Color(0xFF7E95A3), 0.55, seed: 4);
    townOnRidge(
      horizon - 6,
      40,
      const Color(0xFFB0705A),
      const Color(0xFFE6DCCB),
      0.5,
      seed: 9,
      n: 40,
    );
    _suspensionBridge(w * 0.62, w * 1.05, horizon - 4, 70, 0.45);
    ridge(horizon + 2, 26, const Color(0xFF8FA17F), 0.25, seed: 7, freq: 0.7);
    townOnRidge(
      horizon + 2,
      24,
      const Color(0xFFB4633E),
      const Color(0xFFF0E6D2),
      0.15,
      seed: 12,
      n: 46,
    );
    _mosque(Offset(w * 0.66, horizon), 1.15, minarets: 6);
    _mosque(Offset(w * 0.9, horizon), 0.8, minarets: 4, hagia: true);
    _galata(Offset(w * 0.28, horizon), 1.0);
    water(const Color(0xFF2F7FA8));
    reflections([w * 0.28, w * 0.6, w * 0.66, w * 0.72, w * 0.9]);
    boat(Offset(mover(0.018, 0.1), horizon + 30), 1.0, 0, flip: true);
    boat(Offset(mover(0.012, 0.75), horizon + 14), 0.55, 0);
    birds(5);
  }

  void _suspensionBridge(
    double x0,
    double x1,
    double deck,
    double tower,
    double depth,
  ) {
    final col = haze(const Color(0xFF8D99A6), depth);
    final t1 = x0 + (x1 - x0) * 0.2, t2 = x0 + (x1 - x0) * 0.8;
    for (final tx in [t1, t2]) {
      c.drawRect(Rect.fromLTWH(tx - 3, deck - tower, 6, tower), fill(col));
    }
    c.drawLine(Offset(x0, deck - 6), Offset(x1, deck - 6), stroke(col, 3));
    final cable = Path()
      ..moveTo(x0, deck - 8)
      ..quadraticBezierTo((x0 + t1) / 2, deck - tower * 0.5, t1, deck - tower)
      ..quadraticBezierTo((t1 + t2) / 2, deck + tower * 0.1, t2, deck - tower)
      ..quadraticBezierTo((t2 + x1) / 2, deck - tower * 0.5, x1, deck - 8);
    c.drawPath(cable, stroke(col, 1.4));
    if (night) {
      for (var x = x0; x < x1; x += 10) {
        c.drawCircle(
          Offset(x, deck - 6),
          1.4,
          fill(
            Color.lerp(
              const Color(0xFF9AD0FF),
              const Color(0xFFFF8AD8),
              (math.sin(t + x / 40) + 1) / 2,
            )!,
          ),
        );
      }
    }
  }

  /// A cascade of domes with pencil minarets (the Blue Mosque), or the
  /// broader, buttressed Hagia Sophia in its pinkish stone.
  void _mosque(Offset base, double k, {int minarets = 4, bool hagia = false}) {
    final stone = hagia ? const Color(0xFFD9A79A) : const Color(0xFFC9CCD3);
    final lead = hagia ? const Color(0xFF8D96A0) : const Color(0xFF9DA6B3);
    final body = Rect.fromLTWH(
      base.dx - 70 * k,
      base.dy - 44 * k,
      140 * k,
      44 * k,
    );
    c.drawRect(body, side(body, tone(stone)));
    // Arched windows.
    for (var i = 0; i < 7; i++) {
      final wx = body.left + 10 * k + i * 18 * k;
      c.drawRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTWH(wx, base.dy - 30 * k, 8 * k, 16 * k),
          topLeft: Radius.circular(4 * k),
          topRight: Radius.circular(4 * k),
        ),
        fill(night ? window : tone(shade(stone, 0.35))),
      );
    }
    void dome(Offset ctr, double r, {double drum = 0}) {
      if (drum > 0) {
        final d = Rect.fromLTWH(ctr.dx - r * 0.9, ctr.dy - drum, r * 1.8, drum);
        c.drawRect(d, side(d, tone(stone)));
        for (var i = 0; i < 6; i++) {
          c.drawRect(
            Rect.fromLTWH(
              d.left + 4 * k + i * d.width / 6,
              d.top + 3 * k,
              3 * k,
              drum - 6 * k,
            ),
            fill(night ? window : tone(shade(stone, 0.4))),
          );
        }
      }
      final top = ctr - Offset(0, drum);
      final dr = Rect.fromCircle(center: top, radius: r);
      c.drawArc(
        dr,
        math.pi,
        math.pi,
        true,
        Paint()
          ..shader = ui.Gradient.radial(
            top - Offset(sunLeft ? r * 0.4 : -r * 0.4, r * 0.5),
            r * 1.3,
            [tone(tint(lead, 0.3)), tone(shade(lead, 0.3))],
          ),
      );
      c.drawLine(
        top - Offset(0, r),
        top - Offset(0, r + 8 * k),
        stroke(tone(const Color(0xFFC9A54A)), 1.6 * k),
      );
    }

    final y = base.dy - 44 * k;
    for (final dx in [-52.0, 52.0]) {
      dome(Offset(base.dx + dx * k, y), 12 * k);
    }
    for (final dx in [-30.0, 30.0]) {
      dome(Offset(base.dx + dx * k, y), 20 * k, drum: 6 * k);
    }
    dome(
      Offset(base.dx, y),
      (hagia ? 40 : 34) * k,
      drum: (hagia ? 16 : 12) * k,
    );
    if (hagia) {
      for (final dx in [-64.0, 64.0]) {
        c.drawPath(
          Path()..addPolygon([
            Offset(base.dx + dx * k - 8 * k, base.dy),
            Offset(base.dx + dx * k, y - 8 * k),
            Offset(base.dx + dx * k + 8 * k, base.dy),
          ], true),
          fill(tone(shade(stone, 0.15))),
        );
      }
    }

    // Minarets: slender, with balconies and a pointed lead cap.
    final spots = minarets == 6
        ? [-1.25, -0.95, -0.72, 0.72, 0.95, 1.25]
        : [-1.1, -0.85, 0.85, 1.1];
    for (final (i, s) in spots.indexed) {
      final mx = base.dx + s * 90 * k;
      final mh = (i == 0 || i == spots.length - 1 ? 150 : 170) * k;
      final shaft = Rect.fromLTWH(mx - 4 * k, base.dy - mh, 8 * k, mh);
      c.drawRect(shaft, side(shaft, tone(tint(stone, 0.1)), dark: 0.35));
      for (final f in [0.45, 0.65, 0.82]) {
        c.drawRect(
          Rect.fromCenter(
            center: Offset(mx, base.dy - mh * f),
            width: 13 * k,
            height: 3 * k,
          ),
          fill(tone(shade(stone, 0.2))),
        );
      }
      c.drawPath(
        Path()..addPolygon([
          Offset(mx - 5 * k, base.dy - mh),
          Offset(mx, base.dy - mh - 30 * k),
          Offset(mx + 5 * k, base.dy - mh),
        ], true),
        fill(tone(lead)),
      );
      if (night) {
        c.drawCircle(Offset(mx, base.dy - mh * 0.82), 3 * k, fill(window));
      }
    }
  }

  void _galata(Offset base, double k) {
    final stone = const Color(0xFFD8C7A8);
    final body = Rect.fromLTWH(
      base.dx - 22 * k,
      base.dy - 160 * k,
      44 * k,
      160 * k,
    );
    c.drawRect(body, side(body, tone(stone), dark: 0.4));
    for (var row = 0; row < 5; row++) {
      for (final dx in [-10.0, 6.0]) {
        c.drawRRect(
          RRect.fromRectAndCorners(
            Rect.fromLTWH(
              base.dx + dx * k,
              base.dy - 140 * k + row * 26 * k,
              5 * k,
              12 * k,
            ),
            topLeft: Radius.circular(3 * k),
            topRight: Radius.circular(3 * k),
          ),
          fill(night ? window : tone(shade(stone, 0.45))),
        );
      }
    }
    // Balcony gallery with arches.
    final gal = Rect.fromLTWH(
      base.dx - 26 * k,
      base.dy - 178 * k,
      52 * k,
      18 * k,
    );
    c.drawRect(gal, side(gal, tone(tint(stone, 0.05)), dark: 0.4));
    for (var i = 0; i < 6; i++) {
      c.drawRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTWH(
            gal.left + 3 * k + i * 8 * k,
            gal.top + 4 * k,
            5 * k,
            11 * k,
          ),
          topLeft: Radius.circular(3 * k),
          topRight: Radius.circular(3 * k),
        ),
        fill(night ? window : tone(const Color(0xFF6E6252))),
      );
    }
    c.drawRect(
      Rect.fromLTWH(
        gal.left - 3 * k,
        gal.bottom - 2 * k,
        gal.width + 6 * k,
        3 * k,
      ),
      fill(tone(shade(stone, 0.3))),
    );
    final cone = Path()
      ..addPolygon([
        Offset(base.dx - 27 * k, gal.top),
        Offset(base.dx, gal.top - 52 * k),
        Offset(base.dx + 27 * k, gal.top),
      ], true);
    c.drawPath(
      cone,
      side(cone.getBounds(), tone(const Color(0xFF6F7C8C)), dark: 0.4),
    );
    c.drawLine(
      Offset(base.dx, gal.top - 52 * k),
      Offset(base.dx, gal.top - 62 * k),
      stroke(tone(const Color(0xFFC9A54A)), 1.5),
    );
  }

  // Paris: zinc rooftops with chimneys, the Seine and its stone bridge,
  // the iron lattice of the Eiffel Tower (golden and sparkling at night).
  void _paris() {
    ridge(horizon - 4, 26, const Color(0xFF9AA6B5), 0.6, seed: 2);
    _sacreCoeur(Offset(w * 0.86, horizon - 34), 0.7);
    _haussmann(0.5, seed: 3);
    _haussmann(0.0, seed: 8, low: true);
    _eiffel(Offset(w * 0.42, horizon), 290);
    water(const Color(0xFF4C7C93), top: 14);
    _stoneBridge(horizon + 14);
    reflections([w * 0.42, w * 0.3, w * 0.7]);
    boat(Offset(mover(0.012, 0.3), horizon + 38), 0.8, 3, flip: true);
    quay(const Color(0xFFC9B79A));
    birds(3, y0: 0.16);
  }

  void _haussmann(double depth, {int seed = 1, bool low = false}) {
    final r = math.Random(seed);
    var x = -20.0;
    final wall = const Color(0xFFE6D7BC), roof = const Color(0xFF7D8896);
    while (x < w) {
      final bw = 50 + r.nextDouble() * 40;
      final bh = (low ? 30 : 52) + r.nextDouble() * 22;
      final rect = Rect.fromLTWH(x, horizon - bh, bw, bh);
      c.drawRect(
        rect,
        fill(
          haze(
            Color.lerp(wall, const Color(0xFFD9C6A3), r.nextDouble())!,
            depth,
          ),
        ),
      );
      // Mansard roof with dormers and chimneys.
      final rt = horizon - bh;
      c.drawPath(
        Path()..addPolygon([
          Offset(x, rt),
          Offset(x + 6, rt - 16),
          Offset(x + bw - 6, rt - 16),
          Offset(x + bw, rt),
        ], true),
        fill(haze(roof, depth)),
      );
      for (var dx = x + 10; dx < x + bw - 12; dx += 16) {
        c.drawRect(
          Rect.fromLTWH(dx, rt - 12, 6, 8),
          fill(haze(night ? window : tint(roof, 0.4), depth)),
        );
      }
      for (var i = 0; i < 2; i++) {
        c.drawRect(
          Rect.fromLTWH(x + 8 + i * (bw - 22), rt - 24, 7, 10),
          fill(haze(const Color(0xFFB56A4C), depth)),
        );
      }
      if (depth < 0.4) {
        for (var wy = rt + 6; wy < horizon - 8; wy += 13) {
          for (var wx = x + 6; wx < x + bw - 8; wx += 11) {
            c.drawRect(
              Rect.fromLTWH(wx, wy, 5, 8),
              fill(
                night && r.nextDouble() < 0.5
                    ? window
                    : haze(const Color(0xFF5E6878), depth),
              ),
            );
          }
          c.drawLine(
            Offset(x + 3, wy + 9),
            Offset(x + bw - 3, wy + 9),
            stroke(haze(const Color(0xFF3A3A3A), depth), 1),
          );
        }
      }
      x += bw + 2;
    }
  }

  void _sacreCoeur(Offset base, double k) {
    final col = haze(const Color(0xFFF2EFE6), 0.45);
    c.drawRect(
      Rect.fromLTWH(base.dx - 40 * k, base.dy - 30 * k, 80 * k, 30 * k),
      fill(col),
    );
    c.drawArc(
      Rect.fromCircle(center: base - Offset(0, 30 * k), radius: 22 * k),
      math.pi,
      math.pi,
      true,
      fill(col),
    );
    c.drawRect(
      Rect.fromLTWH(base.dx - 2 * k, base.dy - 64 * k, 4 * k, 12 * k),
      fill(col),
    );
    for (final dx in [-30.0, 30.0]) {
      c.drawArc(
        Rect.fromCircle(center: base + Offset(dx * k, -30 * k), radius: 9 * k),
        math.pi,
        math.pi,
        true,
        fill(col),
      );
    }
  }

  void _eiffel(Offset base, double hgt) {
    final iron = night
        ? const Color(0xFFE0A84A)
        : tone(const Color(0xFF6B5A48));
    final p = stroke(iron, 1.8);
    final top = base - Offset(0, hgt);
    double halfAt(double f) =>
        70 * math.pow((1 - f).clamp(0.0, 1.0), 2.2) + 4; // the curved flare
    Offset l(double f) => Offset(base.dx - halfAt(f), base.dy - hgt * f);
    Offset r(double f) => Offset(base.dx + halfAt(f), base.dy - hgt * f);
    // Glow behind at night.
    if (night) {
      c.drawCircle(
        base - Offset(0, hgt * 0.4),
        hgt * 0.6,
        Paint()
          ..shader = ui.Gradient.radial(
            base - Offset(0, hgt * 0.4),
            hgt * 0.6,
            [const Color(0x44FFB84A), const Color(0x00FFB84A)],
          ),
      );
    }
    // Legs: filled outlines with an inner edge.
    for (final s in [-1.0, 1.0]) {
      final outer = Path()..moveTo(base.dx + s * 70, base.dy);
      final inner = <Offset>[];
      for (var f = 0.0; f <= 1.001; f += 0.05) {
        final hx = halfAt(f);
        outer.lineTo(base.dx + s * hx, base.dy - hgt * f);
        inner.add(
          Offset(
            base.dx + s * math.max(2, hx - (26 * (1 - f) + 2.5)),
            base.dy - hgt * f,
          ),
        );
      }
      for (final pt in inner.reversed) {
        outer.lineTo(pt.dx, pt.dy);
      }
      outer.close();
      c.drawPath(outer, fill(iron));
    }
    // Lattice cross-bracing.
    for (var f = 0.04; f < 0.9; f += 0.045) {
      final g = f + 0.045;
      c.drawLine(l(f), r(g), p);
      c.drawLine(r(f), l(g), p);
    }
    // The arch between the legs and the platforms.
    c.drawArc(
      Rect.fromCenter(
        center: base - Offset(0, hgt * 0.04),
        width: 96,
        height: 64,
      ),
      math.pi,
      math.pi,
      false,
      stroke(iron, 3),
    );
    for (final f in [0.2, 0.47, 0.88]) {
      final hx = halfAt(f) + 6;
      c.drawRect(
        Rect.fromLTRB(
          base.dx - hx,
          base.dy - hgt * f - 4,
          base.dx + hx,
          base.dy - hgt * f + 2,
        ),
        fill(iron),
      );
      if (night) {
        for (var x = base.dx - hx; x < base.dx + hx; x += 6) {
          c.drawCircle(
            Offset(x, base.dy - hgt * f - 1),
            1,
            fill(const Color(0xFFFFF0C0)),
          );
        }
      }
    }
    c.drawLine(top, top - const Offset(0, 26), stroke(iron, 2));
    // Hourly sparkle at night.
    if (night) {
      for (final (x0, y0, k) in Motion.scatter(5, 30)) {
        if (math.sin(t * 12 + k * 40) > 0.6) {
          final f = y0 * 0.95;
          final x = base.dx + (x0 * 2 - 1) * halfAt(f);
          c.drawCircle(Offset(x, base.dy - hgt * f), 1.8, fill(Colors.white));
        }
      }
    }
  }

  void _stoneBridge(double y) {
    final col = tone(const Color(0xFFCDBB9A));
    final deck = Rect.fromLTWH(0, y - 8, w, 10);
    c.drawRect(deck, fill(col));
    final n = 5;
    final span = w / n;
    for (var i = 0; i < n; i++) {
      final x = i * span;
      final p = Path()
        ..moveTo(x, y + 2)
        ..lineTo(x + span, y + 2)
        ..lineTo(x + span, y + 22)
        ..lineTo(x + span - 6, y + 22)
        ..arcToPoint(
          Offset(x + 6, y + 22),
          radius: Radius.elliptical(span / 2 - 6, 18),
          clockwise: false,
        )
        ..lineTo(x, y + 22)
        ..close();
      c.drawPath(p, fill(shade(col, 0.08)));
    }
    for (var x = 0.0; x < w; x += 10) {
      c.drawLine(
        Offset(x, y - 8),
        Offset(x, y - 14),
        stroke(shade(col, 0.2), 1.5),
      );
    }
    c.drawLine(
      Offset(0, y - 14),
      Offset(w, y - 14),
      stroke(shade(col, 0.2), 1.5),
    );
  }

  // Rome: the dome of St Peter's in the haze, umbrella pines and cypresses,
  // the four-tier Colosseum with its broken rim, cobbles and a fountain.
  void _rome() {
    ridge(horizon - 2, 34, const Color(0xFFA3A88E), 0.55, seed: 5);
    _stPeter(Offset(w * 0.15, horizon - 6), 0.9);
    skyline(0.4, 0.4, seed: 2, base: const Color(0xFFD9A77A), roofs: true);
    for (final x in [0.05, 0.92, 0.97]) {
      cypress(Offset(w * x, horizon), 1.2);
    }
    _pine(Offset(w * 0.86, horizon), 1.0);
    _colosseum(Offset(w * 0.5, horizon), w * 0.62);
    final band = Rect.fromLTWH(0, horizon, w, ground - horizon);
    c.drawRect(
      band,
      grad(band, tone(const Color(0xFFC6B293)), tone(const Color(0xFFA8916E))),
    );
    final r = math.Random(4);
    for (var y = horizon + 4; y < ground; y += 9) {
      for (var x = (y ~/ 9).isOdd ? -6.0 : 0.0; x < w; x += 14) {
        c.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(x, y, 12, 7),
            const Radius.circular(3),
          ),
          fill(
            tone(
              Color.lerp(
                const Color(0xFFB09A78),
                const Color(0xFF8F7B5E),
                r.nextDouble(),
              )!,
            ),
          ),
        );
      }
    }
    _fountain(Offset(w * 0.14, ground - 6));
    _vespa(Offset(mover(0.035, 0.2), ground - 4));
    birds(3, y0: 0.18);
  }

  void _stPeter(Offset base, double k) {
    final col = haze(const Color(0xFFE6D8BE), 0.45);
    c.drawRect(
      Rect.fromLTWH(base.dx - 50 * k, base.dy - 26 * k, 100 * k, 26 * k),
      fill(col),
    );
    c.drawRect(
      Rect.fromLTWH(base.dx - 26 * k, base.dy - 46 * k, 52 * k, 20 * k),
      fill(col),
    );
    final dome = Path()
      ..moveTo(base.dx - 26 * k, base.dy - 46 * k)
      ..cubicTo(
        base.dx - 26 * k,
        base.dy - 90 * k,
        base.dx + 26 * k,
        base.dy - 90 * k,
        base.dx + 26 * k,
        base.dy - 46 * k,
      )
      ..close();
    c.drawPath(dome, fill(haze(const Color(0xFF9AA7AE), 0.45)));
    c.drawRect(
      Rect.fromLTWH(base.dx - 4 * k, base.dy - 98 * k, 8 * k, 14 * k),
      fill(col),
    );
  }

  void _pine(Offset base, double s) {
    c.drawPath(
      Path()
        ..moveTo(base.dx - 3 * s, base.dy)
        ..quadraticBezierTo(
          base.dx + 8 * s,
          base.dy - 40 * s,
          base.dx + 2 * s,
          base.dy - 80 * s,
        )
        ..lineTo(base.dx + 6 * s, base.dy - 80 * s)
        ..quadraticBezierTo(
          base.dx + 12 * s,
          base.dy - 40 * s,
          base.dx + 3 * s,
          base.dy,
        )
        ..close(),
      fill(tone(const Color(0xFF6B4A30))),
    );
    final canopy = Rect.fromCenter(
      center: base + Offset(4 * s, -90 * s),
      width: 90 * s,
      height: 30 * s,
    );
    c.drawOval(
      canopy,
      grad(
        canopy,
        tone(const Color(0xFF5A8A55)),
        tone(const Color(0xFF2F5B3A)),
      ),
    );
  }

  void _colosseum(Offset base, double wid) {
    final travertine = const Color(0xFFD9B88C);
    final hgt = 150.0;
    // Front (outer) wall: four tiers, the top tier broken on the right.
    final outline = Path()..moveTo(base.dx - wid / 2, base.dy);
    outline.lineTo(base.dx - wid / 2, base.dy - hgt);
    for (var x = 0.0; x <= 1.0; x += 0.02) {
      final broken = x > 0.58
          ? (hgt - 38) - (x - 0.58) * 40 + math.sin(x * 60) * 6
          : hgt;
      outline.lineTo(
        base.dx - wid / 2 + x * wid,
        base.dy - (x > 0.58 ? math.max(hgt - 60, broken) : broken),
      );
    }
    outline
      ..lineTo(base.dx + wid / 2, base.dy)
      ..close();
    final b = outline.getBounds();
    c.drawPath(
      outline,
      Paint()
        ..shader = ui.Gradient.linear(
          b.centerLeft,
          b.centerRight,
          [
            tone(shade(travertine, sunLeft ? 0.0 : 0.25)),
            tone(tint(travertine, 0.15)),
            tone(shade(travertine, sunLeft ? 0.3 : 0.05)),
          ],
          const [0, 0.45, 1],
        ),
    );
    c.save();
    c.clipPath(outline);
    // Arcades: three rows of arches with columns; the attic gets windows.
    const cols = 13;
    for (var row = 0; row < 3; row++) {
      final y = base.dy - 10 - row * 36;
      for (var i = 0; i < cols; i++) {
        final f = (i + 0.5) / cols;
        // Arches narrow towards the sides: the wall curves away.
        final curve = math.sin(f * math.pi);
        final cx = base.dx - wid / 2 + f * wid;
        final aw = (wid / cols - 8) * (0.55 + 0.45 * curve);
        c.drawRRect(
          RRect.fromRectAndCorners(
            Rect.fromCenter(center: Offset(cx, y - 13), width: aw, height: 26),
            topLeft: Radius.circular(aw / 2),
            topRight: Radius.circular(aw / 2),
          ),
          fill(
            night
                ? Color.lerp(
                    const Color(0xFF2A2450),
                    const Color(0xFFFFB45A),
                    0.55,
                  )!
                : tone(shade(travertine, 0.55)),
          ),
        );
      }
      c.drawRect(
        Rect.fromLTWH(base.dx - wid / 2, y - 32, wid, 4),
        fill(tone(tint(travertine, 0.2))),
      );
    }
    for (var i = 0; i < cols; i++) {
      final cx = base.dx - wid / 2 + (i + 0.5) / cols * wid;
      c.drawRect(
        Rect.fromCenter(
          center: Offset(cx, base.dy - hgt + 18),
          width: 6,
          height: 8,
        ),
        fill(tone(shade(travertine, 0.45))),
      );
    }
    // Weathering.
    final r = math.Random(11);
    for (var i = 0; i < 60; i++) {
      c.drawCircle(
        Offset(
          base.dx - wid / 2 + r.nextDouble() * wid,
          base.dy - r.nextDouble() * hgt,
        ),
        1 + r.nextDouble() * 2,
        fill(Colors.black.withValues(alpha: 0.06)),
      );
    }
    c.restore();
    if (night) {
      c.drawRect(
        Rect.fromLTWH(base.dx - wid / 2, base.dy - 20, wid, 20),
        Paint()
          ..shader = ui.Gradient.linear(
            Offset(0, base.dy),
            Offset(0, base.dy - 60),
            [const Color(0x55FFB45A), const Color(0x00FFB45A)],
          ),
      );
    }
  }

  void _fountain(Offset o) {
    final stone = tone(const Color(0xFFE2D6C0));
    c.drawOval(Rect.fromCenter(center: o, width: 80, height: 18), fill(stone));
    c.drawOval(
      Rect.fromCenter(center: o - const Offset(0, 2), width: 70, height: 12),
      fill(tone(const Color(0xFF5DA9C9))),
    );
    c.drawRect(
      Rect.fromCenter(center: o - const Offset(0, 18), width: 8, height: 30),
      fill(stone),
    );
    c.drawOval(
      Rect.fromCenter(center: o - const Offset(0, 32), width: 34, height: 8),
      fill(stone),
    );
    for (var i = 0; i < 8; i++) {
      final k = (t * 0.8 + i / 8) % 1;
      final a = i * math.pi / 4;
      final p =
          o -
          const Offset(0, 36) +
          Offset(math.cos(a) * k * 26, -math.sin(k * math.pi) * 16 + k * 30);
      c.drawCircle(p, 2, fill(Colors.white.withValues(alpha: 0.7 * (1 - k))));
    }
  }

  void _vespa(Offset o) {
    c.save();
    c.translate(o.dx, o.dy);
    c.scale(-1, 1);
    final body = tone(const Color(0xFF8CC7B5));
    c.drawCircle(const Offset(-14, -6), 6, fill(const Color(0xFF222222)));
    c.drawCircle(const Offset(16, -6), 6, fill(const Color(0xFF222222)));
    c.drawPath(
      Path()
        ..moveTo(-20, -8)
        ..quadraticBezierTo(-20, -24, -4, -22)
        ..lineTo(6, -12)
        ..lineTo(20, -10)
        ..lineTo(20, -6)
        ..lineTo(-20, -6)
        ..close(),
      fill(body),
    );
    c.drawLine(const Offset(14, -12), const Offset(10, -34), stroke(body, 3));
    c.drawLine(
      const Offset(6, -34),
      const Offset(16, -34),
      stroke(tone(const Color(0xFF333333)), 2.5),
    );
    // Rider.
    c.drawLine(
      const Offset(-4, -22),
      const Offset(-2, -42),
      stroke(tone(const Color(0xFFB5543C)), 7),
    );
    c.drawCircle(const Offset(-1, -50), 6, fill(tone(const Color(0xFFE8C4A0))));
    c.drawArc(
      Rect.fromCircle(center: const Offset(-1, -51), radius: 7),
      math.pi,
      math.pi,
      true,
      fill(tone(const Color(0xFFEEEEEE))),
    );
    c.restore();
  }

  // Tokyo: Mount Fuji, the red-and-white Tokyo Tower, a dense city with
  // neon at night, a shinkansen on the viaduct and falling blossom.
  void _tokyo() {
    _fuji(Offset(w * 0.68, horizon - 4), w * 1.25);
    skyline(0.55, 0.55, seed: 1,
      base: const Color(0xFF8C9AB8),
      minW: 18,
      maxW: 40,
    );
    skyline(0.6, 0.25, seed: 5, base: const Color(0xFF7A869E));
    _tokyoTower(Offset(w * 0.32, horizon), 240);
    _neon();
    final band = Rect.fromLTWH(0, horizon, w, ground - horizon);
    c.drawRect(
      band,
      grad(band, tone(const Color(0xFF8D919C)), tone(const Color(0xFF6E727C))),
    );
    // Viaduct.
    c.drawRect(
      Rect.fromLTWH(0, horizon + 24, w, 7),
      fill(tone(const Color(0xFFD0D3DA))),
    );
    for (var x = 20.0; x < w; x += 60) {
      c.drawRect(
        Rect.fromLTWH(x, horizon + 31, 8, ground - horizon - 31),
        fill(tone(const Color(0xFFB8BCC6))),
      );
    }
    _shinkansen(mover(0.07, 0.2), horizon + 24);
    _sakura(Offset(w * 0.08, ground), 1.1);
    _sakura(Offset(w * 0.94, ground), 0.9);
    // Falling petals.
    for (final (x0, y0, k) in Motion.scatter(31, 22)) {
      final y = ((y0 + t * (0.03 + k * 0.04)) % 1) * ground;
      final x = x0 * w + math.sin(t + k * 6) * 24;
      c.save();
      c.translate(x, y);
      c.rotate(t + k * 5);
      c.drawOval(
        const Rect.fromLTWH(-4, -2.5, 8, 5),
        fill(tone(const Color(0xFFF8BBD0))),
      );
      c.restore();
    }
  }

  void _fuji(Offset base, double wid) {
    final hgt = wid * 0.3;
    final p = Path()
      ..moveTo(base.dx - wid / 2, base.dy)
      ..quadraticBezierTo(
        base.dx - wid * 0.2,
        base.dy - hgt * 0.45,
        base.dx - wid * 0.07,
        base.dy - hgt,
      )
      ..lineTo(base.dx + wid * 0.07, base.dy - hgt)
      ..quadraticBezierTo(
        base.dx + wid * 0.2,
        base.dy - hgt * 0.45,
        base.dx + wid / 2,
        base.dy,
      )
      ..close();
    c.drawPath(
      p,
      grad(
        p.getBounds(),
        haze(const Color(0xFF5F79A8), 0.35),
        haze(const Color(0xFF8EA4C6), 0.5),
      ),
    );
    // Jagged snow cap.
    final snow = Path()
      ..moveTo(base.dx - wid * 0.07, base.dy - hgt)
      ..lineTo(base.dx + wid * 0.07, base.dy - hgt);
    final pts = [
      0.16,
      0.11,
      0.08,
      0.05,
      0.02,
      -0.02,
      -0.05,
      -0.09,
      -0.12,
      -0.16,
    ];
    for (final (i, f) in pts.indexed) {
      snow.lineTo(
        base.dx + wid * f * (i.isEven ? 1 : 0.95),
        base.dy - hgt + hgt * (i.isEven ? 0.28 : 0.18) + (i % 3) * 4,
      );
    }
    snow.close();
    c.drawPath(snow, fill(haze(Colors.white, 0.2)));
  }

  void _tokyoTower(Offset base, double hgt) {
    final red = tone(const Color(0xFFE2512E)),
        white = tone(const Color(0xFFF4F1EA));
    double half(double f) => 46 * math.pow((1 - f).clamp(0.0, 1.0), 1.6) + 2;
    for (var band = 0; band < 10; band++) {
      final f0 = band / 10, f1 = (band + 1) / 10;
      final p = Path()
        ..addPolygon([
          Offset(base.dx - half(f0), base.dy - hgt * f0),
          Offset(base.dx - half(f1), base.dy - hgt * f1),
          Offset(base.dx + half(f1), base.dy - hgt * f1),
          Offset(base.dx + half(f0), base.dy - hgt * f0),
        ], true);
      c.save();
      c.clipPath(p);
      final col = band.isEven ? red : white;
      for (var k = 0.0; k < 1; k += 0.25) {
        final y = base.dy - hgt * (f0 + (f1 - f0) * k);
        c.drawLine(
          Offset(base.dx - half(f0), y),
          Offset(base.dx + half(f0), y - hgt * 0.025),
          stroke(col, 1.4),
        );
        c.drawLine(
          Offset(base.dx + half(f0), y),
          Offset(base.dx - half(f0), y - hgt * 0.025),
          stroke(col, 1.4),
        );
      }
      c.restore();
      for (final s in [-1.0, 1.0]) {
        c.drawLine(
          Offset(base.dx + s * half(f0), base.dy - hgt * f0),
          Offset(base.dx + s * half(f1), base.dy - hgt * f1),
          stroke(col, 3),
        );
      }
    }
    for (final f in [0.32, 0.6]) {
      final r = Rect.fromCenter(
        center: Offset(base.dx, base.dy - hgt * f),
        width: half(f) * 2 + 12,
        height: 14,
      );
      c.drawRect(r, fill(white));
      c.drawRect(
        Rect.fromLTWH(r.left + 2, r.top + 4, r.width - 4, 5),
        fill(night ? window : tone(const Color(0xFF6E7B8C))),
      );
    }
    c.drawLine(
      base - Offset(0, hgt),
      base - Offset(0, hgt + 30),
      stroke(red, 2),
    );
    if (night) {
      c.drawCircle(
        base - Offset(0, hgt * 0.5),
        hgt * 0.6,
        Paint()
          ..shader = ui.Gradient.radial(
            base - Offset(0, hgt * 0.5),
            hgt * 0.6,
            [const Color(0x33FF7A3A), const Color(0x00FF7A3A)],
          ),
      );
      c.drawCircle(
        base - Offset(0, hgt + 30),
        2.5,
        fill(Color.lerp(Colors.red, Colors.white, (math.sin(t * 4) + 1) / 2)!),
      );
    }
  }

  void _neon() {
    final r = math.Random(17);
    const cols = [
      Color(0xFFFF4D8D),
      Color(0xFF4DD8FF),
      Color(0xFFFFD84D),
      Color(0xFF8DFF6A),
    ];
    for (var i = 0; i < 9; i++) {
      final x = r.nextDouble() * w, y = horizon - 20 - r.nextDouble() * 60;
      final col = cols[i % cols.length];
      final on = !night || math.sin(t * 3 + i * 1.7) > -0.7;
      final rect = Rect.fromLTWH(x, y, 6, 22 + r.nextDouble() * 20);
      if (night && on) {
        c.drawRect(
          rect.inflate(4),
          Paint()
            ..color = col.withValues(alpha: 0.25)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
        );
      }
      c.drawRect(
        rect,
        fill(night ? (on ? col : shade(col, 0.6)) : tone(shade(col, 0.2))),
      );
    }
  }

  void _shinkansen(double x, double y) {
    final body = tone(const Color(0xFFF4F6F8)),
        stripe = tone(const Color(0xFF1F5FB0));
    for (var car = 0; car < 4; car++) {
      final cx = x - car * 92;
      final r = Rect.fromLTWH(cx - 88, y - 20, 88, 18);
      c.drawRRect(
        RRect.fromRectAndRadius(r, const Radius.circular(4)),
        fill(body),
      );
      c.drawRect(Rect.fromLTWH(r.left, r.bottom - 6, r.width, 3), fill(stripe));
      for (var wx = r.left + 6; wx < r.right - 6; wx += 9) {
        c.drawRect(
          Rect.fromLTWH(wx, r.top + 4, 6, 5),
          fill(night ? window : tone(const Color(0xFF39475A))),
        );
      }
    }
    // The long duck-bill nose.
    c.drawPath(
      Path()
        ..moveTo(x, y - 20)
        ..quadraticBezierTo(x + 36, y - 18, x + 50, y - 3)
        ..lineTo(x, y - 2)
        ..close(),
      fill(body),
    );
    c.drawRect(Rect.fromLTWH(x, y - 8, 46, 3), fill(stripe));
    c.drawPath(
      Path()
        ..moveTo(x + 6, y - 18)
        ..quadraticBezierTo(x + 22, y - 17, x + 28, y - 12)
        ..lineTo(x + 6, y - 12)
        ..close(),
      fill(tone(const Color(0xFF39475A))),
    );
  }

  void _sakura(Offset base, double s) {
    final bark = tone(const Color(0xFF5A3E34));
    c.drawPath(
      Path()
        ..moveTo(base.dx - 6 * s, base.dy)
        ..quadraticBezierTo(
          base.dx - 2 * s,
          base.dy - 50 * s,
          base.dx - 20 * s,
          base.dy - 80 * s,
        )
        ..lineTo(base.dx - 12 * s, base.dy - 82 * s)
        ..quadraticBezierTo(
          base.dx + 6 * s,
          base.dy - 50 * s,
          base.dx + 6 * s,
          base.dy,
        )
        ..close(),
      fill(bark),
    );
    c.drawLine(
      base - Offset(0, 50 * s),
      base + Offset(30 * s, -86 * s),
      stroke(bark, 4 * s),
    );
    final r = math.Random(base.dx.toInt());
    for (var i = 0; i < 26; i++) {
      final p =
          base +
          Offset(
            (r.nextDouble() - 0.4) * 90 * s,
            -70 * s - r.nextDouble() * 50 * s,
          );
      c.drawCircle(
        p,
        (8 + r.nextDouble() * 10) * s,
        fill(
          tone(
            Color.lerp(
              const Color(0xFFF7C6D6),
              const Color(0xFFEE9AB5),
              r.nextDouble(),
            )!,
          ),
        ),
      );
    }
  }

  // Cairo: dunes, the three pyramids with their stepped courses and the
  // Sphinx, palms along the Nile, feluccas and a camel caravan.
  void _cairo() {
    ridge(horizon - 2, 16, const Color(0xFFE3C48C), 0.45, seed: 2, freq: 0.5);
    for (final (x, sz, d) in [
      (0.24, 170.0, 0.25),
      (0.52, 230.0, 0.15),
      (0.77, 120.0, 0.2),
    ]) {
      _pyramid(Offset(w * x, horizon), sz, d);
    }
    _sphinx(Offset(w * 0.86, horizon + 2), 0.8);
    final band = Rect.fromLTWH(0, horizon, w, ground - horizon);
    c.drawRect(
      band,
      grad(band, tone(const Color(0xFFEACD94)), tone(const Color(0xFFD9B377))),
    );
    final nile = Rect.fromLTWH(0, horizon + 22, w, 30);
    c.drawRect(
      nile,
      grad(nile, tone(const Color(0xFF3F98B0)), tone(const Color(0xFF2C7790))),
    );
    c.drawRect(
      Rect.fromLTWH(0, horizon + 18, w, 5),
      fill(tone(const Color(0xFF7FA35A))),
    );
    for (final x in [0.05, 0.14, 0.62, 0.95]) {
      palm(Offset(w * x, horizon + 20), 0.7, lean: x > 0.5);
    }
    boat(Offset(mover(0.012, 0.5), horizon + 44), 0.8, 2);
    _camels(mover(0.015, 0.0), ground - 6);
    // Heat shimmer.
    if (!night) {
      for (var i = 0; i < 4; i++) {
        final y = horizon - 30 - i * 18;
        final path = Path()..moveTo(0, y);
        for (var x = 0.0; x <= w; x += 20) {
          path.lineTo(x, y + math.sin(x / 30 + t * 3 + i) * 3);
        }
        c.drawPath(path, stroke(Colors.white.withValues(alpha: 0.1), 2));
      }
    }
  }

  void _pyramid(Offset base, double sz, double depth) {
    final apex = base - Offset(0, sz);
    final lit = haze(const Color(0xFFE8BE78), depth),
        dark = haze(const Color(0xFFB98A4C), depth);
    final front = Path()
      ..addPolygon([
        base - Offset(sz * 0.8, 0),
        apex,
        base + Offset(sz * 0.25, 0),
      ], true);
    final sidep = Path()
      ..addPolygon([
        apex,
        base + Offset(sz * 0.8, 0),
        base + Offset(sz * 0.25, 0),
      ], true);
    c.drawPath(front, fill(sunLeft ? lit : tint(lit, 0.05)));
    c.drawPath(sidep, fill(sunLeft ? shade(dark, 0.15) : dark));
    // Stone courses.
    for (var f = 0.06; f < 1; f += 0.06) {
      final y = base.dy - sz * f;
      final lx = base.dx - sz * 0.8 * (1 - f),
          mx = base.dx + sz * 0.25 * (1 - f),
          rx = base.dx + sz * 0.8 * (1 - f);
      c.drawLine(Offset(lx, y), Offset(mx, y), stroke(shade(lit, 0.12), 1));
      c.drawLine(Offset(mx, y), Offset(rx, y), stroke(shade(dark, 0.15), 1));
    }
  }

  void _sphinx(Offset base, double k) {
    final col = tone(const Color(0xFFD3A868));
    final body = Path()
      ..moveTo(base.dx - 70 * k, base.dy)
      ..lineTo(base.dx - 66 * k, base.dy - 18 * k)
      ..quadraticBezierTo(
        base.dx - 20 * k,
        base.dy - 26 * k,
        base.dx + 10 * k,
        base.dy - 24 * k,
      )
      ..lineTo(base.dx + 14 * k, base.dy - 46 * k)
      ..quadraticBezierTo(
        base.dx + 26 * k,
        base.dy - 56 * k,
        base.dx + 38 * k,
        base.dy - 46 * k,
      )
      ..lineTo(base.dx + 40 * k, base.dy - 26 * k)
      ..lineTo(base.dx + 66 * k, base.dy - 6 * k)
      ..lineTo(base.dx + 66 * k, base.dy)
      ..close();
    c.drawPath(body, side(body.getBounds(), col));
    c.drawLine(
      Offset(base.dx + 14 * k, base.dy - 40 * k),
      Offset(base.dx + 10 * k, base.dy - 26 * k),
      stroke(shade(col, 0.3), 2),
    );
  }

  void _camels(double x, double y) {
    final col = tone(const Color(0xFF9C6B3F));
    for (var i = 0; i < 3; i++) {
      final o = Offset(x - i * 70, y);
      final step = math.sin(t * 6 + i) * 3;
      for (final (lx, ph) in [
        (-14.0, 0.0),
        (-8.0, 1.0),
        (10.0, 2.0),
        (16.0, 3.0),
      ]) {
        c.drawLine(
          o + Offset(lx, -24),
          o + Offset(lx + math.sin(t * 6 + ph + i) * 3, 0),
          stroke(col, 3),
        );
      }
      c.drawPath(
        Path()
          ..moveTo(o.dx - 20, o.dy - 24)
          ..quadraticBezierTo(
            o.dx - 12,
            o.dy - 46 + step * 0.2,
            o.dx - 2,
            o.dy - 30,
          )
          ..quadraticBezierTo(o.dx + 6, o.dy - 42, o.dx + 16, o.dy - 26)
          ..lineTo(o.dx + 20, o.dy - 30)
          ..lineTo(o.dx + 30, o.dy - 46)
          ..lineTo(o.dx + 38, o.dy - 44)
          ..lineTo(o.dx + 32, o.dy - 38)
          ..lineTo(o.dx + 22, o.dy - 20)
          ..lineTo(o.dx - 20, o.dy - 20)
          ..close(),
        fill(col),
      );
      c.drawRect(
        Rect.fromLTWH(o.dx - 14, o.dy - 34, 14, 4),
        fill(tone(const Color(0xFFC0392B))),
      );
    }
  }

  // New York: Lady Liberty on her island, the Empire State and Chrysler
  // buildings in a deep Manhattan skyline, the Brooklyn Bridge, taxis.
  void _newYork() {
    skyline(
      2.0,
      0.6,
      seed: 4,
      base: const Color(0xFF8E9BB8),
      minW: 20,
      maxW: 44,
    );
    _empireState(Offset(w * 0.58, horizon), 1.0);
    _chrysler(Offset(w * 0.72, horizon), 0.9);
    skyline(1.2, 0.25, seed: 9, base: const Color(0xFF6E7890), roofs: true);
    _liberty(Offset(w * 0.12, horizon), 1.0);
    water(const Color(0xFF3E6F8E), top: 0);
    _brooklyn(horizon + 8);
    reflections([w * 0.5, w * 0.58, w * 0.72, w * 0.85]);
    quay(const Color(0xFF8A8F99), hgt: 26);
    for (var i = 0; i < 3; i++) {
      car(
        Offset(mover(0.05 + i * 0.012, i * 0.4), ground - 4 - (i % 2) * 6),
        const Color(0xFFF2C230),
        0.9,
        flip: i.isOdd,
        taxi: true,
      );
    }
    birds(2, y0: 0.15);
  }

  void _empireState(Offset base, double k) {
    final col = const Color(0xFFB9B4A8);
    final tiers = [
      (60.0, 150.0),
      (44.0, 40.0),
      (30.0, 30.0),
      (16.0, 24.0),
      (8.0, 20.0),
    ];
    var y = base.dy;
    for (final (wd, hg) in tiers) {
      final r = Rect.fromLTWH(base.dx - wd * k / 2, y - hg * k, wd * k, hg * k);
      c.drawRect(r, side(r, tone(col), dark: 0.35));
      if (wd > 20) {
        for (var wy = r.top + 4; wy < r.bottom - 3; wy += 7) {
          for (var wx = r.left + 3; wx < r.right - 3; wx += 5) {
            if ((wx * wy).toInt() % 5 != 0 || !night) {
              c.drawRect(
                Rect.fromLTWH(wx, wy, 2, 3.5),
                fill(night ? window : tone(const Color(0xFF6E7484))),
              );
            }
          }
        }
      }
      y -= hg * k;
    }
    c.drawLine(
      Offset(base.dx, y),
      Offset(base.dx, y - 40 * k),
      stroke(tone(const Color(0xFF8A8F99)), 2),
    );
    if (night) {
      c.drawRect(
        Rect.fromLTWH(base.dx - 15 * k, base.dy - 214 * k, 30 * k, 50 * k),
        Paint()
          ..shader = ui.Gradient.linear(
            Offset(0, base.dy - 164 * k),
            Offset(0, base.dy - 260 * k),
            [const Color(0x66FF5A5A), const Color(0x005A9AFF)],
          ),
      );
    }
  }

  void _chrysler(Offset base, double k) {
    final col = const Color(0xFFC8C3BA);
    final shaft = Rect.fromLTWH(
      base.dx - 24 * k,
      base.dy - 170 * k,
      48 * k,
      170 * k,
    );
    c.drawRect(shaft, side(shaft, tone(col), dark: 0.35));
    for (var wy = shaft.top + 4; wy < shaft.bottom - 3; wy += 7) {
      for (var wx = shaft.left + 3; wx < shaft.right - 3; wx += 5) {
        c.drawRect(
          Rect.fromLTWH(wx, wy, 2, 3.5),
          fill(
            night
                ? (wx.toInt() % 3 == 0 ? window : tone(const Color(0xFF4E5464)))
                : tone(const Color(0xFF6E7484)),
          ),
        );
      }
    }
    // The stacked sunburst crown.
    final steel = tone(const Color(0xFFDCE1E8));
    for (var i = 0; i < 5; i++) {
      final r = (20 - i * 3.5) * k;
      final cy = shaft.top - i * 11 * k;
      c.drawArc(
        Rect.fromCircle(center: Offset(base.dx, cy + r * 0.4), radius: r),
        math.pi,
        math.pi,
        true,
        fill(i.isEven ? steel : shade(steel, 0.2)),
      );
      for (var j = 0; j < 5; j++) {
        final a = math.pi + (j + 0.5) * math.pi / 5;
        c.drawPath(
          Path()..addPolygon([
            Offset(
              base.dx + math.cos(a) * r * 0.5,
              cy + r * 0.4 + math.sin(a) * r * 0.5,
            ),
            Offset(
              base.dx + math.cos(a - 0.12) * r * 0.85,
              cy + r * 0.4 + math.sin(a - 0.12) * r * 0.85,
            ),
            Offset(
              base.dx + math.cos(a + 0.12) * r * 0.85,
              cy + r * 0.4 + math.sin(a + 0.12) * r * 0.85,
            ),
          ], true),
          fill(night ? window : tone(const Color(0xFF4E5464))),
        );
      }
    }
    c.drawLine(
      Offset(base.dx, shaft.top - 50 * k),
      Offset(base.dx, shaft.top - 86 * k),
      stroke(steel, 2),
    );
  }

  void _liberty(Offset base, double k) {
    final green = tone(const Color(0xFF7FB8A4));
    final rock = tone(const Color(0xFF7D8A8C));
    c.drawPath(
      Path()..addPolygon([
        Offset(base.dx - 60 * k, base.dy),
        Offset(base.dx - 40 * k, base.dy - 10 * k),
        Offset(base.dx + 40 * k, base.dy - 10 * k),
        Offset(base.dx + 60 * k, base.dy),
      ], true),
      fill(rock),
    );
    // Star-shaped fort and pedestal.
    c.drawRect(
      Rect.fromLTWH(base.dx - 26 * k, base.dy - 22 * k, 52 * k, 12 * k),
      fill(tone(const Color(0xFFB7AE9A))),
    );
    final ped = Rect.fromLTWH(
      base.dx - 12 * k,
      base.dy - 60 * k,
      24 * k,
      38 * k,
    );
    c.drawRect(ped, side(ped, tone(const Color(0xFFCFC6B0))));
    // Robe, head with crown, raised arm with torch, tablet.
    final robe = Path()
      ..moveTo(base.dx - 10 * k, base.dy - 60 * k)
      ..quadraticBezierTo(
        base.dx - 12 * k,
        base.dy - 100 * k,
        base.dx - 5 * k,
        base.dy - 118 * k,
      )
      ..lineTo(base.dx + 6 * k, base.dy - 118 * k)
      ..quadraticBezierTo(
        base.dx + 12 * k,
        base.dy - 96 * k,
        base.dx + 10 * k,
        base.dy - 60 * k,
      )
      ..close();
    c.drawPath(robe, side(robe.getBounds(), green, dark: 0.35));
    c.drawCircle(Offset(base.dx, base.dy - 124 * k), 6 * k, fill(green));
    for (var i = -3; i <= 3; i++) {
      final a = -math.pi / 2 + i * 0.32;
      c.drawLine(
        Offset(base.dx, base.dy - 124 * k),
        Offset(
          base.dx + math.cos(a) * 13 * k,
          base.dy - 124 * k + math.sin(a) * 13 * k,
        ),
        stroke(green, 1.6 * k),
      );
    }
    c.drawLine(
      Offset(base.dx + 5 * k, base.dy - 114 * k),
      Offset(base.dx + 12 * k, base.dy - 150 * k),
      stroke(green, 4 * k),
    );
    final torch = Offset(base.dx + 12 * k, base.dy - 156 * k);
    c.drawCircle(
      torch,
      14 * k,
      Paint()
        ..shader = ui.Gradient.radial(torch, 14 * k, [
          const Color(0x99FFC85A),
          const Color(0x00FFC85A),
        ]),
    );
    c.drawCircle(torch, 4 * k, fill(const Color(0xFFFFC85A)));
    c.drawRect(
      Rect.fromLTWH(base.dx - 14 * k, base.dy - 104 * k, 7 * k, 12 * k),
      fill(shade(green, 0.2)),
    );
  }

  void _brooklyn(double y) {
    final stone = tone(const Color(0xFFB59E82));
    final x0 = w * 0.3, x1 = w * 1.1;
    for (final tx in [w * 0.48, w * 0.92]) {
      final r = Rect.fromLTWH(tx - 12, y - 70, 24, 70);
      c.drawRect(r, side(r, stone));
      for (final dx in [-6.0, 6.0]) {
        c.drawRRect(
          RRect.fromRectAndCorners(
            Rect.fromLTWH(tx + dx - 3.5, y - 60, 7, 26),
            topLeft: const Radius.circular(3.5),
            topRight: const Radius.circular(3.5),
          ),
          fill(tone(shade(stone, 0.5))),
        );
      }
    }
    c.drawLine(
      Offset(x0, y - 10),
      Offset(x1, y - 10),
      stroke(tone(const Color(0xFF5E6470)), 4),
    );
    final cable = Path()
      ..moveTo(x0, y - 12)
      ..quadraticBezierTo(w * 0.4, y - 40, w * 0.48, y - 70)
      ..quadraticBezierTo(w * 0.7, y - 4, w * 0.92, y - 70)
      ..quadraticBezierTo(w * 1.0, y - 40, x1, y - 12);
    c.drawPath(cable, stroke(tone(const Color(0xFF6B7280)), 1.6));
    if (night) {
      for (var x = x0; x < x1; x += 14) {
        c.drawCircle(Offset(x, y - 12), 1.6, fill(window));
      }
    }
  }

  // Rio: Sugarloaf and Corcovado with Christ the Redeemer, the cable car,
  // a hillside of colourful houses, palms and the curving beach.
  void _rio() {
    // Sugarloaf (rounded granite dome) and Corcovado.
    final sugar = Path()
      ..moveTo(w * 0.52, horizon)
      ..cubicTo(
        w * 0.6,
        horizon - 40,
        w * 0.66,
        horizon - 190,
        w * 0.76,
        horizon - 190,
      )
      ..cubicTo(
        w * 0.86,
        horizon - 190,
        w * 0.88,
        horizon - 60,
        w * 0.98,
        horizon,
      )
      ..close();
    c.drawPath(
      sugar,
      side(sugar.getBounds(), tone(const Color(0xFF7D8F7A)), dark: 0.35),
    );
    c.drawPath(
      sugar,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(0, horizon - 190),
          Offset(0, horizon),
          [tone(const Color(0x00000000)), tone(const Color(0xFF3F7A48))],
          const [0.45, 1],
        ),
    );
    final corc = Path()
      ..moveTo(0, horizon)
      ..lineTo(0, horizon - 120)
      ..quadraticBezierTo(w * 0.12, horizon - 210, w * 0.2, horizon - 226)
      ..lineTo(w * 0.24, horizon - 220)
      ..quadraticBezierTo(w * 0.34, horizon - 150, w * 0.46, horizon)
      ..close();
    c.drawPath(
      corc,
      grad(
        corc.getBounds(),
        tone(const Color(0xFF3F7A4A)),
        tone(const Color(0xFF2E5E3A)),
      ),
    );
    _christ(Offset(w * 0.215, horizon - 224), 1.5);
    // Cable car line from the Urca hill to the top.
    final a = Offset(w * 0.5, horizon - 60),
        b = Offset(w * 0.76, horizon - 190);
    c.drawLine(a, b, stroke(tone(const Color(0xFF333333)), 1));
    final k = (t * 0.03) % 1;
    final car = Offset.lerp(a, b, k)! + const Offset(0, 10);
    c.drawLine(
      car - const Offset(0, 10),
      car,
      stroke(tone(const Color(0xFF333333)), 1),
    );
    c.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: car + const Offset(0, 6),
          width: 22,
          height: 14,
        ),
        const Radius.circular(3),
      ),
      fill(tone(const Color(0xFFDDE6EE))),
    );
    _favela(Offset(w * 0.3, horizon), w * 0.22);
    water(const Color(0xFF2FA7C9));
    reflections([w * 0.215]);
    boat(Offset(mover(0.02, 0.6), horizon + 26), 0.7, 1);
    // Beach with foam.
    final beach = Path()
      ..moveTo(0, ground)
      ..lineTo(0, ground - 34)
      ..quadraticBezierTo(w * 0.5, ground - 16, w, ground - 30)
      ..lineTo(w, ground)
      ..close();
    c.drawPath(beach, fill(tone(const Color(0xFFF2DDAA))));
    final foam = Path()..moveTo(0, ground - 34);
    for (var x = 0.0; x <= w; x += 10) {
      final f = x / w;
      final shore =
          (1 - f) * (1 - f) * (ground - 34) +
          2 * f * (1 - f) * (ground - 16) +
          f * f * (ground - 30);
      foam.lineTo(x, shore - 3 + math.sin(x / 18 + t * 2) * 2);
    }
    c.drawPath(foam, stroke(Colors.white.withValues(alpha: 0.8), 3));
    palm(Offset(w * 0.08, ground - 18), 0.9);
    palm(Offset(w * 0.9, ground - 16), 0.8, lean: true);
  }

  void _christ(Offset base, double k) {
    final col = night ? const Color(0xFFF2EEDF) : tone(const Color(0xFFF1EFE8));
    if (night) {
      c.drawCircle(
        base - Offset(0, 20 * k),
        40 * k,
        Paint()
          ..shader = ui.Gradient.radial(base - Offset(0, 20 * k), 40 * k, [
            const Color(0x55FFFFFF),
            const Color(0x00FFFFFF),
          ]),
      );
    }
    c.drawRect(
      Rect.fromCenter(
        center: base - Offset(0, 4 * k),
        width: 10 * k,
        height: 8 * k,
      ),
      fill(shade(col, 0.15)),
    );
    c.drawPath(
      Path()..addPolygon([
        base - Offset(5 * k, 8 * k),
        base - Offset(4 * k, 36 * k),
        base + Offset(4 * k, -36 * k),
        base + Offset(5 * k, -8 * k),
      ], true),
      fill(col),
    );
    c.drawRect(
      Rect.fromCenter(
        center: base - Offset(0, 33 * k),
        width: 40 * k,
        height: 4 * k,
      ),
      fill(col),
    );
    c.drawCircle(base - Offset(0, 40 * k), 3.2 * k, fill(col));
  }

  void _favela(Offset base, double wid) {
    final r = math.Random(21);
    const cols = [
      Color(0xFFE57373),
      Color(0xFFFFD54F),
      Color(0xFF4FC3F7),
      Color(0xFFAED581),
      Color(0xFFFFB74D),
      Color(0xFFF06292),
      Color(0xFFFFFFFF),
    ];
    for (var i = 0; i < 70; i++) {
      final fx = r.nextDouble();
      final x = base.dx - wid / 2 + fx * wid;
      final hillY =
          base.dy - 70 * math.sin(fx * math.pi) * (0.4 + 0.6 * r.nextDouble());
      final bw = 8 + r.nextDouble() * 9, bh = 7 + r.nextDouble() * 8;
      final col = tone(cols[r.nextInt(cols.length)]);
      c.drawRect(
        Rect.fromLTWH(x, hillY, bw, base.dy - hillY),
        fill(shade(col, 0.15)),
      );
      c.drawRect(Rect.fromLTWH(x, hillY, bw, bh), fill(col));
      c.drawRect(
        Rect.fromLTWH(x + 2, hillY + 2, 3, 3),
        fill(night && r.nextDouble() < 0.7 ? window : shade(col, 0.45)),
      );
    }
  }

  // Sydney: the Harbour Bridge's steel arch, the Opera House's tiled
  // shells on Bennelong Point, ferries and sailboats on the harbour.
  void _sydney() {
    skyline(1.1, 0.55, seed: 6, base: const Color(0xFF8FA3BE));
    _harbourBridge(w * 0.42, w * 1.08, horizon - 6);
    _opera(Offset(w * 0.3, horizon + 4), 0.8);
    water(const Color(0xFF2F7FB0), top: 4);
    reflections([w * 0.18, w * 0.26, w * 0.34, w * 0.7]);
    boat(Offset(mover(0.018, 0.3), horizon + 30), 0.9, 0);
    boat(Offset(mover(0.012, 0.75), horizon + 52), 0.7, 1, flip: true);
    boat(Offset(mover(0.03, 0.1), horizon + 70), 0.6, 3);
    birds(4, y0: 0.14);
  }

  void _harbourBridge(double x0, double x1, double deck) {
    final steel = tone(const Color(0xFF6F7884));
    final span = x1 - x0;
    final top = deck - 120;
    // Granite pylons.
    for (final px in [x0, x0 + span * 0.82]) {
      final r = Rect.fromLTWH(
        px - 14,
        deck - 70,
        28,
        70 + (horizon - deck) + 4,
      );
      c.drawRect(r, side(r, tone(const Color(0xFFC9B79A))));
      c.drawRect(
        Rect.fromLTWH(px - 16, deck - 74, 32, 6),
        fill(tone(const Color(0xFFB3A184))),
      );
    }
    final ax0 = x0 + 14, ax1 = x0 + span * 0.82 - 14;
    Offset arch(double f, double off) => Offset(
      ax0 + (ax1 - ax0) * f,
      deck - 4 - (math.sin(f * math.pi)) * (deck - top - off),
    );
    final upper = Path(), lower = Path();
    for (var i = 0; i <= 40; i++) {
      final f = i / 40;
      final u = arch(f, 0), l = arch(f, 22);
      i == 0 ? upper.moveTo(u.dx, u.dy) : upper.lineTo(u.dx, u.dy);
      i == 0 ? lower.moveTo(l.dx, l.dy + 10) : lower.lineTo(l.dx, l.dy + 10);
    }
    c.drawPath(upper, stroke(steel, 5));
    c.drawPath(lower, stroke(steel, 4));
    for (var i = 0; i < 40; i++) {
      final f = i / 40, g = (i + 1) / 40;
      final u0 = arch(f, 0), l1 = arch(g, 22) + const Offset(0, 10);
      c.drawLine(u0, l1, stroke(steel, 1.2));
      c.drawLine(u0, arch(f, 22) + const Offset(0, 10), stroke(steel, 1.2));
    }
    // Hangers to the deck.
    for (var f = 0.1; f < 0.9; f += 0.05) {
      final p = arch(f, 22) + const Offset(0, 10);
      if (p.dy < deck - 12) {
        c.drawLine(p, Offset(p.dx, deck - 10), stroke(steel, 1));
      }
    }
    c.drawRect(Rect.fromLTWH(x0 - 20, deck - 12, span + 40, 6), fill(steel));
    if (night) {
      for (var x = x0; x < x1; x += 9) {
        c.drawCircle(Offset(x, deck - 9), 1.4, fill(window));
      }
    }
  }

  void _opera(Offset base, double k) {
    // Podium.
    final pod = Rect.fromLTWH(
      base.dx - 110 * k,
      base.dy - 14 * k,
      220 * k,
      14 * k,
    );
    c.drawRect(pod, side(pod, tone(const Color(0xFFD7B99A))));
    final tile = night
        ? const Color(0xFFF7F2E6)
        : tone(const Color(0xFFF4F1EA));
    final glass = night
        ? const Color(0xFFFFC870)
        : tone(const Color(0xFF9CB5C8));
    // Shells: back to front, each a pointed sail with a glassy mouth.
    final shells = [
      (-70.0, 0.8),
      (-36.0, 1.0),
      (-4.0, 1.15),
      (40.0, 0.7),
      (66.0, 0.85),
      (92.0, 0.6),
    ];
    for (final (dx, s) in shells) {
      final o = base + Offset(dx * k, -14 * k);
      final hgt = 90 * s * k, len = 50 * s * k;
      final shell = Path()
        ..moveTo(o.dx - len * 0.6, o.dy)
        ..quadraticBezierTo(
          o.dx - len * 0.5,
          o.dy - hgt * 0.8,
          o.dx + len * 0.35,
          o.dy - hgt,
        )
        ..quadraticBezierTo(
          o.dx + len * 0.1,
          o.dy - hgt * 0.4,
          o.dx + len * 0.5,
          o.dy,
        )
        ..close();
      final b = shell.getBounds();
      c.drawPath(
        shell,
        Paint()
          ..shader = ui.Gradient.linear(b.topLeft, b.bottomRight, [
            tint(tile, 0.3),
            shade(tile, 0.12),
          ]),
      );
      // Tile ribs.
      c.save();
      c.clipPath(shell);
      for (var i = 1; i < 6; i++) {
        final f = i / 6;
        c.drawLine(
          Offset(o.dx - len * 0.6 + len * 1.1 * f, o.dy),
          Offset(o.dx + len * 0.35, o.dy - hgt),
          stroke(shade(tile, 0.08), 0.8),
        );
      }
      c.restore();
      // Glass wall under the shell's mouth.
      c.drawPath(
        Path()..addPolygon([
          Offset(o.dx + len * 0.08, o.dy - hgt * 0.32),
          Offset(o.dx + len * 0.5, o.dy),
          Offset(o.dx + len * 0.12, o.dy),
        ], true),
        fill(glass),
      );
    }
  }
}
