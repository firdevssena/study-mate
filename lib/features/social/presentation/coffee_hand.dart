import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// A hand slides in from the side holding out a steaming coffee, waits a
/// moment and slides away: shown to both the friend who sends a coffee
/// (from the left, handing it over) and the one who gets it (from the right).
void showCoffeeHand(BuildContext context, {required bool fromRight, String? caption}) {
  final overlay = Overlay.maybeOf(context, rootOverlay: true);
  if (overlay == null) return;
  late final OverlayEntry entry;
  entry = OverlayEntry(
    builder: (_) => _CoffeeHand(
      fromRight: fromRight,
      caption: caption,
      onDone: () => entry.remove(),
    ),
  );
  overlay.insert(entry);
}

class _CoffeeHand extends StatefulWidget {
  const _CoffeeHand({required this.fromRight, required this.onDone, this.caption});
  final bool fromRight;
  final String? caption;
  final VoidCallback onDone;

  @override
  State<_CoffeeHand> createState() => _CoffeeHandState();
}

class _CoffeeHandState extends State<_CoffeeHand> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 2600))
    ..forward().whenComplete(widget.onDone);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  /// 0 hidden at the edge … 1 fully held out; in, hold, out.
  double _reach(double t) {
    if (t < 0.25) return Curves.easeOutBack.transform(t / 0.25);
    if (t < 0.75) return 1;
    return 1 - Curves.easeInCubic.transform((t - 0.75) / 0.25);
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    const w = 190.0;
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) {
          final t = _c.value;
          final reach = _reach(t);
          final x = -w + reach * (w + 8);
          // A small bob while held out, and steam rising.
          final bob = math.sin(t * math.pi * 6) * 3 * (t > 0.25 && t < 0.75 ? 1 : 0);
          final hand = Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()..scaleByDouble(widget.fromRight ? -1 : 1, 1, 1, 1),
            child: SizedBox(
              width: w,
              height: 150,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  // Sleeve
                  Positioned(
                    left: 0,
                    top: 78,
                    child: Container(
                      width: 92,
                      height: 46,
                      decoration: BoxDecoration(
                        borderRadius: const BorderRadius.horizontal(right: Radius.circular(18)),
                        gradient: const LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Color(0xFF5B8DEF), Color(0xFF3C6BD0)],
                        ),
                        boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 8, offset: Offset(0, 3))],
                      ),
                    ),
                  ),
                  // Palm-up hand holding the cup
                  const Positioned(
                    left: 70,
                    top: 62,
                    child: Text('🫴', style: TextStyle(fontSize: 70)),
                  ),
                  Positioned(
                    left: 92,
                    top: 18 + bob,
                    child: const Text('☕', style: TextStyle(fontSize: 52)),
                  ),
                  for (var i = 0; i < 3; i++)
                    Positioned(
                      left: 104.0 + i * 12,
                      top: 6 - ((t * 3 + i / 3) % 1) * 26,
                      child: Opacity(
                        opacity: (1 - ((t * 3 + i / 3) % 1)) * 0.6 * reach,
                        child: Container(
                          width: 6,
                          height: 14,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          );
          return Stack(
            children: [
              Positioned(
                top: size.height * 0.42,
                left: widget.fromRight ? null : x,
                right: widget.fromRight ? x : null,
                child: hand,
              ),
              if (widget.caption != null)
                Positioned(
                  top: size.height * 0.42 + 150,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: Opacity(
                      opacity: reach.clamp(0, 1),
                      child: Material(
                        color: Colors.white,
                        elevation: 3,
                        shape: const StadiumBorder(),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                          child: Text(
                            widget.caption!,
                            style: const TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF3B3326)),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
