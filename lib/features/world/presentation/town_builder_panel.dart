import 'package:material_ui/material_ui.dart';

import '../../../core/l10n_x.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../catalog/domain/catalog.dart';
import '../../progress/application/progress_service.dart';
import '../domain/town_plan.dart';

/// What a tap on the map does while building the town.
sealed class TownTool {
  const TownTool();
}

class PlaceItemTool extends TownTool {
  const PlaceItemTool(this.levelId);
  final String levelId;
}

class DecorTool extends TownTool {
  const DecorTool(this.kind);
  final String kind;
}

class GroundTool extends TownTool {
  const GroundTool(this.kind);
  final String kind;
}

class EraseTool extends TownTool {
  const EraseTool();
}

String decorName(AppLocalizations l, String kind) => switch (kind) {
  'tree' => l.decorTree,
  'pine' => l.decorPine,
  'flowers' => l.decorFlowers,
  'fence' => l.decorFence,
  'rock' => l.decorRock,
  'kennel' => l.decorKennel,
  'dock' => l.decorDock,
  TownPlan.road => l.townRoad,
  TownPlan.water => l.townWater,
  _ => kind,
};

/// The bottom panel while building the town: buildings (opened ones to
/// place, the rest to choose and open), nature and ground, plus Turn /
/// Remove for the chosen square.
class TownBuilderPanel extends StatefulWidget {
  const TownBuilderPanel({
    super.key,
    required this.snapshot,
    required this.tool,
    required this.cursorThing,
    required this.onTool,
    required this.onLocked,
    required this.onTurn,
    this.canTurnTool = false,
    required this.onRemove,
    required this.onDone,
  });

  final ProgressSnapshot snapshot;
  final TownTool? tool;

  /// What stands on the chosen square, if anything is chosen.
  final TownThing? cursorThing;
  final ValueChanged<TownTool?> onTool;
  final ValueChanged<Level> onLocked;
  final VoidCallback onTurn, onRemove, onDone;

  /// Scenery is being put down: the turn button sets which way it faces.
  final bool canTurnTool;

  @override
  State<TownBuilderPanel> createState() => _TownBuilderPanelState();
}

class _TownBuilderPanelState extends State<TownBuilderPanel> {
  var _tab = 0;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = Theme.of(context);
    final cs = t.colorScheme;
    final s = widget.snapshot;
    final plan = s.plan ?? const TownPlan();
    final dir = s.theme.scene?.assetDir ?? 'assets/worlds/town';
    final tool = widget.tool;

    final hint = switch (tool) {
      PlaceItemTool(:final levelId) => l.townHintPlace(
        s.theme.levelById(levelId)?.name.of(context.lang) ?? '',
      ),
      DecorTool() || GroundTool() || EraseTool() => '',
      null when widget.cursorThing != null => l.townHintSelected,
      null => l.townHintPick,
    };

    Widget tile({
      required bool on,
      required Widget art,
      required String label,
      Widget? badge,
      double opacity = 1,
      required VoidCallback onTap,
    }) => GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        width: 78,
        padding: const EdgeInsets.fromLTRB(4, 6, 4, 4),
        decoration: BoxDecoration(
          color: on ? cs.primaryContainer : cs.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: on ? cs.primary : Colors.transparent,
            width: 2,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Opacity(
              opacity: opacity,
              child: SizedBox(height: 44, child: Center(child: art)),
            ),
            const SizedBox(height: 2),
            badge ??
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: t.textTheme.labelSmall,
                ),
          ],
        ),
      ),
    );

    Widget sprite(String? name, String emoji) => name == null
        ? Text(emoji, style: const TextStyle(fontSize: 28))
        : Image.asset(
            '$dir/$name.png',
            height: 44,
            errorBuilder: (_, _, _) =>
                Text(emoji, style: const TextStyle(fontSize: 28)),
          );

    final List<Widget> cards;
    switch (_tab) {
      case 0:
        final open = [
          for (final lv in s.theme.levels)
            if (s.isUnlocked(lv)) lv,
        ];
        final shut = [
          for (final lv in s.theme.levels)
            if (!s.isUnlocked(lv)) lv,
        ]..sort((a, b) => a.coinPrice.compareTo(b.coinPrice));
        cards = [
          for (final lv in [
            ...open.where((lv) => !plan.items.containsKey(lv.id)),
            ...open.where((lv) => plan.items.containsKey(lv.id)),
          ])
            tile(
              on: tool is PlaceItemTool && tool.levelId == lv.id,
              art: sprite(lv.sprite, lv.emoji),
              label: plan.items.containsKey(lv.id)
                  ? l.townOnMap
                  : l.townToPlace,
              onTap: () => widget.onTool(
                tool is PlaceItemTool && tool.levelId == lv.id
                    ? null
                    : PlaceItemTool(lv.id),
              ),
            ),
          for (final lv in shut)
            tile(
              on: false,
              opacity: 0.45,
              art: sprite(lv.sprite, lv.emoji),
              label: '',
              badge: FittedBox(
                child: Text('🪙 ${lv.coinPrice}', style: t.textTheme.labelSmall),
              ),
              onTap: () => widget.onLocked(lv),
            ),
        ];
      case 1:
        cards = [
          for (final k in TownPlan.decorKinds)
            tile(
              on: tool is DecorTool && tool.kind == k,
              art: sprite(k, TownPlan.decorEmoji(k)),
              label: decorName(l, k),
              onTap: () => widget.onTool(
                tool is DecorTool && tool.kind == k ? null : DecorTool(k),
              ),
            ),
        ];
      default:
        cards = [
          for (final k in TownPlan.groundKinds)
            tile(
              on: tool is GroundTool && tool.kind == k,
              art: Container(
                width: 40,
                height: 26,
                decoration: ShapeDecoration(
                  color: k == TownPlan.water
                      ? const Color(0xFF6EC6E8)
                      : const Color(0xFFC9A66B),
                  shape: const StarBorder.polygon(sides: 4, pointRounding: 0.1),
                ),
              ),
              label: decorName(l, k),
              onTap: () => widget.onTool(
                tool is GroundTool && tool.kind == k ? null : GroundTool(k),
              ),
            ),
        ];
    }

    return Container(
      padding: EdgeInsets.fromLTRB(
        0,
        10,
        0,
        10 + MediaQuery.paddingOf(context).bottom,
      ),
      decoration: BoxDecoration(
        color: cs.surface.withValues(alpha: 0.96),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 16)],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    hint,
                    style: t.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                if (widget.canTurnTool || (widget.cursorThing != null && tool == null))
                  IconButton.filledTonal(
                    tooltip: l.townTurn,
                    onPressed: widget.onTurn,
                    icon: const Icon(Icons.rotate_90_degrees_cw_outlined),
                  ),
                if (widget.cursorThing != null && tool == null) ...[
                  IconButton.filledTonal(
                    tooltip: l.townRemove,
                    onPressed: widget.onRemove,
                    icon: const Icon(Icons.delete_outline),
                  ),
                ],
                const SizedBox(width: 4),
                // Always at hand, whichever tab is open.
                (tool is EraseTool ? FilledButton.icon : OutlinedButton.icon)(
                  onPressed: () => widget.onTool(
                    tool is EraseTool ? null : const EraseTool(),
                  ),
                  icon: const Icon(Icons.auto_fix_normal),
                  label: Text(l.townErase),
                ),
                const SizedBox(width: 6),
                FilledButton(
                  onPressed: widget.onDone,
                  child: Text(l.renovateDone),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Wrap(
              spacing: 6,
              children: [
                for (final (i, name) in [
                  l.townTabBuildings,
                  l.townTabDecor,
                  l.townTabGround,
                ].indexed)
                  ChoiceChip(
                    label: Text(name),
                    selected: _tab == i,
                    onSelected: (_) => setState(() => _tab = i),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 84,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: cards.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (_, i) => cards[i],
            ),
          ),
        ],
      ),
    );
  }
}
