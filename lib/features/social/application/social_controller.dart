import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../rooms/data/room_service.dart';
import '../../rooms/domain/room.dart';
import '../domain/social.dart';

/// Friends, pokes and coffees. Until accounts exist (Phase 3, Firebase) the
/// friends are friendly samples who poke back; the screens and rules stay
/// the same when real people replace them.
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

  @override
  SocialState build() {
    _rnd = math.Random();
    ref.onDispose(() {
      for (final t in _timers) {
        t.cancel();
      }
      _timers.clear();
      _started = false;
    });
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
    _push(_event(EventKind.poke, friendId, incoming: false));
    _maybeAnswer(friendId);
    return true;
  }

  void sendCoffee(String friendId) {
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

  /// Leaves a heart in a friend's world (once); it also lands in your chat
  /// with them. False when already given.
  bool sendHeart(String friendId) {
    if (state.hearted.contains(friendId) || state.friend(friendId) == null) return false;
    state = state.copyWith(hearted: {...state.hearted, friendId});
    sendMessage(friendId, '❤️');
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

  void removeFriend(String id) => state = state.copyWith(
    friends: state.friends.where((f) => f.id != id).toList(),
    messages: state.messages.where((m) => m.friendId != id).toList(),
  );

  void markAllRead() =>
      state = state.copyWith(events: [for (final e in state.events) e.read ? e : e.markRead()]);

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
