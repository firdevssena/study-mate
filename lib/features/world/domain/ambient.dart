/// Pure ambient life: the ducks, birds, dogs and villagers that make a world
/// feel lived in. They are not levels (no coins, minutes or stats, never
/// wilt). Each one follows a small seeded plan, so where it is at a given
/// time is a cheap calculation and the same in every run and test.
///
/// Positions are in the scene's own coordinates: normalised (0–1) for free
/// scenes, tiles for isometric grids. [AmbientWorld.sx] / [AmbientWorld.sy]
/// turn them into real distances for spacing.
library;

import 'dart:math' as math;

import '../../catalog/domain/catalog.dart';
import 'free_scene.dart';
import 'park.dart';
import 'world_scene.dart';

enum AmbientAct {
  walk,
  idle,
  eat,

  /// Lying down for a while in daytime.
  rest,

  /// Its own little act (a squirrel climbs, a cat stretches, a dog wags).
  special,

  /// Night or break: asleep where it is (or at home).
  sleep,
  swim,
  fly,

  /// Sitting on a perch (birds) or a flower (butterflies).
  perch,

  /// Gone for the night (inside a tree, a house).
  hidden,
}

/// Where one ambient creature is and what it does.
class AmbientPose {
  const AmbientPose({
    required this.spec,
    required this.index,
    required this.x,
    required this.y,
    required this.act,
    this.dx = -1,
    this.dy = 0,
    this.k = 0,
    this.lift = 0,
  });

  final AmbientSpec spec;

  /// Member of its group (0 = leader).
  final int index;
  final double x, y;

  /// Heading, in scene coordinates (only the sign matters for drawing).
  final double dx, dy;
  final AmbientAct act;

  /// 0–1 progress through the current act (for its little animation).
  final double k;

  /// Height above the ground, in scene units (perched, flying, climbing).
  final double lift;

  /// Stable id used for taps: `<spec id>#<member>`.
  String get id => '${spec.id}#$index';
  bool get visible => act != AmbientAct.hidden;

  /// In the air: no ground shadow, not pushed around by animals.
  bool get airborne => act == AmbientAct.fly || spec.motion == 'sky' || spec.motion == 'flutter';

  /// Size factor of this member (chicks are smaller than the hen).
  double get scale => index == 0 ? 1 : spec.small;

  AmbientPose copyWith({double? x, double? y, AmbientAct? act, double? lift}) => AmbientPose(
        spec: spec,
        index: index,
        x: x ?? this.x,
        y: y ?? this.y,
        act: act ?? this.act,
        dx: dx,
        dy: dy,
        k: k,
        lift: lift ?? this.lift,
      );
}

/// Something ambient life walks around: a level's animal, a building, a
/// tree. [r] is in real units (scene units for free scenes, tiles for grids).
typedef Obstacle = ({double x, double y, double r});

/// The places of one world that ambient life uses.
class AmbientWorld {
  const AmbientWorld({
    this.regions = const [],
    this.paths = const [],
    this.perches = const [],
    this.sx = 1,
    this.sy = 1,
    this.sizeUnit = 1,
    this.flight = 160,
  });

  factory AmbientWorld.of(StudyTheme theme) {
    if (theme.freeScene case final f?) {
      return AmbientWorld(
        regions: f.regions,
        paths: f.paths,
        perches: f.perches,
        sx: f.width,
        sy: f.height,
        sizeUnit: f.width,
        flight: f.height * 0.2,
      );
    }
    final s = theme.scene;
    if (s == null) return const AmbientWorld();
    return AmbientWorld(regions: s.regions, paths: s.paths, perches: s.perches, flight: s.tileH * 1.6);
  }

  final List<FreeRegion> regions;
  final List<List<Pt>> paths;
  final List<Perch> perches;

  /// Real units per coordinate, horizontally and vertically.
  final double sx, sy;

  /// Real units per [AmbientSpec.size] unit.
  final double sizeUnit;

  /// How high a bird climbs between perches, in scene units.
  final double flight;

  FreeRegion? region(String? id) {
    for (final r in regions) {
      if (r.id == id) return r;
    }
    return null;
  }
}

class AmbientRules {
  const AmbientRules._();

  /// Path walkers: walk this long, then stop for [stopFor] (seconds).
  static const walkFor = 9.0, stopFor = 3.0;

  /// Birds: one flight between perches every [skyPeriod] seconds.
  static const skyPeriod = 36.0, flightFor = 8.0;

  /// Night or break light: most creatures sleep or go home.
  static bool isNight({required double evening, required DateTime now}) =>
      evening >= 0.5 || now.hour >= 22 || now.hour < 6;

  static Set<String> builtIds(WorldScene scene) => {
        for (final p in scene.plots)
          if (p.status == PlotStatus.built) p.level.id,
      };

  /// The creatures this world has right now (the baker waits for the bakery).
  static List<AmbientSpec> present(StudyTheme theme, Set<String> built) => [
        for (final a in theme.ambient)
          if (a.requires == null || built.contains(a.requires)) a,
      ];

  /// How many of each kind fit in [room] moving things; the end of the
  /// list gives way first.
  static List<int> trim(List<AmbientSpec> specs, int room) {
    final counts = [for (final s in specs) s.count];
    var excess = counts.fold<int>(0, (a, b) => a + b) - math.max<int>(0, room);
    for (var i = counts.length - 1; i >= 0 && excess > 0; i--) {
      final cut = math.min<int>(counts[i], excess);
      counts[i] -= cut;
      excess -= cut;
    }
    return counts;
  }

  /// Moving things the world already has besides ambient life (level
  /// animals on the move, bubbles, clouds). Signs and resting items don't
  /// count.
  static int baseMovers(WorldScene scene) => scene.type == SceneType.isoGrid
      ? 0
      : FreeSceneRules.allActors(scene, 0, animate: true).where((a) => a.free).length +
          (FreeSceneRules.ambientMoving[scene.type] ?? 0);

  /// Room left for ambient life in the moving-object budget.
  static int room(WorldScene scene) => FreeSceneRules.maxMovingObjects - baseMovers(scene);

  /// Everything that moves, ambient life included.
  static int movingObjectCount(WorldScene scene) {
    final specs = present(scene.theme, builtIds(scene));
    return baseMovers(scene) + trim(specs, room(scene)).fold<int>(0, (a, b) => a + b);
  }

  /// Every ambient creature of [scene] at time [t], after trimming to the
  /// budget and stepping around level animals and buildings.
  static List<AmbientPose> poses(WorldScene scene, double t,
      {required bool animate, required bool night}) {
    final world = AmbientWorld.of(scene.theme);
    final specs = present(scene.theme, builtIds(scene));
    final counts = trim(specs, room(scene));
    final out = [
      for (var i = 0; i < specs.length; i++)
        for (var m = 0; m < counts[i]; m++)
          pose(specs[i], m, world, t, animate: animate, night: night),
    ];
    return avoid(out, obstaclesOf(scene, t, animate: animate), world);
  }

  /// What ambient life must not walk through.
  static List<Obstacle> obstaclesOf(WorldScene scene, double t, {required bool animate}) {
    final free = scene.theme.freeScene;
    if (scene.type != SceneType.isoGrid && free != null) {
      return [
        for (final a in FreeSceneRules.allActors(scene, t, animate: animate))
          if (a.visible) (x: a.x, y: a.y, r: a.size * free.width * 0.45),
      ];
    }
    final s = scene.theme.scene;
    return [
      for (final p in scene.plots)
        if (p.tile case final tile?) (x: tile.x.toDouble(), y: tile.y.toDouble(), r: 0.5),
      if (s != null)
        for (final d in s.decorations)
          if (d.at case final at? when d.type != 'fence' && d.type != 'flowers')
            (x: at.x.toDouble(), y: at.y.toDouble(), r: 0.3),
    ];
  }

  /// Pushes ground creatures out of [obstacles]; obstacles never move.
  static List<AmbientPose> avoid(List<AmbientPose> poses, List<Obstacle> obstacles, AmbientWorld w,
      {int iterations = 2}) {
    if (obstacles.isEmpty) return poses;
    return [
      for (final p in poses)
        if (!p.visible || p.airborne || p.spec.motion == 'spot' || p.lift > 0)
          p
        else
          () {
            var x = p.x * w.sx, y = p.y * w.sy;
            final own = radius(p, w);
            for (var it = 0; it < iterations; it++) {
              for (final o in obstacles) {
                final ox = o.x * w.sx, oy = o.y * w.sy;
                final dx = x - ox, dy = y - oy;
                final d = math.sqrt(dx * dx + dy * dy);
                final min = o.r + own;
                if (d >= min) continue;
                final (ux, uy) = d < 1e-9 ? (1.0, 0.0) : (dx / d, dy / d);
                x = ox + ux * min;
                y = oy + uy * min;
              }
            }
            return p.copyWith(x: x / w.sx, y: y / w.sy);
          }(),
    ];
  }

  /// Half the body width, in real units.
  static double radius(AmbientPose p, AmbientWorld w) => p.spec.size * p.scale * w.sizeUnit * 0.4;

  /// One member's pose at [t].
  static AmbientPose pose(AmbientSpec s, int i, AmbientWorld w, double t,
      {required bool animate, required bool night}) {
    if (night) {
      final rest = _rest(s, i, w, night: true);
      return switch (s.night) {
        'hide' => rest.copyWith(act: AmbientAct.hidden),
        'home' => AmbientPose(
            spec: s, index: i, x: s.x + i * 0.12, y: s.y, act: AmbientAct.sleep, lift: s.lift),
        _ => rest.copyWith(act: AmbientAct.sleep),
      };
    }
    if (!animate) return _rest(s, i, w, night: false);
    return switch (s.motion) {
      'roam' => _roam(s, i, w, t),
      'path' => _path(s, i, w, t),
      'line' => _line(s, i, w, t),
      'shore' => _shore(s, i, w, t),
      'sky' => _sky(s, i, w, t),
      'flutter' => _flutter(s, i, w, t),
      'spot' => _spot(s, i, t),
      _ => _rest(s, i, w, night: false),
    };
  }

  // ------------------------------------------------------------- at rest

  /// The still pose: reduced motion, previews, and the place it sleeps.
  static AmbientPose _rest(AmbientSpec s, int i, AmbientWorld w, {required bool night}) {
    AmbientPose at(double x, double y, AmbientAct act, {double dx = -1, double dy = 0, double lift = 0}) =>
        AmbientPose(spec: s, index: i, x: x, y: y, act: act, dx: dx, dy: dy, lift: lift);
    final face = (s.seed + i).isEven ? -1.0 : 1.0;
    switch (s.motion) {
      case 'roam':
        final r = w.region(s.region);
        if (r == null) break;
        if (s.small != 1 && i > 0) {
          final lead = Roam.at(t: 0, seed: s.seed, region: r, speed: s.speed);
          final (ox, oy) = _trail(r, i);
          return at(lead.x + ox, lead.y + oy, AmbientAct.idle, dx: face);
        }
        final home = Roam.at(t: 0, seed: s.seed + i * 131, region: r, speed: s.speed);
        return at(home.x, home.y, AmbientAct.idle, dx: face);
      case 'path':
        if (s.path >= w.paths.length) break;
        final line = w.paths[s.path];
        final (x, y, dx, dy) = _along(line, _pathOffset(s, i, line));
        return at(x, y, AmbientAct.idle, dx: dx, dy: dy);
      case 'line':
        final r = w.region(s.region);
        if (r == null) break;
        final a = _lineAngle(s, w, r, i, 0);
        // Asleep in a row on the bank, or floating still.
        final k = night ? 1.14 : 0.62;
        return at(r.x + math.cos(a) * r.rx * k, r.y + math.sin(a) * r.ry * k, AmbientAct.idle,
            dx: -math.sin(a), dy: math.cos(a));
      case 'shore':
        final r = w.region(s.region);
        if (r == null) break;
        final a = _shoreStart(s) + i * 0.6;
        return at(r.x + math.cos(a) * r.rx * 1.1, r.y + math.sin(a) * r.ry * 1.1, AmbientAct.idle, dx: face);
      case 'sky':
        if (w.perches.isEmpty) break;
        final p = w.perches[(s.seed + i) % w.perches.length];
        return at(p.x, p.y, AmbientAct.perch, dx: face, lift: p.lift);
      case 'flutter':
        final r = w.region(s.region);
        if (r == null) break;
        final (x, y) = Roam.pointIn(r, math.Random(s.seed + i * 17));
        return at(x, y, AmbientAct.perch, dx: face);
      case 'spot':
        return at(s.x + i * 0.12, s.y, AmbientAct.idle, dx: face, lift: s.lift);
    }
    return at(s.x, s.y, AmbientAct.idle, dx: face, lift: s.lift);
  }

  // -------------------------------------------------------------- moving

  static AmbientAct _act(AnimalState s) => switch (s) {
        AnimalState.walk => AmbientAct.walk,
        AnimalState.idle => AmbientAct.idle,
        AnimalState.eat => AmbientAct.eat,
        AnimalState.sleep => AmbientAct.rest,
        AnimalState.special => AmbientAct.special,
      };

  /// Where a small follower stays next to its leader.
  static Pt _trail(FreeRegion r, int i) {
    final a = i * 2.1;
    return (math.cos(a) * r.rx * 0.14, math.sin(a) * r.ry * 0.14 + r.ry * 0.05);
  }

  /// Wanders its region; small members trail the first one (chicks).
  static AmbientPose _roam(AmbientSpec s, int i, AmbientWorld w, double t) {
    final r = w.region(s.region)!;
    final follow = s.small != 1 && i > 0;
    final pose = Roam.at(
      t: follow ? t - i * 0.8 : t,
      seed: follow ? s.seed : s.seed + i * 131,
      region: r,
      speed: s.speed,
      special: true,
    );
    final (ox, oy) = follow ? _trail(r, i) : (0.0, 0.0);
    var x = pose.x + ox, y = pose.y + oy;
    // A follower near the rim stays inside too.
    if (!r.contains(x, y, 0.95)) (x, y) = (pose.x, pose.y);
    return AmbientPose(
        spec: s, index: i, x: x, y: y, act: _act(pose.state), dx: pose.facing, k: pose.k);
  }

  static double _length(List<Pt> line) {
    var total = 0.0;
    for (var i = 1; i < line.length; i++) {
      total += _dist(line[i - 1], line[i]);
    }
    return total;
  }

  static double _dist(Pt a, Pt b) => math.sqrt(math.pow(b.$1 - a.$1, 2) + math.pow(b.$2 - a.$2, 2));

  /// Point [d] along a there-and-back walk of [line], with its heading.
  static (double, double, double, double) _along(List<Pt> line, double d) {
    final total = _length(line);
    if (total == 0) return (line.first.$1, line.first.$2, -1, 0);
    final m = d % (2 * total);
    final forward = m <= total;
    var s = forward ? m : 2 * total - m;
    for (var i = 1; i < line.length; i++) {
      final a = line[i - 1], b = line[i];
      final seg = _dist(a, b);
      if (s <= seg || i == line.length - 1) {
        final k = seg == 0 ? 0.0 : (s / seg).clamp(0.0, 1.0);
        final dir = forward ? 1.0 : -1.0;
        return (a.$1 + (b.$1 - a.$1) * k, a.$2 + (b.$2 - a.$2) * k, (b.$1 - a.$1) * dir, (b.$2 - a.$2) * dir);
      }
      s -= seg;
    }
    return (line.last.$1, line.last.$2, -1, 0);
  }

  /// Members spread out along the walk.
  static double _pathOffset(AmbientSpec s, int i, List<Pt> line) =>
      _length(line) * 2 * ((s.seed * 0.137 + i / math.max(1, s.count)) % 1);

  /// Moving time of a walk–stop cycle: how far it got by [t].
  static double _moved(double t, double go, double stop) {
    final period = go + stop;
    return (t / period).floorToDouble() * go + math.min(t % period, go);
  }

  /// Walks its path back and forth, stopping now and then (every third
  /// stop is its special act: a dog wags, a villager waves).
  static AmbientPose _path(AmbientSpec s, int i, AmbientWorld w, double t) {
    final line = w.paths[s.path];
    final tt = t + i * 4.3 + s.seed * 0.7;
    final d = _moved(tt, walkFor, stopFor) * s.speed + _pathOffset(s, i, line);
    final (x, y, dx, dy) = _along(line, d);
    final phase = tt % (walkFor + stopFor);
    final stop = (tt / (walkFor + stopFor)).floor();
    final AmbientAct act;
    final double k;
    if (phase < walkFor) {
      act = AmbientAct.walk;
      k = phase / walkFor;
    } else {
      act = stop % 3 == 1 ? AmbientAct.special : AmbientAct.idle;
      k = (phase - walkFor) / stopFor;
    }
    return AmbientPose(spec: s, index: i, x: x, y: y, act: act, dx: dx, dy: dy, k: k);
  }

  static double _lineRadius(FreeRegion r) => (r.rx + r.ry) / 2 * 0.62;

  /// Angle of member [i] on the pond loop after [moved] swimming seconds;
  /// followers keep a body length behind.
  static double _lineAngle(AmbientSpec s, AmbientWorld w, FreeRegion r, int i, double moved) {
    final radius = _lineRadius(r);
    final gap = s.size * 1.7 * w.sizeUnit / w.sx / radius;
    return s.seed * 0.9 + moved * s.speed / radius - i * gap;
  }

  /// Swims round the pond in a row, resting every now and then.
  static AmbientPose _line(AmbientSpec s, int i, AmbientWorld w, double t) {
    final r = w.region(s.region)!;
    const go = 20.0, stop = 6.0;
    final a = _lineAngle(s, w, r, i, _moved(t, go, stop));
    final phase = t % (go + stop);
    return AmbientPose(
      spec: s,
      index: i,
      x: r.x + math.cos(a) * r.rx * 0.62,
      y: r.y + math.sin(a) * r.ry * 0.62,
      act: phase < go ? AmbientAct.swim : AmbientAct.idle,
      dx: -math.sin(a) * r.rx,
      dy: math.cos(a) * r.ry,
      k: phase < go ? phase / go : (phase - go) / stop,
    );
  }

  static double _shoreStart(AmbientSpec s) => 0.4 + s.seed * 0.53;

  /// Crawls slowly along a stretch of the bank, now and then pulling into
  /// its shell.
  static AmbientPose _shore(AmbientSpec s, int i, AmbientWorld w, double t) {
    final r = w.region(s.region)!;
    const go = 14.0, stop = 6.0, arc = 1.1;
    final travel = _moved(t + i * 5, go, stop) * s.speed / ((r.rx + r.ry) / 2 * 1.1 * arc);
    final tri = travel % 2;
    final along = tri <= 1 ? tri : 2 - tri;
    final a = _shoreStart(s) + i * 0.6 + along * arc;
    final sign = tri <= 1 ? 1.0 : -1.0;
    final phase = (t + i * 5) % (go + stop);
    return AmbientPose(
      spec: s,
      index: i,
      x: r.x + math.cos(a) * r.rx * 1.1,
      y: r.y + math.sin(a) * r.ry * 1.1,
      act: phase < go ? AmbientAct.walk : AmbientAct.special,
      dx: -math.sin(a) * r.rx * sign,
      dy: math.cos(a) * r.ry * sign,
      k: phase < go ? phase / go : (phase - go) / stop,
    );
  }

  /// A flock: flies from perch to perch together, then sits for a while.
  static AmbientPose _sky(AmbientSpec s, int i, AmbientWorld w, double t) {
    final ps = w.perches;
    final tt = t + i * 1.7 + s.seed % 5;
    final n = (tt / skyPeriod).floor();
    final local = tt % skyPeriod;
    final from = ps[(s.seed + i + n) % ps.length];
    final to = ps[(s.seed + i + n + 1) % ps.length];
    if (local >= flightFor) {
      return AmbientPose(
          spec: s, index: i, x: to.x, y: to.y, act: AmbientAct.perch,
          dx: to.x >= from.x ? 1 : -1, lift: to.lift, k: (local - flightFor) / (skyPeriod - flightFor));
    }
    final q = local / flightFor;
    final e = q * q * (3 - 2 * q);
    return AmbientPose(
      spec: s,
      index: i,
      x: from.x + (to.x - from.x) * e,
      y: from.y + (to.y - from.y) * e,
      act: AmbientAct.fly,
      dx: to.x - from.x,
      dy: to.y - from.y,
      lift: from.lift + (to.lift - from.lift) * e + math.sin(math.pi * q) * w.flight,
      k: q,
    );
  }

  /// Butterflies: loops over the flowers, landing now and then.
  static AmbientPose _flutter(AmbientSpec s, int i, AmbientWorld w, double t) {
    final r = w.region(s.region)!;
    const go = 11.0, stop = 4.0;
    final tt = t + i * 3.3;
    final m = _moved(tt, go, stop);
    final p1 = s.seed + i * 1.9, p2 = s.seed * 0.7 + i;
    double fx(double m) => r.x + r.rx * 0.68 * math.sin(m * 0.41 + p1) * math.cos(m * 0.17 + p2);
    double fy(double m) => r.y + r.ry * 0.68 * math.sin(m * 0.29 + p2);
    final flying = tt % (go + stop) < go;
    return AmbientPose(
      spec: s,
      index: i,
      x: fx(m),
      y: fy(m),
      act: flying ? AmbientAct.fly : AmbientAct.perch,
      dx: fx(m + 0.1) - fx(m),
      lift: flying ? w.flight * 0.12 * (1 + 0.4 * math.sin(t * 3 + i)) : 0,
      k: (tt % (go + stop)) / (go + stop),
    );
  }

  /// Stays on its spot: dozes, stretches, washes.
  static AmbientPose _spot(AmbientSpec s, int i, double t) {
    final tt = (t + s.seed * 3.1 + i * 7) % 30;
    final (act, k) = tt < 18
        ? (AmbientAct.rest, tt / 18)
        : tt < 21
            ? (AmbientAct.special, (tt - 18) / 3)
            : (AmbientAct.idle, (tt - 21) / 9);
    return AmbientPose(
        spec: s, index: i, x: s.x + i * 0.12, y: s.y, act: act,
        dx: (s.seed + i).isEven ? -1 : 1, lift: s.lift, k: k);
  }
}
