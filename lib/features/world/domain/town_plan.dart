/// A town the player lays out themself: every opened building, tree, fence,
/// road and pond stands where they put it, facing the way they turned it.
/// The plan starts as an empty meadow. Pure data, stored as JSON.
library;

import 'dart:convert';
import 'dart:math' as math;

import '../../catalog/domain/catalog.dart';

typedef Spot = ({int x, int y, int dir});
typedef DecorPiece = ({String kind, int x, int y, int dir});

/// What a tile holds, for taps while building.
sealed class TownThing {
  const TownThing();
}

class ItemThing extends TownThing {
  const ItemThing(this.levelId);
  final String levelId;
}

class DecorThing extends TownThing {
  const DecorThing(this.kind);
  final String kind;
}

class GroundThing extends TownThing {
  const GroundThing(this.kind);
  final String kind;
}

class TownPlan {
  const TownPlan({
    this.items = const {},
    this.decor = const [],
    this.ground = const {},
  });

  /// Level id → where it stands.
  final Map<String, Spot> items;
  final List<DecorPiece> decor;

  /// Flat ground on a tile: [road] or [water].
  final Map<TilePos, String> ground;

  static const road = 'path';
  static const water = 'water';

  /// Standing scenery the player can put anywhere, free of charge.
  static const decorKinds = [
    'tree',
    'pine',
    'flowers',
    'fence',
    'rock',
    'kennel',
    'dock',
  ];
  static const groundKinds = [road, water];

  static const _decorLook = {
    'tree': ('🌳', 'sway'),
    'pine': ('🌲', 'sway'),
    'flowers': ('🌷', null),
    'fence': ('🪵', null),
    'rock': ('🪨', null),
    'kennel': ('🛖', null),
    'dock': ('🛶', null),
  };

  static String decorEmoji(String kind) => _decorLook[kind]?.$1 ?? '•';

  bool get isEmpty => items.isEmpty && decor.isEmpty && ground.isEmpty;

  // ------------------------------------------------------------ queries

  String? itemAt(TilePos t) {
    for (final e in items.entries) {
      if (e.value.x == t.x && e.value.y == t.y) return e.key;
    }
    return null;
  }

  DecorPiece? decorAt(TilePos t) {
    for (final d in decor) {
      if (d.x == t.x && d.y == t.y) return d;
    }
    return null;
  }

  TownThing? thingAt(TilePos t) {
    if (itemAt(t) case final id?) return ItemThing(id);
    if (decorAt(t) case final d?) return DecorThing(d.kind);
    if (ground[t] case final g?) return GroundThing(g);
    return null;
  }

  // ------------------------------------------------------------ changes

  TownPlan _with({
    Map<String, Spot>? items,
    List<DecorPiece>? decor,
    Map<TilePos, String>? ground,
  }) => TownPlan(
    items: items ?? this.items,
    decor: decor ?? this.decor,
    ground: ground ?? this.ground,
  );

  List<DecorPiece> _decorWithout(TilePos t) => [
    for (final d in decor)
      if (d.x != t.x || d.y != t.y) d,
  ];

  Map<TilePos, String> _groundWithout(TilePos t) => {...ground}..remove(t);

  /// Puts [levelId] on [t] (keeping how it faces). Another building there
  /// trades places with it; scenery and ground there are cleared.
  TownPlan place(String levelId, TilePos t) {
    final mine = items[levelId];
    final next = {...items};
    final other = itemAt(t);
    if (other != null && other != levelId) {
      if (mine == null) {
        next.remove(other); // nowhere to send it: back to the list
      } else {
        next[other] = (x: mine.x, y: mine.y, dir: items[other]!.dir);
      }
    }
    next[levelId] = (x: t.x, y: t.y, dir: mine?.dir ?? 0);
    return _with(
      items: next,
      decor: _decorWithout(t),
      ground: _groundWithout(t),
    );
  }

  /// Back to the list of things to place.
  TownPlan unplace(String levelId) => _with(items: {...items}..remove(levelId));

  /// A tree, fence, … on [t]; nothing happens on a building.
  /// [dir] turns it (0-3); without, a piece already there keeps its turn.
  TownPlan putDecor(String kind, TilePos t, {int? dir}) {
    if (itemAt(t) != null) return this;
    final old = decorAt(t);
    final ground = kind == 'dock' ? this.ground : _groundWithout(t);
    return _with(
      decor: [
        ..._decorWithout(t),
        (kind: kind, x: t.x, y: t.y, dir: (dir ?? old?.dir ?? 0) % 4),
      ],
      ground: ground,
    );
  }

  /// Road or water on [t]; painting the same again clears it.
  TownPlan paint(String kind, TilePos t) {
    if (itemAt(t) != null) return this;
    final next = {...ground};
    if (next[t] == kind) {
      next.remove(t);
    } else {
      next[t] = kind;
    }
    final d = decorAt(t);
    return _with(
      ground: next,
      decor: d != null && d.kind != 'dock' ? _decorWithout(t) : decor,
    );
  }

  /// Clears scenery and ground on [t]; a building goes back to the list.
  TownPlan erase(TilePos t) {
    if (itemAt(t) case final id?) return unplace(id);
    return _with(decor: _decorWithout(t), ground: _groundWithout(t));
  }

  /// Turns a building on [t] a quarter turn (four ways), scenery too.
  TownPlan turn(TilePos t) {
    if (itemAt(t) case final id?) {
      final s = items[id]!;
      return _with(items: {...items, id: (x: s.x, y: s.y, dir: (s.dir + 1) % 4)});
    }
    if (decorAt(t) case final d?) {
      return _with(
        decor: [
          ..._decorWithout(t),
          (kind: d.kind, x: d.x, y: d.y, dir: (d.dir + 1) % 4),
        ],
      );
    }
    return this;
  }

  /// The nearest free tile to the middle of the map (for a new building).
  TilePos freeTileNear(SceneSpec spec, [TilePos? want]) {
    final cx = want?.x ?? spec.gridW ~/ 2, cy = want?.y ?? spec.gridH ~/ 2;
    TilePos? best;
    var bestD = 1 << 30;
    for (var y = 0; y < spec.gridH; y++) {
      for (var x = 0; x < spec.gridW; x++) {
        final t = TilePos(x, y);
        if (itemAt(t) != null || decorAt(t) != null || ground.containsKey(t)) {
          continue;
        }
        final d = (x - cx) * (x - cx) + (y - cy) * (y - cy);
        if (d < bestD) {
          bestD = d;
          best = t;
        }
      }
    }
    return best ?? TilePos(cx, cy);
  }

  // ------------------------------------------------------------ the world

  /// The designed town as a plan: towns built before free building keep
  /// everything where it was.
  static TownPlan fromDesign(StudyTheme theme, Set<String> standing) {
    final spec = theme.scene!;
    return TownPlan(
      items: {
        for (final l in theme.levels)
          if (standing.contains(l.id) && l.tile != null)
            l.id: (x: l.tile!.x, y: l.tile!.y, dir: 0),
      },
      decor: [
        for (final d in spec.decorations)
          if (!d.isGround && d.at != null && _decorLook.containsKey(d.type))
            (kind: d.type, x: d.at!.x, y: d.at!.y, dir: 0),
      ],
      ground: {
        for (final d in spec.decorations)
          if (d.isGround && groundKinds.contains(d.type))
            for (final t in d.rect!.tiles) t: d.type,
      },
    );
  }

  /// [theme] as laid out by this plan: buildings on their tiles (the rest
  /// off the map), the player's scenery, and life that follows it — cars
  /// and people on the longest roads, ducks on the biggest pond, the baker
  /// in front of the bakery.
  StudyTheme apply(StudyTheme theme) {
    final spec = theme.scene;
    if (spec == null) return theme;
    final roads = [
      for (final e in ground.entries)
        if (e.value == road) e.key,
    ];
    final ponds = [
      for (final e in ground.entries)
        if (e.value == water) e.key,
    ];
    final paths = _roadLines(roads.toSet());
    final pond = _biggestCluster(ponds.toSet());
    final bakery = items['town.bakery'];

    final regions = [
      for (final r in spec.regions)
        switch (r.id) {
          'pond' when pond != null => FreeRegion(
            id: r.id,
            type: r.type,
            x: pond.$1,
            y: pond.$2,
            rx: pond.$3,
            ry: pond.$3,
          ),
          'pond' => null,
          'bakery_front' when bakery != null => FreeRegion(
            id: r.id,
            type: r.type,
            x: bakery.x + 0.55,
            y: bakery.y + 0.62,
            rx: r.rx,
            ry: r.ry,
          ),
          'bakery_front' => null,
          'yard' => _yard(r),
          _ => r,
        },
    ].whereType<FreeRegion>().toList();

    final fences = [
      for (final d in decor)
        if (d.kind == 'fence') d,
    ];
    final perches = [
      for (final f in fences.take(4))
        (x: f.x.toDouble(), y: f.y.toDouble(), lift: 22.0),
      for (final d in decor.where((d) => d.kind == 'flowers').take(2))
        (x: d.x.toDouble(), y: d.y.toDouble(), lift: 0.0),
    ];
    final regionIds = {for (final r in regions) r.id};

    return theme.copyWith(
      levels: [
        for (final l in theme.levels)
          if (items[l.id] case final s?)
            l.copyWith(tile: TilePos(s.x, s.y), facing: s.dir)
          else
            l.copyWith(offMap: true),
      ],
      scene: spec.copyWith(
        decorations: [
          for (final e in ground.entries)
            SceneDecoration(
              type: e.value,
              rect: TileRect(e.key.x, e.key.y, 1, 1),
              sprite: e.value,
              color: e.value == water ? '#6EC6E8' : '#C9A66B',
              anim: e.value == water ? 'shimmer' : null,
            ),
          for (final d in decor)
            SceneDecoration(
              type: d.kind,
              at: TilePos(d.x, d.y),
              sprite: d.kind,
              emoji: decorEmoji(d.kind),
              anim: _decorLook[d.kind]?.$2,
              facing: d.dir,
            ),
        ],
        regions: regions,
        paths: paths,
        perches: perches,
      ),
      ambient: [
        for (final a in theme.ambient)
          if (switch (a.motion) {
            'path' => a.path < paths.length,
            'sky' => perches.isNotEmpty || a.kind == 'bird',
            _ => a.region == null || regionIds.contains(a.region),
          })
            a,
      ],
    );
  }

  /// Hens keep their yard only where there is a fence to keep them in.
  FreeRegion? _yard(FreeRegion r) {
    final fence = [
      for (final d in decor)
        if (d.kind == 'fence') d,
    ];
    if (fence.isEmpty) return null;
    final f = fence.first;
    return FreeRegion(
      id: r.id,
      type: r.type,
      x: f.x + 0.5,
      y: f.y - 1.0,
      rx: r.rx,
      ry: r.ry,
    );
  }

  /// Straight runs of three or more road tiles, longest first.
  static List<List<Pt>> _roadLines(Set<TilePos> roads) {
    final lines = <(int, List<Pt>)>[];
    void scan(bool rows) {
      for (var a = 0; a < 64; a++) {
        int? start;
        for (var b = 0; b <= 64; b++) {
          final on = roads.contains(rows ? TilePos(b, a) : TilePos(a, b));
          if (on) {
            start ??= b;
          } else if (start != null) {
            final len = b - start;
            if (len >= 3) {
              final from = rows
                  ? (start.toDouble(), a.toDouble())
                  : (a.toDouble(), start.toDouble());
              final to = rows
                  ? ((b - 1).toDouble(), a.toDouble())
                  : (a.toDouble(), (b - 1).toDouble());
              lines.add((len, [from, to]));
            }
            start = null;
          }
        }
      }
    }

    scan(true);
    scan(false);
    lines.sort((a, b) => b.$1.compareTo(a.$1));
    return [for (final l in lines) l.$2];
  }

  /// Centre and radius of the largest group of touching water tiles.
  static (double, double, double)? _biggestCluster(Set<TilePos> tiles) {
    final seen = <TilePos>{};
    List<TilePos>? best;
    for (final t in tiles) {
      if (seen.contains(t)) continue;
      final group = <TilePos>[];
      final queue = [t];
      seen.add(t);
      while (queue.isNotEmpty) {
        final c = queue.removeLast();
        group.add(c);
        for (final n in [
          TilePos(c.x + 1, c.y),
          TilePos(c.x - 1, c.y),
          TilePos(c.x, c.y + 1),
          TilePos(c.x, c.y - 1),
        ]) {
          if (tiles.contains(n) && seen.add(n)) queue.add(n);
        }
      }
      if (best == null || group.length > best.length) best = group;
    }
    if (best == null || best.length < 2) return null;
    final x = best.map((t) => t.x).reduce((a, b) => a + b) / best.length + 0.5;
    final y = best.map((t) => t.y).reduce((a, b) => a + b) / best.length + 0.5;
    return (x, y, math.max(0.45, math.sqrt(best.length) * 0.42));
  }

  // ------------------------------------------------------------ storage

  String encode() => jsonEncode({
    'items': {
      for (final e in items.entries)
        e.key: [e.value.x, e.value.y, e.value.dir],
    },
    'decor': [
      for (final d in decor) [d.kind, d.x, d.y, d.dir],
    ],
    'ground': [
      for (final e in ground.entries) [e.value, e.key.x, e.key.y],
    ],
  });

  static TownPlan? decode(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    try {
      final j = jsonDecode(raw) as Map<String, Object?>;
      return TownPlan(
        items: {
          for (final e in ((j['items'] as Map?) ?? const {}).entries)
            e.key as String: (
              x: (e.value as List)[0] as int,
              y: e.value[1] as int,
              dir: ((e.value[2] as int?) ?? 0) % 4,
            ),
        },
        decor: [
          for (final d in (j['decor'] as List?) ?? const [])
            (
              kind: (d as List)[0] as String,
              x: d[1] as int,
              y: d[2] as int,
              dir: ((d.length > 3 ? d[3] as int? : null) ?? 0) % 4,
            ),
        ],
        ground: {
          for (final g in (j['ground'] as List?) ?? const [])
            TilePos((g as List)[1] as int, g[2] as int): g[0] as String,
        },
      );
    } catch (_) {
      return null;
    }
  }
}
