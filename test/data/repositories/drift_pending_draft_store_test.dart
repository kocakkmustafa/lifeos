// LIFE-UX-05d (ADR-D02) — kalıcı bekleyen taslak deposu: gerçek SQLite'ta
// gidiş-dönüş, sahip izolasyonu, sıra, v23→v24 additive göç (eski veriyle),
// hesap silme temizliği ve "taslak kayıt DEĞİLDİR" sözleşmesi.
import 'dart:io';

import 'package:drift/drift.dart' show Variable;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';

import '../../helpers/test_box_cipher.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/drift_capture_candidate_store.dart';
import 'package:lifeos/data/repositories/drift_pending_draft_store.dart';
import 'package:lifeos/domain/capture/capture_candidate.dart';
import 'package:lifeos/domain/capture/pending_draft_store.dart';
import 'package:lifeos/features/finance/data/finance_owner_purge.dart';

final _t0 = DateTime(2026, 11, 8, 10);

PendingDraftRecord _draft(
  String id, {
  CandidateKind kind = CandidateKind.receipt,
  double? amount = 312,
  DateTime? date,
  String raw = 'elektrik dekontu 312 tl',
  bool checked = false,
  bool twin = false,
  List<EditRecord> edits = const [],
  CaptureSource source = CaptureSource.userManual,
}) => PendingDraftRecord(
  id: id,
  sourceText: 'bugün $raw',
  defaultDay: DateTime(2026, 11, 8),
  checked: checked,
  twinWaiting: twin,
  candidate: CaptureCandidate(
    kind: kind,
    raw: raw,
    amount: amount,
    unit: 'tl',
    date: date,
    provenance: SourceProvenance(
      source: source,
      createdAt: _t0,
      confidence: 0.55,
      editHistory: edits,
    ),
  ),
);

void main() {
  late AppDatabase db;
  late DriftPendingDraftStore store;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    store = DriftPendingDraftStore(db);
  });
  tearDown(() => db.close());

  test('schema is v24 and the draft table starts empty', () async {
    expect(db.schemaVersion, 24);
    final n = await db
        .customSelect('SELECT COUNT(*) AS n FROM pending_capture_drafts')
        .getSingle();
    expect(n.read<int>('n'), 0);
  });

  test('round trip keeps candidate, flags, edit trail and day', () async {
    final edits = [
      EditRecord(at: _t0, field: 'amount', from: '312.0', to: '321.0'),
    ];
    await store.save(
      _draft(
        'a',
        date: DateTime(2026, 11, 3),
        checked: true,
        twin: true,
        edits: edits,
      ),
      ownerRef: 'guest',
    );
    final got = (await store.load(ownerRef: 'guest')).single;
    expect(got.id, 'a');
    expect(got.sourceText, 'bugün elektrik dekontu 312 tl');
    expect(got.defaultDay, DateTime(2026, 11, 8));
    expect(got.checked, isTrue);
    expect(got.twinWaiting, isTrue);
    final c = got.candidate;
    expect(c.kind, CandidateKind.receipt);
    expect(c.amount, 312);
    expect(c.date, DateTime(2026, 11, 3));
    expect(c.status, CandidateStatus.pending);
    expect(c.provenance.userConfirmed, isFalse);
    expect(c.provenance.confirmedAt, isNull);
    expect(c.provenance.confidence, closeTo(0.55, 1e-9));
    expect(c.provenance.editHistory.single.field, 'amount');
    expect(c.provenance.editHistory.single.to, '321.0');
    // Bekleyen taslak kalıcı depoya yazılabilir DEĞİL (onaysız).
    expect(c.canPersist, isFalse);
  });

  test('saving the same id updates in place and keeps its position', () async {
    await store.save(_draft('a'), ownerRef: 'guest');
    await store.save(_draft('b'), ownerRef: 'guest');
    await store.save(
      _draft('a', amount: 400, checked: true),
      ownerRef: 'guest',
    );
    final all = await store.load(ownerRef: 'guest');
    expect([for (final d in all) d.id], ['a', 'b']);
    expect(all.first.candidate.amount, 400);
    expect(all.first.checked, isTrue);
  });

  test('load keeps insertion order', () async {
    for (final id in ['c', 'a', 'b']) {
      await store.save(_draft(id), ownerRef: 'guest');
    }
    expect(
      [for (final d in await store.load(ownerRef: 'guest')) d.id],
      ['c', 'a', 'b'],
    );
  });

  test('owners are isolated; remove only touches the caller owner', () async {
    await store.save(_draft('x'), ownerRef: 'acct:A');
    await store.save(_draft('y'), ownerRef: 'guest');
    expect(await store.load(ownerRef: 'acct:B'), isEmpty);
    await store.remove('x', ownerRef: 'guest'); // yanlış sahip: etkisiz
    expect((await store.load(ownerRef: 'acct:A')).length, 1);
    await store.remove('x', ownerRef: 'acct:A');
    expect(await store.load(ownerRef: 'acct:A'), isEmpty);
    expect((await store.load(ownerRef: 'guest')).length, 1);
    await store.remove('yok', ownerRef: 'guest'); // yoksa sessiz
  });

  test(
    'saving an id owned by another owner never takes the row over',
    () async {
      await store.save(_draft('x', amount: 100), ownerRef: 'acct:A');
      await store.save(_draft('x', amount: 999), ownerRef: 'acct:B');
      final a = (await store.load(ownerRef: 'acct:A')).single;
      expect(a.candidate.amount, 100);
      expect(await store.load(ownerRef: 'acct:B'), isEmpty);
    },
  );

  test('empty owner is rejected', () async {
    expect(() => store.load(ownerRef: ' '), throwsArgumentError);
    expect(() => store.save(_draft('a'), ownerRef: ''), throwsArgumentError);
    expect(() => store.remove('a', ownerRef: ''), throwsArgumentError);
  });

  test('unknown kind/source rows are skipped, not deleted', () async {
    await store.save(_draft('ok'), ownerRef: 'guest');
    await store.save(_draft('gelecek'), ownerRef: 'guest');
    await db.customStatement(
      "UPDATE pending_capture_drafts SET kind = 'gelecek_tur' "
      "WHERE id = 'gelecek'",
    );
    expect([for (final d in await store.load(ownerRef: 'guest')) d.id], ['ok']);
    final raw = await db
        .customSelect('SELECT COUNT(*) AS n FROM pending_capture_drafts')
        .getSingle();
    expect(raw.read<int>('n'), 2);
  });

  test('a corrupt edit trail does not drop the draft', () async {
    await store.save(_draft('a'), ownerRef: 'guest');
    await db.customStatement(
      "UPDATE pending_capture_drafts SET edit_history_json = 'bozuk{'",
    );
    final got = (await store.load(ownerRef: 'guest')).single;
    expect(got.candidate.provenance.editHistory, isEmpty);
  });

  test('a draft is NOT a record: confirmed store never sees it', () async {
    await store.save(_draft('a'), ownerRef: 'guest');
    final confirmed = DriftCaptureCandidateStore(db);
    expect(await confirmed.confirmedFor('guest'), isEmpty);
    final n = await db
        .customSelect('SELECT COUNT(*) AS n FROM capture_candidates')
        .getSingle();
    expect(n.read<int>('n'), 0);
  });

  group('account deletion purge', () {
    late Directory dir;
    setUp(() {
      dir = Directory.systemTemp.createTempSync('draft_purge_');
      Hive.init(dir.path);
      useTestBoxCipher();
    });
    tearDown(() async {
      clearTestBoxCipher();
      await Hive.close();
      dir.deleteSync(recursive: true);
    });

    test("purges exactly one owner's drafts, others stay", () async {
      await store.save(_draft('a'), ownerRef: 'acct:A');
      await store.save(_draft('b'), ownerRef: 'acct:B');
      await store.save(_draft('g'), ownerRef: 'guest');
      final deleted = await FinanceOwnerPurge(db).purge('acct:A');
      expect(deleted, greaterThanOrEqualTo(1));
      expect(await store.load(ownerRef: 'acct:A'), isEmpty);
      expect((await store.load(ownerRef: 'acct:B')).length, 1);
      expect((await store.load(ownerRef: 'guest')).length, 1);
    });
  });

  test(
    'v23 database with old data upgrades to v24 without touching any row',
    () async {
      final dir = Directory.systemTemp.createTempSync('mig24_');
      final file = File('${dir.path}/m.db');
      final first = AppDatabase.forTesting(NativeDatabase(file));
      await first.customSelect('SELECT 1').get();
      // Gerçek v23 verisi: mevcut tablolara + onaylı aday tablosuna satır yaz,
      // sonra v23 durumuna getir (yeni tablo yok).
      await first.customStatement(
        "INSERT INTO app_settings (theme_mode, reduce_motion, "
        "onboarding_completed) VALUES ('dark', 1, 1), ('light', 0, 0)",
      );
      await DriftCaptureCandidateStore(first).write(
        CaptureCandidate(
          kind: CandidateKind.receipt,
          raw: 'dekont 450 tl',
          amount: 450,
          unit: 'tl',
          date: DateTime(2026, 11, 3),
          provenance: SourceProvenance(
            source: CaptureSource.photoOcr,
            sourceRef: 'sha:abc',
            createdAt: _t0,
            confidence: 1,
          ),
        ).confirm(_t0),
        ownerRef: 'guest',
      );
      await first.customStatement('DROP TABLE pending_capture_drafts');
      await first.customStatement('PRAGMA user_version = 23');
      final before = await _digest(first);
      expect(before['app_settings'], isNotEmpty);
      expect(before['capture_candidates'], hasLength(1));
      await first.close();

      final second = AppDatabase.forTesting(NativeDatabase(file));
      final n = await second
          .customSelect('SELECT COUNT(*) AS n FROM pending_capture_drafts')
          .getSingle();
      expect(n.read<int>('n'), 0);
      final v = await second.customSelect('PRAGMA user_version').getSingle();
      expect(v.data.values.single, 24);
      // Yükseltmede HİÇBİR mevcut tablo (onaylı adaylar dahil) değişmez.
      expect(await _digest(second), before);
      final integrity = await second
          .customSelect('PRAGMA integrity_check')
          .getSingle();
      expect(integrity.data.values.single, 'ok');
      // Yeni tablo hemen kullanılabilir.
      await DriftPendingDraftStore(
        second,
      ).save(_draft('yeni'), ownerRef: 'guest');
      expect(
        (await DriftPendingDraftStore(
          second,
        ).load(ownerRef: 'guest')).single.id,
        'yeni',
      );
      // Geri alma yolu: tabloyu bırakıp sürümü 23'e çekmek onaylı veriyi bozmaz.
      await second.customStatement('DROP TABLE pending_capture_drafts');
      await second.customStatement('PRAGMA user_version = 23');
      expect(await _digest(second), before);
      await second.close();
      dir.deleteSync(recursive: true);
    },
  );

  test('owner column is required and indexed values are plain text', () async {
    await store.save(_draft('a'), ownerRef: 'acct:Z');
    final row = await db
        .customSelect(
          'SELECT owner_ref, kind, source, default_day FROM '
          'pending_capture_drafts WHERE id = ?',
          variables: [Variable.withString('a')],
        )
        .getSingle();
    expect(row.read<String>('owner_ref'), 'acct:Z');
    expect(row.read<String>('kind'), 'receipt');
    expect(row.read<String>('default_day'), '2026-11-08');
  });
}

/// pending_capture_drafts dışındaki her tablonun satırları (sıralı, metin).
Future<Map<String, List<String>>> _digest(AppDatabase db) async {
  final tables = await db
      .customSelect(
        "SELECT name FROM sqlite_master WHERE type = 'table' "
        "AND name NOT LIKE 'sqlite_%' AND name != 'pending_capture_drafts' "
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
