import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n_x.dart';
import '../../progress/application/progress_service.dart';
import '../../world/application/tour_map_provider.dart';
import '../../world/domain/tour_map.dart';
import '../data/flight_log.dart';
import '../data/room_service.dart';
import '../domain/room.dart';
import 'route_map.dart';

/// A shared room: a café table or a plane cabin. Everyone follows one clock
/// derived from the start time.
class RoomScreen extends ConsumerStatefulWidget {
  const RoomScreen({super.key, required this.code});
  final String code;

  @override
  ConsumerState<RoomScreen> createState() => _RoomScreenState();
}

class _RoomScreenState extends ConsumerState<RoomScreen> {
  Timer? _tick;
  bool _done = false, _leaving = false;

  @override
  void initState() {
    super.initState();
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  RoomService get _service => ref.read(roomServiceProvider);

  Future<void> _finish(Room room) async {
    if (_done) return;
    _done = true;
    final l = context.l10n;
    final minutes = RoomRules.focusMinutesOf(room.plan);
    final reward = await ref
        .read(progressServiceProvider)
        .recordCompletedFocus(
          sessionId:
              'room-${room.code}-${room.startedAt!.millisecondsSinceEpoch}',
          startedAt: room.startedAt!,
          endedAt: DateTime.now(),
          plannedSeconds: minutes * 60,
        );
    var firstStamp = false;
    if (room.kind == RoomKind.flight) {
      final log = ref.read(flightLogProvider.notifier);
      firstStamp = !ref.read(flightLogProvider).any((x) => x.toId == room.toId);
      await log.add(
        Landing(
          fromId: room.fromId!,
          toId: room.toId!,
          at: DateTime.now(),
          km: RoomRules.distance(room.from!, room.to!),
        ),
      );
    }
    await _service.leave(room.code);
    if (!mounted) return;
    final toPassport = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          room.kind == RoomKind.flight
              ? l.landedIn(room.to!.name(ctx.lang))
              : l.roomDoneTitle,
        ),
        content: Text(
          [
            l.roomDoneBody(reward.minutes, reward.coins),
            if (firstStamp)
              '${room.to!.emoji} ${l.newCityStamp(room.to!.name(ctx.lang))}',
          ].join('\n\n'),
        ),
        actions: [
          if (room.kind == RoomKind.flight)
            TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(l.passport),
            ),
          FilledButton(onPressed: () => Navigator.pop(ctx), child: Text(l.ok)),
        ],
      ),
    );
    if (!mounted) return;
    if (toPassport ?? false) {
      context.pushReplacement('/passport');
    } else {
      context.pop();
    }
  }

  Future<void> _leave(Room room) async {
    if (_leaving) return;
    final l = context.l10n;
    final now = DateTime.now();
    final running =
        room.startedAt != null &&
        !RoomRules.clock(room.plan, room.startedAt, now).finished;
    if (running) {
      final flight = room.kind == RoomKind.flight;
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(flight ? l.flightLeaveTitle : l.roomLeaveTitle),
          content: Text(flight ? l.flightLeaveBody : l.roomLeaveBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(flight ? '🪂 ${l.roomLeave}' : l.roomLeave),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(l.stay),
            ),
          ],
        ),
      );
      if (ok != true) return;
      _leaving = true;
      // Only the person who leaves pays: their own newest plant wilts.
      await ref
          .read(progressServiceProvider)
          .recordAbandoned(
            sessionId:
                'room-${room.code}-${room.startedAt!.millisecondsSinceEpoch}',
            phase: 'focus',
            startedAt: room.startedAt!,
            endedAt: now,
            plannedSeconds: RoomRules.focusMinutesOf(room.plan) * 60,
            penalize: true,
          );
    }
    _leaving = true;
    await _service.leave(room.code);
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final async = ref.watch(roomProvider(widget.code));
    final room = async.value;
    if (room == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    final now = DateTime.now();
    final clock = RoomRules.clock(room.plan, room.startedAt, now);
    if (clock.finished && room.me?.status != MemberStatus.left) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _finish(room));
    }
    final flight = room.kind == RoomKind.flight;
    final focusing = clock.segment?.focus ?? true;
    final title = flight
        ? '${room.from!.emoji} ${room.from!.name(context.lang)} → ${room.to!.emoji} ${room.to!.name(context.lang)}'
        : '☕ ${room.title ?? l.cafeCardTitle}';

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _leave(room);
      },
      child: Scaffold(
        backgroundColor: flight
            ? const Color(0xFFEAF2F6)
            : const Color(0xFFF5EBDD),
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          title: Text(title, overflow: TextOverflow.ellipsis),
          leading: IconButton(
            icon: const Icon(Icons.close),
            onPressed: () => _leave(room),
          ),
        ),
        body: SafeArea(
          top: false,
          child: Column(
            children: [
              _CodeChip(code: room.code, seatsLeft: room.seatsLeft),
              const SizedBox(height: 8),
              _ClockView(room: room, clock: clock, flight: flight),
              const SizedBox(height: 8),
              Expanded(
                child: flight
                    ? _Cabin(
                        room: room,
                        clock: clock,
                        map:
                            ref.watch(tourMapProvider).value ?? const TourMap(),
                      )
                    : _CafeTable(room: room, focusing: focusing),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                child: room.startedAt == null
                    ? (room.hostId == myId
                          ? SizedBox(
                              width: double.infinity,
                              child: FilledButton.icon(
                                onPressed: () => _service.start(room.code),
                                icon: Icon(
                                  flight
                                      ? Icons.flight_takeoff
                                      : Icons.play_arrow,
                                ),
                                label: Text(l.startTogether),
                              ),
                            )
                          : Text(l.waitingHost))
                    : _Reactions(
                        onReact: (e) {
                          HapticFeedback.selectionClick();
                          _service.react(room.code, e);
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CodeChip extends StatelessWidget {
  const _CodeChip({required this.code, required this.seatsLeft});
  final String code;
  final int seatsLeft;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Wrap(
      spacing: 8,
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        ActionChip(
          avatar: const Icon(Icons.copy, size: 16),
          label: Text(
            '${l.inviteCode}: $code',
            style: const TextStyle(
              letterSpacing: 1.2,
              fontWeight: FontWeight.w600,
            ),
          ),
          onPressed: () {
            Clipboard.setData(ClipboardData(text: code));
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(l.codeCopied)));
          },
        ),
        Text(
          l.seatsLeft(seatsLeft),
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}

class _ClockView extends StatelessWidget {
  const _ClockView({
    required this.room,
    required this.clock,
    required this.flight,
  });
  final Room room;
  final RoomClock clock;
  final bool flight;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = Theme.of(context);
    final seg = clock.segment;
    final s = clock.remaining.inSeconds;
    final mm = (s ~/ 60).toString().padLeft(2, '0'),
        ss = (s % 60).toString().padLeft(2, '0');
    final label = seg == null || seg.focus
        ? l.roomFocus
        : (flight ? l.roomLayover : l.roomBreak);
    final color = seg == null || seg.focus
        ? const Color(0xFF4A7559)
        : const Color(0xFFB8613A);
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Text(
          '$mm:$ss',
          style: t.textTheme.displayMedium?.copyWith(
            fontWeight: FontWeight.w700,
            color: const Color(0xFF2E2A24),
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: clock.progress,
              minHeight: 6,
              color: color,
              backgroundColor: color.withValues(alpha: 0.15),
            ),
          ),
        ),
      ],
    );
  }
}

/// Seats around a round café table, with lamps and cups.
class _CafeTable extends StatelessWidget {
  const _CafeTable({required this.room, required this.focusing});
  final Room room;
  final bool focusing;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final size = math.min(box.maxWidth, box.maxHeight);
      final c = Offset(box.maxWidth / 2, box.maxHeight / 2);
      final tableR = size * 0.24, seatR = size * 0.39;
      final cap = RoomRules.capacity(RoomKind.cafe);
      return Stack(
        children: [
          // Window light and a shelf, for a cosy back wall.
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0, -0.2),
                  radius: 0.9,
                  colors: [
                    const Color(0xFFFFF3DC),
                    const Color(0xFFF5EBDD).withValues(alpha: 0),
                  ],
                ),
              ),
            ),
          ),
          // Café corner: shelves, a lamp, plants and the coffee machine.
          Positioned(
            left: 8,
            top: 0,
            child: Image.asset('assets/cafe/bookcase.png', height: size * 0.3),
          ),
          Positioned(
            left: 8 + size * 0.17,
            top: size * 0.12,
            child: Image.asset('assets/cafe/plant.png', height: size * 0.17),
          ),
          Positioned(
            right: 12,
            top: 0,
            child: Image.asset('assets/cafe/lamp.png', height: size * 0.32),
          ),
          Positioned(
            right: 12 + size * 0.1,
            top: size * 0.17,
            child: Image.asset('assets/cafe/coffee.png', height: size * 0.12),
          ),
          Positioned(
            left: c.dx - tableR,
            top: c.dy - tableR,
            child: Container(
              width: tableR * 2,
              height: tableR * 2,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const RadialGradient(
                  colors: [Color(0xFFB98A5E), Color(0xFF8A5E3C)],
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.2),
                    blurRadius: 18,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              alignment: Alignment.center,
              child: Text(
                focusing ? '☕ 📖 🧁' : '🍪 ☕ 🎶',
                style: TextStyle(fontSize: tableR * 0.28),
              ),
            ),
          ),
          for (var i = 0; i < cap; i++)
            () {
              final m = room.members.where((m) => m.seat == i).firstOrNull;
              final a = -math.pi / 2 + i * 2 * math.pi / cap;
              final p = c + Offset(math.cos(a), math.sin(a)) * seatR;
              return Positioned(
                left: p.dx - 40,
                top: p.dy - 40,
                width: 80,
                height: 92,
                child: _Seat(member: m, focusing: focusing),
              );
            }(),
        ],
      );
    },
  );
}

class _Seat extends StatelessWidget {
  const _Seat({
    required this.member,
    required this.focusing,
    this.compact = false,
  });
  final RoomMember? member;
  final bool focusing, compact;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final m = member;
    final d = compact ? 40.0 : 54.0;
    if (m == null) {
      return Column(
        children: [
          Container(
            width: d,
            height: d,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0x552E2A24), width: 1.5),
            ),
            child: const Icon(
              Icons.event_seat_outlined,
              color: Color(0x552E2A24),
              size: 20,
            ),
          ),
        ],
      );
    }
    final left = m.status == MemberStatus.left;
    final dot = left
        ? Colors.grey
        : (focusing ? const Color(0xFF4A7559) : const Color(0xFFB8613A));
    return Opacity(
      opacity: left ? 0.4 : 1,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                width: d,
                height: d,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white,
                  border: Border.all(
                    color: m.isMe ? const Color(0xFF4A7559) : Colors.white,
                    width: 3,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.12),
                      blurRadius: 6,
                    ),
                  ],
                ),
                alignment: Alignment.center,
                clipBehavior: Clip.antiAlias,
                child: Avatar(m.avatar, size: d),
              ),
              Positioned(
                right: 0,
                bottom: 0,
                child: Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    color: dot,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                ),
              ),
              Positioned(
                top: -18,
                right: -14,
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  transitionBuilder: (c, a) =>
                      ScaleTransition(scale: a, child: c),
                  child: m.reaction == null
                      ? const SizedBox.shrink()
                      : Container(
                          key: ValueKey(m.reaction),
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            m.reaction!,
                            style: const TextStyle(fontSize: 18),
                          ),
                        ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            left ? '${m.nickname} · ${l.memberLeft}' : m.nickname,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Color(0xFF2E2A24),
            ),
          ),
        ],
      ),
    );
  }
}

/// The route with the plane along it, and the passengers in their seats.
class _Cabin extends StatelessWidget {
  const _Cabin({required this.room, required this.clock, required this.map});
  final Room room;
  final RoomClock clock;
  final TourMap map;

  @override
  Widget build(BuildContext context) {
    final focusing = clock.segment?.focus ?? true;
    final cap = RoomRules.capacity(RoomKind.flight);
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      children: [
        RouteMap(
          map: map,
          from: room.from,
          to: room.to,
          progress: clock.progress,
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.7),
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(60),
              bottom: Radius.circular(20),
            ),
          ),
          child: GridView.count(
            crossAxisCount: 4,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            childAspectRatio: 0.95,
            children: [
              for (var i = 0; i < cap; i++)
                _Seat(
                  member: room.members.where((m) => m.seat == i).firstOrNull,
                  focusing: focusing,
                  compact: true,
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Reactions extends StatelessWidget {
  const _Reactions({required this.onReact});
  final ValueChanged<String> onReact;
  static const emojis = ['👏', '🔥', '💪', '☕', '✨', '🌱'];

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
    children: [
      for (final e in emojis)
        IconButton.filledTonal(
          onPressed: () => onReact(e),
          icon: Text(e, style: const TextStyle(fontSize: 22)),
        ),
    ],
  );
}

/// A member's picture: `char:<id>` is a drawn character
/// (`assets/avatars/<id>.png`); anything else is shown as an emoji.
class Avatar extends StatelessWidget {
  const Avatar(this.value, {super.key, required this.size});
  final String value;
  final double size;

  @override
  Widget build(BuildContext context) {
    if (value.startsWith('char:')) {
      return Image.asset(
        'assets/avatars/${value.substring(5)}.png',
        width: size,
        height: size,
        fit: BoxFit.cover,
        alignment: Alignment.topCenter,
        errorBuilder: (_, _, _) =>
            Text('🙂', style: TextStyle(fontSize: size * 0.55)),
      );
    }
    return Text(value, style: TextStyle(fontSize: size * 0.55));
  }
}
