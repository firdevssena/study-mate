import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../catalog/data/catalog_repository.dart';
import '../../catalog/domain/catalog.dart';

/// Every sprite name a theme's scene may use (see assets/worlds/README.md).
Set<String> spriteNamesFor(StudyTheme theme) {
  final s = theme.scene;
  if (s == null) return const {};
  return {
    'plot_locked',
    'plot_empty',
    ?s.groundSprite,
    for (final l in theme.levels)
      if (l.sprite case final b?) ...[b, '${b}_foundation', '${b}_half', '${b}_wilted'],
    for (final d in s.decorations) ?d.sprite,
    for (final w in s.walkers) ?w.sprite,
  };
}

/// Loads the sprites that actually exist in the app bundle, keyed by
/// sprite name. Missing files are simply absent, and the scene draws the
/// emoji instead, so the app works before any art is added.
final sceneSpritesProvider =
    FutureProvider.family<Map<String, ui.Image>, String>((ref, themeId) async {
  final catalog = await ref.watch(catalogProvider.future);
  final theme = catalog.themeById(themeId);
  final spec = theme?.scene;
  if (theme == null || spec?.assetDir == null) return const {};

  final Set<String> bundled;
  try {
    bundled =
        (await AssetManifest.loadFromAssetBundle(rootBundle)).listAssets().toSet();
  } catch (_) {
    return const {};
  }

  final images = <String, ui.Image>{};
  for (final name in spriteNamesFor(theme)) {
    final path = spec!.assetPath(name)!;
    if (!bundled.contains(path)) continue;
    try {
      final data = await rootBundle.load(path);
      final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
      images[name] = (await codec.getNextFrame()).image;
    } catch (_) {
      // A broken file falls back to emoji like a missing one.
    }
  }
  ref.onDispose(() {
    for (final i in images.values) {
      i.dispose();
    }
  });
  return images;
});
