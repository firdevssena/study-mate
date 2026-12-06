import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study_mate/features/rooms/data/room_service.dart';
import 'package:study_mate/features/social/application/social_controller.dart';
import 'package:study_mate/features/social/domain/social.dart';

void main() {
  test('friends in a room come first, then online, then offline', () {
    const a = Friend(id: 'a', nickname: 'A', avatar: '', code: 'AAAAAA');
    const b = Friend(
      id: 'b',
      nickname: 'B',
      avatar: '',
      code: 'BBBBBB',
      presence: Presence.online,
    );
    const c = Friend(
      id: 'c',
      nickname: 'C',
      avatar: '',
      code: 'CCCCCC',
      presence: Presence.inRoom,
    );
    expect(SocialRules.sorted([a, b, c]).map((f) => f.id), ['c', 'b', 'a']);
  });

  test('a poke has a cooldown per friend', () {
    final c = ProviderContainer();
    addTearDown(c.dispose);
    final s = c.read(socialProvider.notifier);
    expect(s.poke('f2'), isTrue);
    expect(s.poke('f2'), isFalse);
    expect(s.poke('f3'), isTrue);
    final sent = c.read(socialProvider).events.where((e) => !e.incoming);
    expect(sent.length, 2);
    expect(c.read(socialProvider).unread, 0);
  });

  test('adding a friend by code, not my own or twice', () {
    final c = ProviderContainer();
    addTearDown(c.dispose);
    final s = c.read(socialProvider.notifier);
    final mine = c.read(socialProvider).myCode;
    expect(s.addFriend(mine), isNull);
    expect(s.addFriend('nope'), isNull);
    final f = s.addFriend('q7p-2km');
    expect(f, isNotNull);
    expect(f!.code, 'Q7P2KM');
    expect(s.addFriend('Q7P2KM'), isNull);
    expect(c.read(socialProvider).events.first.kind, EventKind.friendAdded);
  });

  test("joining a friend opens their named room with them in it", () async {
    final c = ProviderContainer();
    addTearDown(c.dispose);
    final ela = c
        .read(socialProvider)
        .friends
        .firstWhere((f) => f.presence == Presence.inRoom);
    final room = await c
        .read(socialProvider.notifier)
        .joinFriend(ela, nickname: 'Ben', avatar: 'x');
    expect(room!.title, ela.roomTitle);
    expect(room.members.any((m) => m.id == ela.id), isTrue);
    expect(room.me, isNotNull);
    expect(room.startedAt, isNotNull);
    await c.read(roomServiceProvider).leave(room.code);
  });
}
