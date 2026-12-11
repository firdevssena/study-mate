import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:study_mate/features/rooms/data/flight_log.dart';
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
    test('join rejects malformed and unknown codes, never fakes a room', () async {
      final s = LocalRoomService();
      expect(await s.join('abc', nickname: 'x', avatar: 'y'), isNull);
      expect(await s.join('K7P2QM', nickname: 'x', avatar: 'y'), isNull);
      final made = await s.createCafe(nickname: 'x', avatar: 'y', title: 't');
      final r = await s.join(made.code.toLowerCase(), nickname: 'x', avatar: 'y');
      expect(r!.members.where((m) => m.isMe), hasLength(1));
      await s.leave(r.code);
    });
  });

  test('first landing per city makes the stamp; json round-trips', () {
    final a = Landing(fromId: 'istanbul', toId: 'paris', at: DateTime(2026, 1, 1), km: 2250);
    final b = Landing(fromId: 'rome', toId: 'paris', at: DateTime(2026, 2, 1), km: 1100);
    final c = Landing(fromId: 'paris', toId: 'tokyo', at: DateTime(2026, 3, 1), km: 9700);
    final first = FlightLog.firstLandings([a, b, c]);
    expect(first, {'paris': DateTime(2026, 1, 1), 'tokyo': DateTime(2026, 3, 1)});
    final back = Landing.fromJson(a.toJson());
    expect((back.toId, back.at, back.km), (a.toId, a.at, a.km));
  });

  test('cabin announcements fall on their moments', () {
    final plan = RoomRules.flightPlan(90); // 45 + 10 + 45
    final t0 = DateTime(2026, 1, 1, 9);
    String? at(int s) =>
        RoomRules.announcement(plan, t0, t0.add(Duration(seconds: s)));
    expect(RoomRules.announcement(plan, null, t0), isNull);
    expect(at(5), 'takeoff');
    expect(at(30), isNull);
    expect(at(65), 'cruise');
    expect(at(45 * 60 + 5), 'layover1');
    expect(at(30 * 60), isNull);
    expect(at(100 * 60 - 175), 'landing');
  });

  test('leaving early keeps only fully finished focus rounds', () {
    final plan = RoomRules.cafePlan(); // 25 5 25 5 25 5 25
    final t0 = DateTime(2026, 1, 1, 10);
    int at(int m) => RoomRules.finishedFocusMinutes(plan, t0, t0.add(Duration(minutes: m)));
    expect(at(0), 0);
    expect(at(24), 0);
    expect(at(25), 25);
    expect(at(40), 25); // walked out of round 2
    expect(at(55), 50);
    expect(at(115), 100);
  });
}
