// L2-046: brain cells and their relations into the protected area, each
// with its old owner (requests/L2-045.md section 2). Invented data only.
import 'dart:convert';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/di/legacy_copy_runtime.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/legacy_copy_brain.dart';
import 'package:lifeos/data/repositories/legacy_copy_store.dart';
import 'package:lifeos/domain/migration/legacy_copy_codec.dart';
import 'package:lifeos/domain/migration/legacy_copy_plan.dart';
import 'package:lifeos/features/brain/brain_persistence.dart';
import 'package:lifeos/features/brain/data/brain_database.dart';
import 'package:lifeos/features/brain/data/brain_id_scope.dart';
import 'package:lifeos/features/brain/data/brain_legacy_claim.dart';
import 'package:lifeos/features/brain/data/brain_store.dart';
import 'package:lifeos/features/brain/domain/cell.dart';

class _Cut implements Exception {}

const _a = 'acct:acct-a';
const _b = 'acct:acct-b';

void main() {
  late AppDatabase db;
  late BrainDatabase brain;

  Future<void> cell(
    String id, {
    String family = 'event',
    String kind = 'note',
    Map<String, Object?> data = const {},
    String? rawData,
  }) => brain.customStatement(
    'INSERT INTO cells (id, family, domain, kind, label, occurred_at, '
    'recorded_at, provenance, confidence, data_json, vector_json) '
    "VALUES (?, ?, 'mind', ?, ?, 1, 2, 'user', 0.5, ?, '[0.25]')",
    [id, family, kind, 'label $id', rawData ?? jsonEncode(data)],
  );

  Future<void> edge(String id, String from, String to) => brain.customStatement(
    'INSERT INTO edges (id, from_cell_id, to_cell_id, type, weight, '
    "confidence, provenance, rationale, valid_from, valid_to) VALUES "
    "(?, ?, ?, 'relatesTo', 1.0, 0.75, 'inferred', 'why', 10, NULL)",
    [id, from, to],
  );

  Future<Map<String, Map<String, Object?>>> holds() async => {
    for (final r
        in await db
            .customSelect(
              'SELECT id, owner_ref, source_ref, legacy_store, legacy_name, '
              'reason, payload FROM legacy_holds',
            )
            .get())
      r.read<String>('source_ref'): r.data,
  };

  String? ownerOf(Map<String, Map<String, Object?>> h, String ref) =>
      h[ref]?['owner_ref'] as String?;

  List<BrainTableCopySource> sources() => [
    BrainTableCopySource(brain, 'cells'),
    BrainTableCopySource(brain, 'edges'),
  ];

  final scopedB = BrainIdScope.scoped(_b, 'mood:2026-01-02');
  final scopedA = BrainIdScope.scoped(_a, 'mood:2026-01-02');

  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    brain = BrainDatabase(NativeDatabase.memory());
    await cell('a1', data: {'ownerRef': _a, 'text': 'walk'});
    await cell('a2', family: 'concept', data: {'ownerRef': _a});
    await cell(scopedA, data: {'ownerRef': _a});
    await cell('b1', data: {'ownerRef': _b});
    await cell('g1', family: 'goal', data: {'ownerRef': 'guest'});
    await cell('old', data: {'text': 'before stamps'}); // unstamped
    await cell(
      'f1',
      kind: 'spending',
      data: {'financeOwnerRef': _b, 'amount': 3},
    );
    // A finance cell is read by its finance stamp only.
    await cell('f2', kind: 'spending', data: {'ownerRef': _a});
    await cell(
      'f3',
      kind: 'spending',
      data: {'financeOwnerRef': _a, 'ownerRef': _b},
    );
    // Stamp A in a row stored under B's scoped id: doubt.
    await cell(scopedB, data: {'ownerRef': _a});
    await cell('bad', rawData: '{not json');
    await cell('odd', family: 'dream', data: {'ownerRef': _a});
    await cell('x1', data: {'ownerRef': 'acct:guest'});
    await edge('e-aa', 'a1', 'a2');
    await edge('e-ab', 'a1', 'b1');
    await edge('e-a-old', 'a1', 'old');
    await edge('e-a-gone', 'a1', 'gone'); // end without a row, plain id
    await edge('e-a-scopedgone', 'a1', BrainIdScope.scoped(_b, 'later'));
    await edge('e-gone', 'gone1', 'gone2');
    await edge('e-scoped-a', BrainIdScope.scoped(_a, 'n1'), 'gone');
    await edge('e-a-doubt', 'a1', scopedB);
    await edge('e-a-a', 'a2', scopedA);
    await edge('e-a-broken', 'a1', '~o1:05:acct:acct-a:x'); // broken scope
    await brain.customStatement(
      "INSERT INTO vectors (cell_id, vector_json) VALUES ('a1', '[0.5]')",
    );
  });

  tearDown(() async {
    await db.close();
    await brain.close();
  });

  test('every cell and relation is held once, with its old owner; doubt '
      'is held unclaimed and named', () async {
    final r = await LegacyCopier(db, batch: 3).run(sources());
    expect(r.equal, isTrue, reason: '${r.sources.map((s) => s.differences)}');
    final h = await holds();
    // Nothing dropped: one hold per row of both tables.
    expect(h.keys.where((k) => k.startsWith('brain/cells/')).length, 13);
    expect(h.keys.where((k) => k.startsWith('brain/edges/')).length, 10);
    // The vector cache is not copied.
    expect(h.keys.where((k) => k.contains('vectors')), isEmpty);

    expect(ownerOf(h, 'brain/cells/a1'), _a);
    expect(ownerOf(h, 'brain/cells/$scopedA'), _a);
    expect(ownerOf(h, 'brain/cells/b1'), _b);
    expect(ownerOf(h, 'brain/cells/g1'), 'guest');
    expect(ownerOf(h, 'brain/cells/f1'), _b);
    expect(ownerOf(h, 'brain/cells/odd'), _a);
    for (final (id, doubt) in [
      ('old', 'no owner stamp'),
      ('f2', 'no finance stamp'),
      ('f3', 'different owners'),
      (scopedB, 'different owners'),
      ('bad', 'not readable'),
      ('x1', 'not an owner'),
    ]) {
      expect(ownerOf(h, 'brain/cells/$id'), '', reason: id);
      expect(h['brain/cells/$id']!['reason'], contains(doubt), reason: id);
      expect(h['brain/cells/$id']!['reason'], startsWith('owner in doubt'));
    }
    expect(h['brain/cells/a1']!['legacy_store'], 'brain');
    expect(h['brain/cells/a1']!['legacy_name'], 'event');
    expect(h['brain/cells/odd']!['legacy_name'], 'unknown family');

    expect(ownerOf(h, 'brain/edges/e-aa'), _a);
    expect(ownerOf(h, 'brain/edges/e-a-gone'), _a);
    expect(ownerOf(h, 'brain/edges/e-scoped-a'), _a);
    expect(ownerOf(h, 'brain/edges/e-a-a'), _a);
    for (final (id, doubt) in [
      ('e-ab', 'different owners'),
      ('e-a-scopedgone', 'different owners'),
      ('e-a-old', 'end has no owner'),
      ('e-a-doubt', 'end has no owner'),
      ('e-gone', 'name no owner'),
      ('e-a-broken', 'end has no owner'),
    ]) {
      expect(ownerOf(h, 'brain/edges/$id'), '', reason: id);
      expect(h['brain/edges/$id']!['reason'], contains(doubt), reason: id);
    }
    expect(h['brain/edges/e-aa']!['legacy_name'], 'Edges');
  });

  test('the whole row is kept, loss-free', () async {
    await LegacyCopier(db).run(sources());
    final h = await holds();
    final c = legacyDecode(h['brain/cells/a1']!['payload']! as String) as Map;
    expect(c['vector_json'], '[0.25]');
    expect(jsonDecode(c['data_json'] as String), {
      'ownerRef': _a,
      'text': 'walk',
    });
    expect(c['occurred_at'], 1);
    expect(c['confidence'], 0.5);
    final e = legacyDecode(h['brain/edges/e-aa']!['payload']! as String) as Map;
    expect(e, {
      'id': 'e-aa',
      'from_cell_id': 'a1',
      'to_cell_id': 'a2',
      'type': 'relatesTo',
      'weight': 1.0,
      'confidence': 0.75,
      'provenance': 'inferred',
      'rationale': 'why',
      'valid_from': 10,
      'valid_to': null,
    });
  });

  for (final cutAfter in [1, 3]) {
    test('a cut after $cutAfter holds of a batch resumes to the same holds; '
        'a second run changes nothing', () async {
      await LegacyCopier(db, batch: 3).run(sources());
      final whole = await holds();
      await db.customStatement('DELETE FROM legacy_holds');
      await db.customStatement('DELETE FROM legacy_copy_runs');
      var cuts = 0;
      Future<void> once() => LegacyCopier(
        db,
        batch: 3,
        cutAt: (store, name, n) {
          if (name == 'edges' && n == cutAfter && cuts++ == 0) throw _Cut();
        },
      ).run(sources());
      await expectLater(once(), throwsA(isA<_Cut>()));
      final r = await LegacyCopier(db, batch: 3).run(sources());
      expect(r.equal, isTrue);
      expect(await holds(), whole);
      final again = await LegacyCopier(db, batch: 3).run(sources());
      expect(again.equal, isTrue);
      expect(await holds(), whole);
    });
  }

  test('a changed owner stamp after the copy is a difference, never a '
      'hold under the new owner in silence', () async {
    await LegacyCopier(db).run(sources());
    await brain.customStatement(
      "UPDATE cells SET data_json = ? WHERE id = 'a2'",
      [
        jsonEncode({'ownerRef': _b}),
      ],
    );
    final r = await LegacyCopier(db).run(sources());
    final rows = await db
        .customSelect(
          'SELECT owner_ref, payload FROM legacy_holds WHERE source_ref = '
          "'brain/cells/a2' ORDER BY owner_ref",
        )
        .get();
    // A's hold of the old value stays A's; the new value is B's.
    expect([for (final x in rows) x.read<String>('owner_ref')], [_a, _b]);
    final kept = legacyDecode(rows.first.read<String>('payload')) as Map;
    expect(jsonDecode(kept['data_json'] as String), {'ownerRef': _a});
    expect(r.equal, isFalse);
  });

  group('claim', () {
    late LegacyHoldReader reader;
    String idOf(Map<String, Map<String, Object?>> h, String ref) =>
        h[ref]!['id']! as String;

    // The device's legacy claim of unstamped cells names [claimant].
    String? claimant;
    setUp(() async {
      await LegacyCopier(db).run(sources());
      claimant = _a;
      reader = LegacyHoldReader(db, brainLegacyClaimant: (_) => claimant);
    });

    test('an unstamped cell is claimed only by the device\'s legacy '
        'claimant; without that decision by nobody', () async {
      final h = await holds();
      final old = idOf(h, 'brain/cells/old');
      expect(await LegacyHoldReader(db).claim(old, _a), isFalse);
      claimant = ''; // decided: nobody (two accounts on the device)
      expect(await reader.claim(old, _a), isFalse);
      expect(await reader.claim(old, _b), isFalse);
      claimant = _a;
      expect(await reader.claim(old, _b), isFalse);
      expect(await reader.claim(old, _a), isTrue);
    });

    test('a finance cell is claimed only by the owner it names; an '
        'unstamped one or a stamp that is no owner by nobody', () async {
      await cell('f4', kind: 'spending', data: {'amount': 1});
      await LegacyCopier(db).run(sources());
      final h = await holds();
      expect(await reader.claim(idOf(h, 'brain/cells/f2'), _b), isFalse);
      expect(await reader.claim(idOf(h, 'brain/cells/f4'), _a), isFalse);
      expect(await reader.claim(idOf(h, 'brain/cells/x1'), _a), isFalse);
      expect(await reader.claim(idOf(h, 'brain/cells/bad'), _a), isFalse);
      expect(await reader.claim(idOf(h, 'brain/cells/f2'), _a), isTrue);
    });

    test('a relation with an end that has no hold is not claimed', () async {
      final h = await holds();
      expect(await reader.claim(idOf(h, 'brain/cells/old'), _a), isTrue);
      // The end's hold is missing (a value the codec refused): A cannot see
      // that cell in the app, so the relation stays unclaimed.
      await db.customStatement(
        "DELETE FROM legacy_holds WHERE source_ref = 'brain/cells/old'",
      );
      expect(await reader.claim(idOf(h, 'brain/edges/e-a-old'), _a), isFalse);
      expect(
        await reader.claim(idOf(h, 'brain/edges/e-a-broken'), _a),
        isFalse,
      );
    });

    test('a relation between two owners can be claimed by neither', () async {
      final h = await holds();
      expect(await reader.claim(idOf(h, 'brain/edges/e-ab'), _a), isFalse);
      expect(await reader.claim(idOf(h, 'brain/edges/e-ab'), _b), isFalse);
      expect(
        await reader.claim(idOf(h, 'brain/edges/e-a-scopedgone'), _a),
        isFalse,
      );
      expect(
        await reader.claim(idOf(h, 'brain/edges/e-a-scopedgone'), _b),
        isFalse,
      );
      expect(ownerOf(await holds(), 'brain/edges/e-ab'), '');
    });

    test('a relation to an unclaimed cell is claimed only after that cell, '
        'by the owner of both ends', () async {
      var h = await holds();
      final e = idOf(h, 'brain/edges/e-a-old');
      expect(await reader.claim(e, _a), isFalse);
      expect(await reader.claim(e, _b), isFalse);
      // B takes the old cell: A's relation to it stays unclaimed for both.
      claimant = _b;
      expect(await reader.claim(idOf(h, 'brain/cells/old'), _b), isTrue);
      expect(await reader.claim(e, _a), isFalse);
      expect(await reader.claim(e, _b), isFalse);
      h = await holds();
      expect(ownerOf(h, 'brain/edges/e-a-old'), '');
    });

    test(
      'a relation whose ends are both the claimant\'s can be claimed',
      () async {
        var h = await holds();
        expect(await reader.claim(idOf(h, 'brain/cells/old'), _a), isTrue);
        expect(await reader.claim(idOf(h, 'brain/edges/e-a-old'), _a), isTrue);
        h = await holds();
        expect(ownerOf(h, 'brain/edges/e-a-old'), _a);
      },
    );

    test('a relation whose ends name nobody, and a cell whose stamp and id '
        'disagree, stay unclaimed', () async {
      final h = await holds();
      expect(await reader.claim(idOf(h, 'brain/edges/e-gone'), _a), isFalse);
      expect(await reader.claim(idOf(h, 'brain/cells/$scopedB'), _a), isFalse);
      expect(await reader.claim(idOf(h, 'brain/cells/$scopedB'), _b), isFalse);
      expect(await reader.claim(idOf(h, 'brain/cells/f3'), _a), isFalse);
      // The doubtful end keeps the relation unclaimed too.
      expect(await reader.claim(idOf(h, 'brain/edges/e-a-doubt'), _a), isFalse);
    });

    test('an unstamped cell under a scoped id is claimed only by the legacy '
        'claimant, and only when the id is theirs', () async {
      final id = BrainIdScope.scoped(_b, 'n2');
      await cell(id, data: {'text': 'no stamp'});
      await LegacyCopier(db).run(sources());
      final h = await holds();
      expect(ownerOf(h, 'brain/cells/$id'), '');
      // A is the claimant, but the id is B's.
      expect(await reader.claim(idOf(h, 'brain/cells/$id'), _a), isFalse);
      // B owns the id, but the device's decision names A.
      expect(await reader.claim(idOf(h, 'brain/cells/$id'), _b), isFalse);
      claimant = _b;
      expect(await reader.claim(idOf(h, 'brain/cells/$id'), _b), isTrue);
    });
  });

  test('the claimant of old cells comes only from a kept or final '
      'decision of the device', () {
    String? of(Map<String, dynamic>? meta, String owner) =>
        legacyBrainFinalClaimantFrom(meta, owner);
    // A pure guest device: open, its first account takes the area later.
    expect(of({}, 'guest'), isNull);
    expect(of(null, _a), isNull);
    expect(of({}, 'acct:guest'), isNull);
    // One account known: final.
    expect(of({}, _a), _a);
    // A kept decision wins for every asker.
    final kept = {
      BrainLegacyClaim.metaKey: {'owner': _b},
    };
    expect(of(kept, _a), _b);
    expect(of(kept, 'guest'), _b);
  });

  test('the names the copy reads are the brain\'s own', () {
    expect(BrainIdScope.prefixOf(_a), startsWith(kLegacyBrainScopeMarker));
    expect(BrainIdScope.looksScoped('${kLegacyBrainScopeMarker}x'), isTrue);
    expect(kLegacyBrainOwnerKey, BrainCellOwnership.ownerKey);
    expect(kLegacyBrainFinanceOwnerKey, BrainFinanceOwnership.financeOwnerKey);
    // The finance kinds: a cell of each is a finance cell, another is not.
    for (final k in kLegacyBrainFinanceKinds) {
      expect(BrainFinanceOwnership.isFinanceCell(_cell(k)), isTrue);
    }
    expect(BrainFinanceOwnership.isFinanceCell(_cell('note')), isFalse);
    // Every owner form, also one with ':' in it, reads back.
    for (final o in [_a, 'guest', 'acct:a:b', '']) {
      expect(legacyBrainScopedOwner(BrainIdScope.scoped(o, 'k:1')), o);
    }
  });

  test('owner helpers read the scoped id and refuse a broken one', () {
    expect(legacyBrainScopedOwner(BrainIdScope.scoped(_a, 'x:y')), _a);
    expect(legacyBrainScopedOwner('plain'), isNull);
    expect(legacyBrainScopedOwner('~o1:99:short'), isNull);
    expect(legacyBrainScopedOwner('~o1:x:acct'), isNull);
    expect(legacyBrainScopedOwner('~o1:3'), isNull);
    expect(legacyBrainNamedOwner('brain/edges/e', null), kLegacyOwnersDisagree);
    expect(
      legacyBrainNamedOwner('brain/edges/e', {
        'from_cell_id': BrainIdScope.scoped(_a, '1'),
        'to_cell_id': BrainIdScope.scoped(_b, '2'),
      }),
      kLegacyOwnersDisagree,
    );
  });

  test('the runtime reads the brain when it is open encrypted; a brain in '
      'memory is a difference of its own, never skipped', () async {
    final open = BrainPersistenceOwner(brain, BrainStorageMode.encrypted, null);
    final read = legacyBrainSources(open);
    expect(
      [for (final s in read) '${s.store}/${s.name}'],
      ['brain/cells', 'brain/edges'],
    );
    expect(read.whereType<BrainTableCopySource>().length, 2);
    final mem = BrainPersistenceOwner(
      BrainDatabase(NativeDatabase.memory()),
      BrainStorageMode.inMemoryFallback,
      null,
    );
    final unread = legacyBrainSources(mem);
    expect(unread.whereType<LegacyUnreadableSource>().length, 2);
    final r = await LegacyCopier(db).run(unread);
    expect(r.equal, isFalse);
    expect(r.sources.first.differences[''], contains('not readable'));
    await mem.close();
    // A brain the start never wired (its open threw) is not readable.
    final none = legacyBrainSources(null);
    expect(none.whereType<LegacyUnreadableSource>().length, 2);
    expect(
      none.whereType<LegacyUnreadableSource>().first.reason,
      contains('not wired'),
    );
    // A closed store is not readable either.
    final closed = BrainPersistenceOwner(
      BrainDatabase(NativeDatabase.memory()),
      BrainStorageMode.encrypted,
      null,
    );
    await closed.close();
    expect(
      legacyBrainSources(closed).whereType<LegacyUnreadableSource>().length,
      2,
    );
  });
}

Cell _cell(String kind) => Cell(
  id: 'c',
  family: CellFamily.event,
  domain: LifeDomain.values.first,
  kind: kind,
  label: 'l',
  occurredAt: DateTime.utc(2026),
  recordedAt: DateTime.utc(2026),
  provenance: Provenance.values.first,
  confidence: 0.5,
);
