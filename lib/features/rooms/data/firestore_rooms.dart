import 'dart:async';
import 'dart:math' as math;

import 'package:cloud_firestore/cloud_firestore.dart';

import '../domain/room.dart';
import 'room_service.dart';

/// Shared rooms on Firestore, so two phones with the same invite code sit at
/// the same table:
///
///   rooms/{code}                 kind, hostId, plan, startedAt, title, fromId, toId
///   rooms/{code}/members/{uid}   nickname, avatar, seat, desk, status, reaction
///
/// The clock itself is never synced: every phone derives it from startedAt.
class FirestoreRoomService implements RoomService {
  FirestoreRoomService(this._uid, {FirebaseFirestore? db, math.Random? random})
    : _db = db ?? FirebaseFirestore.instance,
      _rnd = random ?? math.Random.secure();

  final String _uid;
  final FirebaseFirestore _db;
  final math.Random _rnd;

  /// A reaction shows this long, then fades.
  static const reactionLife = Duration(seconds: 3);


  DocumentReference<Map<String, dynamic>> _room(String code) =>
      _db.collection('rooms').doc(code);
  CollectionReference<Map<String, dynamic>> _members(String code) =>
      _room(code).collection('members');

  // ---- mapping -----------------------------------------------------------

  static List<Map<String, Object>> _planOut(List<Segment> plan) => [
    for (final s in plan) {'f': s.focus, 'm': s.minutes},
  ];

  static List<Segment> _planIn(Object? raw) => [
    for (final s in (raw as List? ?? const []).cast<Map<String, dynamic>>())
      Segment(s['f'] == true, (s['m'] as num).toInt()),
  ];

  static DateTime? _time(Object? v) => v is Timestamp ? v.toDate() : null;

  RoomMember _member(String id, Map<String, dynamic> d, DateTime now) {
    final at = _time(d['reactionAt']);
    final fresh = at != null && now.difference(at) < reactionLife;
    return RoomMember(
      id: id,
      nickname: d['nickname'] as String? ?? '?',
      avatar: d['avatar'] as String? ?? '',
      status: MemberStatus.values.asNameMap()[d['status']] ?? MemberStatus.focusing,
      reaction: fresh ? d['reaction'] as String? : null,
      isMe: id == _uid,
      seat: (d['seat'] as num?)?.toInt() ?? 0,
      desk: d['desk'] as String? ?? 'laptop',
    );
  }

  Room _build(String code, Map<String, dynamic> d, List<RoomMember> members) => Room(
    code: code,
    kind: d['kind'] == 'flight' ? RoomKind.flight : RoomKind.cafe,
    hostId: d['hostId'] as String? ?? '',
    plan: _planIn(d['plan']),
    members: members,
    startedAt: _time(d['startedAt']),
    fromId: d['fromId'] as String?,
    toId: d['toId'] as String?,
    title: d['title'] as String?,
  );

  Map<String, Object?> _meData(String nickname, String avatar, int seat, String desk) => {
    'nickname': nickname,
    'avatar': avatar,
    'seat': seat,
    'desk': desk,
    'status': MemberStatus.focusing.name,
    'reaction': null,
    'reactionAt': null,
    'joinedAt': FieldValue.serverTimestamp(),
  };

  // ---- creating and joining ---------------------------------------------

  Future<Room> _create(Map<String, Object?> data, String nickname, String avatar) async {
    for (var i = 0; i < 8; i++) {
      final code = RoomRules.newCode(_rnd);
      final ref = _room(code);
      final ok = await _db.runTransaction((tx) async {
        if ((await tx.get(ref)).exists) return false;
        tx.set(ref, {...data, 'hostId': _uid, 'startedAt': null, 'createdAt': FieldValue.serverTimestamp()});
        return true;
      });
      if (!ok) continue;
      await _members(code).doc(_uid).set(_meData(nickname, avatar, 0, 'laptop'));
      return _build(code, {...data, 'hostId': _uid}, [
        RoomMember(id: _uid, nickname: nickname, avatar: avatar, isMe: true),
      ]);
    }
    throw StateError('no free room code');
  }

  @override
  Future<Room> createCafe({
    required String nickname,
    required String avatar,
    required String title,
    CafePlan plan = const CafePlan(),
  }) => _create({
    'kind': 'cafe',
    'plan': _planOut(plan.segments),
    'title': title,
  }, nickname, avatar);

  @override
  Future<Room> createFlight({
    required String nickname,
    required String avatar,
    required String fromId,
    required String toId,
  }) {
    final a = airportById(fromId)!, b = airportById(toId)!;
    return _create({
      'kind': 'flight',
      'plan': _planOut(RoomRules.flightPlan(RoomRules.flightMinutes(RoomRules.distance(a, b)))),
      'fromId': fromId,
      'toId': toId,
    }, nickname, avatar);
  }

  Future<Room?> _read(String code) async {
    final doc = await _room(code).get();
    final d = doc.data();
    if (d == null) return null;
    final now = DateTime.now();
    final ms = await _members(code).get();
    return _build(code, d, [
      for (final m in ms.docs) _member(m.id, m.data(), now),
    ]);
  }

  @override
  Future<Room?> join(
    String code, {
    required String nickname,
    required String avatar,
  }) async {
    final c = RoomRules.normalizeCode(code);
    if (!RoomRules.isValidCode(c)) return null;
    final r = await _read(c);
    if (r == null) return null;
    final mine = r.me;
    if (mine != null && mine.status != MemberStatus.left) return r;
    if (r.seatsLeft <= 0) return null;
    final free = RoomRules.freeSeats(r);
    final seat = free[_rnd.nextInt(free.length)];
    final desk = mine?.desk ?? 'laptop';
    await _members(c).doc(_uid).set(_meData(nickname, avatar, seat, desk));
    return r.copyWith(members: [
      for (final m in r.members)
        if (m.id != _uid) m,
      RoomMember(id: _uid, nickname: nickname, avatar: avatar, isMe: true, seat: seat, desk: desk),
    ]);
  }

  @override
  Future<Room?> resume(String code) async {
    final r = await _read(code);
    return r?.me == null || r!.me!.status == MemberStatus.left ? null : r;
  }

  // ---- live room ----------------------------------------------------------

  @override
  Stream<Room> watch(String code) {
    late final StreamController<Room> out;
    Map<String, dynamic>? room;
    List<QueryDocumentSnapshot<Map<String, dynamic>>>? members;
    StreamSubscription<Object?>? a, b;
    Timer? tick;

    void emit() {
      final d = room, ms = members;
      if (d == null || ms == null || out.isClosed) return;
      final now = DateTime.now();
      out.add(_build(code, d, [for (final m in ms) _member(m.id, m.data(), now)]));
    }

    out = StreamController<Room>(
      onListen: () {
        a = _room(code).snapshots().listen((s) {
          room = s.data();
          emit();
        }, onError: out.addError);
        b = _members(code).snapshots().listen((s) {
          members = s.docs;
          emit();
        }, onError: out.addError);
        // Re-emit now and then so reactions fade on time.
        tick = Timer.periodic(const Duration(seconds: 1), (_) => emit());
      },
      onCancel: () async {
        tick?.cancel();
        await a?.cancel();
        await b?.cancel();
      },
    );
    return out.stream;
  }

  @override
  Future<void> start(String code) => _db.runTransaction((tx) async {
    final ref = _room(code);
    final s = await tx.get(ref);
    if (!s.exists || s.data()?['startedAt'] != null) return;
    tx.update(ref, {'startedAt': FieldValue.serverTimestamp()});
  });

  DocumentReference<Map<String, dynamic>> _me(String code) => _members(code).doc(_uid);

  @override
  Future<void> react(String code, String emoji) => _me(code).update({
    'reaction': emoji,
    'reactionAt': Timestamp.now(),
  });

  @override
  Future<bool> sit(String code, int seat) async {
    final r = await _read(code);
    if (r == null || !RoomRules.freeSeats(r).contains(seat)) return false;
    await _me(code).update({'seat': seat});
    return true;
  }

  @override
  Future<void> setDesk(String code, String desk) async {
    if (!RoomRules.desks.contains(desk)) return;
    await _me(code).update({'desk': desk});
  }

  @override
  Future<void> leave(String code) =>
      _me(code).update({'status': MemberStatus.left.name}).catchError((_) {});
}
