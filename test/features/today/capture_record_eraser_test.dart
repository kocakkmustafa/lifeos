// LIFE-UI-11 — tek silme API'si: her kayıt türü için "silindikten sonra hiçbir
// depoda kalmıyor". Yazma GERÇEK CaptureCommitService + QuickCaptureApplyService
// ile yapılır; sink'ler üretimdeki biçimi (Hive girişi, Drift işlemi, AD-06
// günlüğü, beyin hücreleri) aynı bellek dünyasına yazar.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/services/account_switch_barrier.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/health_entry_store.dart';
import 'package:lifeos/core/storage/capture_erase_intents.dart';
import 'package:lifeos/core/storage/record_erasure_hook.dart';
import 'package:lifeos/domain/write_gate/write_lock.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/finance/data/models/finance_models.dart';
import 'package:lifeos/features/finance/domain/finance_owner_scope.dart';
import 'package:lifeos/features/today/data/models/daily_entry.dart';
import 'package:lifeos/features/today/domain/capture_record_eraser.dart';

import '../../support/capture_world.dart';

void main() {
  late CaptureWorld w;
  late CaptureRecordEraser eraser;
  setUp(() {
    w = CaptureWorld();
    eraser = CaptureRecordEraser(w);
  });

  Future<void> eraseAndProve(CaptureRecordSpec spec) async {
    expect(await eraser.traces(spec), isNotEmpty, reason: 'önce iz var');
    expect(await eraser.erase(spec), CaptureEraseOutcome.erased);
    expect(await eraser.traces(spec), isEmpty);
    expect(
      await w.empty,
      isTrue,
      reason:
          'hive=${w.health.length} fin=${w.finance.length} drift=${w.drift} '
          'journal=${w.journal} cand=${w.candidates.length} '
          'brain=${await w.brainCount}',
    );
  }

  test('su: Hive girişi + beyin günü + aday birlikte silinir', () async {
    final s = await w.write('250 ml su içtim');
    expect(s, hasLength(1));
    expect(s.single.kind, EraseKind.water);
    expect(w.health, hasLength(1));
    expect(await w.brainCount, 1);
    await eraseAndProve(s.single);
  });

  test(
    'su: iki kayıttan biri silinince diğeri ve toplam tutarlı kalır',
    () async {
      final a = await w.write('250 ml su içtim');
      final b = await w.write('500 ml su içtim');
      expect(await eraser.erase(a.single), CaptureEraseOutcome.erased);
      expect(w.health.single.value, 500);
      expect(w.candidates.length, 1);
      final cell = (await w.brain.cellById('water:$captureDayKey'))!;
      expect(cell.data['value'], 500);
      expect(await eraser.erase(b.single), CaptureEraseOutcome.erased);
      expect(await w.empty, isTrue);
    },
  );

  test('L2-100: water told in a story stays in the day when the quick entry '
      'beside it is erased, and is no trace of it', () async {
    final s = await w.write('250 ml su içtim');
    final cell = (await w.brain.cellById('water:$captureDayKey'))!;
    await w.brain.upsertCell(
      cell.copyWith(
        data: {
          ...cell.data,
          'value': 2250,
          'story': {'s-1': 2000},
        },
      ),
    );
    expect(await eraser.erase(s.single), CaptureEraseOutcome.erased);
    expect(await eraser.traces(s.single), isEmpty);
    final left = (await w.brain.cellById('water:$captureDayKey'))!;
    expect(left.data['value'], 2000);
    expect(left.data['story'], {'s-1': 2000});
  });

  test('L2-100: a day whose sleep a story told keeps it when an older quick '
      'entry is erased; the day is decided again', () async {
    final s = await w.write('6 saat uyudum');
    final cell = (await w.brain.cellById('sleep:$captureDayKey'))!;
    await w.brain.upsertCell(
      cell.copyWith(
        data: {
          ...cell.data,
          'value': 8,
          'story': {'s-1': 8},
        },
      ),
    );
    final told = HealthEntryStore.changes.value;
    expect(await eraser.erase(s.single), CaptureEraseOutcome.erased);
    expect(await eraser.traces(s.single), isEmpty);
    expect((await w.brain.cellById('sleep:$captureDayKey'))!.data['value'], 8);
    expect(HealthEntryStore.changes.value, greaterThan(told));
  });

  test('LIFE-099c2b1: kalıcı silme silinen kaydın ters bilgisini temizler '
      '(kanca silinen kimlikle çağrılır)', () async {
    final erased = <String>[];
    RecordErasureHook.handler = (id) async => erased.add(id);
    addTearDown(() => RecordErasureHook.handler = null);
    final s = await w.write('250 ml su içtim');
    final id = w.health.single.id;
    expect(await eraser.erase(s.single), CaptureEraseOutcome.erased);
    expect(erased, [id]);
  });

  test('LIFE-099c2b2: silme + kanca kayıt kilidi altında çalışır', () async {
    final guarded = <String>[];
    var inside = false;
    var hookInside = false;
    RecordErasureHook.locker =
        <T>(Iterable<String> ids, Future<T> Function() body) async {
          guarded.addAll(ids);
          inside = true;
          try {
            return await body();
          } finally {
            inside = false;
          }
        };
    RecordErasureHook.handler = (id) async => hookInside = inside;
    addTearDown(() {
      RecordErasureHook.locker = null;
      RecordErasureHook.handler = null;
    });
    final s = await w.write('250 ml su içtim');
    final id = w.health.single.id;
    // The save locks its day cell too (L2-100); here only the erase counts.
    expect(guarded, ['cell:water:$captureDayKey']);
    guarded.clear();
    expect(await eraser.erase(s.single), CaptureEraseOutcome.erased);
    expect(guarded, [id, 'cell:water:$captureDayKey'], reason: 'kayıt → hücre');
    expect(hookInside, isTrue);
  });

  // Kilit beklenirken hesap değişir: silme yeni hesabı çözerdi, yapılmamalı.
  Future<List<String>> switchAccountWhileLocked() async {
    final hooked = <String>[];
    final before = ScopeService.currentUserId();
    RecordErasureHook.locker =
        <T>(Iterable<String> ids, Future<T> Function() body) async {
          ScopeService.setCurrentUserId('other-owner');
          return body();
        };
    RecordErasureHook.handler = (id) async => hooked.add(id);
    addTearDown(() {
      RecordErasureHook.locker = null;
      RecordErasureHook.handler = null;
      ScopeService.setCurrentUserId(before);
    });
    return hooked;
  }

  test('LIFE-099c2b2: kilit beklerken hesap değişirse su silinmez '
      '(blocked, kanca çağrılmaz)', () async {
    final s = await w.write('250 ml su içtim');
    final hooked = await switchAccountWhileLocked();
    expect(await eraser.erase(s.single), CaptureEraseOutcome.blocked);
    expect(w.health, hasLength(1));
    expect(await w.brainCount, 1);
    expect(w.candidates, hasLength(1));
    expect(hooked, isEmpty);
  });

  test('LIFE-099c2b2: kilit beklerken hesap değişirse gelir silinmez '
      '(blocked, kanca çağrılmaz)', () async {
    final s = await w.write('maaş 30000 ₺ yattı');
    final hooked = await switchAccountWhileLocked();
    expect(await eraser.erase(s.single), CaptureEraseOutcome.blocked);
    expect(w.finance, hasLength(1));
    expect(w.drift, hasLength(1));
    expect(w.candidates, hasLength(1));
    expect(hooked, isEmpty);
  });

  test('LIFE-099c2b2: kilit beklerken hesap değişirse harcama silinmez ve '
      'beyin katkısı düşülmez', () async {
    final s = await w.write('market 450 ₺ harcadım');
    final before = await w.brainCount;
    expect(before, 1);
    final hooked = await switchAccountWhileLocked();
    expect(await eraser.erase(s.single), CaptureEraseOutcome.blocked);
    expect(w.finance, hasLength(1));
    expect(await w.brainCount, before, reason: 'katkı korunmalı');
    expect(hooked, isEmpty);
  });

  test('LIFE-099c2b2: kilit beklerken hesap değişirse tahlil silinmez '
      '(blocked, kanca çağrılmaz)', () async {
    w.labs['lab-1'] = {'id': 'lab-1', 'markerId': 'hb', 'value': 13.5};
    final hooked = await switchAccountWhileLocked();
    final spec = CaptureRecordSpec(
      kind: EraseKind.lab,
      day: captureDay,
      labId: 'lab-1',
    );
    expect(await eraser.erase(spec), CaptureEraseOutcome.blocked);
    expect(w.labs, contains('lab-1'));
    expect(hooked, isEmpty);
  });

  test('uyku: Hive girişi + beyin günü + aday', () async {
    final s = await w.write('7 saat uyudum');
    expect(s.single.kind, EraseKind.sleep);
    expect(w.health.single.value, 420);
    await eraseAndProve(s.single);
  });

  test(
    'harcama: Hive + Drift + AD-06 günlüğü + beyin katkısı + aday',
    () async {
      final s = await w.write('market 450 ₺ harcadım');
      expect(s.single.kind, EraseKind.expense);
      expect(w.drift, hasLength(1));
      expect(w.journal, hasLength(1));
      expect(await w.brainCount, 1);
      await eraseAndProve(s.single);
    },
  );

  test('harcama: iki katkıdan biri silinince diğeri korunur', () async {
    final a = await w.write('market 450 ₺ harcadım');
    final b = await w.write('taksi 120 ₺ harcadım');
    expect(await eraser.erase(a.single), CaptureEraseOutcome.erased);
    expect(w.finance.single.amount, 120);
    expect(w.drift, hasLength(1));
    final cell = (await w.brain.cellById(captureSpendingId))!;
    expect(cell.data['value'], 120);
    expect((cell.data['contributions'] as Map).length, 1);
    expect(await eraser.erase(b.single), CaptureEraseOutcome.erased);
    expect(await w.empty, isTrue);
  });

  test('harcama: silme adımı fırlatırsa yeniden deneme tamamlar, çift düşme '
      'olmaz', () async {
    final a = await w.write('market 450 ₺ harcadım');
    final b = await w.write('taksi 120 ₺ harcadım');
    final flaky = _FlakyBrain(w)..failDelete = true;
    final e = CaptureRecordEraser(flaky);
    await expectLater(e.erase(a.single), throwsA(isA<StateError>()));
    expect(w.finance, hasLength(2), reason: 'kayıt durur');
    var cell = (await w.brain.cellById(captureSpendingId))!;
    expect(cell.data['value'], 120, reason: 'katkı önceden düşüldü');
    flaky.failDelete = false;
    expect(await e.erase(a.single), CaptureEraseOutcome.erased);
    expect(w.finance.single.amount, 120);
    cell = (await w.brain.cellById(captureSpendingId))!;
    expect(cell.data['value'], 120);
    expect((cell.data['contributions'] as Map).length, 1);
    expect(await e.traces(a.single), isEmpty);
    expect(await e.erase(b.single), CaptureEraseOutcome.erased);
    expect(await w.empty, isTrue);
  });

  test('harcama: defterli yolda beyin yazımı çökerse yeniden deneme çift '
      'düşme olmadan tamamlanır', () async {
    final a = await w.write('market 450 ₺ harcadım');
    final b = await w.write('taksi 120 ₺ harcadım');
    final flaky = _FlakyBrain(w)..failPut = true;
    final e = CaptureRecordEraser(flaky);
    await expectLater(e.erase(a.single), throwsA(isA<StateError>()));
    expect(w.finance, hasLength(2), reason: 'kayıt durur');
    flaky.failPut = false;
    expect(await e.erase(a.single), CaptureEraseOutcome.erased);
    expect(w.finance.single.amount, 120);
    final cell = (await w.brain.cellById(captureSpendingId))!;
    expect(cell.data['value'], 120, reason: 'çift düşme yok');
    expect((cell.data['contributions'] as Map).length, 1);
    expect(await e.erase(b.single), CaptureEraseOutcome.erased);
    expect(await w.empty, isTrue);
  });

  // Eski (deftersiz, toplamlı) harcama hücresi: katkı defterini söker.
  // GERÇEK anahtarlı kilit (DI ile aynı bağlama): kayıt kilidi `erase:<id>`,
  // hücre kilidi `erase:cell:<id>`.
  void sequentialLocker() {
    final lock = KeyedFifoLock();
    RecordErasureHook.locker =
        <T>(Iterable<String> ids, Future<T> Function() body) =>
            lock.synchronized(ids.map(recordEraseLockKey), body);
    addTearDown(() => RecordErasureHook.locker = null);
  }

  Future<void> stripLedger() async {
    final c = (await w.brain.cellById(captureSpendingId))!;
    await w.putBrainCell(
      c.copyWith(
        data: {
          for (final e in c.data.entries)
            if (e.key != 'contributions' && e.key != 'base') e.key: e.value,
        },
      ),
    );
  }

  test('harcama: deftersiz hücrede normal silme toplamı düşürür', () async {
    final a = await w.write('market 450 ₺ harcadım');
    final b = await w.write('taksi 120 ₺ harcadım');
    await stripLedger();
    expect(await eraser.erase(a.single), CaptureEraseOutcome.erased);
    expect(w.finance.single.amount, 120);
    final cell = (await w.brain.cellById(captureSpendingId))!;
    expect(cell.data['value'], 120);
    expect(cell.data['contributions'], isNull);
    expect(await eraser.erase(b.single), CaptureEraseOutcome.erased);
    expect(await w.empty, isTrue);
  });

  test('harcama: deftersiz hücrede kilit beklerken hesap değişirse blocked, '
      'toplam ve kayıt yerinde', () async {
    final a = await w.write('market 450 ₺ harcadım');
    await w.write('taksi 120 ₺ harcadım');
    await stripLedger();
    final owner = ScopeService.currentUserId();
    final hooked = await switchAccountWhileLocked();
    expect(await eraser.erase(a.single), CaptureEraseOutcome.blocked);
    ScopeService.setCurrentUserId(owner);
    expect(w.finance, hasLength(2));
    final cell = (await w.brain.cellById(captureSpendingId))!;
    expect(cell.data['value'], 570);
    expect(hooked, isEmpty);
  });

  test('harcama: deftersiz hücrede düşüm kilit gövdesinde ve kayıt silindikten '
      'sonra yapılır', () async {
    final a = await w.write('market 450 ₺ harcadım');
    await w.write('taksi 120 ₺ harcadım');
    await stripLedger();
    var inside = false;
    RecordErasureHook.locker =
        <T>(Iterable<String> ids, Future<T> Function() body) async {
          inside = true;
          try {
            return await body();
          } finally {
            inside = false;
          }
        };
    addTearDown(() => RecordErasureHook.locker = null);
    final flaky = _FlakyBrain(w);
    var puts = 0;
    var putInside = false;
    var financeAtPut = -1;
    flaky.onBrainWrite = () {
      puts++;
      putInside = inside;
      financeAtPut = w.finance.length;
    };
    final e = CaptureRecordEraser(flaky);
    expect(await e.erase(a.single), CaptureEraseOutcome.erased);
    expect(puts, 1);
    expect(putInside, isTrue, reason: 'düşüm kilit gövdesinde');
    expect(financeAtPut, 1, reason: 'önce kayıt silindi, sonra düşüm');
  });

  test('LIFE-099c2b2: eşzamanlı iki erase deftersiz hücrede toplamı yalnız '
      'bir kez düşürür', () async {
    final a = await w.write('market 450 ₺ harcadım');
    await w.write('taksi 120 ₺ harcadım');
    await stripLedger();
    sequentialLocker();
    final r = await Future.wait([
      eraser.erase(a.single),
      eraser.erase(a.single),
    ]);
    expect(
      r,
      unorderedEquals([
        CaptureEraseOutcome.erased,
        CaptureEraseOutcome.notFound,
      ]),
    );
    expect(w.finance, hasLength(1));
    final cell = (await w.brain.cellById(captureSpendingId))!;
    expect(cell.data['value'], 120, reason: 'ikinci düşüm yok');
  });

  test('LIFE-099c2b2: deftersiz yolda erased kancası düşümden önce çağrılır; '
      'düşüm çökerse de çağrılmıştır, yeniden deneme çift düşmez', () async {
    final a = await w.write('market 450 ₺ harcadım');
    await w.write('taksi 120 ₺ harcadım');
    await stripLedger();
    final id = w.finance.firstWhere((e) => e.amount == 450).id;
    final hooked = <String>[];
    RecordErasureHook.handler = (i) async => hooked.add(i);
    addTearDown(() => RecordErasureHook.handler = null);
    final flaky = _FlakyBrain(w)..failPut = true;
    final e = CaptureRecordEraser(flaky);
    await expectLater(e.erase(a.single), throwsA(isA<StateError>()));
    expect(w.finance, hasLength(1), reason: 'kayıt silindi');
    expect(hooked, [id], reason: 'düşüm çökse de kanca çağrıldı');
    flaky.failPut = false;
    expect(await e.erase(a.single), CaptureEraseOutcome.notFound);
    expect(hooked, [id]);
    final cell = (await w.brain.cellById(captureSpendingId))!;
    expect(cell.data['value'], 570, reason: 'kabul edilen risk: toplam fazla');
  });

  test('LIFE-099c2b2: defter kararı kilit gövdesinde tazedir (başladıktan '
      'sonra hücre deftersiz olursa deftersiz sıra izlenir)', () async {
    final a = await w.write('market 450 ₺ harcadım');
    await w.write('taksi 120 ₺ harcadım');
    RecordErasureHook.locker =
        <T>(Iterable<String> ids, Future<T> Function() body) async {
          await stripLedger(); // erase başladı, gövdeden önce durum değişti
          return body();
        };
    addTearDown(() => RecordErasureHook.locker = null);
    final flaky = _FlakyBrain(w);
    var financeAtPut = -1;
    flaky.onBrainWrite = () => financeAtPut = w.finance.length;
    final e = CaptureRecordEraser(flaky);
    expect(await e.erase(a.single), CaptureEraseOutcome.erased);
    expect(financeAtPut, 1, reason: 'deftersiz: önce silme, sonra düşüm');
    expect((await w.brain.cellById(captureSpendingId))!.data['value'], 120);
  });

  // ── K1: paylaşılan gün hücresi, hücre anahtarlı kilit ──
  test('LIFE-099c2b2 K1: aynı gün iki farklı harcama eşzamanlı silinince '
      'defterli hücrede iki katkı da düşülür', () async {
    final a = await w.write('market 450 ₺ harcadım');
    final b = await w.write('taksi 120 ₺ harcadım');
    await w.write('kahve 30 ₺ harcadım');
    sequentialLocker();
    final e = CaptureRecordEraser(_GateBrain(w)..slowFirstPut = true);
    final r = await Future.wait([
      e.erase(a.single),
      e.erase(b.single),
    ]).timeout(const Duration(seconds: 5));
    expect(r, everyElement(CaptureEraseOutcome.erased));
    final cell = (await w.brain.cellById(captureSpendingId))!;
    expect(cell.data['value'], 30);
    expect((cell.data['contributions'] as Map).keys, [w.finance.single.id]);
  });

  test('LIFE-099c2b2 K1: aynı gün iki farklı harcama eşzamanlı silinince '
      'deftersiz hücrede toplam iki tutar kadar düşer', () async {
    final a = await w.write('market 450 ₺ harcadım');
    final b = await w.write('taksi 120 ₺ harcadım');
    await w.write('kahve 30 ₺ harcadım');
    await stripLedger();
    sequentialLocker();
    final e = CaptureRecordEraser(_GateBrain(w)..slowFirstPut = true);
    final r = await Future.wait([
      e.erase(a.single),
      e.erase(b.single),
    ]).timeout(const Duration(seconds: 5));
    expect(r, everyElement(CaptureEraseOutcome.erased));
    expect((await w.brain.cellById(captureSpendingId))!.data['value'], 30);
  });

  test('LIFE-099c2b2 K1: su gün hücresi eşzamanlı iki farklı giriş '
      'silinince doğru kalan toplamda kalır', () async {
    final a = await w.write('250 ml su içtim');
    final b = await w.write('500 ml su içtim');
    await w.write('100 ml su içtim');
    sequentialLocker();
    final bId = w.health.firstWhere((x) => x.value == 500).id;
    final g = _GateBrain(w)
      ..slowFirstPut = true
      ..slowDeleteIds = {bId};
    final e = CaptureRecordEraser(g);
    final r = await Future.wait([
      e.erase(a.single),
      e.erase(b.single),
    ]).timeout(const Duration(seconds: 5));
    expect(r, everyElement(CaptureEraseOutcome.erased));
    expect(
      (await w.brain.cellById('water:$captureDayKey'))!.data['value'],
      100,
    );
  });

  // ── YENİ-66a: bariyer üzerinden geçiş süren silmeyi bekler ──
  test('YENİ-66a: silme sürerken bariyerden hesap geçişi silmeyi bekler, '
      'eski hesapta silme tam biter', () async {
    final a = await w.write('250 ml su içtim');
    await w.write('500 ml su içtim');
    final before = ScopeService.currentUserId();
    addTearDown(() {
      AccountSwitchBarrier.debugReset();
      ScopeService.setCurrentUserId(before);
    });
    FutureOr<void> switched;
    String? scopeAtSwitchCall;
    final g = _GateBrain(w)
      ..afterDeleteHealth = () {
        // Auth dinleyicisi kök bölgede koşar (silmenin bariyer bölgesi dışı).
        Zone.root.run(() {
          switched = AccountSwitchBarrier.switchTo('other-owner');
          scopeAtSwitchCall = ScopeService.currentUserId();
        });
      };
    final r = await CaptureRecordEraser(
      g,
    ).erase(a.single).timeout(const Duration(seconds: 5));
    expect(scopeAtSwitchCall, before, reason: 'geçiş silme bitene dek bekler');
    expect(r, CaptureEraseOutcome.erased);
    expect(w.health, hasLength(1));
    expect(
      (await w.brain.cellById('water:$captureDayKey'))!.data['value'],
      500,
      reason: 'gün hücresi eski hesapta yeniden hesaplandı',
    );
    expect(w.candidates, hasLength(1), reason: 'aday silindi');
    await switched;
    expect(ScopeService.currentUserId(), 'other-owner');
    expect(AccountSwitchBarrier.timeoutCount, 0);
  });

  // ── K2(c): ilk yazmadan sonra hesap değişirse yazılmaz (interrupted) ──
  test('LIFE-099c2b2 K2c: su girişi silindikten sonra hesap değişirse '
      'interrupted, hücreye dokunulmaz', () async {
    final a = await w.write('250 ml su içtim');
    await w.write('500 ml su içtim');
    final before = ScopeService.currentUserId();
    addTearDown(() => ScopeService.setCurrentUserId(before));
    final g = _GateBrain(w)
      ..afterDeleteHealth = () => ScopeService.setCurrentUserId('other-owner');
    final r = await CaptureRecordEraser(
      g,
    ).erase(a.single).timeout(const Duration(seconds: 5));
    expect(r, CaptureEraseOutcome.interrupted);
    expect(w.health, hasLength(1), reason: 'giriş silinmişti');
    expect(
      (await w.brain.cellById('water:$captureDayKey'))!.data['value'],
      750,
      reason: 'yeniden hesap yazılmadı',
    );
    expect(w.candidates, hasLength(2), reason: 'aday silinmedi');
  });

  test('LIFE-099c2b2 K2c: deftersiz harcamada kayıt silindikten sonra hesap '
      'değişirse yeni hesabın spending hücresi değişmez', () async {
    final a = await w.write('market 450 ₺ harcadım');
    await w.write('taksi 120 ₺ harcadım');
    await stripLedger();
    final before = ScopeService.currentUserId();
    addTearDown(() => ScopeService.setCurrentUserId(before));
    // Bellek dünyasında hücre kimliği hesapla değişmez; "yeni hesabın hücresi"
    // eski kimliğe sabitlenir: korumasız kod ona yazardı.
    final cid = captureSpendingId;
    final g = _GateBrain(w)
      ..pinnedSpendingId = cid
      ..afterDeleteFinance = () => ScopeService.setCurrentUserId('other-owner');
    final r = await CaptureRecordEraser(
      g,
    ).erase(a.single).timeout(const Duration(seconds: 5));
    expect(r, CaptureEraseOutcome.interrupted);
    expect(w.finance, hasLength(1));
    expect((await w.brain.cellById(cid))!.data['value'], 570);
  });

  void switchBeforeSecondSubWrite(_GateBrain g) {
    g.beforeFinanceSubWrite = (n) {
      if (n == 2) ScopeService.setCurrentUserId('other-owner');
    };
  }

  test('LIFE-099c2b2 K2c: gelirde 1. alt yazmadan sonra hesap değişirse '
      '2./3. alt yazma yapılmaz (interrupted, candidateId boş)', () async {
    final s = (await w.write('maaş 30000 ₺ yattı')).single;
    final noCandidate = CaptureRecordSpec(
      kind: s.kind,
      day: s.day,
      amount: s.amount,
      raw: s.raw,
    );
    final before = ScopeService.currentUserId();
    addTearDown(() => ScopeService.setCurrentUserId(before));
    final g = _GateBrain(w);
    switchBeforeSecondSubWrite(g);
    final r = await CaptureRecordEraser(
      g,
    ).erase(noCandidate).timeout(const Duration(seconds: 5));
    expect(r, CaptureEraseOutcome.interrupted);
    expect(w.drift, isEmpty, reason: '1. alt yazma yapılmıştı');
    expect(w.finance, hasLength(1), reason: '2. alt yazma yapılmaz');
    expect(w.candidates, hasLength(1));
  });

  test('LIFE-099c2b2 K2c: defterli harcamada 1. alt yazmadan sonra hesap '
      'değişirse 2./3. alt yazma yapılmaz (interrupted)', () async {
    final s = await w.write('market 450 ₺ harcadım');
    await w.write('taksi 120 ₺ harcadım');
    final before = ScopeService.currentUserId();
    addTearDown(() => ScopeService.setCurrentUserId(before));
    final g = _GateBrain(w);
    switchBeforeSecondSubWrite(g);
    final r = await CaptureRecordEraser(
      g,
    ).erase(s.single).timeout(const Duration(seconds: 5));
    expect(r, CaptureEraseOutcome.interrupted);
    expect(w.drift, hasLength(1));
    expect(w.finance, hasLength(2), reason: '2. alt yazma yapılmaz');
    expect(w.journal, hasLength(2), reason: '3. alt yazma yapılmaz');
    expect(w.candidates, hasLength(2));
  });

  test('LIFE-099c2b2 K2c: depo çağrısı bittiğinde hesap değişmişse '
      '(son alt yazmada) erased dönmez', () async {
    final full = (await w.write('maaş 30000 ₺ yattı')).single;
    // Aday kimliği yok: sonraki denetimli yazma olmaz, yalnız yazma sonrası
    // denetim erased'i engelleyebilir.
    final s = CaptureRecordSpec(
      kind: full.kind,
      day: full.day,
      amount: full.amount,
      raw: full.raw,
    );
    final before = ScopeService.currentUserId();
    addTearDown(() => ScopeService.setCurrentUserId(before));
    // Tüm alt yazmalar denetimden geçti; değişim depo çağrısı bittiğinde olur.
    final g = _GateBrain(w)
      ..afterDeleteFinance = () => ScopeService.setCurrentUserId('other-owner');
    final r = await CaptureRecordEraser(
      g,
    ).erase(s).timeout(const Duration(seconds: 5));
    expect(r, CaptureEraseOutcome.interrupted);
  });

  test('LIFE-099c2b2 K5: yazma bittikten sonra hesap değişirse interrupted '
      've erased kancası çağrılmaz', () async {
    final erased = <String>[];
    RecordErasureHook.handler = (id) async => erased.add(id);
    addTearDown(() => RecordErasureHook.handler = null);
    final full = (await w.write('maaş 30000 ₺ yattı')).single;
    final s = CaptureRecordSpec(
      kind: full.kind,
      day: full.day,
      amount: full.amount,
      raw: full.raw,
    );
    final before = ScopeService.currentUserId();
    addTearDown(() => ScopeService.setCurrentUserId(before));
    final g = _GateBrain(w)
      ..afterDeleteFinance = () => ScopeService.setCurrentUserId('other-owner');
    final r = await CaptureRecordEraser(
      g,
    ).erase(s).timeout(const Duration(seconds: 5));
    expect(r, CaptureEraseOutcome.interrupted);
    expect(
      erased,
      isEmpty,
      reason: 'kanca çağrılmadı; günlük ters bilgisi kalır',
    );
  });

  test('harcama: aynı tutarlı iki harcamadan biri silinince ötekinin katkısı '
      'korunur', () async {
    final a = await w.write('market 450 ₺ harcadım');
    await w.write('market 450 ₺ harcadım');
    expect(w.finance, hasLength(2));
    expect(await eraser.erase(a.single), CaptureEraseOutcome.erased);
    expect(w.finance, hasLength(1));
    final cell = (await w.brain.cellById(captureSpendingId))!;
    expect(cell.data['value'], 450);
    expect((cell.data['contributions'] as Map).keys, [w.finance.single.id]);
  });

  test(
    'harcama: hiç var olmamış kimlik notFound, beyin hücresi değişmez',
    () async {
      await w.write('market 450 ₺ harcadım');
      final before = (await w.brain.cellById(captureSpendingId))!.data;
      final ghost = CaptureRecordSpec(
        kind: EraseKind.expense,
        day: captureDay,
        amount: 450,
        raw: 'hiç yazılmamış not',
      );
      expect(await eraser.erase(ghost), CaptureEraseOutcome.notFound);
      expect((await w.brain.cellById(captureSpendingId))!.data, before);
      expect(w.finance, hasLength(1));
    },
  );

  test('gelir: Hive + Drift + aday', () async {
    final s = await w.write('maaş 30000 ₺ yattı');
    expect(s.single.kind, EraseKind.income);
    expect(w.drift, hasLength(1));
    await eraseAndProve(s.single);
  });

  test('ruh hâli: beyin hücresi + aday', () async {
    final s = await w.write('ruh halim 4');
    expect(s.single.kind, EraseKind.mood);
    await eraseAndProve(s.single);
  });

  test(
    'ruh hâli: aynı günde kullanıcının notu varsa hiçbir şeye dokunulmaz',
    () async {
      final s = await w.write('ruh halim 4');
      final cell = (await w.brain.cellById('mood:$captureDayKey'))!;
      await w.brain.upsertCell(
        cell.copyWith(data: {...cell.data, 'note': 'zor gündü'}),
      );
      expect(await eraser.erase(s.single), CaptureEraseOutcome.blocked);
      expect(await w.brain.cellById('mood:$captureDayKey'), isNotNull);
      expect(w.candidates.length, 1);
    },
  );

  test('LIFE-099c2b2: kilit beklerken hesap değişirse ruh hâli silinmez '
      '(blocked, hücre yerinde)', () async {
    final s = await w.write('ruh halim 4');
    final owner = ScopeService.currentUserId();
    final hooked = await switchAccountWhileLocked();
    expect(await eraser.erase(s.single), CaptureEraseOutcome.blocked);
    ScopeService.setCurrentUserId(owner);
    expect(await w.brain.cellById('mood:$captureDayKey'), isNotNull);
    expect(w.candidates, hasLength(1));
    expect(hooked, isEmpty);
  });

  test('tahlil: kutu satırı silinir', () async {
    w.labs['lab-1'] = {'id': 'lab-1', 'markerId': 'hb', 'value': 13.5};
    final spec = CaptureRecordSpec(
      kind: EraseKind.lab,
      day: captureDay,
      labId: 'lab-1',
    );
    await eraseAndProve(spec);
  });

  test('kayıt yoksa: türev gerçeğe göre düzelir, yetim aday silinir', () async {
    final s = await w.write('250 ml su içtim');
    w.health.clear();
    expect(await eraser.erase(s.single), CaptureEraseOutcome.notFound);
    expect(w.candidates.length, 0);
    expect(await w.brainCount, 0); // girişsiz kalmış gün hücresi
  });

  test('su: yeniden deneme çift düşme üretmez (yeniden hesap)', () async {
    final a = await w.write('250 ml su içtim');
    await w.write('500 ml su içtim');
    // Çökme: ana giriş silindi, beyin düşümü yapılmadı (toplam hâlâ 750).
    w.health.removeWhere((e) => e.value == 250);
    expect(
      (await w.brain.cellById('water:$captureDayKey'))!.data['value'],
      750,
    );
    expect(await eraser.erase(a.single), CaptureEraseOutcome.notFound);
    expect(
      (await w.brain.cellById('water:$captureDayKey'))!.data['value'],
      500,
    );
    // Aynı silmenin tekrarı toplamı daha da düşürmez.
    expect(await eraser.erase(a.single), CaptureEraseOutcome.notFound);
    expect(
      (await w.brain.cellById('water:$captureDayKey'))!.data['value'],
      500,
    );
    expect(w.candidates.length, 1);
  });

  test('ruh hâli: mood_checkin kullanıcı kaydı silinmez', () async {
    final s = await w.write('ruh halim 4');
    final cell = (await w.brain.cellById('mood:$captureDayKey'))!;
    await w.brain.upsertCell(
      cell.copyWith(data: {...cell.data, 'source': 'mood_checkin'}),
    );
    expect(await eraser.erase(s.single), CaptureEraseOutcome.notFound);
    expect(await w.brain.cellById('mood:$captureDayKey'), isNotNull);
    expect(w.candidates.length, 0); // yetim aday temizlendi
  });

  test('uyku: eşdeğer ikinci giriş kalıyorsa hücre silinmez', () async {
    final a = await w.write('7 saat uyudum');
    await w.write('7 saat uyudum');
    expect(await eraser.erase(a.single), CaptureEraseOutcome.erased);
    expect(w.health, hasLength(1));
    expect((await w.brain.cellById('sleep:$captureDayKey'))!.data['value'], 7);
  });

  test('uyku: son beyan silinince hücre önceki beyana döner', () async {
    await w.write('7 saat uyudum');
    final b = await w.write('8 saat uyudum');
    expect((await w.brain.cellById('sleep:$captureDayKey'))!.data['value'], 8);
    expect(await eraser.erase(b.single), CaptureEraseOutcome.erased);
    expect((await w.brain.cellById('sleep:$captureDayKey'))!.data['value'], 7);
  });

  test('harcama: elle girilmiş aynı tutar/not kaydı seçilmez', () async {
    w.finance.add(
      DailyFinanceEntry(
        id: 'manual',
        date: captureDay,
        type: 'expense',
        amount: 450,
        note: 'market 450 ₺ harcadım',
      ),
    );
    w.drift.add('manual');
    final s = await w.write('market 450 ₺ harcadım');
    expect(await eraser.erase(s.single), CaptureEraseOutcome.erased);
    expect(w.finance.single.id, 'manual');
    expect(w.drift, {'manual'});
  });

  test(
    'gelir: kategorisiz sohbet girişi seçilir, kategorili elle kayıt kalır',
    () async {
      w.finance.add(
        DailyFinanceEntry(
          id: 'manual',
          date: captureDay,
          type: 'income',
          amount: 30000,
          category: 'salary',
          note: 'maaş 30000 ₺ yattı',
        ),
      );
      final s = await w.write('maaş 30000 ₺ yattı');
      expect(await eraser.erase(s.single), CaptureEraseOutcome.erased);
      expect(w.finance.single.id, 'manual');
    },
  );

  test(
    'gelir: yalnız birden çok kategorili eşleşme varsa belirsiz, dokunulmaz',
    () async {
      for (final id in ['m1', 'm2']) {
        w.finance.add(
          DailyFinanceEntry(
            id: id,
            date: captureDay,
            type: 'income',
            amount: 30000,
            category: 'salary',
            note: 'maaş 30000 ₺ yattı',
          ),
        );
      }
      final spec = CaptureRecordSpec(
        kind: EraseKind.income,
        day: captureDay,
        amount: 30000,
        raw: 'maaş 30000 ₺ yattı',
        ownerRef: 'guest',
      );
      expect(await eraser.erase(spec), CaptureEraseOutcome.blocked);
      expect(w.finance, hasLength(2));
    },
  );

  test('LIFE-099c2b2: eşzamanlı iki erase iki eşdeğer su kaydında ikisini de '
      'siler (ikinci gövde kalan eşdeğeri yeniden seçer)', () async {
    final a = await w.write('250 ml su içtim');
    final b = await w.write('250 ml su içtim');
    expect(w.health, hasLength(2));
    sequentialLocker();
    final r = await Future.wait([
      eraser.erase(a.single),
      eraser.erase(b.single),
    ]);
    expect(r, everyElement(CaptureEraseOutcome.erased));
    expect(w.health, isEmpty, reason: 'h2 kalmadı');
    expect(w.candidates, hasLength(0));
    expect(await w.brainCount, 0);
  });

  test('LIFE-099c2b2: eşzamanlı iki erase tek defterli harcama kaydında bir '
      'erased bir notFound verir, katkı bir kez düşer', () async {
    final a = await w.write('market 450 ₺ harcadım');
    await w.write('taksi 120 ₺ harcadım');
    sequentialLocker();
    final r = await Future.wait([
      eraser.erase(a.single),
      eraser.erase(a.single),
    ]);
    expect(
      r,
      unorderedEquals([
        CaptureEraseOutcome.erased,
        CaptureEraseOutcome.notFound,
      ]),
    );
    expect(w.finance, hasLength(1));
    expect((await w.brain.cellById(captureSpendingId))!.data['value'], 120);
  });

  test('LIFE-099c2b2: A hesabının kartı B aktifken silinmez (blocked, B ve A '
      'kayıtları yerinde)', () async {
    final s = await w.write('250 ml su içtim'); // A = misafir
    final before = ScopeService.currentUserId();
    addTearDown(() => ScopeService.setCurrentUserId(before));
    ScopeService.setCurrentUserId('user-b');
    // B'nin aynı gün/değer/quick_capture kaydı.
    w.health.add(
      DailyEntry(
        id: 'b-rec',
        date: captureDay,
        trackerType: TrackerTypes.hydrationMl,
        value: 250,
        source: 'quick_capture',
      ),
    );
    expect(await eraser.erase(s.single), CaptureEraseOutcome.blocked);
    expect(w.health, hasLength(2));
    expect(w.candidates, hasLength(1));
    expect(await w.brainCount, 1);
  });

  test('sahip kimliği boşsa aday satırına dokunulmaz', () async {
    final s = (await w.write('250 ml su içtim')).single;
    final noOwner = CaptureRecordSpec(
      kind: s.kind,
      day: s.day,
      amount: s.amount,
      raw: s.raw,
      candidateId: s.candidateId,
    );
    expect(await eraser.erase(noOwner), CaptureEraseOutcome.erased);
    expect(w.candidates.length, 1);
  });

  test('başka kaynaktan (elle) girilen aynı değer silinmez', () async {
    final s = await w.write('250 ml su içtim');
    w.health.add(
      DailyEntry(
        id: 'manual',
        date: captureDay,
        trackerType: TrackerTypes.hydrationMl,
        value: 250,
      ),
    );
    expect(await eraser.erase(s.single), CaptureEraseOutcome.erased);
    expect(w.health.single.id, 'manual');
  });

  // LIFE-099c2b5 / YENİ-66: account switch while an erase is running, on two
  // separate worlds (stores resolve the account at call time, as production
  // does). The switch goes through AccountSwitchBarrier, the only place where
  // production changes the identity; the auth listener runs in the root zone.
  //   point -1: the erase waits for the record lock longer than the barrier
  //     timeout, so the switch is applied while it still waits. The erase is
  //     cancelled: blocked, the old account is byte-identical.
  //   point k >= 0: the switch is requested right before the k-th store
  //     write. The barrier defers it until the erase has finished, so the old
  //     account holds a complete erase, never a half-finished one.
  // In both, the new account stays empty and a retry there finds nothing.
  // The cards are owned by the account that wrote them (the owner check in
  // erase would otherwise stop the erase before any lock or write).
  //
  // Store write calls of one complete erase, per kind. A point at or past the
  // count has no switch; the count is asserted so that a case can not pass
  // without reaching its switch point.
  const writesOf = {
    'water': 3,
    'sleep': 3,
    'expense': 3,
    'expense-ledgersiz': 3,
    'income': 2,
    'mood': 2,
    'lab': 1,
  };
  // State of the old account after the barrier timeout forces the switch in
  // the middle of the k-th write (observed on main, pinned as a limit).
  const limitStates = {
    'water': ['half', 'half', 'complete'],
    'sleep': ['half', 'half', 'complete'],
    'expense': ['half', 'half', 'complete'],
    'expense-ledgersiz': ['untouched', 'half', 'complete'],
    'income': ['untouched', 'complete'],
    'mood': ['half', 'complete'],
    'lab': ['complete'],
  };
  // Exact old-account damage of every "half" case (health | finance |
  // candidates | brain cells), observed on main.
  const spend = 'spending:acct:acct-a:2026-11-08';
  const halfShapes = {
    'water 0':
        'health=[h-1:hydration_ml:500.0] | fin=[] | cand=2 | '
        'brain=1 [water:2026-11-08={value: 750.0, source: quick_capture}]',
    'water 1':
        'health=[h-1:hydration_ml:500.0] | fin=[] | cand=2 | '
        'brain=1 [water:2026-11-08={value: 500.0, source: quick_capture}]',
    'sleep 0':
        'health=[] | fin=[] | cand=1 | '
        'brain=1 [sleep:2026-11-08={value: 7.0, source: quick_capture}]',
    'sleep 1': 'health=[] | fin=[] | cand=1 | brain=0 []',
    'expense 0':
        'health=[] | fin=[fin-0:expense:450.0, fin-1:expense:120.0] | '
        'cand=2 | brain=1 [$spend={value: 120.0, source: quick_capture, '
        'base: 0.0, contributions: {fin-1: 120.0}}]',
    'expense 1':
        'health=[] | fin=[fin-0:expense:450.0, fin-1:expense:120.0] | '
        'cand=2 | brain=1 [$spend={value: 120.0, source: quick_capture, '
        'base: 0.0, contributions: {fin-1: 120.0}}]',
    'expense-ledgersiz 1':
        'health=[] | fin=[fin-1:expense:120.0] | cand=2 | '
        'brain=1 [$spend={value: 120.0, source: quick_capture, '
        'settledErasures: [fin-0]}]',
    'mood 0': 'health=[] | fin=[] | cand=1 | brain=0 []',
  };
  for (final kind in writesOf.keys) {
    Future<CaptureRecordSpec> seed(CaptureWorld w) async {
      switch (kind) {
        case 'water':
          final s = (await w.write('250 ml su içtim')).single;
          await w.write('500 ml su içtim');
          return s;
        case 'sleep':
          return (await w.write('7 saat uyudum')).single;
        case 'expense' || 'expense-ledgersiz':
          final s = (await w.write('market 450 ₺ harcadım')).single;
          await w.write('taksi 120 ₺ harcadım');
          if (kind == 'expense-ledgersiz') {
            final c = (await w.brain.cellById(captureSpendingId))!;
            await w.putBrainCell(
              c.copyWith(
                data: {
                  for (final e in c.data.entries)
                    if (e.key != 'contributions' && e.key != 'base')
                      e.key: e.value,
                },
              ),
            );
          }
          return s;
        case 'income':
          return (await w.write('maaş 30000 ₺ yattı')).single;
        case 'mood':
          return (await w.write('ruh halim 4')).single;
        default:
          w.labs['lab-1'] = {'id': 'lab-1', 'markerId': 'hb', 'value': 13.5};
          return CaptureRecordSpec(
            kind: EraseKind.lab,
            day: captureDay,
            labId: 'lab-1',
          );
      }
    }

    for (var k = -1; k < 4; k++) {
      test(
        'LIFE-099c2b5: hesap değişimiyle iptal ($kind, nokta $k): yeni '
        'hesapta yeniden deneme notFound, eski hesap '
        '${k < 0 ? 'verisi birebir aynı' : 'yarım silinmiş kalmaz'}',
        () async {
          final ownerA = FinanceOwnerRefs.forScope('acct-a');
          final ownerB = FinanceOwnerRefs.forScope('acct-b');
          ScopeService.setCurrentUserId('acct-a');
          addTearDown(() {
            RecordErasureHook.locker = null;
            AccountSwitchBarrier.debugReset();
            ScopeService.setCurrentUserId(null);
          });
          // Control: the same erase in the same account with no switch.
          final c = CaptureWorld(owner: ownerA);
          expect(
            await CaptureRecordEraser(c).erase(await seed(c)),
            CaptureEraseOutcome.erased,
          );
          final erasedClean = await _snapshot(c);

          final a = CaptureWorld(owner: ownerA);
          final b = CaptureWorld(owner: ownerB);
          final spec = await seed(a);
          final before = await _snapshot(a);
          expect(before, isNot(erasedClean));
          final stores = _ScopedStores({'acct-a': a, 'acct-b': b}, switchAt: k);
          if (k < 0) {
            AccountSwitchBarrier.timeout = const Duration(milliseconds: 1);
            RecordErasureHook.locker =
                <T>(Iterable<String> ids, Future<T> Function() body) async {
                  await stores.requestSwitch();
                  return body();
                };
          }
          final e = CaptureRecordEraser(stores);
          final first = await e.erase(spec).timeout(const Duration(seconds: 5));
          stores.armed = false;
          RecordErasureHook.locker = null;
          if (k < 0) {
            expect(first, CaptureEraseOutcome.blocked);
            expect(stores.writes, 0);
            expect(
              AccountSwitchBarrier.timeoutCount,
              1,
              reason:
                  'the lock wait is inside the barrier: only the timeout '
                  'lets the switch through',
            );
          } else {
            expect(
              first,
              CaptureEraseOutcome.erased,
              reason: 'the switch waits; the erase finishes in the old account',
            );
            expect(stores.writes, writesOf[kind]);
            expect(stores.requested, k < writesOf[kind]!);
            if (!stores.requested) {
              // No switch point: a plain complete erase.
              expect(ScopeService.currentUserId(), 'acct-a');
              expect(await _snapshot(a), erasedClean);
              expect(await b.empty, isTrue);
              return;
            }
            await stores.applied;
            expect(AccountSwitchBarrier.timeoutCount, 0);
          }
          expect(
            stores.scopeAfterRequest,
            'acct-a',
            reason: 'the switch is not applied while the erase is in flight',
          );
          expect(ScopeService.currentUserId(), 'acct-b');
          // The old account's card, still on screen in the new account.
          expect(
            await e.erase(spec),
            spec.ownerRef.isEmpty
                ? CaptureEraseOutcome.notFound
                : CaptureEraseOutcome.blocked,
            reason: 'the old card deletes nothing in the new account',
          );
          // The same card content owned by the new account.
          final inB = CaptureRecordSpec(
            kind: spec.kind,
            day: spec.day,
            amount: spec.amount,
            raw: spec.raw,
            candidateId: spec.candidateId,
            ownerRef: spec.ownerRef.isEmpty ? '' : ownerB,
            labId: spec.labId,
          );
          expect(
            await e.erase(inB),
            CaptureEraseOutcome.notFound,
            reason: 'yeni hesapta kayıt yok',
          );
          expect(await b.empty, isTrue, reason: 'new account untouched');
          ScopeService.setCurrentUserId('acct-a');
          expect(
            await _snapshot(a),
            k < 0 ? before : erasedClean,
            reason: k < 0
                ? 'eski hesap verisi dokunulmadan kalmalı'
                : 'the old account holds the complete erase, not a half one',
          );
        },
      );
    }

    // YENI-66c: the barrier timeout fires while a store write is still in
    // flight, so the switch is applied in the middle of the erase, which stops
    // (`interrupted`). What is on disk at that moment is still pinned
    // ([limitStates], [halfShapes]); the durable record then finishes the erase
    // once the old account is active again. The same 17 cases with real stores
    // and a real reopen: capture_erase_recovery_test.dart.
    for (var k = 0; k < writesOf[kind]!; k++) {
      test(
        'YENI-66c: bariyer süresi yazma ortasında dolar ($kind, yazma $k): '
        'interrupted, tamamlamadan sonra eski hesapta yarım silme kalmaz',
        () async {
          final ownerA = FinanceOwnerRefs.forScope('acct-a');
          final ownerB = FinanceOwnerRefs.forScope('acct-b');
          ScopeService.setCurrentUserId('acct-a');
          addTearDown(() {
            AccountSwitchBarrier.debugReset();
            ScopeService.setCurrentUserId(null);
          });
          final c = CaptureWorld(owner: ownerA);
          expect(
            await CaptureRecordEraser(c).erase(await seed(c)),
            CaptureEraseOutcome.erased,
          );
          final erasedClean = await _snapshot(c);

          final a = CaptureWorld(owner: ownerA);
          final b = CaptureWorld(owner: ownerB);
          final spec = await seed(a);
          final before = await _snapshot(a);
          AccountSwitchBarrier.timeout = const Duration(milliseconds: 1);
          final stores = _ScopedStores(
            {'acct-a': a, 'acct-b': b},
            switchAt: k,
            stall: const Duration(milliseconds: 30),
          );
          final intents = _MemoryIntents();
          final e = CaptureRecordEraser(stores, intents: intents);
          final first = await e.erase(spec).timeout(const Duration(seconds: 5));
          stores.armed = false;
          await stores.applied;
          expect(intents.rows, hasLength(1));
          // In the new account the old account's record is not touched.
          expect((await e.recover()).completed, 0);
          expect(intents.rows, hasLength(1));

          expect(stores.requested, isTrue);
          expect(
            stores.scopeAfterRequest,
            'acct-a',
            reason: 'the request itself does not change the account',
          );
          expect(
            AccountSwitchBarrier.timeoutCount,
            1,
            reason: 'the switch was forced through by the barrier timeout',
          );
          expect(ScopeService.currentUserId(), 'acct-b');
          expect(first, CaptureEraseOutcome.interrupted);
          expect(await b.empty, isTrue, reason: 'new account untouched');
          // _snapshot reads scope-qualified cell ids: look at the old account
          // from its own scope.
          ScopeService.setCurrentUserId('acct-a');
          final after = await _snapshot(a);
          final state = after == before
              ? 'untouched'
              : after == erasedClean
              ? 'complete'
              : 'half';
          expect(
            state,
            limitStates[kind]![k],
            reason:
                'state of the old account when the switch is forced in '
                'write $k. "half" is finished below; '
                '"complete" means the data was fully erased but the caller '
                'still got interrupted; "untouched" means the in-flight '
                'finance write was stopped by its own guard first.',
          );
          final exact = halfShapes['$kind $k'];
          if (state == 'half') {
            // The exact damage, so that worse damage can not hide as "half".
            expect(exact, isNotNull, reason: 'a half case needs its shape');
            expect(
              after
                  .split('\n')
                  .where(
                    (l) =>
                        l.startsWith('health=') ||
                        l.startsWith('fin=') ||
                        l.startsWith('cand=') ||
                        l.startsWith('brain='),
                  )
                  .join(' | '),
              exact,
            );
          } else {
            expect(exact, isNull);
          }

          // The wanted result, in all 17 cases: a complete erase, and the same
          // again when it runs twice.
          for (var i = 0; i < 2; i++) {
            final report = await e.recover();
            expect(report.left, isEmpty);
            expect(report.completed, i == 0 ? 1 : 0);
            expect(await _snapshot(a), erasedClean);
          }
          expect(intents.rows, isEmpty);
          expect(await b.empty, isTrue);
        },
      );
    }
  }
}

Future<String> _snapshot(CaptureWorld w) async {
  final cells = <String>[];
  for (final id in [
    'water:$captureDayKey',
    'sleep:$captureDayKey',
    'mood:$captureDayKey',
    captureSpendingId,
  ]) {
    final c = await w.brain.cellById(id);
    if (c != null) cells.add('$id=${c.data}');
  }
  return [
    'health=${[for (final e in w.health) '${e.id}:${e.trackerType}:${e.value}']}',
    'fin=${[for (final e in w.finance) '${e.id}:${e.type}:${e.amount}']}',
    'drift=${w.drift.toList()..sort()}',
    'journal=${w.journal.toList()..sort()}',
    'labs=${w.labs}',
    'cand=${w.candidates.length}',
    'brain=${await w.brainCount} $cells',
  ].join('\n');
}

/// Erase records in memory (the Hive form: capture_erase_recovery_test.dart).
class _MemoryIntents extends CaptureEraseIntents {
  final rows = <String, CaptureEraseIntent>{};
  @override
  Future<String> begin(String scope, CaptureEraseIntent intent) async {
    final key = '$scope::${rows.length}';
    rows[key] = intent;
    return key;
  }

  @override
  Future<void> advance(String key, int step) async {}
  @override
  Future<void> clear(String key) async => rows.remove(key);
  @override
  Future<List<String>> pending(String scope) async => [
    for (final k in rows.keys)
      if (k.startsWith('$scope::')) k,
  ];
  @override
  Future<CaptureEraseIntent?> read(String key) async => rows[key];
}

/// Stores that resolve to the world of the account current at call time.
/// Right before the [switchAt]-th write call (while [armed]) the switch to
/// 'acct-b' is requested from the barrier ([requestSwitch]).
class _ScopedStores implements CaptureEraseStores {
  _ScopedStores(
    this._worlds, {
    required this.switchAt,
    this.stall = Duration.zero,
  });
  final Map<String, CaptureWorld> _worlds;
  final int switchAt;

  /// How long the write that requests the switch stays in flight. Longer than
  /// the barrier timeout, the switch is applied in the middle of that write.
  final Duration stall;

  /// Write calls counted while [armed].
  int writes = 0;
  bool armed = true;
  bool requested = false;

  /// The account right after the switch request returned.
  String? scopeAfterRequest;

  /// Completes when the requested switch has been applied.
  FutureOr<void> applied;

  CaptureWorld get _w => _worlds[ScopeService.currentUserId()]!;

  /// Requests the switch once. The auth listener runs in the root zone,
  /// outside the barrier zone of the erase.
  FutureOr<void> requestSwitch() {
    if (requested) return applied;
    requested = true;
    Zone.root.run(() {
      applied = AccountSwitchBarrier.switchTo('acct-b');
      scopeAfterRequest = ScopeService.currentUserId();
    });
    return applied;
  }

  Future<void> _write() async {
    if (!armed) return;
    if (writes++ == switchAt) {
      requestSwitch();
      if (stall > Duration.zero) await Future<void>.delayed(stall);
    }
  }

  @override
  Future<List<DailyEntry>> healthEntries(DateTime day) => _w.healthEntries(day);
  @override
  Future<void> deleteHealthEntry(String id, DateTime day) async {
    final w = _w;
    await _write();
    return w.deleteHealthEntry(id, day);
  }

  @override
  Future<List<DailyFinanceEntry>> financeEntries(DateTime day) =>
      _w.financeEntries(day);
  @override
  Future<void> deleteFinanceEntry(
    String id,
    DateTime day, {
    void Function()? beforeWrite,
  }) async {
    final w = _w;
    await _write();
    return w.deleteFinanceEntry(id, day, beforeWrite: beforeWrite);
  }

  @override
  Future<bool> journalHas(String id) => _w.journalHas(id);
  @override
  Future<double?> financeAmount(String id) => _w.financeAmount(id);
  @override
  String spendingCellId(DateTime day) => _w.spendingCellId(day);
  @override
  Future<Cell?> brainCell(String id) => _w.brainCell(id);
  @override
  Future<void> putBrainCell(Cell cell) async {
    final w = _w;
    await _write();
    return w.putBrainCell(cell);
  }

  @override
  Future<void> removeBrainCell(String id) async {
    final w = _w;
    await _write();
    return w.removeBrainCell(id);
  }

  @override
  Future<void> removeBrainCellLocked(String id) async {
    final w = _w;
    await _write();
    return w.removeBrainCellLocked(id);
  }

  @override
  Future<void> removeCandidate(String id, String ownerRef) async {
    final w = _w;
    await _write();
    return w.removeCandidate(id, ownerRef);
  }

  @override
  Future<bool> bloodworkExists(String id) => _w.bloodworkExists(id);
  @override
  Future<void> deleteBloodworkEntry(String id) async {
    final w = _w;
    await _write();
    return w.deleteBloodworkEntry(id);
  }
}

/// Beyin hücresi yazımı ([failPut] iken) fırlatan sarmalayıcı; gerisi dünyaya.
/// Yarış ve hesap değişimi gözlemi: ilk put geç yazılır (bayat yazma yarışı),
/// seçili giriş silmeleri geciktirilir, silmeden sonra kanca çalışır.
class _GateBrain implements CaptureEraseStores {
  _GateBrain(this._w);
  final CaptureWorld _w;
  bool slowFirstPut = false;
  Set<String> slowDeleteIds = {};
  void Function()? afterDeleteHealth;
  void Function()? afterDeleteFinance;

  /// deleteFinanceEntry'nin n. alt yazmasından (1..3) hemen önce, denetimden önce.
  void Function(int n)? beforeFinanceSubWrite;
  String? pinnedSpendingId;
  var _puts = 0;

  static Future<void> _pause(int ms) =>
      Future<void>.delayed(Duration(milliseconds: ms));

  @override
  String spendingCellId(DateTime day) =>
      pinnedSpendingId ?? _w.spendingCellId(day);

  @override
  Future<void> putBrainCell(Cell cell) async {
    if (slowFirstPut && _puts++ == 0) await _pause(40);
    await _w.putBrainCell(cell);
  }

  @override
  Future<void> deleteHealthEntry(String id, DateTime day) async {
    if (slowDeleteIds.contains(id)) await _pause(10);
    await _w.deleteHealthEntry(id, day);
    afterDeleteHealth?.call();
  }

  @override
  Future<void> deleteFinanceEntry(
    String id,
    DateTime day, {
    void Function()? beforeWrite,
  }) async {
    var n = 0;
    await _w.deleteFinanceEntry(
      id,
      day,
      beforeWrite: () {
        beforeFinanceSubWrite?.call(++n);
        beforeWrite?.call();
      },
    );
    afterDeleteFinance?.call();
  }

  @override
  Future<List<DailyEntry>> healthEntries(DateTime day) => _w.healthEntries(day);
  @override
  Future<List<DailyFinanceEntry>> financeEntries(DateTime day) =>
      _w.financeEntries(day);
  @override
  Future<bool> journalHas(String id) => _w.journalHas(id);
  @override
  Future<double?> financeAmount(String id) => _w.financeAmount(id);
  @override
  Future<Cell?> brainCell(String id) => _w.brainCell(id);
  @override
  Future<void> removeBrainCell(String id) => _w.removeBrainCell(id);
  @override
  Future<void> removeBrainCellLocked(String id) => _w.removeBrainCellLocked(id);
  @override
  Future<void> removeCandidate(String id, String ownerRef) =>
      _w.removeCandidate(id, ownerRef);
  @override
  Future<bool> bloodworkExists(String id) => _w.bloodworkExists(id);
  @override
  Future<void> deleteBloodworkEntry(String id) => _w.deleteBloodworkEntry(id);
}

class _FlakyBrain implements CaptureEraseStores {
  _FlakyBrain(this._w);
  final CaptureWorld _w;
  bool failPut = false;
  bool failDelete = false;
  void Function()? onBrainWrite;

  @override
  Future<void> putBrainCell(Cell cell) async {
    if (failPut) throw StateError('beyin yazımı çöktü');
    onBrainWrite?.call();
    await _w.putBrainCell(cell);
  }

  @override
  Future<List<DailyEntry>> healthEntries(DateTime day) => _w.healthEntries(day);
  @override
  Future<void> deleteHealthEntry(String id, DateTime day) =>
      _w.deleteHealthEntry(id, day);
  @override
  Future<List<DailyFinanceEntry>> financeEntries(DateTime day) =>
      _w.financeEntries(day);
  @override
  Future<void> deleteFinanceEntry(
    String id,
    DateTime day, {
    void Function()? beforeWrite,
  }) async {
    if (failDelete) throw StateError('finans silme çöktü');
    await _w.deleteFinanceEntry(id, day, beforeWrite: beforeWrite);
  }

  @override
  Future<bool> journalHas(String id) => _w.journalHas(id);
  @override
  Future<double?> financeAmount(String id) => _w.financeAmount(id);
  @override
  String spendingCellId(DateTime day) => _w.spendingCellId(day);
  @override
  Future<Cell?> brainCell(String id) => _w.brainCell(id);
  @override
  Future<void> removeBrainCell(String id) => _w.removeBrainCell(id);
  @override
  Future<void> removeBrainCellLocked(String id) => _w.removeBrainCellLocked(id);
  @override
  Future<void> removeCandidate(String id, String ownerRef) =>
      _w.removeCandidate(id, ownerRef);
  @override
  Future<bool> bloodworkExists(String id) => _w.bloodworkExists(id);
  @override
  Future<void> deleteBloodworkEntry(String id) => _w.deleteBloodworkEntry(id);
}
