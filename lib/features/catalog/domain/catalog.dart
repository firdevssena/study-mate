/// Theme / level catalog. Data lives outside the code (assets JSON now,
/// Firestore + cache in phase 3) so new themes ship without an app update.
library;

/// A text with one value per language code, e.g. {"tr": "Elma", "en": "Apple"}.
class LocalizedText {
  const LocalizedText(this.values);
  factory LocalizedText.fromJson(Object? json) =>
      LocalizedText(Map<String, String>.from(json! as Map));

  final Map<String, String> values;

  String of(String languageCode) =>
      values[languageCode] ?? values['en'] ?? values.values.first;
}

/// A cell on a theme's isometric grid.
class TilePos {
  const TilePos(this.x, this.y);

  /// Accepts `{"x": 1, "y": 2}` or `[1, 2]`.
  factory TilePos.fromJson(Object? j) => switch (j) {
    [final int x, final int y] => TilePos(x, y),
    {'x': final int x, 'y': final int y} => TilePos(x, y),
    _ => throw FormatException('Bad tile: $j'),
  };

  final int x, y;

  @override
  bool operator ==(Object other) =>
      other is TilePos && other.x == x && other.y == y;

  @override
  int get hashCode => Object.hash(x, y);

  @override
  String toString() => '($x, $y)';
}

/// A rectangle of tiles: `[x, y, w, h]`.
class TileRect {
  const TileRect(this.x, this.y, this.w, this.h);

  factory TileRect.fromJson(Object? j) => switch (j) {
    [final int x, final int y, final int w, final int h] => TileRect(
      x,
      y,
      w,
      h,
    ),
    _ => throw FormatException('Bad rect: $j'),
  };

  final int x, y, w, h;

  Iterable<TilePos> get tiles sync* {
    for (var j = y; j < y + h; j++) {
      for (var i = x; i < x + w; i++) {
        yield TilePos(i, j);
      }
    }
  }
}

/// Scenery that is not a level: flat ground (paths, water) when it has a
/// [rect], or a standing object (tree, fence, …) when it has a tile [at].
class SceneDecoration {
  const SceneDecoration({
    required this.type,
    this.at,
    this.rect,
    this.sprite,
    this.emoji,
    this.anim,
    this.color,
    this.mirror = false,
  });

  factory SceneDecoration.fromJson(Map<String, Object?> j) => SceneDecoration(
    type: j['type']! as String,
    at: j.containsKey('x') ? TilePos(j['x']! as int, j['y']! as int) : null,
    rect: j['rect'] == null ? null : TileRect.fromJson(j['rect']),
    sprite: j['sprite'] as String?,
    emoji: j['emoji'] as String?,
    anim: j['anim'] as String?,
    color: j['color'] as String?,
  );

  final String type;
  final TilePos? at;
  final TileRect? rect;
  final String? sprite;
  final String? emoji;

  /// `sway`, `shimmer`, … (ignored when motion is reduced).
  final String? anim;

  /// `#RRGGBB`, used for flat ground when there is no sprite.
  final String? color;

  /// Drawn mirrored (facing the other way).
  final bool mirror;

  bool get isGround => rect != null;
}

/// How a theme's world is laid out and drawn. Sprites are file names
/// (without `.png`) inside [assetDir]; missing ones fall back to emoji.
class SceneSpec {
  const SceneSpec({
    required this.gridW,
    required this.gridH,
    this.tileW = 128,
    this.tileH = 64,
    this.assetDir,
    this.groundType = 'grass',
    this.groundSprite,
    this.groundColor = '#8BC86A',
    this.edgeColor = '#6FAE52',
    this.decorations = const [],
    this.regions = const [],
    this.paths = const [],
    this.perches = const [],
    this.plotSprites = false,
  });

  factory SceneSpec.fromJson(Map<String, Object?> j) {
    final grid = Map<String, Object?>.from(j['grid']! as Map);
    final tile = Map<String, Object?>.from((j['tile'] as Map?) ?? const {});
    final bg = Map<String, Object?>.from((j['background'] as Map?) ?? const {});
    return SceneSpec(
      gridW: grid['w']! as int,
      gridH: grid['h']! as int,
      tileW: (tile['w'] as int?) ?? 128,
      tileH: (tile['h'] as int?) ?? 64,
      assetDir: j['assetDir'] as String?,
      groundType: (bg['type'] as String?) ?? 'grass',
      groundSprite: bg['sprite'] as String?,
      groundColor: (bg['color'] as String?) ?? '#8BC86A',
      edgeColor: (bg['edgeColor'] as String?) ?? '#6FAE52',
      decorations: [
        for (final d in (j['decorations'] as List?) ?? const [])
          SceneDecoration.fromJson(Map<String, Object?>.from(d as Map)),
      ],
      regions: [
        for (final r in (j['regions'] as List?) ?? const [])
          FreeRegion.fromJson(Map<String, Object?>.from(r as Map)),
      ],
      paths: [for (final p in (j['paths'] as List?) ?? const []) _pts(p)],
      perches: _perches(j['perches']),
      plotSprites: (j['plotSprites'] as bool?) ?? false,
    );
  }

  /// Building sprites include their whole plot (kerb, garden, paving):
  /// they are drawn tile-wide with the plot's front corner on the tile's.
  final bool plotSprites;

  final int gridW, gridH;

  /// 2:1 isometric tile size in scene units (Kenney-compatible).
  final int tileW, tileH;
  final String? assetDir;
  final String groundType;
  final String? groundSprite;
  final String groundColor;
  final String edgeColor;
  final List<SceneDecoration> decorations;

  /// Ambient life, in tile coordinates: habitats (ellipses), walking lines
  /// and spots where birds land.
  final List<FreeRegion> regions;
  final List<List<Pt>> paths;
  final List<Perch> perches;

  FreeRegion? region(String? id) => _regionIn(regions, id);

  SceneSpec copyWith({
    List<SceneDecoration>? decorations,
    List<FreeRegion>? regions,
    List<List<Pt>>? paths,
    List<Perch>? perches,
  }) => SceneSpec(
    gridW: gridW,
    gridH: gridH,
    tileW: tileW,
    tileH: tileH,
    assetDir: assetDir,
    groundType: groundType,
    groundSprite: groundSprite,
    groundColor: groundColor,
    edgeColor: edgeColor,
    decorations: decorations ?? this.decorations,
    regions: regions ?? this.regions,
    paths: paths ?? this.paths,
    perches: perches ?? this.perches,
    plotSprites: plotSprites,
  );

  /// Full asset path for a sprite name, or null without an asset folder.
  String? assetPath(String? sprite) => sprite == null || assetDir == null
      ? null
      : sprite.endsWith('.jpg')
      ? '$assetDir/$sprite'
      : '$assetDir/$sprite.png';
}

class Level {
  const Level({
    required this.id,
    required this.order,
    required this.name,
    required this.emoji,
    required this.requiredMinutes,
    required this.coinPrice,
    required this.adUnlockable,
    this.tile,
    this.sprite,
    this.focusSprite,
    this.effects = const [],
    this.place,
    this.timeUnlock = true,
    this.facing = 0,
    this.offMap = false,
  });

  factory Level.fromJson(Map<String, Object?> j) => Level(
    id: j['id']! as String,
    order: j['order']! as int,
    name: LocalizedText.fromJson(j['name']),
    emoji: j['emoji']! as String,
    requiredMinutes: j['requiredMinutes']! as int,
    coinPrice: j['coinPrice']! as int,
    adUnlockable: (j['adUnlockable'] as bool?) ?? false,
    tile: j['tile'] == null ? null : TilePos.fromJson(j['tile']),
    sprite: j['sprite'] as String?,
    focusSprite: j['focusSprite'] as String?,
    effects: [...?(j['effects'] as List?)?.cast<String>()],
    place: j['place'] == null
        ? null
        : Placement.fromJson(Map<String, Object?>.from(j['place']! as Map)),
    timeUnlock: (j['timeUnlock'] as bool?) ?? true,
  );

  /// Opens by itself after [requiredMinutes]; false: only when the player
  /// chooses it (coins / ad / purchase).
  final bool timeUnlock;

  /// Which way the player turned it: 0 as designed, 1-3 quarter turns.
  final int facing;

  /// Not on the map (a free-build town item not placed yet).
  final bool offMap;

  Level copyWith({TilePos? tile, int? facing, bool? offMap}) => Level(
    id: id,
    order: order,
    name: name,
    emoji: emoji,
    requiredMinutes: requiredMinutes,
    coinPrice: coinPrice,
    adUnlockable: adUnlockable,
    tile: tile ?? this.tile,
    sprite: sprite,
    focusSprite: focusSprite,
    effects: effects,
    place: place,
    timeUnlock: timeUnlock,
    facing: facing ?? this.facing,
    offMap: offMap ?? this.offMap,
  );

  /// Where and how it moves in a free (non-grid) scene.
  final Placement? place;

  /// Where the level stands in the world; null = automatic layout.
  final TilePos? tile;

  /// Sprite base name; stages use `<sprite>_foundation`, `_half`, `_wilted`.
  final String? sprite;

  /// A large picture for the full-screen focus mode (the grown tree of a
  /// fruit, say), when [sprite] is not the whole thing.
  final String? focusSprite;

  /// Looping effects when built: `smoke`, `fountain`, `flag`.
  final List<String> effects;

  final String id;
  final int order;
  final LocalizedText name;

  /// Placeholder visual until real art is added (see docs/ASSETS.md).
  final String emoji;

  /// Minutes studied *in this theme* that unlock the level for free.
  final int requiredMinutes;
  final int coinPrice;
  final bool adUnlockable;

  /// This item standing on [spot]'s place (renovation): its grid tile or
  /// home position, nothing else.
  Level movedTo(Level spot) => _at(spot.tile ?? tile, spot.place);

  /// This item standing at a place of its own choosing (a zoo habitat).
  Level placedAt(Placement there) => _at(tile, there);

  Level _at(TilePos? spotTile, Placement? spotPlace) => Level(
    id: id,
    order: order,
    name: name,
    emoji: emoji,
    requiredMinutes: requiredMinutes,
    coinPrice: coinPrice,
    adUnlockable: adUnlockable,
    tile: spotTile,
    sprite: sprite,
    focusSprite: focusSprite,
    effects: effects,
    place: switch ((place, spotPlace)) {
      (final mine?, final there?) => mine.movedTo(there),
      _ => place,
    },
    timeUnlock: timeUnlock,
  );
}

class StudyTheme {
  const StudyTheme({
    required this.id,
    required this.order,
    required this.name,
    required this.description,
    required this.emoji,
    required this.levels,
    this.sceneType = SceneType.isoGrid,
    this.scene,
    this.freeScene,
    this.ambientSound,
    this.hidden = false,
    this.ambient = const [],
    this.freeBuild = false,
  });

  factory StudyTheme.fromJson(Map<String, Object?> j) {
    final type =
        SceneType.values.asNameMap()[j['sceneType']] ?? SceneType.isoGrid;
    final raw = j['scene'] == null
        ? null
        : Map<String, Object?>.from(j['scene']! as Map);
    return StudyTheme(
      id: j['id']! as String,
      order: j['order']! as int,
      name: LocalizedText.fromJson(j['name']),
      description: LocalizedText.fromJson(j['description']),
      emoji: j['emoji']! as String,
      levels: [
        for (final l in j['levels']! as List)
          Level.fromJson(Map<String, Object?>.from(l as Map)),
      ]..sort((a, b) => a.order.compareTo(b.order)),
      sceneType: type,
      scene: type == SceneType.isoGrid && raw != null
          ? SceneSpec.fromJson(raw)
          : null,
      freeScene: type != SceneType.isoGrid && raw != null
          ? FreeSceneSpec.fromJson(raw)
          : null,
      ambientSound: j['ambientSound'] as String?,
      hidden: (j['hidden'] as bool?) ?? false,
      ambient: [
        for (final a in (j['ambient'] as List?) ?? const [])
          AmbientSpec.fromJson(Map<String, Object?>.from(a as Map)),
      ],
      freeBuild: (j['freeBuild'] as bool?) ?? false,
    );
  }

  /// The player builds the world from empty ground: chooses what to open
  /// and puts everything (and roads, trees, ponds) where they like.
  final bool freeBuild;

  StudyTheme copyWith({
    List<Level>? levels,
    SceneSpec? scene,
    List<AmbientSpec>? ambient,
  }) => StudyTheme(
    id: id,
    order: order,
    name: name,
    description: description,
    emoji: emoji,
    levels: levels ?? this.levels,
    sceneType: sceneType,
    scene: scene ?? this.scene,
    freeScene: freeScene,
    ambientSound: ambientSound,
    hidden: hidden,
    ambient: ambient ?? this.ambient,
    freeBuild: freeBuild,
  );

  final String id;
  final int order;
  final LocalizedText name;
  final LocalizedText description;
  final String emoji;
  final List<Level> levels;

  final SceneType sceneType;

  /// Hand-made grid layout (isoGrid); null = automatic layout with emoji.
  final SceneSpec? scene;

  /// Layout of a space / underwater world.
  final FreeSceneSpec? freeScene;

  /// Optional looping asset (e.g. `assets/audio/space_hum.mp3`).
  final String? ambientSound;

  /// Retired: kept so old progress still resolves, never offered in the UI.
  final bool hidden;

  /// Ambient animals and people, front of the list first: when the scene
  /// is busy the ones at the end are left out first.
  final List<AmbientSpec> ambient;

  Level? levelById(String id) {
    for (final l in levels) {
      if (l.id == id) return l;
    }
    return null;
  }
}

class Catalog {
  const Catalog({required this.version, required this.themes});

  factory Catalog.fromJson(Map<String, Object?> j) => Catalog(
    version: j['version']! as int,
    themes: [
      for (final t in j['themes']! as List)
        StudyTheme.fromJson(Map<String, Object?>.from(t as Map)),
    ]..sort((a, b) => a.order.compareTo(b.order)),
  );

  final int version;
  final List<StudyTheme> themes;

  StudyTheme? themeById(String id) {
    for (final t in themes) {
      if (t.id == id) return t;
    }
    return null;
  }

  /// Themes the UI offers (retired ones left out).
  List<StudyTheme> get visibleThemes => [
    for (final t in themes)
      if (!t.hidden) t,
  ];

  /// The theme a user with [selectedId] should move to: null if their own
  /// is still offered, otherwise the first visible one.
  String? replacementFor(String? selectedId) {
    if (selectedId == null) return null;
    final t = themeById(selectedId);
    if (t != null && !t.hidden) return null;
    return visibleThemes.first.id;
  }

  StudyTheme? themeOfLevel(String levelId) {
    for (final t in themes) {
      if (t.levelById(levelId) != null) return t;
    }
    return null;
  }
}

/// How a theme's world is staged. New types get their own renderer; the
/// rest of the app only sees levels and their states.
enum SceneType { isoGrid, space, underwater, park, orchard, worldTour }

typedef Pt = (double, double);

List<Pt> _pts(Object? j) => [
  for (final p in (j as List?) ?? const []) (_d((p as List)[0]), _d(p[1])),
];

double _d(Object? v, [double fallback = 0]) =>
    (v as num?)?.toDouble() ?? fallback;

/// A landing spot: ground position plus how high above it (scene units).
typedef Perch = ({double x, double y, double lift});

List<Perch> _perches(Object? j) => [
  for (final p in (j as List?) ?? const [])
    (x: _d((p as List)[0]), y: _d(p[1]), lift: p.length > 2 ? _d(p[2]) : 0.0),
];

FreeRegion? _regionIn(List<FreeRegion> regions, String? id) {
  for (final r in regions) {
    if (r.id == id) return r;
  }
  return null;
}

/// Ambient life of a world (ducks, birds, a dog, villagers…): always there,
/// never a level — no coins, minutes or stats, untouched by wilting. Kept
/// in its own region or path; positions use the scene's own coordinates
/// (normalised for free scenes, tiles for grids).
///
/// Motions: `roam` (wanders a region), `path` (walks a line, stopping now
/// and then), `line` (swims in a row on a pond), `shore` (crawls along a
/// pond's edge), `sky` (flies between perches), `flutter` (butterflies),
/// `spot` (stays put: a cat on a fence).
class AmbientSpec {
  const AmbientSpec({
    required this.id,
    required this.kind,
    required this.motion,
    this.emojis = const ['🐦'],
    this.sprites = const [],
    this.count = 1,
    this.region,
    this.path = 0,
    this.x = 0,
    this.y = 0,
    this.lift = 0,
    this.speed = 0.02,
    this.size = 0.03,
    this.small = 1,
    this.seed = 1,
    this.night = 'sleep',
    this.react = 'jump',
    this.requires,
    this.sound,
    this.layer = 'mid',
    this.flock = 0,
    this.tilt = 0,
    this.period = 30,
    this.every = 240,
    this.duration = 10,
    this.alpha = 1,
    this.reach = 0.05,
  });

  factory AmbientSpec.fromJson(Map<String, Object?> j) {
    List<String> list(Object? v) => switch (v) {
      final String s => [s],
      final List<Object?> l => l.cast<String>(),
      _ => const [],
    };
    final kind = j['kind']! as String;
    return AmbientSpec(
      id: (j['id'] as String?) ?? kind,
      kind: kind,
      motion: j['motion']! as String,
      emojis: [...list(j['emoji']), if (j['emoji'] == null) '🐦'],
      sprites: list(j['sprite']),
      count: (j['count'] as int?) ?? 1,
      region: j['region'] as String?,
      path: (j['path'] as int?) ?? 0,
      x: _d(j['x']),
      y: _d(j['y']),
      lift: _d(j['lift']),
      speed: _d(j['speed'], 0.02),
      size: _d(j['size'], 0.03),
      small: _d(j['small'], 1),
      seed: (j['seed'] as int?) ?? 1,
      night: (j['night'] as String?) ?? 'sleep',
      react: (j['react'] as String?) ?? 'jump',
      requires: j['requires'] as String?,
      sound: j['sound'] as String?,
      layer: (j['layer'] as String?) ?? 'mid',
      flock: (j['flock'] as int?) ?? 0,
      tilt: _d(j['tilt']),
      period: _d(j['period'], 30),
      every: _d(j['every'], 240),
      duration: _d(j['duration'], 10),
      alpha: _d(j['alpha'], 1),
      reach: _d(j['reach'], 0.05),
    );
  }

  final String id;

  /// What it is (`duck`, `dog`, …): picks its little animations.
  final String kind;
  final String motion;

  /// Placeholder per member (the last one repeats): a hen, then chicks.
  final List<String> emojis;

  /// Sprite names per member, inside `<assetDir>/ambient/`.
  final List<String> sprites;
  final int count;
  final String? region;

  /// Index into the scene's paths.
  final int path;

  /// Its spot (`spot`), or home at night (`home`).
  final double x, y;

  /// Height above the ground at its spot (a cat on a fence), scene units.
  final double lift;

  /// Scene coordinates per second.
  final double speed;

  /// Width: a fraction of the scene width (free scenes) or of a tile.
  final double size;

  /// Size of every member after the first (chicks behind a hen).
  final double small;
  final int seed;

  /// At night or on break: `sleep`, `hide`, `perch`, `home`.
  final String night;

  /// Reaction to a tap: `quack`, `fan`, `wag`, `meow`, `cluck`, `wave`,
  /// `ring`, `flap`, `jump`.
  final String react;

  /// A level that must be built first (the baker needs the bakery).
  final String? requires;

  /// Optional tap sound (played only with ambient sound on).
  final String? sound;

  /// Depth in space and under water: `back` (smaller, fainter, slower,
  /// less parallax), `mid` or `front`.
  final String layer;

  /// A school: this many small fish drawn as one moving object.
  final int flock;

  /// Orbits: tilt of the ellipse (radians) and seconds per lap.
  final double tilt, period;

  /// Rare visitors: about one every [every] seconds, staying [duration].
  final double every, duration;

  /// Opacity (a faint far-away whale).
  final double alpha;

  /// Tether length of a floating astronaut (scene coordinates).
  final double reach;

  int get layerIndex => switch (layer) {
    'back' => 0,
    'front' => 2,
    _ => 1,
  };

  String emojiOf(int i) => emojis[i < emojis.length ? i : emojis.length - 1];
  String? spriteOf(int i) => sprites.isEmpty
      ? null
      : sprites[i < sprites.length ? i : sprites.length - 1];
}

/// An elliptical orbit in normalised scene coordinates.
class Orbit {
  const Orbit({
    required this.cx,
    required this.cy,
    required this.rx,
    required this.ry,
    required this.period,
    this.phase = 0,
  });

  factory Orbit.fromJson(Map<String, Object?> j) {
    final c = (j['center'] as List?) ?? const [0.5, 0.5];
    return Orbit(
      cx: _d(c[0], 0.5),
      cy: _d(c[1], 0.5),
      rx: _d(j['rx']),
      ry: _d(j['ry']),
      period: _d(j['period'], 60),
      phase: _d(j['phase']),
    );
  }

  final double cx, cy, rx, ry;

  /// Seconds per lap.
  final double period;

  /// 0–1, where on the ellipse it starts (and rests when motion is off).
  final double phase;
}

/// Where a level lives in a free scene and how it moves. All positions are
/// normalised (0–1) to the scene size, so layouts are resolution-free.
///
/// Motions: `station`, `docked`, `orbit`, `pass`, `pulse`, `spin` (space);
/// `school`, `cruise`, `crawl`, `sidestep`, `perch`, `dash` (underwater).
class Placement {
  const Placement({
    required this.motion,
    this.x = 0.5,
    this.y = 0.5,
    this.size = 0.1,
    this.orbit,
    this.zone = const (0.1, 0.9, 0.3, 0.7),
    this.period = 20,
    this.duration = 6,
    this.speed = 0.05,
    this.seed = 1,
    this.region,
    this.herd = 1,
    this.special,
    this.grid = const (5, 2, 0.03, 0.08),
    this.tz,
    this.lat,
    this.lon,
    this.continent,
  });

  factory Placement.fromJson(Map<String, Object?> j) {
    final z = j['zone'] as List?;
    return Placement(
      motion: j['motion']! as String,
      x: _d(j['x'], 0.5),
      y: _d(j['y'], 0.5),
      size: _d(j['size'], 0.1),
      orbit: j['orbit'] == null
          ? null
          : Orbit.fromJson(Map<String, Object?>.from(j['orbit']! as Map)),
      zone: z == null
          ? const (0.1, 0.9, 0.3, 0.7)
          : (_d(z[0]), _d(z[1]), _d(z[2]), _d(z[3])),
      period: _d(j['period'], 20),
      duration: _d(j['duration'], 6),
      speed: _d(j['speed'], 0.05),
      seed: (j['seed'] as int?) ?? 1,
      region: j['region'] as String?,
      herd: (j['herd'] as int?) ?? 1,
      special: j['special'] as String?,
      grid: switch (j['grid']) {
        [final c, final r, final dx, final dy] => (
          (c as num).toInt(),
          (r as num).toInt(),
          _d(dx),
          _d(dy),
        ),
        _ => const (5, 2, 0.03, 0.08),
      },
      tz: j['tz'] as String?,
      lat: (j['lat'] as num?)?.toDouble(),
      lon: (j['lon'] as num?)?.toDouble(),
      continent: j['continent'] as String?,
    );
  }

  final String motion;

  /// Park: the habitat it roams (a [FreeRegion] id).
  final String? region;

  /// Park: most animals of this kind at once (one more per build).
  final int herd;

  /// Park: its own little act (`spray`, `leaves`, `dive`, `oneLeg`, …).
  final String? special;

  /// Orchard: planting grid from (x, y): (columns, rows, dx, dy).
  final (int, int, double, double) grid;

  /// World Tour: the city's IANA time zone (its light follows local time).
  final String? tz;

  /// World Tour: real coordinates (degrees), used for flight distances.
  final double? lat, lon;

  /// World Tour: `europe`, `asia`, `africa`, `northAmerica`, `southAmerica`
  /// or `oceania` (continent stamps).
  final String? continent;

  /// Home position: where it rests, is built, or waits locked.
  final double x, y;

  /// Width as a fraction of the scene width.
  final double size;
  final Orbit? orbit;

  /// Area it may move in: (xMin, xMax, yMin, yMax).
  final (double, double, double, double) zone;

  /// Seconds per cycle (pass interval, spin / pulse period).
  final double period;

  /// Seconds a pass takes to cross the scene.
  final double duration;

  /// Normalised units per second for walkers.
  final double speed;
  final int seed;

  /// The same motion and look, at [spot]'s position, area and habitat.
  Placement movedTo(Placement spot) => Placement(
    motion: motion,
    x: spot.x,
    y: spot.y,
    size: size,
    orbit: spot.orbit ?? orbit,
    zone: spot.zone,
    period: period,
    duration: duration,
    speed: speed,
    seed: seed,
    region: spot.region,
    herd: herd,
    special: special,
    grid: spot.grid,
    tz: tz,
    lat: lat,
    lon: lon,
    continent: continent,
  );
}

/// Scenery of a free scene (rocks, coral, seaweed, …).
class FreeDecoration {
  const FreeDecoration({
    required this.type,
    required this.x,
    required this.y,
    this.size = 0.08,
    this.emoji,
    this.sprite,
  });

  factory FreeDecoration.fromJson(Map<String, Object?> j) => FreeDecoration(
    type: j['type']! as String,
    x: _d(j['x']),
    y: _d(j['y']),
    size: _d(j['size'], 0.08),
    emoji: j['emoji'] as String?,
    sprite: j['sprite'] as String?,
  );

  final String type;
  final double x, y, size;
  final String? emoji, sprite;
}

class FreeSceneSpec {
  const FreeSceneSpec({
    this.width = 1000,
    this.height = 1400,
    this.assetDir,
    this.seed = 1,
    this.colors = const {},
    this.decorations = const [],
    this.regions = const [],
    this.river = const [],
    this.paths = const [],
    this.bridges = const [],
    this.lanterns = const [],
    this.perches = const [],
  });

  factory FreeSceneSpec.fromJson(Map<String, Object?> j) {
    final size = Map<String, Object?>.from((j['size'] as Map?) ?? const {});
    return FreeSceneSpec(
      width: _d(size['w'], 1000),
      height: _d(size['h'], 1400),
      assetDir: j['assetDir'] as String?,
      seed: (j['seed'] as int?) ?? 1,
      colors: Map<String, String>.from((j['colors'] as Map?) ?? const {}),
      decorations: [
        for (final d in (j['decorations'] as List?) ?? const [])
          FreeDecoration.fromJson(Map<String, Object?>.from(d as Map)),
      ],
      regions: [
        for (final r in (j['regions'] as List?) ?? const [])
          FreeRegion.fromJson(Map<String, Object?>.from(r as Map)),
      ],
      river: _pts(j['river']),
      paths: [for (final p in (j['paths'] as List?) ?? const []) _pts(p)],
      bridges: _pts(j['bridges']),
      lanterns: _pts(j['lanterns']),
      perches: _perches(j['perches']),
    );
  }

  /// Virtual canvas in scene units (portrait).
  final double width, height;
  final String? assetDir;

  /// Seed for star fields, bubbles, glow dots: same picture every run.
  final int seed;

  /// Named `#RRGGBB` colours (top, bottom, nebula, …).
  final Map<String, String> colors;
  final List<FreeDecoration> decorations;

  /// Park habitats, separated by water, rock and plants (no fences).
  final List<FreeRegion> regions;

  /// Park: a stream (polyline), visitor paths, bridges and lanterns.
  final List<Pt> river;
  final List<List<Pt>> paths;
  final List<Pt> bridges;
  final List<Pt> lanterns;

  /// Where ambient birds land (tree tops, the bridge, lanterns).
  final List<Perch> perches;

  FreeRegion? region(String? id) => _regionIn(regions, id);

  String? assetPath(String? sprite) => sprite == null || assetDir == null
      ? null
      : sprite.endsWith('.jpg')
      ? '$assetDir/$sprite'
      : '$assetDir/$sprite.png';
}

/// An elliptical habitat in a park (normalised centre and radii).
class FreeRegion {
  const FreeRegion({
    required this.id,
    required this.type,
    required this.x,
    required this.y,
    required this.rx,
    required this.ry,
  });

  factory FreeRegion.fromJson(Map<String, Object?> j) => FreeRegion(
    id: j['id']! as String,
    type: j['type']! as String,
    x: _d(j['x']),
    y: _d(j['y']),
    rx: _d(j['rx'], 0.1),
    ry: _d(j['ry'], 0.1),
  );

  final String id;

  /// `savanna`, `pond`, `trees`, `rocks`, `bamboo`, `waterhole`, `flowers`.
  final String type;
  final double x, y, rx, ry;

  /// Is (px, py) inside the ellipse scaled by [k]?
  bool contains(double px, double py, [double k = 1]) {
    final dx = (px - x) / (rx * k), dy = (py - y) / (ry * k);
    return dx * dx + dy * dy <= 1;
  }
}
