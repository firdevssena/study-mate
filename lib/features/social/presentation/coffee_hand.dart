import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// A hand slides in from the side holding out a steaming coffee, waits a
/// moment and slides away: shown to both the friend who sends a coffee
/// (from the left, handing it over) and the one who gets it (from the right).
/// The art is a Blender render (tool/make_coffee_hand.py).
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
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 2800))
    ..forward().whenComplete(widget.onDone);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  /// 0 hidden past the edge … 1 held out; in, hold, out.
  double _reach(double t) {
    if (t < 0.22) return Curves.easeOutCubic.transform(t / 0.22);
    if (t < 0.78) return 1;
    return 1 - Curves.easeInCubic.transform((t - 0.78) / 0.22);
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    // The render is 600 x 268; shown at most about 60% of the screen wide.
    final w = math.min(230.0, size.width * 0.6);
    final h = w * 268 / 600;
    final top = size.height * 0.4;
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) {
          final t = _c.value;
          final reach = _reach(t);
          final x = -w + reach * w * 0.92;
          final held = t > 0.22 && t < 0.78;
          final bob = held ? math.sin((t - 0.22) * math.pi * 5) * 2 : 0.0;
          final hand = Transform.flip(
            flipX: widget.fromRight,
            child: SizedBox(
              width: w,
              height: h,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned.fill(
                    top: bob,
                    child: Image.asset('assets/social/coffee_hand.png', fit: BoxFit.contain),
                  ),
                  // Steam rising from the cup.
                  for (var i = 0; i < 3; i++)
                    _steam(w * (0.66 + i * 0.05), h * 0.05 + bob, (t * 2.5 + i / 3) % 1, reach),
                ],
              ),
            ),
          );
          return Stack(
            children: [
              Positioned(
                top: top,
                left: widget.fromRight ? null : x,
                right: widget.fromRight ? x : null,
                child: hand,
              ),
              if (widget.caption != null)
                Positioned(
                  top: top + h + 10,
                  left: 24,
                  right: 24,
                  child: Center(
                    child: Opacity(
                      opacity: reach.clamp(0.0, 1.0),
                      child: Material(
                        color: Colors.white,
                        elevation: 3,
                        shape: const StadiumBorder(),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                          child: Text(
                            widget.caption!,
                            textAlign: TextAlign.center,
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

  Widget _steam(double x, double y, double phase, double reach) => Positioned(
        left: x + math.sin(phase * math.pi * 2) * 3,
        top: y - phase * 26,
        child: Opacity(
          opacity: (math.sin(phase * math.pi) * 0.55 * reach).clamp(0.0, 1.0),
          child: Container(
            width: 5,
            height: 12,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(3),
              boxShadow: const [BoxShadow(color: Color(0x22000000), blurRadius: 2)],
            ),
          ),
        ),
      );
}
