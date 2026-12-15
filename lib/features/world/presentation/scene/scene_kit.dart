import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:material_ui/material_ui.dart';

import '../../domain/ambient.dart';

/// A just-finished session: the built level pops in with coins and confetti.
class SceneCelebration {
  SceneCelebration({required this.levelId, required this.coins});
  final String levelId;
  final int coins;
}

/// A tap on an item (the puffer fish inflates, a tree shakes): which level,
/// when (scene clock) and where (scene units).
typedef SceneTap = ({String levelId, double at, Offset? pos});

/// Everything that changes between frames, shared by all renderers.
class SceneFrame {
  SceneFrame({
    required this.clock,
    required this.celebrate,
    required this.evening,
    required this.lastTap,
    required this.animate,
    this.celebration,
    DateTime? now,
    this.realSeasons = true,
    this.southern = false,
    this.revealing = const {},
    Animation<double>? reveal,
    this.view,
    this.ambientTaps = const {},
  })  : now = now ?? DateTime.now(),
        reveal = reveal ?? const AlwaysStoppedAnimation(1);

  /// Seconds since the scene started moving.
  final ValueListenable<double> clock;

  /// 0→1 while the end-of-session celebration plays.
  final Animation<double> celebrate;

  /// 0 = focus light, 1 = break light.
  final Animation<double> evening;
  final ValueListenable<SceneTap?> lastTap;

  /// False with reduced motion or in still previews: everything at home.
  final bool animate;
  final SceneCelebration? celebration;

  /// Wall-clock time (time of day, tree ages, real season).
  final DateTime now;
  final bool realSeasons;

  /// Device region is south of the equator (seasons flip).
  final bool southern;

  /// Orchard zones whose fog is lifting right now, and how far (0→1).
  final Set<String> revealing;
  final Animation<double> reveal;

  /// The part of the scene on screen right now (scene units); null when
  /// everything is visible (previews). Off-screen life is not drawn.
  final Rect? Function()? view;

  /// When each ambient creature was last tapped (scene clock), by pose id
  /// and by spec id (a whole school scatters).
  final Map<String, double> ambientTaps;

  /// Night or break: ambient life sleeps or goes home.
  bool get night => AmbientRules.isNight(evening: evening.value, now: now);

  /// Is [p] (with [margin] around it) on screen?
  bool onScreen(Offset p, [double margin = 80]) {
    final v = view?.call();
    return v == null || v.inflate(margin).contains(p);
  }

  Listenable get repaint => Listenable.merge([clock, celebrate, evening, lastTap, reveal]);

  double get t => clock.value;

  bool isCelebrating(String levelId) =>
      celebration?.levelId == levelId && celebrate.value > 0 && celebrate.value < 1;

  /// Pop-in scale for the level being celebrated (1 otherwise).
  double popScale(String levelId) {
    if (!isCelebrating(levelId)) return 1;
    final k = Curves.elasticOut.transform((celebrate.value / 0.55).clamp(0, 1));
    return 0.3 + 0.7 * k;
  }
}

/// Caches laid-out emoji and labels: building text layouts every frame
/// would be the most expensive part of painting.
class EmojiCache {
  final _cache = <String, TextPainter>{};

  TextPainter get(String text, double size, {Color? color, FontWeight? weight}) {
    final key = '$text|$size|$color|$weight';
    return _cache[key] ??= TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(fontSize: size, height: 1, color: color, fontWeight: weight),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
  }

  /// Draws [text] centred on (cx, cy).
  void paintCentered(Canvas canvas, String text, double cx, double cy, double size) {
    final tp = get(text, size);
    tp.paint(canvas, Offset(cx - tp.width / 2, cy - tp.height / 2));
  }

  void dispose() {
    for (final t in _cache.values) {
      t.dispose();
    }
    _cache.clear();
  }
}

/// Evenly spaced stops; gradients with more than two colours need them.
List<double>? evenStops(int n) => n <= 2 ? null : [for (var i = 0; i < n; i++) i / (n - 1)];

Color hexColor(String? hex, Color fallback) {
  if (hex == null || hex.length != 7) return fallback;
  final v = int.tryParse(hex.substring(1), radix: 16);
  return v == null ? fallback : Color(0xFF000000 | v);
}

const grayscale = ColorFilter.matrix([
  0.2126, 0.7152, 0.0722, 0, 0, //
  0.2126, 0.7152, 0.0722, 0, 0,
  0.2126, 0.7152, 0.0722, 0, 0,
  0, 0, 0, 1, 0,
]);

/// Rotates hues by [turns] (0–1) — the octopus changing colour.
ColorFilter hueRotate(double turns) {
  final a = turns * 2 * math.pi;
  final c = math.cos(a), s = math.sin(a);
  return ColorFilter.matrix([
    0.213 + c * 0.787 - s * 0.213, 0.715 - c * 0.715 - s * 0.715, 0.072 - c * 0.072 + s * 0.928, 0, 0, //
    0.213 - c * 0.213 + s * 0.143, 0.715 + c * 0.285 + s * 0.140, 0.072 - c * 0.072 - s * 0.283, 0, 0,
    0.213 - c * 0.213 - s * 0.787, 0.715 - c * 0.715 + s * 0.715, 0.072 + c * 0.928 + s * 0.072, 0, 0,
    0, 0, 0, 1, 0,
  ]);
}

/// Small rounded label (locked requirements, star counts).
void drawPill(Canvas canvas, EmojiCache emoji, String text, double cx, double cy,
    {double fontSize = 15, Color background = const Color(0xE6FFFFFF), Color color = const Color(0xFF3B3326)}) {
  final tp = emoji.get(text, fontSize, color: color, weight: FontWeight.w700);
  final r = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(cx, cy), width: tp.width + 14, height: tp.height + 8),
      const Radius.circular(10));
  canvas.drawRRect(r, Paint()..color = background);
  tp.paint(canvas, Offset(cx - tp.width / 2, cy - tp.height / 2));
}

/// The mark over a locked item: just a small gold padlock, so a world full
/// of things still to earn stays calm. What it costs shows on tap.
/// [label] ("time|price") is kept for callers but not drawn.
void drawLockTag(Canvas canvas, EmojiCache emoji, String label, double cx, double cy,
    {double fontSize = 16, Map<String, Rect>? hits, String? id}) {
  final badge = fontSize * 1.7;
  final bc = Offset(cx, cy);
  if (hits != null && id != null) {
    // A finger-sized target around the padlock and its video mark.
    hits[id] = Rect.fromCenter(
        center: bc + Offset(badge * 0.2, 0),
        width: math.max(badge * 2.2, 30),
        height: math.max(badge * 1.8, 30));
  }
  canvas.drawCircle(bc + Offset(0, badge * 0.08), badge / 2,
      Paint()
        ..color = Colors.black.withValues(alpha: 0.25)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, badge * 0.12));
  canvas.drawCircle(
      bc,
      badge / 2,
      Paint()
        ..shader = ui.Gradient.linear(bc - Offset(0, badge / 2), bc + Offset(0, badge / 2),
            [const Color(0xFFFFD978), const Color(0xFFE09B2D)]));
  canvas.drawCircle(bc, badge / 2 - 0.75,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = Colors.white.withValues(alpha: 0.5));
  final lw = badge * 0.38, lh = badge * 0.3;
  final body = RRect.fromRectAndRadius(
      Rect.fromCenter(center: bc + Offset(0, badge * 0.09), width: lw, height: lh), Radius.circular(lw * 0.18));
  canvas.drawArc(Rect.fromCenter(center: bc + Offset(0, -badge * 0.06), width: lw * 0.66, height: lw * 0.8), math.pi,
      math.pi, false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = badge * 0.08
        ..color = const Color(0xFF5A3A0E));
  canvas.drawRRect(body, Paint()..color = const Color(0xFF5A3A0E));
  canvas.drawCircle(body.center, badge * 0.035, Paint()..color = const Color(0xFFFFD978));
  // "...|ad": a video can open it, shown by a small red play mark.
  if (label.endsWith('|ad')) drawVideoMark(canvas, bc + Offset(badge * 0.5, badge * 0.32), badge * 0.36);
}

/// A red "play" disc: this item can be opened by watching a video.
void drawVideoMark(Canvas canvas, Offset c, double r) {
  canvas.drawCircle(c, r + 1.2, Paint()..color = Colors.white);
  canvas.drawCircle(
      c,
      r,
      Paint()
        ..shader = ui.Gradient.linear(c - Offset(0, r), c + Offset(0, r),
            [const Color(0xFFFF5A52), const Color(0xFFD9262B)]));
  final t = Path()
    ..moveTo(c.dx - r * 0.32, c.dy - r * 0.45)
    ..lineTo(c.dx + r * 0.5, c.dy)
    ..lineTo(c.dx - r * 0.32, c.dy + r * 0.45)
    ..close();
  canvas.drawPath(t, Paint()..color = Colors.white);
}

/// The full tag: a dark glass capsule with a gold padlock badge, the focus
/// time and a coin with the price. [label] is "time|price".
void drawLockTagDetailed(Canvas canvas, EmojiCache emoji, String label, double cx, double cy, {double fontSize = 16}) {
  final parts = label.split('|');
  final time = parts.first;
  final price = parts.length > 1 ? parts[1] : null;
  final s = fontSize;
  final tTime = emoji.get(time, s, color: Colors.white, weight: FontWeight.w700);
  final tPrice = price == null ? null : emoji.get(price, s, color: const Color(0xFFFFE6A3), weight: FontWeight.w800);
  final badge = s * 1.5, coin = s * 1.05, gap = s * 0.45;
  final width = s * 0.35 + badge + gap + tTime.width +
      (tPrice == null ? s * 0.7 : gap * 2 + 1 + coin + s * 0.3 + tPrice.width + s * 0.7);
  final height = badge + s * 0.4;
  final rect = Rect.fromCenter(center: Offset(cx, cy), width: width, height: height);
  final rr = RRect.fromRectAndRadius(rect, Radius.circular(height / 2));

  canvas.drawRRect(rr.shift(Offset(0, s * 0.18)),
      Paint()
        ..color = Colors.black.withValues(alpha: 0.28)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, s * 0.35));
  canvas.drawRRect(
      rr,
      Paint()
        ..shader = ui.Gradient.linear(rect.topCenter, rect.bottomCenter,
            [const Color(0xF2333B4F), const Color(0xF2191E2B)]));
  canvas.drawRRect(
      rr.deflate(0.75),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = Colors.white.withValues(alpha: 0.16));

  // gold padlock badge
  var x = rect.left + s * 0.2 + badge / 2;
  final cyB = rect.center.dy;
  final bc = Offset(x, cyB);
  canvas.drawCircle(
      bc,
      badge / 2,
      Paint()
        ..shader = ui.Gradient.linear(bc - Offset(0, badge / 2), bc + Offset(0, badge / 2),
            [const Color(0xFFFFD978), const Color(0xFFE09B2D)]));
  final lw = badge * 0.36, lh = badge * 0.28;
  final body = RRect.fromRectAndRadius(
      Rect.fromCenter(center: bc + Offset(0, badge * 0.09), width: lw, height: lh), Radius.circular(lw * 0.18));
  canvas.drawArc(Rect.fromCenter(center: bc + Offset(0, -badge * 0.06), width: lw * 0.66, height: lw * 0.8), math.pi,
      math.pi, false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = badge * 0.075
        ..color = const Color(0xFF5A3A0E));
  canvas.drawRRect(body, Paint()..color = const Color(0xFF5A3A0E));
  canvas.drawCircle(body.center, badge * 0.035, Paint()..color = const Color(0xFFFFD978));

  x += badge / 2 + gap;
  tTime.paint(canvas, Offset(x, cyB - tTime.height / 2));
  x += tTime.width;
  if (tPrice != null) {
    x += gap;
    canvas.drawLine(Offset(x, cyB - s * 0.5), Offset(x, cyB + s * 0.5),
        Paint()
          ..color = Colors.white.withValues(alpha: 0.22)
          ..strokeWidth = 1);
    x += 1 + gap + coin / 2;
    final cc = Offset(x, cyB);
    canvas.drawCircle(
        cc,
        coin / 2,
        Paint()
          ..shader = ui.Gradient.radial(cc - Offset(coin * 0.15, coin * 0.18), coin * 0.6,
              [const Color(0xFFFFF0B3), const Color(0xFFF2B33D), const Color(0xFFB9791C)], [0, 0.6, 1]));
    canvas.drawCircle(
        cc,
        coin * 0.33,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = coin * 0.07
          ..color = const Color(0xFF9A6115).withValues(alpha: 0.7));
    x += coin / 2 + s * 0.3;
    tPrice.paint(canvas, Offset(x, cyB - tPrice.height / 2));
  }
}

/// Draws a sprite fitted to [width], bottom-centred at (cx, bottom).
void drawSprite(Canvas canvas, ui.Image img, double cx, double bottom, double width,
    {Paint? paint}) {
  final h = width * img.height / img.width;
  canvas.drawImageRect(
      img,
      Rect.fromLTWH(0, 0, img.width.toDouble(), img.height.toDouble()),
      Rect.fromLTWH(cx - width / 2, bottom - h, width, h),
      paint ?? (Paint()..filterQuality = FilterQuality.medium));
}

/// Draws a sprite centred at (cx, cy) with [width].
void drawSpriteCentered(Canvas canvas, ui.Image img, double cx, double cy, double width,
    {Paint? paint}) {
  final h = width * img.height / img.width;
  drawSprite(canvas, img, cx, cy + h / 2, width, paint: paint);
}

const _confettiColors = [
  Color(0xFFFF6B6B),
  Color(0xFFFFC94D),
  Color(0xFF4ECDC4),
  Color(0xFF5B8DEF),
  Color(0xFFB07CF7),
  Color(0xFF7ED957),
];

/// Confetti and "+N 🪙" rising from (cx, top).
void paintCelebration(Canvas canvas, SceneFrame f, double cx, double top) {
  final c = f.celebration;
  final v = f.celebrate.value;
  if (c == null || v <= 0 || v >= 1) return;
  final rnd = math.Random(7);
  for (var i = 0; i < 28; i++) {
    final angle = math.pi * (0.15 + 0.7 * rnd.nextDouble());
    final speed = 0.6 + rnd.nextDouble() * 0.6;
    final x = cx + math.cos(angle) * speed * v * 120 * (i.isEven ? 1 : -1);
    final y = top - math.sin(angle) * speed * v * 150 + 220 * v * v;
    canvas.save();
    canvas.translate(x, y);
    canvas.rotate(v * 10 * speed + i);
    canvas.drawRect(
        const Rect.fromLTWH(-4, -2, 8, 4),
        Paint()..color = _confettiColors[i % _confettiColors.length].withValues(alpha: (1 - v).clamp(0, 1)));
    canvas.restore();
  }
  final a = (v < 0.15 ? v / 0.15 : (1 - v) / 0.85).clamp(0.0, 1.0);
  final tp = TextPainter(
    text: TextSpan(
      text: '+${c.coins} 🪙',
      style: TextStyle(
        fontSize: 26,
        fontWeight: FontWeight.w800,
        color: const Color(0xFFFFB300).withValues(alpha: a),
        shadows: [Shadow(color: Colors.black.withValues(alpha: 0.3 * a), blurRadius: 4)],
      ),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  tp.paint(canvas, Offset(cx - tp.width / 2, top - 30 - 50 * v));
  tp.dispose();
}

/// Grey, pale and half see-through: how a locked thing looks.
const _ghostFilter = ColorFilter.matrix([
  0.17, 0.57, 0.06, 0, 52, //
  0.17, 0.57, 0.06, 0, 52,
  0.17, 0.57, 0.06, 0, 52,
  0, 0, 0, 0.4, 0,
]);

/// Draws what [draw] paints as a locked preview: the real thing, faded,
/// grey and slightly blurred, so you can see what you are working towards.
void paintGhost(Canvas canvas, Rect? bounds, void Function() draw) {
  canvas.saveLayer(
    bounds,
    Paint()
      ..colorFilter = _ghostFilter
      ..imageFilter = ui.ImageFilter.blur(sigmaX: 1.6, sigmaY: 1.6),
  );
  draw();
  canvas.restore();
}
