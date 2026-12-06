import 'dart:async';

import 'package:audio_session/audio_session.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';

import '../../progress/application/progress_service.dart';
import '../../settings/application/settings_controller.dart';

/// Plays the selected world's looping ambience (space hum, water and
/// bubbles) while the app is in the foreground and the setting is on. The
/// audio mixes with the user's own music instead of stopping it. Nothing
/// happens until the setting is turned on, or when the theme has no sound
/// file bundled yet.
/// Mixes with the user's own music instead of stopping it.
Future<void> configureAmbientSession() async {
  await refreshAudioAssets();
  if (_sessionReady) return;
  final session = await AudioSession.instance;
  await session.configure(const AudioSessionConfiguration(
    avAudioSessionCategory: AVAudioSessionCategory.ambient,
    avAudioSessionCategoryOptions: AVAudioSessionCategoryOptions.mixWithOthers,
    androidAudioAttributes: AndroidAudioAttributes(
      contentType: AndroidAudioContentType.music,
      usage: AndroidAudioUsage.game,
    ),
    androidAudioFocusGainType: AndroidAudioFocusGainType.gainTransientMayDuck,
    androidWillPauseWhenDucked: false,
  ));
  _sessionReady = true;
}

/// just_audio keeps its own copy of each sound and never replaces it, so an
/// app update with a new recording under the same name would play the old
/// one. Drops those copies once per launch; await it before any `setAsset`.
Future<void> refreshAudioAssets() => _assetsFresh ??= () async {
      try {
        await AudioPlayer.clearAssetCache();
      } catch (_) {
        // No copies yet (first launch).
      }
    }();

Future<void>? _assetsFresh;
var _sessionReady = false;
Set<String>? _bundled;
AudioPlayer? _sfx;

Future<bool> _isBundled(String asset) async {
  _bundled ??= (await AssetManifest.loadFromAssetBundle(rootBundle)).listAssets().toSet();
  return _bundled!.contains(asset);
}

/// A short sound when an ambient creature is tapped (a quack, a meow).
/// Callers check the ambient sound setting; a missing file is silent.
Future<void> playAmbientSfx(String asset) async {
  try {
    if (!await _isBundled(asset)) return;
    await configureAmbientSession();
    final p = _sfx ??= AudioPlayer();
    await p.setAsset(asset);
    await p.setVolume(0.6);
    unawaited(p.play());
  } catch (_) {
    // Sound is a nicety.
  }
}

class AmbientSoundHost extends ConsumerStatefulWidget {
  const AmbientSoundHost({super.key, required this.child});
  final Widget child;

  @override
  ConsumerState<AmbientSoundHost> createState() => _AmbientSoundHostState();
}

class _AmbientSoundHostState extends ConsumerState<AmbientSoundHost>
    with WidgetsBindingObserver {
  AudioPlayer? _player;
  String? _wanted;
  var _resumed = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final resumed = state == AppLifecycleState.resumed;
    if (resumed != _resumed) setState(() => _resumed = resumed);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_player?.dispose());
    super.dispose();
  }

  Future<void> _sync(String? asset) async {
    if (asset == _wanted) return;
    _wanted = asset;
    await _player?.stop();
    if (asset == null) return;
    try {
      if (!await _isBundled(asset) || _wanted != asset) return;
      await configureAmbientSession();
      final p = _player ??= AudioPlayer();
      await p.setAsset(asset);
      await p.setLoopMode(LoopMode.one);
      await p.setVolume(0.35);
      if (_wanted == asset) unawaited(p.play());
    } catch (_) {
      // Sound is a nicety; the app works silently.
    }
  }

  @override
  Widget build(BuildContext context) {
    final on = ref.watch(settingsProvider.select((s) => s.ambientSound));
    final asset = ref.watch(progressProvider.select((s) => s.value?.theme.ambientSound));
    final wanted = on && _resumed ? asset : null;
    if (wanted != _wanted) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _sync(wanted));
    }
    return widget.child;
  }
}
