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
import 'float_motion.dart';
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
  AmbientPose({
    required this.spec,
    required this.index,
    required this.x,
    required this.y,
    required this.act,
    this.dx = -1,
    this.dy = 0,
    this.k = 0,
    this.lift = 0,
    int? layer,
    this.spin = 0,
    this.turning = false,
    this.glow = false,
    this.bubbles = false,
    this.anchor,
  }) : layer = layer ?? spec.layerIndex;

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

  /// Depth band: 0 back, 1 middle, 2 front (an orbit swaps sides).
  final int layer;

  /// Turn about its own centre (radians): tumbling asteroids, drifting
  /// astronauts.
  final double spin;

  /// Swims on curves: the art turns smoothly instead of flipping, and
  /// tilts with its course.
  final bool turning;

  /// Glows in the dark (jellyfish at night).
  final bool glow;

  /// A few bubbles rise from it (a seahorse swimming, a school turning).
  final bool bubbles;

  /// Where its tether is clipped on (astronauts).
  final Pt? anchor;

  /// Stable id used for taps: `<spec id>#<member>`.
  String get id => '${spec.id}#$index';
  bool get visible => act != AmbientAct.hidden;

  /// In the air: no ground shadow, not pushed around by animals.
  bool get airborne => act == AmbientAct.fly || spec.motion == 'sky' || spec.motion == 'flutter';

  /// Size factor of this member (chicks are smaller than the hen).
  double get scale => index == 0 ? 1 : spec.small;

  AmbientPose copyWith({double? x, double? y, AmbientAct? act, double? lift, bool? glow}) => AmbientPose(
        spec: spec,
        index: index,
        x: x ?? this.x,
        y: y ?? this.y,
        act: act ?? this.act,
        dx: dx,
        dy: dy,
        k: k,
        lift: lift ?? this.lift,
        layer: layer,
        spin: spin,
        turning: turning,
        glow: glow ?? this.glow,
        bubbles: bubbles,
        anchor: anchor,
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

  /// How dark the sky is at [now]: 0 by day, 1 at night, easing through
  /// dusk (18–21) and dawn (5–7).
  static double darkness(DateTime now) {
    final h = now.hour + now.minute / 60;
    if (h >= 21 || h < 5) return 1;
    if (h >= 18) return (h - 18) / 3;
    if (h < 7) return 1 - (h - 5) / 2;
    return 0;
  }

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
      : FreeSceneRules.allActors(scene, 0, animate: true)
              .where((a) => a.free || scene.plotFor(a.levelId)?.level.place?.motion == 'orbit')
              .length +
          (FreeSceneRules.ambientMoving[scene.type] ?? 0);

  /// Room left for ambient life in the moving-object budget.
  static int room(WorldScene scene) =>
      FreeSceneRules.maxMovingFor(scene.type) - baseMovers(scene);

  /// Everything that moves, ambient life included.
  static int movingObjectCount(WorldScene scene) {
    final specs = present(scene.theme, builtIds(scene));
    return baseMovers(scene) + trim(specs, room(scene)).fold<int>(0, (a, b) => a + b);
  }

  /// Every ambient creature of [scene] at time [t], after trimming to the
  /// budget and stepping around level animals and buildings.
  ///
  /// [taps]: when each creature was last tapped (scene clock), by pose id
  /// and by spec id; a school scatters, an asteroid takes a new course.
  static List<AmbientPose> poses(WorldScene scene, double t,
      {required bool animate, required bool night, Map<String, double> taps = const {}}) {
    final world = AmbientWorld.of(scene.theme);
    final specs = present(scene.theme, builtIds(scene));
    final counts = trim(specs, room(scene));
    final out = [
      for (var i = 0; i < specs.length; i++)
        for (var m = 0; m < counts[i]; m++)
          ...poseAll(specs[i], m, world, t, animate: animate, night: night, taps: taps),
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

  /// Motions that step around obstacles (fliers, swimmers in open water,
  /// orbits and creatures on a fixed spot don't).
  static const _grounded = {'roam', 'path', 'line', 'shore', 'drift'};

  /// Pushes ground creatures out of [obstacles]; obstacles never move.
  static List<AmbientPose> avoid(List<AmbientPose> poses, List<Obstacle> obstacles, AmbientWorld w,
      {int iterations = 4}) {
    if (obstacles.isEmpty) return poses;
    return [
      for (final p in poses)
        if (!p.visible || !_grounded.contains(p.spec.motion) || p.lift > 0)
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

  /// One member's pose at [t] (the leader, for a school).
  static AmbientPose pose(AmbientSpec s, int i, AmbientWorld w, double t,
          {required bool animate, required bool night, Map<String, double> taps = const {}}) =>
      poseAll(s, i, w, t, animate: animate, night: night, taps: taps).first;

  /// Every drawn creature of member [i]: one, or a whole school.
  ///
  /// At night: `sleep`, `hide`, `home` (go to x, y), `perch`; or keep
  /// going: `keep`, `glow` (and shine), `slow` (fish slow down and gather
  /// by the rocks at x, y).
  static List<AmbientPose> poseAll(AmbientSpec s, int i, AmbientWorld w, double t,
      {required bool animate, required bool night, Map<String, double> taps = const {}}) {
    if (s.motion == 'school') return _school(s, w, t, animate: animate, night: night, taps: taps);
    if (night) {
      switch (s.night) {
        case 'keep':
          if (animate) return [_moving(s, i, w, t, taps)];
        case 'glow':
          return [(animate ? _moving(s, i, w, t, taps) : _rest(s, i, w, night: true)).copyWith(glow: true)];
        case 'slow':
          if (animate) return [_moving(s, i, w, t * 0.35, taps)];
      }
      final rest = _rest(s, i, w, night: true);
      return [
        switch (s.night) {
          'hide' => rest.copyWith(act: AmbientAct.hidden),
          'home' => AmbientPose(
              spec: s, index: i, x: s.x + i * 0.04, y: s.y, act: AmbientAct.sleep, lift: s.lift),
          'keep' || 'slow' => rest,
          _ => rest.copyWith(act: AmbientAct.sleep),
        },
      ];
    }
    if (!animate) return [_rest(s, i, w, night: false)];
    return [_moving(s, i, w, t, taps)];
  }

  static double? _age(Map<String, double> taps, String key, double t) {
    final at = taps[key];
    return at == null ? null : t - at;
  }

  static AmbientPose _moving(AmbientSpec s, int i, AmbientWorld w, double t, Map<String, double> taps) {
    final age = _age(taps, '${s.id}#$i', t);
    return switch (s.motion) {
      'jelly' => _jelly(s, i, w, t, age),
      'anchor' => _anchor(s, i, w, t),
      'nest' => _nest(s, i, t, age),
      'ray' => _ray(s, i, w, t, age),
      'tether' => _tether(s, i, w, t),
      'orbit' => _orbit(s, i, w, t),
      'drift' => _drift(s, i, w, t, age),
      'rare' => _rare(s, i, t),
      'roam' => _roam(s, i, w, t),
      'path' => _path(s, i, w, t),
      'line' => _line(s, i, w, t),
      'shore' => _shore(s, i, w, t),
      'sky' => _sky(s, i, w, t),
      'flutter' => _flutter(s, i, w, t),
      'spot' => _spot(s, i, t),
      'nap' => _rest(s, i, w, night: false),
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
      case 'nap':
        // Fast asleep in one place, day and night (the sloth).
        return at(s.x, s.y, AmbientAct.idle, dx: 1, lift: s.lift);
      case 'spot':
        return at(s.x + i * 0.12, s.y, AmbientAct.idle, dx: face, lift: s.lift);
      case 'jelly' || 'ray':
        final r = w.region(s.region);
        if (r == null) break;
        final g = FloatMotion.glide(t: 0, seed: s.seed + i * 37, cx: r.x, cy: r.y, rx: r.rx, ry: r.ry);
        return at(g.x, g.y, night && s.motion == 'ray' ? AmbientAct.sleep : AmbientAct.idle, dx: face);
      case 'anchor':
        if (w.perches.isEmpty) break;
        final p = w.perches[(s.seed + i) % w.perches.length];
        return at(p.x, p.y, AmbientAct.idle, dx: face);
      case 'nest':
        return at(s.x, s.y, AmbientAct.rest, dx: face);
      case 'tether':
        if (w.perches.isEmpty) break;
        final p = w.perches[(s.seed + i) % w.perches.length];
        final a = s.seed * 1.3 + i * 2.0;
        return AmbientPose(
            spec: s, index: i, x: p.x + math.cos(a) * s.reach, y: p.y + math.sin(a) * s.reach * 0.7,
            act: AmbientAct.idle, dx: face, anchor: (p.x, p.y));
      case 'orbit' || 'drift':
        return _moving(s, i, w, 0, const {}).copyWith(act: AmbientAct.idle);
      case 'rare':
        return at(s.x, s.y, AmbientAct.hidden);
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
    if (ps.isEmpty) {
      // Nowhere to land (a town with no fences or flowers yet): the flock
      // just crosses the sky.
      final q = (tt / (skyPeriod * 2)) % 1.0;
      return AmbientPose(
          spec: s, index: i, x: -0.1 + q * 1.2, y: 0.12 + 0.03 * i + 0.01 * math.sin(tt * 3),
          act: AmbientAct.fly, dx: 1, k: (tt * 2) % 1.0);
    }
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

  // ------------------------------------------------- water and space

  /// A school of small fish: one moving object, [AmbientSpec.flock] fish.
  static List<AmbientPose> _school(AmbientSpec s, AmbientWorld w, double t,
      {required bool animate, required bool night, required Map<String, double> taps}) {
    final r = w.region(s.region);
    if (r == null || s.flock <= 0) return const [];
    // At night they slow down and gather by the rocks (x, y).
    final (cx, cy, rx, ry) = night ? (s.x, s.y, r.rx * 0.3, r.ry * 0.4) : (r.x, r.y, r.rx, r.ry);
    final tt = animate ? (night ? t * 0.35 : t) : 0.0;
    final age = animate ? _age(taps, s.id, t) : null;
    final fish = FloatMotion.school(
      t: tt,
      seed: s.seed,
      n: s.flock,
      cx: cx,
      cy: cy,
      rx: rx,
      ry: ry,
      spread: s.size * 2.2,
      aspect: w.sx / w.sy,
      pace: s.speed / 0.02,
      tapAge: age,
      minGap: s.size * 0.7,
    );
    // Bubbles when the school swings round.
    final lead = FloatMotion.glide(t: tt - 0.8, seed: s.seed, cx: cx, cy: cy, rx: rx, ry: ry, pace: s.speed / 0.02);
    final turning = animate && lead.dx.sign != fish.first.dx.sign;
    return [
      for (final (j, f) in fish.indexed)
        AmbientPose(
          spec: s,
          index: j,
          x: f.x,
          y: f.y,
          dx: f.dx,
          dy: f.dy,
          act: animate ? AmbientAct.swim : AmbientAct.idle,
          turning: true,
          bubbles: turning && j % 4 == 0,
        ),
    ];
  }

  /// Jellyfish: pulses up, sinks slowly, drifts on a lazy curve; a tap
  /// sends it up a little.
  static AmbientPose _jelly(AmbientSpec s, int i, AmbientWorld w, double t, double? age) {
    final r = w.region(s.region)!;
    final g = FloatMotion.glide(t: t, seed: s.seed + i * 37, cx: r.x, cy: r.y, rx: r.rx, ry: r.ry, pace: s.speed / 0.02);
    const beat = 3.2;
    final c = ((t + i * 1.1) % beat) / beat;
    // Quick rise while contracting, slow sink after: periodic, so it never leaves.
    final rise = c < 0.27 ? c / 0.27 : 1 - (c - 0.27) / 0.73;
    final up = rise * r.ry * 0.25 + (age == null ? 0 : FloatMotion.outAndBack(age, 1.4) * r.ry * 0.6);
    return AmbientPose(spec: s, index: i, x: g.x, y: g.y - up, act: AmbientAct.swim, dx: g.dx, dy: g.dy, k: c);
  }

  /// Seahorse: tail wrapped round a seaweed, swaying; now and then a short
  /// swim (with bubbles) to the next one.
  static AmbientPose _anchor(AmbientSpec s, int i, AmbientWorld w, double t) {
    final ps = w.perches;
    const hold = 28.0, swim = 6.0;
    final tt = t + i * 9 + s.seed * 3;
    final n = (tt / (hold + swim)).floor();
    final local = tt % (hold + swim);
    final from = ps[(s.seed + i + n) % ps.length];
    final to = ps[(s.seed + i + n + 1) % ps.length];
    if (local < hold) {
      return AmbientPose(
          spec: s, index: i, x: from.x + math.sin(t * 1.1 + i) * 0.004, y: from.y,
          act: AmbientAct.idle, dx: math.sin(t * 0.2 + i) >= 0 ? 1 : -1, k: local / hold);
    }
    final q = (local - hold) / swim;
    final e = q * q * (3 - 2 * q);
    final bulge = math.sin(math.pi * q) * 0.05;
    return AmbientPose(
      spec: s,
      index: i,
      x: from.x + (to.x - from.x) * e,
      y: from.y + (to.y - from.y) * e - bulge,
      act: AmbientAct.swim,
      dx: to.x - from.x,
      dy: (to.y - from.y) - math.cos(math.pi * q) * 0.05,
      k: q,
      turning: true,
      bubbles: true,
    );
  }

  /// Clownfish: in and out of its anemone (x, y); a tap sends it inside.
  static AmbientPose _nest(AmbientSpec s, int i, double t, double? age) {
    const out = 9.0, inside = 5.0;
    final tt = (t + s.seed * 2.3 + i * 4) % (out + inside);
    if (tt >= out || (age != null && age >= 0 && age < 4)) {
      return AmbientPose(spec: s, index: i, x: s.x, y: s.y, act: AmbientAct.rest, k: tt / (out + inside));
    }
    // A small loop above the anemone, easing out and back in.
    final k = tt / out;
    final reach = math.sin(math.pi * k);
    final a = k * 2 * math.pi + s.seed;
    final x = s.x + math.cos(a) * 0.035 * reach;
    final y = s.y - 0.025 * reach + math.sin(a) * 0.012 * reach;
    return AmbientPose(
        spec: s, index: i, x: x, y: y, act: AmbientAct.swim,
        dx: -math.sin(a), dy: math.cos(a) * 0.3, k: k, turning: true);
  }

  /// Stingray: glides low over the sand, now and then buries itself (only
  /// the eyes show); a tap makes it shoot out and away, then settle back.
  static AmbientPose _ray(AmbientSpec s, int i, AmbientWorld w, double t, double? age) {
    final r = w.region(s.region)!;
    const go = 28.0, buried = 12.0;
    final tt = t + i * 13;
    final m = _moved(tt, go, buried);
    final g = FloatMotion.glide(t: m, seed: s.seed + i * 37, cx: r.x, cy: r.y, rx: r.rx, ry: r.ry, pace: s.speed / 0.02);
    final fleeing = age != null && age >= 0 && age < 5;
    final flee = fleeing ? FloatMotion.outAndBack(age, 5) : 0.0;
    final len = math.sqrt(g.dx * g.dx + g.dy * g.dy);
    final (ux, uy) = len < 1e-9 ? (1.0, 0.0) : (g.dx / len, g.dy / len);
    final x = g.x + ux * flee * r.rx * 0.5;
    final onSand = tt % (go + buried) >= go;
    return AmbientPose(
      spec: s,
      index: i,
      x: x.clamp(r.x - r.rx, r.x + r.rx),
      y: g.y,
      act: onSand && !fleeing ? AmbientAct.rest : AmbientAct.swim,
      dx: g.dx,
      dy: g.dy,
      k: (tt % (go + buried)) / (go + buried),
      turning: true,
    );
  }

  /// Astronaut on a tether: floats around its clip point, repairs panels,
  /// and now and then moves to the next clip point along the station.
  static AmbientPose _tether(AmbientSpec s, int i, AmbientWorld w, double t) {
    final ps = w.perches;
    const stay = 31.0, move = 9.0;
    final tt = t + i * 17 + s.seed * 5;
    final n = (tt / (stay + move)).floor();
    final local = tt % (stay + move);
    final from = ps[(s.seed + i + n) % ps.length];
    final to = ps[(s.seed + i + n + 1) % ps.length];
    final q = local < stay ? 0.0 : (local - stay) / move;
    final e = q * q * (3 - 2 * q);
    final ax = from.x + (to.x - from.x) * e, ay = from.y + (to.y - from.y) * e;
    final a = s.seed * 1.3 + i * 2.0 + t * 0.12;
    final reach = s.reach * (0.8 + 0.2 * math.sin(t * 0.5 + i));
    final x = ax + math.cos(a) * reach, y = ay + math.sin(a) * reach * 0.7;
    final repairing = local >= 8 && local < 16;
    return AmbientPose(
      spec: s,
      index: i,
      x: x,
      y: y,
      act: q > 0 ? AmbientAct.swim : (repairing ? AmbientAct.special : AmbientAct.idle),
      dx: -math.sin(a),
      dy: math.cos(a),
      k: local < stay ? local / stay : q,
      spin: 0.25 * math.sin(t * 0.3 + i),
      anchor: (ax, ay),
    );
  }

  /// Satellites and the drone: a tilted orbit; in front of its centre for
  /// half a lap, behind it for the other half.
  static AmbientPose _orbit(AmbientSpec s, int i, AmbientWorld w, double t) {
    final r = w.region(s.region)!;
    final o = FloatMotion.orbit(
        t: t, cx: r.x, cy: r.y, rx: r.rx, ry: r.ry, tilt: s.tilt, period: s.period, phase: s.seed * 0.17 + i / math.max(1, s.count));
    return AmbientPose(
      spec: s,
      index: i,
      x: o.x,
      y: o.y,
      act: AmbientAct.fly,
      dx: o.dx,
      dy: o.dy,
      k: (t % 2) / 2,
      layer: o.z >= 0 ? 2 : 0,
      spin: s.tilt + math.sin(t * 0.2 + i) * 0.1,
    );
  }

  /// Asteroids: drift slowly across a band and tumble; a tap pushes one
  /// onto a new course (it stays on it).
  static AmbientPose _drift(AmbientSpec s, int i, AmbientWorld w, double t, double? age) {
    final r = w.region(s.region)!;
    final rnd = math.Random(s.seed * 97 + i);
    final x0 = rnd.nextDouble(), phase = rnd.nextDouble() * 6.28;
    final dir = rnd.nextBool() ? 1.0 : -1.0;
    final speed = s.speed * (0.7 + rnd.nextDouble() * 0.6);
    // Wraps off-canvas (outside 0–1), so it is never seen jumping.
    final span = 1.3;
    final x = ((x0 + dir * t * speed) % span + span) % span - 0.15;
    final push = age == null ? 0.0 : FloatMotion.nudge(age) * (i.isEven ? 1 : -1);
    final y = (r.y + r.ry * 0.8 * math.sin(t * 0.03 + phase) + push * r.ry * 0.9)
        .clamp(r.y - r.ry, r.y + r.ry);
    final spinRate = (0.15 + rnd.nextDouble() * 0.3) * (rnd.nextBool() ? 1 : -1) * (1 + push.abs() * 2);
    return AmbientPose(
      spec: s,
      index: i,
      x: x,
      y: y,
      act: AmbientAct.fly,
      dx: dir,
      dy: math.cos(t * 0.03 + phase) * 0.03,
      spin: t * spinRate + phase,
    );
  }

  /// A rare visitor (a friendly saucer, a far-away star whale): crosses
  /// the scene now and then, waving halfway.
  static AmbientPose _rare(AmbientSpec s, int i, double t) {
    final k = FloatMotion.rare(t, s.seed + i, every: s.every, duration: s.duration);
    if (k == null) return AmbientPose(spec: s, index: i, x: s.x, y: s.y, act: AmbientAct.hidden);
    final left = FloatMotion.rareFromLeft(t, s.seed + i, s.every);
    final x = left ? -0.15 + 1.3 * k : 1.15 - 1.3 * k;
    final y = s.y + 0.02 * math.sin(k * 4 * math.pi);
    return AmbientPose(
      spec: s,
      index: i,
      x: x,
      y: y,
      act: k > 0.42 && k < 0.58 ? AmbientAct.special : AmbientAct.fly,
      dx: left ? 1 : -1,
      dy: 0.02 * math.cos(k * 4 * math.pi),
      k: k,
    );
  }
}
