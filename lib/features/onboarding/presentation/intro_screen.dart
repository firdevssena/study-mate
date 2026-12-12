import 'dart:math' as math;

import 'package:flutter/services.dart' show HapticFeedback;
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/app_theme.dart';
import '../../../core/l10n_x.dart';
import '../../../core/widgets/polish.dart';

/// First launch: three short pages on what the app is, then choosing a world.
/// The art swipes on a deep backdrop; a cream sheet below holds the words.
class IntroScreen extends StatefulWidget {
  const IntroScreen({super.key});

  @override
  State<IntroScreen> createState() => _IntroScreenState();
}

class _IntroScreenState extends State<IntroScreen> {
  final _pages = PageController();
  double _page = 0;

  @override
  void initState() {
    super.initState();
    _pages.addListener(() => setState(() => _page = _pages.page ?? 0));
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _finish() => context.go('/onboarding/world');

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final pages = [
      (const _LogoArt(), l.intro1Title, l.intro1Body),
      (const _WiltArt(), l.intro2Title, l.intro2Body),
      (const _CafeArt(), l.intro3Title, l.intro3Body),
    ];
    final current = _page.round().clamp(0, pages.length - 1);
    final last = current == pages.length - 1;
    // Each page has its own deep backdrop; they blend while swiping.
    const tints = [
      [Color(0xFF3A6B50), Color(0xFF24493A)],
      [Color(0xFF2F5E6E), Color(0xFF1E3F4C)],
      [Color(0xFF6B4A3A), Color(0xFF3F2B22)],
    ];
    final lo = _page.floor().clamp(0, tints.length - 1);
    final hi = (lo + 1).clamp(0, tints.length - 1);
    final k = (_page - lo).clamp(0.0, 1.0);
    final colors = [
      for (var j = 0; j < 2; j++) Color.lerp(tints[lo][j], tints[hi][j], k)!,
    ];
    const sheet = Color(0xFFFBF7F0);
    const brand = Color(0xFF3A6B50);
    final text = Theme.of(context).textTheme;
    return Scaffold(
      backgroundColor: colors.first,
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: colors,
          ),
        ),
        child: Stack(
          children: [
            Positioned.fill(child: CustomPaint(painter: _Glow(_page))),
            Column(
              children: [
                SafeArea(
                  bottom: false,
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: AnimatedOpacity(
                      opacity: last ? 0 : 1,
                      duration: const Duration(milliseconds: 200),
                      child: TextButton(
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.white.withValues(alpha: 0.85),
                        ),
                        onPressed: last ? null : _finish,
                        child: Text(l.introSkip),
                      ),
                    ),
                  ),
                ),
                // The art swipes; the sheet below follows the page.
                Expanded(
                  child: PageView.builder(
                    controller: _pages,
                    itemCount: pages.length,
                    onPageChanged: (_) => HapticFeedback.selectionClick(),
                    itemBuilder: (context, i) {
                      final offset = (_page - i).clamp(-1.0, 1.0);
                      return Transform.translate(
                        offset: Offset(offset * 60, 0),
                        child: Opacity(
                          opacity: (1 - offset.abs()).clamp(0.0, 1.0),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: pages[i].$1,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: sheet,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(32),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.18),
                        blurRadius: 30,
                        offset: const Offset(0, -6),
                      ),
                    ],
                  ),
                  child: SafeArea(
                    top: false,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(28, 26, 28, 16),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _Dots(count: pages.length, page: _page, color: brand),
                          const SizedBox(height: 20),
                          ConstrainedBox(
                            constraints: const BoxConstraints(minHeight: 140),
                            child: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 260),
                              transitionBuilder: (child, a) => FadeTransition(
                                opacity: a,
                                child: SlideTransition(
                                  position: Tween(
                                    begin: const Offset(0, 0.08),
                                    end: Offset.zero,
                                  ).animate(a),
                                  child: child,
                                ),
                              ),
                              child: Column(
                                key: ValueKey(current),
                                children: [
                                  Text(
                                    pages[current].$2,
                                    textAlign: TextAlign.center,
                                    style: text.headlineSmall?.copyWith(
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.ink,
                                      letterSpacing: -0.2,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    pages[current].$3,
                                    textAlign: TextAlign.center,
                                    style: text.bodyLarge?.copyWith(
                                      color: AppColors.ink.withValues(
                                        alpha: 0.65,
                                      ),
                                      height: 1.45,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          PressableScale(
                            child: SizedBox(
                              width: double.infinity,
                              height: 56,
                              child: FilledButton(
                                style: FilledButton.styleFrom(
                                  backgroundColor: brand,
                                  foregroundColor: Colors.white,
                                  shape: const StadiumBorder(),
                                  textStyle: const TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                onPressed: last
                                    ? _finish
                                    : () => _pages.nextPage(
                                        duration: const Duration(
                                          milliseconds: 420,
                                        ),
                                        curve: Curves.easeOutCubic,
                                      ),
                                child: AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 200),
                                  child: Text(
                                    last ? l.introStart : l.introNext,
                                    key: ValueKey(last),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// A soft light behind the art and faint rings that drift with the pages.
class _Glow extends CustomPainter {
  _Glow(this.page);
  final double page;

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height * 0.33);
    final r = size.width * 0.7;
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..shader = RadialGradient(
          colors: [
            Colors.white.withValues(alpha: 0.16),
            Colors.white.withValues(alpha: 0),
          ],
        ).createShader(Rect.fromCircle(center: c, radius: r)),
    );
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = Colors.white.withValues(alpha: 0.07);
    for (var i = 1; i <= 3; i++) {
      canvas.drawCircle(
        c.translate(-page * 12 * i, 0),
        size.width * (0.22 + 0.13 * i),
        ring,
      );
    }
  }

  @override
  bool shouldRepaint(_Glow old) => old.page != page;
}

class _Dots extends StatelessWidget {
  const _Dots({required this.count, required this.page, required this.color});
  final int count;
  final double page;
  final Color color;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < count; i++)
          () {
            final near = (1 - (page - i).abs()).clamp(0.0, 1.0);
            return Container(
              width: 7 + 17 * near,
              height: 7,
              margin: const EdgeInsets.symmetric(horizontal: 3),
              decoration: BoxDecoration(
                color: Color.lerp(color.withValues(alpha: 0.2), color, near),
                borderRadius: BorderRadius.circular(4),
              ),
            );
          }(),
      ],
    ),
  );
}

/// Eases in, then bobs gently.
class _Bob extends StatefulWidget {
  const _Bob({required this.child, this.delay = 0, this.amplitude = 6});
  final Widget child;
  final int delay;
  final double amplitude;

  @override
  State<_Bob> createState() => _BobState();
}

class _BobState extends State<_Bob> with TickerProviderStateMixin {
  late final AnimationController _in = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
  );
  late final AnimationController _loop = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: 2400 + widget.delay),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (reduceMotion(context)) {
      _in.value = 1;
      return;
    }
    Future<void>.delayed(Duration(milliseconds: widget.delay), () {
      if (!mounted) return;
      _in.forward();
      _loop.repeat(reverse: true);
    });
  }

  @override
  void dispose() {
    _in.dispose();
    _loop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: Listenable.merge([_in, _loop]),
    builder: (context, child) {
      final s = Curves.easeOutBack.transform(_in.value);
      final y = Curves.easeInOut.transform(_loop.value) * widget.amplitude;
      return Transform.translate(
        offset: Offset(0, -y + 24 * (1 - s)),
        child: Transform.scale(
          scale: 0.9 + 0.1 * s,
          child: Opacity(opacity: _in.value.clamp(0, 1), child: child),
        ),
      );
    },
    child: widget.child,
  );
}

class _LogoArt extends StatelessWidget {
  const _LogoArt();

  @override
  Widget build(BuildContext context) => _Bob(
    child: Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withValues(alpha: 0.12),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.25),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 40,
            offset: const Offset(0, 20),
          ),
        ],
      ),
      child: Image.asset('assets/branding/logo.png', width: 190, height: 190),
    ),
  );
}

/// A wilted tree and the same tree thriving again, with an arrow between.
class _WiltArt extends StatelessWidget {
  const _WiltArt();

  /// Dry and faded: what a broken session leaves behind.
  static const _wilted = ColorFilter.matrix([
    0.30, 0.45, 0.10, 0, 18, //
    0.25, 0.40, 0.08, 0, 10,
    0.18, 0.30, 0.06, 0, 4,
    0, 0, 0, 1, 0,
  ]);

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 320,
    height: 240,
    child: Stack(
      alignment: Alignment.center,
      children: [
        const Positioned(
          left: 4,
          child: _Card(
            delay: 0,
            angle: -0.1,
            colors: [Color(0xFFE6D3B3), Color(0xFFB59A78)],
            asset: 'assets/worlds/fruit_garden/tree_apple_leaf.png',
            filter: _wilted,
            droop: true,
          ),
        ),
        const Positioned(
          right: 4,
          child: _Card(
            delay: 360,
            angle: 0.1,
            big: true,
            colors: [Color(0xFFD9F0C2), Color(0xFF8CC97A)],
            asset: 'assets/worlds/fruit_garden/tree_apple_harvest.png',
          ),
        ),
        _Bob(
          delay: 200,
          amplitude: 3,
          child: Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.25),
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: const Icon(
              Icons.arrow_forward_rounded,
              color: Color(0xFF3A6B50),
              size: 26,
            ),
          ),
        ),
      ],
    ),
  );
}

class _Card extends StatelessWidget {
  const _Card({
    required this.delay,
    required this.angle,
    required this.colors,
    required this.asset,
    this.big = false,
    this.filter,
    this.droop = false,
  });
  final int delay;
  final double angle;
  final List<Color> colors;
  final String asset;
  final bool big;
  final ColorFilter? filter;
  final bool droop;

  @override
  Widget build(BuildContext context) {
    final w = big ? 150.0 : 120.0;
    return _Bob(
      delay: delay,
      amplitude: big ? 6 : 4,
      child: Transform.rotate(
        angle: angle,
        child: Container(
          width: w,
          height: w * 1.32,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: colors,
            ),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.75),
              width: 3,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.28),
                blurRadius: 24,
                offset: const Offset(0, 14),
              ),
            ],
          ),
          alignment: Alignment.center,
          padding: const EdgeInsets.all(10),
          child: () {
            Widget art = _Sprite(asset, w * 0.8);
            if (droop) {
              art = Transform(
                alignment: Alignment.bottomCenter,
                transform: Matrix4.skewX(0.18)..scaleByDouble(1, 0.9, 1, 1),
                child: art,
              );
            }
            final f = filter;
            return f == null ? art : ColorFiltered(colorFilter: f, child: art);
          }(),
        ),
      ),
    );
  }
}

class _Sprite extends StatelessWidget {
  const _Sprite(this.asset, this.width);
  final String asset;
  final double width;

  @override
  Widget build(BuildContext context) => Image.asset(
    asset,
    width: width,
    errorBuilder: (_, _, _) => SizedBox(width: width),
  );
}

class _CafeArt extends StatelessWidget {
  const _CafeArt();

  @override
  Widget build(BuildContext context) => _Bob(
    amplitude: 3,
    child: Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        color: const Color(0xFFF6EEE4),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.8),
          width: 3,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 30,
            offset: const Offset(0, 18),
          ),
        ],
      ),
      padding: const EdgeInsets.all(8),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Image.asset(
          'assets/cafe/room.png',
          width: math.min(300, MediaQuery.sizeOf(context).width - 80),
          errorBuilder: (_, _, _) => const SizedBox(),
        ),
      ),
    ),
  );
}
