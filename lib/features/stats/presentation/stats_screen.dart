import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n_x.dart';
import '../../../core/providers.dart';
import '../../progress/application/progress_service.dart';
import '../domain/stats.dart';

final statsProvider = FutureProvider<StudyStats>((ref) async {
  // Recompute whenever progress changes (a session was saved).
  await ref.watch(progressProvider.future);
  final rows = await ref.read(databaseProvider).completedFocusSessions();
  return StudyStats.compute(
    [for (final r in rows) CompletedFocus(endedAt: r.endedAt, minutes: r.creditedMinutes)],
    ref.read(clockProvider)(),
  );
});

class StatsScreen extends ConsumerWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final stats = ref.watch(statsProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l.tabStats)),
      body: stats.when(
        loading: () => Center(child: Text(l.loading)),
        error: (_, _) => Center(child: Text(l.errorGeneric)),
        data: (s) => ListView(
          // Room for the translucent tab bar drawn over the body.
          padding: const EdgeInsets.all(16) +
              EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom),
          children: [
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.25,
              children: [
                _Tile(l.statsToday, l.minutesShort(s.todayMinutes)),
                _Tile(l.statsWeek, l.minutesShort(s.weekMinutes)),
                _Tile(l.statsTotal, l.minutesShort(s.totalMinutes)),
                _Tile('🔥 ${l.statsStreak}', l.days(s.currentStreak)),
                _Tile(l.statsLongest, l.days(s.longestStreak)),
                _Tile(l.statsSessions, '${s.sessionCount}'),
              ],
            ),
            const SizedBox(height: 24),
            Text(l.last7Days, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            _WeekBars(values: s.last7Days),
          ],
        ),
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile(this.label, this.value);
  final String label, value;

  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(label, style: Theme.of(context).textTheme.bodyMedium),
              const SizedBox(height: 4),
              FittedBox(
                child: Text(value,
                    style: Theme.of(context)
                        .textTheme
                        .headlineSmall
                        ?.copyWith(fontWeight: FontWeight.w700)),
              ),
            ],
          ),
        ),
      );
}

class _WeekBars extends StatelessWidget {
  const _WeekBars({required this.values});
  final List<int> values;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final max = values.fold<int>(1, (a, b) => b > a ? b : a);
    final today = DateTime.now();
    final lang = context.lang;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: SizedBox(
          height: 160,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (var i = 0; i < values.length; i++)
                Expanded(
                  child: Semantics(
                    label: '${values[i]}',
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text('${values[i]}',
                            style: Theme.of(context).textTheme.labelSmall),
                        const SizedBox(height: 4),
                        Container(
                          height: 100 * values[i] / max + 2,
                          margin: const EdgeInsets.symmetric(horizontal: 6),
                          decoration: BoxDecoration(
                            color: i == values.length - 1
                                ? cs.primary
                                : cs.primary.withValues(alpha: 0.45),
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          _weekday(today.subtract(Duration(days: 6 - i)), lang),
                          style: Theme.of(context).textTheme.labelSmall,
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  static String _weekday(DateTime d, String lang) {
    const tr = ['Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt', 'Paz'];
    const en = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return (lang == 'tr' ? tr : en)[d.weekday - 1];
  }
}
