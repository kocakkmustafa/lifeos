// L2-225 — which money records FinanceOwnerPurge.purgeUnowned takes: those that
// carry no owner, and only those. Invented data only.
import 'dart:io';

import 'package:drift/drift.dart' show Variable;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/features/finance/data/finance_bridge_journal.dart';
import 'package:lifeos/features/finance/data/finance_owner_purge.dart';
import 'package:lifeos/features/finance/data/finance_prefs_store.dart';
import 'package:lifeos/features/finance/data/repositories/finance_repository.dart';
import 'package:lifeos/features/finance/domain/finance_owner_scope.dart';

const _rowBoxes = [
  FinanceRepository.entriesBoxName,
  FinanceRepository.assetsBoxName,
  'finance_rules',
  FinanceBridgeJournal.boxName,
];

void main() {
  final cipher = HiveAesCipher(List.generate(32, (i) => (i * 7 + 5) % 256));
  late Directory dir;
  late AppDatabase db;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('finance_purge_');
    Hive.init(dir.path);
    EncryptedBoxOpener.debugCipherProvider = () async => cipher;
    db = AppDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
    await Hive.close();
    EncryptedBoxOpener.debugCipherProvider = null;
    await dir.delete(recursive: true);
  });

  Future<void> addMovement(String id, String owner) => db.customInsert(
    'INSERT INTO finance_transactions (id, owner_ref, date, type, amount, '
    'category, created_at, updated_at) '
    "VALUES (?, ?, '2026-01-02', 'expense', 1, 'food', 1, 1)",
    variables: [Variable(id), Variable(owner)],
  );

  Future<Set<String>> movements() async => {
    for (final r
        in await db.customSelect('SELECT id FROM finance_transactions').get())
      r.read<String>('id'),
  };

  test('rows of a named owner stay in the tables', () async {
    await addMovement('old', FinanceOwnerRefs.unclaimed);
    await addMovement('guest', FinanceOwnerRefs.guest);
    await addMovement('account', 'acct:user-b');
    expect(await FinanceOwnerPurge(db).purgeUnowned(), 1);
    expect(await movements(), {'guest', 'account'});
    expect(await FinanceOwnerPurge(db).purgeUnowned(), 0);
  });

  test('in the boxes only what carries no owner goes', () async {
    const envelope = FinanceOwnerEnvelope.key;
    for (final name in _rowBoxes) {
      await (await EncryptedBoxOpener.open<Map>(name)).putAll({
        'old': {'id': 'old'},
        'empty': {'id': 'empty', envelope: ''},
        'guest': {'id': 'guest', envelope: 'guest'},
        'account': {'id': 'account', envelope: 'acct:user-b'},
        'unclear': {'id': 'unclear', envelope: 7},
      });
    }
    final totals = await EncryptedBoxOpener.open<Map>(
      FinanceRepository.snapshotsBoxName,
    );
    await totals.putAll({
      '2026-01-02': {'total': 1},
      'o:guest|2026-01-02': {'total': 1},
      'o:acct:user-b|2026-01-02': {'total': 1},
    });
    final prefs = await EncryptedBoxOpener.open<dynamic>(financePrefsBoxName);
    await prefs.putAll({
      'budget_methodology': 'flat',
      'o:guest|budget_methodology': 'flat',
      'o:acct:user-b|budget_methodology': 'flat',
    });

    await FinanceOwnerPurge(db).purgeUnowned();

    for (final name in _rowBoxes) {
      expect(Hive.box<Map>(name).keys.toSet(), {
        'guest',
        'account',
        'unclear',
      }, reason: name);
    }
    expect(totals.keys.toSet(), {
      'o:guest|2026-01-02',
      'o:acct:user-b|2026-01-02',
    });
    expect(prefs.keys.toSet(), {
      'o:guest|budget_methodology',
      'o:acct:user-b|budget_methodology',
    });
  });

  test('a box that is not there is not created', () async {
    await FinanceOwnerPurge(db).purgeUnowned();
    expect(dir.listSync(), isEmpty);
  });
}
