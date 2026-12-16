/// Pure rules for shared study rooms: the café table and group flights.
/// No Flutter, no backend: the same rules run on the fake service today and
/// on Firebase later.
library;

import 'dart:math' as math;

import '../../world/domain/tour.dart';

enum RoomKind { cafe, flight }

enum MemberStatus { focusing, onBreak, left }

/// An airport a flight can start or end at.
class Airport {
  const Airport(
    this.id,
    this.nameTr,
    this.nameEn,
    this.emoji,
    this.lat,
    this.lon,
  );
  final String id, nameTr, nameEn, emoji;
  final double lat, lon;
  String name(String lang) => lang == 'tr' ? nameTr : nameEn;
}

const airports = <Airport>[
  Airport('istanbul', 'İstanbul', 'Istanbul', '🕌', 41.01, 28.98),
  Airport('ankara', 'Ankara', 'Ankara', '🏛️', 39.93, 32.86),
  Airport('izmir', 'İzmir', 'Izmir', '🌊', 38.42, 27.14),
  Airport('antalya', 'Antalya', 'Antalya', '🏖️', 36.90, 30.70),
  Airport('athens', 'Atina', 'Athens', '🏺', 37.98, 23.73),
  Airport('rome', 'Roma', 'Rome', '🏟️', 41.90, 12.50),
  Airport('paris', 'Paris', 'Paris', '🗼', 48.86, 2.35),
  Airport('london', 'Londra', 'London', '🎡', 51.51, -0.13),
  Airport('berlin', 'Berlin', 'Berlin', '🐻', 52.52, 13.40),
  Airport('amsterdam', 'Amsterdam', 'Amsterdam', '🌷', 52.37, 4.90),
  Airport('barcelona', 'Barselona', 'Barcelona', '⛪', 41.39, 2.17),
  Airport('cairo', 'Kahire', 'Cairo', '🐪', 30.04, 31.24),
  Airport('mecca', 'Mekke', 'Mecca', '🕋', 21.42, 39.83),
  Airport('dubai', 'Dubai', 'Dubai', '🏙️', 25.20, 55.27),
  Airport('delhi', 'Delhi', 'Delhi', '🛕', 28.61, 77.21),
  Airport('bangkok', 'Bangkok', 'Bangkok', '🛺', 13.76, 100.50),
  Airport('seoul', 'Seul', 'Seoul', '🏯', 37.57, 126.98),
  Airport('tokyo', 'Tokyo', 'Tokyo', '🗻', 35.68, 139.69),
  Airport('sydney', 'Sidney', 'Sydney', '🦘', -33.87, 151.21),
  Airport('cape_town', 'Cape Town', 'Cape Town', '🐧', -33.92, 18.42),
  Airport('nairobi', 'Nairobi', 'Nairobi', '🦒', -1.29, 36.82),
  Airport('new_york', 'New York', 'New York', '🗽', 40.71, -74.01),
  Airport('toronto', 'Toronto', 'Toronto', '🍁', 43.65, -79.38),
  Airport('los_angeles', 'Los Angeles', 'Los Angeles', '🎬', 34.05, -118.24),
  Airport('mexico_city', 'Meksiko', 'Mexico City', '🌮', 19.43, -99.13),
  Airport('rio', 'Rio', 'Rio', '⛰️', -22.91, -43.17),
];

Airport? airportById(String id) {
  for (final a in airports) {
    if (a.id == id) return a;
  }
  return null;
}

/// One block of a room's timeline: focus or break (a "layover" on flights).
class Segment {
  const Segment(this.focus, this.minutes);
  final bool focus;
  final int minutes;
}

/// The café rounds the host picks when opening a table; everyone at the table
/// follows them.
class CafePlan {
  const CafePlan({this.focus = 25, this.rest = 5, this.rounds = 4});
  final int focus, rest, rounds;

  static const minFocus = 5, maxFocus = 120;
  static const minRest = 5, maxRest = 30;
  static const minRounds = 1, maxRounds = 8;
  static const step = 5;

  CafePlan copyWith({int? focus, int? rest, int? rounds}) => CafePlan(
    focus: (focus ?? this.focus).clamp(minFocus, maxFocus),
    rest: (rest ?? this.rest).clamp(minRest, maxRest),
    rounds: (rounds ?? this.rounds).clamp(minRounds, maxRounds),
  );

  List<Segment> get segments =>
      RoomRules.cafePlan(focus: focus, rest: rest, rounds: rounds);
}

/// Where the shared clock is right now.
class RoomClock {
  const RoomClock({
    required this.index,
    required this.segment,
    required this.remaining,
    required this.progress,
    required this.finished,
  });
  final int index;
  final Segment? segment;
  final Duration remaining;

  /// 0–1 over the whole room (all segments), e.g. the plane along its route.
  final double progress;
  final bool finished;
}

class RoomRules {
  const RoomRules._();

  /// One minute of study flies 100 km.
  static const kmPerMinute = 100.0;
  static const minFlight = 10, maxFlight = 180;

  /// Longest leg before a layover break, and the layover itself.
  static const legMinutes = 50, layoverMinutes = 10;

  static double distance(Airport a, Airport b) =>
      TourRules.distanceKm(a.lat, a.lon, b.lat, b.lon);

  /// Total focus minutes a route takes: distance = duration.
  static int flightMinutes(double km) =>
      (km / kmPerMinute).round().clamp(minFlight, maxFlight);

  /// Splits a flight into legs of at most [legMinutes], evenly, with
  /// layovers between them. 90 min → 45 + 10 + 45.
  static List<Segment> flightPlan(int focusMinutes) {
    final legs = (focusMinutes / legMinutes).ceil().clamp(1, 99);
    final base = focusMinutes ~/ legs, extra = focusMinutes % legs;
    return [
      for (var i = 0; i < legs; i++) ...[
        if (i > 0) const Segment(false, layoverMinutes),
        Segment(true, base + (i < extra ? 1 : 0)),
      ],
    ];
  }

  /// A café table runs classic rounds: focus, short break, … (no trailing break).
  static List<Segment> cafePlan({
    int focus = 25,
    int rest = 5,
    int rounds = 4,
  }) => [
    for (var i = 0; i < rounds; i++) ...[
      if (i > 0) Segment(false, rest),
      Segment(true, focus),
    ],
  ];

  static int focusMinutesOf(List<Segment> plan) =>
      plan.where((s) => s.focus).fold(0, (a, s) => a + s.minutes);

  static int totalMinutesOf(List<Segment> plan) =>
      plan.fold(0, (a, s) => a + s.minutes);

  /// Everyone shares one clock: it is derived from the start time alone, so
  /// every phone shows the same thing without syncing ticks.
  static RoomClock clock(
    List<Segment> plan,
    DateTime? startedAt,
    DateTime now,
  ) {
    final total = Duration(minutes: totalMinutesOf(plan));
    if (startedAt == null) {
      return RoomClock(
        index: 0,
        segment: plan.firstOrNull,
        remaining: Duration(minutes: plan.firstOrNull?.minutes ?? 0),
        progress: 0,
        finished: false,
      );
    }
    final elapsed = now.difference(startedAt);
    if (elapsed >= total) {
      return const RoomClock(
        index: -1,
        segment: null,
        remaining: Duration.zero,
        progress: 1,
        finished: true,
      );
    }
    var acc = Duration.zero;
    for (var i = 0; i < plan.length; i++) {
      final end = acc + Duration(minutes: plan[i].minutes);
      if (elapsed < end) {
        return RoomClock(
          index: i,
          segment: plan[i],
          remaining: end - elapsed,
          progress: elapsed.inMilliseconds / math.max(1, total.inMilliseconds),
          finished: false,
        );
      }
      acc = end;
    }
    return const RoomClock(
      index: -1,
      segment: null,
      remaining: Duration.zero,
      progress: 1,
      finished: true,
    );
  }

  /// Minutes of the focus blocks fully finished by [now]: what someone who
  /// leaves early still earns (the block they walk out of does not count).
  static int finishedFocusMinutes(List<Segment> plan, DateTime startedAt, DateTime now) {
    final elapsed = now.difference(startedAt);
    var acc = Duration.zero, done = 0;
    for (final s in plan) {
      acc += Duration(minutes: s.minutes);
      if (acc > elapsed) break;
      if (s.focus) done += s.minutes;
    }
    return done;
  }

  /// Focus minutes already behind us (what a leaver studied).
  static int focusDone(List<Segment> plan, DateTime startedAt, DateTime now) {
    var acc = Duration.zero, done = 0.0;
    final elapsed = now.difference(startedAt);
    for (final s in plan) {
      final len = Duration(minutes: s.minutes);
      if (s.focus) {
        final part = (elapsed - acc).inSeconds.clamp(0, len.inSeconds);
        done += part / 60;
      }
      acc += len;
    }
    return done.floor();
  }

  /// Which cabin announcement belongs to this moment of a flight, if any:
  /// `takeoff` in the first 20 s, `cruise` a minute in, `layover<i>` as a
  /// break starts and `landing` three minutes before the end. Each comes
  /// with a short window, so joining late does not replay old ones; the
  /// caller plays each key once.
  static String? announcement(
    List<Segment> plan,
    DateTime? startedAt,
    DateTime now,
  ) {
    if (startedAt == null) return null;
    final c = clock(plan, startedAt, now);
    if (c.finished) return null;
    final elapsed = now.difference(startedAt).inSeconds;
    final total = totalMinutesOf(plan) * 60;
    final left = total - elapsed;
    const window = 20;
    if (elapsed < window) return 'takeoff';
    if (left <= 180 && left > 180 - window && total > 300) return 'landing';
    if (elapsed >= 60 && elapsed < 60 + window && total > 300) {
      return 'cruise';
    }
    final seg = c.segment;
    if (seg != null && !seg.focus) {
      final into = seg.minutes * 60 - c.remaining.inSeconds;
      if (into < window) return 'layover${c.index}';
    }
    return null;
  }

  /// Invite codes: 6 characters, no look-alikes (0/O, 1/I/L).
  static const codeAlphabet = 'ABCDEFGHJKMNPQRSTUVWXYZ23456789';

  static String newCode([math.Random? r]) {
    final rnd = r ?? math.Random.secure();
    return List.generate(
      6,
      (_) => codeAlphabet[rnd.nextInt(codeAlphabet.length)],
    ).join();
  }

  static String normalizeCode(String raw) =>
      raw.toUpperCase().replaceAll(RegExp('[^A-Z0-9]'), '');

  static bool isValidCode(String raw) {
    final c = normalizeCode(raw);
    return c.length == 6 && c.split('').every(codeAlphabet.contains);
  }

  /// Seats: the café's three tables hold 14, a plane cabin 12.
  static int capacity(RoomKind k) => k == RoomKind.cafe ? 14 : 12;

  /// What can lie on the café table in front of you.
  static const desks = ['laptop', 'notebook', 'tablet', 'book'];

  /// The free seats of [room], in seat order.
  static List<int> freeSeats(Room room) {
    final taken = {
      for (final m in room.members)
        if (m.status != MemberStatus.left) m.seat,
    };
    return [
      for (var i = 0; i < capacity(room.kind); i++)
        if (!taken.contains(i)) i,
    ];
  }
}

class RoomMember {
  const RoomMember({
    required this.id,
    required this.nickname,
    required this.avatar,
    this.status = MemberStatus.focusing,
    this.reaction,
    this.isMe = false,
    this.seat = 0,
    this.desk = 'laptop',
  });
  final String id, nickname, avatar;
  final MemberStatus status;
  final String? reaction;
  final bool isMe;
  final int seat;

  /// What is on the table in front of them (one of [RoomRules.desks]).
  final String desk;

  RoomMember copyWith({
    MemberStatus? status,
    String? reaction,
    bool clearReaction = false,
    int? seat,
    String? desk,
  }) => RoomMember(
    id: id,
    nickname: nickname,
    avatar: avatar,
    status: status ?? this.status,
    reaction: clearReaction ? null : (reaction ?? this.reaction),
    isMe: isMe,
    seat: seat ?? this.seat,
    desk: desk ?? this.desk,
  );
}

class Room {
  const Room({
    required this.code,
    required this.kind,
    required this.hostId,
    required this.plan,
    required this.members,
    this.startedAt,
    this.fromId,
    this.toId,
    this.title,
  });
  final String code;
  final RoomKind kind;
  final String hostId;
  final List<Segment> plan;
  final List<RoomMember> members;
  final DateTime? startedAt;
  final String? fromId, toId, title;

  Airport? get from => fromId == null ? null : airportById(fromId!);
  Airport? get to => toId == null ? null : airportById(toId!);
  RoomMember? get me => members.where((m) => m.isMe).firstOrNull;
  int get seatsLeft =>
      RoomRules.capacity(kind) -
      members.where((m) => m.status != MemberStatus.left).length;

  Room copyWith({List<RoomMember>? members, DateTime? startedAt}) => Room(
    code: code,
    kind: kind,
    hostId: hostId,
    plan: plan,
    members: members ?? this.members,
    startedAt: startedAt ?? this.startedAt,
    fromId: fromId,
    toId: toId,
    title: title,
  );
}
