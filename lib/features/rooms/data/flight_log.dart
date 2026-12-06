import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';

/// A group flight that landed: one passport stamp for its destination.
class Landing {
  const Landing({
    required this.fromId,
    required this.toId,
    required this.at,
    required this.km,
  });
  factory Landing.fromJson(Map<String, Object?> j) => Landing(
    fromId: j['from']! as String,
    toId: j['to']! as String,
    at: DateTime.parse(j['at']! as String),
    km: (j['km']! as num).toDouble(),
  );
  final String fromId, toId;
  final DateTime at;
  final double km;
  Map<String, Object?> toJson() => {
    'from': fromId,
    'to': toId,
    'at': at.toIso8601String(),
    'km': km,
  };
}

/// Landings, oldest first. Kept on the device for now; synced with the
/// account in Phase 3.
class FlightLog extends Notifier<List<Landing>> {
  static const _key = 'group_landings';

  @override
  List<Landing> build() {
    final raw =
        ref.read(sharedPreferencesProvider).getStringList(_key) ?? const [];
    return [
      for (final s in raw)
        Landing.fromJson(jsonDecode(s) as Map<String, Object?>),
    ];
  }

  Future<void> add(Landing l) async {
    state = [...state, l];
    await ref.read(sharedPreferencesProvider).setStringList(_key, [
      for (final x in state) jsonEncode(x.toJson()),
    ]);
  }

  /// First landing date per destination.
  static Map<String, DateTime> firstLandings(List<Landing> log) {
    final out = <String, DateTime>{};
    for (final l in log) {
      out.putIfAbsent(l.toId, () => l.at);
    }
    return out;
  }
}

final flightLogProvider = NotifierProvider<FlightLog, List<Landing>>(
  FlightLog.new,
);
