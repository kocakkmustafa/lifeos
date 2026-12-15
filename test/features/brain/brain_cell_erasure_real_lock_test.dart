// LIFE-099c2b5: mood hücresi silme, GERÇEK writeGateLock ile (sahte kilit yok).
// Kilitleyici DI'daki (write_gate_runtime.dart) ile aynı kurulur; anahtar
// üretimi `recordEraseLockKey` (üretim kodu), elle kopya yok.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/di/write_gate_runtime.dart';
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
    // Üretim bağlaması (DI'nın kullandığı işlev).
    RecordErasureHook.locker = recordEraseLocker;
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

  test(
    '(a2) kilit beklerken hesap değişir: hücre silinmez, erased boş',
    () async {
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
      final repository = store.session.repository;
      final removing = repository.removeCell(_id);
      final outcome = expectLater(
        removing,
        throwsA(isA<BrainOperationCancelled>()),
      );
      await Future<void>.delayed(const Duration(milliseconds: 20));
      ScopeService.setCurrentUserId('user-b');
      release.complete();
      await holder;
      await outcome;
      expect(await repo.cellById(_id), isNotNull);
      expect(erased, isEmpty);
    },
  );

  test(
    '(b2) silme sonrası hesap değişir: hücre silinmiş, erased çağrılır',
    () async {
      final gated = _AfterRemoveRepo(repo, () {
        ScopeService.setCurrentUserId('user-b');
      });
      final s = BrainStore.memory(
        repository: gated,
        index: InMemorySemanticIndex(),
      );
      await expectLater(
        s.session.repository.removeCell(_id),
        throwsA(isA<BrainOperationCancelled>()),
      );
      expect(await repo.cellById(_id), isNull);
      expect(erased, [_id]);
    },
  );

  test('(c) _repo.removeCell fırlatırsa erased çağrılmaz', () async {
    final s = BrainStore.memory(
      repository: _ThrowingRemoveRepo(repo),
      index: InMemorySemanticIndex(),
    );
    await expectLater(
      s.session.repository.removeCell(_id),
      throwsA(isA<StateError>()),
    );
    expect(await repo.cellById(_id), isNotNull);
    expect(erased, isEmpty);
  });

  test('(d) rakip kilit altında geri yazar; removeCell kilidi bekleyip '
      'ardından siler: guard yoksa geri yazım silmeyi ezer', () async {
    final held = Completer<void>();
    final release = Completer<void>();
    final rival = writeGateLock.synchronized(
      [recordEraseLockKey(_id)],
      () async {
        held.complete();
        await release.future;
        await repo.upsertCell(_cell(_id)); // Recovery benzeri geri yazım
      },
    );
    await held.future;
    // Hücre yerinde; silme kilitsiz ilerleseydi hemen silinir, rakibin geri
    // yazımı onu diriltirdi.
    final removing = store.session.repository.removeCell(_id);
    await Future<void>.delayed(const Duration(milliseconds: 50));
    release.complete();
    await rival;
    await removing.timeout(const Duration(seconds: 5));
    expect(await repo.cellById(_id), isNull);
    expect(erased, [_id]);
  });

  test(
    'iptal sonrası indeks hücreyi içermez (silme + vektör aynı kira)',
    () async {
      final index = InMemorySemanticIndex();
      await index.put(_id, [1, 0]);
      final gated = _AfterRemoveRepo(repo, () {
        ScopeService.setCurrentUserId('user-b');
      });
      final s = BrainStore.memory(repository: gated, index: index);
      await expectLater(
        s.session.repository.removeCell(_id),
        throwsA(isA<BrainOperationCancelled>()),
      );
      expect(await repo.cellById(_id), isNull);
      expect(await index.size(), 0);
      expect(erased, [_id]);
    },
  );
}

class _AfterRemoveRepo extends InMemoryBrainRepository {
  _AfterRemoveRepo(this._inner, this._after);
  final InMemoryBrainRepository _inner;
  final void Function() _after;
  @override
  Future<Cell?> cellById(String id) => _inner.cellById(id);
  @override
  Future<void> removeCell(String id) async {
    await _inner.removeCell(id);
    _after();
  }
}

class _ThrowingRemoveRepo extends InMemoryBrainRepository {
  _ThrowingRemoveRepo(this._inner);
  final InMemoryBrainRepository _inner;
  @override
  Future<Cell?> cellById(String id) => _inner.cellById(id);
  @override
  Future<void> removeCell(String id) async => throw StateError('disk');
}
