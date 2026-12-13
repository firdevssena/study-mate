import 'dart:async';

import 'package:flutter/scheduler.dart' show Ticker;
import 'package:flutter/services.dart'
    show HapticFeedback, SystemUiOverlayStyle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n_x.dart';
import '../../progress/application/progress_service.dart';
import '../../settings/application/settings_controller.dart';
import '../../../core/providers.dart';
import '../../catalog/domain/catalog.dart' show SceneType, TilePos;
import 'scene/iso_renderer.dart';
import '../application/ambient_sound.dart';
import '../application/scene_sprites.dart';
import '../application/tour_map_provider.dart';
import '../domain/ambient.dart';
import '../domain/orchard.dart';
import '../domain/viewport.dart';
import '../domain/world_scene.dart';
import 'scene/scene_kit.dart';
import 'scene/scene_renderer.dart';

export 'scene/scene_kit.dart' show SceneCelebration;

/// Builds the scene for a progress snapshot.
WorldScene sceneFromSnapshot(
  ProgressSnapshot s, {
  double? constructionFraction,
  String? highlight,
  bool editing = false,
  TilePos? cursor,
}) => WorldSceneRules.build(
  editing: editing,
  cursor: cursor,
  theme: s.theme,
  themeMinutes: s.themeMinutes,
  unlockedIds: s.unlockedIds,
  items: s.placedItems,
  selectedLevelId: highlight ?? s.selectedLevel.id,
  constructionFraction: constructionFraction,
  history: [
    for (final p in s.plants)
      (levelId: p.levelId, wilted: p.wilted, at: p.createdAt),
  ],
);

/// The world of one theme, whatever its kind (grid town, space,
/// underwater). This shell owns time, zoom, taps and accessibility; the
/// [SceneRenderer] for the theme's scene type does the drawing.
///
/// Time runs on a vsync ticker (60 fps) only while motion is allowed: it
/// is muted automatically when the app is in the background or the tab is
/// hidden, and stopped with reduced motion, leaving a still picture.
class WorldSceneView extends ConsumerStatefulWidget {
  const WorldSceneView({
    super.key,
    required this.scene,
    this.evening = 0,
    this.interactive = true,
    this.animate = true,
    this.onPlotTap,
    this.onRegionTap,
    this.onTileTap,
    this.celebration,
    this.obscured = EdgeInsets.zero,
  });

  /// Building a grid world: every tap goes to the tile under it.
  final void Function(TilePos tile)? onTileTap;

  final WorldScene scene;

  /// 0 = focus light, 1 = break light.
  final double evening;

  /// Pinch-zoom / pan and tappable items. Off for small previews.
  final bool interactive;
  final bool animate;

  /// [plantedAt]: date of the tapped item when it has one (a tree).
  final void Function(PlotView plot, DateTime? plantedAt)? onPlotTap;

  /// Arranging: a tap on open ground inside a habitat (not on an item).
  final void Function(String regionId)? onRegionTap;
  final SceneCelebration? celebration;

  /// Parts of the viewport covered by floating panels; the first view
  /// centres the world's focus point in what stays visible.
  final EdgeInsets obscured;

  @override
  ConsumerState<WorldSceneView> createState() => _WorldSceneViewState();
}

class _WorldSceneViewState extends ConsumerState<WorldSceneView>
    with TickerProviderStateMixin {
  final _clock = ValueNotifier<double>(0);
  final _lastTap = ValueNotifier<SceneTap?>(null);

  /// Last tap per ambient creature (and per kind): its reaction, and a
  /// nudged asteroid keeps its new course.
  final _ambientTaps = <String, double>{};
  final _emoji = EmojiCache();
  final _transform = TransformationController();
  late final Ticker _ticker = createTicker(
    (elapsed) => _clock.value = _offset + elapsed.inMicroseconds / 1e6,
  );
  late final _celebrate = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1500),
  );
  late final _evening = AnimationController(vsync: this, value: _eveningTarget);
  Timer? _dayTimer;

  /// Break light, or a soft dusk tint as the real evening comes.
  double get _eveningTarget {
    // The real clock only tints the world (dusk mood); full dark is for breaks.
    final dark = AmbientRules.darkness(ref.read(clockProvider)()) * 0.4;
    return widget.evening > dark ? widget.evening : dark;
  }

  void _syncEvening() {
    final target = _eveningTarget;
    if ((target - _evening.value).abs() < 0.01) return;
    _evening.animateTo(
      target,
      duration: _motionAllowed
          ? const Duration(milliseconds: 1500)
          : Duration.zero,
    );
  }

  late final _reveal = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2500),
    value: 1,
  );
  Set<String> _revealing = const {};
  String? _revealChecked;
  var _offset = 0.0;
  var _motionAllowed = true;
  Size? _fittedFor;
  String? _fittedTheme;

  bool get _moving => widget.animate && _motionAllowed;

  @override
  void initState() {
    super.initState();
    _maybeCelebrate(null);
    _evening.value; // created now: disposing must not read providers
    _dayTimer = Timer.periodic(
      const Duration(minutes: 1),
      (_) => _syncEvening(),
    );
  }

  @override
  void didUpdateWidget(covariant WorldSceneView old) {
    super.didUpdateWidget(old);
    _maybeCelebrate(old.celebration);
    if (old.evening != widget.evening) _syncEvening();
  }

  void _maybeCelebrate(SceneCelebration? old) {
    final c = widget.celebration;
    if (c != null && !identical(c, old)) {
      _motionAllowed ? _celebrate.forward(from: 0) : _celebrate.value = 1;
    }
  }

  void _syncTicker() {
    if (_moving && !_ticker.isActive) {
      _ticker.start();
    } else if (!_moving && _ticker.isActive) {
      _offset = _clock.value;
      _ticker.stop();
    }
  }

  /// Orchard: lift the fog once over zones that opened since last time.
  /// The first visit only records what is open (no fog show on day one).
  void _checkReveal(WorldScene scene) {
    if (scene.type != SceneType.orchard || !widget.interactive) return;
    final open = OrchardRules.openZones(scene);
    final key = (open.toList()..sort()).join(',');
    if (_revealChecked == key) return;
    _revealChecked = key;
    final prefs = ref.read(sharedPreferencesProvider);
    const prefKey = 'orchard.seenZones';
    final seen = prefs.getStringList(prefKey);
    unawaited(prefs.setStringList(prefKey, open.toList()));
    if (seen == null) return;
    final fresh = open.difference(seen.toSet());
    if (fresh.isEmpty) return;
    _revealing = fresh;
    if (_motionAllowed) {
      _reveal.forward(from: 0);
    } else {
      _reveal.value = 1;
    }
  }

  /// An ambient creature was tapped: it reacts (and makes its sound with
  /// ambient sound on). No sheet, no stats: it is not a level.
  void _react(String id) {
    HapticFeedback.lightImpact();
    final specId = id.split('#').first;
    _ambientTaps[id] = _clock.value;
    _ambientTaps[specId] = _clock.value;
    _lastTap.value = (levelId: 'ambient:$id', at: _clock.value, pos: null);
    for (final a in widget.scene.theme.ambient) {
      if (a.id == specId &&
          a.sound != null &&
          ref.read(settingsProvider).ambientSound) {
        unawaited(playAmbientSfx(a.sound!));
      }
    }
  }

  void _tap(PlotView p, {Offset? pos, DateTime? plantedAt}) {
    HapticFeedback.selectionClick();
    _lastTap.value = (levelId: p.level.id, at: _clock.value, pos: pos);
    widget.onPlotTap?.call(p, plantedAt);
  }

  @override
  void dispose() {
    _ticker.dispose();
    _celebrate.dispose();
    _dayTimer?.cancel();
    _evening.dispose();
    _reveal.dispose();
    _clock.dispose();
    _lastTap.dispose();
    _transform.dispose();
    _emoji.dispose();
    super.dispose();
  }

  ViewportFit? _fitResult;
  Size? _viewport;

  /// The part of the world on screen, in scene units.
  Rect? _visibleRect() {
    final v = _viewport;
    if (v == null) return null;
    return MatrixUtils.inverseTransformRect(_transform.value, Offset.zero & v);
  }

  /// Fits the world once per viewport size and theme (rotation, new world);
  /// afterwards the user's own zoom and pan are kept.
  ViewportFit _fit(Size viewport, Size world, SceneRenderer r) {
    final cached = _fitResult;
    if (cached != null &&
        _fittedFor == viewport &&
        _fittedTheme == widget.scene.theme.id) {
      return cached;
    }
    _fittedFor = viewport;
    _fittedTheme = widget.scene.theme.id;
    final o = widget.obscured;
    final fit = ViewportRules.fit(
      canvas: (width: world.width, height: world.height),
      viewport: (width: viewport.width, height: viewport.height),
      obscured: (left: o.left, top: o.top, right: o.right, bottom: o.bottom),
      focus: r.focus,
      zoom: r.initialZoom,
      devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
    );
    _transform.value = Matrix4.identity()
      ..translateByDouble(fit.dx, fit.dy, 0, 1)
      ..scaleByDouble(fit.scale, fit.scale, 1, 1);
    return _fitResult = fit;
  }

  /// Screen-reader buttons for every item, following the world as it is
  /// panned and zoomed; items off screen are pinned to the nearest edge so
  /// they stay reachable. Pointers pass through to the world.
  Widget _a11yTargets(
    WorldScene scene,
    SceneRenderer renderer,
    Size viewport,
  ) =>
      // No IgnorePointer: it would also block the screen-reader taps. Empty
      // boxes are not hit by pointers anyway, so touches reach the world.
      AnimatedBuilder(
        animation: _transform,
        builder: (context, _) => Stack(
          children: [
            for (final p in scene.plots.where((p) => !p.level.offMap))
              () {
                final r = MatrixUtils.transformRect(
                  _transform.value,
                  renderer.homeRect(p),
                );
                final w = r.width.clamp(44.0, viewport.width);
                final h = r.height.clamp(44.0, viewport.height);
                final left = r.left.clamp(0.0, viewport.width - w);
                final top = r.top.clamp(0.0, viewport.height - h);
                return Positioned(
                  left: left,
                  top: top,
                  width: w,
                  height: h,
                  child: Semantics(
                    button: true,
                    container: true,
                    label: p.level.name.of(context.lang),
                    onTap: () => _tap(p),
                    child: const SizedBox.expand(),
                  ),
                );
              }(),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    _motionAllowed =
        !ref.watch(settingsProvider.select((s) => s.reduceMotion)) &&
        !MediaQuery.disableAnimationsOf(context);
    _syncTicker();

    final scene = widget.scene;
    // Show the world only once its images are decoded, so nothing pops in
    // or flickers while panning.
    final sprites = ref.watch(sceneSpritesProvider(scene.theme.id));
    final isTour = scene.theme.sceneType == SceneType.worldTour;
    final tourMap = isTour ? ref.watch(tourMapProvider) : null;
    if ((!sprites.hasValue && !sprites.hasError) ||
        (tourMap != null && tourMap.isLoading)) {
      return const ColoredBox(
        color: Color(0xFF1B2433),
        child: SizedBox.expand(),
      );
    }
    final renderer = SceneRenderer.of(
      scene: scene,
      sprites: sprites.value ?? const {},
      emoji: _emoji,
      labels: {
        for (final p in scene.plots)
          if (p.status == PlotStatus.locked)
            p.level.id:
                '${l.minutesShort(p.level.requiredMinutes)}|${p.level.coinPrice}',
        // Localised names, for renderers that write them on the scene.
        for (final p in scene.plots)
          'name:${p.level.id}': p.level.name.of(context.lang),
        if (isTour) ...{
          'map:lang': context.lang,
          'map:pacific': l.mapPacific,
          'map:atlantic': l.mapAtlantic,
          'map:indian': l.mapIndian,
          'map:arctic': l.mapArctic,
          'map:southern': l.mapSouthern,
          'map:northAmerica': l.mapNorthAmerica,
          'map:southAmerica': l.mapSouthAmerica,
          'map:europe': l.mapEurope,
          'map:africa': l.mapAfrica,
          'map:asia': l.mapAsia,
          'map:oceania': l.mapOceania,
          'map:antarctica': l.mapAntarctica,
        },
      },
    );
    final frame = SceneFrame(
      clock: _clock,
      celebrate: _celebrate,
      evening: _evening,
      lastTap: _lastTap,
      animate: _moving,
      celebration: widget.celebration,
      realSeasons: ref.watch(settingsProvider.select((s) => s.realSeasons)),
      southern: OrchardRules.isSouthern(
        WidgetsBinding.instance.platformDispatcher.locale.countryCode,
      ),
      revealing: _revealing,
      reveal: _reveal,
      view: widget.interactive ? _visibleRect : null,
      ambientTaps: _ambientTaps,
    );
    _checkReveal(scene);
    final size = renderer.size;

    Widget world = SizedBox(
      width: size.width,
      height: size.height,
      child: Stack(
        children: [
          Positioned.fill(
            child: RepaintBoundary(
              child: CustomPaint(painter: renderer.background(frame)),
            ),
          ),
          Positioned.fill(
            child: RepaintBoundary(
              child: CustomPaint(painter: renderer.foreground(frame)),
            ),
          ),
        ],
      ),
    );
    if (widget.interactive) {
      world = GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapUp: (d) {
          if (widget.onTileTap case final onTile?
              when renderer is IsoRenderer) {
            final tile = renderer.tileAt(d.localPosition);
            if (tile != null) onTile(tile);
            return;
          }
          if (widget.onRegionTap case final onRegion?
              when renderer.actorAt(d.localPosition, frame) == null) {
            if (renderer.regionAt(d.localPosition) case final r?) {
              onRegion(r);
              return;
            }
          }
          final creature = renderer.ambientAt(d.localPosition, frame);
          if (creature != null) return _react(creature);
          final p = renderer.hitTest(d.localPosition, frame);
          if (p != null) {
            _tap(
              p,
              pos: d.localPosition,
              plantedAt: renderer.itemDateAt(d.localPosition, frame),
            );
          }
        },
        child: world,
      );
    }

    final label = l.worldSceneLabel(
      scene.theme.name.of(context.lang),
      scene.builtCount,
      scene.plots.length,
    );
    final tint = renderer.eveningTint;
    final overlay = renderer.viewportOverlay(frame);

    return LayoutBuilder(
      builder: (context, box) {
        final viewport = box.biggest;
        _viewport = viewport;
        Widget body;
        if (widget.interactive) {
          final fit = _fit(viewport, size, renderer);
          // No boundary margin + min zoom = cover: the world always fills
          // the screen and panning stops at its edges.
          final loose = renderer.minZoom < 1;
          body = InteractiveViewer(
            transformationController: _transform,
            constrained: false,
            // Worlds that zoom out past the screen may drift a little so the
            // whole of them can be centred.
            boundaryMargin: loose
                ? EdgeInsets.symmetric(
                    horizontal: viewport.width * 0.45,
                    vertical: viewport.height * 0.45,
                  )
                : EdgeInsets.zero,
            minScale: fit.minScale * renderer.minZoom,
            maxScale: fit.maxScale,
            child: world,
          );
        } else {
          body = FittedBox(
            fit: BoxFit.cover,
            clipBehavior: Clip.hardEdge,
            child: world,
          );
        }

        final content = Semantics(
          label: label,
          container: true,
          child: ClipRect(
            child: Stack(
              fit: StackFit.expand,
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: renderer.backdrop,
                    ),
                  ),
                ),
                body,
                if (overlay != null) IgnorePointer(child: overlay),
                if (widget.interactive) _a11yTargets(scene, renderer, viewport),
                if (tint != null)
                  IgnorePointer(
                    child: AnimatedBuilder(
                      animation: _evening,
                      builder: (_, _) => _evening.value <= 0.001
                          ? const SizedBox.expand()
                          : DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    for (final c in tint)
                                      c.withValues(alpha: c.a * _evening.value),
                                  ],
                                ),
                              ),
                            ),
                    ),
                  ),
              ],
            ),
          ),
        );
        if (!widget.interactive) return content;
        // Light status bar over dark space.
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: scene.type == SceneType.space
              ? SystemUiOverlayStyle.light
              : SystemUiOverlayStyle.dark,
          child: content,
        );
      },
    );
  }
}
