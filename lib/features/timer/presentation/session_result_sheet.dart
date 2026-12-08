import 'package:material_ui/material_ui.dart';

import '../../../core/app_theme.dart';
import '../../../core/l10n_x.dart';
import '../../../core/widgets/polish.dart';
import '../application/timer_controller.dart';

Future<void> showSessionResultSheet(
  BuildContext context,
  SessionEvent event, {
  required VoidCallback onStartNext,
}) {
  final l = context.l10n;
  final (String emoji, String title, String next) = switch (event) {
    FocusCompleted() => ('🎉', l.sessionDoneTitle, l.startBreak),
    BreakCompleted() => ('☀️', l.breakDoneTitle, l.startFocus),
    SessionAbandoned(:final reason, :final wilted) => (
      wilted ? '🥀' : '⏸️',
      switch (reason) {
        AbandonReason.pauseTooLong => l.pauseTooLongTitle,
        AbandonReason.leftApp => l.strictFailedTitle,
        _ => wilted ? l.wiltedTitle : l.notWiltedTitle,
      },
      l.startFocus,
    ),
  };
  final message = switch (event) {
    FocusCompleted() => l.randomDoneMessage(),
    BreakCompleted() => l.breakDoneBody,
    SessionAbandoned(reason: AbandonReason.leftApp) => l.strictFailedBody,
    SessionAbandoned() => l.randomWiltMessage(),
  };
  final win = event is FocusCompleted;

  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (ctx) {
      final t = Theme.of(ctx).textTheme;
      return Stack(
        children: [
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _PopIn(
                    child: ExcludeSemantics(
                      child: Container(
                        width: 96,
                        height: 96,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: (win ? AppColors.sage : AppColors.terracotta)
                              .withValues(alpha: 0.12),
                        ),
                        child: Text(
                          emoji,
                          style: const TextStyle(fontSize: 52),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    title,
                    style: t.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  if (event case FocusCompleted(:final reward)) ...[
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        Expanded(
                          child: _RewardTile(
                            icon: Icon(
                              Icons.timer_outlined,
                              color: AppColors.sage,
                              size: 26,
                            ),
                            value: reward.minutes,
                            format: (v) => '+${l.minutesShort(v)}',
                            semantics: l.rewardMinutes(reward.minutes),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _RewardTile(
                            icon: const CoinIcon(size: 26),
                            value: reward.coins,
                            format: (v) => '+${l.coins(v)}',
                            semantics: l.rewardCoins(reward.coins),
                          ),
                        ),
                      ],
                    ),
                    for (final lv in reward.newLevels)
                      Padding(
                        padding: const EdgeInsets.only(top: 10),
                        child: _Banner(
                          icon: '🔓',
                          text: l.newLevelUnlocked(lv.name.of(ctx.lang)),
                        ),
                      ),
                    if (reward.revivedCount > 0)
                      Padding(
                        padding: const EdgeInsets.only(top: 10),
                        child: _Banner(icon: '🌿', text: l.revived),
                      ),
                  ],
                  const SizedBox(height: 16),
                  Text(
                    message,
                    textAlign: TextAlign.center,
                    style: t.bodyLarge?.copyWith(
                      fontStyle: FontStyle.italic,
                      color: t.bodyLarge?.color?.withValues(alpha: 0.75),
                    ),
                  ),
                  const SizedBox(height: 22),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size.fromHeight(50),
                            shape: const StadiumBorder(),
                          ),
                          onPressed: () => Navigator.pop(ctx),
                          child: Text(l.ok),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: PressableScale(
                          child: FilledButton(
                            style: FilledButton.styleFrom(
                              minimumSize: const Size.fromHeight(50),
                              shape: const StadiumBorder(),
                            ),
                            onPressed: () {
                              Navigator.pop(ctx);
                              onStartNext();
                            },
                            child: Text(next),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          if (win) const Positioned.fill(child: ConfettiBurst()),
        ],
      );
    },
  );
}

/// Scales in with a little overshoot.
class _PopIn extends StatelessWidget {
  const _PopIn({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: reduceMotion(context) ? 1 : 0.3, end: 1),
    duration: const Duration(milliseconds: 700),
    curve: Curves.elasticOut,
    builder: (context, v, child) => Transform.scale(scale: v, child: child),
    child: child,
  );
}

class _RewardTile extends StatelessWidget {
  const _RewardTile({
    required this.icon,
    required this.value,
    required this.format,
    required this.semantics,
  });
  final Widget icon;
  final int value;
  final String Function(int) format;
  final String semantics;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Semantics(
      label: semantics,
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
        decoration: BoxDecoration(
          color: cs.primary.withValues(alpha: 0.07),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: cs.primary.withValues(alpha: 0.12)),
        ),
        child: Column(
          children: [
            icon,
            const SizedBox(height: 6),
            CountUp(
              value: value,
              format: format,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner({required this.icon, required this.text});
  final String icon, text;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
    decoration: BoxDecoration(
      color: AppColors.terracotta.withValues(alpha: 0.1),
      borderRadius: BorderRadius.circular(14),
    ),
    child: Row(
      children: [
        Text(icon, style: const TextStyle(fontSize: 18)),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
      ],
    ),
  );
}
