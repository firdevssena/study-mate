import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../social/application/social_controller.dart' show socialBackendProvider;
import '../domain/room.dart';
import 'firestore_rooms.dart';

/// The backend seam. Today [LocalRoomService] plays the other people; the
/// Firebase version (Phase 3) implements the same calls on Firestore.
abstract class RoomService {
  Future<Room> createCafe({
    required String nickname,
    required String avatar,
    required String title,
    CafePlan plan,
  });
  Future<Room> createFlight({
    required String nickname,
    required String avatar,
    required String fromId,
    required String toId,
  });

  /// Null when no room has that code (or it is full).
  Future<Room?> join(
    String code, {
    required String nickname,
    required String avatar,
  });

  /// The room I still have a seat in, after the app was closed meanwhile.
  /// Null when it is gone or I left it.
  Future<Room?> resume(String code);
  Stream<Room> watch(String code);
  Future<void> start(String code);
  Future<void> react(String code, String emoji);
  Future<void> leave(String code);

  /// Moves me to a free seat (false when it is taken).
  Future<bool> sit(String code, int seat);

  /// Puts a laptop, notebook, tablet or book in front of me.
  Future<void> setDesk(String code, String desk);
}

const myId = 'me';

/// In-memory rooms with friendly sample people, so the whole flow can be
/// tried before the backend exists.
class LocalRoomService implements RoomService {
  LocalRoomService({math.Random? random}) : _rnd = random ?? math.Random();

  final math.Random _rnd;
  final _rooms = <String, Room>{};
  final _streams = <String, StreamController<Room>>{};
  final _timers = <String, List<Timer>>{};

  static const _friends = [
    ('f1', 'Ela', 'char:female_person'),
    ('f2', 'Deniz', 'char:male_adventurer'),
    ('f3', 'Kaan', 'char:male_person'),
    ('f4', 'Mira', 'char:robot'),
    ('f5', 'Arda', 'char:male_adventurer'),
  ];
  static const _reactions = ['👏', '🔥', '💪', '☕', '✨', '🌱'];

  RoomMember _me(String nickname, String avatar, int seat) => RoomMember(
    id: myId,
    nickname: nickname,
    avatar: avatar,
    isMe: true,
    seat: seat,
  );

  /// A free seat, spread around the room rather than filled in order.
  int _freeSeat(Room r) {
    final free = RoomRules.freeSeats(r);
    return free.isEmpty ? r.members.length : free[_rnd.nextInt(free.length)];
  }

  String _code() {
    var c = RoomRules.newCode(_rnd);
    while (_rooms.containsKey(c)) {
      c = RoomRules.newCode(_rnd);
    }
    return c;
  }

  Room _put(Room r) {
    _rooms[r.code] = r;
    (_streams[r.code] ??= StreamController<Room>.broadcast()).add(r);
    return r;
  }

  /// Sample friends drop in one by one, as if they used the invite code.
  void _invite(String code, int count) {
    final ts = _timers[code] ??= [];
    final picks = [..._friends]..shuffle(_rnd);
    for (var i = 0; i < count; i++) {
      final f = picks[i];
      ts.add(
        Timer(Duration(milliseconds: 900 + i * 1300), () {
          final r = _rooms[code];
          if (r == null || r.seatsLeft <= 0) return;
          _put(
            r.copyWith(
              members: [
                ...r.members,
                RoomMember(
                  id: f.$1,
                  nickname: f.$2,
                  avatar: f.$3,
                  seat: _freeSeat(r),
                  desk: RoomRules.desks[_rnd.nextInt(RoomRules.desks.length)],
                ),
              ],
            ),
          );
        }),
      );
    }
    // Now and then someone cheers.
    ts.add(
      Timer.periodic(const Duration(seconds: 7), (_) {
        final r = _rooms[code];
        if (r == null) return;
        final others = r.members
            .where((m) => !m.isMe && m.status != MemberStatus.left)
            .toList();
        if (others.isEmpty || _rnd.nextDouble() < 0.4) return;
        final who = others[_rnd.nextInt(others.length)];
        _react(code, who.id, _reactions[_rnd.nextInt(_reactions.length)]);
      }),
    );
  }

  void _react(String code, String memberId, String emoji) {
    final r = _rooms[code];
    if (r == null) return;
    _put(
      r.copyWith(
        members: [
          for (final m in r.members)
            m.id == memberId ? m.copyWith(reaction: emoji) : m,
        ],
      ),
    );
    _timers[code]?.add(
      Timer(const Duration(seconds: 3), () {
        final r = _rooms[code];
        if (r == null) return;
        _put(
          r.copyWith(
            members: [
              for (final m in r.members)
                m.id == memberId && m.reaction == emoji
                    ? m.copyWith(clearReaction: true)
                    : m,
            ],
          ),
        );
      }),
    );
  }

  @override
  Future<Room> createCafe({
    required String nickname,
    required String avatar,
    required String title,
    CafePlan plan = const CafePlan(),
  }) async {
    final r = _put(
      Room(
        code: _code(),
        kind: RoomKind.cafe,
        hostId: myId,
        plan: plan.segments,
        members: [_me(nickname, avatar, 0)],
        title: title,
      ),
    );
    _invite(r.code, 3);
    return r;
  }

  @override
  Future<Room> createFlight({
    required String nickname,
    required String avatar,
    required String fromId,
    required String toId,
  }) async {
    final a = airportById(fromId)!, b = airportById(toId)!;
    final r = _put(
      Room(
        code: _code(),
        kind: RoomKind.flight,
        hostId: myId,
        plan: RoomRules.flightPlan(
          RoomRules.flightMinutes(RoomRules.distance(a, b)),
        ),
        members: [_me(nickname, avatar, 0)],
        fromId: fromId,
        toId: toId,
      ),
    );
    _invite(r.code, 4);
    return r;
  }

  /// A friend's room that is already running, so "join Ela" opens the room
  /// Ela is in (with her name on it) instead of a random demo table.
  void seedFriendRoom({
    required String code,
    required String title,
    required (String, String, String) host,
  }) {
    if (_rooms.containsKey(code)) return;
    final others = _friends.where((f) => f.$1 != host.$1).take(2);
    _put(
      Room(
        code: code,
        kind: RoomKind.cafe,
        hostId: host.$1,
        plan: RoomRules.cafePlan(),
        startedAt: DateTime.now().subtract(const Duration(minutes: 4)),
        title: title,
        members: [
          for (final (i, f) in [host, ...others].indexed)
            RoomMember(id: f.$1, nickname: f.$2, avatar: f.$3, seat: i * 5 % 14, desk: RoomRules.desks[i % 4]),
        ],
      ),
    );
    _invite(code, 0);
  }

  @override
  Future<Room?> join(
    String code, {
    required String nickname,
    required String avatar,
  }) async {
    final c = RoomRules.normalizeCode(code);
    if (!RoomRules.isValidCode(c)) return null;
    // Only rooms on this phone exist here: another phone's code needs the
    // shared (signed-in) service, so it is not found rather than faked.
    final r = _rooms[c];
    if (r == null) return null;
    if (r.members.any((m) => m.isMe)) return r;
    if (r.seatsLeft <= 0) return null;
    return _put(
      r.copyWith(
        members: [...r.members, _me(nickname, avatar, _freeSeat(r))],
      ),
    );
  }

  @override
  Future<Room?> resume(String code) async {
    final r = _rooms[code];
    return r?.me == null || r!.me!.status == MemberStatus.left ? null : r;
  }

  @override
  Stream<Room> watch(String code) {
    // Subscribe right away and buffer, so no update is missed between the
    // call and the first listen.
    final out = StreamController<Room>();
    final sub = (_streams[code] ??= StreamController<Room>.broadcast()).stream
        .listen(out.add);
    out.onCancel = sub.cancel;
    final r = _rooms[code];
    if (r != null) out.add(r);
    return out.stream;
  }

  @override
  Future<void> start(String code) async {
    final r = _rooms[code];
    if (r == null || r.startedAt != null) return;
    _put(r.copyWith(startedAt: DateTime.now()));
  }

  @override
  Future<void> react(String code, String emoji) async =>
      _react(code, myId, emoji);

  @override
  Future<bool> sit(String code, int seat) async {
    final r = _rooms[code];
    if (r == null || !RoomRules.freeSeats(r).contains(seat)) return false;
    _put(r.copyWith(members: [for (final m in r.members) m.isMe ? m.copyWith(seat: seat) : m]));
    return true;
  }

  @override
  Future<void> setDesk(String code, String desk) async {
    final r = _rooms[code];
    if (r == null || !RoomRules.desks.contains(desk)) return;
    _put(r.copyWith(members: [for (final m in r.members) m.isMe ? m.copyWith(desk: desk) : m]));
  }

  @override
  Future<void> leave(String code) async {
    final r = _rooms[code];
    if (r == null) return;
    // Only the leaver is affected: the room keeps going for everyone else.
    final left = r.copyWith(
      members: [
        for (final m in r.members)
          m.isMe ? m.copyWith(status: MemberStatus.left) : m,
      ],
    );
    _put(left);
    for (final t in _timers.remove(code) ?? const <Timer>[]) {
      t.cancel();
    }
    _rooms.remove(code);
  }
}

/// Who is signed in, live (null in tests and when signed out).
final _signedInUidProvider = StreamProvider<String?>((ref) {
  final social = ref.watch(socialBackendProvider);
  if (social == null) return Stream.value(null);
  return social.authChanges().map((u) => u?.uid);
});

/// Signed in: real shared rooms on Firestore, so an invite code works across
/// phones. Signed out (or in tests): a solo room with sample companions.
final roomServiceProvider = Provider<RoomService>((ref) {
  final social = ref.watch(socialBackendProvider);
  final uid = social == null ? null : (ref.watch(_signedInUidProvider).value ?? social.uid);
  return uid == null ? LocalRoomService() : FirestoreRoomService(uid);
});

final roomProvider = StreamProvider.family<Room, String>(
  (ref, code) => ref.watch(roomServiceProvider).watch(code),
);
