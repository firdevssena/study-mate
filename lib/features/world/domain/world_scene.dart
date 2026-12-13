/// Pure world-scene rules: where every level stands on the isometric grid,
/// what state its plot is in (locked, empty, under construction, built,
/// wilted) and in which order things are drawn. No Flutter imports, so it
/// is unit-tested directly.
library;

import 'dart:math' as math;

import '../../catalog/domain/catalog.dart';
import '../../progress/domain/progress_rules.dart';

/// One grown item (a completed focus session) as the scene sees it.
typedef PlacedItem = ({String levelId, bool wilted});

enum PlotStatus {
  /// Not unlocked yet: an empty plot with a sign (minutes / coins).
  locked,

  /// Unlocked but never built.
  empty,

  /// Being built by the running focus session.
  construction,

  /// Built at least once and healthy.
  built,

  /// Its newest item wilted after a give-up; the next session repairs it.
  wilted,
}

/// Matches the seed / young / full art stages in docs/ASSETS.md.
enum BuildStage { foundation, half, full }

class PlotView {
  const PlotView({
    required this.level,
    required this.tile,
    required this.status,
    required this.stars,
    required this.isSelected,
    this.stage,
  });

  final Level level;

  /// Grid cell in isoGrid worlds; null in free (space, underwater) worlds.
  final TilePos? tile;
  final PlotStatus status;

  /// How many times it was built (completed sessions with this level).
  final int stars;

  /// The level the next session builds.
  final bool isSelected;

  /// Only while [status] is [PlotStatus.construction].
  final BuildStage? stage;

  /// Under construction on top of an already standing building.
  bool get isRebuilding => status == PlotStatus.construction && stars > 0;

  @override
  bool operator ==(Object other) =>
      other is PlotView &&
      other.level.id == level.id &&
      other.tile == tile &&
      other.status == status &&
      other.stars == stars &&
      other.isSelected == isSelected &&
      other.stage == stage;

  @override
  int get hashCode =>
      Object.hash(level.id, tile, status, stars, isSelected, stage);
}

class WorldScene {
  const WorldScene({
    required this.theme,
    required this.spec,
    required this.plots,
    this.history = const [],
    this.progress,
    this.editing = false,
    this.cursor,
  });

  /// Building mode: the grid shows, and [cursor] marks the chosen tile.
  final bool editing;
  final TilePos? cursor;

  /// The running focus session's progress (0–1) while something is being
  /// built, else null.
  final double? progress;

  /// Every grown item with its date (orchard trees need age and order).
  final List<({String levelId, bool wilted, DateTime at})> history;

  final StudyTheme theme;

  /// Grid layout (isoGrid only).
  final SceneSpec? spec;
  final List<PlotView> plots;

  SceneType get type => theme.sceneType;

  /// Something wilted: the space station switches to red alert.
  bool get anyWilted => plots.any((p) => p.status == PlotStatus.wilted);

  /// Plots with a building standing (healthy or wilted).
  int get builtCount => plots.where((p) => p.stars > 0).length;

  PlotView? plotFor(String levelId) {
    for (final p in plots) {
      if (p.level.id == levelId) return p;
    }
    return null;
  }

  @override
  bool operator ==(Object other) =>
      other is WorldScene &&
      other.theme.id == theme.id &&
      other.editing == editing &&
      other.cursor == cursor &&
      other._groundKey == _groundKey &&
      _listEquals(other.plots, plots);

  /// Painted ground and scenery (roads, water, trees), so erasing one
  /// repaints at once.
  String get _groundKey => [
    for (final d in spec?.decorations ?? const <SceneDecoration>[])
      '${d.type}|${d.sprite}|${d.at?.x},${d.at?.y}|'
          '${d.rect?.tiles.map((t) => '${t.x},${t.y}').join(';')}',
  ].join('/');

  @override
  int get hashCode => Object.hash(theme.id, Object.hashAll(plots));
}

bool _listEquals<T>(List<T> a, List<T> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

/// 2:1 isometric projection. Tile (x, y) → the centre of its diamond in
/// scene units; [originX] shifts the grid so x = 0 is the left edge and
/// [top] leaves room above the back row for tall buildings.
class IsoProjection {
  const IsoProjection({
    required this.tileW,
    required this.tileH,
    required this.gridW,
    required this.gridH,
    this.top = 0,
  });

  factory IsoProjection.of(SceneSpec s, {double top = 0}) => IsoProjection(
    tileW: s.tileW.toDouble(),
    tileH: s.tileH.toDouble(),
    gridW: s.gridW,
    gridH: s.gridH,
    top: top,
  );

  final double tileW, tileH, top;
  final int gridW, gridH;

  double get originX => gridH * tileW / 2;
  double get width => (gridW + gridH) * tileW / 2;
  double get height => top + (gridW + gridH) * tileH / 2;

  /// Centre of tile (x, y); fractional values work for moving things.
  (double, double) toScene(double x, double y) =>
      (originX + (x - y) * tileW / 2, top + (x + y + 1) * tileH / 2);

  /// Inverse of [toScene] (fractional tile coordinates).
  (double, double) toTile(double sx, double sy) {
    final a = (sx - originX) / (tileW / 2); // x - y
    final b = (sy - top) / (tileH / 2) - 1; // x + y
    return ((a + b) / 2, (b - a) / 2);
  }
}

class WorldSceneRules {
  const WorldSceneRules._();

  /// Developer preview: draw every level as built, without earning it.
  /// Only switchable in debug builds (Settings → Developer).
  static bool previewAll = false;

  static BuildStage stageFor(double fraction) => fraction < 1 / 3
      ? BuildStage.foundation
      : fraction < 2 / 3
      ? BuildStage.half
      : BuildStage.full;

  /// Draw back-to-front: larger x + y is closer to the viewer.
  static double depth(double x, double y) => x + y + x * 0.001;

  /// Layout for themes without a hand-made scene: a square grid of plots
  /// with paths between the rows (a square map fits a phone best).
  static SceneSpec autoSpec(int levelCount) {
    final cols = _autoCols(levelCount);
    final rows = (levelCount / cols).ceil();
    final size = math.max(cols, rows) * 2 + 1;
    return SceneSpec(
      gridW: size,
      gridH: size,
      decorations: [
        for (var r = 0; r < rows - 1; r++)
          SceneDecoration(
            type: 'path',
            rect: TileRect(0, r * 2 + 2, size, 1),
            color: '#C9A66B',
          ),
      ],
    );
  }

  static TilePos autoTile(int index, int levelCount) {
    final cols = _autoCols(levelCount);
    return TilePos((index % cols) * 2 + 1, (index ~/ cols) * 2 + 1);
  }

  static int _autoCols(int n) => math.max(1, math.sqrt(n).ceil());

  static SceneSpec? specFor(StudyTheme theme) =>
      theme.sceneType != SceneType.isoGrid
      ? null
      : theme.scene ?? autoSpec(theme.levels.length);

  static TilePos? tileFor(StudyTheme theme, Level level) {
    if (theme.sceneType != SceneType.isoGrid) return null;
    if (theme.scene != null && level.tile != null) return level.tile!;
    return autoTile(theme.levels.indexOf(level), theme.levels.length);
  }

  /// [constructionFraction] is the running focus session's progress (0–1),
  /// or null when nothing is being built (idle, paused break, …).
  static WorldScene build({
    required StudyTheme theme,
    required int themeMinutes,
    required Set<String> unlockedIds,
    required List<PlacedItem> items,
    required String selectedLevelId,
    double? constructionFraction,
    ProgressRules rules = const ProgressRules(),
    List<({String levelId, bool wilted, DateTime at})> history = const [],
    bool editing = false,
    TilePos? cursor,
  }) {
    final byLevel = <String, List<PlacedItem>>{};
    for (final i in items) {
      (byLevel[i.levelId] ??= []).add(i);
    }

    final plots = <PlotView>[];
    for (final level in theme.levels) {
      final mine = byLevel[level.id] ?? const <PlacedItem>[];
      final selected = level.id == selectedLevelId;
      final unlocked = rules.isUnlocked(
        level: level,
        themeMinutes: themeMinutes,
        unlockedIds: unlockedIds,
      );

      PlotStatus status;
      BuildStage? stage;
      if (selected && constructionFraction != null && unlocked) {
        status = PlotStatus.construction;
        stage = stageFor(constructionFraction.clamp(0, 1));
      } else if (previewAll && mine.isEmpty) {
        status = PlotStatus.built;
      } else if (mine.isNotEmpty) {
        status = mine.last.wilted ? PlotStatus.wilted : PlotStatus.built;
      } else {
        status = unlocked ? PlotStatus.empty : PlotStatus.locked;
      }

      plots.add(
        PlotView(
          level: level,
          tile: tileFor(theme, level),
          status: status,
          stars: previewAll && mine.isEmpty ? 1 : mine.length,
          isSelected: selected,
          stage: stage,
        ),
      );
    }
    return WorldScene(
      theme: theme,
      spec: specFor(theme),
      plots: plots,
      history: history,
      editing: editing,
      cursor: cursor,
      progress: plots.any((p) => p.status == PlotStatus.construction)
          ? constructionFraction
          : null,
    );
  }
}
