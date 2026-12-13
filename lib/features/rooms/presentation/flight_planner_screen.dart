import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../avatar/application/character_controller.dart';
import '../../../core/l10n_x.dart';
import '../../social/presentation/social_widgets.dart';
import '../../world/application/tour_map_provider.dart';
import '../../world/domain/tour_map.dart';
import '../data/room_service.dart';
import '../domain/room.dart';
import 'route_map.dart';

/// Pick where the group flies from and to; the duration follows the distance.
class FlightPlannerScreen extends ConsumerStatefulWidget {
  const FlightPlannerScreen({super.key});

  @override
  ConsumerState<FlightPlannerScreen> createState() =>
      _FlightPlannerScreenState();
}

class _FlightPlannerScreenState extends ConsumerState<FlightPlannerScreen> {
  String _from = 'istanbul', _to = 'paris';

  Future<void> _create() async {
    final name = await roomNickname(context, ref);
    if (name == null || !mounted) return;
    final room = await ref
        .read(roomServiceProvider)
        .createFlight(
          nickname: name,
          avatar: ref.read(myAvatarProvider),
          fromId: _from,
          toId: _to,
        );
    if (mounted) context.pushReplacement('/room/${room.code}');
  }

  Future<void> _pick(bool from) async {
    final lang = context.lang;
    final picked = await showModalBottomSheet<String>(
      context: context,
      useRootNavigator: true,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.6,
        builder: (ctx, scroll) => ListView(
          controller: scroll,
          children: [
            for (final a in airports)
              if (a.id != (from ? _to : _from))
                ListTile(
                  leading: Text(a.emoji, style: const TextStyle(fontSize: 26)),
                  title: Text(a.name(lang)),
                  subtitle: Text(
                    '${RoomRules.distance(a, airportById(from ? _to : _from)!).round()} km',
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _MinutesPill(
                        RoomRules.flightMinutes(
                          RoomRules.distance(
                            a,
                            airportById(from ? _to : _from)!,
                          ),
                        ),
                      ),
                      if (a.id == (from ? _from : _to))
                        const Padding(
                          padding: EdgeInsets.only(left: 6),
                          child: Icon(Icons.check),
                        ),
                    ],
                  ),
                  onTap: () => Navigator.pop(ctx, a.id),
                ),
          ],
        ),
      ),
    );
    if (picked != null) setState(() => from ? _from = picked : _to = picked);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final lang = context.lang;
    final t = Theme.of(context);
    final a = airportById(_from)!, b = airportById(_to)!;
    final km = RoomRules.distance(a, b);
    final minutes = RoomRules.flightMinutes(km);
    final legs = RoomRules.flightPlan(minutes).where((s) => s.focus).length;
    final map = ref.watch(tourMapProvider).value ?? const TourMap();

    Widget city(String label, Airport x, bool from) => Expanded(
      child: Card(
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => _pick(from),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: t.textTheme.labelMedium),
                const SizedBox(height: 4),
                Text(
                  '${x.emoji} ${x.name(lang)}',
                  style: t.textTheme.titleMedium,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      ),
    );

    return Scaffold(
      appBar: AppBar(title: Text(l.flightCardTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          RouteMap(map: map, from: a, to: b, progress: 0),
          const SizedBox(height: 14),
          Row(
            children: [
              city(l.planFrom, a, true),
              IconButton(
                icon: const Icon(Icons.swap_horiz),
                onPressed: () => setState(() {
                  final f = _from;
                  _from = _to;
                  _to = f;
                }),
              ),
              city(l.planTo, b, false),
            ],
          ),
          const SizedBox(height: 14),
          Center(
            child: Text(
              l.planSummary(km.round().toString(), minutes),
              style: t.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          if (legs > 1)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Center(
                child: Text(l.planLegs(legs), style: t.textTheme.bodyMedium),
              ),
            ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: _create,
            icon: const Icon(Icons.flight_takeoff),
            label: Text(l.createFlight),
          ),
        ],
      ),
    );
  }
}

/// "45 dk" in a soft pill, coloured from short (green) to long (blue).
class _MinutesPill extends StatelessWidget {
  const _MinutesPill(this.minutes);
  final int minutes;

  @override
  Widget build(BuildContext context) {
    final k =
        ((minutes - RoomRules.minFlight) /
                (RoomRules.maxFlight - RoomRules.minFlight))
            .clamp(0.0, 1.0);
    final bg = Color.lerp(const Color(0xFFDCEBD5), const Color(0xFFCFE0EC), k)!;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        context.l10n.minutesShort(minutes),
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
          fontWeight: FontWeight.w700,
          color: const Color(0xFF2E2A24),
        ),
      ),
    );
  }
}
