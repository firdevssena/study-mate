import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/character.dart';

/// Where each character layer sits in a scene (`portrait`, `cafe`,
/// `cabin`), written by tool/make_wardrobe.py and tool/pack_wardrobe.py.
class WardrobeLayout {
  WardrobeLayout(this.aspect, this.order, this.seats);
  final double aspect;

  /// Seat indices back to front.
  final List<int> order;
  final List<WardrobeSeat> seats;

  static final _loading = <String, Future<WardrobeLayout>>{};
  static Future<WardrobeLayout> load(String scene) =>
      _loading[scene] ??= () async {
        final j = jsonDecode(
          await rootBundle.loadString('assets/wardrobe/$scene.json'),
        ) as Map<String, Object?>;
        Rect rect(List v) => Rect.fromLTWH(
          (v[0] as num).toDouble(),
          (v[1] as num).toDouble(),
          (v[2] as num).toDouble(),
          (v[3] as num).toDouble(),
        );
        return WardrobeLayout(
          (j['aspect']! as num).toDouble(),
          (j['order']! as List).cast<num>().map((n) => n.toInt()).toList(),
          [
            for (final s in (j['seats']! as List).cast<Map<String, Object?>>())
              WardrobeSeat(
                Offset(
                  ((s['head']! as List)[0] as num).toDouble(),
                  ((s['head']! as List)[1] as num).toDouble(),
                ),
                {
                  for (final e
                      in (s['layers']! as Map<String, Object?>).entries)
                    e.key: (
                      asset: (e.value! as Map)['asset']! as String,
                      rect: rect((e.value! as Map)['rect']! as List),
                    ),
                },
              ),
          ],
        );
      }();
}

class WardrobeSeat {
  WardrobeSeat(this.head, this.layers);

  /// Top of the head, as a fraction of the scene.
  final Offset head;
  final Map<String, ({String asset, Rect rect})> layers;

  /// Positioned, tinted layers for [c] in a scene drawn at [size].
  List<Widget> build(Character c, Size size) => [
    for (final (name, tint) in c.layers())
      if (layers[name] case final l?)
        Positioned(
          left: l.rect.left * size.width,
          top: l.rect.top * size.height,
          width: l.rect.width * size.width,
          height: l.rect.height * size.height,
          child: _Tinted(asset: l.asset, tint: tint),
        ),
  ];
}

class _Tinted extends StatelessWidget {
  const _Tinted({required this.asset, required this.tint});
  final String asset;
  final Color? tint;

  @override
  Widget build(BuildContext context) {
    final img = Image.asset(
      asset,
      fit: BoxFit.fill,
      gaplessPlayback: true,
      filterQuality: FilterQuality.medium,
    );
    final t = tint;
    if (t == null) return img;
    // The layers are rendered light grey; multiplying keeps their shading.
    return ColorFiltered(
      colorFilter: ColorFilter.mode(t, BlendMode.modulate),
      child: img,
    );
  }
}

/// A character from the front. [headshot] zooms in on the face, for round
/// avatars in lists.
class CharacterPortrait extends StatelessWidget {
  const CharacterPortrait(
    this.character, {
    super.key,
    required this.size,
    this.headshot = false,
  });
  final Character character;
  final double size;
  final bool headshot;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: size,
    height: size,
    child: FutureBuilder<WardrobeLayout>(
      future: WardrobeLayout.load('portrait'),
      builder: (context, snap) {
        final layout = snap.data;
        if (layout == null) return const SizedBox.shrink();
        final stack = LayoutBuilder(
          builder: (context, box) => Stack(
            clipBehavior: Clip.none,
            children: layout.seats.first.build(character, box.biggest),
          ),
        );
        if (!headshot) return stack;
        return ClipRect(
          child: Transform.scale(
            scale: 1.9,
            alignment: const Alignment(0, -0.62),
            child: stack,
          ),
        );
      },
    ),
  );
}
