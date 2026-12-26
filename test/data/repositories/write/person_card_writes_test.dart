// L2-083 — the gate's executor of one person card: one card by its id, every
// other card exactly as stored, other targets go on down the chain, a broken
// target writes nothing; the writer refuses another owner and an unbound
// gate. Invented names only.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/data/repositories/write/person_card_writes.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

import '../../../domain/write_gate/write_gate_test_support.dart';

void main() {
  late Map<String, List<Map<String, Object?>>> stored;
  late PersonCardHiveExecutor ex;
  late FakeExecutor next;

  setUp(() {
    stored = {
      's1': [
        {'id': 'a', 'name': 'Ayşe', 'odd': 1},
        {'id': 'b', 'name': 'Ayşe'},
      ],
    };
    next = FakeExecutor();
    ex = PersonCardHiveExecutor(
      others: next,
      read: (s) => [
        for (final c in stored[s] ?? const []) {...c},
      ],
      write: (s, cards) async => stored[s] = cards,
    );
  });

  test(
    'reads, replaces and removes one card; the others stay as stored',
    () async {
      final t = PersonCardHiveExecutor.target('s1', 'b');
      expect(await ex.read(StoreKind.hive, t), {'id': 'b', 'name': 'Ayşe'});
      await ex.write(StoreKind.hive, t, {'name': 'Ayşe', 'mentions': []});
      expect(stored['s1']![0], {'id': 'a', 'name': 'Ayşe', 'odd': 1});
      expect(stored['s1']![1], {'name': 'Ayşe', 'mentions': [], 'id': 'b'});
      await ex.write(StoreKind.hive, PersonCardHiveExecutor.target('s1', 'c'), {
        'name': 'Can',
      });
      expect(stored['s1']!.map((c) => c['id']), ['a', 'b', 'c']);
      await ex.delete(StoreKind.hive, t);
      expect(stored['s1']!.map((c) => c['id']), ['a', 'c']);
      expect(stored['s1']![0], {'id': 'a', 'name': 'Ayşe', 'odd': 1});
      // Another scope is untouched and reads nothing of s1.
      expect(
        await ex.read(StoreKind.hive, PersonCardHiveExecutor.target('s2', 'a')),
        isNull,
      );
    },
  );

  test(
    'a broken target throws and writes nothing; another box goes on',
    () async {
      await expectLater(
        ex.write(StoreKind.hive, 'people_cards/s1', {'name': 'x'}),
        throwsFormatException,
      );
      await expectLater(
        ex.write(StoreKind.hive, 'people_cards/s1::x/a', {'name': 'x'}),
        throwsFormatException,
      );
      expect(stored['s1'], hasLength(2));
      await ex.write(StoreKind.hive, 'other_box/s1/a', {'v': 1});
      expect(next.writes, 1);
      expect(stored['s1'], hasLength(2));
    },
  );

  test(
    'the writer: no gate = nothing written; another owner refused',
    () async {
      final w = PersonCardWrites(executor: () => null, scope: () => 's1');
      final r = await w.write(
        PersonCardWrite(
          ownerRef: ownerRefForScope('s1'),
          idempotencyKey: 'k1',
          op: WriteOp.create,
          cardId: 'n',
          source: WriteSource.chat,
          occurredAt: DateTime(2026, 12, 24),
          card: const {'id': 'n', 'name': 'Can'},
        ),
      );
      expect(r.error, kPersonCardNoGate);
      expect(
        await PersonCardWrites(
          executor: () => ex,
          scope: () => 's2',
        ).read(ownerRefForScope('s1'), 'a'),
        isNull,
      );
      expect(stored['s1'], hasLength(2));
    },
  );

  test('two cards in one write: a second step that fails takes the first '
      'back; both stay as stored', () async {
    JournaledWriters.current = _AnyGate();
    addTearDown(() => JournaledWriters.current = null);
    var writes = 0;
    var failAt = 2;
    final two = PersonCardHiveExecutor(
      others: next,
      read: (s) => [
        for (final c in stored[s] ?? const []) {...c},
      ],
      write: (s, cards) async {
        if (++writes == failAt) throw const PersonCardRefused('cut');
        stored[s] = cards;
      },
    );
    final before = jsonEncode(stored);
    Future<WriteResult> run(String key) =>
        PersonCardWrites(executor: () => two, scope: () => 's1').write(
          PersonCardWrite(
            ownerRef: ownerRefForScope('s1'),
            idempotencyKey: key,
            op: WriteOp.update,
            cardId: 'a',
            source: WriteSource.ui,
            occurredAt: DateTime(2026, 12, 24),
            card: {...stored['s1']![0], 'x': 1},
            prior: stored['s1']![0],
            second: (
              card: {...stored['s1']![1], 'x': 1},
              prior: stored['s1']![1],
            ),
          ),
        );
    final cut = await run('k1');
    expect(cut.status, isNot(WriteStatus.applied));
    expect(jsonEncode(stored), before);
    failAt = -1;
    expect((await run('k2')).status, WriteStatus.applied);
    expect([for (final c in stored['s1']!) c['x']], [1, 1]);
  });
}

/// Stands for a bound gate; the write goes through the executor.
class _AnyGate implements JournaledWriter {
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}
