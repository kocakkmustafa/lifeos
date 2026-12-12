// LIFE-P0-03 — kalıcı aday deposu: yazım anında çift-yazma kapısı, sahip
// izolasyonu, v22→v23 additive göç ve hesap silme temizliği (gerçek SQLite).
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';

import '../../helpers/test_box_cipher.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/drift_capture_candidate_store.dart';
import 'package:lifeos/domain/capture/capture_candidate.dart';
import 'package:lifeos/domain/capture/capture_candidate_store.dart';
import 'package:lifeos/features/finance/data/finance_owner_purge.dart';

final _t0 = DateTime(2026, 11, 8, 10);

CaptureCandidate _confirmed({
  CandidateKind kind = CandidateKind.receipt,
  double? amount = 450,
  String? unit = 'tl',
  DateTime? date,
  String raw = 'dekont 450 tl',
  CaptureSource source = CaptureSource.photoOcr,
  String? ref = 'sha:abc',
}) => CaptureCandidate(
  kind: kind,
  raw: raw,
  amount: amount,
  unit: unit,
  date: date ?? DateTime(2026, 11, 3),
  provenance: SourceProvenance(
    source: source,
    sourceRef: ref,
    createdAt: _t0,
    confidence: 1,
  ),
).confirm(_t0);

void main() {
  late AppDatabase db;
  late DriftCaptureCandidateStore store;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    store = DriftCaptureCandidateStore(db);
  });
  tearDown(() => db.close());

  test('schema is v24 and the candidate table is created empty', () async {
    expect(db.schemaVersion, 24);
    final n = await db
        .customSelect('SELECT COUNT(*) AS n FROM capture_candidates')
        .getSingle();
    expect(n.read<int>('n'), 0);
  });

  test('confirmed candidate is written; unconfirmed is refused', () async {
    final ok = await store.write(_confirmed(), ownerRef: 'guest');
    expect(ok.outcome, CandidateWriteOutcome.written);
    expect(ok.id, isNotNull);

    final pending = CaptureCandidate(
      kind: CandidateKind.receipt,
      raw: 'dekont 1 tl',
      amount: 1,
      provenance: SourceProvenance(
        source: CaptureSource.userManual,
        createdAt: _t0,
        confidence: 1,
      ),
    );
    final r = await store.write(pending, ownerRef: 'guest');
    expect(r.outcome, CandidateWriteOutcome.notPersistable);
    expect((await store.confirmedFor('guest')).length, 1);
  });

  test('same source+ref is written once (balance cannot move twice)', () async {
    await store.write(_confirmed(), ownerRef: 'guest');
    // Farklı içerik, AYNI kaynak başvurusu → sert engel.
    final again = await store.write(
      _confirmed(amount: 999, raw: 'dekont 999 tl'),
      ownerRef: 'guest',
    );
    expect(again.outcome, CandidateWriteOutcome.duplicateSource);
    expect((await store.confirmedFor('guest')).length, 1);
  });

  test('possible twin is held until the user decides', () async {
    await store.write(_confirmed(ref: 'sha:one'), ownerRef: 'guest');
    // Aynı belgenin ikinci fotoğrafı (farklı hash) → olası ikiz.
    final twin = _confirmed(ref: 'sha:two');
    final held = await store.write(twin, ownerRef: 'guest');
    expect(held.outcome, CandidateWriteOutcome.possibleTwin);
    expect((await store.confirmedFor('guest')).length, 1);

    final forced = await store.write(twin, ownerRef: 'guest', allowTwin: true);
    expect(forced.outcome, CandidateWriteOutcome.written);
    expect((await store.confirmedFor('guest')).length, 2);
  });

  test('measurements may repeat: twin check can be turned off', () async {
    CaptureCandidate water() => CaptureCandidate(
      kind: CandidateKind.water,
      raw: 'su 250',
      amount: 250,
      unit: 'ml',
      provenance: SourceProvenance(
        source: CaptureSource.userManual,
        createdAt: _t0,
        confidence: 1,
      ),
    ).confirm(_t0);
    for (var i = 0; i < 2; i++) {
      final r = await store.write(water(), ownerRef: 'guest', checkTwin: false);
      expect(r.outcome, CandidateWriteOutcome.written);
    }
  });

  test('owners are isolated: same ref under another owner is fine', () async {
    await store.write(_confirmed(), ownerRef: 'acct:A');
    final other = await store.write(_confirmed(), ownerRef: 'acct:B');
    expect(other.outcome, CandidateWriteOutcome.written);
    expect((await store.confirmedFor('acct:A')).length, 1);
    expect((await store.confirmedFor('acct:B')).length, 1);
    expect(await store.confirmedFor('guest'), isEmpty);
  });

  test('empty owner is rejected', () async {
    expect(() => store.write(_confirmed(), ownerRef: ' '), throwsArgumentError);
  });

  test('remove only deletes the caller owner\'s row', () async {
    final a = await store.write(_confirmed(), ownerRef: 'acct:A');
    await store.remove(a.id!, ownerRef: 'acct:B');
    expect((await store.confirmedFor('acct:A')).length, 1);
    await store.remove(a.id!, ownerRef: 'acct:A');
    expect(await store.confirmedFor('acct:A'), isEmpty);
  });

  test('database unique key is the hard gate even without the check', () async {
    await store.write(_confirmed(), ownerRef: 'guest');
    expect(
      () => db.customStatement(
        "INSERT INTO capture_candidates (id, owner_ref, kind, raw_text, source, "
        "source_ref, confidence, fingerprint, edit_history_json, created_at, "
        "confirmed_at) VALUES ('x','guest','receipt','r','photo_ocr','sha:abc',"
        "1,'f','[]',0,0)",
      ),
      throwsA(anything),
    );
  });

  test('round trip keeps provenance, edit trail and date', () async {
    final edited = CaptureCandidate(
      kind: CandidateKind.bill,
      raw: 'elektrik faturası 450 tl 15 Kasım',
      amount: 450,
      unit: 'tl',
      date: DateTime(2026, 11, 15),
      provenance: SourceProvenance(
        source: CaptureSource.userManual,
        createdAt: _t0,
        confidence: 0.8,
      ),
    ).edited(amount: 480, at: _t0).confirm(_t0);
    await store.write(edited, ownerRef: 'guest');
    final back = (await store.confirmedFor('guest')).single;
    expect(back.kind, CandidateKind.bill);
    expect(back.amount, 480);
    expect(back.dateKey, '2026-11-15');
    expect(back.provenance.source, CaptureSource.userManual);
    expect(back.provenance.userConfirmed, isTrue);
    expect(back.provenance.editHistory.single.field, 'amount');
    expect(back.provenance.editHistory.single.to, '480.0');
  });

  group('account deletion purge', () {
    late Directory dir;
    setUp(() async {
      dir = Directory.systemTemp.createTempSync('capture_purge_');
      Hive.init(dir.path);
      useTestBoxCipher();
    });
    tearDown(() async {
      clearTestBoxCipher();
      await Hive.close();
      dir.deleteSync(recursive: true);
    });

    test('purges exactly one owner\'s candidates, others stay', () async {
      await store.write(_confirmed(ref: 'a'), ownerRef: 'acct:A');
      await store.write(_confirmed(ref: 'b'), ownerRef: 'acct:B');
      await store.write(_confirmed(ref: 'g'), ownerRef: 'guest');

      final deleted = await FinanceOwnerPurge(db).purge('acct:A');
      expect(deleted, greaterThanOrEqualTo(1));
      expect(await store.confirmedFor('acct:A'), isEmpty);
      expect((await store.confirmedFor('acct:B')).length, 1);
      expect((await store.confirmedFor('guest')).length, 1);
    });
  });

  test(
    'v22 database with data upgrades to the current schema without touching any row',
    () async {
      final dir = Directory.systemTemp.createTempSync('mig_');
      final file = File('${dir.path}/m.db');
      final first = AppDatabase.forTesting(NativeDatabase(file));
      await first.customSelect('SELECT 1').get();
      // Gerçek v22 verisi: mevcut tablolara satır yaz, sonra v22 durumuna getir.
      await first.customStatement(
        "INSERT INTO app_settings (theme_mode, reduce_motion, onboarding_completed) "
        "VALUES ('dark', 1, 1), ('light', 0, 0)",
      );
      await first.customStatement('DROP TABLE capture_candidates');
      await first.customStatement('PRAGMA user_version = 22');
      final before = await _digest(first);
      expect(before['app_settings'], isNotEmpty);
      await first.close();

      final second = AppDatabase.forTesting(NativeDatabase(file));
      final n = await second
          .customSelect('SELECT COUNT(*) AS n FROM capture_candidates')
          .getSingle();
      expect(n.read<int>('n'), 0);
      final v = await second.customSelect('PRAGMA user_version').getSingle();
      expect(v.data.values.single, 24);
      // Yükseltmede HİÇBİR mevcut tablo değişmez (satır içeriği birebir).
      expect(await _digest(second), before);
      final integrity = await second
          .customSelect('PRAGMA integrity_check')
          .getSingle();
      expect(integrity.data.values.single, 'ok');
      await second.close();
      dir.deleteSync(recursive: true);
    },
  );
}

/// capture_candidates dışındaki her tablonun satırları (sıralı, metin).
Future<Map<String, List<String>>> _digest(AppDatabase db) async {
  final tables = await db
      .customSelect(
        "SELECT name FROM sqlite_master WHERE type = 'table' "
        "AND name NOT LIKE 'sqlite_%' AND name NOT IN ('capture_candidates', 'pending_capture_drafts') "
        'ORDER BY name',
      )
      .get();
  final out = <String, List<String>>{};
  for (final t in tables) {
    final name = t.read<String>('name');
    final rows = await db.customSelect('SELECT * FROM "$name"').get();
    out[name] = [for (final r in rows) r.data.toString()]..sort();
  }
  return out;
}
