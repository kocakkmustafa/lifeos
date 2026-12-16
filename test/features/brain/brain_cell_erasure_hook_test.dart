// LIFE-099c2b5: tek brain hücresi silinince kalıcı silme kancası çağrılır.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/record_erasure_hook.dart';
import 'package:lifeos/features/brain/data/brain_store.dart';
import 'package:lifeos/features/brain/data/in_memory_brain_repository.dart';
import 'package:lifeos/features/brain/data/in_memory_semantic_index.dart';
import 'package:lifeos/features/brain/domain/cell.dart';

final _day = DateTime(2026, 10, 21);

Cell _cell(String id) => Cell(
  id: id,
  family: CellFamily.measurement,
  domain: LifeDomain.life,
  kind: 'mood',
  label: 'mood',
  occurredAt: _day,
  recordedAt: _day,
  provenance: Provenance.userStated,
  data: const {'value': 1},
);

void main() {
  late InMemoryBrainRepository repo;
  late BrainStore store;
  final erased = <String>[];

  setUp(() async {
    ScopeService.setCurrentUserId(null);
    erased.clear();
    repo = InMemoryBrainRepository();
    store = BrainStore.memory(repository: repo, index: InMemorySemanticIndex());
    await repo.upsertCell(_cell('mood:a'));
    RecordErasureHook.handler = (id) async => erased.add(id);
  });

  tearDown(() {
    RecordErasureHook.handler = null;
    RecordErasureHook.locker = null;
  });

  test('removeCell sonrası kanca o kimlikle çağrılır', () async {
    await store.session.repository.removeCell('mood:a');
    expect(await repo.cellById('mood:a'), isNull);
    expect(erased, ['mood:a']);
  });

  test('kanca fırlatsa da silme düşmez', () async {
    RecordErasureHook.handler = (_) async => throw StateError('boom');
    await store.session.repository.removeCell('mood:a');
    expect(await repo.cellById('mood:a'), isNull);
  });

  test('olmayan hücre: kanca çağrılmaz', () async {
    await store.session.repository.removeCell('mood:yok');
    expect(erased, isEmpty);
  });

  test('silme + kanca kayıt kilidi içinde, kilitlenme yok', () async {
    var inside = false;
    var hookInside = false;
    var calls = 0;
    RecordErasureHook.locker =
        <T>(Iterable<String> ids, Future<T> Function() body) async {
          calls++;
          expect(ids, ['mood:a']);
          inside = true;
          try {
            return await body();
          } finally {
            inside = false;
          }
        };
    RecordErasureHook.handler = (id) async => hookInside = inside;
    await store.session.repository
        .removeCell('mood:a')
        .timeout(const Duration(seconds: 5));
    expect(calls, 1); // tek guard: iç içe değil
    expect(hookInside, isTrue);
  });
}
