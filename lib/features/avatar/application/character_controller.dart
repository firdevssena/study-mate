import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../domain/character.dart';

/// My character, remembered on the device (and, with accounts, sent along
/// when I join a room).
class CharacterController extends Notifier<Character> {
  static const _key = 'avatar.character';

  @override
  Character build() {
    final raw = ref.watch(sharedPreferencesProvider).getString(_key);
    return (raw == null ? null : Character.decode(raw)) ??
        Character.presets['char:female_adventurer']!;
  }

  Future<void> set(Character c) async {
    state = c;
    await ref.read(sharedPreferencesProvider).setString(_key, c.encode());
  }
}

final characterProvider = NotifierProvider<CharacterController, Character>(
  CharacterController.new,
);

/// The avatar value I show in rooms and to friends.
final myAvatarProvider = Provider<String>(
  (ref) => ref.watch(characterProvider).encode(),
);
