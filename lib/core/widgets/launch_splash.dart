import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'polish.dart';

/// Plays over the app each time it opens: on the brand's deep green, a soft
/// glow rises, the logo settles in while a focus ring sweeps around it, the
/// name and tagline slide up, and a few leaves drift by. Then the curtain
/// lifts with a gentle zoom. It never takes taps, so the app underneath is
/// usable at once.
class LaunchSplash extends StatefulWidget {
  const LaunchSplash({super.key, required this.child});
  final Widget child;

  static const gradient = [
    Color(0xFF2E74BE),
    Color(0xFF1F5598),
    Color(0xFF12326E),
  ];

  @override
  State<LaunchSplash> createState() => _LaunchSplashState();
}

class _LaunchSplashState extends State<LaunchSplash>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2200),
  );
  bool _done = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_c.isAnimating || _c.isCompleted) return;
    if (reduceMotion(context)) {
      _done = true;
      return;
    }
    _c.forward().whenComplete(() {
      if (mounted) setState(() => _done = true);
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  /// [t] mapped into [a, b] and eased.
  static double _span(
    double t,
    double a,
    double b, [
    Curve c = Curves.easeOutCubic,
  ]) => c.transform(((t - a) / (b - a)).clamp(0.0, 1.0));

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      widget.child,
      if (!_done)
        IgnorePointer(
          child: AnimatedBuilder(
            animation: _c,
            builder: (context, _) {
              final t = _c.value;
              final out = _span(t, 0.78, 1.0, Curves.easeInCubic);
              final logo = _span(t, 0.0, 0.38, Curves.easeOutBack);
              final ring = _span(t, 0.12, 0.62, Curves.easeInOutCubic);
              final title = _span(t, 0.32, 0.58);
              final tag = _span(t, 0.42, 0.68);
              const size = 132.0;
              return Opacity(
                opacity: 1 - out,
                child: Transform.scale(
                  scale: 1 + 0.08 * out,
                  child: DecoratedBox(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: LaunchSplash.gradient,
                      ),
                    ),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        CustomPaint(painter: _Backdrop(t)),
                        Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SizedBox(
                                width: size + 44,
                                height: size + 44,
                                child: CustomPaint(
                                  painter: _Ring(ring),
                                  child: Center(
                                    child: Opacity(
                                      opacity: _span(t, 0.0, 0.2),
                                      child: Transform.scale(
                                        scale: 0.82 + 0.18 * logo,
                                        child: Container(
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            boxShadow: [
                                              BoxShadow(
                                                color: Colors.black.withValues(
                                                  alpha: 0.25,
                                                ),
                                                blurRadius: 30,
                                                offset: const Offset(0, 14),
                                              ),
                                            ],
                                          ),
                                          child: Image.asset(
                                            'assets/branding/logo.png',
                                            width: size,
                                            height: size,
                                            errorBuilder: (_, _, _) =>
                                                const SizedBox(
                                                  width: size,
                                                  height: size,
                                                ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 22),
                              Opacity(
                                opacity: title,
                                child: Transform.translate(
                                  offset: Offset(0, 14 * (1 - title)),
                                  child: const Text(
                                    'Focus: Study Mate',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 30,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 0.6,
                                      decoration: TextDecoration.none,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Opacity(
                                opacity: tag * 0.75,
                                child: Transform.translate(
                                  offset: Offset(0, 10 * (1 - tag)),
                                  child: Container(
                                    width: 36 + 20 * tag,
                                    height: 3,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFFFE68C),
                                      borderRadius: BorderRadius.circular(2),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
    ],
  );
}

/// The timer arc from the logo, drawn as a ring that sweeps once around it.
class _Ring extends CustomPainter {
  _Ring(this.p);
  final double p;

  @override
  void paint(Canvas canvas, Size size) {
    if (p <= 0) return;
    final rect = Offset.zero & size;
    final r = rect.deflate(6);
    canvas.drawArc(
      r,
      0,
      math.pi * 2,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..color = Colors.white.withValues(alpha: 0.10 * p),
    );
    final sweep = math.pi * 2 * p;
    canvas.drawArc(
      r,
      -math.pi / 2,
      sweep,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round
        ..shader = SweepGradient(
          startAngle: -math.pi / 2,
          endAngle: -math.pi / 2 + math.max(sweep, 0.01),
          colors: const [Color(0x00FFDE8C), Color(0xFFFFDE8C)],
          transform: const GradientRotation(-math.pi / 2),
        ).createShader(r),
    );
    // A bright dot leads the sweep.
    final a = -math.pi / 2 + sweep;
    final c = r.center + Offset(math.cos(a), math.sin(a)) * (r.width / 2);
    canvas.drawCircle(
      c,
      7,
      Paint()
        ..color = const Color(0xFFFFDE8C)
            .withValues(alpha: 0.35 * (1 - p * 0.5))
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );
    canvas.drawCircle(
      c,
      3.2,
      Paint()..color = Colors.white.withValues(alpha: 0.9),
    );
  }

  @override
  bool shouldRepaint(_Ring old) => old.p != p;
}

/// A soft glow behind the logo and a few leaves drifting up.
class _Backdrop extends CustomPainter {
  _Backdrop(this.t);
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero) - const Offset(0, 30);
    final g = Curves.easeOut.transform((t / 0.5).clamp(0.0, 1.0));
    final rad = size.shortestSide * (0.45 + 0.15 * g);
    canvas.drawCircle(
      c,
      rad,
      Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0xFFFFBE5A).withValues(alpha: 0.30 * g),
            const Color(0xFFFFBE5A).withValues(alpha: 0),
          ],
        ).createShader(Rect.fromCircle(center: c, radius: rad)),
    );
    final r = math.Random(11);
    for (var i = 0; i < 9; i++) {
      final x = r.nextDouble() * size.width;
      final y0 = size.height * (0.55 + r.nextDouble() * 0.5);
      final speed = 0.18 + r.nextDouble() * 0.22;
      final y = y0 - t * size.height * speed;
      final s = 5 + r.nextDouble() * 7;
      final spin = r.nextDouble() * math.pi + t * (1.5 + r.nextDouble());
      final alpha = (0.10 + 0.14 * r.nextDouble()) * math.min(1.0, t * 4);
      canvas.save();
      canvas.translate(x + math.sin(t * 5 + i) * 14, y);
      canvas.rotate(spin);
      final leaf = Path()
        ..moveTo(0, -s)
        ..quadraticBezierTo(s * 0.7, 0, 0, s)
        ..quadraticBezierTo(-s * 0.7, 0, 0, -s)
        ..close();
      canvas.drawPath(
        leaf,
        Paint()..color = const Color(0xFF8FD694).withValues(alpha: alpha),
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_Backdrop old) => old.t != t;
}
