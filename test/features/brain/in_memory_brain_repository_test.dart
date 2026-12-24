import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/brain/data/in_memory_brain_repository.dart';
import 'package:lifeos/features/brain/domain/cell.dart';

Cell _cell(
  String id, {
  CellFamily family = CellFamily.event,
  LifeDomain domain = LifeDomain.health,
  String kind = 'generic',
  DateTime? at,
}) => Cell(
  id: id,
  family: family,
  domain: domain,
  kind: kind,
  label: id,
  occurredAt: at ?? DateTime(2026, 5, 31, 12),
  recordedAt: at ?? DateTime(2026, 5, 31, 12),
  provenance: Provenance.userStated,
);

Edge _edge(
  String id,
  String from,
  String to, {
  EdgeType type = EdgeType.semantic,
}) => Edge(
  id: id,
  fromCellId: from,
  toCellId: to,
  type: type,
  provenance: Provenance.deterministic,
);

void main() {
  late InMemoryBrainRepository repo;
  setUp(() => repo = InMemoryBrainRepository());

  test('upsert + cellById + count', () async {
    await repo.upsertCell(_cell('a'));
    await repo.upsertCell(_cell('a', kind: 'updated')); // upsert (aynı id)
    expect(await repo.cellCount(), 1);
    expect((await repo.cellById('a'))!.kind, 'updated');
    expect(await repo.cellById('yok'), isNull);
  });

  test('queryCells filtreler (domain/family/kind/zaman penceresi)', () async {
    await repo.upsertCell(
      _cell('h1', domain: LifeDomain.health, kind: 'water'),
    );
    await repo.upsertCell(
      _cell('f1', domain: LifeDomain.finance, family: CellFamily.measurement),
    );
    await repo.upsertCell(
      _cell(
        'h2',
        domain: LifeDomain.health,
        kind: 'water',
        at: DateTime(2026, 4, 1),
      ),
    );

    expect((await repo.queryCells(domain: LifeDomain.health)).length, 2);
    expect((await repo.queryCells(domain: LifeDomain.finance)).length, 1);
    expect((await repo.queryCells(kind: 'water')).length, 2);
    expect((await repo.queryCells(family: CellFamily.measurement)).length, 1);
    // zaman penceresi: yalnız Mayıs
    final may = await repo.queryCells(
      since: DateTime(2026, 5, 1),
      until: DateTime(2026, 6, 1),
    );
    expect(may.map((c) => c.id), contains('h1'));
    expect(may.map((c) => c.id), isNot(contains('h2')));
  });

  test('edgesOf her iki yönü de döner + tür filtresi', () async {
    await repo.upsertEdge(_edge('e1', 'a', 'b'));
    await repo.upsertEdge(_edge('e2', 'c', 'a', type: EdgeType.temporal));
    final ofA = await repo.edgesOf('a');
    expect(ofA.map((e) => e.id), containsAll(<String>['e1', 'e2']));
    final temporal = await repo.edgesOf('a', type: EdgeType.temporal);
    expect(temporal.single.id, 'e2');
  });

  test('neighbors 1-hop ve 2-hop (tohum hariç)', () async {
    for (final id in ['a', 'b', 'c', 'd']) {
      await repo.upsertCell(_cell(id));
    }
    await repo.upsertEdge(_edge('e1', 'a', 'b'));
    await repo.upsertEdge(_edge('e2', 'b', 'c'));
    await repo.upsertEdge(_edge('e3', 'c', 'd'));

    final one = await repo.neighbors('a', hops: 1);
    expect(one.map((c) => c.id), ['b']);

    final two = await repo.neighbors('a', hops: 2);
    expect(two.map((c) => c.id).toSet(), {'b', 'c'});
    expect(two.map((c) => c.id), isNot(contains('a'))); // tohum yok
  });

  test('removeCell hücreyi + değen kenarları siler', () async {
    await repo.upsertCell(_cell('a'));
    await repo.upsertCell(_cell('b'));
    await repo.upsertEdge(_edge('e1', 'a', 'b'));
    await repo.removeCell('a');
    expect(await repo.cellById('a'), isNull);
    expect(await repo.edgesOf('b'), isEmpty); // a-b kenarı da gitti
  });
}
