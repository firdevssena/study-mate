/// Friends and the small things they send each other: a poke, a coffee, a
/// "I'm in a room, come join". Pure data; the service decides who is real.
library;

enum Presence { offline, online, inRoom }

class Friend {
  const Friend({
    required this.id,
    required this.nickname,
    required this.avatar,
    required this.code,
    this.presence = Presence.offline,
    this.roomCode,
    this.roomTitle,
  });
  final String id, nickname, avatar, code;
  final Presence presence;

  /// Set while [presence] is [Presence.inRoom].
  final String? roomCode, roomTitle;

  Friend copyWith({
    Presence? presence,
    String? roomCode,
    String? roomTitle,
    bool clearRoom = false,
  }) => Friend(
    id: id,
    nickname: nickname,
    avatar: avatar,
    code: code,
    presence: presence ?? this.presence,
    roomCode: clearRoom ? null : (roomCode ?? this.roomCode),
    roomTitle: clearRoom ? null : (roomTitle ?? this.roomTitle),
  );
}

enum EventKind { poke, coffee, joinedRoom, friendAdded }

class SocialEvent {
  const SocialEvent({
    required this.id,
    required this.kind,
    required this.friendId,
    required this.at,
    this.roomCode,
    this.roomTitle,
    this.incoming = true,
    this.read = false,
  });
  final int id;
  final EventKind kind;
  final String friendId;
  final DateTime at;
  final String? roomCode, roomTitle;

  /// False for what I sent (shown as "you poked Ela").
  final bool incoming;
  final bool read;

  SocialEvent markRead() => SocialEvent(
    id: id,
    kind: kind,
    friendId: friendId,
    at: at,
    roomCode: roomCode,
    roomTitle: roomTitle,
    incoming: incoming,
    read: true,
  );
}

class SocialState {
  const SocialState({
    required this.myCode,
    this.friends = const [],
    this.events = const [],
  });
  final String myCode;
  final List<Friend> friends;

  /// Newest first.
  final List<SocialEvent> events;

  int get unread => events.where((e) => e.incoming && !e.read).length;

  Friend? friend(String id) => friends.where((f) => f.id == id).firstOrNull;

  SocialState copyWith({List<Friend>? friends, List<SocialEvent>? events}) =>
      SocialState(
        myCode: myCode,
        friends: friends ?? this.friends,
        events: events ?? this.events,
      );
}

class SocialRules {
  const SocialRules._();

  /// One poke per friend per this long, so nobody gets spammed.
  static const pokeCooldown = Duration(seconds: 30);

  /// Friends: in a room first, then online, then offline; by name inside.
  static List<Friend> sorted(List<Friend> fs) => [...fs]
    ..sort((a, b) {
      final p = b.presence.index.compareTo(a.presence.index);
      return p != 0 ? p : a.nickname.compareTo(b.nickname);
    });

  /// Whether I may poke [friendId] again at [now].
  static bool canPoke(List<SocialEvent> events, String friendId, DateTime now) {
    final last = events
        .where(
          (e) =>
              !e.incoming && e.friendId == friendId && e.kind == EventKind.poke,
        )
        .firstOrNull;
    return last == null || now.difference(last.at) >= pokeCooldown;
  }
}
