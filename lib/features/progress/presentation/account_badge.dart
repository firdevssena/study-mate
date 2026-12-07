import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n_x.dart';
import '../../avatar/application/character_controller.dart';
import '../../avatar/presentation/character_view.dart';
import '../../social/presentation/leaderboard_screen.dart';
import '../application/progress_service.dart';

/// The top-right corner of the main screens: the coin balance and the
/// user's own character, which opens the wardrobe.
class AccountBadge extends ConsumerWidget {
  const AccountBadge({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final coins = ref.watch(progressProvider).value?.coins;
    final c = ref.watch(characterProvider);
    final level = ref.watch(myLevelProvider);
    return Material(
      color: scheme.surface.withValues(alpha: 0.92),
      shape: const StadiumBorder(),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(3),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (coins != null)
              Semantics(
                label: l.coins(coins),
                excludeSemantics: true,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(10, 0, 8, 0),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('🪙', style: TextStyle(fontSize: 16)),
                      const SizedBox(width: 4),
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 300),
                        transitionBuilder: (child, a) => ScaleTransition(scale: a, child: child),
                        child: Text(
                          '$coins',
                          key: ValueKey(coins),
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            Tooltip(
              message: l.editCharacter,
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: () => context.push('/character'),
                child: Badge(
                  // Your level, on the corner of your face.
                  isLabelVisible: level != null,
                  label: Text('${level?.level ?? ''}'),
                  backgroundColor: scheme.tertiary,
                  textColor: scheme.onTertiary,
                  offset: const Offset(2, 30),
                  child: ClipOval(
                    child: ColoredBox(
                      color: scheme.primaryContainer,
                      child: CharacterPortrait(c, size: 38, headshot: true),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
