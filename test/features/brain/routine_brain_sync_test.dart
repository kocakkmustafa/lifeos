import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/models/cross_module/routine.dart';
import 'package:lifeos/features/brain/brain_service.dart';
import 'package:lifeos/features/brain/data/brain_store.dart';
import 'package:lifeos/features/brain/data/in_memory_brain_repository.dart';
import 'package:lifeos/features/brain/data/in_memory_semantic_index.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/brain/domain/routine_metric_mapper.dart';
import 'package:lifeos/features/brain/routine_brain_sync.dart';

import '../../helpers/health_value_gate_fake.dart';

Routine _routine({
  required String id,
  required String name,
  String moduleType = 'health',
  String metadataJson = '{}',
}) {
  final now = DateTime(2026, 5, 1);
  return Routine(
    id: id,
    moduleType: moduleType,
    name: name,
    frequency: 'Her gün',
    frequencyType: 'daily',
    specificDays: '[]',
    critical: false,
    streakType: 'flexible',
    metadataJson: metadataJson,
    createdAt: now,
    updatedAt: now,
  );
}

void main() {
  group('routineDomainFromModule', () {
    test('modül tipleri doğru domaine eşlenir (büyük/küçük + bilinmeyen→life)', () {
      expect(routineDomainFromModule('health'), LifeDomain.health);
      expect(routineDomainFromModule('finance'), LifeDomain.finance);
      expect(routineDomainFromModule('education'), LifeDomain.education);
      expect(routineDomainFromModule('life'), LifeDomain.life);
      expect(routineDomainFromModule('VEHICLE'), LifeDomain.vehicle);
      expect(routineDomainFromModule('bilinmeyen'), LifeDomain.life);
    });
  });

  group('routineMetricKind', () {
    test('açık metricKind metadata önceliklidir', () {
      expect(routineMetricKind('Her neyse', {'metricKind': 'water'}), 'water');
    });
    test('ad kanonik metriğe eşlenir (TR/EN, Türkçe-fold)', () {
      expect(routineMetricKind('Su iç 2.5L', const {}), 'water');
      expect(routineMetricKind('Erken uyku', const {}), 'sleep');
      expect(routineMetricKind('10k adım yürü', const {}), 'steps');
      expect(routineMetricKind('Antrenman', const {}), 'workout');
      expect(routineMetricKind('Meditasyon ve nefes', const {}), 'meditation');
      expect(routineMetricKind('Kitap oku', const {}), 'reading');
    });
    test('eşleşmeyen ad kararlı slug olur (aynı ad → aynı kind)', () {
      final k = routineMetricKind('Anneme telefon et', const {});
      expect(k, startsWith('routine_'));
      expect(routineMetricKind('Anneme telefon et', const {}), k);
    });
  });

  group('RoutineBrainSync.ingestCompletion', () {
    late InMemoryBrainRepository repo;
    late BrainService brain;

    setUp(() {
      repo = InMemoryBrainRepository();
      brain = BrainService(
        repo: repo,
        index: InMemorySemanticIndex(),
      );
    });

    test('rutin tamamlama → userStated measurement hücresi (value taşınır)', () async {
      final sync = RoutineBrainSync(
        brain: brain,
        lookupRoutine: (id) async =>
            _routine(id: 'r1', name: 'Su iç', moduleType: 'health'),
      );
      final cell = await sync.ingestCompletion(
        routineId: 'r1',
        date: DateTime(2026, 5, 31),
        value: 2.5,
      );
      expect(cell, isNotNull);
      expect(cell!.family, CellFamily.measurement);
      expect(cell.kind, 'water');
      expect(cell.domain, LifeDomain.health);
      expect(cell.provenance, Provenance.userStated);
      expect(cell.confidence, 1.0);
      expect(cell.data['value'], 2.5);
      expect(cell.label, 'Su iç');
      expect(cell.data['source'], 'routine');

      final stored =
          await repo.queryCells(family: CellFamily.measurement, kind: 'water');
      expect(stored.length, 1);
      expect(stored.first.id, 'rt:r1:2026-05-31');
    });

    test('L2-167: a routine a health platform completes marks its cell, '
        'own or from its template; another routine does not', () async {
      Future<Cell?> ingest(String id, String meta) => RoutineBrainSync(
        brain: brain,
        lookupRoutine: (_) async =>
            _routine(id: id, name: 'Walk $id', metadataJson: meta),
      ).ingestCompletion(routineId: id, date: DateTime(2026, 5, 31));
      final own = await ingest('h1', '{"healthSource":"healthkit"}');
      expect(own!.data['healthSource'], 'healthkit');
      final template = await ingest(
        'h2',
        '{"templateSource":{"healthSource":"health_connect"}}',
      );
      expect(template!.data['healthSource'], 'health_connect');
      final plain = await ingest('h3', '{}');
      expect(plain!.data.containsKey('healthSource'), isFalse);
    });

    test('L2-173: without the consent a ticked health routine leaves no health '
        'cell and asks nothing; another routine still does', () async {
      final store = BrainStore(
        repository: repo,
        index: InMemorySemanticIndex(),
        erase: () async {},
      );
      final session = store.session;
      final gate = bindFakeHealthGate();
      Future<Cell?> tick(String name, String module) => RoutineBrainSync(
        brain: BrainService(repo: session.repository, index: session.index),
        lookupRoutine: (id) async =>
            _routine(id: id, name: name, moduleType: module),
      ).ingestCompletion(routineId: name, date: DateTime(2026, 5, 31));
      expect(await tick('Su iç', 'health'), isNull);
      expect(await repo.queryCells(), isEmpty);
      expect(gate.asked, isEmpty);
      expect(await tick('Günlük yaz', 'bilinmeyen'), isNotNull);
      gate.open = true;
      expect(await tick('Su iç', 'health'), isNotNull);
      expect(await repo.queryCells(), hasLength(2));
    });

    test('value yoksa 1.0 (checkbox tamamlama beyne de yansır)', () async {
      final sync = RoutineBrainSync(
        brain: brain,
        lookupRoutine: (id) async => _routine(id: 'r2', name: 'Günlük yaz'),
      );
      final cell =
          await sync.ingestCompletion(routineId: 'r2', date: DateTime(2026, 5, 31));
      expect(cell!.data['value'], 1.0);
    });

    test('aynı gün tekrar → idempotent (tek hücre, son değer kazanır)', () async {
      final sync = RoutineBrainSync(
        brain: brain,
        lookupRoutine: (id) async => _routine(id: 'r3', name: 'Su iç'),
      );
      await sync.ingestCompletion(
          routineId: 'r3', date: DateTime(2026, 5, 31), value: 1.0);
      await sync.ingestCompletion(
          routineId: 'r3', date: DateTime(2026, 5, 31), value: 3.0);
      final stored = await repo.queryCells(kind: 'water');
      expect(stored.length, 1);
      expect(stored.first.data['value'], 3.0);
    });

    test('rutin bulunamazsa null döner, beyin boş kalır (akış bozulmaz)', () async {
      final sync = RoutineBrainSync(
        brain: brain,
        lookupRoutine: (id) async => null,
      );
      final cell =
          await sync.ingestCompletion(routineId: 'x', date: DateTime(2026, 5, 31));
      expect(cell, isNull);
      expect(await repo.cellCount(), 0);
    });
  });
}
