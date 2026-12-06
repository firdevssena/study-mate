import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/tour_map.dart';

/// The World Tour geography. Decoded once; if the asset is missing the map
/// shows only the ocean and the cities, so the tour still works.
final tourMapProvider = FutureProvider<TourMap>((ref) async {
  try {
    final raw = await rootBundle.loadString('assets/worlds/countries/map.json');
    final map = TourMap.fromJson(jsonDecode(raw) as Map<String, Object?>);
    TourMap.current = map;
    return map;
  } catch (_) {
    return const TourMap();
  }
});
