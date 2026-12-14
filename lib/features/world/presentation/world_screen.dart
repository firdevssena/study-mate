import 'dart:async';

import '../../progress/presentation/account_badge.dart';

import 'package:flutter/services.dart' show HapticFeedback;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n_x.dart';
import '../../catalog/data/catalog_repository.dart';
import '../../progress/application/progress_service.dart';
import '../../settings/application/settings_controller.dart';
import '../../timer/application/timer_controller.dart';
import '../../timer/domain/pomodoro.dart';

import 'package:go_router/go_router.dart';

import '../../catalog/domain/catalog.dart' show SceneType, TilePos;
import '../domain/layout.dart';
import '../domain/town_plan.dart';
import 'town_builder_panel.dart';
import '../domain/world_scene.dart';
import 'building_sheet.dart';
import 'renovate_panel.dart';
import 'world_scene_view.dart';

/// "My World": the selected world full screen (no timer). The tabs on top
/// browse other worlds without switching; a button switches.
class WorldScreen extends ConsumerStatefulWidget {
  const WorldScreen({super.key, this.edit = false, this.view});

  /// Show this world first (a theme id), without choosing it.
  final String? view;

  /// Open straight into arranging (or building, for free-build worlds).
  final bool edit;

  @override
  ConsumerState<WorldScreen> createState() => _WorldScreenState();
}

class _WorldScreenState extends ConsumerState<WorldScreen> {
  late String? _viewing = widget.view;
  Timer? _tick;

  /// Arranging the world: the item picked to move, if any.
  var _renovating = false;
  String? _picked;

  void _toast(String text) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(text),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );

  /// A tap while arranging: pick an unlocked item, then tap where it goes.
  Future<void> _renovateTap(ProgressSnapshot s, PlotView p) async {
    final l = context.l10n;
    final picked = _picked == null ? null : s.theme.levelById(_picked!);
    if (picked == null) {
      if (p.status == PlotStatus.locked) {
        _toast(l.renovateUnlockFirst);
        return;
      }
      HapticFeedback.selectionClick();
      setState(() => _picked = p.level.id);
      return;
    }
    if (p.level.id == picked.id) {
      setState(() => _picked = null);
      return;
    }
    if (!LayoutRules.compatible(picked, p.level)) {
      _toast(l.renovateCantGo);
      return;
    }
    HapticFeedback.mediumImpact();
    setState(() => _picked = null);
    await ref
        .read(progressServiceProvider)
        .swapSpots(s.theme.id, picked.id, p.level.id);
  }

  /// Building the town: what a tap does, and the chosen square.
  var _building = false;
  var _autoEditDone = false;
  TownTool? _tool;
  TilePos? _cursor;

  // Which way new scenery faces (0-3), set with the turn button.
  int _placeDir = 0;

  /// The world as it was when editing began; put back if the player
  /// leaves (another tab, another world) without tapping Done.
  ({String themeId, ({String? plan, String? layout}) saved})? _draft;
  late final _progress = ref.read(progressServiceProvider);

  /// Done: keep the changes.
  void _finishEdit() => _draft = null;

  /// Editing ended some other way: undo it.
  void _undoUnfinishedEdit() {
    final d = _draft;
    if (d == null) return;
    _draft = null;
    unawaited(_progress.cancelEdit(d.themeId, d.saved));
  }

  void _stopBuilding() => setState(() {
    _finishEdit();
    _building = false;
    _tool = null;
    _cursor = null;
  });

  Future<void> _savePlan(ProgressSnapshot s, TownPlan next) async {
    HapticFeedback.selectionClick();
    await ref.read(progressServiceProvider).savePlan(s.theme.id, next);
  }

  /// A tap on a square while building the town.
  Future<void> _buildTap(ProgressSnapshot s, TilePos t) async {
    final plan = s.plan;
    if (plan == null) return;
    switch (_tool) {
      case PlaceItemTool(:final levelId):
        setState(() {
          _tool = null;
          _cursor = t;
        });
        await _savePlan(s, plan.place(levelId, t));
        // Nothing on the map to build yet: build this one next.
        if (s.selectedLevel.offMap ||
            !plan.items.containsKey(s.selectedLevel.id)) {
          await ref
              .read(progressServiceProvider)
              .selectLevel(s.theme.id, levelId);
        }
      case DecorTool(:final kind):
        // The piece just put down is the one the turn button turns.
        setState(() => _cursor = t);
        await _savePlan(s, plan.putDecor(kind, t, dir: _placeDir));
      case GroundTool(:final kind):
        await _savePlan(s, plan.paint(kind, t));
      case EraseTool():
        await _savePlan(s, plan.erase(t));
      case null:
        final here = plan.thingAt(t);
        final c = _cursor;
        final chosen = c == null ? null : plan.thingAt(c);
        final canMove =
            c != null &&
            c != t &&
            switch ((chosen, here)) {
              (ItemThing(), null || GroundThing() || ItemThing()) => true,
              (DecorThing(), null || GroundThing()) => true,
              _ => false,
            };
        if (canMove) {
          setState(() => _cursor = t);
          if (chosen is ItemThing) {
            await _savePlan(s, plan.place(chosen.levelId, t));
          } else if (plan.decorAt(c) case final d?) {
            var next = plan.erase(c).putDecor(d.kind, t);
            for (var i = 0; i < d.dir; i++) {
              next = next.turn(t);
            }
            await _savePlan(s, next);
          }
        } else if (here is ItemThing || here is DecorThing) {
          setState(() => _cursor = c == t ? null : t);
        } else {
          setState(() => _cursor = null);
        }
    }
  }

  @override
  void dispose() {
    _undoUnfinishedEdit();
    _tick?.cancel();
    super.dispose();
  }

  /// Construction moves in stages, so a slow refresh is enough here.
  void _syncTick(bool building) {
    if (building && _tick == null) {
      _tick = Timer.periodic(const Duration(seconds: 10), (_) {
        if (mounted) setState(() {});
      });
    } else if (!building && _tick != null) {
      _tick!.cancel();
      _tick = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final selected = ref.watch(
      settingsProvider.select((s) => s.selectedThemeId),
    );
    final themes = ref.watch(catalogProvider).value?.visibleThemes ?? const [];
    final timer = ref.watch(timerControllerProvider);
    // Follow a world switch made elsewhere (e.g. the focus tab's picker).
    ref.listen(
      settingsProvider.select((s) => s.selectedThemeId),
      (_, _) => setState(() {
        _viewing = null;
        _renovating = false;
        _picked = null;
        _building = false;
        _tool = null;
        _cursor = null;
      }),
    );
    final viewing = _viewing ?? selected;
    if (viewing == null) return const SizedBox.shrink();

    final snap = ref.watch(worldSnapshotProvider(viewing));
    if (widget.edit && !_autoEditDone && snap.value != null) {
      _autoEditDone = true;
      final s = snap.value!;
      if (s.theme.freeBuild && s.plan != null) {
        _building = true;
      } else if (LayoutRules.canRenovate(s.theme)) {
        _renovating = true;
      }
    }
    // Leaving this tab mid-edit counts as leaving without Done.
    if (!TickerMode.valuesOf(context).enabled && (_building || _renovating)) {
      _building = false;
      _renovating = false;
      _picked = null;
      _tool = null;
      _cursor = null;
    }
    if (_building || _renovating) {
      if (_draft == null && snap.value != null) {
        _draft = (themeId: snap.value!.theme.id, saved: _progress.beginEdit(snap.value!.theme.id));
      }
    } else if (_draft != null) {
      _undoUnfinishedEdit();
    }
    final active = timer.active;
    final phase = active?.phase ?? timer.nextPhase;
    final building =
        active != null && phase == Phase.focus && viewing == selected;
    _syncTick(building);
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: snap.when(
              loading: () => Center(child: Text(l.loading)),
              error: (_, _) => Center(child: Text(l.errorGeneric)),
              data: (s) => s == null
                  ? const SizedBox.shrink()
                  : WorldSceneView(
                      key: ValueKey(s.theme.id),
                      scene: sceneFromSnapshot(
                        s,
                        constructionFraction: building
                            ? active.progress(DateTime.now())
                            : null,
                        highlight: _renovating ? (_picked ?? '') : null,
                        editing: _building,
                        cursor: _building ? _cursor : null,
                      ),
                      evening: phase == Phase.focus ? 0 : 1,
                      onTileTap: _building ? (t) => _buildTap(s, t) : null,
                      onPlotTap: (p, plantedAt) => _renovating
                          ? _renovateTap(s, p)
                          : showBuildingSheet(
                              context,
                              plot: p,
                              themeId: s.theme.id,
                              plantedAt: plantedAt,
                            ),
                    ),
            ),
          ),
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    if (context.canPop())
                      Padding(
                        padding: const EdgeInsets.only(left: 8),
                        child: Material(
                          color: cs.surface.withValues(alpha: 0.92),
                          shape: const CircleBorder(),
                          elevation: 2,
                          child: IconButton(
                            tooltip: MaterialLocalizations.of(
                              context,
                            ).backButtonTooltip,
                            icon: const Icon(Icons.arrow_back_rounded),
                            onPressed: () => context.pop(),
                          ),
                        ),
                      ),
                    Expanded(
                      child: SizedBox(
                        height: 48,
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          children: [
                            for (final t in themes)
                              Padding(
                                padding: const EdgeInsets.only(right: 6),
                                child: ChoiceChip(
                                  label: Text(
                                    '${t.emoji} ${t.name.of(context.lang)}',
                                  ),
                                  selected: t.id == viewing,
                                  backgroundColor: cs.surface.withValues(
                                    alpha: 0.9,
                                  ),
                                  onSelected: (_) => setState(() {
                                    _viewing = t.id;
                                    _renovating = false;
                                    _picked = null;
                                    _building = false;
                                    _tool = null;
                                    _cursor = null;
                                  }),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.only(right: 12),
                      child: AccountBadge(),
                    ),
                  ],
                ),
                if (snap.value case final s?)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Wrap(
                      spacing: 6,
                      children: [
                        _Stat('⏱️ ${l.themeMinutes(s.themeMinutes)}'),
                        if (LayoutRules.canRenovate(s.theme) && !_renovating)
                          ActionChip(
                            avatar: const Icon(
                              Icons.open_with_rounded,
                              size: 18,
                            ),
                            label: Text(l.renovate),
                            onPressed: () => setState(() {
                              _renovating = true;
                              _picked = null;
                            }),
                          ),
                        if (s.theme.freeBuild && s.plan != null && !_building)
                          ActionChip(
                            avatar: const Icon(Icons.construction, size: 18),
                            label: Text(l.townBuild),
                            onPressed: () => setState(() {
                              _building = true;
                              _tool = null;
                              _cursor = null;
                            }),
                          ),
                        if (s.theme.sceneType == SceneType.worldTour)
                          ActionChip(
                            avatar: const Icon(Icons.menu_book, size: 18),
                            label: Text(l.passport),
                            onPressed: () => context.push('/passport'),
                          ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          if (_building && snap.value != null)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: TownBuilderPanel(
                snapshot: snap.value!,
                tool: _tool,
                cursorThing: _cursor == null
                    ? null
                    : snap.value!.plan?.thingAt(_cursor!),
                onTool: (t) => setState(() {
                  _tool = t;
                  _cursor = null;
                }),
                canTurnTool: _tool is DecorTool,
                onLocked: (level) {
                  final plot = sceneFromSnapshot(snap.value!).plotFor(level.id);
                  if (plot != null) {
                    showBuildingSheet(
                      context,
                      plot: plot,
                      themeId: snap.value!.theme.id,
                    );
                  }
                },
                onTurn: () {
                  final s = snap.value!;
                  // While putting scenery down, later pieces face the same way.
                  if (_tool is DecorTool) setState(() => _placeDir = (_placeDir + 1) % 4);
                  if (_cursor case final c? when s.plan != null) {
                    _savePlan(s, s.plan!.turn(c));
                  }
                },
                onRemove: () {
                  final s = snap.value!;
                  final c = _cursor;
                  if (c == null || s.plan == null) return;
                  setState(() => _cursor = null);
                  _savePlan(s, s.plan!.erase(c));
                },
                onDone: _stopBuilding,
              ),
            )
          else if (_renovating && snap.value != null)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: RenovatePanel(
                snapshot: snap.value!,
                picked: _picked,
                onPick: (id) =>
                    setState(() => _picked = _picked == id ? null : id),
                onLocked: (p) => showBuildingSheet(
                  context,
                  plot: p,
                  themeId: snap.value!.theme.id,
                ),
                onReset: () {
                  setState(() => _picked = null);
                  ref
                      .read(progressServiceProvider)
                      .resetLayout(snap.value!.theme.id);
                },
                onDone: () => setState(() {
                  _finishEdit();
                  _renovating = false;
                  _picked = null;
                }),
              ),
            )
          else if (viewing != selected)
            Positioned(
              left: 24,
              right: 24,
              bottom: 20 + MediaQuery.paddingOf(context).bottom,
              child: FilledButton.icon(
                onPressed: active != null
                    ? null
                    : () => ref
                          .read(settingsProvider.notifier)
                          .selectTheme(viewing),
                icon: const Icon(Icons.swap_horiz),
                label: Text(
                  active != null ? l.lockedDuringSession : l.studyInThisWorld,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.surface.withValues(alpha: 0.9),
      borderRadius: BorderRadius.circular(14),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      child: Text(text, style: Theme.of(context).textTheme.labelLarge),
    ),
  );
}
