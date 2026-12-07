import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:study_mate/core/providers.dart';
import 'package:study_mate/features/rooms/presentation/parachute_jump.dart';
import 'package:study_mate/l10n/generated/app_localizations.dart';

Future<void> _open(WidgetTester tester) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(ProviderScope(
    overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
    child: MaterialApp(
      locale: const Locale('tr'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        DefaultWidgetsLocalizations.delegate,
      ],
      home: RepaintBoundary(
        child: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: TextButton(onPressed: () => playParachuteJump(context), child: const Text('jump')),
            ),
          ),
        ),
      ),
    ),
  ));
  await tester.tap(find.text('jump'));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
}

void main() {
  testWidgets('the jump plays, says goodbye and closes by itself', (tester) async {
    await _open(tester);
    expect(find.byType(ParachuteJump), findsOneWidget);
    await tester.pump(ParachuteJump.length * 0.6);
    expect(find.text('Yerde görüşürüz! 🪂'), findsOneWidget);
    await tester.pump(ParachuteJump.length * 0.5);
    await tester.pumpAndSettle();
    expect(find.byType(ParachuteJump), findsNothing);
  });

  testWidgets('a tap skips it', (tester) async {
    await _open(tester);
    await tester.pump(const Duration(milliseconds: 600));
    await tester.tapAt(const Offset(100, 100));
    await tester.pumpAndSettle();
    expect(find.byType(ParachuteJump), findsNothing);
  });
}
