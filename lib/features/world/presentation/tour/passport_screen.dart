import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n_x.dart';
import '../../../progress/application/progress_service.dart';
import '../../domain/tour.dart';
import '../../domain/world_scene.dart';
import '../world_scene_view.dart';
import 'city_info.dart';

/// Stamps of every visited city with the first visit date and the minutes
/// studied there; empty pages for the rest of the tour.
class PassportScreen extends ConsumerWidget {
  const PassportScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final snap = ref.watch(worldSnapshotProvider('countries')).value;
    return Scaffold(
      backgroundColor: const Color(0xFFF6EBD2),
      appBar: AppBar(title: Text(l.passport), backgroundColor: const Color(0xFF2F4A6B), foregroundColor: Colors.white),
      body: snap == null
          ? Center(child: Text(l.loading))
          : Builder(builder: (context) {
              final scene = sceneFromSnapshot(snap);
              final visits = TourRules.firstVisits(scene);
              return ListView(
                padding: const EdgeInsets.all(16) + EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom),
                children: [
                  Text(l.passportHint, style: Theme.of(context).textTheme.bodyMedium),
                  const SizedBox(height: 12),
                  GridView.count(
                    crossAxisCount: MediaQuery.sizeOf(context).width > 600 ? 4 : 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 0.78,
                    children: [
                      for (final p in scene.plots)
                        _StampCard(
                          plot: p,
                          visited: visits[p.level.id],
                          minutes: snap.levelMinutes[p.level.id] ?? 0,
                        ),
                    ],
                  ),
                ],
              );
            }),
    );
  }
}

class _StampCard extends StatelessWidget {
  const _StampCard({required this.plot, required this.visited, required this.minutes});
  final PlotView plot;
  final DateTime? visited;
  final int minutes;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final name = plot.level.name.of(context.lang);
    final date = visited == null ? null : DateFormat.yMMMd(context.lang).format(visited!);
    return Semantics(
      button: visited != null,
      label: '$name, ${date == null ? l.notVisitedYet : l.visitedOn(date)}',
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: visited == null ? null : () => context.push('/city/${plot.level.id}'),
        child: Ink(
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.55),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0x22000000)),
          ),
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              children: [
                Expanded(
                  child: ExcludeSemantics(
                    child: Transform.rotate(
                      angle: (plot.level.order.isEven ? -1 : 1) * 0.12,
                      child: CustomPaint(
                        size: Size.infinite,
                        painter: StampPainter(
                          shape: TourRules.stampFor(plot.level),
                          ink: CityInfo.ink(plot.level.order),
                          icon: visited == null ? '?' : plot.level.emoji,
                          name: name,
                          date: date,
                          faded: visited == null,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(date == null ? l.notVisitedYet : l.visitedOn(date),
                    style: Theme.of(context).textTheme.bodySmall, textAlign: TextAlign.center),
                if (minutes > 0)
                  Text(l.minutesInCity(minutes),
                      style: Theme.of(context).textTheme.bodySmall, textAlign: TextAlign.center),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
