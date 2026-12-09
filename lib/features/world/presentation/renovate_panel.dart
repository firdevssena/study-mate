import 'package:material_ui/material_ui.dart';

import '../../../core/l10n_x.dart';
import '../../progress/application/progress_service.dart';
import '../domain/world_scene.dart';
import 'world_scene_view.dart' show sceneFromSnapshot;

/// The bottom panel while arranging a world: what to do next, every item of
/// the world (unlocked ones can be picked, locked ones open their unlock
/// sheet), and Reset / Done.
class RenovatePanel extends StatelessWidget {
  const RenovatePanel({
    super.key,
    required this.snapshot,
    required this.picked,
    required this.onPick,
    required this.onLocked,
    required this.onReset,
    required this.onDone,
  });

  final ProgressSnapshot snapshot;
  final String? picked;
  final ValueChanged<String> onPick;
  final ValueChanged<PlotView> onLocked;
  final VoidCallback onReset, onDone;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = Theme.of(context);
    final cs = t.colorScheme;
    final plots = sceneFromSnapshot(snapshot).plots;
    final pickedLevel = picked == null ? null : snapshot.theme.levelById(picked!);
    final hint = pickedLevel == null
        ? l.renovatePick
        : l.renovatePlace(pickedLevel.name.of(context.lang));
    // Unlocked first, then the rest by price.
    final sorted = [
      ...plots.where((p) => p.status != PlotStatus.locked),
      ...plots.where((p) => p.status == PlotStatus.locked),
    ];

    return Container(
      padding: EdgeInsets.fromLTRB(0, 12, 0, 12 + MediaQuery.paddingOf(context).bottom),
      decoration: BoxDecoration(
        color: cs.surface.withValues(alpha: 0.96),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 16)],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    hint,
                    style: t.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
                TextButton(onPressed: onReset, child: Text(l.renovateReset)),
                const SizedBox(width: 4),
                FilledButton(onPressed: onDone, child: Text(l.renovateDone)),
              ],
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 92,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: sorted.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (_, i) {
                final p = sorted[i];
                final locked = p.status == PlotStatus.locked;
                final on = p.level.id == picked;
                return GestureDetector(
                  onTap: () => locked ? onLocked(p) : onPick(p.level.id),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    width: 76,
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: on ? cs.primaryContainer : cs.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: on ? cs.primary : Colors.transparent, width: 2),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Opacity(
                          opacity: locked ? 0.4 : 1,
                          child: Text(p.level.emoji, style: const TextStyle(fontSize: 28)),
                        ),
                        const SizedBox(height: 4),
                        if (locked)
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.lock, size: 12, color: cs.outline),
                              const SizedBox(width: 2),
                              Text('${p.level.coinPrice}', style: t.textTheme.labelSmall),
                            ],
                          )
                        else
                          Text(
                            p.level.name.of(context.lang),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: t.textTheme.labelSmall,
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
