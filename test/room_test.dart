import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:study_mate/features/rooms/data/room_service.dart';
import 'package:study_mate/features/rooms/domain/room.dart';

void main() {
  group('flight duration', () {
    test('distance = duration, 100 km per minute', () {
      final km = RoomRules.distance(airportById('istanbul')!, airportById('paris')!);
      expect(km, closeTo(2250, 60));
      expect(RoomRules.flightMinutes(km), inInclusiveRange(21, 24));
    });
    test('clamped to 10..180', () {
      expect(RoomRules.flightMinutes(150), 10);
      expect(RoomRules.flightMinutes(30000), 180);
    });
    test('long flights split into even legs with layovers', () {
      final plan = RoomRules.flightPlan(90);
      expect([for (final s in plan) (s.focus, s.minutes)], [(true, 45), (false, 10), (true, 45)]);
      expect(RoomRules.focusMinutesOf(RoomRules.flightPlan(101)), 101);
      expect(RoomRules.flightPlan(40), hasLength(1));
    });
  });

  group('shared clock', () {
    final plan = RoomRules.cafePlan();
    final t0 = DateTime(2026, 1, 1, 10);
    test('not started', () {
      final c = RoomRules.clock(plan, null, t0);
      expect(c.progress, 0);
      expect(c.remaining, const Duration(minutes: 25));
    });
    test('in the first break', () {
      final c = RoomRules.clock(plan, t0, t0.add(const Duration(minutes: 27)));
      expect(c.segment!.focus, isFalse);
      expect(c.remaining, const Duration(minutes: 3));
    });
    test('finished', () {
      expect(RoomRules.clock(plan, t0, t0.add(const Duration(minutes: 115))).finished, isTrue);
    });
    test('focus done skips breaks', () {
      expect(RoomRules.focusDone(plan, t0, t0.add(const Duration(minutes: 40))), 35);
    });
  });

  group('invite codes', () {
    test('new codes are valid and unambiguous', () {
      final r = Random(1);
      for (var i = 0; i < 50; i++) {
        final c = RoomRules.newCode(r);
        expect(RoomRules.isValidCode(c), isTrue);
        expect(c, isNot(contains('O')));
      }
    });
    test('normalizes input', () {
      expect(RoomRules.normalizeCode(' k7p-2qm '), 'K7P2QM');
      expect(RoomRules.isValidCode('K7P2Q'), isFalse);
      expect(RoomRules.isValidCode('K0P2QM'), isFalse);
    });
  });

  group('local service', () {
    test('create, start, and leaving affects only me', () async {
      final s = LocalRoomService(random: Random(2));
      final room = await s.createFlight(nickname: 'Sen', avatar: '🐨', fromId: 'istanbul', toId: 'tokyo');
      expect(room.plan.where((p) => p.focus).length, 2);
      final seen = <Room>[];
      final sub = s.watch(room.code).listen(seen.add);
      await s.start(room.code);
      await s.leave(room.code);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(seen.last.me!.status, MemberStatus.left);
      expect(seen.last.startedAt, isNotNull);
      await sub.cancel();
    });
    test('join rejects malformed codes', () async {
      final s = LocalRoomService();
      expect(await s.join('abc', nickname: 'x', avatar: 'y'), isNull);
      final r = await s.join('K7P2QM', nickname: 'x', avatar: 'y');
      expect(r!.members.where((m) => m.isMe), hasLength(1));
      await s.leave(r.code);
    });
  });
}
