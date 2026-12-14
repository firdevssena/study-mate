import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

import '../../rooms/presentation/room_screen.dart' show Avatar;

/// Friends' faces for the home screen widgets, which cannot draw the
/// layered dress-up characters themselves: each avatar is painted once,
/// hidden under the app, and saved as a round PNG in [dir] (a folder the
/// widget can read), named after the avatar code so it is reused.
class WidgetAvatarStage extends StatefulWidget {
  const WidgetAvatarStage({super.key, required this.avatars, required this.dir, required this.onSaved});

  /// Avatar codes to have pictures of.
  final List<String> avatars;
  final String? dir;

  /// Called once new pictures were written.
  final VoidCallback onSaved;

  static const _px = 120.0;

  /// The PNG path for [avatar] in [dir].
  static String fileFor(String dir, String avatar) =>
      '$dir/avatar_${avatar.hashCode.toUnsigned(32).toRadixString(16)}.png';

  @override
  State<WidgetAvatarStage> createState() => _WidgetAvatarStageState();
}

class _WidgetAvatarStageState extends State<WidgetAvatarStage> {
  final _keys = <String, GlobalKey>{};
  final _done = <String>{};
  Timer? _timer;

  @override
  void didUpdateWidget(WidgetAvatarStage old) {
    super.didUpdateWidget(old);
    _schedule();
  }

  @override
  void initState() {
    super.initState();
    _schedule();
  }

  List<String> get _todo {
    final dir = widget.dir;
    if (dir == null) return const [];
    return [
      for (final a in widget.avatars)
        if (!_done.contains(a) && !File(WidgetAvatarStage.fileFor(dir, a)).existsSync()) a,
    ];
  }

  void _schedule() {
    if (_todo.isEmpty) return;
    _timer?.cancel();
    // Give the wardrobe layers time to load before taking the picture.
    _timer = Timer(const Duration(seconds: 2), _capture);
  }

  Future<void> _capture() async {
    final dir = widget.dir;
    if (!mounted || dir == null) return;
    var wrote = false;
    for (final a in _todo) {
      final box = _keys[a]?.currentContext?.findRenderObject();
      if (box is! RenderRepaintBoundary || box.debugNeedsPaint) continue;
      try {
        final face = await box.toImage(pixelRatio: 2);
        final png = await _round(face);
        if (png == null) continue;
        await File(WidgetAvatarStage.fileFor(dir, a)).writeAsBytes(png, flush: true);
        _done.add(a);
        wrote = true;
      } catch (_) {
        // Try again next time the list changes.
      }
    }
    if (wrote) widget.onSaved();
  }

  /// The face on a soft round disc, transparent outside it.
  Future<List<int>?> _round(ui.Image face) async {
    final s = face.width.toDouble();
    final rec = ui.PictureRecorder();
    final c = Canvas(rec);
    final circle = Path()..addOval(Rect.fromLTWH(0, 0, s, s));
    c.clipPath(circle);
    c.drawRect(Rect.fromLTWH(0, 0, s, s), Paint()..color = const Color(0xFFDCE6F7));
    c.drawImage(face, Offset.zero, Paint());
    final img = await rec.endRecording().toImage(face.width, face.height);
    final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
    return bytes?.buffer.asUint8List();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final todo = _todo;
    if (todo.isEmpty) return const SizedBox.shrink();
    return IgnorePointer(
      child: ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final a in todo)
              RepaintBoundary(
                key: _keys.putIfAbsent(a, GlobalKey.new),
                child: Avatar(a, size: WidgetAvatarStage._px / 2),
              ),
          ],
        ),
      ),
    );
  }
}
