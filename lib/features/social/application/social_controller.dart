import 'dart:async';
import 'dart:math' as math;

import 'dart:ui' show PlatformDispatcher;

import 'package:flutter/widgets.dart' show AppLifecycleListener;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../../avatar/application/character_controller.dart';
import '../../progress/application/progress_service.dart';
import '../../progress/data/cloud_backup.dart';
import '../../rooms/data/room_service.dart';
import '../../rooms/domain/room.dart';
import '../../timer/application/timer_controller.dart';
import '../../timer/domain/pomodoro.dart';
import '../data/firebase_social.dart';
import '../domain/ranking.dart';
import '../domain/social.dart';
import '../presentation/leaderboard_screen.dart' show mySessionsProvider;

/// Firebase, when the app set it up; null in tests and previews, which then
/// get the sample friends.
final socialBackendProvider = Provider<FirebaseSocial?>((ref) => null);

/// The ready-made emoji a friend can send.
const quickEmoji = ['❤️', '🔥', '👏'];

/// Friends, pokes and coffees. With Firebase these are real people behind an
/// Apple sign-in; without it (tests, previews) friendly samples poke back.
/// The screens and rules are the same either way.
class SocialController extends Notifier<SocialState> {
  final _timers = <Timer>[];
  var _nextId = 1;
  var _nextMsg = 1;

  /// The friend whose chat is on screen: their messages arrive read and
  /// raise no "new message" event.
  String? openChat;
  var _started = false;
  late math.Random _rnd;

  static const _pool = [
    ('Zeynep', 'char:female_person'),
    ('Can', 'char:male_person'),
    ('Lara', 'char:female_adventurer'),
    ('Efe', 'char:male_adventurer'),
  ];

  FirebaseSocial? _remote;
  final _subs = <StreamSubscription<Object?>>[];
  List<Signal> _in = const [], _out = const [];
  AppLifecycleListener? _life;
  String? _roomCode, _roomTitle;

  /// The shared room I am sitting in, so friends can see it and join me.
  void setMyRoom(String? code, String? title) {
    if (_roomCode == code && _roomTitle == title) return;
    _roomCode = code;
    _roomTitle = title;
    _pushPresence();
  }
  var _foreground = true;

  /// The name Apple shared at sign-in, offered as the nickname.
  String? suggestedName;

  bool get isRemote => _remote != null;

  @override
  SocialState build() {
    _rnd = math.Random();
    _remote = ref.read(socialBackendProvider);
    ref.onDispose(() {
      for (final t in _timers) {
        t.cancel();
      }
      _timers.clear();
      _stopLive();
      for (final s in _subs) {
        s.cancel();
      }
      _life?.dispose();
      _started = false;
    });
    if (_remote != null) {
      _subs.add(_remote!.authChanges().listen(_onAuth));
      // Friends see my character as soon as I change it.
      ref.listen(myAvatarProvider, (_, avatar) {
        if (state.account == Account.signedIn) {
          unawaited(_remote!.setAvatar(avatar).catchError((_) {}));
        }
      });
      return const SocialState(myCode: '', account: Account.signedOut);
    }
    return SocialState(
      myCode: RoomRules.newCode(_rnd),
      friends: [
        Friend(
          id: 'f1',
          nickname: 'Ela',
          avatar: 'char:female_person',
          code: 'ELA7K2',
          presence: Presence.inRoom,
          roomCode: RoomRules.newCode(_rnd),
          roomTitle: 'Kitap okuma odası',
        ),
        const Friend(
          id: 'f2',
          nickname: 'Deniz',
          avatar: 'char:male_adventurer',
          code: 'DNZ4QP',
          presence: Presence.online,
        ),
        const Friend(
          id: 'f4',
          nickname: 'Mira',
          avatar: 'char:robot',
          code: 'MRA9TX',
          presence: Presence.online,
        ),
        const Friend(id: 'f3', nickname: 'Kaan', avatar: 'char:male_person', code: 'KAN3HW'),
      ],
    );
  }

  void _later(Duration d, void Function() f) => _timers.add(Timer(d, f));

  void _push(SocialEvent e) =>
      state = state.copyWith(events: [e, ...state.events].take(50).toList());

  SocialEvent _event(
    EventKind kind,
    String friendId, {
    bool incoming = true,
    String? roomCode,
    String? roomTitle,
  }) => SocialEvent(
    id: _nextId++,
    kind: kind,
    friendId: friendId,
    at: DateTime.now(),
    incoming: incoming,
    roomCode: roomCode,
    roomTitle: roomTitle,
  );

  /// Wakes the sample friends up. Called when the app shell appears; calling
  /// again does nothing.
  void start() {
    if (_started) return;
    _started = true;
    if (_remote != null) {
      _startPresence();
      return;
    }
    _later(const Duration(seconds: 25), () => _push(_event(EventKind.poke, 'f2')));
    _later(const Duration(seconds: 60), () {
      final code = RoomRules.newCode(_rnd);
      _setFriend(
        'f4',
        (f) => f.copyWith(presence: Presence.inRoom, roomCode: code, roomTitle: 'Sınav hazırlığı'),
      );
      _push(_event(EventKind.joinedRoom, 'f4', roomCode: code, roomTitle: 'Sınav hazırlığı'));
    });
    _later(const Duration(seconds: 45), () => _receive('f2', 4));
    _timers.add(
      Timer.periodic(const Duration(seconds: 120), (_) {
        final on = state.friends.where((f) => f.presence != Presence.offline).toList();
        if (on.isEmpty || _rnd.nextBool()) return;
        final f = on[_rnd.nextInt(on.length)];
        _push(_event(_rnd.nextBool() ? EventKind.coffee : EventKind.poke, f.id));
      }),
    );
  }

  void _setFriend(String id, Friend Function(Friend) change) {
    state = state.copyWith(friends: [for (final f in state.friends) f.id == id ? change(f) : f]);
  }

  bool canPoke(String friendId) => SocialRules.canPoke(state.events, friendId, DateTime.now());

  /// Sends a poke (false while the cooldown runs).
  bool poke(String friendId) {
    if (!canPoke(friendId)) return false;
    if (_remote != null) {
      _push(_event(EventKind.poke, friendId, incoming: false));
      unawaited(_remote!.send(friendId, 'poke').catchError((_) {}));
      return true;
    }
    _push(_event(EventKind.poke, friendId, incoming: false));
    _maybeAnswer(friendId);
    return true;
  }

  void sendCoffee(String friendId) {
    if (_remote != null) {
      unawaited(_remote!.send(friendId, 'coffee').catchError((_) {}));
      return;
    }
    _push(_event(EventKind.coffee, friendId, incoming: false));
    _maybeAnswer(friendId);
  }

  /// Online sample friends sometimes answer a few seconds later.
  void _maybeAnswer(String friendId) {
    final f = state.friend(friendId);
    if (f == null || f.presence == Presence.offline || _rnd.nextDouble() < 0.4) {
      return;
    }
    _later(
      Duration(seconds: 4 + _rnd.nextInt(5)),
      () => _push(_event(_rnd.nextBool() ? EventKind.poke : EventKind.coffee, friendId)),
    );
  }

  /// Sends [raw] to a friend. False when there is nothing to send.
  bool sendMessage(String friendId, String raw) {
    final text = SocialRules.cleanMessage(raw);
    final f = state.friend(friendId);
    if (text == null || f == null) return false;
    _addMessage(
      ChatMessage(
        id: _nextMsg++,
        friendId: friendId,
        at: DateTime.now(),
        mine: true,
        text: text,
        read: true,
      ),
    );
    // Online sample friends write back after a moment.
    if (f.presence != Presence.offline) {
      _later(Duration(seconds: 3 + _rnd.nextInt(4)), () => _receive(friendId, 1 + _rnd.nextInt(4)));
    }
    return true;
  }

  /// Sends one of the ready-made lines (1–4).
  void sendQuick(String friendId, int quick) {
    if (state.friend(friendId) == null) return;
    if (_remote != null) {
      unawaited(_remote!.send(friendId, 'line', quick: quick).catchError((_) {}));
      return;
    }
    _addMessage(ChatMessage(
      id: _nextMsg++,
      friendId: friendId,
      at: DateTime.now(),
      mine: true,
      quick: quick,
      read: true,
    ));
    _sampleReply(friendId);
  }

  /// Sends one of [quickEmoji].
  void sendEmoji(String friendId, String emoji) {
    if (!quickEmoji.contains(emoji) || state.friend(friendId) == null) return;
    if (_remote != null) {
      unawaited(_remote!.send(friendId, 'emoji', emoji: emoji).catchError((_) {}));
      return;
    }
    sendMessage(friendId, emoji);
  }

  void _sampleReply(String friendId) {
    if (state.friend(friendId)?.presence == Presence.offline) return;
    _later(Duration(seconds: 3 + _rnd.nextInt(4)), () => _receive(friendId, 1 + _rnd.nextInt(4)));
  }

  /// Leaves a heart in a friend's world (once); it also lands in your chat
  /// with them. False when already given.
  bool sendHeart(String friendId) {
    if (state.hearted.contains(friendId) || state.friend(friendId) == null) return false;
    state = state.copyWith(hearted: {...state.hearted, friendId});
    sendEmoji(friendId, '❤️');
    return true;
  }

  void _receive(String friendId, int reply) {
    if (state.friend(friendId) == null) return;
    final open = openChat == friendId;
    _addMessage(
      ChatMessage(
        id: _nextMsg++,
        friendId: friendId,
        at: DateTime.now(),
        mine: false,
        reply: reply,
        read: open,
      ),
    );
    if (!open) _push(_event(EventKind.message, friendId));
  }

  void _addMessage(ChatMessage m) {
    final all = [...state.messages, m];
    state = state.copyWith(messages: all.length > 500 ? all.sublist(all.length - 500) : all);
  }

  /// Marks a friend's messages, and the events announcing them, as read.
  void markChatRead(String friendId) {
    if (_remote != null) {
      _setSeen('social.chatSeen.$friendId');
      _rebuild();
      return;
    }
    if (state.unreadFrom(friendId) == 0) return;
    state = state.copyWith(
      messages: [
        for (final m in state.messages) m.friendId == friendId && !m.read ? m.markRead() : m,
      ],
      events: [
        for (final e in state.events)
          e.friendId == friendId && e.kind == EventKind.message && !e.read ? e.markRead() : e,
      ],
    );
  }

  /// Adds a friend by their code. Null for my own code, a malformed code or
  /// someone already on the list.
  Friend? addFriend(String raw) {
    final code = RoomRules.normalizeCode(raw);
    if (!RoomRules.isValidCode(code) || code == state.myCode) return null;
    if (state.friends.any((f) => f.code == code)) return null;
    final pick = _pool[code.codeUnits.fold(0, (a, c) => a + c) % _pool.length];
    final f = Friend(
      id: 'u$code',
      nickname: pick.$1,
      avatar: pick.$2,
      code: code,
      presence: Presence.online,
    );
    state = state.copyWith(friends: [...state.friends, f]);
    _push(_event(EventKind.friendAdded, f.id));
    return f;
  }

  /// Adds a friend by code, on the server when signed in.
  Future<Friend?> addFriendByCode(String raw) async {
    final r = _remote;
    if (r == null) return addFriend(raw);
    final code = RoomRules.normalizeCode(raw);
    if (!RoomRules.isValidCode(code) || code == state.myCode) return null;
    if (state.friends.any((f) => f.code == code)) return null;
    try {
      return await r.addByCode(code);
    } catch (_) {
      return null;
    }
  }

  /// Ends the friendship and stops them adding me again.
  Future<void> block(String id) async {
    if (_remote == null) return removeFriend(id);
    await _remote!.block(id);
  }

  Future<void> report(String id, String reason) async {
    await _remote?.report(id, reason);
  }

  void removeFriend(String id) {
    if (_remote != null) {
      unawaited(_remote!.removeFriend(id).catchError((_) {}));
      return;
    }
    _removeLocal(id);
  }

  void _removeLocal(String id) => state = state.copyWith(
    friends: state.friends.where((f) => f.id != id).toList(),
    messages: state.messages.where((m) => m.friendId != id).toList(),
  );

  void markAllRead() {
    if (_remote != null) _setSeen('social.seen');
    state = state.copyWith(events: [for (final e in state.events) e.read ? e : e.markRead()]);
  }

  // ---- Account -------------------------------------------------------------

  /// Signs in with Apple (or Google). False when cancelled or it failed.
  Future<bool> signIn({bool google = false}) async {
    final r = _remote;
    if (r == null) return false;
    try {
      final wasGuest = r.isGuest;
      suggestedName = await (google ? r.signInWithGoogle() : r.signInWithApple());
      // Linking a guest keeps the same user, so no auth event follows.
      if (wasGuest) await _onAuth(r.uid);
      return true;
    } catch (_) {
      return false;
    }
  }

  static const _guestNameKey = 'social.guestName';

  /// The name a guest sat at tables with last time.
  String? get guestName => ref.read(sharedPreferencesProvider).getString(_guestNameKey);

  /// Signs in as a guest named [name], to sit in rooms by their code.
  Future<bool> continueAsGuest(String name) async {
    final r = _remote;
    final n = name.trim();
    if (r == null || n.isEmpty || n.length > 20) return false;
    try {
      await r.signInAsGuest();
      await ref.read(sharedPreferencesProvider).setString(_guestNameKey, n);
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Signed in as a guest only.
  bool get isGuest => _remote?.isGuest ?? false;

  /// Sets (or changes) my nickname; creates my profile the first time.
  Future<bool> saveNickname(String raw) async {
    final r = _remote;
    final name = raw.trim();
    if (r == null || name.isEmpty || name.length > 20) return false;
    try {
      final p = await r.saveProfile(nickname: name, avatar: ref.read(myAvatarProvider));
      _goLive(p);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> signOut() async {
    final r = _remote;
    if (r == null) return;
    try {
      await r.setPresence(presence: 'offline');
    } catch (_) {}
    await r.signOut();
  }

  /// Deletes my profile, friends and signals, then the account. False when
  /// it failed (e.g. Apple's confirmation was cancelled).
  Future<bool> deleteAccount() async {
    final r = _remote;
    if (r == null) return false;
    try {
      _stopLive();
      await r.deleteAccount();
      return true;
    } catch (_) {
      return false;
    }
  }

  // ---- Live (Firebase) -----------------------------------------------------

  Future<void> _onAuth(Object? user) async {
    _stopLive();
    final r = _remote!;
    // A guest has no profile or friends: only rooms by code.
    if (user == null || r.uid == null || r.isGuest) {
      state = const SocialState(myCode: '', account: Account.signedOut);
      return;
    }
    unawaited(_syncBackup(r.uid!));
    unawaited(r
        .registerPush(lang: PlatformDispatcher.instance.locale.languageCode)
        .catchError((_) {}));
    try {
      final p = await r.myProfile();
      if (p == null) {
        state = const SocialState(myCode: '', account: Account.needsName);
      } else {
        // Keep the avatar in step with my character.
        _goLive(await r.saveProfile(nickname: p.nickname, avatar: ref.read(myAvatarProvider)));
      }
    } catch (_) {
      state = const SocialState(myCode: '', account: Account.needsName);
    }
  }

  CloudBackup? _backup;
  CloudBackup get _cloud =>
      _backup ??= CloudBackup(ref.read(databaseProvider), ref.read(sharedPreferencesProvider));

  /// Merges progress with the account's other devices (phone, tablet).
  Future<void> _syncBackup(String uid) async {
    try {
      if (await _cloud.sync(uid)) ref.invalidate(progressProvider);
    } catch (_) {}
  }

  void _uploadBackup() {
    final r = _remote;
    final uid = r?.uid;
    if (r == null || uid == null || r.isGuest) return;
    unawaited(_syncBackup(uid));
  }

  final _live = <StreamSubscription<Object?>>[];

  void _stopLive() {
    for (final s in _live) {
      s.cancel();
    }
    _live.clear();
    _in = const [];
    _out = const [];
  }

  void _goLive(Profile p) {
    _stopLive();
    final r = _remote!;
    state = SocialState(myCode: p.code, account: Account.signedIn, nickname: p.nickname);
    _live
      ..add(r.friends().listen((fs) => state = state.copyWith(friends: fs), onError: (_) {}))
      ..add(r.inbox().listen((s) {
        _in = s;
        _rebuild();
      }, onError: (_) {}))
      ..add(r.sent().listen((s) {
        _out = s;
        _rebuild();
      }, onError: (_) {}));
    _pushPresence();
  }

  DateTime _seen(String key) =>
      DateTime.fromMillisecondsSinceEpoch(ref.read(sharedPreferencesProvider).getInt(key) ?? 0);

  void _setSeen(String key) =>
      ref.read(sharedPreferencesProvider).setInt(key, DateTime.now().millisecondsSinceEpoch);

  /// Turns the stored signals into the events and chats the screens show.
  void _rebuild() {
    final seen = _seen('social.seen');
    final events = <SocialEvent>[];
    final chat = <ChatMessage>[];
    var n = 0;
    for (final s in [..._in, ..._out]..sort((a, b) => b.at.compareTo(a.at))) {
      final kind = switch (s.kind) {
        'poke' => EventKind.poke,
        'coffee' => EventKind.coffee,
        'added' => EventKind.friendAdded,
        _ => EventKind.message,
      };
      final isChat = s.kind == 'line' || s.kind == 'emoji';
      final chatSeen = _seen('social.chatSeen.${s.friendId}');
      final read = !s.incoming ||
          (isChat ? !s.at.isAfter(chatSeen) || openChat == s.friendId : !s.at.isAfter(seen));
      if (isChat) {
        chat.add(ChatMessage(
          id: ++n,
          friendId: s.friendId,
          at: s.at,
          mine: !s.incoming,
          quick: s.kind == 'line' ? (s.quick ?? 1) : null,
          text: s.kind == 'emoji' ? (s.emoji ?? '❤️') : null,
          read: read,
        ));
        if (!s.incoming) continue;
      } else if (!s.incoming && kind == EventKind.friendAdded) {
        continue;
      }
      events.add(SocialEvent(
        id: ++n,
        kind: kind,
        friendId: s.friendId,
        at: s.at,
        incoming: s.incoming,
        read: read,
      ));
    }
    state = state.copyWith(
      events: events.take(50).toList(),
      messages: chat.reversed.toList(),
    );
  }

  /// Keeps my presence and minutes fresh while the app is open.
  void _startPresence() {
    _life ??= AppLifecycleListener(
      onResume: () {
        _foreground = true;
        _pushPresence();
        // Pick up what was done on another device meanwhile.
        _uploadBackup();
      },
      onPause: () {
        _foreground = false;
        _pushPresence();
        _uploadBackup();
      },
    );
    ref.listen(timerControllerProvider.select((t) => t.active?.phase == Phase.focus), (_, _) {
      _pushPresence();
    });
    ref.listen(mySessionsProvider, (_, _) => _pushPresence());
    _timers.add(Timer.periodic(const Duration(minutes: 4), (_) {
      if (_foreground) _pushPresence();
    }));
  }

  void _pushPresence() {
    final r = _remote;
    if (r == null || state.account != Account.signedIn) return;
    final focusing = ref.read(timerControllerProvider).active?.phase == Phase.focus;
    final sessions = ref.read(mySessionsProvider).value;
    final now = DateTime.now();
    int? minutes(RankPeriod p) => sessions == null ? null : RankRules.minutesIn(sessions, p, now);
    int? today;
    if (sessions != null) {
      final start = DateTime(now.year, now.month, now.day);
      today = sessions.where((s) => !s.endedAt.isBefore(start)).fold<int>(0, (a, s) => a + s.minutes);
    }
    unawaited(r
        .setPresence(
          presence: focusing ? 'focusing' : (_foreground || _roomCode != null ? 'online' : 'offline'),
          today: today,
          week: minutes(RankPeriod.week),
          month: minutes(RankPeriod.month),
          total: minutes(RankPeriod.all),
          // A locked phone still sits at the table.
          roomCode: _roomCode,
          roomTitle: _roomTitle,
        )
        .catchError((_) {}));
  }

  /// Opens the room a friend is studying in and takes my seat there.
  Future<Room?> joinFriend(Friend f, {required String nickname, required String avatar}) async {
    final code = f.roomCode;
    if (code == null) return null;
    final service = ref.read(roomServiceProvider);
    if (service is LocalRoomService) {
      service.seedFriendRoom(
        code: code,
        title: f.roomTitle ?? f.nickname,
        host: (f.id, f.nickname, f.avatar),
      );
    }
    return service.join(code, nickname: nickname, avatar: avatar);
  }
}

final socialProvider = NotifierProvider<SocialController, SocialState>(SocialController.new);
