import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../../../core/app_theme.dart';
import '../../catalog/domain/catalog.dart';
import '../domain/motion.dart';

/// The timer panel over a world, dressed for it: plain cream in grid
/// worlds, dark glass with neon in space, translucent sea-blue with
/// bubbles under water.
class ThemedPanel extends StatelessWidget {
  const ThemedPanel({super.key, required this.type, required this.builder});
  final SceneType type;

  /// Builds the content with the panel's theme in its context.
  final WidgetBuilder builder;

  static const _radius = BorderRadius.all(Radius.circular(28));
  static const neon = Color(0xFF7CF5FF);
  static const sea = Color(0xFF0E7C86);

  @override
  Widget build(BuildContext context) {
    final child = Builder(builder: builder);
    return switch (type) {
      SceneType.isoGrid || SceneType.park || SceneType.orchard || SceneType.worldTour => DecoratedBox(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface.withValues(alpha: 0.93),
          borderRadius: _radius,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.12),
              blurRadius: 16,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: child,
      ),
      SceneType.space => ClipRRect(
        borderRadius: _radius,
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: 16, sigmaY: 16),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: const Color(0xFF120E2E).withValues(alpha: 0.62),
              borderRadius: _radius,
              border: Border(
                top: BorderSide(color: neon.withValues(alpha: 0.7), width: 1.5),
              ),
            ),
            child: Theme(data: _spaceTheme(), child: child),
          ),
        ),
      ),
      SceneType.underwater => ClipRRect(
        borderRadius: _radius,
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                const Color(0xFFD8F7F8).withValues(alpha: 0.86),
                const Color(0xFFB4E6EE).withValues(alpha: 0.9),
              ],
            ),
            borderRadius: _radius,
            border: Border(
              top: BorderSide(
                color: Colors.white.withValues(alpha: 0.8),
                width: 1.5,
              ),
            ),
          ),
          // Bubbles over the fill, under the content.
          child: CustomPaint(
            painter: _BubbleTexture(),
            child: Theme(data: _seaTheme(), child: child),
          ),
        ),
      ),
    };
  }

  static ThemeData _spaceTheme() {
    final base = AppTheme.dark();
    return base.copyWith(
      colorScheme: base.colorScheme.copyWith(
        primary: neon,
        onPrimary: const Color(0xFF08102A),
        onSurface: Colors.white,
      ),
    );
  }

  static ThemeData _seaTheme() {
    final base = AppTheme.light();
    return base.copyWith(
      colorScheme: base.colorScheme.copyWith(
        primary: sea,
        onPrimary: Colors.white,
        onSurface: const Color(0xFF06305E),
      ),
    );
  }
}

/// A few soft bubble rings drawn over the sea-blue panel.
class _BubbleTexture extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..color = Colors.white.withValues(alpha: 0.55);
    for (final (x, y, s) in Motion.scatter(4242, 14)) {
      canvas.drawCircle(
        Offset(x * size.width, y * size.height),
        4 + s * 12,
        ring,
      );
    }
  }

  @override
  bool shouldRepaint(_BubbleTexture old) => false;
}
