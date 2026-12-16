import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers.dart';
import '../data/room_service.dart';

/// Remembers the shared room I am sitting in. A locked phone may close the app
/// in the background; the next launch then goes back to my seat instead of the
/// home tab. Only leaving or finishing the room forgets it.
class ActiveRoomStore {
  ActiveRoomStore(this._ref);
  final Ref _ref;

  static const _codeKey = 'room.active.code', _atKey = 'room.active.at';

  /// Older seats are not reopened: that study day is over.
  static const maxAge = Duration(hours: 12);

  String? read() {
    final prefs = _ref.read(sharedPreferencesProvider);
    final code = prefs.getString(_codeKey);
    final at = prefs.getInt(_atKey);
    if (code == null || at == null) return null;
    final age = _ref.read(clockProvider)().difference(DateTime.fromMillisecondsSinceEpoch(at));
    return age > maxAge ? null : code;
  }

  Future<void> save(String code) async {
    final prefs = _ref.read(sharedPreferencesProvider);
    if (prefs.getString(_codeKey) != code) {
      await prefs.setInt(_atKey, _ref.read(clockProvider)().millisecondsSinceEpoch);
      await prefs.setString(_codeKey, code);
    }
  }

  Future<void> clear() async {
    final prefs = _ref.read(sharedPreferencesProvider);
    await prefs.remove(_codeKey);
    await prefs.remove(_atKey);
  }
}

final activeRoomProvider = Provider<ActiveRoomStore>(ActiveRoomStore.new);

/// Sits around the home tabs and, once per launch, returns me to the room I
/// was in when the system closed the app.
class RoomResumeHost extends ConsumerStatefulWidget {
  const RoomResumeHost({super.key, required this.child});
  final Widget child;

  @override
  ConsumerState<RoomResumeHost> createState() => _RoomResumeHostState();
}

class _RoomResumeHostState extends ConsumerState<RoomResumeHost> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(_resume()));
  }

  Future<void> _resume() async {
    if (!mounted) return;
    final store = ref.read(activeRoomProvider);
    final code = store.read();
    if (code == null) return store.clear();
    try {
      final room = await ref.read(roomServiceProvider).resume(code);
      if (room == null) return await store.clear();
      if (mounted) unawaited(context.push('/room/$code'));
    } catch (_) {
      // No connection: the seat stays remembered for the next launch.
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
