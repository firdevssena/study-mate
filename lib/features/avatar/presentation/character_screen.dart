import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n_x.dart';
import '../../../core/widgets/polish.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../application/character_controller.dart';
import '../domain/character.dart';
import 'character_view.dart';

/// Dress up: a big live preview and tabs for skin, hair, clothes and
/// accessories. Every tap saves.
class CharacterScreen extends ConsumerWidget {
  const CharacterScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final t = Theme.of(context);
    final c = ref.watch(characterProvider);
    final ctrl = ref.read(characterProvider.notifier);
    void set(Character next) {
      HapticFeedback.selectionClick();
      ctrl.set(next);
    }

    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l.myCharacter),
          actions: [
            TextButton.icon(
              onPressed: () => set(Character.random()),
              icon: const Icon(Icons.casino_outlined),
              label: Text(l.characterRandom),
            ),
          ],
        ),
        body: Column(
          children: [
            Container(
              height: 240,
              margin: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(28),
                gradient: RadialGradient(
                  center: const Alignment(0, -0.2),
                  radius: 0.9,
                  colors: [
                    t.colorScheme.primary.withValues(alpha: 0.22),
                    t.colorScheme.primary.withValues(alpha: 0.05),
                  ],
                ),
              ),
              child: Center(child: CharacterPortrait(c, size: 230)),
            ),
            TabBar(
              isScrollable: true,
              tabAlignment: TabAlignment.center,
              tabs: [
                Tab(text: l.tabSkin),
                Tab(text: l.tabHair),
                Tab(text: l.tabClothes),
                Tab(text: l.tabAccessories),
              ],
            ),
            Expanded(
              child: TabBarView(
                children: [
                  _Pane([
                    _Section(
                      l.skinTone,
                      _Swatches(
                        colors: Swatches.skin,
                        selected: c.skin,
                        onSelected: (i) => set(c.copyWith(skin: i)),
                      ),
                    ),
                  ]),
                  _Pane([
                    _Section(
                      l.hairStyle,
                      _Options<HairStyle>(
                        values: HairStyle.values,
                        selected: c.hair,
                        label: (v) => _hairName(l, v),
                        preview: (v) =>
                            c.copyWith(hair: v, head: HeadItem.none),
                        onSelected: (v) => set(c.copyWith(hair: v)),
                      ),
                    ),
                    _Section(
                      l.hairColor,
                      _Swatches(
                        colors: Swatches.hair,
                        selected: c.hairColor,
                        onSelected: (i) => set(c.copyWith(hairColor: i)),
                      ),
                    ),
                  ]),
                  _Pane([
                    _Section(
                      l.topColor,
                      _Swatches(
                        colors: Swatches.clothes,
                        selected: c.top,
                        onSelected: (i) => set(c.copyWith(top: i)),
                      ),
                    ),
                    _Section(
                      l.legsColor,
                      _Swatches(
                        colors: Swatches.clothes,
                        selected: c.legs,
                        onSelected: (i) => set(c.copyWith(legs: i)),
                      ),
                    ),
                  ]),
                  _Pane([
                    _Section(
                      l.headItem,
                      _Options<HeadItem>(
                        values: HeadItem.values,
                        selected: c.head,
                        label: (v) => _headName(l, v),
                        preview: (v) => c.copyWith(head: v),
                        onSelected: (v) => set(c.copyWith(head: v)),
                      ),
                    ),
                    _Section(
                      l.faceItem,
                      _Options<FaceItem>(
                        values: FaceItem.values,
                        selected: c.face,
                        label: (v) => _faceName(l, v),
                        preview: (v) => c.copyWith(face: v),
                        onSelected: (v) => set(c.copyWith(face: v)),
                      ),
                    ),
                    _Section(
                      l.accessoryColor,
                      _Swatches(
                        colors: Swatches.accessory,
                        selected: c.accent,
                        onSelected: (i) => set(c.copyWith(accent: i)),
                      ),
                    ),
                  ]),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static String _hairName(AppLocalizations l, HairStyle v) => switch (v) {
    HairStyle.short => l.hairShort,
    HairStyle.long => l.hairLong,
    HairStyle.bun => l.hairBun,
    HairStyle.curly => l.hairCurly,
    HairStyle.bob => l.hairBob,
    HairStyle.ponytail => l.hairPonytail,
    HairStyle.none => l.hairNone,
  };

  static String _headName(AppLocalizations l, HeadItem v) => switch (v) {
    HeadItem.none => l.optionNone,
    HeadItem.cap => l.itemCap,
    HeadItem.beanie => l.itemBeanie,
    HeadItem.headphones => l.itemHeadphones,
    HeadItem.bow => l.itemBow,
  };

  static String _faceName(AppLocalizations l, FaceItem v) => switch (v) {
    FaceItem.none => l.optionNone,
    FaceItem.glasses => l.itemGlasses,
    FaceItem.sunglasses => l.itemSunglasses,
    FaceItem.beard => l.itemBeard,
  };
}

class _Pane extends StatelessWidget {
  const _Pane(this.children);
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => ListView(
    padding: EdgeInsets.fromLTRB(
      16,
      12,
      16,
      24 + MediaQuery.paddingOf(context).bottom,
    ),
    children: children,
  );
}

class _Section extends StatelessWidget {
  const _Section(this.title, this.child);
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 18),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 10),
        child,
      ],
    ),
  );
}

class _Swatches extends StatelessWidget {
  const _Swatches({
    required this.colors,
    required this.selected,
    required this.onSelected,
  });
  final List<Color> colors;
  final int selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final ring = Theme.of(context).colorScheme.onSurface;
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        for (var i = 0; i < colors.length; i++)
          Semantics(
            button: true,
            selected: i == selected,
            child: PressableScale(
              child: GestureDetector(
                onTap: () => onSelected(i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  width: 46,
                  height: 46,
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: i == selected ? ring : Colors.transparent,
                      width: 2.5,
                    ),
                  ),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: colors[i],
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.black.withValues(alpha: 0.1),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Style choices shown as little previews of me wearing each one.
class _Options<T> extends StatelessWidget {
  const _Options({
    required this.values,
    required this.selected,
    required this.label,
    required this.preview,
    required this.onSelected,
  });
  final List<T> values;
  final T selected;
  final String Function(T) label;
  final Character Function(T) preview;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        for (final v in values)
          Semantics(
            button: true,
            selected: v == selected,
            label: label(v),
            child: PressableScale(
              child: GestureDetector(
                onTap: () => onSelected(v),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  width: 80,
                  padding: const EdgeInsets.fromLTRB(4, 6, 4, 6),
                  decoration: BoxDecoration(
                    color: v == selected
                        ? t.colorScheme.primary.withValues(alpha: 0.16)
                        : t.colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: v == selected
                          ? t.colorScheme.primary
                          : Colors.transparent,
                      width: 2,
                    ),
                  ),
                  child: Column(
                    children: [
                      ClipOval(
                        child: ColoredBox(
                          color: t.colorScheme.surface,
                          child: CharacterPortrait(
                            preview(v),
                            size: 58,
                            headshot: true,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        label(v),
                        style: t.textTheme.labelSmall,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
