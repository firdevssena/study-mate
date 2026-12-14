import 'dart:ui' as ui;

import 'package:flutter/painting.dart' show AssetImage, ImageConfiguration;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart' show WidgetsBinding;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../catalog/data/catalog_repository.dart';
import '../../catalog/domain/catalog.dart';
import '../domain/town_plan.dart';

/// Every sprite name a theme's scene may use (see assets/worlds/README.md).
Set<String> spriteNamesFor(StudyTheme theme) {
  final iso = theme.scene;
  final free = theme.freeScene;
  if (iso == null && free == null) return const {};
  return {
    'plot_locked',
    'plot_empty',
    'plane',
    ?iso?.groundSprite,
    for (final l in theme.levels)
      if (l.sprite case final b?) ...[b, '${b}_foundation', '${b}_half', '${b}_wilted', '${b}_swim', '${b}_walk', if (theme.freeBuild) for (final r in [1, 2, 3]) '${b}_r$r'],
    for (final d in iso?.decorations ?? const <SceneDecoration>[]) ?d.sprite,
    if (theme.freeBuild)
      for (final k in TownPlan.decorKinds)
        for (final r in [1, 2, 3]) '${k}_r$r',
    for (final a in theme.ambient)
      for (final n in a.sprites)
        for (final suffix in ['', '_walk', '_swim', '_wave', '_toward']) 'ambient/$n$suffix',
    for (final d in free?.decorations ?? const <FreeDecoration>[]) ?d.sprite,
    if (free?.lanterns.isNotEmpty ?? false) 'lamp',
    // Orchard props and World Tour landmarks (drawn instead of emoji).
    if (theme.sceneType == SceneType.orchard) ...['sign', 'sprout', 'bucket', 'basket'],
    if (theme.sceneType == SceneType.orchard)
      for (final l in theme.levels)
        if (l.sprite case final k?)
          for (final s in ['', '_leaf', '_spring', '_autumn', '_winter', '_harvest']) 'tree_$k$s',
    if (theme.sceneType == SceneType.worldTour) 'world.jpg',
    if (theme.sceneType == SceneType.worldTour)
      for (final l in theme.levels) 'landmark_${l.id.split('.').last}',
  };
}

/// Where a theme's sprite [name] lives, or null without an asset folder.
String? spritePath(StudyTheme theme, String name) =>
    theme.scene?.assetPath(name) ?? theme.freeScene?.assetPath(name);

/// Loads the sprites that actually exist in the app bundle, keyed by
/// sprite name. Missing files are simply absent, and the scene draws the
/// emoji instead, so the app works before any art is added.
final sceneSpritesProvider =
    FutureProvider.family<Map<String, ui.Image>, String>((ref, themeId) async {
  final catalog = await ref.watch(catalogProvider.future);
  final theme = catalog.themeById(themeId);
  if (theme == null || spritePath(theme, 'x') == null) return const {};

  final Set<String> bundled;
  try {
    bundled =
        (await AssetManifest.loadFromAssetBundle(rootBundle)).listAssets().toSet();
  } catch (_) {
    return const {};
  }

  final dpr = WidgetsBinding.instance.platformDispatcher.views.first.devicePixelRatio;
  final images = <String, ui.Image>{};
  // Decoded side by side: a town has 100+ pictures (four turns each).
  await Future.wait([
    for (final name in spriteNamesFor(theme))
      if (bundled.contains(spritePath(theme, name)))
        () async {
          try {
            // Picks the @2x / @3x variant that matches the screen, if bundled.
            final key = await AssetImage(spritePath(theme, name)!)
                .obtainKey(ImageConfiguration(devicePixelRatio: dpr));
            final data = await rootBundle.load(key.name);
            final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
            images[name] = (await codec.getNextFrame()).image;
          } catch (_) {
            // A broken file falls back to emoji like a missing one.
          }
        }(),
  ]);
  ref.onDispose(() {
    for (final i in images.values) {
      i.dispose();
    }
  });
  return images;
});
