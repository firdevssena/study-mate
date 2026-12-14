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
/// accessories. Changes stay a draft until Done; Cancel leaves them.
class CharacterScreen extends ConsumerStatefulWidget {
  const CharacterScreen({super.key});

  @override
  ConsumerState<CharacterScreen> createState() => _CharacterScreenState();
}

class _CharacterScreenState extends ConsumerState<CharacterScreen> {
  late Character _c = ref.read(characterProvider);

  void _set(Character next) {
    HapticFeedback.selectionClick();
    setState(() => _c = next);
  }

  void _close() {
    if (Navigator.of(context).canPop()) Navigator.of(context).pop();
  }

  Future<void> _done() async {
    HapticFeedback.mediumImpact();
    await ref.read(characterProvider.notifier).set(_c);
    _close();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = Theme.of(context);
    final c = _c;
    final set = _set;

    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          leadingWidth: 96,
          leading: TextButton(onPressed: _close, child: Text(l.charCancel)),
          title: Text(l.myCharacter),
          centerTitle: true,
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: FilledButton(onPressed: _done, child: Text(l.charDone)),
            ),
          ],
        ),
        body: Column(
          children: [
            Stack(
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
                Positioned(
                  right: 24,
                  bottom: 8,
                  child: IconButton.filledTonal(
                    tooltip: l.characterRandom,
                    onPressed: () => set(Character.random()),
                    icon: const Icon(Icons.casino_outlined),
                  ),
                ),
              ],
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
                      l.faceMood,
                      _Options<Mood>(
                        values: Mood.values,
                        selected: c.mood,
                        label: (v) => _moodName(l, v),
                        preview: (v) => c.copyWith(mood: v),
                        onSelected: (v) => set(c.copyWith(mood: v)),
                      ),
                    ),
                    _Section(
                      l.skinTone,
                      _Swatches(
                        colors: Swatches.skin,
                        selected: c.skinColor,
                        onSelected: (v) => set(c.copyWith(skinColor: v)),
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
                        selected: c.hairTint,
                        onSelected: (v) => set(c.copyWith(hairTint: v)),
                      ),
                    ),
                  ]),
                  _Pane([
                    _Section(
                      l.outfitStyle,
                      _Options<Outfit>(
                        values: Outfit.values,
                        selected: c.outfit,
                        label: (v) => _outfitName(l, v),
                        preview: (v) => c.copyWith(outfit: v),
                        onSelected: (v) => set(c.copyWith(outfit: v)),
                        torso: true,
                      ),
                    ),
                    _Section(
                      l.topColor,
                      _Swatches(
                        colors: Swatches.clothes,
                        selected: c.topColor,
                        onSelected: (v) => set(c.copyWith(topColor: v)),
                      ),
                    ),
                    _Section(
                      l.legsColor,
                      _Swatches(
                        colors: Swatches.clothes,
                        selected: c.legsColor,
                        onSelected: (v) => set(c.copyWith(legsColor: v)),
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
                        selected: c.accentColor,
                        onSelected: (v) => set(c.copyWith(accentColor: v)),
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
    HairStyle.spiky => l.hairSpiky,
    HairStyle.braids => l.hairBraids,
    HairStyle.afro => l.hairAfro,
    HairStyle.mohawk => l.hairMohawk,
    HairStyle.wavy => l.hairWavy,
    HairStyle.none => l.hairNone,
  };

  static String _moodName(AppLocalizations l, Mood v) => switch (v) {
    Mood.smile => l.moodSmile,
    Mood.grin => l.moodGrin,
    Mood.wink => l.moodWink,
    Mood.surprised => l.moodSurprised,
    Mood.sleepy => l.moodSleepy,
    Mood.calm => l.moodCalm,
  };

  static String _headName(AppLocalizations l, HeadItem v) => switch (v) {
    HeadItem.none => l.optionNone,
    HeadItem.cap => l.itemCap,
    HeadItem.beanie => l.itemBeanie,
    HeadItem.headphones => l.itemHeadphones,
    HeadItem.bow => l.itemBow,
    HeadItem.beret => l.itemBeret,
    HeadItem.bandana => l.itemBandana,
    HeadItem.flower => l.itemFlower,
    HeadItem.crown => l.itemCrown,
  };

  static String _faceName(AppLocalizations l, FaceItem v) => switch (v) {
    FaceItem.none => l.optionNone,
    FaceItem.glasses => l.itemGlasses,
    FaceItem.sunglasses => l.itemSunglasses,
    FaceItem.beard => l.itemBeard,
    FaceItem.round => l.itemRoundGlasses,
    FaceItem.mustache => l.itemMustache,
    FaceItem.earrings => l.itemEarrings,
    FaceItem.freckles => l.itemFreckles,
  };

  static String _outfitName(AppLocalizations l, Outfit v) => switch (v) {
    Outfit.none => l.optionNone,
    Outfit.hoodie => l.outfitHoodie,
    Outfit.collar => l.outfitCollar,
    Outfit.jacket => l.outfitJacket,
    Outfit.tie => l.outfitTie,
    Outfit.scarf => l.outfitScarf,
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

/// Ready-made colours plus a rainbow button for any colour at all.
class _Swatches extends StatelessWidget {
  const _Swatches({
    required this.colors,
    required this.selected,
    required this.onSelected,
  });
  final List<Color> colors;
  final Color selected;
  final ValueChanged<Color> onSelected;

  @override
  Widget build(BuildContext context) {
    final ring = Theme.of(context).colorScheme.onSurface;
    final custom = !colors.any((c) => c.toARGB32() == selected.toARGB32());
    Widget dot({required bool on, required Decoration fill, Widget? child}) =>
        AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          width: 46,
          height: 46,
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: on ? ring : Colors.transparent,
              width: 2.5,
            ),
          ),
          child: DecoratedBox(decoration: fill, child: child),
        );
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        for (final c in colors)
          Semantics(
            button: true,
            selected: c.toARGB32() == selected.toARGB32(),
            child: PressableScale(
              child: GestureDetector(
                onTap: () => onSelected(c),
                child: dot(
                  on: c.toARGB32() == selected.toARGB32(),
                  fill: BoxDecoration(
                    color: c,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.black.withValues(alpha: 0.1),
                    ),
                  ),
                ),
              ),
            ),
          ),
        Semantics(
          button: true,
          selected: custom,
          label: context.l10n.customColor,
          child: PressableScale(
            child: GestureDetector(
              onTap: () async {
                final picked = await showModalBottomSheet<Color>(
                  context: context,
                  useRootNavigator: true,
                  showDragHandle: true,
                  builder: (_) => _SpectrumSheet(initial: selected),
                );
                if (picked != null) onSelected(picked);
              },
              child: dot(
                on: custom,
                fill: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: SweepGradient(
                    colors: [
                      Color(0xFFFF4D4D),
                      Color(0xFFFFD84D),
                      Color(0xFF5BE36B),
                      Color(0xFF4DD8FF),
                      Color(0xFF6B5BFF),
                      Color(0xFFFF4DD8),
                      Color(0xFFFF4D4D),
                    ],
                  ),
                ),
                child: custom
                    ? Padding(
                        padding: const EdgeInsets.all(9),
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: selected,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                          ),
                        ),
                      )
                    : const Icon(Icons.add, color: Colors.white, size: 20),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Any colour: a hue bar over a saturation / brightness square.
class _SpectrumSheet extends StatefulWidget {
  const _SpectrumSheet({required this.initial});
  final Color initial;

  @override
  State<_SpectrumSheet> createState() => _SpectrumSheetState();
}

class _SpectrumSheetState extends State<_SpectrumSheet> {
  late HSVColor _hsv = HSVColor.fromColor(widget.initial);

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final color = _hsv.toColor();
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.black12),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  l.customColor,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const Spacer(),
                FilledButton(
                  onPressed: () => Navigator.of(context).pop(color),
                  child: Text(l.charDone),
                ),
              ],
            ),
            const SizedBox(height: 16),
            LayoutBuilder(
              builder: (context, box) {
                final w = box.maxWidth;
                const h = 180.0;
                void at(Offset p) => setState(
                  () => _hsv = _hsv
                      .withSaturation((p.dx / w).clamp(0.0, 1.0))
                      .withValue(1 - (p.dy / h).clamp(0.0, 1.0)),
                );
                return GestureDetector(
                  onPanDown: (d) => at(d.localPosition),
                  onPanUpdate: (d) => at(d.localPosition),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: SizedBox(
                      width: w,
                      height: h,
                      child: Stack(
                        children: [
                          Positioned.fill(
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    Colors.white,
                                    HSVColor.fromAHSV(
                                      1,
                                      _hsv.hue,
                                      1,
                                      1,
                                    ).toColor(),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const Positioned.fill(
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [Colors.transparent, Colors.black],
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            left: _hsv.saturation * w - 12,
                            top: (1 - _hsv.value) * h - 12,
                            child: _Knob(color),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 18),
            LayoutBuilder(
              builder: (context, box) {
                final w = box.maxWidth;
                void at(double x) => setState(
                  () => _hsv = _hsv.withHue((x / w).clamp(0.0, 1.0) * 359.9),
                );
                return GestureDetector(
                  onPanDown: (d) => at(d.localPosition.dx),
                  onPanUpdate: (d) => at(d.localPosition.dx),
                  child: SizedBox(
                    height: 32,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Positioned.fill(
                          top: 4,
                          bottom: 4,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              gradient: LinearGradient(
                                colors: [
                                  for (var i = 0; i <= 6; i++)
                                    HSVColor.fromAHSV(
                                      1,
                                      i * 60.0 % 360,
                                      1,
                                      1,
                                    ).toColor(),
                                ],
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          left: _hsv.hue / 360 * w - 12,
                          top: 4,
                          child: _Knob(
                            HSVColor.fromAHSV(1, _hsv.hue, 1, 1).toColor(),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _Knob extends StatelessWidget {
  const _Knob(this.color);
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: 24,
    height: 24,
    decoration: BoxDecoration(
      color: color,
      shape: BoxShape.circle,
      border: Border.all(color: Colors.white, width: 3),
      boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 4)],
    ),
  );
}

/// Style choices shown as little previews of me wearing each one.
class _Options<T> extends StatelessWidget {
  const _Options({
    required this.values,
    required this.selected,
    required this.label,
    required this.preview,
    required this.onSelected,
    this.torso = false,
  });
  final bool torso;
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
                            headshot: !torso,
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
