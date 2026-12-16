import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:study_mate/core/providers.dart';
import 'package:study_mate/features/rooms/application/active_room.dart';
import 'package:study_mate/features/rooms/data/room_service.dart';
import 'package:study_mate/features/rooms/domain/room.dart';

/// Opens the home page as a fresh launch would, with [seat] remembered.
Future<SharedPreferences> _launch(
  WidgetTester tester,
  RoomService service, {
  required String? seat,
  DateTime? savedAt,
}) async {
  SharedPreferences.setMockInitialValues({
    'room.active.code': ?seat,
    if (seat != null) 'room.active.at': (savedAt ?? DateTime.now()).millisecondsSinceEpoch,
  });
  final prefs = await SharedPreferences.getInstance();
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (_, _) => const RoomResumeHost(child: Scaffold(body: Text('home'))),
      ),
      GoRoute(
        path: '/room/:code',
        builder: (_, s) => Scaffold(body: Text('room ${s.pathParameters['code']}')),
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        roomServiceProvider.overrideWithValue(service),
      ],
      child: MaterialApp.router(routerConfig: router),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
  return prefs;
}

class _Offline extends LocalRoomService {
  @override
  Future<Room?> resume(String code) => throw StateError('offline');
}

void main() {
  testWidgets('a launch after the system closed the app returns to my seat', (tester) async {
    final s = LocalRoomService();
    final room = await s.createCafe(nickname: 'x', avatar: 'y', title: 't');
    await _launch(tester, s, seat: room.code);
    expect(find.text('room ${room.code}'), findsOneWidget);
    await s.leave(room.code);
  });

  testWidgets('a room I left or an old seat is not reopened', (tester) async {
    final s = LocalRoomService();
    final gone = await s.createCafe(nickname: 'x', avatar: 'y', title: 't');
    await s.leave(gone.code);
    final prefs = await _launch(tester, s, seat: gone.code);
    expect(find.text('home'), findsOneWidget);
    expect(prefs.getString('room.active.code'), isNull);
  });

  testWidgets('an old seat is forgotten', (tester) async {
    final s = LocalRoomService();
    final room = await s.createCafe(nickname: 'x', avatar: 'y', title: 't');
    await _launch(tester, s, seat: room.code, savedAt: DateTime.now().subtract(const Duration(hours: 13)));
    expect(find.text('home'), findsOneWidget);
    await s.leave(room.code);
  });

  testWidgets('offline keeps the seat for the next launch', (tester) async {
    final prefs = await _launch(tester, _Offline(), seat: 'K7P2QM');
    expect(find.text('home'), findsOneWidget);
    expect(prefs.getString('room.active.code'), 'K7P2QM');
  });

  test('the host sets the rounds everyone follows', () async {
    final s = LocalRoomService();
    final room = await s.createCafe(
      nickname: 'x',
      avatar: 'y',
      title: 't',
      plan: const CafePlan(focus: 50, rest: 10, rounds: 2),
    );
    expect(room.plan.map((p) => (p.focus, p.minutes)), [(true, 50), (false, 10), (true, 50)]);
    await s.leave(room.code);
    expect(const CafePlan().copyWith(focus: 500, rest: 0, rounds: 99).segments, hasLength(15));
    expect(const CafePlan(rounds: 1).segments, hasLength(1));
  });
}
