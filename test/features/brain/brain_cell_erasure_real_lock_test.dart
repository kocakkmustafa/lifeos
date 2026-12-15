// LIFE-099c2b5: mood hücresi silme, GERÇEK writeGateLock ile (sahte kilit yok).
// Kilitleyici DI'daki (write_gate_runtime.dart) ile aynı kurulur; anahtar
// üretimi `recordEraseLockKey` (üretim kodu), elle kopya yok.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/record_erasure_hook.dart';
import 'package:lifeos/domain/write_gate/write_lock.dart';
import 'package:lifeos/features/brain/data/brain_store.dart';
import 'package:lifeos/features/brain/data/in_memory_brain_repository.dart';
import 'package:lifeos/features/brain/data/in_memory_semantic_index.dart';
import 'package:lifeos/features/brain/domain/cell.dart';

final _day = DateTime(2026, 10, 21);
const _id = 'mood:a';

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
    await repo.upsertCell(_cell(_id));
    // DI ile aynı kurulum (lib/app/di/write_gate_runtime.dart).
    RecordErasureHook.locker =
        <T>(Iterable<String> ids, Future<T> Function() body) =>
            writeGateLock.synchronized(ids.map(recordEraseLockKey), body);
    RecordErasureHook.handler = (id) async => erased.add(id);
  });

  tearDown(() {
    RecordErasureHook.handler = null;
    RecordErasureHook.locker = null;
    expect(writeGateLock.pendingKeyCount, 0);
  });

  test('(a) tutucu erase anahtarını tutarken removeCell bekler, bırakınca '
      'siler ve erased işaretler', () async {
    final held = Completer<void>();
    final release = Completer<void>();
    final holder = writeGateLock.synchronized(
      [recordEraseLockKey(_id)],
      () async {
        held.complete();
        await release.future;
      },
    );
    await held.future;

    var done = false;
    final removing = store.session.repository.removeCell(_id).then((_) {
      done = true;
    });
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(done, isFalse, reason: 'removeCell kilitte beklemeli');
    expect(await repo.cellById(_id), isNotNull);
    expect(erased, isEmpty);

    release.complete();
    await holder;
    await removing.timeout(const Duration(seconds: 5));
    expect(done, isTrue);
    expect(await repo.cellById(_id), isNull);
    expect(erased, [_id]);
  });

  test('(b) silme sonrası kilit altında yeniden okuma silinmiş görür, '
      'diriltme yok', () async {
    await store.session.repository.removeCell(_id);
    final reread = await writeGateLock.synchronized([
      recordEraseLockKey(_id),
    ], () => repo.cellById(_id));
    expect(reread, isNull);
    expect(erased, [_id]);
    expect(await store.session.repository.cellById(_id), isNull);
  });
}
