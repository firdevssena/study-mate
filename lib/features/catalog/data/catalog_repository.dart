import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/catalog.dart';

/// Where the catalog comes from. Phase 3 adds a Firestore-backed source
/// (with this bundled asset as offline fallback) without touching callers.
abstract interface class CatalogSource {
  Future<Catalog> load();
}

class AssetCatalogSource implements CatalogSource {
  const AssetCatalogSource({this.path = 'assets/catalog/catalog.json'});
  final String path;

  @override
  Future<Catalog> load() async {
    final raw = await rootBundle.loadString(path);
    return Catalog.fromJson(jsonDecode(raw) as Map<String, Object?>);
  }
}

final catalogSourceProvider =
    Provider<CatalogSource>((ref) => const AssetCatalogSource());

final catalogProvider = FutureProvider<Catalog>(
  (ref) => ref.watch(catalogSourceProvider).load(),
);
