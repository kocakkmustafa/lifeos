// LIFE-P0-04b: odak alanı seçimi Bugün sırasını etkiler; boşken sıra DEĞİŞMEZ;
// seçim değişince kartlar yeniden hesaplanır.
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/app/di/repository_providers.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/domain/capture/capture_candidate.dart';
import 'package:lifeos/domain/today/priority/today_focus.dart';
import 'package:lifeos/features/today/domain/quick_capture_providers.dart';
import 'package:lifeos/features/today/domain/today_focus_providers.dart';
import 'package:lifeos/features/today/domain/today_priority_providers.dart';

import '../../support/in_memory_capture_candidate_store.dart';
import '../../support/in_memory_today_focus_store.dart';

CaptureCandidate _item(CandidateKind kind, String raw, int dayOffset) {
  final n = DateTime.now();
  return CaptureCandidate(
    kind: kind,
    raw: raw,
    date: DateTime(n.year, n.month, n.day + dayOffset),
    status: CandidateStatus.confirmed,
    provenance: SourceProvenance(
      source: CaptureSource.userManual,
      sourceRef: raw,
      createdAt: n,
      confidence: 1,
      userConfirmed: true,
      confirmedAt: n,
    ),
  );
}

Future<List<String>> order(ProviderContainer c) async => [
  for (final card in await c.read(todayPriorityCardsProvider.future))
    card.candidate.raw,
];

void main() {
  tearDown(() => ScopeService.setCurrentUserId(null));

  Future<(ProviderContainer, InMemoryTodayFocusStore)> setup([
    Set<TodayFocusArea> initial = const {},
  ]) async {
    ScopeService.setCurrentUserId('focus-user');
    final cands = InMemoryCaptureCandidateStore();
    final owner = currentCaptureOwnerRef();
    // Garanti yarın bitiyor, fatura 2 gün sonra: genel sırada fatura önde.
    await cands.write(_item(CandidateKind.bill, 'fatura', 2), ownerRef: owner);
    await cands.write(
      _item(CandidateKind.warranty, 'garanti', 1),
      ownerRef: owner,
    );
    final focus = InMemoryTodayFocusStore(initial);
    final container = ProviderContainer(
      overrides: [
        captureCandidateStoreProvider.overrideWithValue(cands),
        todayFocusStoreProvider.overrideWithValue(focus),
      ],
    );
    addTearDown(container.dispose);
    container.listen(todayPriorityCardsProvider, (_, _) {});
    return (container, focus);
  }

  test('boş seçim: mevcut genel sıralama (fatura, garanti)', () async {
    final (c, _) = await setup();
    expect(await order(c), ['fatura', 'garanti']);
  });

  test('saklanan odak (garanti) garantiyi öne alır', () async {
    final (c, _) = await setup({TodayFocusArea.warranties});
    expect(await order(c), ['garanti', 'fatura']);
  });

  test(
    'odak değişince kartlar yeniden hesaplanır; boşa dönünce sıra eski',
    () async {
      final (c, focus) = await setup();
      expect(await order(c), ['fatura', 'garanti']);

      await c.read(todayFocusAreasProvider.notifier).save({
        TodayFocusArea.warranties,
      });
      expect(focus.current, {TodayFocusArea.warranties});
      expect(await order(c), ['garanti', 'fatura']);

      await c.read(todayFocusAreasProvider.notifier).save(const {});
      expect(focus.current, isEmpty);
      expect(await order(c), ['fatura', 'garanti']);
    },
  );

  test('ilk-okuma yarışı: yavaş okuma yazılan değeri ezmez', () async {
    final gate = Completer<void>();
    final store = _SlowStore(gate.future);
    final c = ProviderContainer(
      overrides: [todayFocusStoreProvider.overrideWithValue(store)],
    );
    addTearDown(c.dispose);
    c.listen(todayFocusAreasProvider, (_, _) {});
    // Sağlayıcı ilk kez save ile kurulur; build()'in read'i hâlâ bekliyor.
    await c.read(todayFocusAreasProvider.notifier).save({TodayFocusArea.bills});
    gate.complete();
    expect(await c.read(todayFocusAreasProvider.future), {
      TodayFocusArea.bills,
    });
  });

  test('sahip değişince yeniden okunur: A seçimi B\'de görünmez', () async {
    ScopeService.setCurrentUserId('focus-a');
    final store = _OwnerScopedStore();
    final c = ProviderContainer(
      overrides: [todayFocusStoreProvider.overrideWithValue(store)],
    );
    addTearDown(c.dispose);
    c.listen(todayFocusAreasProvider, (_, _) {});
    await c.read(todayFocusAreasProvider.future);
    await c.read(todayFocusAreasProvider.notifier).save({
      TodayFocusArea.appointments,
    });
    expect(c.read(todayFocusAreasProvider).value, {
      TodayFocusArea.appointments,
    });

    ScopeService.setCurrentUserId('focus-b');
    expect(await c.read(todayFocusAreasProvider.future), isEmpty);
    ScopeService.setCurrentUserId('focus-a');
    expect(await c.read(todayFocusAreasProvider.future), {
      TodayFocusArea.appointments,
    });
  });

  test('store.read() fırlatırsa boş küme; kartlar yine hesaplanır', () async {
    ScopeService.setCurrentUserId('focus-throw');
    final cands = InMemoryCaptureCandidateStore();
    await cands.write(
      _item(CandidateKind.bill, 'fatura', 2),
      ownerRef: currentCaptureOwnerRef(),
    );
    final c = ProviderContainer(
      overrides: [
        captureCandidateStoreProvider.overrideWithValue(cands),
        todayFocusStoreProvider.overrideWithValue(_ThrowingStore()),
      ],
    );
    addTearDown(c.dispose);
    c.listen(todayPriorityCardsProvider, (_, _) {});
    expect(await c.read(todayFocusAreasProvider.future), isEmpty);
    expect(await order(c), ['fatura']);
  });
}

class _SlowStore extends InMemoryTodayFocusStore {
  _SlowStore(this._gate);
  final Future<void> _gate;
  @override
  Future<Set<TodayFocusArea>> read() async {
    await _gate;
    return const {}; // eski (yazımdan önceki) değer
  }
}

class _OwnerScopedStore implements TodayFocusStore {
  final _byOwner = <String, Set<TodayFocusArea>>{};
  @override
  Future<Set<TodayFocusArea>> read() async => {
    ...?_byOwner[currentCaptureOwnerRef()],
  };
  @override
  Future<void> write(Set<TodayFocusArea> areas) async =>
      _byOwner[currentCaptureOwnerRef()] = {...areas};
}

class _ThrowingStore implements TodayFocusStore {
  @override
  Future<Set<TodayFocusArea>> read() async => throw StateError('disk');
  @override
  Future<void> write(Set<TodayFocusArea> areas) async =>
      throw StateError('disk');
}
