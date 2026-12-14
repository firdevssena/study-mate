import 'package:flutter/services.dart' show HapticFeedback;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/app_theme.dart';
import '../../../core/l10n_x.dart';
import '../../../core/widgets/polish.dart';
import '../../catalog/data/catalog_repository.dart';
import '../../settings/application/settings_controller.dart';

/// How each world's card looks: a soft pastel wash (light, deeper), an ink
/// colour for its text and accents, and a hero picture.
const _looks = <String, (List<Color>, String)>{
  'countries': (
    [Color(0xFFEAF3FB), Color(0xFFD3E5F5), Color(0xFF2E5F8A)],
    'assets/worlds/countries/landmark_london.png',
  ),
  'aquarium': (
    [Color(0xFFE6F6F5), Color(0xFFC9EAE8), Color(0xFF23706E)],
    'assets/worlds/aquarium/tropical.png',
  ),
  'space_station': (
    [Color(0xFFEEEBF8), Color(0xFFDAD4F0), Color(0xFF4B3F86)],
    'assets/worlds/space_station/module.png',
  ),
  'town': (
    [Color(0xFFFCF0E6), Color(0xFFF5DDCB), Color(0xFF9A5434)],
    'assets/worlds/town/house.png',
  ),
  'zoo': (
    [Color(0xFFEFF5E4), Color(0xFFDCEBC8), Color(0xFF4E7334)],
    'assets/worlds/zoo/panda.png',
  ),
};

class ThemePickerScreen extends ConsumerStatefulWidget {
  const ThemePickerScreen({super.key, required this.isOnboarding});
  final bool isOnboarding;

  @override
  ConsumerState<ThemePickerScreen> createState() => _ThemePickerScreenState();
}

class _ThemePickerScreenState extends ConsumerState<ThemePickerScreen> {
  String? _picked;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final catalog = ref.watch(catalogProvider);
    final current = ref.watch(settingsProvider).selectedThemeId;
    final picked = _picked ?? current;
    final text = Theme.of(context).textTheme;
    const brand = Color(0xFF1F5598);

    return Scaffold(
      appBar: widget.isOnboarding ? null : AppBar(title: Text(l.changeTheme)),
      body: SafeArea(
        child: catalog.when(
          loading: () => Center(child: Text(l.loading)),
          error: (_, _) => Center(child: Text(l.errorGeneric)),
          data: (c) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (widget.isOnboarding)
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 28, 24, 4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l.chooseThemeTitle,
                        style: text.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.3,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        l.chooseThemeBody,
                        style: text.bodyLarge?.copyWith(
                          color: Theme.of(context).colorScheme.onSurface
                              .withValues(alpha: 0.6),
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  children: [
                    for (final (i, t) in c.visibleThemes.indexed)
                      _WorldCard(
                        index: i,
                        name: t.name.of(context.lang),
                        description: t.description.of(context.lang),
                        emoji: t.emoji,
                        look: _looks[t.id],
                        selected: picked == t.id,
                        onTap: () {
                          HapticFeedback.selectionClick();
                          setState(() => _picked = t.id);
                        },
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                child: PressableScale(
                  child: SizedBox(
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
                      onPressed: picked == null
                          ? null
                          : () async {
                              await ref
                                  .read(settingsProvider.notifier)
                                  .selectTheme(picked);
                              if (!context.mounted) return;
                              widget.isOnboarding
                                  ? context.go('/focus')
                                  : context.pop();
                            },
                      child: Text(l.continueBtn),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One world: a coloured card with its hero picture peeking out.
class _WorldCard extends StatelessWidget {
  const _WorldCard({
    required this.index,
    required this.name,
    required this.description,
    required this.emoji,
    required this.look,
    required this.selected,
    required this.onTap,
  });
  final int index;
  final String name;
  final String description;
  final String emoji;
  final (List<Color>, String)? look;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors =
        look?.$1 ??
        [
          AppColors.sage.withValues(alpha: 0.15),
          AppColors.sage.withValues(alpha: 0.3),
          AppColors.sage,
        ];
    final ink = colors[2];
    final card = Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedScale(
          scale: selected ? 1 : 0.98,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            height: 128,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(26),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [colors[0], colors[1]],
              ),
              border: Border.all(
                color: selected ? ink.withValues(alpha: 0.85) : Colors.white,
                width: selected ? 2.5 : 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: ink.withValues(alpha: selected ? 0.22 : 0.08),
                  blurRadius: selected ? 24 : 14,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: Stack(
                children: [
                  // A soft white stage the picture stands on.
                  Positioned(
                    right: 14,
                    top: 12,
                    bottom: 12,
                    child: AspectRatio(
                      aspectRatio: 1,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            colors: [
                              Colors.white.withValues(alpha: 0.95),
                              Colors.white.withValues(alpha: 0.35),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    right: 14,
                    top: 16,
                    bottom: 16,
                    width: 104,
                    child: look == null
                        ? Center(
                            child: Text(
                              emoji,
                              style: const TextStyle(fontSize: 56),
                            ),
                          )
                        : Image.asset(
                            look!.$2,
                            fit: BoxFit.contain,
                            errorBuilder: (_, _, _) => Center(
                              child: Text(
                                emoji,
                                style: const TextStyle(fontSize: 56),
                              ),
                            ),
                          ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(22, 16, 136, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: ink,
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.2,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          description,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: const Color(0xFF3D4148)
                                .withValues(alpha: 0.75),
                            fontSize: 13,
                            height: 1.35,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Positioned(
                    right: 10,
                    top: 10,
                    child: AnimatedScale(
                      scale: selected ? 1 : 0,
                      duration: const Duration(milliseconds: 260),
                      curve: Curves.easeOutBack,
                      child: Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: ink,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.check_rounded,
                          size: 18,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: _Entrance(delay: index * 70, child: card),
    );
  }
}

/// Slides up and fades in once, a beat after the card above.
class _Entrance extends StatefulWidget {
  const _Entrance({required this.delay, required this.child});
  final int delay;
  final Widget child;

  @override
  State<_Entrance> createState() => _EntranceState();
}

class _EntranceState extends State<_Entrance>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_c.isAnimating || _c.isCompleted) return;
    if (reduceMotion(context)) {
      _c.value = 1;
      return;
    }
    Future<void>.delayed(Duration(milliseconds: widget.delay), () {
      if (mounted) _c.forward();
    });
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
        opacity: t,
        child: Transform.translate(
          offset: Offset(0, 24 * (1 - t)),
          child: child,
        ),
      );
    },
    child: widget.child,
  );
}
