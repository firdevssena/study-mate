import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'polish.dart';

/// Plays over the app each time it opens: the logo springs in on a warm
/// gradient with a few floating bubbles, then the whole thing fades away.
/// It never takes taps, so the app underneath is usable at once.
class LaunchSplash extends StatefulWidget {
  const LaunchSplash({super.key, required this.child});
  final Widget child;

  static const gradient = [
    Color(0xFF7FC8A9),
    Color(0xFF8FB8F0),
    Color(0xFFF2B6A0),
  ];

  @override
  State<LaunchSplash> createState() => _LaunchSplashState();
}

class _LaunchSplashState extends State<LaunchSplash>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1700),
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
              final fade =
                  1 -
                  Curves.easeIn.transform(((t - 0.72) / 0.28).clamp(0.0, 1.0));
              final pop = Curves.elasticOut.transform(
                (t / 0.55).clamp(0.0, 1.0),
              );
              return Opacity(
                opacity: fade,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: LaunchSplash.gradient,
                      transform: GradientRotation(t * 0.6),
                    ),
                  ),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      CustomPaint(painter: _Bubbles(t)),
                      Center(
                        child: Transform.scale(
                          scale: (0.3 + 0.7 * pop) * (1 + 0.12 * (1 - fade)),
                          child: Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.18),
                                  blurRadius: 40,
                                  offset: const Offset(0, 18),
                                ),
                              ],
                            ),
                            child: Image.asset(
                              'assets/branding/logo.png',
                              width: 168,
                              height: 168,
                              errorBuilder: (_, _, _) =>
                                  const SizedBox(width: 168, height: 168),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
    ],
  );
}

class _Bubbles extends CustomPainter {
  _Bubbles(this.t);
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final r = math.Random(7);
    for (var i = 0; i < 14; i++) {
      final x = r.nextDouble() * size.width;
      final y0 = size.height * (0.4 + r.nextDouble() * 0.7);
      final rad = 10 + r.nextDouble() * 34;
      final y = y0 - t * size.height * (0.25 + r.nextDouble() * 0.3);
      canvas.drawCircle(
        Offset(x + math.sin(t * 6 + i) * 10, y),
        rad,
        Paint()
          ..color = Colors.white.withValues(
            alpha: 0.10 + 0.12 * r.nextDouble(),
          ),
      );
    }
  }

  @override
  bool shouldRepaint(_Bubbles old) => old.t != t;
}
