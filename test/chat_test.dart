import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:fake_async/fake_async.dart';
import 'package:material_ui/material_ui.dart';
import 'package:study_mate/features/social/presentation/chat_screen.dart';
import 'package:study_mate/l10n/generated/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study_mate/features/social/application/social_controller.dart';
import 'package:study_mate/features/social/domain/social.dart';

void main() {
  test('messages are trimmed, capped, and never empty', () {
    expect(SocialRules.cleanMessage('   '), isNull);
    expect(SocialRules.cleanMessage('  hi  '), 'hi');
    expect(SocialRules.cleanMessage('a' * 900)!.length, SocialRules.maxMessage);
  });

  test('an online friend writes back; reading the chat clears the badge', () {
    fakeAsync((async) {
      final c = ProviderContainer();
      final s = c.read(socialProvider.notifier);
      expect(s.sendMessage('f2', ''), isFalse);
      expect(s.sendMessage('f2', 'Selam!'), isTrue);
      expect(c.read(socialProvider).chatWith('f2').single.text, 'Selam!');

      async.elapse(const Duration(seconds: 8));
      final st = c.read(socialProvider);
      expect(st.chatWith('f2').last.mine, isFalse);
      expect(st.unreadFrom('f2'), 1);
      expect(st.events.first.kind, EventKind.message);
      expect(st.unread, 1);

      s.markChatRead('f2');
      expect(c.read(socialProvider).unreadFrom('f2'), 0);
      expect(c.read(socialProvider).unread, 0);
      c.dispose();
    });
  });

  test('with the chat open, answers arrive read and raise no event', () {
    fakeAsync((async) {
      final c = ProviderContainer();
      final s = c.read(socialProvider.notifier)..openChat = 'f4';
      s.sendMessage('f4', 'Ne çalışıyorsun?');
      async.elapse(const Duration(seconds: 8));
      final st = c.read(socialProvider);
      expect(st.chatWith('f4').length, 2);
      expect(st.unreadFrom('f4'), 0);
      expect(st.events, isEmpty);
      c.dispose();
    });
  });

  test('offline friends do not answer, and removing a friend drops the chat', () {
    fakeAsync((async) {
      final c = ProviderContainer();
      final s = c.read(socialProvider.notifier);
      s.sendMessage('f3', 'Orada mısın?');
      async.elapse(const Duration(seconds: 20));
      expect(c.read(socialProvider).chatWith('f3').length, 1);
      s.removeFriend('f3');
      expect(c.read(socialProvider).messages, isEmpty);
      c.dispose();
    });
  });

  testWidgets('the chat screen sends typed and quick lines', (tester) async {
    final c = ProviderContainer();
    addTearDown(c.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: c,
      child: const MaterialApp(
        locale: Locale('tr'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
          DefaultWidgetsLocalizations.delegate,
        ],
        home: ChatScreen(friendId: 'f2'),
      ),
    ));
    await tester.pump();
    expect(find.text('Deniz ile selamlaş 👋'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '  Merhaba  ');
    await tester.tap(find.byTooltip('Gönder'));
    await tester.pump();
    expect(find.text('Merhaba'), findsOneWidget);

    await tester.tap(find.text('Mola mı? ☕'));
    await tester.pump();
    expect(find.text('Mola mı? ☕'), findsNWidgets(2));

    await tester.pump(const Duration(seconds: 10));
    final theirs = c.read(socialProvider).chatWith('f2').where((m) => !m.mine);
    expect(theirs, isNotEmpty);
    expect(c.read(socialProvider).unreadFrom('f2'), 0);
  });
}
