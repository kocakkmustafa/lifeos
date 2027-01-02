import 'package:drift/drift.dart';
import 'package:hive_ce/hive.dart';

import 'package:lifeos/core/database/finance_rollback_point.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/features/finance/data/finance_bridge_journal.dart';
import 'package:lifeos/features/finance/data/finance_prefs_store.dart';
import 'package:lifeos/features/finance/data/repositories/finance_repository.dart';
import 'package:lifeos/features/finance/domain/finance_owner_scope.dart';

/// Thrown when an owner's finance rows survived a purge pass.
final class FinanceOwnerPurgeIncomplete implements Exception {
  const FinanceOwnerPurgeIncomplete(this.store);
  final String store;
  @override
  String toString() => 'FinanceOwnerPurgeIncomplete($store)';
}

/// lifeos-02 account-only purge for finance: hard-deletes exactly ONE finance
/// owner's records in every finance store and nothing else. The shared SQLite
/// file and its key, other accounts, the guest area and the unclaimed legacy
/// archive are left byte-for-byte (verified by the account purge tests).
///
/// [ownerRef] is an explicit, already-authorized target (the deleted
/// account), never derived from the current scope inside this class, so a
/// retry after sign-out still targets the same owner and nobody else.
final class FinanceOwnerPurge {
  FinanceOwnerPurge(this._db);

  final AppDatabase _db;

  static const _rowBoxes = [
    FinanceRepository.entriesBoxName,
    FinanceRepository.assetsBoxName,
    'finance_rules',
    FinanceBridgeJournal.boxName,
  ];
  static const _keyedBoxes = [
    FinanceRepository.snapshotsBoxName,
    financePrefsBoxName,
  ];

  Future<int> purge(String ownerRef) async {
    if (ownerRef.isEmpty || ownerRef == FinanceOwnerRefs.unclaimed) {
      // The archive has no owner to erase it on behalf of.
      throw ArgumentError.value(ownerRef, 'ownerRef');
    }
    var deleted = 0;
    await _db.transaction(() async {
      for (final table in [
        ...financeRollbackTables,
        // LIFE-P0-03: onaylı aday kayıtlar (fatura/dekont tutarı, ham metin) da
        // hesabın kişisel verisidir; aynı işlemde silinir ve doğrulanır.
        'capture_candidates',
        // LIFE-UX-05d: onaylanmamış taslaklar (ham metin, tutar) de öyle.
        'pending_capture_drafts',
      ]) {
        deleted += await _deleteRows(table, ownerRef);
      }
    });
    for (final name in _rowBoxes) {
      final box = await _openMap(name);
      final keys = [
        for (final key in box.keys)
          if (FinanceOwnerEnvelope.owns(box.get(key) ?? const {}, ownerRef))
            key,
      ];
      deleted += await _deleteAndCompact(box, keys, name);
      if (box.values.any((row) => FinanceOwnerEnvelope.owns(row, ownerRef))) {
        throw FinanceOwnerPurgeIncomplete(name);
      }
    }
    final prefix = FinanceOwnerEnvelope.qualifiedKey(ownerRef, '');
    for (final name in _keyedBoxes) {
      final box = name == financePrefsBoxName
          ? await _openDynamic(name)
          : await _openMap(name);
      final keys = [
        for (final key in box.keys)
          if (key.toString().startsWith(prefix)) key,
      ];
      deleted += await _deleteAndCompact(box, keys, name);
      if (box.keys.any((key) => key.toString().startsWith(prefix))) {
        throw FinanceOwnerPurgeIncomplete(name);
      }
    }
    return deleted;
  }

  /// Deletes the money records that carry no owner (written before the owner
  /// was noted), in the finance tables and boxes. Records of any named owner
  /// stay, and so does one whose owner cannot be told. Only the caller knows
  /// that nobody but the guest ever used this phone; without that proof it
  /// must not ask. Safe to repeat. Told sentences always name an owner and are
  /// not looked at.
  Future<int> purgeUnowned() async {
    var deleted = 0;
    await _db.transaction(() async {
      for (final table in financeRollbackTables) {
        deleted += await _deleteRows(table, FinanceOwnerRefs.unclaimed);
      }
    });
    for (final name in [..._rowBoxes, ..._keyedBoxes]) {
      if (!await _exists(name)) continue;
      final box = await _openAny(name);
      bool unowned(dynamic key) =>
          !'$key'.startsWith('o:') &&
          switch (box.get(key)) {
            final Map<dynamic, dynamic> row => const {
              null,
              FinanceOwnerRefs.unclaimed,
            }.contains(row[FinanceOwnerEnvelope.key]),
            _ => true,
          };
      deleted += await _deleteAndCompact(
        box,
        box.keys.where(unowned).toList(),
        name,
      );
      if (box.keys.any(unowned)) throw FinanceOwnerPurgeIncomplete(name);
    }
    return deleted;
  }

  /// Deletes the rows of [ownerRef] and reads back that none is left.
  Future<int> _deleteRows(String table, String ownerRef) async {
    final deleted = await _db.customUpdate(
      'DELETE FROM "$table" WHERE owner_ref = ?',
      variables: [Variable.withString(ownerRef)],
      updateKind: UpdateKind.delete,
    );
    final left = await _db
        .customSelect(
          'SELECT COUNT(*) AS n FROM "$table" WHERE owner_ref = ?',
          variables: [Variable.withString(ownerRef)],
        )
        .getSingle();
    if (left.read<int>('n') != 0) throw FinanceOwnerPurgeIncomplete(table);
    return deleted;
  }

  /// Does a finance box hold a row of another named owner? Rows without an
  /// owner (the unclaimed archive) do not count. A box that is on the disk and
  /// does not open throws: the caller takes that for "yes". One that is not
  /// there is not created. A choice made as a guest and the day total the app
  /// notes by itself are no records: whoever began without an account and then
  /// made one is not two people. What a guest owns and enters stands in the
  /// row boxes and counts there.
  static Future<bool> boxesHoldOthers(String ownerRef) async {
    for (final name in _rowBoxes) {
      if (!await _exists(name)) continue;
      final box = await _openMap(name);
      for (final row in box.values) {
        final owner = row[FinanceOwnerEnvelope.key];
        if (owner is String && owner.isNotEmpty && owner != ownerRef) {
          return true;
        }
      }
    }
    final own = FinanceOwnerEnvelope.qualifiedKey(ownerRef, '');
    final guest = FinanceOwnerEnvelope.qualifiedKey(FinanceOwnerRefs.guest, '');
    for (final name in _keyedBoxes) {
      if (!await _exists(name)) continue;
      final box = name == financePrefsBoxName
          ? await _openDynamic(name)
          : await _openMap(name);
      if (box.keys.any(
        (k) =>
            '$k'.startsWith('o:') &&
            !'$k'.startsWith(own) &&
            !'$k'.startsWith(guest),
      )) {
        return true;
      }
    }
    return false;
  }

  /// Is every record of the finance boxes one of [ownerRef] or one without an
  /// owner? An owner written in a form this version does not know is neither.
  static Future<bool> boxesNameOnly(String ownerRef) async {
    final own = FinanceOwnerEnvelope.qualifiedKey(ownerRef, '');
    for (final name in [..._rowBoxes, ..._keyedBoxes]) {
      if (!await _exists(name)) continue;
      final box = await _openAny(name);
      for (final MapEntry(:key, value: row) in box.toMap().entries) {
        if ('$key'.startsWith('o:') && !'$key'.startsWith(own)) return false;
        if (row is Map &&
            !{
              null,
              FinanceOwnerRefs.unclaimed,
              ownerRef,
            }.contains(row[FinanceOwnerEnvelope.key])) {
          return false;
        }
      }
    }
    return true;
  }

  static Future<int> _deleteAndCompact(
    Box<dynamic> box,
    List<dynamic> keys,
    String name,
  ) async {
    if (keys.isEmpty) return 0;
    await box.deleteAll(keys);
    await box.flush();
    // Hive files are append-only logs: compact so the erased rows' bytes do
    // not remain readable in the file after deletion.
    await box.compact();
    return keys.length;
  }

  /// The staging file of the encrypted opener holds records too.
  static Future<bool> _exists(String name) async =>
      Hive.isBoxOpen(name) ||
      await Hive.boxExists(name) ||
      await Hive.boxExists('${name}__enc');

  static Future<Box<dynamic>> _openAny(String name) =>
      name == financePrefsBoxName ? _openDynamic(name) : _openMap(name);

  static Future<Box<Map>> _openMap(String name) async => Hive.isBoxOpen(name)
      ? Hive.box<Map>(name)
      : await EncryptedBoxOpener.open<Map>(name);

  static Future<Box<dynamic>> _openDynamic(String name) async =>
      Hive.isBoxOpen(name)
      ? Hive.box<dynamic>(name)
      : await EncryptedBoxOpener.open<dynamic>(name);
}
