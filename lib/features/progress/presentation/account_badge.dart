import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/ads.dart';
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
            if (coins != null && Ads.supported && ref.watch(coinAdReadyProvider).value == true)
              Padding(
                padding: const EdgeInsets.only(right: 6),
                child: Tooltip(
                  message: l.coinAdTitle,
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: () => _offerCoinAd(context, ref),
                    child: const _VideoDot(),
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

/// True when a video may be watched for coins (once every 3 hours).
final coinAdReadyProvider = FutureProvider.autoDispose<bool>((ref) async {
  ref.watch(progressProvider);
  final next = await ref.read(progressServiceProvider).nextAdReward();
  if (next == null) return true;
  // Show the button again by itself once the wait is over.
  final timer = Timer(next.difference(DateTime.now()), ref.invalidateSelf);
  ref.onDispose(timer.cancel);
  return false;
});

Future<void> _offerCoinAd(BuildContext context, WidgetRef ref) async {
  final l = context.l10n;
  unawaited(Ads.prepare());
  final watch = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      icon: const Text('🪙', style: TextStyle(fontSize: 36)),
      title: Text(l.coinAdTitle),
      content: Text(l.coinAdBody(ProgressService.adCoins), textAlign: TextAlign.center),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l.charCancel)),
        FilledButton.icon(
          onPressed: () => Navigator.pop(ctx, true),
          icon: const Icon(Icons.play_arrow_rounded),
          label: Text(l.coinAdWatch),
        ),
      ],
    ),
  );
  if (watch != true || !context.mounted) return;
  final messenger = ScaffoldMessenger.of(context);
  if (!await Ads.showRewarded()) {
    messenger.showSnackBar(SnackBar(content: Text(l.adNotReady)));
    return;
  }
  if (await ref.read(progressServiceProvider).awardAdCoins()) {
    messenger.showSnackBar(SnackBar(content: Text(l.coinAdDone(ProgressService.adCoins))));
  }
  ref.invalidate(coinAdReadyProvider);
}

/// Beside the coins: a small video-screen tag with "+25", read at a glance
/// as "watch a video, get coins".
class _VideoDot extends StatelessWidget {
  const _VideoDot();

  @override
  Widget build(BuildContext context) => Container(
        height: 24,
        padding: const EdgeInsets.fromLTRB(5, 0, 7, 0),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(7),
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFF5A52), Color(0xFFD9262B)],
          ),
          boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 3, offset: Offset(0, 1))],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.smart_display_rounded, size: 16, color: Colors.white),
            const SizedBox(width: 3),
            Text(
              '+${ProgressService.adCoins}',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w800,
                height: 1,
              ),
            ),
          ],
        ),
      );
}
