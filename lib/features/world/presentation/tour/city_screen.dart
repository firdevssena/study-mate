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
import '../../domain/motion.dart';
import '../../domain/tour.dart';
import '../scene/scene_kit.dart' show evenStops;
import '../../domain/passport.dart';
import '../world_scene_view.dart';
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

class _CityScreenState extends ConsumerState<CityScreen> with TickerProviderStateMixin {
  final _clock = ValueNotifier<double>(0);
  late final _ticker = createTicker((d) => _clock.value = d.inMicroseconds / 1e6);
  late final _stamp = AnimationController(vsync: this, duration: const Duration(milliseconds: 2200));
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
    _minute = Timer.periodic(const Duration(seconds: 30), (_) => setState(() {}));
    WidgetsBinding.instance.addPostFrameCallback((_) => _sound());
  }

  Future<void> _sound() async {
    if (!ref.read(settingsProvider).ambientSound) return;
    final asset = 'assets/audio/cities/${CityInfo.key(widget.levelId)}.mp3';
    try {
      final bundled = (await AssetManifest.loadFromAssetBundle(rootBundle)).listAssets();
      if (!bundled.contains(asset) || !mounted) return;
      final session = await AudioSession.instance;
      await session.configure(const AudioSessionConfiguration(
        avAudioSessionCategory: AVAudioSessionCategory.ambient,
        avAudioSessionCategoryOptions: AVAudioSessionCategoryOptions.mixWithOthers,
      ));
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
    final level = catalog?.themeOfLevel(widget.levelId)?.levelById(widget.levelId);
    final motion = !ref.watch(settingsProvider.select((s) => s.reduceMotion)) &&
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
        final history = [for (final h in scene.history) (levelId: h.levelId, at: h.at)];
        if (history.isNotEmpty) {
          final latest = history.map((h) => h.at).reduce((a, b) => a.isAfter(b) ? a : b);
          newSpecial = PassportRules.earnedAt(
              PassportRules.earned(scene.theme, history, utcOffsetAt: SpecialStampInfo.offsetAt), latest);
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
                  onTap: () => context.canPop() ? context.pop() : context.go('/world'),
                ),
                const SizedBox(width: 8),
                Expanded(child: _InfoCard(level: level, name: name, local: local)),
                const SizedBox(width: 8),
                _RoundButton(icon: Icons.menu_book, label: l.passport, onTap: () => context.push('/passport')),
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
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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
                                    color: Color(0xFFE2C275), fontSize: 16, fontWeight: FontWeight.w700),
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
                    final drop = Curves.easeOutBack.transform((v / 0.3).clamp(0, 1));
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
                                  ink: CityInfo.ink(level.order),
                                  icon: level.emoji,
                                  name: name,
                                  date: DateFormat.yMMMd(context.lang).format(DateTime.now()),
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
  const _InfoCard({required this.level, required this.name, required this.local});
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
            Text('${level.emoji} $name', style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 2),
            Text('${CityInfo.greeting(l, level.id)}!  ·  ${l.localTime(DateFormat.Hm().format(local))}',
                style: text.bodyMedium),
            const SizedBox(height: 4),
            Text(CityInfo.fact(l, level.id), style: text.bodySmall),
          ],
        ),
      ),
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({required this.icon, required this.label, required this.onTap});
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
  CityPainter({required this.city, required this.light, required this.clock, required this.animate})
      : super(repaint: animate ? clock : null);

  final String city;
  final CityLight light;
  final ValueListenable<double> clock;
  final bool animate;

  static final _emoji = <String, TextPainter>{};

  void emoji(Canvas c, String e, Offset o, double size, {bool flip = false}) {
    final tp = _emoji['$e|$size'] ??= TextPainter(
      text: TextSpan(text: e, style: TextStyle(fontSize: size, height: 1)),
      textDirection: TextDirection.ltr,
    )..layout();
    c.save();
    c.translate(o.dx, o.dy);
    if (flip) c.scale(-1, 1);
    tp.paint(c, Offset(-tp.width / 2, -tp.height / 2));
    c.restore();
  }

  @override
  void paint(Canvas canvas, Size s) {
    final t = animate ? clock.value : 0.0;
    final w = s.width, h = s.height;
    final horizon = h * 0.52, ground = h * 0.66;
    final night = light == CityLight.night;

    // Sky.
    final sky = switch (light) {
      CityLight.day => [const Color(0xFF7EC8F2), const Color(0xFFD8F1FF)],
      CityLight.sunset => [const Color(0xFF6A4C9C), const Color(0xFFF2946E), const Color(0xFFFFD49B)],
      CityLight.night => [const Color(0xFF0D1634), const Color(0xFF2B2F63)],
    };
    canvas.drawRect(Rect.fromLTWH(0, 0, w, ground), Paint()..shader = ui.Gradient.linear(Offset.zero, Offset(0, ground), sky, evenStops(sky.length)));
    if (night) {
      for (final (x, y, k) in Motion.scatter(city.hashCode, 60)) {
        canvas.drawCircle(Offset(x * w, y * horizon * 0.9), 0.8 + k * 1.6,
            Paint()..color = Colors.white.withValues(alpha: 0.4 + 0.5 * (0.5 + 0.5 * math.sin(t * 2 + x * 30))));
      }
      canvas.drawCircle(Offset(w * 0.8, h * 0.12), 26, Paint()..color = const Color(0xFFFFF4C9));
    } else {
      final sun = light == CityLight.day ? Offset(w * 0.78, h * 0.1) : Offset(w * 0.25, horizon - 20);
      canvas.drawCircle(sun, 80, Paint()..shader = ui.Gradient.radial(sun, 80, [const Color(0x99FFF3C4), const Color(0x00FFF3C4)]));
      canvas.drawCircle(sun, 26, Paint()..color = const Color(0xFFFFEFB0));
    }
    final ink = switch (light) {
      CityLight.day => const Color(0xFF6E7FA6),
      CityLight.sunset => const Color(0xFF5E4570),
      CityLight.night => const Color(0xFF1C2246),
    };
    final win = night ? const Color(0xFFFFD27A) : Colors.white.withValues(alpha: 0.35);

    void band(Color c0) => canvas.drawRect(Rect.fromLTWH(0, horizon, w, ground - horizon), Paint()..color = c0);
    void water(Color c0) {
      band(c0);
      for (var i = 0; i < 8; i++) {
        final y = horizon + 10 + i * (ground - horizon - 10) / 8;
        final x = ((i * 0.37 + t * 0.03) % 1) * w;
        canvas.drawLine(Offset(x, y), Offset(x + 40, y), Paint()..color = Colors.white.withValues(alpha: 0.35)..strokeWidth = 2);
      }
    }

    double mover(double speed, double phase) => ((t * speed + phase) % 1.3 - 0.15) * w;

    switch (city) {
      case 'istanbul':
        _hills(canvas, w, horizon, ink.withValues(alpha: 0.7));
        // Galata Tower.
        final gx = w * 0.3;
        canvas.drawRect(Rect.fromLTWH(gx - 18, horizon - 150, 36, 150), Paint()..color = ink);
        canvas.drawPath(Path()..addPolygon([Offset(gx - 24, horizon - 150), Offset(gx, horizon - 200), Offset(gx + 24, horizon - 150)], true),
            Paint()..color = ink);
        for (var i = 0; i < 3; i++) {
          canvas.drawRect(Rect.fromLTWH(gx - 6, horizon - 130 + i * 30, 12, 14), Paint()..color = win);
        }
        _mosque(canvas, Offset(w * 0.68, horizon), 1.0, ink);
        _mosque(canvas, Offset(w * 0.88, horizon), 0.7, ink);
        water(const Color(0xFF3E8FB8));
        emoji(canvas, '⛴️', Offset(mover(0.02, 0.1), horizon + 40), 46, flip: true);
        for (var i = 0; i < 4; i++) {
          final x = mover(0.05, i * 0.27), y = h * 0.22 + math.sin(t * 2 + i) * 14 + i * 12;
          canvas.drawPath(
              Path()
                ..moveTo(x - 12, y)
                ..quadraticBezierTo(x - 5, y - 6, x, y)
                ..quadraticBezierTo(x + 5, y - 6, x + 12, y),
              Paint()
                ..style = PaintingStyle.stroke
                ..strokeWidth = 2.5
                ..color = Colors.white);
        }
        emoji(canvas, '🥯', Offset(w * 0.12, ground - 18), 30);
      case 'paris':
        _skyline(canvas, w, horizon, ink.withValues(alpha: 0.7), win, 0.6);
        _eiffel(canvas, Offset(w * 0.5, horizon), 230, night ? const Color(0xFF8A6A3A) : ink);
        water(const Color(0xFF4F86A8));
        emoji(canvas, '🚲', Offset(mover(0.03, 0.4), ground - 16), 30);
        emoji(canvas, '☕', Offset(w * 0.85, ground - 18), 28);
      case 'rome':
        _skyline(canvas, w, horizon, ink.withValues(alpha: 0.6), win, 0.5);
        _colosseum(canvas, Offset(w * 0.5, horizon), w * 0.6, night ? const Color(0xFF9B7A54) : const Color(0xFFC79A6A), win);
        band(const Color(0xFFB9A58A));
        for (var x = 0.0; x < w; x += 22) {
          for (var y = horizon + 6; y < ground; y += 14) {
            canvas.drawOval(Rect.fromLTWH(x + ((y ~/ 14).isOdd ? 8 : 0), y, 18, 10), Paint()..color = const Color(0xFFA08C70));
          }
        }
        emoji(canvas, '⛲', Offset(w * 0.15, ground - 30), 44);
        emoji(canvas, '🛵', Offset(mover(0.04, 0.0), ground - 20), 36, flip: true);
      case 'tokyo':
        _fuji(canvas, Offset(w * 0.75, horizon), w * 0.7);
        _skyline(canvas, w, horizon, ink.withValues(alpha: 0.8), win, 0.9);
        _tower(canvas, Offset(w * 0.35, horizon), 220, const Color(0xFFD9502E), win);
        band(const Color(0xFF8C8F98));
        canvas.drawRect(Rect.fromLTWH(0, horizon + 18, w, 8), Paint()..color = const Color(0xFF5A5D66));
        emoji(canvas, '🚄', Offset(mover(0.08, 0.2), horizon + 14), 54, flip: true);
        for (var i = 0; i < 4; i++) {
          emoji(canvas, '🏮', Offset(w * (0.12 + i * 0.25), horizon - 8), 24);
        }
        if (animate) {
          for (final (x0, y0, k) in Motion.scatter(31, 16)) {
            final y = ((y0 + t * (0.05 + k * 0.05)) % 1) * h;
            final x = x0 * w + math.sin(t + k * 6) * 20;
            canvas.drawOval(Rect.fromCenter(center: Offset(x, y), width: 8, height: 6), Paint()..color = const Color(0xFFF8BBD0));
          }
        }
      case 'cairo':
        for (final (x, sz) in [(0.3, 180.0), (0.55, 230.0), (0.78, 140.0)]) {
          final base = Offset(w * x, horizon);
          canvas.drawPath(Path()..addPolygon([base - Offset(sz * 0.75, 0), base - Offset(0, sz), base + Offset(sz * 0.75, 0)], true),
              Paint()..color = night ? const Color(0xFF6E5A3C) : const Color(0xFFE2B66C));
          canvas.drawPath(Path()..addPolygon([base - Offset(0, sz), base + Offset(sz * 0.75, 0), base], true),
              Paint()..color = night ? const Color(0xFF5A4930) : const Color(0xFFC99A50));
        }
        band(const Color(0xFFE8C98C));
        canvas.drawRect(Rect.fromLTWH(0, horizon + 20, w, 34), Paint()..color = const Color(0xFF4F9AB0));
        emoji(canvas, '⛵', Offset(mover(0.015, 0.5), horizon + 22), 40);
        emoji(canvas, '🐪', Offset(mover(0.02, 0.0), ground - 26), 44, flip: true);
        if (animate && !night) {
          for (var i = 0; i < 4; i++) {
            final y = horizon - 30 - i * 18;
            final path = Path()..moveTo(0, y);
            for (var x = 0.0; x <= w; x += 20) {
              path.lineTo(x, y + math.sin(x / 30 + t * 3 + i) * 3);
            }
            canvas.drawPath(path, Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2
              ..color = Colors.white.withValues(alpha: 0.12));
          }
        }
      case 'new_york':
        emoji(canvas, '🗽', Offset(w * 0.12, horizon - 40), 60);
        _skyline(canvas, w, horizon, ink, win, 1.6);
        band(const Color(0xFF5E6370));
        for (var i = 0; i < 3; i++) {
          emoji(canvas, '🚕', Offset(mover(0.05 + i * 0.01, i * 0.4), ground - 24 - (i % 2) * 18), 34, flip: i.isOdd);
        }
        emoji(canvas, '🌳', Offset(w * 0.85, ground - 30), 46);
      case 'rio':
        final m = Path()
          ..moveTo(0, horizon)
          ..quadraticBezierTo(w * 0.2, horizon - 220, w * 0.35, horizon)
          ..moveTo(w * 0.55, horizon)
          ..quadraticBezierTo(w * 0.78, horizon - 180, w * 0.9, horizon - 140)
          ..quadraticBezierTo(w * 0.98, horizon - 100, w, horizon);
        canvas.drawPath(m, Paint()..color = night ? const Color(0xFF203828) : const Color(0xFF4E8B5A));
        // The statue on the hill, arms open.
        final st = Offset(w * 0.2, horizon - 210);
        final statue = Paint()..color = night ? const Color(0xFFEDE7D9) : Colors.white;
        canvas.drawRect(Rect.fromCenter(center: st - const Offset(0, 14), width: 8, height: 30), statue);
        canvas.drawRect(Rect.fromCenter(center: st - const Offset(0, 22), width: 34, height: 5), statue);
        canvas.drawLine(Offset(w * 0.9, horizon - 140), Offset(w * 0.5, horizon - 40), Paint()..color = Colors.black54..strokeWidth = 1.5);
        final k = (t * 0.03) % 1;
        emoji(canvas, '🚡', Offset.lerp(Offset(w * 0.9, horizon - 130), Offset(w * 0.5, horizon - 30), k)!, 30);
        water(const Color(0xFF2FA7C9));
        canvas.drawRect(Rect.fromLTWH(0, ground - 30, w, 30), Paint()..color = const Color(0xFFF3DFAE));
        emoji(canvas, '🌴', Offset(w * 0.1, ground - 50), 60);
        emoji(canvas, '🌴', Offset(w * 0.88, ground - 46), 52);
      case 'sydney':
        // Harbour Bridge.
        final b = Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 6
          ..color = ink;
        canvas.drawArc(Rect.fromLTWH(w * 0.45, horizon - 110, w * 0.6, 220), math.pi, math.pi, false, b);
        canvas.drawLine(Offset(w * 0.45, horizon - 30), Offset(w * 1.05, horizon - 30), b);
        // Opera House sails.
        for (final (dx, sz) in [(0.12, 1.0), (0.22, 0.8), (0.3, 0.6)]) {
          final o = Offset(w * dx, horizon);
          canvas.drawPath(
              Path()
                ..moveTo(o.dx - 40 * sz, o.dy)
                ..quadraticBezierTo(o.dx - 10 * sz, o.dy - 110 * sz, o.dx + 40 * sz, o.dy - 90 * sz)
                ..quadraticBezierTo(o.dx + 20 * sz, o.dy - 30 * sz, o.dx + 30 * sz, o.dy)
                ..close(),
              Paint()..color = night ? const Color(0xFFE8E2D2) : Colors.white);
        }
        water(const Color(0xFF2F7FB0));
        emoji(canvas, '⛵', Offset(mover(0.02, 0.3), horizon + 30), 40);
        emoji(canvas, '🚤', Offset(mover(0.035, 0.8), horizon + 60), 34, flip: true);
        emoji(canvas, '🦘', Offset(w * 0.88, ground - 24), 34);
    }

    _cafe(canvas, w, h, ground, t, night);
  }

  void _hills(Canvas canvas, double w, double horizon, Color c0) {
    final p = Path()..moveTo(0, horizon);
    for (var x = 0.0; x <= w; x += 20) {
      p.lineTo(x, horizon - 40 - 20 * math.sin(x / 90));
    }
    p
      ..lineTo(w, horizon)
      ..close();
    canvas.drawPath(p, Paint()..color = c0);
  }

  void _mosque(Canvas canvas, Offset base, double k, Color c0) {
    final p = Paint()..color = c0;
    canvas.drawRect(Rect.fromLTWH(base.dx - 50 * k, base.dy - 50 * k, 100 * k, 50 * k), p);
    canvas.drawArc(Rect.fromCenter(center: base - Offset(0, 50 * k), width: 80 * k, height: 70 * k), math.pi, math.pi, true, p);
    for (final s in [-1.0, 1.0]) {
      canvas.drawRect(Rect.fromLTWH(base.dx + s * 62 * k - 4 * k, base.dy - 130 * k, 8 * k, 130 * k), p);
      canvas.drawPath(
          Path()..addPolygon([Offset(base.dx + s * 62 * k - 6 * k, base.dy - 130 * k), Offset(base.dx + s * 62 * k, base.dy - 155 * k), Offset(base.dx + s * 62 * k + 6 * k, base.dy - 130 * k)], true),
          p);
    }
  }

  void _skyline(Canvas canvas, double w, double horizon, Color c0, Color win, double tall) {
    final r = math.Random(city.hashCode);
    var x = 0.0;
    while (x < w) {
      final bw = 30 + r.nextDouble() * 50;
      final bh = (40 + r.nextDouble() * 90) * tall;
      canvas.drawRect(Rect.fromLTWH(x, horizon - bh, bw - 4, bh), Paint()..color = c0);
      for (var wy = horizon - bh + 8; wy < horizon - 8; wy += 14) {
        for (var wx = x + 5; wx < x + bw - 10; wx += 10) {
          if (r.nextDouble() < 0.5) canvas.drawRect(Rect.fromLTWH(wx, wy, 4, 6), Paint()..color = win);
        }
      }
      x += bw;
    }
  }

  void _eiffel(Canvas canvas, Offset base, double hgt, Color c0) {
    final p = Paint()
      ..color = c0
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4;
    final top = base - Offset(0, hgt);
    canvas.drawLine(base - const Offset(60, 0), top, p);
    canvas.drawLine(base + const Offset(60, 0), top, p);
    for (final k in [0.3, 0.55, 0.75]) {
      final y = base.dy - hgt * k, half = 60 * (1 - k);
      canvas.drawLine(Offset(base.dx - half, y), Offset(base.dx + half, y), p..strokeWidth = 5);
    }
    canvas.drawArc(Rect.fromCenter(center: base - Offset(0, hgt * 0.05), width: 80, height: 60), math.pi, math.pi, false, p..strokeWidth = 3);
    canvas.drawLine(top, top - const Offset(0, 24), p..strokeWidth = 2);
  }

  void _colosseum(Canvas canvas, Offset base, double wid, Color c0, Color win) {
    final r = Rect.fromCenter(center: base - const Offset(0, 60), width: wid, height: 120);
    canvas.drawRect(r, Paint()..color = c0);
    for (var row = 0; row < 3; row++) {
      for (var i = 0; i < 9; i++) {
        final ax = r.left + 12 + i * (wid - 24) / 9;
        canvas.drawRRect(
            RRect.fromRectAndCorners(Rect.fromLTWH(ax, r.top + 10 + row * 36, (wid - 24) / 9 - 8, 26),
                topLeft: const Radius.circular(10), topRight: const Radius.circular(10)),
            Paint()..color = Color.lerp(c0, Colors.black, 0.35)!);
      }
    }
  }

  void _fuji(Canvas canvas, Offset base, double wid) {
    final top = base - Offset(0, wid * 0.35);
    canvas.drawPath(Path()..addPolygon([base - Offset(wid / 2, 0), top, base + Offset(wid / 2, 0)], true),
        Paint()..color = const Color(0xFF8FA3C8));
    canvas.drawPath(Path()..addPolygon([top + Offset(-wid * 0.09, wid * 0.065), top, top + Offset(wid * 0.09, wid * 0.065)], true),
        Paint()..color = Colors.white);
  }

  void _tower(Canvas canvas, Offset base, double hgt, Color c0, Color win) {
    final p = Paint()
      ..color = c0
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4;
    final top = base - Offset(0, hgt);
    canvas.drawLine(base - const Offset(40, 0), top, p);
    canvas.drawLine(base + const Offset(40, 0), top, p);
    for (final k in [0.35, 0.65]) {
      canvas.drawRect(Rect.fromCenter(center: Offset(base.dx, base.dy - hgt * k), width: 40 * (1 - k) + 14, height: 10),
          Paint()..color = c0);
    }
  }

  /// The café: window frame, wooden desk, notebook, pencil, steaming cup.
  void _cafe(Canvas canvas, double w, double h, double ground, double t, bool night) {
    final frame = Paint()..color = const Color(0xFF5D4037);
    canvas.drawRect(Rect.fromLTWH(0, 0, 14, ground), frame);
    canvas.drawRect(Rect.fromLTWH(w - 14, 0, 14, ground), frame);
    canvas.drawRect(Rect.fromLTWH(0, ground - 12, w, 12), frame);
    final desk = Rect.fromLTWH(0, ground, w, h - ground);
    canvas.drawRect(desk, Paint()..shader = ui.Gradient.linear(desk.topCenter, desk.bottomCenter, [const Color(0xFFB07A4A), const Color(0xFF8A5A33)]));
    for (var i = 0; i < 5; i++) {
      final y = ground + 20 + i * 40.0;
      canvas.drawLine(Offset(0, y), Offset(w, y + 6), Paint()..color = const Color(0x22000000)..strokeWidth = 2);
    }
    if (night) canvas.drawRect(desk, Paint()..color = const Color(0x55101830));
    // Notebook.
    final nb = Rect.fromLTWH(w * 0.12, ground + 40, w * 0.46, 150);
    canvas.save();
    canvas.translate(nb.center.dx, nb.center.dy);
    canvas.rotate(-0.06);
    canvas.translate(-nb.center.dx, -nb.center.dy);
    canvas.drawRRect(RRect.fromRectAndRadius(nb.shift(const Offset(4, 6)), const Radius.circular(6)), Paint()..color = const Color(0x33000000));
    canvas.drawRRect(RRect.fromRectAndRadius(nb, const Radius.circular(6)), Paint()..color = const Color(0xFFFFFBF0));
    canvas.drawLine(nb.topCenter, nb.bottomCenter, Paint()..color = const Color(0xFFE0D6C2)..strokeWidth = 2);
    for (var y = nb.top + 22; y < nb.bottom - 10; y += 16) {
      canvas.drawLine(Offset(nb.left + 10, y), Offset(nb.right - 10, y), Paint()..color = const Color(0xFFCFE0EF)..strokeWidth = 1.5);
    }
    canvas.restore();
    // Pencil.
    canvas.save();
    canvas.translate(w * 0.62, ground + 150);
    canvas.rotate(-0.5);
    canvas.drawRect(const Rect.fromLTWH(0, 0, 110, 9), Paint()..color = const Color(0xFFF4C430));
    canvas.drawPath(Path()..addPolygon([const Offset(110, 0), const Offset(124, 4.5), const Offset(110, 9)], true),
        Paint()..color = const Color(0xFFE6C9A0));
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
          Paint()..color = const Color(0xFFB5541C));
      canvas.drawOval(Rect.fromCenter(center: cup + const Offset(0, 4), width: 48, height: 12), Paint()..color = Colors.white);
    } else {
      canvas.drawOval(Rect.fromCenter(center: cup + const Offset(0, 6), width: 70, height: 18), Paint()..color = Colors.white);
      canvas.drawRRect(RRect.fromRectAndCorners(Rect.fromCenter(center: cup - const Offset(0, 14), width: 44, height: 40),
          bottomLeft: const Radius.circular(14), bottomRight: const Radius.circular(14)), Paint()..color = Colors.white);
      canvas.drawOval(Rect.fromCenter(center: cup - const Offset(0, 33), width: 40, height: 8), Paint()..color = const Color(0xFF6D4C41));
      canvas.drawArc(Rect.fromCenter(center: cup + const Offset(24, -14), width: 18, height: 18), -1.2, 2.4, false,
          Paint()..style = PaintingStyle.stroke..strokeWidth = 4..color = Colors.white);
    }
    if (animate) {
      for (var i = 0; i < 3; i++) {
        final k = (t * 0.5 + i / 3) % 1;
        final path = Path()..moveTo(cup.dx - 8 + i * 8, cup.dy - 44);
        for (var j = 1; j <= 6; j++) {
          path.lineTo(cup.dx - 8 + i * 8 + math.sin(j + t * 2 + i) * 4, cup.dy - 44 - j * 8 * (0.5 + k));
        }
        canvas.drawPath(path, Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5
          ..color = Colors.white.withValues(alpha: 0.5 * (1 - k)));
      }
    }
  }

  @override
  bool shouldRepaint(CityPainter old) => old.city != city || old.light != light || old.animate != animate;
}
