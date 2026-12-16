import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:study_mate/core/providers.dart';
import 'package:study_mate/data/app_database.dart';
import 'package:study_mate/features/rooms/data/room_service.dart';
import 'package:study_mate/features/rooms/presentation/room_screen.dart';
import 'package:study_mate/features/rooms/presentation/together_screen.dart';
import 'package:study_mate/l10n/generated/app_localizations.dart';

void main() {
  for (final (scale, size) in const [(1.0, Size(360, 640)), (1.6, Size(412, 915))]) {
    testWidgets('the host picks the café time (text ×$scale)', (tester) async {
      tester.view.physicalSize = size * 3;
      tester.view.devicePixelRatio = 3;
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      SharedPreferences.setMockInitialValues({'room.sound': false});
      final prefs = await SharedPreferences.getInstance();
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final service = LocalRoomService();
      String? code;
      final router = GoRouter(
        routes: [
          GoRoute(path: '/', builder: (_, _) => const TogetherScreen()),
          GoRoute(
            path: '/room/:code',
            builder: (_, s) {
              code = s.pathParameters['code'];
              return RoomScreen(code: code!);
            },
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            databaseProvider.overrideWithValue(db),
            roomServiceProvider.overrideWithValue(service),
          ],
          child: MaterialApp.router(
            locale: const Locale('tr'),
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
              DefaultWidgetsLocalizations.delegate,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            routerConfig: router,
          ),
        ),
      );
      Future<void> settle() async {
        for (var i = 0; i < 5; i++) {
          await tester.pump(const Duration(milliseconds: 200));
        }
      }

      await settle();
      await tester.tap(find.byIcon(Icons.add_circle_rounded).first);
      await settle();
      await tester.tap(find.text('Kafede çalış'));
      await settle();
      Future<void> press(String tip) async {
        final b = find.byTooltip(tip);
        await tester.ensureVisible(b);
        await tester.pump();
        await tester.tap(b);
        await tester.pump();
      }

      final l = await AppLocalizations.delegate.load(const Locale('tr'));
      await press('${l.roomFocus} +');
      await press('${l.roomBreak} +');
      await press('${l.roomRounds} −');
      await tester.tap(find.text(l.roomCreate));
      await settle();
      expect(code, isNotNull);
      expect(find.text('30:00'), findsOneWidget);
      expect(find.textContaining('3 × 30'), findsOneWidget);
      final room = await service.resume(code!);
      expect(room!.plan.map((s) => s.minutes), [30, 10, 30, 10, 30]);
      await service.leave(code!);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 10));
    });
  }
}
