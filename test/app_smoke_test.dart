import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:study_mate/app.dart';
import 'package:study_mate/core/providers.dart';
import 'package:study_mate/data/app_database.dart';
import 'package:study_mate/features/catalog/data/catalog_repository.dart';
import 'package:study_mate/features/catalog/domain/catalog.dart';
import 'package:study_mate/features/timer/data/notification_service.dart';

class _Cat implements CatalogSource {
  @override
  Future<Catalog> load() async => Catalog.fromJson(
      jsonDecode(File('assets/catalog/catalog.json').readAsStringSync())
          as Map<String, Object?>);
}

class _NoNotif implements SessionNotifier {
  @override
  Future<void> cancelSessionEnd() async {}
  @override
  Future<void> init() async {}
  @override
  Future<void> requestPermission() async {}
  @override
  Future<void> scheduleSessionEnd(
      {required DateTime at, required String title, required String body}) async {}
}

void main() {
  for (final lang in ['tr', 'en']) {
    testWidgets('onboarding → focus → all tabs ($lang)', (tester) async {
      tester.view.physicalSize = const Size(360 * 3, 640 * 3); // small phone
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      SharedPreferences.setMockInitialValues({'ui.locale': lang, 'focus.fullscreen': false});
      final prefs = await SharedPreferences.getInstance();
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      await tester.pumpWidget(ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          databaseProvider.overrideWithValue(db),
          catalogSourceProvider.overrideWithValue(_Cat()),
          sessionNotifierProvider.overrideWithValue(_NoNotif()),
        ],
        child: const StudyMateApp(),
      ));
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
      await tester.pump();

      // Intro pages: skip straight to choosing a world.
      await tester.tap(find.text(lang == 'tr' ? 'Atla' : 'Skip'));
      for (var i = 0; i < 5; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
        await tester.pump(const Duration(milliseconds: 200));
      }

      // Onboarding: pick the first theme.
      expect(find.text(lang == 'tr' ? 'Dünyanı seç' : 'Choose your world'), findsOneWidget);
      await tester.tap(find.text(lang == 'tr' ? 'Meyve Bahçesi' : 'Fruit Garden'));
      await tester.pump();
      await tester.tap(find.text(lang == 'tr' ? 'Devam' : 'Continue'));
      for (var i = 0; i < 5; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
        await tester.pump(const Duration(milliseconds: 100));
      }

      await tester.pump(const Duration(seconds: 1)); // page transition
      expect(find.text('25:00'), findsOneWidget);
      // The start button must be visible without scrolling on a small phone.
      final startBtn = find.text(lang == 'tr' ? 'Başlat' : 'Start');
      expect(tester.getRect(startBtn).bottom, lessThan(640 - 80));
      await tester.tap(startBtn);
      for (var i = 0; i < 3; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
        await tester.pump(const Duration(milliseconds: 500));
      }
      expect(find.text(lang == 'tr' ? 'Duraklat' : 'Pause'), findsOneWidget);

      for (final tab in lang == 'tr'
          ? ['Dünyam', 'İstatistik', 'Ayarlar']
          : ['My World', 'Stats', 'Settings']) {
        await tester.tap(find.text(tab).last);
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
        await tester.pump(const Duration(milliseconds: 300));
      }
      expect(tester.takeException(), isNull);

      // Dispose the tree so periodic timers stop.
      await tester.pumpWidget(const SizedBox());
    });
  }
}
