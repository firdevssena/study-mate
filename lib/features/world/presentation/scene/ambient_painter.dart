import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../../domain/ambient.dart';
import 'scene_kit.dart';

/// Draws ambient creatures (ducks, birds, villagers…) for any renderer:
/// the renderer says where the feet are and how wide the body is, this
/// acts out the pose and a tap reaction. Art faces left; it is mirrored
/// when heading right. A `<sprite>_walk` strip of four frames is used
/// while walking when it exists.
class AmbientArtist {
  AmbientArtist({required this.sprites, required this.emoji});

  final Map<String, ui.Image> sprites;
  final EmojiCache emoji;

  /// How long a tap reaction lasts (seconds).
  static const reaction = 1.6;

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
    required double t,
    double? tapAge,
  }) {
    if (!a.visible) return;
    final s = a.spec;
    final reacting = tapAge != null && tapAge >= 0 && tapAge <= reaction;
    final hop = reacting && tapAge < 0.6 ? math.sin(math.pi * tapAge / 0.6) * width * 0.5 : 0.0;

    // Shadow on the ground (fading as it rises).
    if (a.act != AmbientAct.fly && a.act != AmbientAct.swim) {
      final fade = (1 - a.lift / (width * 4 + 1)).clamp(0.3, 1.0);
      canvas.drawOval(
          Rect.fromCenter(center: ground + Offset(0, width * 0.02), width: width * 0.75, height: width * 0.2),
          Paint()..color = Colors.black.withValues(alpha: 0.16 * fade));
    }

    var lift = a.lift + hop;
    var sx = 1.0, sy = 1.0, tilt = 0.0;
    switch (a.act) {
      case AmbientAct.walk:
        lift += (math.sin(t * 9 + a.index * 1.3)).abs() * width * 0.07;
      case AmbientAct.idle:
        sy = 1 + 0.025 * math.sin(t * 2 + a.index);
      case AmbientAct.eat:
        tilt = -0.25;
      case AmbientAct.rest:
      case AmbientAct.sleep:
        sy = 0.78;
        sx = 1.06;
      case AmbientAct.swim:
        lift -= width * 0.12;
        tilt = math.sin(t * 2.4 + a.index) * 0.05;
      case AmbientAct.fly:
        sy = 1 - 0.28 * (math.sin(t * 16 + a.index * 2)).abs();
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
          default:
            lift += math.sin(math.pi * a.k) * width * 0.15;
        }
      case AmbientAct.hidden:
        return;
    }

    // Peacock fans its tail when tapped (behind the body).
    if (reacting && s.react == 'fan') {
      _fan(canvas, ground - Offset(0, lift + width * 0.5), width, tapAge);
    }

    final o = ground - Offset(0, lift);
    canvas.save();
    canvas.translate(o.dx, o.dy);
    if (tilt != 0) canvas.rotate(tilt * (faceRight ? -1 : 1));
    canvas.scale(faceRight ? -sx : sx, sy);
    if (a.act == AmbientAct.swim) {
      // Lower body under water.
      canvas.clipRect(Rect.fromLTRB(-width, -width * 2, width, -width * 0.05));
    }
    _body(canvas, a, width, t);
    canvas.restore();

    if (a.act == AmbientAct.swim || (s.motion == 'line' && a.act == AmbientAct.idle)) {
      final r = 0.5 + 0.5 * math.sin(t * 3 + a.index);
      canvas.drawOval(
          Rect.fromCenter(center: ground - Offset(0, width * 0.1), width: width * (0.9 + 0.25 * r), height: width * 0.22),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5
            ..color = Colors.white.withValues(alpha: 0.55));
    }
    if (a.act == AmbientAct.sleep) _zzz(canvas, o - Offset(-width * 0.3, width * 0.7), width, t);

    if (reacting) {
      final mark = switch (s.react) {
        'quack' || 'cluck' => '🎵',
        'meow' => '💕',
        'wag' => '💛',
        'wave' => '👋',
        'ring' => '🔔',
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

  void _body(Canvas canvas, AmbientPose a, double width, double t) {
    final name = spriteName(a);
    final walk = name == null ? null : sprites['${name}_walk'];
    if (walk != null && a.act == AmbientAct.walk) {
      // Four frames side by side.
      final fw = walk.width / 4;
      final frame = (t * 8).floor() % 4;
      final h = width * walk.height / fw;
      canvas.drawImageRect(walk, Rect.fromLTWH(fw * frame, 0, fw, walk.height.toDouble()),
          Rect.fromLTWH(-width / 2, -h, width, h), Paint()..filterQuality = FilterQuality.medium);
      return;
    }
    final img = name == null ? null : sprites[name];
    if (img != null) {
      drawSprite(canvas, img, 0, 0, width);
      return;
    }
    final tp = emoji.get(a.spec.emojiOf(a.index), width * 0.9);
    tp.paint(canvas, Offset(-tp.width / 2, -tp.height * 0.95));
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
