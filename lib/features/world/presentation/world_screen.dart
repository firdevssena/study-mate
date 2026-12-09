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

import '../../catalog/domain/catalog.dart' show SceneType;
import '../domain/layout.dart';
import '../domain/world_scene.dart';
import 'building_sheet.dart';
import 'renovate_panel.dart';
import 'world_scene_view.dart';

/// "My World": the selected world full screen (no timer). The tabs on top
/// browse other worlds without switching; a button switches.
class WorldScreen extends ConsumerStatefulWidget {
  const WorldScreen({super.key});

  @override
  ConsumerState<WorldScreen> createState() => _WorldScreenState();
}

class _WorldScreenState extends ConsumerState<WorldScreen> {
  String? _viewing;
  Timer? _tick;

  /// Arranging the world: the item picked to move, if any.
  var _renovating = false;
  String? _picked;

  void _toast(String text) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: Text(text),
      behavior: SnackBarBehavior.floating,
      duration: const Duration(seconds: 2),
    ));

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
    await ref.read(progressServiceProvider).swapSpots(s.theme.id, picked.id, p.level.id);
  }

  @override
  void dispose() {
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
    final selected = ref.watch(settingsProvider.select((s) => s.selectedThemeId));
    final themes = ref.watch(catalogProvider).value?.visibleThemes ?? const [];
    final timer = ref.watch(timerControllerProvider);
    // Follow a world switch made elsewhere (e.g. the focus tab's picker).
    ref.listen(
      settingsProvider.select((s) => s.selectedThemeId),
      (_, _) => setState(() {
        _viewing = null;
        _renovating = false;
        _picked = null;
      }),
    );
    final viewing = _viewing ?? selected;
    if (viewing == null) return const SizedBox.shrink();

    final snap = ref.watch(worldSnapshotProvider(viewing));
    final active = timer.active;
    final phase = active?.phase ?? timer.nextPhase;
    final building = active != null && phase == Phase.focus && viewing == selected;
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
                        constructionFraction: building ? active.progress(DateTime.now()) : null,
                        highlight: _renovating ? (_picked ?? '') : null,
                      ),
                      evening: phase == Phase.focus ? 0 : 1,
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
                    Expanded(
                      child: SizedBox(
                        height: 48,
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          children: [
                            for (final t in themes)
                              Padding(
                                padding: const EdgeInsets.only(right: 6),
                                child: ChoiceChip(
                                  label: Text('${t.emoji} ${t.name.of(context.lang)}'),
                                  selected: t.id == viewing,
                                  backgroundColor: cs.surface.withValues(alpha: 0.9),
                                  onSelected: (_) => setState(() {
                                    _viewing = t.id;
                                    _renovating = false;
                                    _picked = null;
                                  }),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    const Padding(padding: EdgeInsets.only(right: 12), child: AccountBadge()),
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
                            avatar: const Icon(Icons.open_with_rounded, size: 18),
                            label: Text(l.renovate),
                            onPressed: () => setState(() {
                              _renovating = true;
                              _picked = null;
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
          if (_renovating && snap.value != null)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: RenovatePanel(
                snapshot: snap.value!,
                picked: _picked,
                onPick: (id) => setState(() => _picked = _picked == id ? null : id),
                onLocked: (p) => showBuildingSheet(context, plot: p, themeId: snap.value!.theme.id),
                onReset: () {
                  setState(() => _picked = null);
                  ref.read(progressServiceProvider).resetLayout(snap.value!.theme.id);
                },
                onDone: () => setState(() {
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
                    : () => ref.read(settingsProvider.notifier).selectTheme(viewing),
                icon: const Icon(Icons.swap_horiz),
                label: Text(active != null ? l.lockedDuringSession : l.studyInThisWorld),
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
