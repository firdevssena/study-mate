import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'dart:async' show unawaited;
import 'dart:ui' show PlatformDispatcher;

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/system_ui.dart';
import 'core/providers.dart';
import 'data/legacy_ids.dart';
import 'features/social/application/social_controller.dart';
import 'features/social/data/firebase_social.dart';
import 'firebase_options.dart';
import 'core/ads.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  await migrateLegacyPrefs(prefs);
  // Friends need Firebase; everything else works without it (offline too).
  FirebaseSocial? social;
  try {
    await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
    social = FirebaseSocial();
    // Crash reports from real phones (not from debug runs).
    final crashes = FirebaseCrashlytics.instance;
    await crashes.setCrashlyticsCollectionEnabled(!kDebugMode);
    FlutterError.onError = crashes.recordFlutterFatalError;
    PlatformDispatcher.instance.onError = (e, st) {
      crashes.recordError(e, st, fatal: true);
      return true;
    };
  } catch (_) {}
  applyDefaultSystemUi();
  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        socialBackendProvider.overrideWithValue(social),
      ],
      child: const StudyMateApp(),
    ),
  );
  // Ask for ad consent once at launch (only shown where the law needs it).
  unawaited(Ads.prepare());
}
