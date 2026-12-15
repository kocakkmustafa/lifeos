// LIFE-UI-11 — tek silme API'si: her kayıt türü için "silindikten sonra hiçbir
// depoda kalmıyor". Yazma GERÇEK CaptureCommitService + QuickCaptureApplyService
// ile yapılır; sink'ler üretimdeki biçimi (Hive girişi, Drift işlemi, AD-06
// günlüğü, beyin hücreleri) aynı bellek dünyasına yazar.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/record_erasure_hook.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/finance/data/models/finance_models.dart';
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
    expect(await eraser.erase(s.single), CaptureEraseOutcome.erased);
    expect(guarded, [id]);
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

  // LIFE-099c2b5: hesap değişimiyle iptal. Depolar çağrı anındaki hesabın
  // dünyasına çözülür (üretimdeki kapsam çözümü). Anahtar -1 = kayıt kilidi
  // beklenirken; k >= 0 = k'inci yazma çağrısından hemen önce hesap değişir.
  for (final kind in [
    'water',
    'sleep',
    'expense',
    'expense-ledgersiz',
    'income',
    'mood',
    'lab',
  ]) {
    for (var k = -1; k < 4; k++) {
      test('LIFE-099c2b5: hesap değişimiyle iptal ($kind, nokta $k): yeni '
          'hesapta yeniden deneme notFound, eski hesap verisi birebir aynı', () async {
        final a = CaptureWorld();
        final b = CaptureWorld();
        ScopeService.setCurrentUserId('acct-a');
        addTearDown(() {
          ScopeService.setCurrentUserId(null);
          RecordErasureHook.locker = null;
        });
        late CaptureRecordSpec spec;
        switch (kind) {
          case 'water':
            spec = (await a.write('250 ml su içtim')).single;
            await a.write('500 ml su içtim');
          case 'sleep':
            spec = (await a.write('7 saat uyudum')).single;
          case 'expense' || 'expense-ledgersiz':
            spec = (await a.write('market 450 ₺ harcadım')).single;
            await a.write('taksi 120 ₺ harcadım');
            if (kind == 'expense-ledgersiz') {
              final c = (await a.brain.cellById(captureSpendingId))!;
              await a.putBrainCell(
                c.copyWith(
                  data: {
                    for (final e in c.data.entries)
                      if (e.key != 'contributions' && e.key != 'base')
                        e.key: e.value,
                  },
                ),
              );
            }
          case 'income':
            spec = (await a.write('maaş 30000 ₺ yattı')).single;
          case 'mood':
            spec = (await a.write('ruh halim 4')).single;
          default:
            a.labs['lab-1'] = {'id': 'lab-1', 'markerId': 'hb', 'value': 13.5};
            spec = CaptureRecordSpec(
              kind: EraseKind.lab,
              day: captureDay,
              labId: 'lab-1',
            );
        }
        final before = await _snapshot(a);
        final stores = _ScopedStores({'acct-a': a, 'acct-b': b}, switchAt: k);
        if (k < 0) {
          RecordErasureHook.locker =
              <T>(Iterable<String> ids, Future<T> Function() body) async {
                ScopeService.setCurrentUserId('acct-b');
                return body();
              };
        }
        final e = CaptureRecordEraser(stores);
        final first = await e.erase(spec);
        if (k >= 0 && !stores.switched) return; // k yazma sayısını aşıyor
        expect(ScopeService.currentUserId(), 'acct-b');
        if (k < 0) expect(first, CaptureEraseOutcome.blocked);
        RecordErasureHook.locker = null;
        expect(
          await e.erase(spec),
          CaptureEraseOutcome.notFound,
          reason: 'yeni hesapta kayıt yok',
        );
        ScopeService.setCurrentUserId('acct-a');
        expect(
          await _snapshot(a),
          before,
          reason: 'eski hesap verisi dokunulmadan kalmalı',
        );
      });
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

/// Çağrı anındaki hesabın dünyasına çözülen depolar; [switchAt]'inci yazma
/// çağrısından hemen önce hesap 'acct-b'ye geçer.
class _ScopedStores implements CaptureEraseStores {
  _ScopedStores(this._worlds, {required this.switchAt});
  final Map<String, CaptureWorld> _worlds;
  final int switchAt;
  int _writes = 0;
  bool switched = false;

  CaptureWorld get _w => _worlds[ScopeService.currentUserId()]!;

  void _write() {
    if (_writes++ == switchAt) {
      switched = true;
      ScopeService.setCurrentUserId('acct-b');
    }
  }

  @override
  Future<List<DailyEntry>> healthEntries(DateTime day) =>
      _w.healthEntries(day);
  @override
  Future<void> deleteHealthEntry(String id, DateTime day) {
    _write();
    return _w.deleteHealthEntry(id, day);
  }

  @override
  Future<List<DailyFinanceEntry>> financeEntries(DateTime day) =>
      _w.financeEntries(day);
  @override
  Future<void> deleteFinanceEntry(String id, DateTime day) {
    _write();
    return _w.deleteFinanceEntry(id, day);
  }

  @override
  Future<bool> journalHas(String id) => _w.journalHas(id);
  @override
  String spendingCellId(DateTime day) => _w.spendingCellId(day);
  @override
  Future<Cell?> brainCell(String id) => _w.brainCell(id);
  @override
  Future<void> putBrainCell(Cell cell) {
    _write();
    return _w.putBrainCell(cell);
  }

  @override
  Future<void> removeBrainCell(String id) {
    _write();
    return _w.removeBrainCell(id);
  }

  @override
  Future<void> removeCandidate(String id, String ownerRef) {
    _write();
    return _w.removeCandidate(id, ownerRef);
  }

  @override
  Future<bool> bloodworkExists(String id) => _w.bloodworkExists(id);
  @override
  Future<void> deleteBloodworkEntry(String id) {
    _write();
    return _w.deleteBloodworkEntry(id);
  }
}

/// Beyin hücresi yazımı ([failPut] iken) fırlatan sarmalayıcı; gerisi dünyaya.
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
  Future<void> deleteFinanceEntry(String id, DateTime day) async {
    if (failDelete) throw StateError('finans silme çöktü');
    await _w.deleteFinanceEntry(id, day);
  }

  @override
  Future<bool> journalHas(String id) => _w.journalHas(id);
  @override
  String spendingCellId(DateTime day) => _w.spendingCellId(day);
  @override
  Future<Cell?> brainCell(String id) => _w.brainCell(id);
  @override
  Future<void> removeBrainCell(String id) => _w.removeBrainCell(id);
  @override
  Future<void> removeCandidate(String id, String ownerRef) =>
      _w.removeCandidate(id, ownerRef);
  @override
  Future<bool> bloodworkExists(String id) => _w.bloodworkExists(id);
  @override
  Future<void> deleteBloodworkEntry(String id) => _w.deleteBloodworkEntry(id);
}
