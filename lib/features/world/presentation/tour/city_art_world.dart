part of 'city_art.dart';

/// The cities added for all seven continents, drawn with the same kit:
/// hazy layers, a signature landmark lit from the sun's side, and a
/// little life in the foreground.
extension CityArtWorld on CityArt {
  void paintMore() {
    switch (city) {
      case 'london':
        _london();
      case 'moscow':
        _moscow();
      case 'dubai':
        _dubai();
      case 'agra':
        _agra();
      case 'mecca':
        _mecca();
      case 'beijing':
        _beijing();
      case 'cape_town':
        _capeTown();
      case 'antarctica':
        _antarctica();
      case 'machu_picchu':
        _machuPicchu();
      case 'mexico':
        _mexico();
      case 'san_francisco':
        _sanFrancisco();
      default:
        ridge(horizon, 50, const Color(0xFF7D9A8A), 0.4);
        skyline(1, 0.2);
        water(const Color(0xFF3E8FB8));
    }
  }

  void _ground(Color top, Color bottom, {double from = 0}) {
    final r = Rect.fromLTWH(0, horizon + from, w, ground - horizon - from);
    c.drawRect(r, grad(r, tone(top), tone(bottom)));
  }

  void _box(Rect r, Color col, {double dark = 0.25}) => c.drawRect(r, side(r, tone(col), dark: dark));

  void _poly(List<Offset> pts, Color col) => c.drawPath(Path()..addPolygon(pts, true), fill(tone(col)));

  void _windows(Rect r, {double gapX = 9, double gapY = 12, double ww = 3.5, double wh = 6}) {
    final rnd = math.Random(r.left.toInt() * 7 + r.top.toInt());
    for (var y = r.top + 6; y < r.bottom - wh - 2; y += gapY) {
      for (var x = r.left + 4; x < r.right - ww - 2; x += gapX) {
        if (rnd.nextDouble() < (night ? 0.5 : 0.8)) {
          c.drawRect(Rect.fromLTWH(x, y, ww, wh), fill(window));
        }
      }
    }
  }

  // ------------------------------------------------------------- London

  void _london() {
    skyline(0.9, 0.55, seed: 3, base: const Color(0xFF8C8F9E));
    // The Shard far off.
    _poly([Offset(w * 0.78, horizon - 4), Offset(w * 0.81, horizon - 190), Offset(w * 0.84, horizon - 4)],
        haze(const Color(0xFF9DB0C4), 0.35));
    _londonEye(Offset(w * 0.9, horizon - 70), 68);
    _parliament(horizon + 2);
    water(const Color(0xFF557E95), top: 6);
    reflections([w * 0.2, w * 0.33, w * 0.5]);
    boat(Offset(mover(0.015, 0.4), horizon + 40), 0.8, 1);
    // A red double-decker crossing Westminster Bridge.
    c.drawRect(Rect.fromLTWH(0, horizon + 4, w, 5), fill(tone(const Color(0xFF6E6A5E))));
    final bx = mover(0.03, 0.2);
    final bus = Rect.fromLTWH(bx, horizon - 22, 40, 24);
    c.drawRRect(RRect.fromRectAndRadius(bus, const Radius.circular(4)), fill(tone(const Color(0xFFD8342C))));
    for (var i = 0; i < 4; i++) {
      for (final y in [bus.top + 4, bus.top + 14]) {
        c.drawRect(Rect.fromLTWH(bus.left + 4 + i * 9, y, 6, 5), fill(night ? window : const Color(0xFF2D3440)));
      }
    }
    birds(3, y0: 0.16);
  }

  void _parliament(double base) {
    const stone = Color(0xFFD8C08E);
    final hall = Rect.fromLTWH(w * 0.02, base - 62, w * 0.6, 62);
    _box(hall, stone);
    _windows(hall, gapX: 7, gapY: 14, ww: 2.5, wh: 8);
    for (var x = hall.left + 6; x < hall.right; x += 14) {
      _poly([Offset(x - 3, hall.top), Offset(x, hall.top - 14), Offset(x + 3, hall.top)], shade(stone, 0.15));
    }
    // Victoria Tower on the left, Big Ben on the right.
    final vt = Rect.fromLTWH(w * 0.05, base - 118, 34, 118);
    _box(vt, stone);
    _windows(vt, gapX: 10, gapY: 16, ww: 3, wh: 9);
    final bb = Rect.fromLTWH(w * 0.6, base - 190, 30, 190);
    _box(bb, stone);
    final face = Offset(bb.center.dx, bb.top + 26);
    c.drawCircle(face, 11, fill(tone(const Color(0xFFF4EEDC))));
    c.drawCircle(face, 11, stroke(tone(const Color(0xFF6B5A3A)), 1.5));
    final now = t * 0.05;
    c.drawLine(face, face + Offset(math.cos(now) * 7, math.sin(now) * 7), stroke(const Color(0xFF2D2A25), 1.5));
    c.drawLine(face, face + Offset(0, -9), stroke(const Color(0xFF2D2A25), 1.2));
    _box(Rect.fromLTWH(bb.left - 2, bb.top - 16, bb.width + 4, 16), shade(stone, 0.08));
    _poly([Offset(bb.left - 3, bb.top - 16), Offset(bb.center.dx, bb.top - 58), Offset(bb.right + 3, bb.top - 16)],
        const Color(0xFF5B6A73));
    if (night) c.drawCircle(face, 16, fill(const Color(0x33FFE6A8)));
  }

  void _londonEye(Offset o, double r) {
    final col = haze(const Color(0xFFE8ECF0), 0.25);
    c.drawCircle(o, r, stroke(col, 3));
    for (var i = 0; i < 16; i++) {
      final a = i * math.pi / 8 + t * 0.02;
      final p = o + Offset(math.cos(a), math.sin(a)) * r;
      c.drawLine(o, p, stroke(col.withValues(alpha: 0.5), 1));
      c.drawOval(Rect.fromCenter(center: p, width: 8, height: 5), fill(col));
    }
    c.drawLine(o, Offset(o.dx - r * 0.5, horizon), stroke(col, 3));
    c.drawLine(o, Offset(o.dx + r * 0.2, horizon), stroke(col, 3));
  }

  // ------------------------------------------------------------- Moscow

  void _moscow() {
    skyline(0.7, 0.6, seed: 5, base: const Color(0xFFA9A3A6));
    // The Kremlin wall with its swallowtail merlons and a tower.
    const brick = Color(0xFFB2453A);
    final wall = Rect.fromLTWH(0, horizon - 34, w, 34);
    _box(wall, brick, dark: 0.15);
    for (var x = 0.0; x < w; x += 12) {
      _poly([Offset(x, wall.top), Offset(x, wall.top - 8), Offset(x + 3, wall.top - 5), Offset(x + 6, wall.top - 8),
          Offset(x + 6, wall.top)], brick);
    }
    final spassky = Rect.fromLTWH(w * 0.82, horizon - 120, 28, 120);
    _box(spassky, brick);
    _poly([Offset(spassky.left, spassky.top), Offset(spassky.center.dx, spassky.top - 46), Offset(spassky.right, spassky.top)],
        const Color(0xFF2F6B4F));
    _poly([Offset(spassky.center.dx - 4, spassky.top - 46), Offset(spassky.center.dx, spassky.top - 56),
        Offset(spassky.center.dx + 4, spassky.top - 46)], const Color(0xFFD8342C));
    _stBasil(Offset(w * 0.38, horizon - 2), 1.0);
    _ground(const Color(0xFF9C6E5E), const Color(0xFF7E5446));
    for (var x = 0.0; x < w; x += 18) {
      c.drawLine(Offset(x, horizon + 2), Offset(x - 30, ground), stroke(Colors.black.withValues(alpha: 0.06), 1));
    }
    if (!night) _snow();
  }

  void _stBasil(Offset b, double k) {
    const red = Color(0xFFC9433A), cream = Color(0xFFF1E6D2);
    final domes = [const Color(0xFF2F8F5B), const Color(0xFFE0B040), const Color(0xFF3A6EA5), const Color(0xFFE0703D),
      const Color(0xFF9B4FB0)];
    final body = Rect.fromLTWH(b.dx - 90 * k, b.dy - 60 * k, 180 * k, 60 * k);
    _box(body, red);
    for (final (i, (dx, hgt, r)) in [(-70.0, 70.0, 16.0), (-36.0, 90.0, 18.0), (0.0, 140.0, 20.0), (36.0, 96.0, 18.0),
      (70.0, 74.0, 16.0)].indexed) {
      final tw = Rect.fromLTWH(b.dx + (dx - r * 0.7) * k, b.dy - hgt * k, r * 1.4 * k, hgt * k);
      _box(tw, i.isEven ? red : cream);
      final top = Offset(b.dx + dx * k, b.dy - hgt * k - r * 0.6 * k);
      final onion = Path()
        ..moveTo(top.dx - r * k, top.dy + r * 0.6 * k)
        ..cubicTo(top.dx - r * 1.3 * k, top.dy - r * 0.4 * k, top.dx - r * 0.2 * k, top.dy - r * 0.6 * k, top.dx,
            top.dy - r * 1.6 * k)
        ..cubicTo(top.dx + r * 0.2 * k, top.dy - r * 0.6 * k, top.dx + r * 1.3 * k, top.dy - r * 0.4 * k,
            top.dx + r * k, top.dy + r * 0.6 * k)
        ..close();
      c.drawPath(onion, side(onion.getBounds(), tone(domes[i]), dark: 0.35));
      for (var s = -0.6; s <= 0.6; s += 0.3) {
        c.drawLine(Offset(top.dx + s * r * k, top.dy + r * 0.5 * k), Offset(top.dx, top.dy - r * 1.5 * k),
            stroke(tone(tint(domes[i], 0.4)).withValues(alpha: 0.6), 1.4));
      }
    }
  }

  void _snow() {
    for (final (x, y, k) in Motion.scatter(77, 50)) {
      final yy = ((y + t * (0.03 + k * 0.03)) % 1.0) * ground;
      c.drawCircle(Offset(x * w + math.sin(t + k * 9) * 6, yy), 1.2 + k * 1.6,
          fill(Colors.white.withValues(alpha: 0.75)));
    }
  }

  // ------------------------------------------------------------- Dubai

  void _dubai() {
    ridge(horizon, 14, const Color(0xFFE6CB98), 0.5, seed: 3, freq: 0.4);
    skyline(1.5, 0.5, seed: 9, base: const Color(0xFF9DB6C8), minW: 18, maxW: 40);
    _burj(Offset(w * 0.5, horizon), 330);
    // Burj Al Arab sail on the right, over the water.
    final sail = Path()
      ..moveTo(w * 0.86, horizon)
      ..quadraticBezierTo(w * 0.78, horizon - 90, w * 0.85, horizon - 150)
      ..lineTo(w * 0.9, horizon)
      ..close();
    c.drawPath(sail, side(sail.getBounds(), tone(const Color(0xFFF1F3F5))));
    water(const Color(0xFF2F9CC0), top: 4);
    reflections([w * 0.5, w * 0.3, w * 0.7]);
    for (final x in [0.06, 0.18, 0.92]) {
      palm(Offset(w * x, horizon + 12), 0.8, lean: x > 0.5);
    }
    boat(Offset(mover(0.012, 0.6), horizon + 42), 0.9, 2);
  }

  void _burj(Offset b, double hgt) {
    const glass = Color(0xFFB9D2E2);
    var y = b.dy;
    var wdt = 44.0;
    for (var i = 0; i < 7; i++) {
      final seg = hgt * 0.12;
      final r = Rect.fromLTWH(b.dx - wdt / 2, y - seg, wdt, seg + 1);
      _box(r, glass, dark: 0.35);
      if (night) _windows(r, gapX: 5, gapY: 7, ww: 2, wh: 3);
      y -= seg;
      wdt *= 0.8;
    }
    _poly([Offset(b.dx - 3, y), Offset(b.dx, y - hgt * 0.18), Offset(b.dx + 3, y)], const Color(0xFFD3DCE3));
    if (night) c.drawCircle(Offset(b.dx, y - hgt * 0.18), 3 + math.sin(t * 4), fill(const Color(0xFFFF5A4A)));
  }

  // ------------------------------------------------------------- Mecca

  // Rocky hills and the clock tower far off, the white arcades and minarets
  // of the Grand Mosque, and the Kaaba on the marble court with pilgrims
  // circling it.
  void _mecca() {
    ridge(horizon - 30, 70, const Color(0xFF8A7A6A), 0.55, seed: 6, freq: 0.6);
    ridge(horizon - 16, 40, const Color(0xFFA08A72), 0.4, seed: 11, freq: 0.9);
    // The clock tower.
    const tower = Color(0xFFD9CFBE);
    final ct = Rect.fromLTWH(w * 0.8, horizon - 230, 40, 230);
    _box(ct, haze(tower, 0.3));
    final face = Offset(ct.center.dx, ct.top + 26);
    c.drawCircle(face, 14, fill(tone(night ? const Color(0xFFBFE7C2) : const Color(0xFFF4EEDC))));
    c.drawCircle(face, 14, stroke(tone(const Color(0xFF3F7A55)), 2));
    _poly([Offset(ct.left + 6, ct.top), Offset(ct.center.dx, ct.top - 70), Offset(ct.right - 6, ct.top)],
        haze(const Color(0xFFC9B27A), 0.3));
    c.drawLine(Offset(ct.center.dx, ct.top - 70), Offset(ct.center.dx, ct.top - 90),
        stroke(tone(const Color(0xFFE0B040)), 2.5));
    // The arcades: a long white band of arches.
    const marble = Color(0xFFF4F1EA);
    final arcade = Rect.fromLTWH(0, horizon - 54, w, 56);
    _box(arcade, marble, dark: 0.12);
    for (var x = 6.0; x < w; x += 18) {
      c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x, arcade.top + 18, 11, 30), const Radius.circular(5.5)),
          fill(tone(night ? const Color(0xFFFFE6A8) : const Color(0xFFCFC6B6))));
    }
    // Minarets with gold tips.
    for (final x in [0.08, 0.3, 0.7, 0.92]) {
      final m = Rect.fromLTWH(w * x - 6, horizon - 170, 12, 120);
      _box(m, marble, dark: 0.18);
      for (final y in [m.top + 28, m.top + 70]) {
        c.drawRect(Rect.fromLTWH(m.left - 3, y, m.width + 6, 5), fill(tone(const Color(0xFFDDD5C6))));
      }
      _poly([Offset(m.left, m.top), Offset(m.center.dx, m.top - 26), Offset(m.right, m.top)], const Color(0xFFE0B040));
    }
    // The marble court.
    _ground(const Color(0xFFF7F4EE), const Color(0xFFE4DED2));
    final court = Offset(w * 0.5, horizon + (ground - horizon) * 0.42);
    final ring = Rect.fromCenter(center: court, width: w * 0.8, height: (ground - horizon) * 0.55);
    c.drawOval(ring, stroke(tone(const Color(0xFFDAD2C2)), 2));
    // The Kaaba: black kiswa, the gold band and the door.
    const k = 1.0;
    final front = Rect.fromLTWH(court.dx - 46 * k, court.dy - 84 * k, 64 * k, 84 * k);
    final sidePath = Path()
      ..addPolygon([front.topRight, front.topRight + Offset(30 * k, -14 * k), front.bottomRight + Offset(30 * k, -14 * k),
          front.bottomRight], true);
    final top = Path()
      ..addPolygon([front.topLeft, front.topLeft + Offset(30 * k, -14 * k), front.topRight + Offset(30 * k, -14 * k),
          front.topRight], true);
    c.drawRect(front, fill(const Color(0xFF1C1C20)));
    c.drawPath(sidePath, fill(const Color(0xFF0F0F12)));
    c.drawPath(top, fill(const Color(0xFF2A2A30)));
    const gold = Color(0xFFD6A73A);
    final band = front.top + 20 * k;
    c.drawRect(Rect.fromLTWH(front.left, band, front.width, 8 * k), fill(gold));
    c.drawPath(
        Path()
          ..addPolygon([Offset(front.right, band), Offset(front.right + 30 * k, band - 14 * k),
              Offset(front.right + 30 * k, band - 6 * k), Offset(front.right, band + 8 * k)], true),
        fill(shade(gold, 0.25)));
    c.drawRect(Rect.fromLTWH(front.right - 22 * k, front.bottom - 46 * k, 13 * k, 30 * k), fill(gold));
    // Pilgrims in white, slowly circling (counter-clockwise), the near ones
    // drawn in front of the Kaaba.
    for (var i = 0; i < 46; i++) {
      final a = -t * 0.05 + i * math.pi * 2 / 46 + (i % 3) * 0.04;
      final r = 0.32 + (i % 4) * 0.035;
      final p = court + Offset(math.cos(a) * w * r, math.sin(a) * (ground - horizon) * r * 0.62 - 6);
      c.drawCircle(p, 2.6, fill(Colors.white));
      c.drawCircle(p - const Offset(0, 4), 1.8, fill(tone(const Color(0xFF8A6A50))));
    }
    birds(4, y0: 0.16);
  }

  // ------------------------------------------------------------- Agra

  void _agra() {
    ridge(horizon - 4, 20, const Color(0xFF9BB08A), 0.55, seed: 2);
    _ground(const Color(0xFF7FA65A), const Color(0xFF5F8C45));
    _taj(Offset(w * 0.5, horizon - 6), 1.0);
    // Red sandstone gates either side.
    for (final x in [0.06, 0.94]) {
      final g = Rect.fromLTWH(w * x - 26, horizon - 70, 52, 70);
      _box(g, const Color(0xFFB65A3C));
      c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(g.center.dx - 9, g.bottom - 34, 18, 34), const Radius.circular(9)),
          fill(tone(const Color(0xFF5E2E1F))));
    }
    // The long reflecting pool, lined with cypresses.
    final pool = Path()
      ..moveTo(w * 0.47, horizon + 2)
      ..lineTo(w * 0.53, horizon + 2)
      ..lineTo(w * 0.62, ground)
      ..lineTo(w * 0.38, ground)
      ..close();
    c.drawPath(pool, grad(pool.getBounds(), tone(const Color(0xFF8FC6DE)), tone(const Color(0xFF4F95B8))));
    for (var i = 0; i < 6; i++) {
      final k = i / 5;
      final y = horizon + 8 + k * (ground - horizon - 12);
      final dx = 0.05 + 0.13 * k;
      cypress(Offset(w * (0.47 - dx), y), 0.4 + k * 0.5);
      cypress(Offset(w * (0.53 + dx), y), 0.4 + k * 0.5);
    }
    birds(5, y0: 0.18);
  }

  void _taj(Offset b, double k) {
    const marble = Color(0xFFF7F3EC);
    final plinth = Rect.fromLTWH(b.dx - 120 * k, b.dy - 10 * k, 240 * k, 10 * k);
    _box(plinth, const Color(0xFFE6DDCF));
    final hall = Rect.fromLTWH(b.dx - 60 * k, b.dy - 72 * k, 120 * k, 62 * k);
    _box(hall, marble, dark: 0.15);
    c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(b.dx - 14 * k, b.dy - 58 * k, 28 * k, 46 * k), Radius.circular(14 * k)),
        fill(tone(const Color(0xFFD6CCBD))));
    for (final s in [-1, 1]) {
      c.drawRRect(
          RRect.fromRectAndRadius(Rect.fromLTWH(b.dx + s * 38 * k - 7 * k, b.dy - 50 * k, 14 * k, 26 * k), Radius.circular(7 * k)),
          fill(tone(const Color(0xFFD6CCBD))));
      // Minarets.
      final m = Rect.fromLTWH(b.dx + s * 108 * k - 4 * k, b.dy - 100 * k, 8 * k, 90 * k);
      _box(m, marble, dark: 0.18);
      c.drawCircle(Offset(m.center.dx, m.top - 3 * k), 6 * k, fill(tone(marble)));
      // Small chhatris.
      c.drawCircle(Offset(b.dx + s * 48 * k, b.dy - 78 * k), 9 * k, fill(tone(marble)));
    }
    final drum = Rect.fromLTWH(b.dx - 30 * k, b.dy - 88 * k, 60 * k, 16 * k);
    _box(drum, marble, dark: 0.15);
    final dome = Path()
      ..moveTo(b.dx - 38 * k, b.dy - 88 * k)
      ..cubicTo(b.dx - 52 * k, b.dy - 140 * k, b.dx - 10 * k, b.dy - 150 * k, b.dx, b.dy - 168 * k)
      ..cubicTo(b.dx + 10 * k, b.dy - 150 * k, b.dx + 52 * k, b.dy - 140 * k, b.dx + 38 * k, b.dy - 88 * k)
      ..close();
    c.drawPath(dome, side(dome.getBounds(), tone(marble), dark: 0.2));
    c.drawLine(Offset(b.dx, b.dy - 168 * k), Offset(b.dx, b.dy - 182 * k), stroke(tone(const Color(0xFFE0B040)), 2));
  }

  // ------------------------------------------------------------- Beijing

  void _beijing() {
    ridge(horizon - 30, 60, const Color(0xFF7E9A7E), 0.5, seed: 8);
    // The Great Wall snaking along the far ridge.
    final wall = Path();
    for (var x = 0.0; x <= w; x += 6) {
      final y = horizon - 62 + 18 * math.sin(x / 50) + 8 * math.sin(x / 17);
      x == 0 ? wall.moveTo(x, y) : wall.lineTo(x, y);
      if (x % 60 < 6) {
        c.drawRect(Rect.fromLTWH(x - 5, y - 12, 10, 12), fill(haze(const Color(0xFFB8A88A), 0.45)));
      }
    }
    c.drawPath(wall, stroke(haze(const Color(0xFFC2B394), 0.45), 4));
    ridge(horizon - 2, 26, const Color(0xFF6F8F6A), 0.3, seed: 2);
    _ground(const Color(0xFFDCD4C4), const Color(0xFFC6BBA6));
    _templeOfHeaven(Offset(w * 0.5, horizon + 10), 1.0);
    for (final x in [0.12, 0.3, 0.7, 0.88]) {
      final o = Offset(w * x, horizon - 14 + math.sin(t * 1.5 + x * 9) * 2);
      c.drawLine(Offset(o.dx, horizon - 40), o, stroke(tone(const Color(0xFF4A3A2A)), 1));
      c.drawOval(Rect.fromCenter(center: o + const Offset(0, 9), width: 16, height: 20),
          fill(night ? const Color(0xFFFF6A4A) : tone(const Color(0xFFD8342C))));
      if (night) c.drawCircle(o + const Offset(0, 9), 18, fill(const Color(0x33FF6A4A)));
    }
  }

  void _templeOfHeaven(Offset b, double k) {
    const white = Color(0xFFEEE8DC), red = Color(0xFFB8372E), blue = Color(0xFF2E5C9E);
    for (var i = 0; i < 3; i++) {
      final r = Rect.fromLTWH(b.dx - (130 - i * 20) * k, b.dy - (i + 1) * 9 * k, (260 - i * 40) * k, 9 * k);
      _box(r, white, dark: 0.12);
    }
    var y = b.dy - 27 * k;
    for (final (rw, hh) in [(70.0, 34.0), (54.0, 26.0), (38.0, 22.0)]) {
      final hall = Rect.fromLTWH(b.dx - rw * 0.7 * k, y - hh * k, rw * 1.4 * k, hh * k);
      _box(hall, red);
      for (var x = hall.left + 5 * k; x < hall.right - 3; x += 8 * k) {
        c.drawLine(Offset(x, hall.top + 3), Offset(x, hall.bottom - 2), stroke(tone(const Color(0xFFE0B040)), 1));
      }
      y -= hh * k;
      final roof = Path()
        ..moveTo(b.dx - rw * 1.05 * k, y + 4 * k)
        ..quadraticBezierTo(b.dx - rw * 0.6 * k, y - 4 * k, b.dx - rw * 0.4 * k, y - 16 * k)
        ..lineTo(b.dx + rw * 0.4 * k, y - 16 * k)
        ..quadraticBezierTo(b.dx + rw * 0.6 * k, y - 4 * k, b.dx + rw * 1.05 * k, y + 4 * k)
        ..close();
      c.drawPath(roof, side(roof.getBounds(), tone(blue), dark: 0.35));
      y -= 16 * k;
    }
    c.drawCircle(Offset(b.dx, y - 5 * k), 6 * k, fill(tone(const Color(0xFFE0B040))));
  }

  // ------------------------------------------------------------- Cape Town

  void _capeTown() {
    // Table Mountain, flat-topped, with its tablecloth of cloud.
    final m = Path()
      ..moveTo(-10, horizon)
      ..lineTo(w * 0.08, horizon - 120)
      ..lineTo(w * 0.15, horizon - 168)
      ..lineTo(w * 0.72, horizon - 172)
      ..lineTo(w * 0.8, horizon - 130)
      ..lineTo(w * 0.9, horizon - 150)
      ..lineTo(w * 0.97, horizon - 100)
      ..lineTo(w + 10, horizon - 60)
      ..lineTo(w + 10, horizon)
      ..close();
    c.drawPath(m, grad(m.getBounds(), haze(const Color(0xFF8C7D6A), 0.25), haze(const Color(0xFF5F7A52), 0.2)));
    for (var x = w * 0.18; x < w * 0.7; x += 16) {
      c.drawLine(Offset(x, horizon - 168), Offset(x - 6, horizon - 90), stroke(Colors.black.withValues(alpha: 0.08), 3));
    }
    if (!night) {
      final drift = math.sin(t * 0.3) * 10;
      for (var i = 0; i < 9; i++) {
        c.drawOval(Rect.fromCenter(center: Offset(w * (0.18 + i * 0.065) + drift, horizon - 172), width: 70, height: 22),
            fill(Colors.white.withValues(alpha: 0.85)));
      }
    }
    // Bo-Kaap's painted houses along the shore.
    final cols = [const Color(0xFFE0533D), const Color(0xFFF2C23D), const Color(0xFF3A6EA5), const Color(0xFF6CBF62),
      const Color(0xFFE88FB4), const Color(0xFF8E6CC8)];
    var x = 0.0;
    var i = 0;
    while (x < w * 0.78) {
      final hh = 26.0 + (i * 7 % 13);
      final r = Rect.fromLTWH(x, horizon - hh, 26, hh);
      _box(r, cols[i % cols.length], dark: 0.15);
      _windows(r, gapX: 9, gapY: 10, ww: 4, wh: 5);
      x += 26;
      i++;
    }
    // Lighthouse on the point.
    final lh = Rect.fromLTWH(w * 0.88, horizon - 70, 14, 70);
    _box(lh, const Color(0xFFF2F0EA));
    for (var y = lh.top + 10; y < lh.bottom; y += 20) {
      c.drawRect(Rect.fromLTWH(lh.left, y, lh.width, 8), fill(tone(const Color(0xFFD8342C))));
    }
    if (night) {
      final a = t * 1.2;
      c.drawPath(
          Path()
            ..moveTo(lh.center.dx, lh.top)
            ..lineTo(lh.center.dx + math.cos(a) * 140, lh.top - 18)
            ..lineTo(lh.center.dx + math.cos(a) * 140, lh.top + 18)
            ..close(),
          fill(const Color(0x33FFF2B0)));
    }
    water(const Color(0xFF2F86A8), top: 4);
    boat(Offset(mover(0.014, 0.2), horizon + 34), 0.9, 0);
    boat(Offset(mover(0.01, 0.7), horizon + 58), 0.7, 3, flip: true);
  }

  // ------------------------------------------------------------- Antarctica

  void _antarctica() {
    if (night) _aurora();
    // Far ice shelf and peaks.
    ridge(horizon - 6, 60, const Color(0xFFCADDE8), 0.35, seed: 4, freq: 1.4);
    ridge(horizon, 22, const Color(0xFFE9F2F7), 0.15, seed: 7, freq: 0.6);
    water(const Color(0xFF2E6D96), top: 2);
    // Drifting icebergs.
    for (final (x, s) in [(0.15, 1.0), (0.55, 0.6), (0.85, 0.8)]) {
      final bx = (w * x + math.sin(t * 0.05 + x * 9) * 12);
      final y = horizon + 18 + s * 10;
      final berg = Path()
        ..moveTo(bx - 50 * s, y)
        ..lineTo(bx - 30 * s, y - 40 * s)
        ..lineTo(bx - 4 * s, y - 52 * s)
        ..lineTo(bx + 26 * s, y - 30 * s)
        ..lineTo(bx + 46 * s, y)
        ..close();
      c.drawPath(berg, side(berg.getBounds(), tone(const Color(0xFFEFF7FB)), dark: 0.22));
      c.drawPath(
          Path()
            ..moveTo(bx - 50 * s, y)
            ..lineTo(bx + 46 * s, y)
            ..lineTo(bx + 30 * s, y + 14 * s)
            ..lineTo(bx - 34 * s, y + 14 * s)
            ..close(),
          fill(tone(const Color(0xFF6FA8C8)).withValues(alpha: 0.5)));
    }
    // The snowfield in front, the research station and its penguins.
    final snow = Rect.fromLTWH(0, ground - 46, w, 46);
    c.drawRect(snow, grad(snow, tone(const Color(0xFFF6FAFC)), tone(const Color(0xFFD9E7EF))));
    final st = Rect.fromLTWH(w * 0.56, ground - 78, 110, 40);
    _box(st, const Color(0xFFE8743B), dark: 0.2);
    for (var i = 0; i < 5; i++) {
      c.drawRect(Rect.fromLTWH(st.left + 8 + i * 20, st.top + 10, 12, 9), fill(night ? window : tone(const Color(0xFF355A7A))));
    }
    for (final s in [st.left + 10, st.right - 14]) {
      c.drawRect(Rect.fromLTWH(s, st.bottom, 4, 10), fill(tone(const Color(0xFF8D99A3))));
    }
    c.drawLine(Offset(st.right + 20, ground - 40), Offset(st.right + 20, ground - 100), stroke(tone(const Color(0xFF8D99A3)), 2));
    final flap = math.sin(t * 4) * 3;
    _poly([Offset(st.right + 21, ground - 100), Offset(st.right + 48, ground - 94 + flap), Offset(st.right + 21, ground - 86)],
        const Color(0xFF3A6EA5));
    for (var i = 0; i < 5; i++) {
      final px = (mover(0.006, i * 0.12) * 0.6 + w * 0.05) % (w * 0.5);
      _penguin(Offset(px, ground - 12 - (i % 2) * 8), 0.8 + (i % 3) * 0.15, i);
    }
    _snow();
  }

  void _penguin(Offset o, double s, int i) {
    final waddle = math.sin(t * 6 + i) * 0.08;
    c.save();
    c.translate(o.dx, o.dy);
    c.rotate(waddle);
    c.scale(s);
    c.drawOval(Rect.fromCenter(center: const Offset(0, -14), width: 18, height: 28), fill(tone(const Color(0xFF22262C))));
    c.drawOval(Rect.fromCenter(center: const Offset(2, -12), width: 11, height: 21), fill(tone(const Color(0xFFF4F4F2))));
    c.drawCircle(const Offset(0, -30), 7, fill(tone(const Color(0xFF22262C))));
    c.drawCircle(const Offset(3, -31), 1.4, fill(Colors.white));
    _poly([const Offset(5, -30), const Offset(11, -28), const Offset(5, -27)], const Color(0xFFF2A03D));
    c.restore();
  }

  void _aurora() {
    for (var i = 0; i < 3; i++) {
      final p = Path()..moveTo(0, h * 0.2 + i * 18);
      for (var x = 0.0; x <= w; x += 12) {
        p.lineTo(x, h * (0.18 + i * 0.035) + math.sin(x / 60 + t * 0.6 + i) * 22);
      }
      c.drawPath(
          p,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 26 - i * 6
            ..color = [const Color(0xFF4CE0A0), const Color(0xFF59C8E8), const Color(0xFFB57BE8)][i].withValues(alpha: 0.28)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12));
    }
  }

  // ------------------------------------------------------------- Machu Picchu

  void _machuPicchu() {
    ridge(horizon - 40, 90, const Color(0xFF6E8A78), 0.55, seed: 6, freq: 1.6);
    // Huayna Picchu, the steep green peak behind the ruins.
    final peak = Path()
      ..moveTo(w * 0.45, horizon)
      ..quadraticBezierTo(w * 0.6, horizon - 120, w * 0.68, horizon - 230)
      ..quadraticBezierTo(w * 0.74, horizon - 210, w * 0.8, horizon - 120)
      ..quadraticBezierTo(w * 0.9, horizon - 40, w + 10, horizon)
      ..close();
    c.drawPath(peak, side(peak.getBounds(), tone(const Color(0xFF4E7F45)), dark: 0.35));
    // Terraces stepping down.
    for (var i = 0; i < 7; i++) {
      final y = horizon - 70 + i * 14.0;
      final r = Rect.fromLTWH(w * (0.02 + i * 0.03), y, w * (0.55 - i * 0.02), 14);
      c.drawRect(r, fill(tone(i.isEven ? const Color(0xFF86B05C) : const Color(0xFF79A352))));
      c.drawRect(Rect.fromLTWH(r.left, r.bottom - 3, r.width, 3), fill(tone(const Color(0xFF9C927E))));
    }
    // Stone houses without roofs.
    for (final (x, y) in [(0.1, -84.0), (0.2, -90.0), (0.3, -84.0), (0.4, -78.0), (0.16, -62.0), (0.34, -60.0)]) {
      final r = Rect.fromLTWH(w * x, horizon + y, 30, 16);
      _box(r, const Color(0xFFB0A792));
      c.drawRect(Rect.fromLTWH(r.left + 10, r.top + 5, 6, 8), fill(tone(const Color(0xFF5A5246))));
    }
    _ground(const Color(0xFF7DAA56), const Color(0xFF5F8C45));
    // Low clouds drifting through the valley.
    for (var i = 0; i < 4; i++) {
      final cx = mover(0.006, i * 0.3);
      c.drawOval(Rect.fromCenter(center: Offset(cx, horizon - 20 - i * 30), width: 120, height: 26),
          fill(Colors.white.withValues(alpha: night ? 0.12 : 0.5)));
    }
    _llama(Offset(mover(0.01, 0.4), ground - 10), 1.0);
  }

  void _llama(Offset o, double s) {
    final bob = math.sin(t * 5) * 1.5;
    c.save();
    c.translate(o.dx, o.dy);
    c.scale(s);
    final wool = tone(const Color(0xFFF2EDE4));
    c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(-16, -30, 32, 16), const Radius.circular(8)), fill(wool));
    c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(10, -52 + bob, 8, 26), const Radius.circular(4)), fill(wool));
    c.drawOval(Rect.fromLTWH(10, -58 + bob, 14, 9), fill(wool));
    for (final x in [-12.0, -4.0, 6.0, 12.0]) {
      c.drawRect(Rect.fromLTWH(x, -16, 3, 16), fill(tone(const Color(0xFFD8CFC0))));
    }
    c.drawCircle(Offset(19, -55 + bob), 1.3, fill(const Color(0xFF2D2A25)));
    c.restore();
  }

  // ------------------------------------------------------------- Chichén Itzá

  void _mexico() {
    ridge(horizon - 4, 26, const Color(0xFF4F8F4A), 0.45, seed: 3);
    for (var i = 0; i < 14; i++) {
      tree(Offset(w * (i / 13), horizon + 2), 0.6 + (i % 3) * 0.15, leaf: const Color(0xFF3F7F3A));
    }
    _elCastillo(Offset(w * 0.5, horizon + 8), 1.0);
    _ground(const Color(0xFF9CC27A), const Color(0xFF7EA85E), from: 8);
    for (final x in [0.08, 0.9]) {
      palm(Offset(w * x, ground - 6), 0.9, lean: x > 0.5);
    }
    birds(3, y0: 0.2);
  }

  void _elCastillo(Offset b, double k) {
    const stone = Color(0xFFC8B48A);
    for (var i = 0; i < 9; i++) {
      final wdt = (240 - i * 20) * k;
      final r = Rect.fromLTWH(b.dx - wdt / 2, b.dy - (i + 1) * 17 * k, wdt, 17 * k);
      _box(r, i.isEven ? stone : shade(stone, 0.06), dark: 0.3);
      c.drawRect(Rect.fromLTWH(r.left, r.bottom - 2, r.width, 2), fill(tone(shade(stone, 0.25))));
    }
    // The staircase up the middle, with the serpent heads at its foot.
    final top = b.dy - 9 * 17 * k;
    _poly([Offset(b.dx - 30 * k, b.dy), Offset(b.dx - 14 * k, top), Offset(b.dx + 14 * k, top), Offset(b.dx + 30 * k, b.dy)],
        shade(stone, 0.12));
    for (var y = b.dy - 6 * k; y > top; y -= 6 * k) {
      final f = (b.dy - y) / (b.dy - top);
      final hw = (30 - 16 * f) * k;
      c.drawLine(Offset(b.dx - hw, y), Offset(b.dx + hw, y), stroke(tone(shade(stone, 0.3)), 1));
    }
    final temple = Rect.fromLTWH(b.dx - 34 * k, top - 34 * k, 68 * k, 34 * k);
    _box(temple, const Color(0xFFB6A27A));
    c.drawRect(Rect.fromLTWH(b.dx - 9 * k, temple.top + 12 * k, 18 * k, 22 * k), fill(tone(const Color(0xFF3D3226))));
    // At sunset the shadow serpent appears on the stair's edge.
    if (sunset) {
      for (var i = 0; i < 7; i++) {
        final y = b.dy - (i * 2 + 1) * 17 * k * 0.55;
        _poly([Offset(b.dx - 32 * k + i * 2.3 * k, y), Offset(b.dx - 26 * k + i * 2.3 * k, y - 8 * k),
            Offset(b.dx - 20 * k + i * 2.3 * k, y)], const Color(0x88000000));
      }
    }
  }

  // ------------------------------------------------------------- San Francisco

  void _sanFrancisco() {
    ridge(horizon - 10, 50, const Color(0xFF8FA88A), 0.45, seed: 9, freq: 0.7);
    // Painted Ladies on the hill to the right.
    final cols = [const Color(0xFFE8B4C8), const Color(0xFF9CC9E0), const Color(0xFFF2D58A), const Color(0xFFB9E0A8)];
    for (var i = 0; i < 6; i++) {
      final x = w * 0.66 + i * 26.0;
      final y = horizon - 30 - i * 6.0;
      final r = Rect.fromLTWH(x, y, 24, 34 + i * 6.0);
      _box(r, cols[i % cols.length], dark: 0.15);
      _poly([Offset(x - 1, y), Offset(x + 12, y - 12), Offset(x + 25, y)], const Color(0xFF6E5A6A));
      _windows(r, gapX: 9, gapY: 11, ww: 4, wh: 6);
    }
    _goldenGate(w * -0.05, w * 0.78, horizon - 8);
    water(const Color(0xFF3F7FA8), top: 2);
    reflections([w * 0.12, w * 0.55]);
    // Fog rolling in under the bridge.
    for (var i = 0; i < 5; i++) {
      c.drawOval(Rect.fromCenter(center: Offset(mover(0.004, i * 0.25), horizon - 4), width: 160, height: 30),
          fill(Colors.white.withValues(alpha: night ? 0.1 : 0.45)));
    }
    boat(Offset(mover(0.016, 0.3), horizon + 36), 0.8, 0);
    boat(Offset(mover(0.011, 0.8), horizon + 58), 0.7, 3, flip: true);
    // A cable car climbing at the right edge.
    final cx = w * 0.88, cy = ground - 18;
    c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(cx - 22, cy - 22, 44, 22), const Radius.circular(4)),
        fill(tone(const Color(0xFFC2482E))));
    for (var i = 0; i < 4; i++) {
      c.drawRect(Rect.fromLTWH(cx - 18 + i * 10, cy - 18, 7, 8), fill(night ? window : tone(const Color(0xFFF2E6C8))));
    }
  }

  void _goldenGate(double x0, double x1, double deck) {
    const red = Color(0xFFD2553A);
    final t1 = x0 + (x1 - x0) * 0.25, t2 = x0 + (x1 - x0) * 0.75;
    const tower = 150.0;
    c.drawRect(Rect.fromLTWH(x0, deck - 4, x1 - x0, 8), fill(tone(shade(red, 0.1))));
    for (final tx in [t1, t2]) {
      for (final s in [-7.0, 7.0]) {
        _box(Rect.fromLTWH(tx + s - 3, deck - tower, 6, tower + 16), red, dark: 0.3);
      }
      for (final y in [deck - tower + 10, deck - tower * 0.7, deck - tower * 0.4]) {
        c.drawRect(Rect.fromLTWH(tx - 10, y, 20, 5), fill(tone(red)));
      }
    }
    final cable = Path()..moveTo(x0, deck - 30);
    cable.quadraticBezierTo((x0 + t1) / 2, deck - tower * 0.55, t1, deck - tower + 6);
    cable.quadraticBezierTo((t1 + t2) / 2, deck + 6, t2, deck - tower + 6);
    cable.quadraticBezierTo((t2 + x1) / 2, deck - tower * 0.55, x1, deck - 30);
    c.drawPath(cable, stroke(tone(red), 2.4));
    for (var x = t1 + 10; x < t2; x += 12) {
      final f = (x - (t1 + t2) / 2) / ((t2 - t1) / 2);
      final cyy = deck + 6 - (tower - 6 + 6) * f * f * 0.98;
      c.drawLine(Offset(x, cyy.clamp(deck - tower, deck)), Offset(x, deck - 4), stroke(tone(red).withValues(alpha: 0.6), 0.8));
    }
    if (night) {
      for (var x = x0; x < x1; x += 22) {
        c.drawCircle(Offset(x, deck - 6), 2, fill(const Color(0xFFFFD27A)));
      }
    }
  }
}
