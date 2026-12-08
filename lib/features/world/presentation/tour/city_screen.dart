import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:audio_session/audio_session.dart';
import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:just_audio/just_audio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../../../../core/l10n_x.dart';
import '../../../catalog/data/catalog_repository.dart';
import '../../../catalog/domain/catalog.dart';
import '../../../progress/application/progress_service.dart';
import '../../../settings/application/settings_controller.dart';
import '../../application/ambient_sound.dart';
import '../../domain/tour.dart';
import '../../domain/passport.dart';
import '../world_scene_view.dart';
import 'city_art.dart';
import 'city_info.dart';
import 'special_stamps.dart';

/// A city of the World Tour: you sit at a café table by the window, the
/// city's landmarks and street life behind, its light following the real
/// local time there. Opens with a stamp when a session just landed here.
class CityScreen extends ConsumerStatefulWidget {
  const CityScreen({super.key, required this.levelId, this.stamp = false});
  final String levelId;
  final bool stamp;

  @override
  ConsumerState<CityScreen> createState() => _CityScreenState();
}

class _CityScreenState extends ConsumerState<CityScreen>
    with TickerProviderStateMixin {
  final _clock = ValueNotifier<double>(0);
  late final _ticker = createTicker(
    (d) => _clock.value = d.inMicroseconds / 1e6,
  );
  late final _stamp = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2200),
  );
  Timer? _minute;
  AudioPlayer? _player;
  static bool _tzReady = false;

  @override
  void initState() {
    super.initState();
    if (!_tzReady) {
      tzdata.initializeTimeZones();
      _tzReady = true;
    }
    if (widget.stamp) _stamp.forward();
    // The local clock and light change by the minute.
    _minute = Timer.periodic(
      const Duration(seconds: 30),
      (_) => setState(() {}),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) => _sound());
  }

  Future<void> _sound() async {
    if (!ref.read(settingsProvider).ambientSound) return;
    final asset = 'assets/audio/cities/${CityInfo.key(widget.levelId)}.mp3';
    try {
      final bundled = (await AssetManifest.loadFromAssetBundle(rootBundle))
          .listAssets();
      if (!bundled.contains(asset) || !mounted) return;
      final session = await AudioSession.instance;
      await session.configure(
        const AudioSessionConfiguration(
          avAudioSessionCategory: AVAudioSessionCategory.ambient,
          avAudioSessionCategoryOptions:
              AVAudioSessionCategoryOptions.mixWithOthers,
        ),
      );
      await refreshAudioAssets();
      final p = _player = AudioPlayer();
      await p.setAsset(asset);
      await p.setLoopMode(LoopMode.one);
      await p.setVolume(0.35);
      unawaited(p.play());
    } catch (_) {}
  }

  @override
  void dispose() {
    _minute?.cancel();
    _ticker.dispose();
    _stamp.dispose();
    _clock.dispose();
    unawaited(_player?.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final catalog = ref.watch(catalogProvider).value;
    final level = catalog
        ?.themeOfLevel(widget.levelId)
        ?.levelById(widget.levelId);
    final motion =
        !ref.watch(settingsProvider.select((s) => s.reduceMotion)) &&
        !MediaQuery.disableAnimationsOf(context);
    if (motion && !_ticker.isActive) _ticker.start();
    if (!motion && _ticker.isActive) _ticker.stop();
    if (level == null) return const Scaffold(body: SizedBox.shrink());

    final zone = level.place?.tz;
    final now = DateTime.now();
    var offset = now.timeZoneOffset;
    var local = now;
    if (zone != null) {
      try {
        final t = tz.TZDateTime.now(tz.getLocation(zone));
        offset = t.timeZoneOffset;
        local = DateTime(t.year, t.month, t.day, t.hour, t.minute);
      } catch (_) {}
    }
    final light = TourRules.lightAt(now.toUtc(), offset);
    // Special stamps this landing earned (shown under the city stamp).
    var newSpecial = const <SpecialStamp>[];
    if (widget.stamp) {
      final snap = ref.watch(worldSnapshotProvider('countries')).value;
      if (snap != null) {
        final scene = sceneFromSnapshot(snap);
        final history = [
          for (final h in scene.history) (levelId: h.levelId, at: h.at),
        ];
        if (history.isNotEmpty) {
          final latest = history
              .map((h) => h.at)
              .reduce((a, b) => a.isAfter(b) ? a : b);
          newSpecial = PassportRules.earnedAt(
            PassportRules.earned(
              scene.theme,
              history,
              utcOffsetAt: SpecialStampInfo.offsetAt,
            ),
            latest,
          );
        }
      }
    }
    final name = level.name.of(context.lang);
    final pad = MediaQuery.paddingOf(context);

    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: Semantics(
              label: '$name, ${l.localTime(DateFormat.Hm().format(local))}',
              child: RepaintBoundary(
                child: CustomPaint(
                  painter: CityPainter(
                    city: CityInfo.key(widget.levelId),
                    light: light,
                    clock: _clock,
                    animate: motion,
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            top: pad.top + 8,
            left: 12,
            right: 12,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _RoundButton(
                  icon: Icons.arrow_back,
                  label: l.backToMap,
                  onTap: () =>
                      context.canPop() ? context.pop() : context.go('/world'),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _InfoCard(level: level, name: name, local: local),
                ),
                const SizedBox(width: 8),
                _RoundButton(
                  icon: Icons.menu_book,
                  label: l.passport,
                  onTap: () => context.push('/passport'),
                ),
              ],
            ),
          ),
          if (newSpecial.isNotEmpty)
            Positioned(
              left: 16,
              right: 16,
              bottom: pad.bottom + 24,
              child: AnimatedBuilder(
                animation: _stamp,
                builder: (_, child) => Opacity(
                  opacity: ((_stamp.value - 0.45) / 0.2).clamp(0.0, 1.0),
                  child: child,
                ),
                child: Material(
                  color: const Color(0xFF243B5A),
                  borderRadius: BorderRadius.circular(18),
                  elevation: 4,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: () => context.push('/passport'),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          for (final s in newSpecial)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 2),
                              child: Text(
                                '${PassportRules.emoji(s)}  ${l.newSpecialStamp(SpecialStampInfo.name(l, s))}',
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: Color(0xFFE2C275),
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          if (widget.stamp)
            Positioned.fill(
              child: IgnorePointer(
                child: AnimatedBuilder(
                  animation: _stamp,
                  builder: (_, _) {
                    final v = _stamp.value;
                    if (v >= 1) return const SizedBox.shrink();
                    final drop = Curves.easeOutBack.transform(
                      (v / 0.3).clamp(0, 1),
                    );
                    final fade = v < 0.75 ? 1.0 : 1 - (v - 0.75) / 0.25;
                    return Center(
                      child: Opacity(
                        opacity: fade.clamp(0, 1),
                        child: Transform.rotate(
                          angle: -0.25,
                          child: Transform.scale(
                            scale: 2.2 - 1.2 * drop,
                            child: SizedBox.square(
                              dimension: 200,
                              child: CustomPaint(
                                painter: StampPainter(
                                  shape: TourRules.stampFor(level),
                                  ink: CityInfo.inkFor(level.id, level.order),
                                  icon: level.emoji,
                                  name: name,
                                  date: DateFormat.yMMMd(context.lang)
                                      .format(DateTime.now()),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({
    required this.level,
    required this.name,
    required this.local,
  });
  final Level level;
  final String name;
  final DateTime local;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final text = Theme.of(context).textTheme;
    return Material(
      color: Theme.of(context).colorScheme.surface.withValues(alpha: 0.9),
      borderRadius: BorderRadius.circular(18),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '${level.emoji} $name',
              style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 2),
            Text(
              '${CityInfo.greeting(l, level.id)}!  ·  ${l.localTime(DateFormat.Hm().format(local))}',
              style: text.bodyMedium,
            ),
            const SizedBox(height: 4),
            Text(CityInfo.fact(l, level.id), style: text.bodySmall),
          ],
        ),
      ),
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: Theme.of(context).colorScheme.surface.withValues(alpha: 0.9),
    shape: const CircleBorder(),
    elevation: 2,
    child: IconButton(tooltip: label, icon: Icon(icon), onPressed: onTap),
  );
}

/// Draws one city: sky by local light, landmarks, a street or waterfront
/// with its own movers, and the café table in front. Shapes are simple and
/// stylised on purpose (real landmarks, toy-like and simplified).
class CityPainter extends CustomPainter {
  CityPainter({
    required this.city,
    required this.light,
    required this.clock,
    required this.animate,
  }) : super(repaint: animate ? clock : null);

  final String city;
  final CityLight light;
  final ValueListenable<double> clock;
  final bool animate;

  @override
  void paint(Canvas canvas, Size s) {
    final t = animate ? clock.value : 0.0;
    final w = s.width, h = s.height;
    final ground = h * 0.66;
    final night = light == CityLight.night;

    CityArt(canvas, s, city, light, t).paint();

    _cafe(canvas, w, h, ground, t, night);
  }

  /// The café: window frame, wooden desk, notebook, pencil, steaming cup.
  void _cafe(
    Canvas canvas,
    double w,
    double h,
    double ground,
    double t,
    bool night,
  ) {
    final frame = Paint()..color = const Color(0xFF5D4037);
    canvas.drawRect(Rect.fromLTWH(0, 0, 14, ground), frame);
    canvas.drawRect(Rect.fromLTWH(w - 14, 0, 14, ground), frame);
    canvas.drawRect(Rect.fromLTWH(0, ground - 12, w, 12), frame);
    final desk = Rect.fromLTWH(0, ground, w, h - ground);
    canvas.drawRect(
      desk,
      Paint()
        ..shader = ui.Gradient.linear(desk.topCenter, desk.bottomCenter, [
          const Color(0xFFB07A4A),
          const Color(0xFF8A5A33),
        ]),
    );
    for (var i = 0; i < 5; i++) {
      final y = ground + 20 + i * 40.0;
      canvas.drawLine(
        Offset(0, y),
        Offset(w, y + 6),
        Paint()
          ..color = const Color(0x22000000)
          ..strokeWidth = 2,
      );
    }
    if (night) canvas.drawRect(desk, Paint()..color = const Color(0x55101830));
    // Notebook.
    final nb = Rect.fromLTWH(w * 0.12, ground + 40, w * 0.46, 150);
    canvas.save();
    canvas.translate(nb.center.dx, nb.center.dy);
    canvas.rotate(-0.06);
    canvas.translate(-nb.center.dx, -nb.center.dy);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        nb.shift(const Offset(4, 6)),
        const Radius.circular(6),
      ),
      Paint()..color = const Color(0x33000000),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(nb, const Radius.circular(6)),
      Paint()..color = const Color(0xFFFFFBF0),
    );
    canvas.drawLine(
      nb.topCenter,
      nb.bottomCenter,
      Paint()
        ..color = const Color(0xFFE0D6C2)
        ..strokeWidth = 2,
    );
    for (var y = nb.top + 22; y < nb.bottom - 10; y += 16) {
      canvas.drawLine(
        Offset(nb.left + 10, y),
        Offset(nb.right - 10, y),
        Paint()
          ..color = const Color(0xFFCFE0EF)
          ..strokeWidth = 1.5,
      );
    }
    canvas.restore();
    // Pencil.
    canvas.save();
    canvas.translate(w * 0.62, ground + 150);
    canvas.rotate(-0.5);
    canvas.drawRect(
      const Rect.fromLTWH(0, 0, 110, 9),
      Paint()..color = const Color(0xFFF4C430),
    );
    canvas.drawPath(
      Path()..addPolygon([
        const Offset(110, 0),
        const Offset(124, 4.5),
        const Offset(110, 9),
      ], true),
      Paint()..color = const Color(0xFFE6C9A0),
    );
    canvas.restore();
    // Cup (a tulip tea glass in Istanbul) with steam.
    final cup = Offset(w * 0.8, ground + 80);
    if (city == 'istanbul') {
      canvas.drawPath(
        Path()
          ..moveTo(cup.dx - 16, cup.dy - 40)
          ..quadraticBezierTo(cup.dx - 6, cup.dy - 20, cup.dx - 14, cup.dy)
          ..lineTo(cup.dx + 14, cup.dy)
          ..quadraticBezierTo(cup.dx + 6, cup.dy - 20, cup.dx + 16, cup.dy - 40)
          ..close(),
        Paint()..color = const Color(0xFFB5541C),
      );
      canvas.drawOval(
        Rect.fromCenter(
          center: cup + const Offset(0, 4),
          width: 48,
          height: 12,
        ),
        Paint()..color = Colors.white,
      );
    } else {
      canvas.drawOval(
        Rect.fromCenter(
          center: cup + const Offset(0, 6),
          width: 70,
          height: 18,
        ),
        Paint()..color = Colors.white,
      );
      canvas.drawRRect(
        RRect.fromRectAndCorners(
          Rect.fromCenter(
            center: cup - const Offset(0, 14),
            width: 44,
            height: 40,
          ),
          bottomLeft: const Radius.circular(14),
          bottomRight: const Radius.circular(14),
        ),
        Paint()..color = Colors.white,
      );
      canvas.drawOval(
        Rect.fromCenter(
          center: cup - const Offset(0, 33),
          width: 40,
          height: 8,
        ),
        Paint()..color = const Color(0xFF6D4C41),
      );
      canvas.drawArc(
        Rect.fromCenter(
          center: cup + const Offset(24, -14),
          width: 18,
          height: 18,
        ),
        -1.2,
        2.4,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4
          ..color = Colors.white,
      );
    }
    if (animate) {
      for (var i = 0; i < 3; i++) {
        final k = (t * 0.5 + i / 3) % 1;
        final path = Path()..moveTo(cup.dx - 8 + i * 8, cup.dy - 44);
        for (var j = 1; j <= 6; j++) {
          path.lineTo(
            cup.dx - 8 + i * 8 + math.sin(j + t * 2 + i) * 4,
            cup.dy - 44 - j * 8 * (0.5 + k),
          );
        }
        canvas.drawPath(
          path,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.5
            ..color = Colors.white.withValues(alpha: 0.5 * (1 - k)),
        );
      }
    }
  }

  @override
  bool shouldRepaint(CityPainter old) =>
      old.city != city || old.light != light || old.animate != animate;
}
