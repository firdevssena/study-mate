import 'dart:convert';
import 'dart:io';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study_mate/features/catalog/domain/catalog.dart';
import 'package:study_mate/features/social/application/social_controller.dart';
import 'package:study_mate/features/social/domain/friend_world.dart';
import 'package:study_mate/features/world/domain/ambient.dart';
import 'package:study_mate/features/world/domain/world_scene.dart';

void main() {
  final catalog = Catalog.fromJson(
      jsonDecode(File('assets/catalog/catalog.json').readAsStringSync()) as Map<String, Object?>);

  test('a friend always has the same, partly built world', () {
    final c = ProviderContainer();
    for (final f in c.read(socialProvider).friends) {
      final a = FriendWorld.of(f, catalog), b = FriendWorld.of(f, catalog);
      expect(a.theme.id, b.theme.id);
      expect(a.theme.sceneType, isNot(SceneType.worldTour));
      final scene = a.scene(DateTime(2026, 12, 7));
      expect(scene.plots.where((p) => p.status == PlotStatus.built), isNotEmpty);
      expect(scene.plots.any((p) => p.status == PlotStatus.construction), isFalse);
    }
    c.dispose();
  });

  test('a heart is left once and shows up in the chat', () {
    fakeAsync((async) {
      final c = ProviderContainer();
      final s = c.read(socialProvider.notifier);
      expect(s.sendHeart('f2'), isTrue);
      expect(s.sendHeart('f2'), isFalse);
      expect(s.sendHeart('nobody'), isFalse);
      expect(c.read(socialProvider).hearted, {'f2'});
      expect(c.read(socialProvider).chatWith('f2').single.text, '❤️');
      async.elapse(const Duration(seconds: 8));
      c.dispose();
    });
  });

  test('the sky darkens through the evening and lightens at dawn', () {
    expect(AmbientRules.darkness(DateTime(2026, 1, 1, 12)), 0);
    expect(AmbientRules.darkness(DateTime(2026, 1, 1, 19, 30)), closeTo(0.5, 1e-9));
    expect(AmbientRules.darkness(DateTime(2026, 1, 1, 23)), 1);
    expect(AmbientRules.darkness(DateTime(2026, 1, 1, 3)), 1);
    expect(AmbientRules.darkness(DateTime(2026, 1, 1, 6)), closeTo(0.5, 1e-9));
  });
}
