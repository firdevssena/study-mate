import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n_x.dart';
import '../../catalog/data/catalog_repository.dart';
import '../../catalog/domain/catalog.dart';
import '../../progress/application/progress_service.dart';
import '../../settings/application/settings_controller.dart';
import '../../timer/application/timer_controller.dart';
import 'world_scene_view.dart';

/// Horizontal carousel with a large live preview of every world.
Future<void> showWorldPicker(BuildContext context) => showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => FractionallySizedBox(
        heightFactor: 0.78,
        child: const _WorldPicker(),
      ),
    );

class _WorldPicker extends ConsumerStatefulWidget {
  const _WorldPicker();

  @override
  ConsumerState<_WorldPicker> createState() => _WorldPickerState();
}

class _WorldPickerState extends ConsumerState<_WorldPicker> {
  PageController? _pages;
  var _page = 0;

  @override
  void dispose() {
    _pages?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final themes = ref.watch(catalogProvider).value?.visibleThemes ?? const [];
    final current = ref.watch(settingsProvider.select((s) => s.selectedThemeId));
    if (themes.isEmpty) return Center(child: Text(l.loading));
    _pages ??= () {
      _page = themes.indexWhere((t) => t.id == current).clamp(0, themes.length - 1);
      return PageController(viewportFraction: 0.84, initialPage: _page);
    }();

    return SafeArea(
      top: false,
      child: Column(
        children: [
          Text(l.chooseThemeTitle, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          Expanded(
            child: PageView.builder(
              controller: _pages,
              itemCount: themes.length,
              onPageChanged: (i) => setState(() => _page = i),
              itemBuilder: (_, i) => _WorldCard(
                theme: themes[i],
                isCurrent: themes[i].id == current,
              ),
            ),
          ),
          const SizedBox(height: 12),
          ExcludeSemantics(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < themes.length; i++)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    width: i == _page ? 18 : 7,
                    height: 7,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(4),
                      color: Theme.of(context).colorScheme.primary
                          .withValues(alpha: i == _page ? 1 : 0.3),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}

class _WorldCard extends ConsumerWidget {
  const _WorldCard({required this.theme, required this.isCurrent});
  final StudyTheme theme;
  final bool isCurrent;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final snap = ref.watch(worldSnapshotProvider(theme.id)).value;
    final running =
        ref.watch(timerControllerProvider.select((s) => s.active != null));
    final scene = snap == null ? null : sceneFromSnapshot(snap);
    final text = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Card(
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(
            width: 2,
            color: isCurrent
                ? Theme.of(context).colorScheme.primary
                : Colors.transparent,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: scene == null
                  ? const SizedBox.shrink()
                  : WorldSceneView(scene: scene, interactive: false, animate: false),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${theme.emoji} ${theme.name.of(context.lang)}',
                      style: text.titleLarge),
                  const SizedBox(height: 4),
                  Text(theme.description.of(context.lang),
                      maxLines: 2, overflow: TextOverflow.ellipsis),
                  if (scene != null) ...[
                    const SizedBox(height: 4),
                    Text(
                        l.worldSceneLabel(theme.name.of(context.lang),
                            scene.builtCount, scene.plots.length),
                        style: text.bodySmall),
                  ],
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: isCurrent
                        ? OutlinedButton(onPressed: null, child: Text(l.currentWorld))
                        : FilledButton(
                            onPressed: running
                                ? null
                                : () async {
                                    await ref
                                        .read(settingsProvider.notifier)
                                        .selectTheme(theme.id);
                                    if (context.mounted) Navigator.pop(context);
                                  },
                            child: Text(running
                                ? l.lockedDuringSession
                                : l.studyInThisWorld),
                          ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
