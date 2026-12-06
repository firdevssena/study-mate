import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n_x.dart';
import '../../../core/providers.dart';
import '../../catalog/domain/catalog.dart' show SceneType;
import '../../world/application/ambient_sound.dart';

/// What plays during a focus session. [world] follows the current world
/// (rain in town, the forest in the orchard, bubbles in the aquarium…).
enum FocusSound {
  off(null, Icons.volume_off_rounded),
  world(null, Icons.public_rounded),
  rain('assets/audio/focus/rain.m4a', Icons.water_drop_rounded),
  forest('assets/audio/focus/forest.m4a', Icons.forest_rounded),
  ocean('assets/audio/focus/ocean.m4a', Icons.waves_rounded),
  fire('assets/audio/focus/fire.m4a', Icons.local_fire_department_rounded),
  underwater('assets/audio/focus/underwater.m4a', Icons.bubble_chart_rounded),
  space('assets/audio/focus/space.m4a', Icons.rocket_launch_rounded),
  brown('assets/audio/focus/brown.m4a', Icons.graphic_eq_rounded),
  cafe('assets/audio/rooms/cafe.wav', Icons.local_cafe_rounded),
  cabin('assets/audio/rooms/cabin.wav', Icons.flight_rounded),
  piano('assets/audio/focus/piano.m4a', Icons.piano_rounded),
  lofi('assets/audio/focus/lofi.m4a', Icons.headphones_rounded),
  pad('assets/audio/focus/pad.m4a', Icons.nights_stay_rounded);

  const FocusSound(this.asset, this.icon);
  final String? asset;
  final IconData icon;

  static const nature = [rain, forest, ocean, fire, underwater, space, brown, cafe, cabin];
  static const music = [piano, lofi, pad];

  /// The sound that suits a world.
  static FocusSound forScene(SceneType t) => switch (t) {
        SceneType.isoGrid => rain,
        SceneType.orchard || SceneType.park => forest,
        SceneType.underwater => underwater,
        SceneType.space => space,
        SceneType.worldTour => cabin,
      };

  /// The file to play in a world of type [t]; null when silent.
  String? assetIn(SceneType t) => this == world ? forScene(t).asset : asset;

  String label(BuildContext context) {
    final l = context.l10n;
    return switch (this) {
      off => l.soundOff,
      world => l.focusSoundWorld,
      rain => l.soundRain,
      forest => l.soundForest,
      ocean => l.soundOcean,
      fire => l.soundFire,
      underwater => l.soundUnderwater,
      space => l.soundSpace,
      brown => l.soundBrown,
      cafe => l.soundCafe,
      cabin => l.soundCabin,
      piano => l.soundPiano,
      lofi => l.soundLofi,
      pad => l.soundPad,
    };
  }
}

/// The chosen focus sound, remembered between launches.
class FocusSoundController extends Notifier<FocusSound> {
  static const _key = 'focus.sound';

  @override
  FocusSound build() =>
      FocusSound.values.asNameMap()[ref.watch(sharedPreferencesProvider).getString(_key)] ??
      FocusSound.world;

  void set(FocusSound s) {
    state = s;
    ref.read(sharedPreferencesProvider).setString(_key, s.name);
  }
}

final focusSoundProvider =
    NotifierProvider<FocusSoundController, FocusSound>(FocusSoundController.new);

/// Loops [asset] while mounted and the app is in the foreground, fading in
/// and out; switches smoothly when [asset] changes.
class FocusSoundPlayer extends StatefulWidget {
  const FocusSoundPlayer({super.key, required this.asset, required this.child});
  final String? asset;
  final Widget child;

  @override
  State<FocusSoundPlayer> createState() => _FocusSoundPlayerState();
}

class _FocusSoundPlayerState extends State<FocusSoundPlayer> with WidgetsBindingObserver {
  static final _testing = Platform.environment.containsKey('FLUTTER_TEST');
  AudioPlayer? _p;
  AudioPlayer get _player => _p ??= AudioPlayer();
  String? _loaded;
  var _resumed = true;
  Timer? _fade;
  static const _volume = 0.6;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_sync());
  }

  @override
  void didUpdateWidget(FocusSoundPlayer old) {
    super.didUpdateWidget(old);
    if (old.asset != widget.asset) unawaited(_sync());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final r = state == AppLifecycleState.resumed;
    if (r == _resumed) return;
    _resumed = r;
    unawaited(_sync());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _fade?.cancel();
    unawaited(_p?.dispose());
    super.dispose();
  }

  Future<void> _ramp(double to) {
    final done = Completer<void>();
    _fade?.cancel();
    final from = _player.volume;
    var step = 0;
    _fade = Timer.periodic(const Duration(milliseconds: 50), (t) {
      step++;
      unawaited(_player.setVolume(from + (to - from) * step / 14));
      if (step >= 14) {
        t.cancel();
        done.complete();
      }
    });
    return done.future;
  }

  Future<void> _sync() async {
    if (_testing) return;
    final want = _resumed ? widget.asset : null;
    try {
      if (want == null) {
        if (_player.playing) {
          await _ramp(0);
          await _player.pause();
        }
        return;
      }
      if (want != _loaded) {
        if (_player.playing) await _ramp(0);
        await configureAmbientSession();
        await _player.setAsset(want);
        await _player.setLoopMode(LoopMode.one);
        _loaded = want;
      }
      if (!mounted || (_resumed ? widget.asset : null) != want) return;
      await _player.setVolume(0);
      unawaited(_player.play());
      await _ramp(_volume);
    } catch (_) {
      // Sound is a nicety; focus works silently.
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// The sound picker: off, the world's own sound, nature and music.
Future<void> showFocusSoundSheet(BuildContext context) => showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (ctx) => const _FocusSoundSheet(),
    );

class _FocusSoundSheet extends ConsumerWidget {
  const _FocusSoundSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final current = ref.watch(focusSoundProvider);
    final text = Theme.of(context).textTheme;
    Widget chip(FocusSound s) {
      final on = s == current;
      return ChoiceChip(
        avatar: Icon(s.icon, size: 18),
        label: Text(s.label(context)),
        selected: on,
        showCheckmark: false,
        onSelected: (_) => ref.read(focusSoundProvider.notifier).set(s),
      );
    }

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l.focusSoundTitle, style: text.titleLarge),
            const SizedBox(height: 12),
            Wrap(spacing: 8, runSpacing: 8, children: [chip(FocusSound.off), chip(FocusSound.world)]),
            const SizedBox(height: 18),
            Text(l.soundNature, style: text.titleSmall),
            const SizedBox(height: 8),
            Wrap(spacing: 8, runSpacing: 8, children: [for (final s in FocusSound.nature) chip(s)]),
            const SizedBox(height: 18),
            Text(l.soundMusic, style: text.titleSmall),
            const SizedBox(height: 8),
            Wrap(spacing: 8, runSpacing: 8, children: [for (final s in FocusSound.music) chip(s)]),
          ],
        ),
      ),
    );
  }
}
