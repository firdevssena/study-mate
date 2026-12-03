import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n_x.dart';
import '../../catalog/domain/catalog.dart';
import '../../progress/application/progress_service.dart';

class WorldScreen extends ConsumerWidget {
  const WorldScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final snap = ref.watch(progressProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(snap.value?.theme.name.of(context.lang) ?? l.tabWorld),
        actions: [
          TextButton.icon(
            onPressed: () => context.push('/themes'),
            icon: const Icon(Icons.swap_horiz),
            label: Text(l.changeTheme),
          ),
        ],
      ),
      body: snap.when(
        loading: () => Center(child: Text(l.loading)),
        error: (_, _) => Center(child: Text(l.errorGeneric)),
        data: (s) => s == null
            ? const SizedBox.shrink()
            : ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      Chip(label: Text('🪙 ${l.coins(s.coins)}')),
                      Chip(label: Text('⏱️ ${l.themeMinutes(s.themeMinutes)}')),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(l.myCollection,
                      style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 8),
                  _Collection(snapshot: s),
                  const SizedBox(height: 24),
                  Text(l.levels, style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 8),
                  for (final level in s.theme.levels)
                    _LevelTile(level: level, snapshot: s),
                ],
              ),
      ),
    );
  }
}

class _Collection extends StatelessWidget {
  const _Collection({required this.snapshot});
  final ProgressSnapshot snapshot;

  @override
  Widget build(BuildContext context) {
    if (snapshot.plants.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Text(context.l10n.emptyCollection, textAlign: TextAlign.center),
        ),
      );
    }
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final p in snapshot.plants)
              Opacity(
                opacity: p.wilted ? 0.35 : 1,
                child: Text(
                  p.wilted
                      ? '🥀'
                      : (snapshot.theme.levelById(p.levelId)?.emoji ?? '🌱'),
                  style: const TextStyle(fontSize: 32),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _LevelTile extends ConsumerWidget {
  const _LevelTile({required this.level, required this.snapshot});
  final Level level;
  final ProgressSnapshot snapshot;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final unlocked = snapshot.isUnlocked(level);
    final selected = snapshot.selectedLevel.id == level.id;
    final service = ref.read(progressServiceProvider);
    final name = level.name.of(context.lang);

    Widget trailing;
    if (selected) {
      trailing = Chip(label: Text(l.selected));
    } else if (unlocked) {
      trailing = OutlinedButton(
        onPressed: () => service.selectLevel(snapshot.theme.id, level.id),
        child: Text(l.select),
      );
    } else {
      trailing = FilledButton.tonal(
        onPressed: () async {
          final ok = await service.buyLevel(level);
          if (!context.mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
              content: Text(ok ? l.unlocked(name) : l.notEnoughCoins)));
        },
        child: Text(l.buyFor(level.coinPrice)),
      );
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: [
            Opacity(
              opacity: unlocked ? 1 : 0.4,
              child: Text(level.emoji, style: const TextStyle(fontSize: 36)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name,
                      style: const TextStyle(
                          fontWeight: FontWeight.w600, fontSize: 16)),
                  if (!unlocked) ...[
                    const SizedBox(height: 4),
                    Text(l.unlockWithTime(level.requiredMinutes),
                        style: Theme.of(context).textTheme.bodySmall),
                    const SizedBox(height: 6),
                    LinearProgressIndicator(
                      value: level.requiredMinutes == 0
                          ? 1
                          : (snapshot.themeMinutes / level.requiredMinutes)
                              .clamp(0, 1),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 12),
            trailing,
          ],
        ),
      ),
    );
  }
}
