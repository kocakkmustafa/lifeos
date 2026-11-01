import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/features/finance/data/models/finance_models.dart';
import 'package:lifeos/features/finance/data/repositories/finance_repository.dart';
import 'package:lifeos/features/finance/domain/finance_entry_service.dart';
import 'package:lifeos/features/finance/domain/finance_owner_scope.dart';

// PREPARED/UNRUN: real host encrypted Hive files; no native device/account/SQL.
// The only wait gate is the existing cipher-provider seam, never put/delete.
enum _Mutation {
  addEntry,
  deleteEntry,
  saveAsset,
  increaseAssetValue,
  saveSnapshot,
  ensureYesterdaySnapshot,
}

enum _Transition { toB, signOut, aba }

const _ownerA = 'synthetic-prewrite-A';
const _ownerB = 'synthetic-prewrite-B';
const _boxNames = [
  FinanceRepository.entriesBoxName,
  FinanceRepository.assetsBoxName,
  FinanceRepository.snapshotsBoxName,
];

String _dayKey(DateTime date) =>
    DateTime(date.year, date.month, date.day).toIso8601String();

// A/1: the seed rows are owner A's own records (envelope in the same row,
// owner-qualified snapshot key); the same-owner mutators act on them.
final _refA = FinanceOwnerRefs.forScope(_ownerA);
String _snapKey(DateTime date) =>
    FinanceOwnerEnvelope.qualifiedKey(_refA, _dayKey(date));
Map<String, dynamic> _own(Map<String, dynamic> row, [String? ref]) => {
  ...row,
  FinanceOwnerEnvelope.key: ref ?? _refA,
};

Map<String, dynamic> _clone(Map<dynamic, dynamic> value) =>
    jsonDecode(jsonEncode(value)) as Map<String, dynamic>;

final class _Outcome {
  const _Outcome.success() : error = null;
  const _Outcome.failure(this.error);
  final Object? error;
}

final class _CipherGate {
  _CipherGate(this.cipher);
  final HiveAesCipher cipher;
  final entered = Completer<void>();
  final release = Completer<void>();
  int calls = 0;

  Future<HiveAesCipher?> provide() async {
    calls++;
    if (calls == 1) {
      entered.complete();
      await release.future;
    }
    return cipher;
  }

  void unblock() {
    if (!release.isCompleted) release.complete();
  }
}

// The Hive delegate reaches the actual FinanceRepository.addEntry. The second
// callback only records invocation/data; it is not a real Drift or SQL sink.
final class _ServiceBoundary {
  _ServiceBoundary(this.repository);
  final FinanceRepository repository;
  DailyFinanceEntry? submittedEntry;
  String? returnedId;
  final driftRows = <Map<String, Object?>>[];

  Future<void> record({String note = 'Synthetic service entry'}) async {
    final service = FinanceEntryService(
      (entry) async {
        submittedEntry = entry;
        await repository.addEntry(entry);
      },
      (tx) async {
        driftRows.add({
          'id': tx.id,
          'date': tx.date,
          'type': tx.type,
          'amount': tx.amount,
          'category': tx.category,
          'note': tx.note,
        });
      },
    );
    returnedId = await service.record(
      type: FinanceEntryType.expense,
      amount: 12.5,
      category: 'Synthetic category',
      note: note,
      date: DateTime(2000, 2, 3),
    );
  }
}

Future<void> _mutate(
  _Mutation mutation,
  FinanceRepository repo,
  _ServiceBoundary boundary,
) async {
  switch (mutation) {
    case _Mutation.addEntry:
      await boundary.record();
      return;
    case _Mutation.deleteEntry:
      await repo.deleteEntry('seed-entry');
      return;
    case _Mutation.saveAsset:
      await repo.saveAsset(
        PortfolioAsset(
          id: 'new-asset',
          name: 'Synthetic new asset',
          type: AssetType.gold,
          currentValue: 25.5,
          lastUpdated: DateTime(2000, 2, 2),
        ),
      );
      return;
    case _Mutation.increaseAssetValue:
      await repo.increaseAssetValue('seed-asset', 2.75);
      return;
    case _Mutation.saveSnapshot:
      await repo.saveSnapshot(
        PortfolioSnapshot(date: DateTime(2000, 2, 2), totalValue: 77.75),
      );
      return;
    case _Mutation.ensureYesterdaySnapshot:
      await repo.ensureYesterdaySnapshot();
      return;
  }
}

void _transition(_Transition transition) {
  switch (transition) {
    case _Transition.toB:
      ScopeService.setCurrentUserId(_ownerB);
      return;
    case _Transition.signOut:
      ScopeService.setCurrentUserId(null);
      return;
    case _Transition.aba:
      ScopeService.setCurrentUserId(_ownerB);
      ScopeService.setCurrentUserId(_ownerA);
      return;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory fixture;
  late Map<String, dynamic> before;
  final cipher = HiveAesCipher(List<int>.generate(32, (i) => i + 1));
  final gates = <_CipherGate>[];
  final observed = <Future<_Outcome>>[];

  Future<_Outcome> observe(Future<void> operation) {
    // Attach both terminal handlers synchronously, before any transition.
    final result = operation.then<_Outcome>(
      (_) => const _Outcome.success(),
      onError: (Object error, StackTrace stack) => _Outcome.failure(error),
    );
    observed.add(result);
    return result;
  }

  _CipherGate holdFirstCipher() {
    for (final name in _boxNames) {
      expect(Hive.isBoxOpen(name), isFalse, reason: name);
    }
    final gate = _CipherGate(cipher);
    gates.add(gate);
    EncryptedBoxOpener.debugCipherProvider = gate.provide;
    return gate;
  }

  Future<Map<String, dynamic>> closeAndReadRaw() async {
    await Hive.close();
    EncryptedBoxOpener.debugCipherProvider = () async => cipher;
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
    await Hive.close();
    return result;
  }

  setUp(() async {
    gates.clear();
    observed.clear();
    fixture = await Directory.systemTemp.createTemp('lifeos_finance_prewrite_');
    final hiveDirectory = await Directory('${fixture.path}/hive').create();
    Hive.init(hiveDirectory.path);
    EncryptedBoxOpener.debugCipherProvider = () async => cipher;
    ScopeService.setCurrentUserId(_ownerA);
    // Predeclare the real encrypted format; no plaintext migration/fallback is
    // used to manufacture the awaited opening boundary.
    await EncryptedBoxOpener.registerExternallyEncrypted(_boxNames);
    for (final name in _boxNames) {
      await Hive.openBox<Map>(
        name,
        encryptionCipher: cipher,
        crashRecovery: false,
      );
    }
    final seedDate = DateTime(2000, 1, 2);
    expect(
      _dayKey(seedDate),
      isNot(_dayKey(DateTime.now().subtract(const Duration(days: 1)))),
    );
    final entry = DailyFinanceEntry(
      id: 'seed-entry',
      date: seedDate,
      type: FinanceEntryType.income,
      amount: 11.25,
      category: 'Synthetic seed category',
      note: 'Synthetic seed entry',
      createdAt: DateTime(2000, 1, 2, 3),
    );
    final asset = PortfolioAsset(
      id: 'seed-asset',
      name: 'Synthetic seed asset',
      type: AssetType.cash,
      currentValue: 11.25,
      lastUpdated: seedDate,
    );
    final snapshot = PortfolioSnapshot(date: seedDate, totalValue: 11.25);
    await Hive.box<Map>(
      FinanceRepository.entriesBoxName,
    ).put(entry.id, _own(entry.toJson()));
    await Hive.box<Map>(
      FinanceRepository.assetsBoxName,
    ).put(asset.id, _own(asset.toJson()));
    await Hive.box<Map>(
      FinanceRepository.snapshotsBoxName,
    ).put(_snapKey(seedDate), _own(snapshot.toJson()));
    for (final name in _boxNames) {
      await Hive.box<Map>(name).flush();
    }
    before = await closeAndReadRaw();
  });

  tearDown(() async {
    // Always release every completer, even if an earlier expectation failed.
    for (final gate in gates) {
      gate.unblock();
    }
    try {
      await Future.wait(observed).timeout(const Duration(seconds: 30));
    } finally {
      EncryptedBoxOpener.debugCipherProvider = null;
      ScopeService.setCurrentUserId(null);
      await Hive.close();
      if (await fixture.exists()) await fixture.delete(recursive: true);
    }
  });

  for (final mutation in _Mutation.values) {
    for (final transition in _Transition.values) {
      test(
        '${mutation.name} ${transition.name}: stale key-await cancels without persistent mutation',
        () async {
          final repo = FinanceRepository();
          final boundary = _ServiceBoundary(repo);
          final gate = holdFirstCipher();
          final operation = observe(_mutate(mutation, repo, boundary));
          await gate.entered.future.timeout(const Duration(seconds: 10));
          _transition(transition);
          gate.unblock();
          final outcome = await operation.timeout(const Duration(seconds: 30));
          final after = await closeAndReadRaw();
          // Old code may throw cancellation AFTER its put/delete. The raw data
          // comparison must be evaluated together with the error, after reopen.
          expect(
            {
              'cancelled': outcome.error is BackupOperationCancelled,
              'threeRawBoxes': after,
              'driftBoundaryCalls': boundary.driftRows.length,
            },
            {
              'cancelled': true,
              'threeRawBoxes': before,
              'driftBoundaryCalls': 0,
            },
          );
        },
      );
    }
  }

  test(
    'same owner six mutators persist exact IDs and fields after encrypted close/reopen',
    () async {
      final repo = FinanceRepository();
      final boundary = _ServiceBoundary(repo);
      await boundary.record();
      final added = boundary.submittedEntry!;
      expect(boundary.returnedId, added.id);
      expect(added.amount, 12.5);
      expect(added.type, FinanceEntryType.expense);
      expect(boundary.driftRows, [
        {
          'id': added.id,
          'date': '2000-02-03',
          'type': FinanceEntryType.expense,
          'amount': 12.5,
          'category': 'Synthetic category',
          'note': 'Synthetic service entry',
        },
      ]);
      await repo.deleteEntry('seed-entry');
      final newAsset = PortfolioAsset(
        id: 'new-asset',
        name: 'Synthetic new asset',
        type: AssetType.gold,
        currentValue: 25.5,
        lastUpdated: DateTime(2000, 2, 2),
      );
      await repo.saveAsset(newAsset);
      final increaseStart = DateTime.now();
      await repo.increaseAssetValue('seed-asset', 2.75);
      final increaseEnd = DateTime.now();
      final saved = PortfolioSnapshot(
        date: DateTime(2000, 2, 2),
        totalValue: 77.75,
      );
      await repo.saveSnapshot(saved);
      final yesterdayStart = _dayKey(
        DateTime.now().subtract(const Duration(days: 1)),
      );
      await repo.ensureYesterdaySnapshot();
      final yesterdayEnd = _dayKey(
        DateTime.now().subtract(const Duration(days: 1)),
      );
      String qualified(String day) =>
          FinanceOwnerEnvelope.qualifiedKey(_refA, day);
      final after = await closeAndReadRaw();
      expect(after[FinanceRepository.entriesBoxName], {
        added.id: _own(added.toJson()),
      });
      final assets = after[FinanceRepository.assetsBoxName] as Map;
      expect(assets.keys.toSet(), {'seed-asset', 'new-asset'});
      expect(assets['new-asset'], _own(newAsset.toJson()));
      final updatedSeed = Map<String, dynamic>.from(
        assets['seed-asset'] as Map,
      );
      final updatedAt = DateTime.parse(
        updatedSeed.remove('lastUpdated') as String,
      );
      expect(updatedSeed.remove(FinanceOwnerEnvelope.key), _refA);
      expect(updatedSeed, {
        'id': 'seed-asset',
        'name': 'Synthetic seed asset',
        'type': AssetType.cash,
        'currentValue': 14.0,
      });
      expect(updatedAt.isBefore(increaseStart), isFalse);
      expect(updatedAt.isAfter(increaseEnd), isFalse);
      final snapshots = after[FinanceRepository.snapshotsBoxName] as Map;
      expect(snapshots.length, 3);
      final seedKey = _snapKey(DateTime(2000, 1, 2));
      final savedKey = _snapKey(saved.date);
      expect(
        snapshots[seedKey],
        (before[FinanceRepository.snapshotsBoxName] as Map)[seedKey],
      );
      expect(snapshots[savedKey], _own(saved.toJson()));
      final yesterdayKey =
          snapshots.keys.singleWhere((key) => key != seedKey && key != savedKey)
              as String;
      expect({
        qualified(yesterdayStart),
        qualified(yesterdayEnd),
      }, contains(yesterdayKey));
      final yesterdayRow = Map<String, dynamic>.from(
        snapshots[yesterdayKey] as Map,
      );
      expect({yesterdayStart, yesterdayEnd}, contains(yesterdayRow['date']));
      expect(yesterdayRow, {
        'date': yesterdayRow['date'],
        'totalValue': 39.5,
        FinanceOwnerEnvelope.key: _refA,
      });
    },
  );

  test(
    'cancelled A cold-open leaves data unchanged and same repo accepts a new B operation',
    () async {
      final repo = FinanceRepository();
      final gate = holdFirstCipher();
      final opening = observe(repo.ensureBoxOpen());
      await gate.entered.future.timeout(const Duration(seconds: 10));
      ScopeService.setCurrentUserId(_ownerB);
      gate.unblock();
      final outcome = await opening.timeout(const Duration(seconds: 30));
      // Keep the same repo's open handles for the subsequent B operation.
      final openRaw = <String, dynamic>{
        for (final name in _boxNames) name: _clone(Hive.box<Map>(name).toMap()),
      };
      expect(
        {
          'cancelled': outcome.error is BackupOperationCancelled,
          'data': openRaw,
        },
        {'cancelled': true, 'data': before},
      );
      final boundary = _ServiceBoundary(repo);
      await boundary.record(note: 'Synthetic new B operation');
      final added = boundary.submittedEntry!;
      expect(boundary.returnedId, added.id);
      expect(boundary.driftRows.single['id'], added.id);
      expect(boundary.driftRows.single['amount'], 12.5);
      final after = await closeAndReadRaw();
      final expected = _clone(before);
      (expected[FinanceRepository.entriesBoxName] as Map)[added.id] = _own(
        added.toJson(),
        FinanceOwnerRefs.forScope(_ownerB),
      );
      expect(after, expected);
      expect(added.note, 'Synthetic new B operation');
      expect(added.type, FinanceEntryType.expense);
      expect(added.amount, 12.5);
    },
  );
}
