import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:drift/drift.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../data/app_database.dart';

/// Keeps a copy of a signed-in user's progress in Firestore, so a new or
/// reset phone gets it back. One document: users/{uid}/backup/latest.
class CloudBackup {
  CloudBackup(this._db, this._prefs, {FirebaseFirestore? firestore})
      : _fs = firestore ?? FirebaseFirestore.instance;

  final AppDatabase _db;
  final SharedPreferences _prefs;
  final FirebaseFirestore _fs;

  static const _version = 1;

  DocumentReference<Map<String, dynamic>> _doc(String uid) =>
      _fs.collection('users').doc(uid).collection('backup').doc('latest');

  /// Social state and the running timer belong to this phone only.
  static bool _keepsPref(String k) => !k.startsWith('social.') && k != 'timer.active';

  Future<bool> _localIsEmpty() async =>
      (await _db.select(_db.focusSessions).get()).isEmpty &&
      (await _db.select(_db.coinLedger).get()).isEmpty;

  /// Restores when this phone has nothing yet and a backup exists,
  /// otherwise uploads. Returns true when progress was restored.
  Future<bool> sync(String uid) async {
    if (await _localIsEmpty()) {
      final snap = await _doc(uid).get();
      final data = snap.data();
      if (data != null) {
        await _restore(data);
        return true;
      }
      return false;
    }
    await upload(uid);
    return false;
  }

  Future<void> upload(String uid) async {
    if (await _localIsEmpty()) return;
    final prefs = <String, Object?>{};
    for (final k in _prefs.getKeys().where(_keepsPref)) {
      final v = _prefs.get(k);
      prefs[k] = v is List ? {'l': v.cast<String>()} : v;
    }
    await _doc(uid).set({
      'v': _version,
      'at': FieldValue.serverTimestamp(),
      'sessions': [for (final r in await _db.select(_db.focusSessions).get()) r.toJson()],
      'coins': [for (final r in await _db.select(_db.coinLedger).get()) r.toJson()],
      'unlocks': [for (final r in await _db.select(_db.unlocks).get()) r.toJson()],
      'plants': [for (final r in await _db.select(_db.plants).get()) r.toJson()],
      'prefs': prefs,
    });
  }

  Future<void> _restore(Map<String, dynamic> d) async {
    List<Map<String, dynamic>> rows(String k) =>
        [for (final r in (d[k] as List? ?? const [])) Map<String, dynamic>.from(r as Map)];
    await _db.transaction(() async {
      await _db.batch((b) {
        b.insertAll(_db.focusSessions, rows('sessions').map(FocusSession.fromJson),
            mode: InsertMode.insertOrReplace);
        b.insertAll(_db.coinLedger, rows('coins').map(CoinLedgerData.fromJson),
            mode: InsertMode.insertOrReplace);
        b.insertAll(_db.unlocks, rows('unlocks').map(Unlock.fromJson),
            mode: InsertMode.insertOrReplace);
        b.insertAll(_db.plants, rows('plants').map(Plant.fromJson),
            mode: InsertMode.insertOrReplace);
      });
    });
    final prefs = Map<String, dynamic>.from(d['prefs'] as Map? ?? const {});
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
      }
    }
  }
}
