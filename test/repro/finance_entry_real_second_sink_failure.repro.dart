// PREPARED / UNRUN: evidence-only reproducer, not a proposed atomicity fix.
// Uses real encrypted host Hive and an unencrypted synthetic file SQLite DB.
// No provider, actual account, native keychain, Brain, network or production DB.
import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/write/finance_write_repository_impl.dart';
import 'package:lifeos/features/finance/data/models/finance_models.dart';
import 'package:lifeos/features/finance/data/repositories/finance_repository.dart';
import 'package:lifeos/features/finance/domain/finance_entry_service.dart';

const _boxNames = [
  FinanceRepository.entriesBoxName,
  FinanceRepository.assetsBoxName,
  FinanceRepository.snapshotsBoxName,
];
const _amount = 12.5;
const _category = 'Synthetic AD06 category';
const _note = 'Synthetic purchase';
final _date = DateTime(2000, 2, 3);

Map<String, dynamic> _clone(Map<dynamic, dynamic> value) =>
    jsonDecode(jsonEncode(value)) as Map<String, dynamic>;

final class _Attempt {
  const _Attempt(this.returnedId, this.error);
  final String? returnedId;
  final Object? error;
}

Future<_Attempt> _record(FinanceEntryService service) async {
  try {
    return _Attempt(
      await service.record(
        type: FinanceEntryType.expense,
        amount: _amount,
        category: _category,
        note: _note,
        date: _date,
      ),
      null,
    );
  } catch (error) {
    // Capture the real error, then reach the persistent-state oracle. An early
    // throwsA assertion alone would miss the already committed Hive record.
    return _Attempt(null, error);
  }
}

FinanceEntryService _service(FinanceRepository hive, AppDatabase database) {
  final drift = FinanceWriteRepositoryImpl(database);
  return FinanceEntryService((entry) async {
    await hive.addEntry(entry);
  }, drift.insertTransaction);
}

bool _isRealClosedExecutorError(Object? error) =>
    error is StateError &&
    error.message.toString().startsWith(
      "Can't re-open a database after closing it.",
    );

Map<String, Object?> _businessFields(Map<dynamic, dynamic> raw) => {
  'date': raw['date'],
  'type': raw['type'],
  'amount': raw['amount'],
  'category': raw['category'],
  'targetAssetId': raw['targetAssetId'],
  'note': raw['note'],
};

Map<String, Object?> _expectedBusinessFields() => {
  'date': _date.toIso8601String(),
  'type': FinanceEntryType.expense,
  'amount': _amount,
  'category': _category,
  'targetAssetId': null,
  'note': _note,
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  Directory? fixture;
  late File sqliteFile;
  late Map<String, dynamic> before;
  final connections = <AppDatabase>[];
  final cipher = HiveAesCipher(List<int>.generate(32, (index) => index + 1));

  AppDatabase openDatabase() {
    final database = AppDatabase.forTesting(NativeDatabase(sqliteFile));
    connections.add(database);
    return database;
  }

  Future<Map<String, dynamic>> reopenHiveRaw() async {
    await Hive.close();
    final result = <String, dynamic>{};
    for (final name in _boxNames) {
      final box = await EncryptedBoxOpener.open<Map>(name);
      result[name] = _clone(box.toMap());
    }
    final registry = Hive.box<dynamic>('box_cipher_registry');
    expect(
      {for (final name in _boxNames) name: registry.get(name)},
      {for (final name in _boxNames) name: true},
    );
    return result;
  }

  Future<List<Map<String, Object?>>> readDriftRows(AppDatabase database) async {
    final rows = await database.select(database.financeTransactions).get();
    return [
      for (final row in rows)
        {
          'id': row.id,
          'date': row.date,
          'type': row.type,
          'amount': row.amount,
          'category': row.category,
          'note': row.note,
          'deletedAt': row.deletedAt,
        },
    ];
  }

  setUp(() async {
    connections.clear();
    fixture = null;
    // Use the normal test environment; create and delete only our own child.
    final owned = await Directory.systemTemp.createTemp(
      'lifeos_ad06_real_sinks_',
    );
    fixture = owned;
    sqliteFile = File('${owned.path}/synthetic-finance.sqlite');
    final hiveDirectory = await Directory('${owned.path}/hive').create();
    Hive.init(hiveDirectory.path);
    ScopeService.setCurrentUserId('synthetic-AD06-owner');
    EncryptedBoxOpener.debugCipherProvider = () async => cipher;
    await EncryptedBoxOpener.registerExternallyEncrypted(_boxNames);
    for (final name in _boxNames) {
      await Hive.openBox<Map>(
        name,
        encryptionCipher: cipher,
        crashRecovery: false,
      );
    }
    final seedDate = DateTime(2000, 1, 2);
    final seed = DailyFinanceEntry(
      id: 'synthetic-seed-entry',
      date: seedDate,
      type: FinanceEntryType.income,
      amount: 1.25,
      category: 'Synthetic seed category',
      note: 'Preserve this pre-existing Hive-only sentinel',
      createdAt: seedDate,
    );
    final asset = PortfolioAsset(
      id: 'synthetic-seed-asset',
      name: 'Synthetic seed asset',
      type: AssetType.cash,
      currentValue: 3.75,
      lastUpdated: seedDate,
    );
    final snapshot = PortfolioSnapshot(date: seedDate, totalValue: 3.75);
    await Hive.box<Map>(
      FinanceRepository.entriesBoxName,
    ).put(seed.id, seed.toJson());
    await Hive.box<Map>(
      FinanceRepository.assetsBoxName,
    ).put(asset.id, asset.toJson());
    await Hive.box<Map>(
      FinanceRepository.snapshotsBoxName,
    ).put(seedDate.toIso8601String(), snapshot.toJson());
    for (final name in _boxNames) {
      await Hive.box<Map>(name).flush();
    }
    before = await reopenHiveRaw();
    await Hive.close();
  });

  tearDown(() async {
    try {
      for (final database in connections.reversed) {
        await database.close();
      }
    } finally {
      await Hive.close();
      EncryptedBoxOpener.debugCipherProvider = null;
      ScopeService.setCurrentUserId(null);
      final owned = fixture;
      if (owned != null && await owned.exists()) {
        await owned.delete(recursive: true);
      }
    }
  });

  test(
    'evidence: a closed real Drift DB leaves a committed Hive record and a normal retry creates a second UUID',
    () async {
      final closedDatabase = openDatabase();
      expect(await readDriftRows(closedDatabase), isEmpty);
      expect(await sqliteFile.exists(), isTrue);
      await closedDatabase.close();

      // No fake failure callback or held barrier: this real repository still
      // owns the physically closed executor used by insertTransaction.
      final first = await _record(
        _service(FinanceRepository(), closedDatabase),
      );
      final firstHive = await reopenHiveRaw();
      final reopenedDatabase = openDatabase();
      final firstDrift = await readDriftRows(reopenedDatabase);
      final firstEntries = firstHive[FinanceRepository.entriesBoxName] as Map;
      final seedEntries = before[FinanceRepository.entriesBoxName] as Map;
      final firstNewIds = firstEntries.keys.toSet().difference(
        seedEntries.keys.toSet(),
      );

      // Composite evidence oracle: verify the actual closed-executor error AND
      // the surviving first sink, without stopping before the disk readback.
      expect(
        {
          'typedClosedDatabaseError': _isRealClosedExecutorError(first.error),
          'returnedId': first.returnedId,
          'newHiveCount': firstNewIds.length,
          'driftRows': firstDrift,
          'seed': firstEntries['synthetic-seed-entry'],
          'assets': firstHive[FinanceRepository.assetsBoxName],
          'snapshots': firstHive[FinanceRepository.snapshotsBoxName],
        },
        {
          'typedClosedDatabaseError': true,
          'returnedId': null,
          'newHiveCount': 1,
          'driftRows': <Map<String, Object?>>[],
          'seed': seedEntries['synthetic-seed-entry'],
          'assets': before[FinanceRepository.assetsBoxName],
          'snapshots': before[FinanceRepository.snapshotsBoxName],
        },
      );
      final firstId = firstNewIds.single as String;
      final firstRaw = _clone(firstEntries[firstId] as Map);
      expect(_businessFields(firstRaw), _expectedBusinessFields());
      expect(firstRaw['id'], firstId);
      expect(DateTime.tryParse(firstRaw['createdAt'] as String), isNotNull);

      // The ordinary public API exposes no caller-owned operation ID. The
      // caller receives no failed-attempt ID and invokes record again unchanged.
      final retry = await _record(
        _service(FinanceRepository(), reopenedDatabase),
      );
      await reopenedDatabase.close();
      final finalHive = await reopenHiveRaw();
      final finalDatabase = openDatabase();
      final finalDrift = await readDriftRows(finalDatabase);
      final finalEntries = finalHive[FinanceRepository.entriesBoxName] as Map;
      final finalNewIds = finalEntries.keys.toSet().difference(
        seedEntries.keys.toSet(),
      );
      expect(
        {
          'retryError': retry.error,
          'retryReturnedAnId': retry.returnedId != null,
          'distinctNewHiveIds': finalNewIds.length,
          'originalFailedRowUnchanged': finalEntries[firstId],
          'seed': finalEntries['synthetic-seed-entry'],
          'assets': finalHive[FinanceRepository.assetsBoxName],
          'snapshots': finalHive[FinanceRepository.snapshotsBoxName],
        },
        {
          'retryError': null,
          'retryReturnedAnId': true,
          'distinctNewHiveIds': 2,
          'originalFailedRowUnchanged': firstRaw,
          'seed': seedEntries['synthetic-seed-entry'],
          'assets': before[FinanceRepository.assetsBoxName],
          'snapshots': before[FinanceRepository.snapshotsBoxName],
        },
      );
      final retryId = retry.returnedId!;
      expect(retryId, isNot(firstId));
      expect(finalNewIds, {firstId, retryId});
      expect(
        _businessFields(finalEntries[retryId] as Map),
        _expectedBusinessFields(),
      );
      expect(finalDrift, [
        {
          'id': retryId,
          'date': '2000-02-03',
          'type': FinanceEntryType.expense,
          'amount': _amount,
          'category': _category,
          'note': _note,
          'deletedAt': null,
        },
      ]);
    },
  );

  test(
    'control: two intentional same-value records retain separate IDs in both real stores after reopen',
    () async {
      final database = openDatabase();
      expect(await readDriftRows(database), isEmpty);
      final service = _service(FinanceRepository(), database);
      final first = await _record(service);
      final second = await _record(service);
      await database.close();
      final hive = await reopenHiveRaw();
      final reopenedDatabase = openDatabase();
      final drift = await readDriftRows(reopenedDatabase);
      final entries = hive[FinanceRepository.entriesBoxName] as Map;
      final seedEntries = before[FinanceRepository.entriesBoxName] as Map;
      final newIds = entries.keys.toSet().difference(seedEntries.keys.toSet());
      expect(
        {
          'firstError': first.error,
          'secondError': second.error,
          'bothReturnedIds':
              first.returnedId != null && second.returnedId != null,
          'newHiveCount': newIds.length,
          'driftCount': drift.length,
          'seed': entries['synthetic-seed-entry'],
          'assets': hive[FinanceRepository.assetsBoxName],
          'snapshots': hive[FinanceRepository.snapshotsBoxName],
        },
        {
          'firstError': null,
          'secondError': null,
          'bothReturnedIds': true,
          'newHiveCount': 2,
          'driftCount': 2,
          'seed': seedEntries['synthetic-seed-entry'],
          'assets': before[FinanceRepository.assetsBoxName],
          'snapshots': before[FinanceRepository.snapshotsBoxName],
        },
      );
      final ids = {first.returnedId!, second.returnedId!};
      expect(ids.length, 2);
      expect(newIds, ids);
      expect(drift.map((row) => row['id']).toSet(), ids);
      for (final id in ids) {
        expect(_businessFields(entries[id] as Map), _expectedBusinessFields());
        final row = drift.singleWhere((row) => row['id'] == id);
        expect(row, {
          'id': id,
          'date': '2000-02-03',
          'type': FinanceEntryType.expense,
          'amount': _amount,
          'category': _category,
          'note': _note,
          'deletedAt': null,
        });
      }
    },
  );
}
