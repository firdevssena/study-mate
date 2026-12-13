import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n_x.dart';
import '../../../progress/application/progress_service.dart';
import '../../domain/passport.dart';
import '../../domain/tour.dart';
import '../../domain/world_scene.dart';
import '../world_scene_view.dart';
import 'city_info.dart';
import 'special_stamps.dart';
import '../../../rooms/data/flight_log.dart';
import '../../../rooms/domain/room.dart';

const _cover = Color(0xFF243B5A);
const _gold = Color(0xFFE2C275);
const _paper = Color(0xFFF6EBD2);

/// The traveller's passport: totals on the cover, a stamp for every city
/// visited, and special stamps earned by the way they travel.
class PassportScreen extends ConsumerWidget {
  const PassportScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final snap = ref.watch(worldSnapshotProvider('countries')).value;
    return Scaffold(
      backgroundColor: _paper,
      appBar: AppBar(
        title: Text(l.passport),
        backgroundColor: _cover,
        foregroundColor: Colors.white,
      ),
      body: snap == null
          ? Center(child: Text(l.loading))
          : Builder(
              builder: (context) {
                final scene = sceneFromSnapshot(snap);
                final history = [
                  for (final h in scene.history) (levelId: h.levelId, at: h.at),
                ];
                final visits = TourRules.firstVisits(scene);
                final landed = FlightLog.firstLandings(
                  ref.watch(flightLogProvider),
                );
                final totals = PassportRules.totals(scene.theme, history);
                final special = PassportRules.earned(
                  scene.theme,
                  history,
                  utcOffsetAt: SpecialStampInfo.offsetAt,
                );
                final columns = MediaQuery.sizeOf(context).width > 600 ? 4 : 2;
                final text = Theme.of(context).textTheme;
                final ink = text.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF3B3326),
                );
                return ListView(
                  padding:
                      const EdgeInsets.all(16) +
                      EdgeInsets.only(
                        bottom: MediaQuery.paddingOf(context).bottom,
                      ),
                  children: [
                    _Cover(
                      totals: totals,
                      cityCount: scene.theme.levels.length,
                    ),
                    const SizedBox(height: 20),
                    Text(l.passportCityStamps, style: ink),
                    const SizedBox(height: 4),
                    Text(l.passportHint, style: text.bodyMedium),
                    const SizedBox(height: 12),
                    _grid(columns, [
                      for (final p in scene.plots)
                        _StampCard(
                          plot: p,
                          visited: visits[p.level.id],
                          minutes: snap.levelMinutes[p.level.id] ?? 0,
                        ),
                    ]),
                    const SizedBox(height: 24),
                    Text(
                      '${l.passportSpecialStamps}  ·  ${special.length}/${SpecialStamp.values.length}',
                      style: ink,
                    ),
                    const SizedBox(height: 4),
                    Text(l.passportSpecialHint, style: text.bodyMedium),
                    const SizedBox(height: 12),
                    _grid(columns + 1, [
                      for (final s in SpecialStamp.values)
                        _SpecialCard(stamp: s, earned: special[s]),
                    ], aspect: 0.82),
                    const SizedBox(height: 24),
                    Text(
                      '${l.passportGroupStamps}  ·  ${landed.length}/${airports.length}',
                      style: ink,
                    ),
                    const SizedBox(height: 4),
                    Text(l.passportGroupHint, style: text.bodyMedium),
                    const SizedBox(height: 12),
                    _grid(columns + 1, [
                      for (final (i, a) in airports.indexed)
                        _GroupStamp(airport: a, index: i, landed: landed[a.id]),
                    ], aspect: 0.82),
                  ],
                );
              },
            ),
    );
  }

  static Widget _grid(
    int columns,
    List<Widget> children, {
    double aspect = 0.78,
  }) => GridView.count(
    crossAxisCount: columns,
    shrinkWrap: true,
    physics: const NeverScrollableScrollPhysics(),
    mainAxisSpacing: 12,
    crossAxisSpacing: 12,
    childAspectRatio: aspect,
    children: children,
  );
}

class _Cover extends StatelessWidget {
  const _Cover({required this.totals, required this.cityCount});
  final ({int flights, double km, int cities, int continents}) totals;
  final int cityCount;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final km = NumberFormat.decimalPattern(context.lang)
        .format(totals.km.round());
    Widget stat(String label, String value) => Expanded(
      child: Column(
        children: [
          FittedBox(
            child: Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.8),
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 18),
      decoration: BoxDecoration(
        color: _cover,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _gold.withValues(alpha: 0.6), width: 1.5),
        boxShadow: const [
          BoxShadow(
            color: Color(0x33000000),
            blurRadius: 12,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          ExcludeSemantics(
            child: Text(
              '🌐  ${l.passport.toUpperCase()}',
              style: const TextStyle(
                color: _gold,
                fontSize: 18,
                fontWeight: FontWeight.w800,
                letterSpacing: 4,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              stat(l.statFlights, '${totals.flights}'),
              stat(l.statDistance, l.kmShort(km)),
              stat(l.statCities, '${totals.cities}/$cityCount'),
              stat(
                l.statContinents,
                '${totals.continents}/${PassportRules.continents.length}',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StampCard extends StatelessWidget {
  const _StampCard({
    required this.plot,
    required this.visited,
    required this.minutes,
  });
  final PlotView plot;
  final DateTime? visited;
  final int minutes;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final name = plot.level.name.of(context.lang);
    final date = visited == null
        ? null
        : DateFormat.yMMMd(context.lang).format(visited!);
    return Semantics(
      button: visited != null,
      label: '$name, ${date == null ? l.notVisitedYet : l.visitedOn(date)}',
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: visited == null
            ? null
            : () => context.push('/city/${plot.level.id}'),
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
                          ink: CityInfo.inkFor(plot.level.id, plot.level.order),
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
                Text(
                  date == null ? l.notVisitedYet : l.visitedOn(date),
                  style: Theme.of(context).textTheme.bodySmall,
                  textAlign: TextAlign.center,
                ),
                if (minutes > 0)
                  Text(
                    l.minutesInCity(minutes),
                    style: Theme.of(context).textTheme.bodySmall,
                    textAlign: TextAlign.center,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SpecialCard extends StatelessWidget {
  const _SpecialCard({required this.stamp, required this.earned});
  final SpecialStamp stamp;
  final DateTime? earned;

  StampPainter _painter(BuildContext context, {String? date}) => StampPainter(
    shape: SpecialStampInfo.shape(stamp),
    ink: SpecialStampInfo.ink(stamp),
    icon: earned == null ? '?' : PassportRules.emoji(stamp),
    name: SpecialStampInfo.name(context.l10n, stamp),
    date: date,
    faded: earned == null,
  );

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final name = SpecialStampInfo.name(l, stamp);
    final date = earned == null
        ? null
        : DateFormat.yMMMd(context.lang).format(earned!);
    return Semantics(
      button: true,
      label: '$name, ${date == null ? l.stampLocked : l.stampEarnedOn(date)}',
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => showModalBottomSheet<void>(
          context: context,
          useRootNavigator: true,
          showDragHandle: true,
          backgroundColor: _paper,
          builder: (ctx) => SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ExcludeSemantics(
                    child: SizedBox.square(
                      dimension: 170,
                      child: Transform.rotate(
                        angle: -0.08,
                        child: CustomPaint(painter: _painter(ctx, date: date)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    name,
                    style: Theme.of(ctx).textTheme.titleLarge
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    SpecialStampInfo.how(l, stamp),
                    textAlign: TextAlign.center,
                    style: Theme.of(ctx).textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    date == null ? l.stampLocked : l.stampEarnedOn(date),
                    style: Theme.of(ctx).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ),
        ),
        child: Ink(
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: earned == null ? 0.3 : 0.6),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0x22000000)),
          ),
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
              children: [
                Expanded(
                  child: ExcludeSemantics(
                    child: Transform.rotate(
                      angle: (stamp.index.isEven ? -1 : 1) * 0.1,
                      child: CustomPaint(
                        size: Size.infinite,
                        painter: _painter(context),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.labelSmall,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A stamp for a city reached on a group flight.
class _GroupStamp extends StatelessWidget {
  const _GroupStamp({
    required this.airport,
    required this.index,
    required this.landed,
  });
  final Airport airport;
  final int index;
  final DateTime? landed;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final name = airport.name(context.lang);
    final date = landed == null
        ? null
        : DateFormat.yMMMd(context.lang).format(landed!);
    return Semantics(
      label: '$name, ${date == null ? l.notVisitedYet : l.visitedOn(date)}',
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.55),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0x22000000)),
        ),
        child: Column(
          children: [
            Expanded(
              child: ExcludeSemantics(
                child: Transform.rotate(
                  angle: (index.isEven ? -1 : 1) * 0.1,
                  child: CustomPaint(
                    size: Size.infinite,
                    painter: StampPainter(
                      shape:
                          StampShape.values[index % StampShape.values.length],
                      ink: CityInfo.ink(index),
                      icon: landed == null ? '?' : airport.emoji,
                      name: name,
                      date: date,
                      faded: landed == null,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              name,
              style: Theme.of(context).textTheme.bodySmall,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
