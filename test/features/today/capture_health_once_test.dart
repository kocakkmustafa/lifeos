// L2-040 — the Today entry of a capture is written once per capture key, in
// the real (encrypted, account-scoped) health entry box. Synthetic data only.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/health_entry_store.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/features/today/data/models/daily_entry.dart';
import 'package:lifeos/features/today/data/repositories/daily_entry_repository.dart';
import 'package:lifeos/features/today/domain/capture_finance_once.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory tempDir;
  final cipherKey = List<int>.generate(32, (i) => (i * 7 + 5) % 256);
  final day = DateTime(2026, 11, 8, 14, 30);

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('lifeos_l2040_h_');
    EncryptedBoxOpener.debugCipherProvider = () async =>
        HiveAesCipher(cipherKey);
    ScopeService.setCurrentUserId('hesap-a');
    HealthEntryStore.debugReset();
    await HiveService.initForTesting(
      tempDir.path,
      cipher: HiveAesCipher(cipherKey),
    );
  });

  tearDown(() async {
    ScopeService.setCurrentUserId(null);
    EncryptedBoxOpener.debugCipherProvider = null;
    await Hive.close();
    if (tempDir.existsSync()) await tempDir.delete(recursive: true);
  });

  Future<bool> once(
    DailyEntryRepository repo, {
    String key = 'cap-k1',
    double value = 500,
    Future<void> Function(DailyEntry e)? add,
  }) => captureHealthEntryOnce(
    repo,
    add ?? repo.addEntry,
    trackerType: 'hydration_ml',
    value: value,
    unit: 'ml',
    date: day,
    key: key,
  );

  test('the same key writes one entry; the second call says so', () async {
    final repo = DailyEntryRepository();
    expect(await once(repo), isTrue);
    expect(await once(repo), isFalse);
    final entries = repo.listEntriesByDate(day);
    expect(entries, hasLength(1));
    expect(entries.single.id, 'cap-k1-hydration_ml');
    expect(entries.single.source, 'quick_capture');
    expect(entries.single.value, 500);
    expect(entries.single.date, DateTime(2026, 11, 8));
  });

  test(
    'an entry already there is not overwritten (a later edit stays)',
    () async {
      final repo = DailyEntryRepository();
      await once(repo);
      await repo.updateEntry('cap-k1-hydration_ml', value: 750);
      expect(await once(repo), isFalse);
      expect(repo.listEntriesByDate(day).single.value, 750);
    },
  );

  test('two keys are two entries (two equal waters stay two)', () async {
    final repo = DailyEntryRepository();
    expect(await once(repo), isTrue);
    expect(await once(repo, key: 'cap-k2'), isTrue);
    expect(repo.listEntriesByDate(day), hasLength(2));
  });

  test('a cut before the entry leaves nothing; the retry writes one', () async {
    final repo = DailyEntryRepository();
    await expectLater(
      once(repo, add: (_) async => throw StateError('cut')),
      throwsStateError,
    );
    expect(repo.listEntriesByDate(day), isEmpty);
    expect(await once(repo), isTrue);
    expect(repo.listEntriesByDate(day), hasLength(1));
  });

  test(
    'the key is per account: the same key under B is B\'s own entry',
    () async {
      final repo = DailyEntryRepository();
      await once(repo);
      ScopeService.setCurrentUserId('hesap-b');
      expect(await once(repo), isTrue);
      expect(repo.listEntriesByDate(day), hasLength(1));
      ScopeService.setCurrentUserId('hesap-a');
      expect(repo.listEntriesByDate(day), hasLength(1));
    },
  );
}
