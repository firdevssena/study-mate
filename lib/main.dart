import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/providers.dart';
import 'data/legacy_ids.dart';
import 'features/social/application/social_controller.dart';
import 'features/social/data/firebase_social.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  await migrateLegacyPrefs(prefs);
  // Friends need Firebase; everything else works without it (offline too).
  FirebaseSocial? social;
  try {
    await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
    social = FirebaseSocial();
  } catch (_) {}
  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        socialBackendProvider.overrideWithValue(social),
      ],
      child: const StudyMateApp(),
    ),
  );
}
