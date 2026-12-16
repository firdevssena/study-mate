import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n_x.dart';
import '../../../core/providers.dart';
import '../../progress/application/progress_service.dart';
import '../../social/application/social_controller.dart';
import '../../world/application/tour_map_provider.dart';
import '../../world/domain/tour_map.dart';
import '../application/active_room.dart';
import '../application/together_stats.dart';
import '../data/flight_log.dart';
import 'parachute_jump.dart';
import '../data/room_service.dart';
import '../domain/room.dart';
import 'room_ambience.dart';
import '../../avatar/domain/character.dart';
import '../../avatar/presentation/character_view.dart';
import 'route_map.dart';
import 'window_sky.dart';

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
  late final SocialController _social = ref.read(socialProvider.notifier);

  @override
  void initState() {
    super.initState();
    _social;
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _tick?.cancel();
    final social = _social;
    Future.microtask(() => social.setMyRoom(null, null));
    super.dispose();
  }

  RoomService get _service => ref.read(roomServiceProvider);

  var _remembered = false;

  /// Keeps my seat over a locked phone, even if the system closes the app.
  /// Sample rooms live only in memory, so there is nothing to come back to.
  void _remember(Room room) {
    if (_remembered || _done || _leaving || _service is LocalRoomService) return;
    _remembered = true;
    unawaited(ref.read(activeRoomProvider).save(room.code));
  }

  static const _deskKey = 'cafe.desk';
  var _deskApplied = false;

  /// Brings my usual desk things into every café I sit in.
  void _applyDesk(Room room) {
    if (_deskApplied || room.kind != RoomKind.cafe || room.me == null) return;
    _deskApplied = true;
    final d = ref.read(sharedPreferencesProvider).getString(_deskKey);
    if (d != null && d != room.me!.desk) _service.setDesk(room.code, d);
  }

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
          // It may have ended while the phone was locked.
          endedAt: room.startedAt!.add(
            Duration(minutes: RoomRules.totalMinutesOf(room.plan)),
          ),
          plannedSeconds: minutes * 60,
        );
    final withFriends = room.members.any(
      (m) => !m.isMe && m.status != MemberStatus.left,
    );
    var bonus = 0;
    if (withFriends && reward.coins > 0) {
      final extra = TogetherRules.bonusFor(reward.coins);
      final paid = await ref
          .read(progressServiceProvider)
          .awardPrize(
            extra,
            'together-${room.code}-${room.startedAt!.millisecondsSinceEpoch}',
          );
      if (paid) bonus = extra;
    }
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
    await ref.read(activeRoomProvider).clear();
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
            if (bonus > 0) l.togetherBonus(bonus),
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
      // Rounds already finished are kept: they count in the stats.
      final kept = RoomRules.finishedFocusMinutes(room.plan, room.startedAt!, now);
      if (kept > 0) {
        await ref.read(progressServiceProvider).recordCompletedFocus(
              sessionId: 'room-${room.code}-${room.startedAt!.millisecondsSinceEpoch}-done',
              startedAt: room.startedAt!,
              endedAt: now,
              plannedSeconds: kept * 60,
            );
      }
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
            penalize: kept == 0, // what was just built stays green
          );
      // Out of the plane: a short skydive on the way down.
      if (flight && mounted) {
        await playParachuteJump(context, crew: [
          for (final m in room.members)
            if (!m.isMe && m.status != MemberStatus.left) m.avatar,
        ]);
      }
    }
    _leaving = true;
    await ref.read(activeRoomProvider).clear();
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
    _applyDesk(room);
    final now = DateTime.now();
    final clock = RoomRules.clock(room.plan, room.startedAt, now);
    if (clock.finished && room.me?.status != MemberStatus.left) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _finish(room));
    }
    final flight = room.kind == RoomKind.flight;
    final focusing = clock.segment?.focus ?? true;
    final ValueChanged<int>? onSit = room.me == null || room.me!.status == MemberStatus.left
        ? null
        : (seat) {
            HapticFeedback.selectionClick();
            _service.sit(room.code, seat);
          };
    final title = flight
        ? '${room.from!.emoji} ${room.from!.name(context.lang)} → ${room.to!.emoji} ${room.to!.name(context.lang)}'
        : '☕ ${room.title ?? l.cafeCardTitle}';
    final present = room.me != null && room.me!.status != MemberStatus.left;
    if (present) _remember(room);
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _social.setMyRoom(present ? room.code : null, present ? title : null),
    );

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _leave(room);
      },
      child: RoomAmbience(
        kind: room.kind,
        child: Scaffold(
          backgroundColor: Theme.of(context).brightness == Brightness.dark
              ? Theme.of(context).colorScheme.surface
              : flight
              ? const Color(0xFFEAF2F6)
              : const Color(0xFFF5EBDD),
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            title: Text(title, overflow: TextOverflow.ellipsis),
            leading: IconButton(
              icon: const Icon(Icons.close),
              onPressed: () => _leave(room),
            ),
            actions: const [RoomSoundButton()],
          ),
          body: SafeArea(
            top: false,
            child: Column(
              children: [
                if (flight) CabinAnnouncer(room: room),
                _CodeChip(code: room.code, seatsLeft: room.seatsLeft),
                const SizedBox(height: 8),
                _ClockView(room: room, clock: clock, flight: flight),
                if (!flight && room.startedAt == null) _PlanLine(plan: room.plan),
                const SizedBox(height: 8),
                Expanded(
                  child: flight
                      ? _Cabin(
                          room: room,
                          clock: clock,
                          map:
                              ref.watch(tourMapProvider).value ??
                              const TourMap(),
                          onSit: onSit,
                        )
                      : _CafeRoom(
                          room: room,
                          focusing: focusing,
                          onSit: onSit,
                        ),
                ),
                if (room.me != null)
                  _DeskPicker(
                    desk: room.me!.desk,
                    onPick: (d) {
                      HapticFeedback.selectionClick();
                      ref.read(sharedPreferencesProvider).setString(_deskKey, d);
                      _service.setDesk(room.code, d);
                    },
                  ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  child: room.startedAt == null
                      ? (room.hostId == room.me?.id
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
        ActionChip(
          avatar: const Icon(Icons.ios_share_rounded, size: 16),
          label: Text(l.shareRoom),
          onPressed: () => SharePlus.instance.share(
            ShareParams(text: l.shareRoomMessage(code)),
          ),
        ),
        Text(
          l.seatsLeft(seatsLeft),
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}

/// The rounds the host chose, shown to everyone until the start.
class _PlanLine extends StatelessWidget {
  const _PlanLine({required this.plan});
  final List<Segment> plan;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final focus = plan.where((s) => s.focus);
    final rest = plan.where((s) => !s.focus).firstOrNull;
    if (focus.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 6, left: 16, right: 16),
      child: Text(
        [
          '${focus.length} × ${l.minutesShort(focus.first.minutes)}',
          if (rest != null) '${l.roomBreak}: ${l.minutesShort(rest.minutes)}',
        ].join(' · '),
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.bodyMedium,
      ),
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

/// The café: a cut-away room around one long table, members seated at it.
class _CafeRoom extends StatelessWidget {
  const _CafeRoom({
    required this.room,
    required this.focusing,
    this.dir = 'cafe',
    this.progress = 0,
    this.onSit,
  });
  final Room room;
  final bool focusing;
  final String dir;

  /// Tapping a free seat moves me there.
  final ValueChanged<int>? onSit;

  /// Flight progress (0–1): tints the sky outside the cabin windows.
  final double progress;

  static Offset _tableCentre(WardrobeLayout l) {
    var sum = Offset.zero;
    for (final s in l.seats) {
      sum += s.head;
    }
    return sum / l.seats.length.toDouble() + const Offset(0, 0.06);
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<WardrobeLayout>(
    future: WardrobeLayout.load(dir),
    builder: (context, snap) {
      final layout = snap.data;
      if (layout == null) {
        return dir == 'cabin'
            ? _CabinGrid(room: room, focusing: focusing)
            : _CafeTable(room: room, focusing: focusing);
      }
      final order = layout.order;
      return _ZoomedCafe(
        startZoom: dir == 'cabin' ? 1.3 : 1.35,
        focus: _tableCentre(layout),
        aspect: layout.aspect,
        child: AspectRatio(
          aspectRatio: layout.aspect,
          child: LayoutBuilder(
            builder: (context, box) {
              final w = box.maxWidth, h = box.maxHeight;
              final people = <Widget>[], tags = <Widget>[];
              final free = onSit == null ? const <int>[] : RoomRules.freeSeats(room);
              for (final i in order) {
                if (i >= layout.seats.length) continue;
                final m = room.members
                    .where((m) => m.seat == i && m.status != MemberStatus.left)
                    .firstOrNull;
                final seat = layout.seats[i];
                if (m == null) {
                  if (free.contains(i)) {
                    tags.add(
                      Positioned(
                        left: seat.head.dx * w - 16,
                        top: seat.head.dy * h + 6,
                        width: 32,
                        height: 32,
                        child: _FreeChair(onTap: () => onSit!(i)),
                      ),
                    );
                  }
                  continue;
                }
                final deskLayer = seat.layers['desk_${m.desk}'];
                final left = m.status == MemberStatus.left;
                people.add(
                  Positioned.fill(
                    child: AnimatedOpacity(
                      duration: const Duration(milliseconds: 400),
                      opacity: left ? 0.25 : 1,
                      child: _Breathing(
                        // Studying: a slow nod over the books; break: still.
                        active: focusing && !left,
                        seed: i,
                        child: Stack(
                          children: [
                            ...seat.build(Character.fromAvatar(m.avatar), Size(w, h)),
                            // The desk lies in front of their arms; it was
                            // rendered cut where the body hides it.
                            if (deskLayer != null)
                              Positioned(
                                left: deskLayer.rect.left * w,
                                top: deskLayer.rect.top * h,
                                width: deskLayer.rect.width * w,
                                height: deskLayer.rect.height * h,
                                child: Image.asset(deskLayer.asset, fit: BoxFit.fill),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
                tags.add(
                  Positioned(
                    left: seat.head.dx * w - 60,
                    top: seat.head.dy * h - 34,
                    width: 120,
                    child: _NameTag(member: m, focusing: focusing),
                  ),
                );
              }
              return Stack(
                children: [
                  if (dir == 'cabin')
                    Positioned.fill(
                      child: WindowSky(
                        mask: 'assets/cabin/windows.png',
                        progress: progress,
                      ),
                    ),
                  Positioned.fill(
                    child: Image.asset(
                      'assets/$dir/room.png',
                      fit: BoxFit.fill,
                    ),
                  ),
                  ...people,
                  ...tags,
                ],
              );
            },
          ),
        ),
      );
    },
  );
}

/// The room fills the width, starts zoomed in on the table, and can be
/// pinched in and out or panned around.
class _ZoomedCafe extends StatefulWidget {
  const _ZoomedCafe({
    this.startZoom = 1.8,
    required this.focus,
    required this.aspect,
    required this.child,
  });
  final Offset focus;
  final double aspect, startZoom;
  final Widget child;

  @override
  State<_ZoomedCafe> createState() => _ZoomedCafeState();
}

class _ZoomedCafeState extends State<_ZoomedCafe> {
  final _t = TransformationController();
  Size? _for;

  @override
  void dispose() {
    _t.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final w = box.maxWidth, h = w / widget.aspect;
      final view = box.biggest;
      if (_for != view) {
        _for = view;
        final s = widget.startZoom;
        final dx = (view.width / 2 - widget.focus.dx * w * s).clamp(
          view.width - w * s,
          0.0,
        );
        final dy = (view.height / 2 - widget.focus.dy * h * s).clamp(
          math.min(0.0, view.height - h * s),
          0.0,
        );
        _t.value = Matrix4.identity()
          ..translateByDouble(dx.toDouble(), dy.toDouble(), 0, 1)
          ..scaleByDouble(s, s, 1, 1);
      }
      return ClipRect(
        child: InteractiveViewer(
          transformationController: _t,
          constrained: false,
          minScale: 1,
          maxScale: 4,
          boundaryMargin: EdgeInsets.symmetric(
            vertical: math.max(0, (view.height - h) / 2),
          ),
          child: SizedBox(width: w, height: h, child: widget.child),
        ),
      );
    },
  );
}

/// A gentle up-and-down, so seated people look alive while they study.
class _Breathing extends StatefulWidget {
  const _Breathing({
    required this.active,
    required this.seed,
    required this.child,
  });
  final bool active;
  final int seed;
  final Widget child;

  @override
  State<_Breathing> createState() => _BreathingState();
}

class _BreathingState extends State<_Breathing>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: 2600 + widget.seed * 230),
  );

  @override
  void initState() {
    super.initState();
    _sync();
  }

  @override
  void didUpdateWidget(_Breathing old) {
    super.didUpdateWidget(old);
    _sync();
  }

  void _sync() {
    final reduce = WidgetsBinding
        .instance
        .platformDispatcher
        .accessibilityFeatures
        .disableAnimations;
    if (widget.active && !reduce) {
      if (!_c.isAnimating) _c.repeat(reverse: true);
    } else {
      _c.stop();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _c,
    builder: (context, child) => Transform.translate(
      offset: Offset(0, Curves.easeInOut.transform(_c.value) * 1.5),
      child: child,
    ),
    child: widget.child,
  );
}

/// Name, status dot and the latest reaction, floating over a seated member.
class _NameTag extends StatelessWidget {
  const _NameTag({required this.member, required this.focusing});
  final RoomMember member;
  final bool focusing;

  @override
  Widget build(BuildContext context) {
    final m = member;
    final left = m.status == MemberStatus.left;
    final dot = left
        ? Colors.grey
        : (focusing ? const Color(0xFF4A7559) : const Color(0xFFB8613A));
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          transitionBuilder: (c, a) => ScaleTransition(scale: a, child: c),
          child: m.reaction == null
              ? const SizedBox(height: 0)
              : Container(
                  key: ValueKey(m.reaction),
                  margin: const EdgeInsets.only(bottom: 2),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.12),
                        blurRadius: 4,
                      ),
                    ],
                  ),
                  child: Text(
                    m.reaction!,
                    style: const TextStyle(fontSize: 16),
                  ),
                ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
          decoration: BoxDecoration(
            color: (m.isMe ? const Color(0xFF4A7559) : Colors.white).withValues(
              alpha: left ? 0.6 : 0.92,
            ),
            borderRadius: BorderRadius.circular(10),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.1),
                blurRadius: 3,
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(
                  color: m.isMe ? Colors.white : dot,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  left
                      ? '${m.nickname} · ${context.l10n.memberLeft}'
                      : m.nickname,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: m.isMe ? Colors.white : const Color(0xFF2E2A24),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Seats around a round café table (shown while the room art loads).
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

/// The route strip on top and the cut-away cabin with everyone in their
/// seats below.
class _Cabin extends StatelessWidget {
  const _Cabin({required this.room, required this.clock, required this.map, this.onSit});
  final Room room;
  final RoomClock clock;
  final TourMap map;
  final ValueChanged<int>? onSit;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      SizedBox(
        height: 96,
        child: Center(
          child: RouteMap(
            map: map,
            from: room.from,
            to: room.to,
            progress: clock.progress,
          ),
        ),
      ),
      const SizedBox(height: 6),
      Expanded(
        child: _CafeRoom(
          room: room,
          focusing: clock.segment?.focus ?? true,
          dir: 'cabin',
          progress: clock.progress,
          onSit: onSit,
        ),
      ),
    ],
  );
}

/// Seats as a simple grid, while the cabin picture loads.
class _CabinGrid extends StatelessWidget {
  const _CabinGrid({required this.room, required this.focusing});
  final Room room;
  final bool focusing;

  @override
  Widget build(BuildContext context) => GridView.count(
    crossAxisCount: 4,
    padding: const EdgeInsets.symmetric(horizontal: 16),
    childAspectRatio: 0.95,
    children: [
      for (var i = 0; i < RoomRules.capacity(RoomKind.flight); i++)
        _Seat(
          member: room.members.where((m) => m.seat == i).firstOrNull,
          focusing: focusing,
          compact: true,
        ),
    ],
  );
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

/// A member's face: their dress-up character (`cust:` codes and the old
/// `char:` ids); anything else is shown as an emoji.
class Avatar extends StatelessWidget {
  const Avatar(this.value, {super.key, required this.size});
  final String value;
  final double size;

  @override
  Widget build(BuildContext context) {
    if (value.startsWith('char:') ||
        value.startsWith(Character.prefix) ||
        value.startsWith(Character.prefix2)) {
      return CharacterPortrait(
        Character.fromAvatar(value),
        size: size,
        headshot: true,
      );
    }
    return Text(value, style: TextStyle(fontSize: size * 0.55));
  }
}

/// A free chair: a soft pulsing ring you can tap to sit down.
class _FreeChair extends StatelessWidget {
  const _FreeChair({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: context.l10n.pickSeat,
    child: GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Center(
        child: Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white.withValues(alpha: 0.85),
            border: Border.all(color: const Color(0xFF8A6A4A), width: 1.5),
            boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 4)],
          ),
        ),
      ),
    ),
  );
}

/// What I put on the table: laptop, notebook, tablet or book.
class _DeskPicker extends StatelessWidget {
  const _DeskPicker({required this.desk, required this.onPick});
  final String desk;
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final items = {
      'laptop': ('💻', l.deskLaptop),
      'notebook': ('📓', l.deskNotebook),
      'tablet': ('📱', l.deskTablet),
      'book': ('📖', l.deskBook),
    };
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: 6,
        children: [
          for (final e in items.entries)
            ChoiceChip(
              label: Text('${e.value.$1} ${e.value.$2}'),
              selected: e.key == desk,
              onSelected: (_) => onPick(e.key),
            ),
        ],
      ),
    );
  }
}
