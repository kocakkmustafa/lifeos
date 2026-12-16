import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/brain/data/brain_database.dart';
import 'package:lifeos/features/brain/data/drift_brain_repository.dart';
import 'package:lifeos/features/brain/domain/cell.dart';

Cell _cell(
  String id, {
  CellFamily family = CellFamily.event,
  LifeDomain domain = LifeDomain.health,
  String kind = 'generic',
  String label = 'lbl',
  DateTime? at,
  Provenance provenance = Provenance.userStated,
  double confidence = 1.0,
  Map<String, Object?> data = const {},
}) {
  final t = at ?? DateTime.utc(2026, 1, 1);
  return Cell(
    id: id,
    family: family,
    domain: domain,
    kind: kind,
    label: label,
    occurredAt: t,
    recordedAt: t,
    provenance: provenance,
    confidence: confidence,
    data: data,
  );
}

Edge _edge(
  String id,
  String from,
  String to, {
  EdgeType type = EdgeType.structural,
  Provenance provenance = Provenance.deterministic,
}) => Edge(
  id: id,
  fromCellId: from,
  toCellId: to,
  type: type,
  provenance: provenance,
);

void main() {
  late BrainDatabase db;
  late DriftBrainRepository repo;

  setUp(() {
    db = BrainDatabase(NativeDatabase.memory());
    repo = DriftBrainRepository(db);
  });

  tearDown(() async {
    await db.close();
  });

  test('upsert + cellById + count', () async {
    expect(await repo.cellCount(), 0);
    expect(await repo.cellById('a'), isNull);

    await repo.upsertCell(_cell('a', label: 'first'));
    expect(await repo.cellCount(), 1);

    final got = await repo.cellById('a');
    expect(got, isNotNull);
    expect(got!.label, 'first');

    // upsert (same id) updates, does not duplicate.
    await repo.upsertCell(_cell('a', label: 'second'));
    expect(await repo.cellCount(), 1);
    expect((await repo.cellById('a'))!.label, 'second');
  });

  test('queryCells filters: domain / family / kind', () async {
    await repo.upsertCell(
      _cell(
        'h',
        domain: LifeDomain.health,
        family: CellFamily.measurement,
        kind: 'water',
      ),
    );
    await repo.upsertCell(
      _cell(
        'f',
        domain: LifeDomain.finance,
        family: CellFamily.entity,
        kind: 'asset',
      ),
    );
    await repo.upsertCell(
      _cell(
        'h2',
        domain: LifeDomain.health,
        family: CellFamily.event,
        kind: 'workout',
      ),
    );

    final byDomain = await repo.queryCells(domain: LifeDomain.health);
    expect(byDomain.map((c) => c.id).toSet(), {'h', 'h2'});

    final byFamily = await repo.queryCells(family: CellFamily.entity);
    expect(byFamily.map((c) => c.id), ['f']);

    final byKind = await repo.queryCells(kind: 'workout');
    expect(byKind.map((c) => c.id), ['h2']);

    final combined = await repo.queryCells(
      domain: LifeDomain.health,
      kind: 'water',
    );
    expect(combined.map((c) => c.id), ['h']);
  });

  test(
    'queryCells time window: since inclusive, until exclusive, sorted asc',
    () async {
      await repo.upsertCell(_cell('t1', at: DateTime.utc(2026, 1, 1)));
      await repo.upsertCell(_cell('t2', at: DateTime.utc(2026, 1, 2)));
      await repo.upsertCell(_cell('t3', at: DateTime.utc(2026, 1, 3)));

      final window = await repo.queryCells(
        since: DateTime.utc(2026, 1, 2),
        until: DateTime.utc(2026, 1, 3),
      );
      // since (Jan 2) included, until (Jan 3) excluded → only t2.
      expect(window.map((c) => c.id), ['t2']);

      final all = await repo.queryCells();
      // ascending by occurredAt.
      expect(all.map((c) => c.id), ['t1', 't2', 't3']);
    },
  );

  test('edgesOf returns both directions and filters by type', () async {
    await repo.upsertCell(_cell('a'));
    await repo.upsertCell(_cell('b'));
    await repo.upsertCell(_cell('c'));
    await repo.upsertEdge(_edge('e1', 'a', 'b', type: EdgeType.structural));
    await repo.upsertEdge(_edge('e2', 'c', 'a', type: EdgeType.temporal));
    await repo.upsertEdge(_edge('e3', 'b', 'c', type: EdgeType.semantic));

    // 'a' touched by e1 (from) and e2 (to).
    final aEdges = await repo.edgesOf('a');
    expect(aEdges.map((e) => e.id).toSet(), {'e1', 'e2'});

    final aTemporal = await repo.edgesOf('a', type: EdgeType.temporal);
    expect(aTemporal.map((e) => e.id), ['e2']);

    final aSemantic = await repo.edgesOf('a', type: EdgeType.semantic);
    expect(aSemantic, isEmpty);
  });

  test('neighbors: 1-hop excludes seed, 2-hop reaches further', () async {
    // chain: a - b - c - d
    for (final id in ['a', 'b', 'c', 'd']) {
      await repo.upsertCell(_cell(id));
    }
    await repo.upsertEdge(_edge('e1', 'a', 'b'));
    await repo.upsertEdge(_edge('e2', 'b', 'c'));
    await repo.upsertEdge(_edge('e3', 'c', 'd'));

    final oneHop = await repo.neighbors('a');
    expect(oneHop.map((c) => c.id), ['b']); // seed excluded

    final twoHop = await repo.neighbors('a', hops: 2);
    expect(twoHop.map((c) => c.id).toSet(), {'b', 'c'});

    final threeHop = await repo.neighbors('a', hops: 3);
    expect(threeHop.map((c) => c.id).toSet(), {'b', 'c', 'd'});
  });

  test('neighbors honors edge type filter', () async {
    for (final id in ['a', 'b', 'c']) {
      await repo.upsertCell(_cell(id));
    }
    await repo.upsertEdge(_edge('e1', 'a', 'b', type: EdgeType.structural));
    await repo.upsertEdge(_edge('e2', 'a', 'c', type: EdgeType.semantic));

    final structural = await repo.neighbors('a', type: EdgeType.structural);
    expect(structural.map((c) => c.id), ['b']);
  });

  test('removeCell deletes cell and all touching edges (cascade)', () async {
    await repo.upsertCell(_cell('a'));
    await repo.upsertCell(_cell('b'));
    await repo.upsertCell(_cell('c'));
    await repo.upsertEdge(_edge('e1', 'a', 'b'));
    await repo.upsertEdge(_edge('e2', 'c', 'a'));
    await repo.upsertEdge(_edge('e3', 'b', 'c'));

    await repo.removeCell('a');

    expect(await repo.cellById('a'), isNull);
    expect(await repo.cellCount(), 2);
    // e1 (a→b) and e2 (c→a) gone; e3 (b→c) survives.
    expect((await repo.edgesOf('b')).map((e) => e.id), ['e3']);
    expect((await repo.edgesOf('c')).map((e) => e.id), ['e3']);
  });

  test('persistence round-trip: all fields survive write → read', () async {
    final occurred = DateTime.utc(2026, 3, 15, 8, 30);
    final recorded = DateTime.utc(2026, 3, 15, 9, 0);
    final original = Cell(
      id: 'rt',
      family: CellFamily.inference,
      domain: LifeDomain.finance,
      kind: 'investment_trade',
      label: 'Bought AAPL',
      occurredAt: occurred,
      recordedAt: recorded,
      provenance: Provenance.apiFetched,
      confidence: 0.42,
      data: {'ticker': 'AAPL', 'qty': 10, 'price': 173.5, 'flagged': true},
    );
    await repo.upsertCell(original);

    final read = await repo.cellById('rt');
    expect(read, isNotNull);
    expect(read!.id, 'rt');
    expect(read.family, CellFamily.inference);
    expect(read.domain, LifeDomain.finance);
    expect(read.kind, 'investment_trade');
    expect(read.label, 'Bought AAPL');
    expect(read.occurredAt, occurred);
    expect(read.recordedAt, recorded);
    expect(read.provenance, Provenance.apiFetched);
    expect(read.confidence, 0.42);
    expect(read.data['ticker'], 'AAPL');
    expect(read.data['qty'], 10);
    expect(read.data['price'], 173.5);
    expect(read.data['flagged'], true);
  });

  test(
    'edge round-trip: optional fields (rationale, validity) survive',
    () async {
      await repo.upsertCell(_cell('a'));
      await repo.upsertCell(_cell('b'));
      final from = DateTime.utc(2026, 1, 1);
      final to = DateTime.utc(2026, 2, 1);
      await repo.upsertEdge(
        Edge(
          id: 'e',
          fromCellId: 'a',
          toCellId: 'b',
          type: EdgeType.inferred,
          provenance: Provenance.aiInferred,
          weight: 0.8,
          confidence: 0.6,
          rationale: 'days you train, you sleep better',
          validFrom: from,
          validTo: to,
        ),
      );

      final edges = await repo.edgesOf('a');
      expect(edges, hasLength(1));
      final e = edges.first;
      expect(e.type, EdgeType.inferred);
      expect(e.provenance, Provenance.aiInferred);
      expect(e.weight, 0.8);
      expect(e.confidence, 0.6);
      expect(e.rationale, 'days you train, you sleep better');
      expect(e.validFrom, from);
      expect(e.validTo, to);

      // upsert edge by id updates in place.
      await repo.upsertEdge(_edge('e', 'a', 'b', type: EdgeType.structural));
      final updated = (await repo.edgesOf('a')).first;
      expect(updated.type, EdgeType.structural);
      expect(updated.rationale, isNull);
      expect(updated.validFrom, isNull);
    },
  );
}
