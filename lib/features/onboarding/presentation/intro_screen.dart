import 'dart:math' as math;

import 'package:flutter/services.dart' show HapticFeedback;
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/app_theme.dart';
import '../../../core/l10n_x.dart';
import '../../../core/widgets/polish.dart';

/// First launch: three short pages on what the app is, then choosing a world.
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
      (const _CreaturesArt(), l.intro2Title, l.intro2Body),
      (const _CafeArt(), l.intro3Title, l.intro3Body),
    ];
    final last = _page.round() == pages.length - 1;
    // Each page has its own colors; they blend while swiping.
    const tints = [
      [Color(0xFFBFE6D3), Color(0xFF8FD0B4), Color(0xFFA9CFF2)],
      [Color(0xFFFFE0A8), Color(0xFFFFB997), Color(0xFFB8E0A0)],
      [Color(0xFFE3D2FF), Color(0xFFF7B8CF), Color(0xFFFFD3A8)],
    ];
    final lo = _page.floor().clamp(0, tints.length - 1);
    final hi = (lo + 1).clamp(0, tints.length - 1);
    final k = (_page - lo).clamp(0.0, 1.0);
    final colors = [
      for (var j = 0; j < 3; j++) Color.lerp(tints[lo][j], tints[hi][j], k)!,
    ];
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
            Positioned.fill(child: CustomPaint(painter: _Blobs(_page))),
            SafeArea(
              child: Column(
                children: [
                  Align(
                    alignment: Alignment.centerRight,
                    child: AnimatedOpacity(
                      opacity: last ? 0 : 1,
                      duration: const Duration(milliseconds: 200),
                      child: TextButton(
                        onPressed: last ? null : _finish,
                        child: Text(l.introSkip),
                      ),
                    ),
                  ),
                  Expanded(
                    child: PageView.builder(
                      controller: _pages,
                      itemCount: pages.length,
                      onPageChanged: (_) => HapticFeedback.selectionClick(),
                      itemBuilder: (context, i) {
                        final (art, title, body) = pages[i];
                        // Parallax: the art drifts slower than the text.
                        final offset = (_page - i).clamp(-1.0, 1.0);
                        return Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 28),
                          child: Column(
                            children: [
                              Expanded(
                                flex: 5,
                                child: Transform.translate(
                                  offset: Offset(offset * 60, 0),
                                  child: Opacity(
                                    opacity: (1 - offset.abs()).clamp(0.0, 1.0),
                                    child: Center(child: art),
                                  ),
                                ),
                              ),
                              Text(
                                title,
                                textAlign: TextAlign.center,
                                style: Theme.of(context)
                                    .textTheme
                                    .headlineMedium
                                    ?.copyWith(
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.ink,
                                    ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                body,
                                textAlign: TextAlign.center,
                                style: Theme.of(context).textTheme.bodyLarge
                                    ?.copyWith(
                                      color: AppColors.ink.withValues(
                                        alpha: 0.75,
                                      ),
                                      height: 1.45,
                                    ),
                              ),
                              const Spacer(),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                  _Dots(count: pages.length, page: _page),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
                    child: PressableScale(
                      child: SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: FilledButton(
                          style: FilledButton.styleFrom(
                            shape: const StadiumBorder(),
                            textStyle: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          onPressed: last
                              ? _finish
                              : () => _pages.nextPage(
                                  duration: const Duration(milliseconds: 420),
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
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Soft white circles that drift with the pages.
class _Blobs extends CustomPainter {
  _Blobs(this.page);
  final double page;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = Colors.white.withValues(alpha: 0.22);
    final w = size.width, h = size.height;
    canvas.drawCircle(Offset(w * 0.15 - page * 40, h * 0.12), w * 0.28, p);
    canvas.drawCircle(Offset(w * 0.95 - page * 25, h * 0.38), w * 0.22, p);
    canvas.drawCircle(Offset(w * 0.3 + page * 30, h * 0.92), w * 0.35, p);
  }

  @override
  bool shouldRepaint(_Blobs old) => old.page != page;
}

class _Dots extends StatelessWidget {
  const _Dots({required this.count, required this.page});
  final int count;
  final double page;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < count; i++)
          () {
            final near = (1 - (page - i).abs()).clamp(0.0, 1.0);
            return Container(
              width: 8 + 16 * near,
              height: 8,
              margin: const EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                color: Color.lerp(
                  Colors.white.withValues(alpha: 0.7),
                  AppColors.ink,
                  near,
                ),
                borderRadius: BorderRadius.circular(4),
              ),
            );
          }(),
      ],
    ),
  );
}

/// Grows in with a little overshoot, then bobs gently.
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
    duration: const Duration(milliseconds: 900),
  );
  late final AnimationController _loop = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: 2200 + widget.delay),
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
      final s = Curves.elasticOut.transform(_in.value);
      final y = math.sin(_loop.value * math.pi) * widget.amplitude;
      return Transform.translate(
        offset: Offset(0, -y),
        child: Transform.scale(
          scale: 0.2 + 0.8 * s,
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
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: AppColors.sage.withValues(alpha: 0.35),
            blurRadius: 40,
            offset: const Offset(0, 16),
          ),
        ],
      ),
      child: Image.asset('assets/branding/logo.png', width: 220, height: 220),
    ),
  );
}

class _CreaturesArt extends StatelessWidget {
  const _CreaturesArt();

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 300,
    height: 240,
    child: Stack(
      children: [
        Positioned(
          left: 0,
          right: 0,
          bottom: 10,
          child: Container(
            height: 60,
            decoration: BoxDecoration(
              color: AppColors.sageLight.withValues(alpha: 0.5),
              borderRadius: const BorderRadius.all(Radius.elliptical(150, 30)),
            ),
          ),
        ),
        const Positioned(
          left: 10,
          bottom: 30,
          child: _Bob(
            delay: 0,
            child: _Sprite('assets/worlds/zoo/giraffe.png', 110),
          ),
        ),
        const Positioned(
          left: 110,
          bottom: 26,
          child: _Bob(
            delay: 180,
            child: _Sprite('assets/worlds/town/tree.png', 90),
          ),
        ),
        const Positioned(
          right: 8,
          bottom: 30,
          child: _Bob(
            delay: 360,
            child: _Sprite('assets/worlds/zoo/panda.png', 100),
          ),
        ),
        const Positioned(
          left: 120,
          top: 0,
          child: _Bob(
            delay: 540,
            amplitude: 10,
            child: _Sprite('assets/worlds/zoo/ambient/butterfly.png', 48),
          ),
        ),
      ],
    ),
  );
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
    child: ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: Image.asset(
        'assets/cafe/room.png',
        width: 320,
        errorBuilder: (_, _, _) => const SizedBox(),
      ),
    ),
  );
}
