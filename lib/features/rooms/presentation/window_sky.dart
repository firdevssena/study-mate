import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/polish.dart';

/// The sky outside the plane: a gradient with clouds drifting past, shown
/// only where [mask] (white window panes on transparent) is opaque. Midday
/// blue at take-off, warming to golden hour as [progress] nears landing.
class WindowSky extends StatefulWidget {
  const WindowSky({super.key, required this.mask, required this.progress});
  final String mask;
  final double progress;

  @override
  State<WindowSky> createState() => _WindowSkyState();
}

class _WindowSkyState extends State<WindowSky>
    with SingleTickerProviderStateMixin {
  static final _cache = <String, Future<ui.Image>>{};
  late final AnimationController _drift = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 40),
  );
  ui.Image? _mask;

  @override
  void initState() {
    super.initState();
    (_cache[widget.mask] ??= _load(widget.mask)).then((img) {
      if (mounted) setState(() => _mask = img);
    });
  }

  static Future<ui.Image> _load(String asset) async {
    final data = await rootBundle.load(asset);
    final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
    return (await codec.getNextFrame()).image;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (reduceMotion(context)) {
      _drift.stop();
    } else if (!_drift.isAnimating) {
      _drift.repeat();
    }
  }

  @override
  void dispose() {
    _drift.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mask = _mask;
    if (mask == null) return const SizedBox.expand();
    return RepaintBoundary(
      child: CustomPaint(
        painter: _SkyPainter(mask, _drift, widget.progress),
        size: Size.infinite,
      ),
    );
  }
}

class _SkyPainter extends CustomPainter {
  _SkyPainter(this.mask, this.drift, this.progress) : super(repaint: drift);
  final ui.Image mask;
  final Animation<double> drift;
  final double progress;

  static const _clouds = [
    // y (fraction), size, speed, phase
    (0.35, 0.10, 1.0, 0.0),
    (0.45, 0.07, 1.6, 0.4),
    (0.30, 0.13, 0.7, 0.7),
    (0.52, 0.09, 1.3, 0.15),
    (0.40, 0.06, 2.0, 0.55),
    (0.58, 0.11, 0.9, 0.85),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.saveLayer(rect, Paint());
    final k = Curves.easeIn.transform(progress.clamp(0.0, 1.0));
    final top = Color.lerp(
      const Color(0xFF4F8FD8),
      const Color(0xFF6E7FC8),
      k,
    )!;
    final low = Color.lerp(
      const Color(0xFFBFE0F7),
      const Color(0xFFF6C58E),
      k,
    )!;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = ui.Gradient.linear(rect.topCenter, rect.bottomCenter, [
          top,
          low,
        ]),
    );
    final cloud = Paint()
      ..color = Colors.white.withValues(alpha: 0.9)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
    final t = drift.value;
    for (final (y, s, speed, phase) in _clouds) {
      final r = s * size.width;
      // Clouds stream past towards the back of the plane (to the right).
      final x = ((t * speed + phase) % 1.0) * (size.width + 4 * r) - 2 * r;
      final cy = y * size.height + (x / size.width) * size.height * 0.08;
      for (final (dx, dy, f) in const [
        (0.0, 0.0, 1.0),
        (-0.7, 0.15, 0.7),
        (0.75, 0.12, 0.75),
        (0.3, -0.35, 0.65),
      ]) {
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(x + dx * r, cy + dy * r),
            width: r * 1.6 * f,
            height: r * 0.8 * f,
          ),
          cloud,
        );
      }
    }
    // A faint wing tip glint low in the frame.
    canvas.drawCircle(
      Offset(size.width * 0.12, size.height * 0.62),
      math.max(2, size.width * 0.004),
      Paint()..color = Colors.white.withValues(alpha: 0.6),
    );
    // Keep only the window panes.
    canvas.drawImageRect(
      mask,
      Offset.zero & Size(mask.width.toDouble(), mask.height.toDouble()),
      rect,
      Paint()
        ..blendMode = BlendMode.dstIn
        ..filterQuality = FilterQuality.medium,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_SkyPainter old) =>
      old.mask != mask || old.progress != progress;
}
