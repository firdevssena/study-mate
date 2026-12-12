import 'package:flutter/services.dart' show HapticFeedback;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/app_theme.dart';
import '../../../core/l10n_x.dart';
import '../../../core/widgets/polish.dart';
import '../../catalog/data/catalog_repository.dart';
import '../../settings/application/settings_controller.dart';

/// How each world's card looks: its colours and a hero picture.
const _looks = <String, (List<Color>, String)>{
  'countries': (
    [Color(0xFF7CC3F0), Color(0xFF3B7FC4)],
    'assets/worlds/countries/landmark_paris.png',
  ),
  'aquarium': (
    [Color(0xFF4FC1D9), Color(0xFF1E6F96)],
    'assets/worlds/aquarium/turtle.png',
  ),
  'space_station': (
    [Color(0xFF5A4C9C), Color(0xFF1B1638)],
    'assets/worlds/space_station/saturn.png',
  ),
  'town': (
    [Color(0xFFF2B880), Color(0xFFC9714A)],
    'assets/worlds/town/bakery.png',
  ),
  'zoo': (
    [Color(0xFFB7D96B), Color(0xFF5E9B3E)],
    'assets/worlds/zoo/giraffe.png',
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
    const brand = Color(0xFF3A6B50);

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
        look?.$1 ?? [AppColors.sage, AppColors.sage.withValues(alpha: 0.7)];
    final card = Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedScale(
          scale: selected ? 1 : 0.97,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            height: 124,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: colors,
              ),
              border: Border.all(
                color: selected ? Colors.white : Colors.transparent,
                width: 3,
              ),
              boxShadow: [
                BoxShadow(
                  color: colors.last.withValues(alpha: selected ? 0.55 : 0.25),
                  blurRadius: selected ? 22 : 12,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(21),
              child: Stack(
                children: [
                  // A soft light in the corner the picture sits in.
                  Positioned(
                    right: -40,
                    top: -40,
                    child: Container(
                      width: 180,
                      height: 180,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withValues(alpha: 0.14),
                      ),
                    ),
                  ),
                  Positioned(
                    right: 6,
                    top: 6,
                    bottom: 6,
                    width: 118,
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
                    padding: const EdgeInsets.fromLTRB(20, 16, 132, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            shadows: [
                              Shadow(color: Color(0x40000000), blurRadius: 6),
                            ],
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          description,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.9),
                            fontSize: 13,
                            height: 1.3,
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
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.check_rounded,
                          size: 20,
                          color: colors.last,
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
