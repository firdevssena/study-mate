/// Friends and the small things they send each other: a poke, a coffee, a
/// "I'm in a room, come join". Pure data; the service decides who is real.
library;

/// Sorted by this order (later first): someone focusing or in a room tops
/// the list.
enum Presence { offline, online, focusing, inRoom }

class Friend {
  const Friend({
    required this.id,
    required this.nickname,
    required this.avatar,
    required this.code,
    this.presence = Presence.offline,
    this.roomCode,
    this.roomTitle,
    this.today,
    this.week,
    this.month,
    this.total,
  });
  final String id, nickname, avatar, code;

  /// Focus minutes a real friend shared: today, this week, this month, ever.
  /// Null for the sample friends, whose numbers are made up from their id.
  final int? today, week, month, total;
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
    today: today,
    week: week,
    month: month,
    total: total,
  );
}

enum EventKind { poke, coffee, joinedRoom, friendAdded, message }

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

/// One line in a chat with a friend. What I write is [text]; until accounts
/// exist the sample friends answer with one of the app's own lines, kept as
/// [reply] (1–4) so it shows in the reader's language.
class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.friendId,
    required this.at,
    required this.mine,
    this.text,
    this.reply,
    this.quick,
    this.read = false,
  }) : assert((text != null ? 1 : 0) + (reply != null ? 1 : 0) + (quick != null ? 1 : 0) == 1);
  final int id;
  final String friendId;
  final DateTime at;
  final bool mine;
  final String? text;
  final int? reply;

  /// One of the ready-made lines (1–4), shown in the reader's language.
  final int? quick;
  final bool read;

  ChatMessage markRead() => ChatMessage(
    id: id,
    friendId: friendId,
    at: at,
    mine: mine,
    text: text,
    reply: reply,
    quick: quick,
    read: true,
  );
}

/// samples: tests and previews. signedOut/needsName/signedIn: the real thing.
enum Account { samples, signedOut, needsName, signedIn }

class SocialState {
  const SocialState({
    required this.myCode,
    this.friends = const [],
    this.events = const [],
    this.messages = const [],
    this.hearted = const {},
    this.account = Account.samples,
    this.nickname,
  });
  final String myCode;

  /// Whether friends are real (signed in) or the built-in samples.
  final Account account;

  /// My name as friends see it, once signed in.
  final String? nickname;

  /// Friends whose world you left a heart in.
  final Set<String> hearted;
  final List<Friend> friends;

  /// Every chat, oldest first.
  final List<ChatMessage> messages;

  List<ChatMessage> chatWith(String friendId) =>
      messages.where((m) => m.friendId == friendId).toList();

  int unreadFrom(String friendId) =>
      messages.where((m) => m.friendId == friendId && !m.mine && !m.read).length;

  /// Newest first.
  final List<SocialEvent> events;

  int get unread => events.where((e) => e.incoming && !e.read).length;

  Friend? friend(String id) => friends.where((f) => f.id == id).firstOrNull;

  SocialState copyWith({
    List<Friend>? friends,
    List<SocialEvent>? events,
    List<ChatMessage>? messages,
    Set<String>? hearted,
    String? myCode,
    Account? account,
    String? nickname,
  }) => SocialState(
    myCode: myCode ?? this.myCode,
    account: account ?? this.account,
    nickname: nickname ?? this.nickname,
    hearted: hearted ?? this.hearted,
    friends: friends ?? this.friends,
    events: events ?? this.events,
    messages: messages ?? this.messages,
  );
}

class SocialRules {
  const SocialRules._();

  /// The longest message one can send.
  static const maxMessage = 500;

  /// A message as it will be sent: trimmed, capped; null when empty.
  static String? cleanMessage(String raw) {
    final t = raw.trim();
    if (t.isEmpty) return null;
    return t.length > maxMessage ? t.substring(0, maxMessage) : t;
  }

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
        .where((e) => !e.incoming && e.friendId == friendId && e.kind == EventKind.poke)
        .firstOrNull;
    return last == null || now.difference(last.at) >= pokeCooldown;
  }
}
