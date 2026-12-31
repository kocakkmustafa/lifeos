// v2 L3 — hızlı-kayıt → beyin köprüsü sözleşme testleri.
//
// Dürüstlük kilitleri: (1) toplanan tipler (su/kafein/egzersiz/harcama) gün
// içinde ÜST ÜSTE EKLENİR — son kayıt öncekini ezmez (korelasyon motoru
// günlük TOPLAMI görmeli); (2) gün-değeri tipler (uyku/adım) değiştirilir;
// (3) gelir/mood/unknown köprülenmez; (4) provenance userStated (onaydan
// geçmiş beyan) + gün-idempotent id.
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/domain/compute/quick_capture_parser.dart';
import 'package:lifeos/features/brain/capture_brain_bridge.dart';
import 'package:lifeos/features/brain/data/brain_store.dart';
import 'package:lifeos/features/brain/data/in_memory_brain_repository.dart';
import 'package:lifeos/features/brain/data/in_memory_semantic_index.dart';
import 'package:lifeos/features/brain/domain/brain_repository.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/core/privacy/health_value_consent.dart';
import '../../helpers/health_value_gate_fake.dart';

class _FakeRepo implements BrainRepository {
  final Map<String, Cell> cells = {};

  @override
  Future<void> upsertCell(Cell cell) async => cells[cell.id] = cell;

  @override
  Future<Cell?> cellById(String id) async => cells[id];

  @override
  Future<void> upsertEdge(Edge edge) async {}

  @override
  Future<List<Cell>> queryCells({
    LifeDomain? domain,
    CellFamily? family,
    String? kind,
    DateTime? since,
    DateTime? until,
  }) async => cells.values.toList();

  @override
  Future<List<Edge>> edgesOf(String cellId, {EdgeType? type}) async => [];

  @override
  Future<List<Cell>> neighbors(
    String cellId, {
    int hops = 1,
    EdgeType? type,
  }) async => [];

  @override
  Future<void> removeCell(String id) async => cells.remove(id);

  @override
  Future<int> cellCount() async => cells.length;
}

void main() {
  late _FakeRepo repo;
  late CaptureBrainBridge bridge;
  var indexed = 0;
  final day = DateTime(2026, 7, 19, 14, 30); // gün-içi saat — id yine gün olur

  setUp(() {
    repo = _FakeRepo();
    indexed = 0;
    bridge = CaptureBrainBridge(repo, (cell) async => indexed++);
  });

  test('additive: iki su kaydı gün toplamına EKLENİR, ezilmez', () async {
    await bridge.ingest(CaptureType.water, 500, day);
    await bridge.ingest(CaptureType.water, 250, day);

    final cell = repo.cells['water:2026-07-19'];
    expect(cell, isNotNull);
    expect(cell!.data['value'], 750);
    expect(cell.provenance, Provenance.userStated);
    expect(cell.domain, LifeDomain.health);
    expect(indexed, 2);
  });

  test(
    'gün-değeri: ikinci uyku beyanı öncekini DEĞİŞTİRİR (toplamaz)',
    () async {
      await bridge.ingest(CaptureType.sleep, 6, day);
      await bridge.ingest(CaptureType.sleep, 8, day);

      expect(repo.cells['sleep:2026-07-19']!.data['value'], 8);
    },
  );

  test(
    'harcama → finance domain + spending kind, gün içinde toplanır',
    () async {
      await bridge.ingest(CaptureType.expense, 45, day);
      await bridge.ingest(CaptureType.expense, 120, day);

      final cell = repo.cells['spending:guest:2026-07-19'];
      expect(cell, isNotNull);
      expect(cell!.data['value'], 165);
      expect(cell.domain, LifeDomain.finance);
    },
  );

  test('gelir / mood / unknown köprülenmez — hiçbir cell yazılmaz', () async {
    await bridge.ingest(CaptureType.income, 1000, day);
    await bridge.ingest(CaptureType.mood, 4, day);
    await bridge.ingest(CaptureType.unknown, 1, day);

    expect(repo.cells, isEmpty);
    expect(indexed, 0);
  });

  test('farklı günler ayrı cell — id gün-idempotent', () async {
    await bridge.ingest(CaptureType.caffeine, 2, DateTime(2026, 7, 18));
    await bridge.ingest(CaptureType.caffeine, 1, DateTime(2026, 7, 19));

    expect(repo.cells['caffeine:2026-07-18']!.data['value'], 2);
    expect(repo.cells['caffeine:2026-07-19']!.data['value'], 1);
  });

  test(
    'L2-173: without the consent no health measure; the spending goes on',
    () async {
      final asked = bindFakeHealthGate();
      await expectLater(
        bridge.ingest(CaptureType.water, 500, day),
        throwsA(isA<HealthValueNotAllowed>()),
      );
      expect(repo.cells, isEmpty);
      await bridge.ingest(CaptureType.expense, 85, day);
      expect(repo.cells, hasLength(1));
      expect(asked.asked, hasLength(1));
    },
  );

  test('L2-173: a number is taken back without the consent', () async {
    final session = BrainStore(
      repository: InMemoryBrainRepository(),
      index: InMemorySemanticIndex(),
      erase: () async {},
    ).session;
    final own = CaptureBrainBridge(session.repository, (_) async {});
    await own.ingest(CaptureType.water, 500, day, mutationId: 'a');
    await own.ingest(CaptureType.water, 200, day, mutationId: 'b');
    final gate = bindFakeHealthGate();
    await own.withdraw(CaptureType.water, day, 'b');
    expect((await session.repository.queryCells()).single.data['value'], 500);
    expect(gate.asked, isEmpty);
  });
}
