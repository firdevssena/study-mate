import 'dart:math' as math;

import 'package:flutter/scheduler.dart' show Ticker;
import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n_x.dart';
import '../../progress/application/progress_service.dart';
import '../../settings/application/settings_controller.dart';
import '../../catalog/domain/catalog.dart' show SceneType;
import '../application/scene_sprites.dart';
import '../domain/world_scene.dart';
import 'scene/scene_kit.dart';
import 'scene/scene_renderer.dart';

export 'scene/scene_kit.dart' show SceneCelebration;

/// Builds the scene for a progress snapshot.
WorldScene sceneFromSnapshot(ProgressSnapshot s, {double? constructionFraction}) =>
    WorldSceneRules.build(
      theme: s.theme,
      themeMinutes: s.themeMinutes,
      unlockedIds: s.unlockedIds,
      items: s.placedItems,
      selectedLevelId: s.selectedLevel.id,
      constructionFraction: constructionFraction,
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
    this.celebration,
    this.bottomInset = 0,
  });

  final WorldScene scene;

  /// 0 = focus light, 1 = break light.
  final double evening;

  /// Pinch-zoom / pan and tappable items. Off for small previews.
  final bool interactive;
  final bool animate;
  final void Function(PlotView plot)? onPlotTap;
  final SceneCelebration? celebration;

  /// Viewport height hidden behind an overlapping panel; the initial view
  /// is centred on the part that stays visible.
  final double bottomInset;

  @override
  ConsumerState<WorldSceneView> createState() => _WorldSceneViewState();
}

class _WorldSceneViewState extends ConsumerState<WorldSceneView>
    with TickerProviderStateMixin {
  final _clock = ValueNotifier<double>(0);
  final _lastTap = ValueNotifier<SceneTap?>(null);
  final _emoji = EmojiCache();
  final _transform = TransformationController();
  late final Ticker _ticker = createTicker(
      (elapsed) => _clock.value = _offset + elapsed.inMicroseconds / 1e6);
  late final _celebrate = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1500));
  late final _evening = AnimationController(vsync: this, value: widget.evening);
  var _offset = 0.0;
  var _motionAllowed = true;
  Size? _fittedFor;
  String? _fittedTheme;

  bool get _moving => widget.animate && _motionAllowed;

  @override
  void initState() {
    super.initState();
    _maybeCelebrate(null);
  }

  @override
  void didUpdateWidget(covariant WorldSceneView old) {
    super.didUpdateWidget(old);
    _maybeCelebrate(old.celebration);
    if (old.evening != widget.evening) {
      _evening.animateTo(widget.evening,
          duration: _motionAllowed ? const Duration(milliseconds: 1500) : Duration.zero);
    }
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

  void _tap(PlotView p) {
    _lastTap.value = (levelId: p.level.id, at: _clock.value);
    widget.onPlotTap?.call(p);
  }

  @override
  void dispose() {
    _ticker.dispose();
    _celebrate.dispose();
    _evening.dispose();
    _clock.dispose();
    _lastTap.dispose();
    _transform.dispose();
    _emoji.dispose();
    super.dispose();
  }

  void _fit(Size viewport, Size world, double coverAmount) {
    if (_fittedFor == viewport && _fittedTheme == widget.scene.theme.id) return;
    _fittedFor = viewport;
    _fittedTheme = widget.scene.theme.id;
    final visibleH = viewport.height - widget.bottomInset;
    // Between "whole world visible" and "viewport filled", then centred.
    final cover = math.max(viewport.width / world.width, visibleH / world.height);
    final contain = math.min(viewport.width / world.width, visibleH / world.height);
    // Never leave empty strips at the sides.
    final scale = math.max(contain + (cover - contain) * coverAmount,
        viewport.width / world.width);
    final dx = (viewport.width - world.width * scale) / 2;
    final dy = (visibleH - world.height * scale) / 2;
    _transform.value = Matrix4.identity()
      ..translateByDouble(dx, dy, 0, 1)
      ..scaleByDouble(scale, scale, 1, 1);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    _motionAllowed = !ref.watch(settingsProvider.select((s) => s.reduceMotion)) &&
        !MediaQuery.disableAnimationsOf(context);
    _syncTicker();

    final scene = widget.scene;
    final renderer = SceneRenderer.of(
      scene: scene,
      sprites: ref.watch(sceneSpritesProvider(scene.theme.id)).value ?? const {},
      emoji: _emoji,
      labels: {
        for (final p in scene.plots)
          if (p.status == PlotStatus.locked)
            p.level.id:
                '🔒 ${l.minutesShort(p.level.requiredMinutes)} · ${p.level.coinPrice}🪙',
      },
    );
    final frame = SceneFrame(
      clock: _clock,
      celebrate: _celebrate,
      evening: _evening,
      lastTap: _lastTap,
      animate: _moving,
      celebration: widget.celebration,
    );
    final size = renderer.size;

    Widget world = SizedBox(
      width: size.width,
      height: size.height,
      child: Stack(
        children: [
          Positioned.fill(
            child: RepaintBoundary(child: CustomPaint(painter: renderer.background(frame))),
          ),
          Positioned.fill(
            child: RepaintBoundary(child: CustomPaint(painter: renderer.foreground(frame))),
          ),
          // Screen-reader targets; pointers pass through to the detector.
          if (widget.interactive)
            for (final p in scene.plots)
              Positioned.fromRect(
                rect: renderer.homeRect(p),
                child: Semantics(
                  button: true,
                  container: true,
                  label: p.level.name.of(context.lang),
                  onTap: () => _tap(p),
                  child: const SizedBox.expand(),
                ),
              ),
        ],
      ),
    );
    if (widget.interactive) {
      world = GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapUp: (d) {
          final p = renderer.hitTest(d.localPosition, frame);
          if (p != null) _tap(p);
        },
        child: world,
      );
    }

    final label = l.worldSceneLabel(
        scene.theme.name.of(context.lang), scene.builtCount, scene.plots.length);
    final tint = renderer.eveningTint;
    final overlay = renderer.viewportOverlay(frame);

    return LayoutBuilder(builder: (context, box) {
      final viewport = box.biggest;
      Widget body;
      if (widget.interactive) {
        _fit(viewport, size, renderer.coverAmount);
        final contain = math.min(
            viewport.width / size.width, (viewport.height - widget.bottomInset) / size.height);
        final margin = size.width * 0.1;
        body = InteractiveViewer(
          transformationController: _transform,
          constrained: false,
          minScale: contain * 0.9,
          maxScale: 3,
          boundaryMargin:
              EdgeInsets.fromLTRB(margin, margin, margin, margin + widget.bottomInset),
          child: world,
        );
      } else {
        body = FittedBox(fit: BoxFit.cover, clipBehavior: Clip.hardEdge, child: world);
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
    });
  }
}
