import 'dart:async';
import 'dart:math' as math;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../rooms/domain/room.dart';
import '../domain/social.dart';

/// My profile as friends see it.
typedef Profile = ({String nickname, String avatar, String code});

/// One thing a friend sent me (or I sent them), as stored.
class Signal {
  const Signal({
    required this.id,
    required this.friendId,
    required this.kind,
    required this.at,
    required this.incoming,
    this.quick,
    this.emoji,
  });
  final String id, friendId, kind;
  final DateTime at;
  final bool incoming;
  final int? quick;
  final String? emoji;
}

/// Friends on Firebase: Apple or Google sign-in (guests may sit in rooms), a friend code, a mutual friend list,
/// presence with today's focus minutes, and an inbox of ready-made signals.
/// No free text is ever stored.
class FirebaseSocial {
  FirebaseSocial({FirebaseAuth? auth, FirebaseFirestore? db})
    : _auth = auth ?? FirebaseAuth.instance,
      _db = db ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _db;

  /// Presence older than this counts as offline (the app was closed).
  static const stale = Duration(minutes: 10);

  /// Inside a room the phone is often locked, so presence goes quiet longer.
  static const staleInRoom = Duration(hours: 2);

  String? get uid => _auth.currentUser?.uid;
  Stream<User?> authChanges() => _auth.authStateChanges();

  DocumentReference<Map<String, dynamic>> _user(String uid) => _db.collection('users').doc(uid);

  /// Signed in only as a guest (to sit in a room by its code).
  bool get isGuest => _auth.currentUser?.isAnonymous ?? false;

  /// Signs in with Apple. Returns the name Apple shared, if any.
  Future<String?> signInWithApple() => _signIn(AppleAuthProvider()..addScope('name'));

  /// Signs in with Google. Returns the account's name, if any.
  Future<String?> signInWithGoogle() => _signIn(GoogleAuthProvider());

  /// A guest keeps their uid when they sign in for real, so rooms they sit
  /// in stay theirs; an account that already exists simply takes over.
  Future<String?> _signIn(AuthProvider provider) async {
    final current = _auth.currentUser;
    UserCredential cred;
    if (current != null && current.isAnonymous) {
      try {
        cred = await current.linkWithProvider(provider);
      } on FirebaseAuthException catch (e) {
        if (e.code != 'credential-already-in-use' && e.code != 'email-already-in-use') rethrow;
        cred = await _auth.signInWithProvider(provider);
      }
    } else {
      cred = await _auth.signInWithProvider(provider);
    }
    return cred.user?.displayName ?? cred.additionalUserInfo?.profile?['name']?.toString();
  }

  /// Signs in as a guest, unless already signed in.
  Future<void> signInAsGuest() async {
    if (_auth.currentUser == null) await _auth.signInAnonymously();
  }

  /// Also forgets this phone's push token, so pokes for this account stop
  /// arriving here. Offline the delete never completes, hence the time limit.
  Future<void> signOut() async {
    final id = uid;
    if (id != null && !isGuest) {
      try {
        await _user(id).collection('private').doc('push').delete().timeout(const Duration(seconds: 3));
      } catch (_) {}
    }
    await _auth.signOut();
  }

  /// My profile, or null when I have not picked a nickname yet.
  Future<Profile?> myProfile() async {
    final id = uid;
    if (id == null) return null;
    final d = (await _user(id).get()).data();
    if (d == null) return null;
    return (nickname: d['nickname'] as String, avatar: d['avatar'] as String, code: d['code'] as String);
  }

  /// Creates my profile with a fresh, unique friend code, or updates its name
  /// and avatar.
  Future<Profile> saveProfile({required String nickname, required String avatar}) async {
    final id = uid!;
    final existing = await myProfile();
    var code = existing?.code;
    if (code == null) {
      final rnd = math.Random.secure();
      for (var i = 0; code == null && i < 8; i++) {
        final c = RoomRules.newCode(rnd);
        final ref = _db.collection('codes').doc(c);
        final ok = await _db.runTransaction((tx) async {
          if ((await tx.get(ref)).exists) return false;
          tx.set(ref, {'uid': id});
          return true;
        });
        if (ok) code = c;
      }
      if (code == null) throw StateError('no free code');
    }
    await _user(id).set({
      'nickname': nickname,
      'avatar': avatar,
      'code': code,
      'presence': 'online',
      'seen': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
    return (nickname: nickname, avatar: avatar, code: code);
  }

  /// Updates the character my friends see.
  Future<void> setAvatar(String avatar) async {
    final id = uid;
    if (id == null) return;
    await _user(id).set({'avatar': avatar}, SetOptions(merge: true));
  }

  /// Presence and focus minutes, for friends to see.
  Future<void> setPresence({
    required String presence,
    int? today,
    int? week,
    int? month,
    int? total,
    String? roomCode,
    String? roomTitle,
  }) async {
    final id = uid;
    if (id == null) return;
    await _user(id).set({
      'presence': presence,
      'roomCode': roomCode,
      'roomTitle': roomTitle,
      'seen': FieldValue.serverTimestamp(),
      'today': ?today,
      'todayKey': ?(today == null ? null : _dayKey(DateTime.now())),
      'week': ?week,
      'month': ?month,
      'total': ?total,
    }, SetOptions(merge: true));
  }

  static String _dayKey(DateTime d) => '${d.year}-${d.month}-${d.day}';

  /// My friends, live, with their profiles.
  Stream<List<Friend>> friends() {
    final id = uid!;
    final controller = StreamController<List<Friend>>();
    final subs = <String, StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>>{};
    final profiles = <String, Friend>{};
    var ids = <String>[];
    void emit() => controller.add([for (final f in ids) ?profiles[f]]);

    final listSub = _user(id).collection('friends').snapshots().listen((snap) {
      ids = [for (final d in snap.docs) d.id];
      for (final gone in subs.keys.where((k) => !ids.contains(k)).toList()) {
        subs.remove(gone)?.cancel();
        profiles.remove(gone);
      }
      for (final f in ids) {
        subs[f] ??= _user(f).snapshots().listen((d) {
          final data = d.data();
          if (data == null) {
            profiles.remove(f);
          } else {
            profiles[f] = _friendOf(f, data);
          }
          emit();
        }, onError: (_) {});
      }
      emit();
    }, onError: controller.addError);

    controller.onCancel = () async {
      await listSub.cancel();
      for (final s in subs.values) {
        await s.cancel();
      }
    };
    return controller.stream;
  }

  static Friend _friendOf(String id, Map<String, dynamic> d) {
    final seen = (d['seen'] as Timestamp?)?.toDate();
    // Someone in a room may have locked the phone, which stops the updates.
    final limit = d['roomCode'] == null ? stale : staleInRoom;
    final fresh = seen != null && DateTime.now().difference(seen) < limit;
    final presence = !fresh
        ? Presence.offline
        : switch (d['presence']) {
            'focusing' => Presence.focusing,
            'online' => Presence.online,
            _ => Presence.offline,
          };
    final roomCode = d['roomCode'] as String?;
    final inRoom = presence != Presence.offline && roomCode != null;
    final todayFresh = d['todayKey'] == _dayKey(DateTime.now());
    return Friend(
      id: id,
      nickname: d['nickname'] as String? ?? '?',
      avatar: d['avatar'] as String? ?? 'char:female_person',
      code: d['code'] as String? ?? '',
      presence: inRoom ? Presence.inRoom : presence,
      roomCode: inRoom ? roomCode : null,
      roomTitle: inRoom ? d['roomTitle'] as String? : null,
      today: todayFresh ? (d['today'] as num?)?.toInt() ?? 0 : 0,
      week: (d['week'] as num?)?.toInt(),
      month: (d['month'] as num?)?.toInt(),
      total: (d['total'] as num?)?.toInt(),
    );
  }

  /// Adds whoever owns [code], on both sides. Null when no one does, it is my
  /// own code, or they blocked me.
  Future<Friend?> addByCode(String code) async {
    final id = uid!;
    final owner = (await _db.collection('codes').doc(code).get()).data()?['uid'] as String?;
    if (owner == null || owner == id) return null;
    try {
      final batch = _db.batch()
        ..set(_user(id).collection('friends').doc(owner), {'at': FieldValue.serverTimestamp()})
        ..set(_user(owner).collection('friends').doc(id), {'at': FieldValue.serverTimestamp()});
      await batch.commit();
    } on FirebaseException {
      return null;
    }
    await _user(id).collection('blocked').doc(owner).delete();
    await send(owner, 'added');
    final d = (await _user(owner).get()).data();
    return d == null ? null : _friendOf(owner, d);
  }

  Future<void> removeFriend(String friendId) async {
    final id = uid!;
    final batch = _db.batch()
      ..delete(_user(id).collection('friends').doc(friendId))
      ..delete(_user(friendId).collection('friends').doc(id));
    await batch.commit();
  }

  /// Ends the friendship and stops them from adding me again.
  Future<void> block(String friendId) async {
    await _user(uid!).collection('blocked').doc(friendId).set({'at': FieldValue.serverTimestamp()});
    await removeFriend(friendId);
  }

  Future<void> report(String friendId, String reason) =>
      _db.collection('reports').add({
        'from': uid,
        'target': friendId,
        'reason': reason,
        'at': FieldValue.serverTimestamp(),
      });

  /// Lets the server push my pokes and coffees while the app is closed.
  /// The token sits in a private document only I (and the server) can read.
  Future<void> registerPush({required String lang}) async {
    final id = uid;
    if (id == null || isGuest) return;
    final m = FirebaseMessaging.instance;
    final perm = await m.requestPermission();
    if (perm.authorizationStatus == AuthorizationStatus.denied) return;
    // ignore: deprecated_member_use
    final token = await m.getToken();
    if (token == null) return;
    await _user(id).collection('private').doc('push').set({
      'token': token,
      'lang': lang,
      'at': FieldValue.serverTimestamp(),
    });
  }

  /// Sends a ready-made signal: poke, coffee, a quick line (1–4) or an emoji.
  Future<void> send(String friendId, String kind, {int? quick, String? emoji}) async {
    final id = uid!;
    final body = {
      'from': id,
      'kind': kind,
      'quick': ?quick,
      'emoji': ?emoji,
      'at': FieldValue.serverTimestamp(),
    };
    final batch = _db.batch()
      ..set(_user(friendId).collection('inbox').doc(), body)
      ..set(_user(id).collection('sent').doc(), {...body, 'to': friendId});
    await batch.commit();
  }

  Signal? _signal(QueryDocumentSnapshot<Map<String, dynamic>> d, {required bool incoming}) {
    final data = d.data();
    final at = (data['at'] as Timestamp?)?.toDate() ?? DateTime.now();
    final friend = (incoming ? data['from'] : data['to']) as String?;
    if (friend == null) return null;
    return Signal(
      id: d.id,
      friendId: friend,
      kind: data['kind'] as String? ?? '',
      at: at,
      incoming: incoming,
      quick: (data['quick'] as num?)?.toInt(),
      emoji: data['emoji'] as String?,
    );
  }

  /// What friends sent me, newest first.
  Stream<List<Signal>> inbox() => _user(uid!)
      .collection('inbox')
      .orderBy('at', descending: true)
      .limit(100)
      .snapshots()
      .map((s) => [for (final d in s.docs) ?_signal(d, incoming: true)]);

  /// What I sent, newest first.
  Stream<List<Signal>> sent() => _user(uid!)
      .collection('sent')
      .orderBy('at', descending: true)
      .limit(100)
      .snapshots()
      .map((s) => [for (final d in s.docs) ?_signal(d, incoming: false)]);

  /// Deletes everything I stored, then the account itself. Throws
  /// [FirebaseAuthException] 'requires-recent-login' when Apple must confirm
  /// again; [deleteAccount] handles that by signing in once more.
  Future<void> deleteAccount() async {
    final user = _auth.currentUser;
    if (user == null) return;
    try {
      await _deleteData(user.uid);
      await user.delete();
    } on FirebaseAuthException catch (e) {
      if (e.code != 'requires-recent-login') rethrow;
      final google = user.providerData.any((p) => p.providerId == 'google.com');
      await user.reauthenticateWithProvider(google ? GoogleAuthProvider() : AppleAuthProvider());
      await user.delete();
    }
  }

  Future<void> _deleteData(String id) async {
    final me = _user(id);
    final friends = await me.collection('friends').get();
    for (final f in friends.docs) {
      await removeFriend(f.id);
    }
    for (final sub in ['inbox', 'sent', 'blocked', 'backup', 'private']) {
      final docs = await me.collection(sub).get();
      for (final d in docs.docs) {
        await d.reference.delete();
      }
    }
    final code = (await me.get()).data()?['code'] as String?;
    if (code != null) await _db.collection('codes').doc(code).delete();
    await me.delete();
  }
}
