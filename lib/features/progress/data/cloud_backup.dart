import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:drift/drift.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../data/app_database.dart';

/// Keeps a signed-in user's progress the same on every phone and tablet
/// they use: one document, users/{uid}/backup/latest, that each device
/// merges with what it has and writes back.
///
/// Nothing is lost in a merge: focus sessions are matched by id, unlocks
/// by item, coin and plant rows by their contents (each counted, so two
/// equal rows stay two). Settings (chosen world, town layout, character,
/// ...) come from whichever device synced most recently.
class CloudBackup {
  CloudBackup(this._db, this._prefs, {FirebaseFirestore? firestore})
      : _fs = firestore ?? FirebaseFirestore.instance;

  final AppDatabase _db;
  final SharedPreferences _prefs;
  final FirebaseFirestore _fs;

  static const _version = 2;

  /// When this device last wrote its settings to the cloud (ms).
  static const _syncedAtKey = 'sync.at';

  DocumentReference<Map<String, dynamic>> _doc(String uid) =>
      _fs.collection('users').doc(uid).collection('backup').doc('latest');

  /// Social state, the running timer and sync bookkeeping belong to this
  /// device only.
  static bool _keepsPref(String k) =>
      !k.startsWith('social.') && !k.startsWith('sync.') && k != 'timer.active';

  Future<bool> _localIsEmpty() async =>
      (await _db.select(_db.focusSessions).get()).isEmpty &&
      (await _db.select(_db.coinLedger).get()).isEmpty &&
      (await _db.select(_db.unlocks).get()).isEmpty;

  /// Merges the cloud copy into this device and writes the union back.
  /// Returns true when anything here changed (the app should reload).
  Future<bool> sync(String uid) async {
    final doc = _doc(uid);
    final remote = (await doc.get()).data();
    var changed = false;
    if (remote != null) {
      changed = await _mergeRows(remote);
      // Settings: the device that synced last wins; a device with
      // nothing of its own yet always takes them.
      final remoteAt = (remote['clientAt'] as num?)?.toInt() ?? 0;
      final mine = _prefs.getInt(_syncedAtKey) ?? 0;
      if (remoteAt > mine || (mine == 0 && await _localIsEmpty())) {
        changed = await _restorePrefs(remote) || changed;
      }
    }
    if (!await _localIsEmpty()) await _write(doc);
    return changed;
  }

  /// Kept for callers that only want to push (now a full merge).
  Future<void> upload(String uid) => sync(uid);

  Future<void> _write(DocumentReference<Map<String, dynamic>> doc) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    final prefs = <String, Object?>{};
    for (final k in _prefs.getKeys().where(_keepsPref)) {
      final v = _prefs.get(k);
      prefs[k] = v is List ? {'l': v.cast<String>()} : v;
    }
    Map<String, dynamic> noId(Map<String, dynamic> j) => {...j}..remove('id');
    await doc.set({
      'v': _version,
      'at': FieldValue.serverTimestamp(),
      'clientAt': now,
      'sessions': [for (final r in await _db.select(_db.focusSessions).get()) r.toJson()],
      'coins': [for (final r in await _db.select(_db.coinLedger).get()) noId(r.toJson())],
      'unlocks': [for (final r in await _db.select(_db.unlocks).get()) r.toJson()],
      'plants': [for (final r in await _db.select(_db.plants).get()) noId(r.toJson())],
      'prefs': prefs,
    });
    await _prefs.setInt(_syncedAtKey, now);
  }

  static List<Map<String, dynamic>> _rows(Map<String, dynamic> d, String k) =>
      [for (final r in (d[k] as List? ?? const [])) Map<String, dynamic>.from(r as Map)];

  static String _coinKey(Map<String, dynamic> j) =>
      '${j['delta']}|${j['reason']}|${j['refId']}|${j['createdAt']}';

  static String _plantKey(Map<String, dynamic> j) =>
      '${j['themeId']}|${j['levelId']}|${j['sessionId']}|${j['createdAt']}';

  /// How many of each key [rows] has.
  static Map<String, int> _count(Iterable<String> keys) {
    final m = <String, int>{};
    for (final k in keys) {
      m[k] = (m[k] ?? 0) + 1;
    }
    return m;
  }

  Future<bool> _mergeRows(Map<String, dynamic> d) async {
    final sessions = {for (final r in await _db.select(_db.focusSessions).get()) r.id};
    final unlocks = {for (final r in await _db.select(_db.unlocks).get()) r.itemId};
    final coins = _count([for (final r in await _db.select(_db.coinLedger).get()) _coinKey(r.toJson())]);
    final localPlants = await _db.select(_db.plants).get();
    final plants = _count([for (final r in localPlants) _plantKey(r.toJson())]);

    final newSessions = [
      for (final j in _rows(d, 'sessions'))
        if (!sessions.contains(j['id'])) FocusSession.fromJson(j),
    ];
    final newUnlocks = [
      for (final j in _rows(d, 'unlocks'))
        if (!unlocks.contains(j['itemId'])) Unlock.fromJson(j),
    ];
    // Rows from the cloud beyond the ones already here, by key.
    List<Map<String, dynamic>> extra(List<Map<String, dynamic>> remote, String Function(Map<String, dynamic>) key,
        Map<String, int> have) {
      final seen = <String, int>{};
      return [
        for (final j in remote)
          if ((seen[key(j)] = (seen[key(j)] ?? 0) + 1) > (have[key(j)] ?? 0)) j,
      ];
    }

    final newCoins = extra(_rows(d, 'coins'), _coinKey, coins);
    final newPlants = extra(_rows(d, 'plants'), _plantKey, plants);
    // A plant that wilted on another device is wilted here too.
    final wiltedThere = {
      for (final j in _rows(d, 'plants'))
        if (j['wilted'] == true) _plantKey(j),
    };
    final toWilt = [
      for (final p in localPlants)
        if (!p.wilted && wiltedThere.contains(_plantKey(p.toJson()))) p.id,
    ];
    if (newSessions.isEmpty && newUnlocks.isEmpty && newCoins.isEmpty && newPlants.isEmpty && toWilt.isEmpty) {
      return false;
    }
    await _db.transaction(() async {
      await _db.batch((b) {
        b.insertAll(_db.focusSessions, newSessions, mode: InsertMode.insertOrIgnore);
        b.insertAll(_db.unlocks, newUnlocks, mode: InsertMode.insertOrIgnore);
        b.insertAll(_db.coinLedger, [
          for (final j in newCoins)
            CoinLedgerCompanion.insert(
              delta: (j['delta'] as num).toInt(),
              reason: j['reason'] as String,
              refId: Value(j['refId'] as String?),
              createdAt: _date(j['createdAt']),
            ),
        ]);
        b.insertAll(_db.plants, [
          for (final j in newPlants)
            PlantsCompanion.insert(
              themeId: j['themeId'] as String,
              levelId: j['levelId'] as String,
              sessionId: j['sessionId'] as String,
              createdAt: _date(j['createdAt']),
              wilted: Value(j['wilted'] == true),
            ),
        ]);
        for (final id in toWilt) {
          b.update(_db.plants, const PlantsCompanion(wilted: Value(true)), where: (t) => t.id.equals(id));
        }
      });
    });
    return true;
  }

  /// Dates as drift's toJson writes them (ms since epoch).
  static DateTime _date(Object? v) => switch (v) {
    final int ms => DateTime.fromMillisecondsSinceEpoch(ms),
    final num ms => DateTime.fromMillisecondsSinceEpoch(ms.toInt()),
    final String s => DateTime.parse(s),
    _ => DateTime.now(),
  };

  Future<bool> _restorePrefs(Map<String, dynamic> d) async {
    final prefs = Map<String, dynamic>.from(d['prefs'] as Map? ?? const {});
    var changed = false;
    for (final e in prefs.entries) {
      if (!_keepsPref(e.key)) continue;
      final v = e.value;
      if (v is bool) {
        await _prefs.setBool(e.key, v);
      } else if (v is int) {
        await _prefs.setInt(e.key, v);
      } else if (v is double) {
        await _prefs.setDouble(e.key, v);
      } else if (v is String) {
        await _prefs.setString(e.key, v);
      } else if (v is Map && v['l'] is List) {
        await _prefs.setStringList(e.key, (v['l'] as List).cast<String>());
      } else {
        continue;
      }
      changed = true;
    }
    final remoteAt = (d['clientAt'] as num?)?.toInt();
    if (remoteAt != null) await _prefs.setInt(_syncedAtKey, remoteAt);
    return changed;
  }
}
