import 'package:material_ui/material_ui.dart';

import '../../../core/l10n_x.dart';
import '../application/timer_controller.dart';

Future<void> showSessionResultSheet(
  BuildContext context,
  SessionEvent event, {
  required VoidCallback onStartNext,
}) {
  final l = context.l10n;
  final (String emoji, String title, List<String> lines, String next) =
      switch (event) {
    FocusCompleted(:final reward) => (
        '🎉',
        l.sessionDoneTitle,
        [
          l.rewardMinutes(reward.minutes),
          l.rewardCoins(reward.coins),
          for (final lv in reward.newLevels)
            l.newLevelUnlocked(lv.name.of(context.lang)),
          if (reward.revivedCount > 0) l.revived,
          l.randomDoneMessage(),
        ],
        l.startBreak,
      ),
    BreakCompleted() => ('☀️', l.breakDoneTitle, [l.breakDoneBody], l.startFocus),
    SessionAbandoned(:final reason, :final wilted) => (
        wilted ? '🥀' : '🌱',
        reason == AbandonReason.pauseTooLong
            ? l.pauseTooLongTitle
            : (wilted ? l.wiltedTitle : l.notWiltedTitle),
        [l.randomWiltMessage()],
        l.startFocus,
      ),
  };

  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    showDragHandle: true,
    builder: (ctx) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ExcludeSemantics(child: Text(emoji, style: const TextStyle(fontSize: 56))),
            const SizedBox(height: 8),
            Text(title,
                style: Theme.of(ctx).textTheme.headlineSmall,
                textAlign: TextAlign.center),
            const SizedBox(height: 12),
            for (final line in lines)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Text(line,
                    textAlign: TextAlign.center,
                    style: Theme.of(ctx).textTheme.bodyLarge),
              ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                      onPressed: () => Navigator.pop(ctx), child: Text(l.ok)),
                ),
                ...[
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      onPressed: () {
                        Navigator.pop(ctx);
                        onStartNext();
                      },
                      child: Text(next),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    ),
  );
}
