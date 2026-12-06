import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:ui' show ImageFilter;

import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n_x.dart';
import '../../progress/application/progress_service.dart';
import '../../timer/application/timer_controller.dart';
import 'package:go_router/go_router.dart';

import '../../catalog/domain/catalog.dart' show SceneType;
import '../domain/world_scene.dart';

/// Details of one building: name, opening date, minutes, and the actions
/// that used to live in the level list (build next / unlock with coins).
/// What a tap on a world item opens: a visited World Tour city opens its
/// scene; everything else opens the info sheet.
void openWorldItem(
  BuildContext context, {
  required PlotView plot,
  required String themeId,
  required SceneType type,
  DateTime? plantedAt,
}) {
  if (type == SceneType.worldTour && plot.stars > 0) {
    context.push('/city/${plot.level.id}');
    return;
  }
  showBuildingSheet(context, plot: plot, themeId: themeId, plantedAt: plantedAt);
}

Future<void> showBuildingSheet(
  BuildContext context, {
  required PlotView plot,
  required String themeId,
  DateTime? plantedAt,
}) =>
    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      showDragHandle: true,
      builder: (_) => _BuildingSheet(plot: plot, themeId: themeId, plantedAt: plantedAt),
    );

class _BuildingSheet extends ConsumerWidget {
  const _BuildingSheet({required this.plot, required this.themeId, this.plantedAt});
  final PlotView plot;
  final String themeId;

  /// The tapped tree's planting date (orchard).
  final DateTime? plantedAt;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final snap = ref.watch(worldSnapshotProvider(themeId)).value;
    final sessionRunning = ref.watch(
        timerControllerProvider.select((s) => s.active != null));
    final level = plot.level;
    final name = level.name.of(context.lang);
    final text = Theme.of(context).textTheme;
    if (snap == null) return const SizedBox(height: 200);

    // The sheet stays open after buying / selecting, so read live state.
    final unlocked = snap.isUnlocked(level);
    final selected = snap.selectedLevel.id == level.id;
    final opened = snap.openedAt(level);
    final minutes = snap.levelMinutes[level.id] ?? 0;

    final status = switch (plot.status) {
      _ when !unlocked =>
        l.lockedNeeds(level.requiredMinutes, level.coinPrice),
      PlotStatus.construction => l.underConstruction,
      PlotStatus.wilted => l.wiltedBuilding,
      PlotStatus.built => l.builtTimes(plot.stars),
      _ => l.notBuiltYet,
    };

    Widget action;
    if (!unlocked) {
      action = FilledButton.tonal(
        onPressed: () async {
          final ok = await ref.read(progressServiceProvider).buyLevel(level);
          if (!context.mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
              content: Text(ok ? l.unlocked(name) : l.notEnoughCoins)));
        },
        child: Text(l.buyFor(level.coinPrice)),
      );
    } else if (selected) {
      action = Chip(
        avatar: const Icon(Icons.construction, size: 18),
        label: Text(l.buildingNext),
      );
    } else {
      action = FilledButton.icon(
        onPressed: sessionRunning
            ? null
            : () => ref
                .read(progressServiceProvider)
                .selectLevel(themeId, level.id),
        icon: const Icon(Icons.construction),
        label: Text(l.buildThis),
      );
    }

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                ExcludeSemantics(
                  child: Opacity(
                    opacity: unlocked ? 1 : 0.45,
                    child: unlocked
                        ? Text(level.emoji, style: const TextStyle(fontSize: 52))
                        : ImageFiltered(
                            imageFilter: ImageFilter.blur(sigmaX: 1.2, sigmaY: 1.2),
                            child: ColorFiltered(
                              colorFilter: const ColorFilter.matrix([
                                0.2126, 0.7152, 0.0722, 0, 0, //
                                0.2126, 0.7152, 0.0722, 0, 0,
                                0.2126, 0.7152, 0.0722, 0, 0,
                                0, 0, 0, 1, 0,
                              ]),
                              child: Text(level.emoji, style: const TextStyle(fontSize: 52)),
                            ),
                          ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name, style: text.headlineSmall),
                      const SizedBox(height: 4),
                      Text(status, style: text.bodyMedium),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (!unlocked) ...[
              LinearProgressIndicator(
                value: level.requiredMinutes == 0
                    ? 1
                    : (snap.themeMinutes / level.requiredMinutes).clamp(0, 1),
                borderRadius: BorderRadius.circular(4),
              ),
              const SizedBox(height: 8),
            ],
            if (plantedAt case final date?)
              _Line(Icons.park_outlined, l.plantedOn(DateFormat.yMMMd(context.lang).format(date)))
            else if (opened != null && unlocked)
              _Line(Icons.event, l.openedOn(DateFormat.yMMMd(context.lang).format(opened))),
            if (plantedAt != null) _Line(Icons.forest_outlined, l.treesOf(plot.stars)),
            if (minutes > 0) _Line(Icons.timer_outlined, l.minutesOnBuilding(minutes)),
            _Line(Icons.public, l.themeMinutes(snap.themeMinutes)),
            const SizedBox(height: 16),
            Align(alignment: Alignment.centerRight, child: action),
            if (sessionRunning && unlocked && !selected)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(l.lockedDuringSession,
                    textAlign: TextAlign.end, style: text.bodySmall),
              ),
          ],
        ),
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line(this.icon, this.text);
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(
          children: [
            Icon(icon, size: 18, color: Theme.of(context).colorScheme.primary),
            const SizedBox(width: 8),
            Expanded(child: Text(text)),
          ],
        ),
      );
}
