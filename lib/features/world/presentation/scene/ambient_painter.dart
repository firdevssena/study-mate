import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../../domain/ambient.dart';
import 'scene_kit.dart';

/// Draws ambient creatures (ducks, birds, villagers, fish, astronauts…) for
/// any renderer: the renderer says where the feet are and how wide the body
/// is, this acts out the pose and a tap reaction. Art faces left; it is
/// mirrored when heading right (swimmers turn smoothly instead). A
/// `<sprite>_walk` / `_swim` / `_wave` strip of four frames is used for that
/// act when it exists. Creatures without an emoji (seahorse, ray, urchin,
/// asteroid) are drawn here until their art arrives.
class AmbientArtist {
  AmbientArtist({required this.sprites, required this.emoji});

  final Map<String, ui.Image> sprites;
  final EmojiCache emoji;

  /// How long a tap reaction lasts (seconds).
  static const reaction = 1.6;

  /// Reactions acted out by the motion itself (no hop).
  static const _moves = {'scatter', 'rise', 'hide', 'flee', 'nudge', 'none', 'flip', 'beep'};

  /// Sprite name of a member (inside `<assetDir>/ambient/`).
  static String? spriteName(AmbientPose a) =>
      a.spec.spriteOf(a.index) == null ? null : 'ambient/${a.spec.spriteOf(a.index)}';

  /// The visible body centre for hit testing (scene units).
  static Offset bodyCenter(Offset ground, double width, AmbientPose a) =>
      ground - Offset(0, a.lift + width * 0.45);

  void paint(
    Canvas canvas,
    AmbientPose a, {
    required Offset ground,
    required double width,
    required bool faceRight,
    String variant = '',
    required double t,
    double? tapAge,
    bool shadow = true,
    Offset? anchor,
  }) {
    if (!a.visible) return;
    final s = a.spec;
    final reacting = tapAge != null && tapAge >= 0 && tapAge <= reaction;
    final hop = reacting && tapAge < 0.6 && !_moves.contains(s.react)
        ? math.sin(math.pi * tapAge / 0.6) * width * 0.5
        : 0.0;

    // Shadow on the ground (fading as it rises).
    if (shadow && a.act != AmbientAct.fly && a.act != AmbientAct.swim) {
      final fade = (1 - a.lift / (width * 4 + 1)).clamp(0.3, 1.0);
      canvas.drawOval(
          Rect.fromCenter(center: ground + Offset(0, width * 0.02), width: width * 0.75, height: width * 0.2),
          Paint()..color = Colors.black.withValues(alpha: 0.16 * fade));
    }

    var lift = a.lift + hop;
    var sx = 1.0, sy = 1.0, tilt = 0.0, spin = a.spin;
    final floating = !shadow;
    switch (a.act) {
      case AmbientAct.walk:
        // A calm gait: the walk strip moves the legs; the body only rises a
        // touch with each step and leans gently from side to side.
        final hasStrip = spriteName(a) != null && sprites['${spriteName(a)}_walk'] != null;
        final step = t * 8 * math.pi / 2 + a.index * 1.3;
        lift += (math.sin(step)).abs() * width * (hasStrip ? 0.008 : 0.018);
        tilt += math.sin(step / 2) * (hasStrip ? 0.012 : 0.03);
      case AmbientAct.idle:
        sy = 1 + 0.025 * math.sin(t * 2 + a.index);
        if (floating) lift += math.sin(t * 1.3 + a.index) * width * 0.06;
      case AmbientAct.eat:
        tilt = -0.25;
      case AmbientAct.rest:
      case AmbientAct.sleep:
        sy = 0.78;
        sx = 1.06;
      case AmbientAct.swim:
        if (!floating) {
          lift -= width * 0.12;
          tilt = math.sin(t * 2.4 + a.index) * 0.05;
        }
      case AmbientAct.fly:
        if (!floating) sy = 1 - 0.28 * (math.sin(t * 16 + a.index * 2)).abs();
      case AmbientAct.perch:
        lift += a.k * 30 % 1 < 0.08 ? width * 0.08 : 0; // a little hop now and then
      case AmbientAct.special:
        switch (s.kind) {
          case 'squirrel':
            lift += math.sin(math.pi * a.k) * width * 3; // up the tree and down
          case 'cat':
            sx = 1 + 0.22 * math.sin(math.pi * a.k); // a long stretch
            sy = 1 - 0.14 * math.sin(math.pi * a.k);
          case 'dog':
            tilt = math.sin(t * 22) * 0.07; // wagging all over
          case 'turtle':
            sy = 0.7; // into the shell
          case 'hen':
            tilt = -0.3 * (math.sin(t * 9)).abs(); // pecking
          case 'astronaut':
            tilt = math.sin(t * 6) * 0.08; // busy with a panel
          case 'ufo':
            break;
          default:
            lift += math.sin(math.pi * a.k) * width * 0.15;
        }
      case AmbientAct.hidden:
        return;
    }

    // Jellyfish: squeeze while pulsing up.
    if (s.kind == 'jellyfish') {
      final c = a.k;
      final squeeze = c < 0.27 ? math.sin(math.pi * c / 0.27) : 0.0;
      sx *= 1 - 0.18 * squeeze;
      sy *= 1 + 0.12 * squeeze;
    }
    // Urchin bristles when tapped.
    if (reacting && s.react == 'bristle') {
      final b = 1 + 0.25 * math.sin(math.pi * (tapAge / reaction));
      sx *= b;
      sy *= b;
    }
    // Somersault (astronaut) or a quick beep spin (robot).
    if (reacting && (s.react == 'flip' || s.react == 'beep')) {
      final d = s.react == 'flip' ? 1.2 : 0.8;
      final q = (tapAge / d).clamp(0.0, 1.0);
      spin += 2 * math.pi * q * q * (3 - 2 * q);
    }

    // Peacock fans its tail when tapped (behind the body).
    if (reacting && s.react == 'fan') {
      _fan(canvas, ground - Offset(0, lift + width * 0.5), width, tapAge);
    }

    final o = ground - Offset(0, lift);
    final center = o - Offset(0, width * 0.45);

    if (anchor != null) _tether(canvas, anchor, center, width);
    if (a.glow) _glow(canvas, center, width, t, s.kind);

    // Swimmers turn smoothly and pitch with their course; others flip.
    var face = faceRight ? -1.0 : 1.0;
    if (a.turning) {
      final len = math.sqrt(a.dx * a.dx + a.dy * a.dy);
      if (len > 1e-9) {
        final c = (-a.dx / len * 3).clamp(-1.0, 1.0);
        face = c.abs() < 0.2 ? (c < 0 ? -0.2 : 0.2) : c;
        tilt += (math.atan2(a.dy, a.dx.abs()) * 0.45).clamp(-0.35, 0.35) * (face < 0 ? -1 : 1);
      }
    }

    canvas.save();
    if (spin != 0) {
      // Space: turn about the middle of the body.
      canvas.translate(center.dx, center.dy);
      canvas.rotate(spin);
      canvas.translate(0, width * 0.45);
    } else {
      canvas.translate(o.dx, o.dy);
    }
    if (tilt != 0) canvas.rotate(tilt * (face < 0 ? -1 : 1));
    canvas.scale(face * sx, sy);
    if (a.act == AmbientAct.swim && !floating) {
      // Lower body under water.
      canvas.clipRect(Rect.fromLTRB(-width, -width * 2, width, -width * 0.05));
    }
    _body(canvas, a, width, t, variant);
    canvas.restore();

    if (!floating && (a.act == AmbientAct.swim || (s.motion == 'line' && a.act == AmbientAct.idle))) {
      final r = 0.5 + 0.5 * math.sin(t * 3 + a.index);
      canvas.drawOval(
          Rect.fromCenter(center: ground - Offset(0, width * 0.1), width: width * (0.9 + 0.25 * r), height: width * 0.22),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5
            ..color = Colors.white.withValues(alpha: 0.55));
    }
    if (a.bubbles) _bubbles(canvas, center - Offset(0, width * 0.3), width, t, a.index);
    if (s.kind == 'drone') _droneLight(canvas, center - Offset(0, width * 0.45), width, t, sleeping: a.act == AmbientAct.sleep);
    if (s.kind == 'satellite') _antenna(canvas, center, width, t, a.spin, bright: reacting);
    if (s.kind == 'ufo' && reacting) _flash(canvas, center, width, tapAge);
    if ((a.act == AmbientAct.sleep || s.motion == 'nap') && !a.glow && s.kind != 'ray' && s.kind != 'drone') {
      _zzz(canvas, o - Offset(-width * 0.3, width * 0.7), width, t);
    }

    if (reacting) {
      final mark = switch (s.react) {
        'quack' || 'cluck' => '🎵',
        'meow' => '💕',
        'wag' => '💛',
        'wave' || 'flip' => '👋',
        'ring' => '🔔',
        'beep' => '❗',
        _ => null,
      };
      if (mark != null) {
        final k = tapAge / reaction;
        final tp = emoji.get(mark, math.max(14, width * 0.55));
        canvas.saveLayer(null, Paint()..color = Colors.black.withValues(alpha: (1 - k).clamp(0, 1)));
        tp.paint(canvas, o - Offset(tp.width / 2 - width * 0.35, width * 1.25 + k * width * 0.8));
        canvas.restore();
      }
    }
  }

  void _body(Canvas canvas, AmbientPose a, double width, double t, [String variant = '']) {
    final base = spriteName(a);
    final name = base != null && variant.isNotEmpty && sprites['$base$variant'] != null ? '$base$variant' : base;
    final strip = name == null
        ? null
        : switch (a.act) {
            AmbientAct.walk => sprites['${name}_walk'],
            AmbientAct.swim || AmbientAct.fly => sprites['${name}_swim'],
            AmbientAct.special => sprites['${name}_wave'],
            _ => null,
          };
    if (strip != null) {
      // Four frames side by side.
      final fw = strip.width / 4;
      final frame = (t * 8).floor() % 4;
      final h = width * strip.height / fw;
      canvas.drawImageRect(strip, Rect.fromLTWH(fw * frame, 0, fw, strip.height.toDouble()),
          Rect.fromLTWH(-width / 2, -h, width, h), Paint()..filterQuality = FilterQuality.medium);
      return;
    }
    final img = name == null ? null : sprites[name];
    if (img != null) {
      drawSprite(canvas, img, 0, 0, width);
      return;
    }
    final e = a.spec.emojiOf(a.index);
    if (e.isEmpty) {
      _drawn(canvas, a, width, t);
      return;
    }
    final tp = emoji.get(e, width * 0.9);
    tp.paint(canvas, Offset(-tp.width / 2, -tp.height * 0.95));
  }

  /// Placeholders for creatures without an emoji, bottom-centred at 0, 0.
  void _drawn(Canvas canvas, AmbientPose a, double w, double t) {
    switch (a.spec.kind) {
      case 'seahorse':
        final body = Paint()..color = const Color(0xFFF6C443);
        final dark = Paint()
          ..color = const Color(0xFFD99A1E)
          ..style = PaintingStyle.stroke
          ..strokeWidth = w * 0.09
          ..strokeCap = StrokeCap.round;
        // Curled tail, belly, head and snout (facing left).
        final tail = Path()
          ..moveTo(0, -w * 0.45)
          ..quadraticBezierTo(w * 0.22, -w * 0.15, 0, -w * 0.05)
          ..quadraticBezierTo(-w * 0.14, 0, -w * 0.06, -w * 0.12);
        canvas.drawPath(tail, dark);
        canvas.drawOval(Rect.fromCenter(center: Offset(0, -w * 0.55), width: w * 0.36, height: w * 0.5), body);
        canvas.drawCircle(Offset(-w * 0.04, -w * 0.88), w * 0.16, body);
        canvas.drawLine(Offset(-w * 0.14, -w * 0.86), Offset(-w * 0.34, -w * 0.82), dark..strokeWidth = w * 0.08);
        canvas.drawCircle(Offset(-w * 0.08, -w * 0.92), w * 0.035, Paint()..color = Colors.black);
        // Little dorsal fin flutters.
        canvas.drawOval(
            Rect.fromCenter(center: Offset(w * 0.17, -w * 0.58), width: w * (0.1 + 0.04 * math.sin(t * 12)), height: w * 0.22),
            Paint()..color = const Color(0xFFFFE08A));
      case 'ray':
        final buried = a.act == AmbientAct.rest || a.act == AmbientAct.sleep;
        if (buried) {
          // A soft mound in the sand; only the eyes look out.
          canvas.drawOval(Rect.fromCenter(center: Offset(0, -w * 0.06), width: w, height: w * 0.18),
              Paint()..color = const Color(0xFFD9BF86));
          for (final dx in [-0.08, 0.08]) {
            canvas.drawCircle(Offset(w * dx, -w * 0.1), w * 0.035, Paint()..color = Colors.white);
            canvas.drawCircle(Offset(w * dx, -w * 0.1), w * 0.018, Paint()..color = Colors.black);
          }
          return;
        }
        // Seen slightly from above: a wide diamond with waving wing tips.
        final wave = math.sin(t * 3.2) * w * 0.1;
        final ray = Path()
          ..moveTo(-w * 0.32, -w * 0.25)
          ..quadraticBezierTo(-w * 0.1, -w * 0.45 - wave, w * 0.12, -w * 0.5 - wave)
          ..quadraticBezierTo(w * 0.18, -w * 0.3, w * 0.32, -w * 0.22)
          ..quadraticBezierTo(w * 0.18, -w * 0.12, w * 0.12, w * 0.06 + wave)
          ..quadraticBezierTo(-w * 0.1, -w * 0.02 + wave, -w * 0.32, -w * 0.25)
          ..close();
        canvas.drawPath(ray, Paint()..color = const Color(0xFF7D8FA6));
        canvas.drawLine(Offset(w * 0.3, -w * 0.23), Offset(w * 0.55, -w * 0.2),
            Paint()
              ..color = const Color(0xFF5F6F84)
              ..strokeWidth = w * 0.03
              ..strokeCap = StrokeCap.round);
        canvas.drawCircle(Offset(-w * 0.18, -w * 0.28), w * 0.025, Paint()..color = Colors.black);
      case 'urchin':
        final c = Offset(0, -w * 0.3);
        final spike = Paint()
          ..color = const Color(0xFF5B2A86)
          ..strokeWidth = w * 0.04
          ..strokeCap = StrokeCap.round;
        for (var i = 0; i < 18; i++) {
          final ang = math.pi + i * math.pi / 17;
          canvas.drawLine(c, c + Offset(math.cos(ang), math.sin(ang)) * w * 0.5, spike);
        }
        canvas.drawCircle(c, w * 0.3, Paint()..color = const Color(0xFF7B3FB0));
      case 'asteroid':
        final r = math.Random(a.index * 31 + a.spec.seed);
        final rock = Path();
        const n = 9;
        for (var i = 0; i < n; i++) {
          final ang = i * 2 * math.pi / n;
          final d = w * (0.38 + r.nextDouble() * 0.14);
          final p = Offset(math.cos(ang) * d, -w * 0.45 + math.sin(ang) * d * 0.85);
          i == 0 ? rock.moveTo(p.dx, p.dy) : rock.lineTo(p.dx, p.dy);
        }
        rock.close();
        canvas.drawPath(
            rock,
            Paint()
              ..shader = ui.Gradient.linear(Offset(-w * 0.4, -w * 0.9), Offset(w * 0.4, 0),
                  [const Color(0xFFB4ADA4), const Color(0xFF6E665E)]));
        for (var i = 0; i < 3; i++) {
          canvas.drawCircle(Offset((r.nextDouble() - 0.5) * w * 0.4, -w * 0.45 + (r.nextDouble() - 0.5) * w * 0.4),
              w * (0.05 + r.nextDouble() * 0.05), Paint()..color = const Color(0xFF5E574F));
        }
      default:
        canvas.drawCircle(Offset(0, -w * 0.4), w * 0.3, Paint()..color = Colors.white70);
    }
  }

  void _tether(Canvas canvas, Offset from, Offset to, double width) {
    final mid = Offset.lerp(from, to, 0.5)! + Offset(0, width * 0.35);
    canvas.drawPath(
        Path()
          ..moveTo(from.dx, from.dy)
          ..quadraticBezierTo(mid.dx, mid.dy, to.dx, to.dy),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6
          ..color = const Color(0xFFE6E9F2).withValues(alpha: 0.8));
    canvas.drawCircle(from, 3, Paint()..color = const Color(0xFFFFC94D));
  }

  void _glow(Canvas canvas, Offset c, double width, double t, String kind) {
    final pulse = 0.7 + 0.3 * math.sin(t * 1.6);
    const col = Color(0xFF7FE8FF);
    canvas.drawCircle(c, width * 1.1,
        Paint()..shader = ui.Gradient.radial(c, width * 1.1, [col.withValues(alpha: 0.55 * pulse), col.withValues(alpha: 0)]));
  }

  /// The jellyfish glow drawn again over a dark (night) overlay.
  void glowOver(Canvas canvas, AmbientPose a, {required Offset ground, required double width, required double t}) {
    final c = ground - Offset(0, a.lift + width * 0.45);
    _glow(canvas, c, width, t, a.spec.kind);
    canvas.drawCircle(c, width * 0.12, Paint()..color = const Color(0xFFCFF8FF).withValues(alpha: 0.9));
  }

  void _bubbles(Canvas canvas, Offset from, double width, double t, int seed) {
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..color = Colors.white.withValues(alpha: 0.7);
    for (var i = 0; i < 3; i++) {
      final k = (t * 0.9 + i / 3 + seed * 0.13) % 1;
      canvas.drawCircle(from + Offset(math.sin(k * 9 + i) * 4, -k * width * 1.6), 2 + i * 1.2, ring);
    }
  }

  void _droneLight(Canvas canvas, Offset at, double width, double t, {required bool sleeping}) {
    // Blinks while working; breathes slowly while charging.
    final on = sleeping ? 0.35 + 0.65 * (0.5 + 0.5 * math.sin(t * 1.2)) : ((t * 2) % 1 < 0.5 ? 1.0 : 0.15);
    final col = sleeping ? const Color(0xFF7CFF9A) : const Color(0xFFFF5A5A);
    canvas.drawCircle(at, width * 0.35,
        Paint()..shader = ui.Gradient.radial(at, width * 0.35, [col.withValues(alpha: 0.6 * on), col.withValues(alpha: 0)]));
    canvas.drawCircle(at, width * 0.07, Paint()..color = col.withValues(alpha: on));
  }

  void _antenna(Canvas canvas, Offset c, double width, double t, double spin, {required bool bright}) {
    final tip = c + Offset(math.sin(spin), -math.cos(spin)) * width * 0.55;
    final on = bright ? 1.0 : ((t * 0.8) % 1 < 0.15 ? 1.0 : 0.25);
    final r = width * (bright ? 0.5 : 0.25);
    canvas.drawCircle(tip, r,
        Paint()..shader = ui.Gradient.radial(tip, r, [const Color(0xFFFFE38A).withValues(alpha: 0.8 * on), const Color(0x00FFE38A)]));
    canvas.drawCircle(tip, width * 0.05, Paint()..color = const Color(0xFFFFF4C2).withValues(alpha: on));
  }

  void _flash(Canvas canvas, Offset c, double width, double age) {
    final k = (age / reaction).clamp(0.0, 1.0);
    for (var i = 0; i < 6; i++) {
      final ang = i * math.pi / 3 + age * 4;
      final on = ((age * 6 + i) % 2) < 1 ? 1.0 : 0.3;
      canvas.drawCircle(c + Offset(math.cos(ang) * width * 0.45, width * 0.12), width * 0.06,
          Paint()..color = [const Color(0xFF7CFFB2), const Color(0xFFFFE066), const Color(0xFFFF8AD8)][i % 3]
              .withValues(alpha: on * (1 - k)));
    }
    canvas.drawCircle(c, width * (0.6 + k),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = const Color(0xFF9BFFD0).withValues(alpha: 1 - k));
  }

  void _zzz(Canvas canvas, Offset at, double width, double t) {
    for (var i = 0; i < 2; i++) {
      final k = (t * 0.35 + i / 2) % 1;
      final tp = emoji.get('z', math.max(10, width * 0.3) + i * 3,
          color: Colors.white.withValues(alpha: 0.9), weight: FontWeight.w800);
      canvas.saveLayer(null, Paint()..color = Colors.black.withValues(alpha: (1 - k).clamp(0, 1)));
      tp.paint(canvas, at + Offset(k * 10, -k * 24));
      canvas.restore();
    }
  }

  void _fan(Canvas canvas, Offset c, double width, double age) {
    final open = math.sin(math.pi * (age / reaction).clamp(0.0, 1.0));
    const colors = [Color(0xFF1E8C7E), Color(0xFF2F6FB5), Color(0xFF3FA34D)];
    for (var i = 0; i < 11; i++) {
      final ang = -math.pi / 2 + (i - 5) * 0.26 * open;
      final tip = c + Offset(math.cos(ang), math.sin(ang)) * width * 1.1 * open;
      canvas.drawLine(c, tip,
          Paint()
            ..color = colors[i % 3].withValues(alpha: 0.9)
            ..strokeWidth = width * 0.12
            ..strokeCap = StrokeCap.round);
      canvas.drawCircle(tip, width * 0.08, Paint()..color = const Color(0xFF1B3A6B));
      canvas.drawCircle(tip, width * 0.04, Paint()..color = const Color(0xFFE8C547));
    }
  }
}
