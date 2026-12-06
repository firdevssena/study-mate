import 'dart:math' as math;

import 'package:flutter/services.dart' show HapticFeedback;
import 'package:go_router/go_router.dart'
    show CustomTransitionPage, GoRouterState;
import 'package:material_ui/material_ui.dart';

/// True when the system asks for less motion.
bool reduceMotion(BuildContext context) =>
    MediaQuery.disableAnimationsOf(context);

/// Shrinks a little under the finger and springs back, with a light tap
/// of haptics: makes buttons feel physical.
class PressableScale extends StatefulWidget {
  const PressableScale({
    super.key,
    required this.child,
    this.enabled = true,
    this.haptic = true,
  });
  final Widget child;
  final bool enabled, haptic;

  @override
  State<PressableScale> createState() => _PressableScaleState();
}

class _PressableScaleState extends State<PressableScale> {
  bool _down = false;

  void _set(bool v) {
    if (!widget.enabled || _down == v) return;
    if (v && widget.haptic) HapticFeedback.selectionClick();
    setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) => Listener(
    onPointerDown: (_) => _set(true),
    onPointerUp: (_) => _set(false),
    onPointerCancel: (_) => _set(false),
    child: AnimatedScale(
      scale: _down ? 0.95 : 1,
      duration: Duration(milliseconds: _down ? 80 : 220),
      curve: _down ? Curves.easeOut : Curves.elasticOut,
      child: widget.child,
    ),
  );
}

/// A drawn gold coin (no emoji), crisp at any size.
class CoinIcon extends StatelessWidget {
  const CoinIcon({super.key, this.size = 18});
  final double size;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: const _CoinPainter());
}

class _CoinPainter extends CustomPainter {
  const _CoinPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.width / 2;
    final c = Offset(r, r);
    canvas.drawCircle(
      c + Offset(0, r * 0.12),
      r * 0.96,
      Paint()..color = const Color(0xFFB7791F),
    );
    canvas.drawCircle(
      c,
      r * 0.96,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.35, -0.4),
          colors: [Color(0xFFFFE9A3), Color(0xFFF2B93B), Color(0xFFD8962A)],
          stops: [0, 0.6, 1],
        ).createShader(Rect.fromCircle(center: c, radius: r)),
    );
    canvas.drawCircle(
      c,
      r * 0.68,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = r * 0.12
        ..color = const Color(0xFFC98A22).withValues(alpha: 0.7),
    );
    // A little leaf: the app's mark.
    final leaf = Path()
      ..moveTo(c.dx, c.dy + r * 0.38)
      ..quadraticBezierTo(c.dx - r * 0.42, c.dy, c.dx, c.dy - r * 0.38)
      ..quadraticBezierTo(c.dx + r * 0.42, c.dy, c.dx, c.dy + r * 0.38);
    canvas.drawPath(leaf, Paint()..color = const Color(0xFFB7791F));
  }

  @override
  bool shouldRepaint(_CoinPainter old) => false;
}

/// Counts up from 0 to [value] once, with an ease-out.
class CountUp extends StatelessWidget {
  const CountUp({super.key, required this.value, this.style, this.format});
  final int value;
  final TextStyle? style;
  final String Function(int)? format;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(
      begin: reduceMotion(context) ? value.toDouble() : 0,
      end: value.toDouble(),
    ),
    duration: Duration(milliseconds: 500 + math.min(value, 60) * 15),
    curve: Curves.easeOutCubic,
    builder: (context, v, _) =>
        Text(format?.call(v.round()) ?? '${v.round()}', style: style),
  );
}

/// A one-shot burst of paper confetti over its area.
class ConfettiBurst extends StatefulWidget {
  const ConfettiBurst({super.key, this.count = 70});
  final int count;

  @override
  State<ConfettiBurst> createState() => _ConfettiBurstState();
}

class _ConfettiBurstState extends State<ConfettiBurst>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  );
  late final List<_Bit> _bits;

  static const _colors = [
    Color(0xFF4A7559),
    Color(0xFFA9CBB3),
    Color(0xFFB8613A),
    Color(0xFFE2A07F),
    Color(0xFFF2B93B),
    Color(0xFFFBF6EC),
  ];

  @override
  void initState() {
    super.initState();
    final rnd = math.Random(7);
    _bits = [
      for (var i = 0; i < widget.count; i++)
        _Bit(
          angle: -math.pi / 2 + (rnd.nextDouble() - 0.5) * 2.2,
          speed: 0.55 + rnd.nextDouble() * 0.6,
          spin: (rnd.nextDouble() - 0.5) * 16,
          size: 5 + rnd.nextDouble() * 6,
          color: _colors[i % _colors.length],
          round: i % 4 == 0,
        ),
    ];
    _c.forward();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (reduceMotion(context)) return const SizedBox.shrink();
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) => CustomPaint(
          painter: _ConfettiPainter(_bits, _c.value),
          size: Size.infinite,
        ),
      ),
    );
  }
}

class _Bit {
  const _Bit({
    required this.angle,
    required this.speed,
    required this.spin,
    required this.size,
    required this.color,
    required this.round,
  });
  final double angle, speed, spin, size;
  final Color color;
  final bool round;
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter(this.bits, this.t);
  final List<_Bit> bits;
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    if (t >= 1) return;
    final origin = Offset(size.width / 2, size.height * 0.32);
    final reach = size.height * 0.9;
    for (final b in bits) {
      // Thrown up and out, then falling with a little drift.
      final x =
          origin.dx +
          math.cos(b.angle) * b.speed * reach * t +
          math.sin(t * 9 + b.spin) * 6;
      final y =
          origin.dy +
          math.sin(b.angle) * b.speed * reach * t +
          0.9 * reach * t * t;
      final fade = t < 0.75 ? 1.0 : (1 - t) / 0.25;
      final p = Paint()..color = b.color.withValues(alpha: fade);
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(b.spin * t);
      if (b.round) {
        canvas.drawCircle(Offset.zero, b.size * 0.45, p);
      } else {
        // Paper flutter: the strip narrows as it turns.
        final w = b.size * (0.3 + 0.7 * math.cos(t * 14 + b.spin).abs());
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset.zero,
              width: w,
              height: b.size * 0.55,
            ),
            const Radius.circular(1.5),
          ),
          p,
        );
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter old) => old.t != t;
}

/// A page that fades and rises gently into place (Material "fade through").
Page<void> fadeThroughPage(GoRouterState state, Widget child) =>
    CustomTransitionPage<void>(
      key: state.pageKey,
      child: child,
      transitionDuration: const Duration(milliseconds: 420),
      transitionsBuilder: (context, animation, secondary, child) {
        final a = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
        );
        return FadeTransition(
          opacity: a,
          child: SlideTransition(
            position: Tween(
              begin: const Offset(0, 0.04),
              end: Offset.zero,
            ).animate(a),
            child: child,
          ),
        );
      },
    );

/// Fades and settles its child each time [switchKey] changes, without
/// rebuilding it: for the tab shell, whose child must keep its state.
class FadeOnChange extends StatefulWidget {
  const FadeOnChange({super.key, required this.switchKey, required this.child});
  final Object switchKey;
  final Widget child;

  @override
  State<FadeOnChange> createState() => _FadeOnChangeState();
}

class _FadeOnChangeState extends State<FadeOnChange>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 280),
    value: 1,
  );

  @override
  void didUpdateWidget(FadeOnChange old) {
    super.didUpdateWidget(old);
    if (old.switchKey != widget.switchKey && !reduceMotion(context)) {
      _c.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _c,
    builder: (context, child) {
      final t = Curves.easeOutCubic.transform(_c.value);
      return Opacity(
        opacity: 0.35 + 0.65 * t,
        child: Transform.scale(scale: 0.985 + 0.015 * t, child: child),
      );
    },
    child: widget.child,
  );
}
