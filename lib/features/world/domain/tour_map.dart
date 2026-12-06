/// Real-world geography for the World Tour map, built from Natural Earth
/// (public domain) by tool/build_world_map.py. Shapes are normalised (0–1)
/// map points in the same projection as [TourRules.project].
library;

typedef Shape = List<(double, double)>;

class TourMap {
  const TourMap({
    this.land = const [],
    this.lakes = const [],
    this.glaciers = const [],
    this.deserts = const [],
    this.mountains = const [],
    this.borders = const [],
    this.rivers = const [],
  });

  factory TourMap.fromJson(Map<String, Object?> j) {
    final q = (j['q'] as num?)?.toDouble() ?? 20000;
    List<Shape> shapes(String key) => [
          for (final s in (j[key] as List?) ?? const [])
            [
              for (var i = 0; i + 1 < (s as List).length; i += 2)
                ((s[i] as num) / q, (s[i + 1] as num) / q),
            ],
        ];
    return TourMap(
      land: shapes('land'),
      lakes: shapes('lakes'),
      glaciers: shapes('glaciers'),
      deserts: shapes('deserts'),
      mountains: shapes('mountains'),
      borders: shapes('borders'),
      rivers: shapes('rivers'),
    );
  }

  final List<Shape> land, lakes, glaciers, deserts, mountains;

  /// Open lines (not filled).
  final List<Shape> borders, rivers;

  bool get isEmpty => land.isEmpty;

  /// The loaded map, for the painter (set by tourMapProvider).
  static TourMap? current;

  /// Labels on the map: oceans and continents, at their usual places
  /// (lon, lat), keyed for localisation.
  static const labels = <(String, double, double, bool)>[
    ('pacific', -150, 12, true),
    ('pacific', 165, -12, true),
    ('atlantic', -38, 28, true),
    ('atlantic', -18, -22, true),
    ('indian', 78, -22, true),
    ('arctic', 10, 79, true),
    ('southern', 60, -60, true),
    ('northAmerica', -100, 50, false),
    ('southAmerica', -60, -12, false),
    ('europe', 22, 54, false),
    ('africa', 20, 8, false),
    ('asia', 95, 50, false),
    ('oceania', 134, -26, false),
    ('antarctica', 30, -70, false),
  ];
}
