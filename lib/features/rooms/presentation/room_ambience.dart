import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n_x.dart';
import '../../../core/providers.dart';
import '../../world/application/ambient_sound.dart';
import '../domain/room.dart';

/// Whether rooms play their background sound (on by default, remembered).
class RoomSoundController extends Notifier<bool> {
  static const _key = 'rooms.sound';

  @override
  bool build() => ref.watch(sharedPreferencesProvider).getBool(_key) ?? true;

  void toggle() {
    state = !state;
    ref.read(sharedPreferencesProvider).setBool(_key, state);
  }
}

final roomSoundProvider = NotifierProvider<RoomSoundController, bool>(
  RoomSoundController.new,
);

String roomSoundAsset(RoomKind k) => k == RoomKind.flight
    ? 'assets/audio/rooms/cabin.wav'
    : 'assets/audio/rooms/cafe.wav';

/// The speaker button in a room's app bar.
class RoomSoundButton extends ConsumerWidget {
  const RoomSoundButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final on = ref.watch(roomSoundProvider);
    final l = context.l10n;
    return IconButton(
      tooltip: on ? l.roomSoundOff : l.roomSoundOn,
      onPressed: ref.read(roomSoundProvider.notifier).toggle,
      icon: AnimatedSwitcher(
        duration: const Duration(milliseconds: 200),
        child: Icon(
          on ? Icons.volume_up_rounded : Icons.volume_off_rounded,
          key: ValueKey(on),
        ),
      ),
    );
  }
}

/// Loops the room's sound (cabin roar, café chatter) while the room is open,
/// the switch is on and the app is in the foreground. Fades in and out.
class RoomAmbience extends ConsumerStatefulWidget {
  const RoomAmbience({super.key, required this.kind, required this.child});
  final RoomKind kind;
  final Widget child;

  @override
  ConsumerState<RoomAmbience> createState() => _RoomAmbienceState();
}

class _RoomAmbienceState extends ConsumerState<RoomAmbience>
    with WidgetsBindingObserver {
  AudioPlayer? _player;
  var _resumed = true, _playing = false, _loaded = false;
  Timer? _fade;
  static const _volume = 0.55;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final r = state == AppLifecycleState.resumed;
    if (r != _resumed) setState(() => _resumed = r);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _fade?.cancel();
    unawaited(_player?.dispose());
    super.dispose();
  }

  void _rampTo(double target, {VoidCallback? then}) {
    final p = _player;
    if (p == null) return;
    _fade?.cancel();
    final start = p.volume;
    var step = 0;
    const steps = 12;
    _fade = Timer.periodic(const Duration(milliseconds: 60), (t) {
      step++;
      unawaited(p.setVolume(start + (target - start) * step / steps));
      if (step >= steps) {
        t.cancel();
        then?.call();
      }
    });
  }

  Future<void> _sync(bool want) async {
    if (want == _playing) return;
    _playing = want;
    try {
      if (want) {
        await configureAmbientSession();
        final p = _player ??= AudioPlayer();
        if (!_loaded) {
          await p.setAsset(roomSoundAsset(widget.kind));
          await p.setLoopMode(LoopMode.one);
          _loaded = true;
        }
        await p.setVolume(0);
        if (!_playing) return;
        unawaited(p.play());
        _rampTo(_volume);
      } else {
        _rampTo(0, then: () => _player?.pause());
      }
    } catch (_) {
      // Sound is a nicety; the room works silently.
    }
  }

  @override
  Widget build(BuildContext context) {
    final want = ref.watch(roomSoundProvider) && _resumed;
    if (want != _playing) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _sync(want);
      });
    }
    return widget.child;
  }
}

/// Plays the cabin announcements (chime and voice) at take-off, cruise,
/// each layover and before landing, when the room sound is on.
class CabinAnnouncer extends ConsumerStatefulWidget {
  const CabinAnnouncer({super.key, required this.room});
  final Room room;

  @override
  ConsumerState<CabinAnnouncer> createState() => _CabinAnnouncerState();
}

class _CabinAnnouncerState extends ConsumerState<CabinAnnouncer> {
  final _played = <String>{};
  AudioPlayer? _player;

  @override
  void dispose() {
    unawaited(_player?.dispose());
    super.dispose();
  }

  Future<void> _play(String key, String lang) async {
    final moment = key.startsWith('layover') ? 'layover' : key;
    try {
      await configureAmbientSession();
      final p = _player ??= AudioPlayer();
      await p.setAsset(
        'assets/audio/rooms/announce/${lang == 'tr' ? 'tr' : 'en'}_$moment.m4a',
      );
      await p.setVolume(1);
      unawaited(p.play());
    } catch (_) {
      // Missing audio is fine; the flight goes on.
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.room;
    final key = RoomRules.announcement(r.plan, r.startedAt, DateTime.now());
    if (key != null && _played.add(key) && ref.watch(roomSoundProvider)) {
      final lang = context.lang;
      WidgetsBinding.instance.addPostFrameCallback((_) => _play(key, lang));
    }
    return const SizedBox.shrink();
  }
}
