// LIFE-120a (E21 adım 1): alan + dönem özet GİRDİSİ. Saf hesap: yazım yok,
// AI yok, metin yok. Sistem saatiyle olan testler TZ UTC, Europe/Istanbul ve
// Europe/Berlin altında elle koşulur; LIFE-120b grupları açık (enjekte) saatle
// ortam saat diliminden bağımsız ayırt edicidir (CI'da TZ=UTC).
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/brain/domain/period_digest.dart';

Cell _cell(
  String id,
  DateTime at, {
  LifeDomain domain = LifeDomain.health,
  String kind = 'water',
  CellFamily family = CellFamily.measurement,
  Object? value,
  DateTime? recordedAt,
}) => Cell(
  id: id,
  family: family,
  domain: domain,
  kind: kind,
  label: kind,
  occurredAt: at,
  recordedAt: recordedAt ?? at,
  provenance: Provenance.userStated,
  data: {'value': ?value},
);

void main() {
  group('SummaryWindow', () {
    test(
      'hafta: yerel Pazartesi 00:00 dahil, sonraki Pazartesi 00:00 hariç',
      () {
        // 2026-12-16 Çarşamba.
        final w = SummaryWindow.weekOf(DateTime(2026, 12, 16, 15));
        expect(w.kind, SummaryPeriodKind.week);
        expect(w.start, DateTime(2026, 12, 14));
        expect(w.end, DateTime(2026, 12, 21));
        expect(w.contains(DateTime(2026, 12, 14)), isTrue);
        expect(w.contains(DateTime(2026, 12, 13, 23, 59, 59)), isFalse);
        expect(w.contains(DateTime(2026, 12, 20, 23, 59, 59)), isTrue);
        expect(w.contains(DateTime(2026, 12, 21)), isFalse);
      },
    );

    test('hafta: Pazartesi ve Pazar çapası aynı haftayı verir', () {
      expect(
        SummaryWindow.weekOf(DateTime(2026, 12, 14)),
        SummaryWindow.weekOf(DateTime(2026, 12, 20, 23, 59)),
      );
    });

    test('hafta yıl değişiminden geçer', () {
      final w = SummaryWindow.weekOf(DateTime(2027, 1, 1, 9));
      expect(w.start, DateTime(2026, 12, 28));
      expect(w.end, DateTime(2027, 1, 4));
    });

    test('hafta yaz saati geçişinde 7 takvim günü (saat değil)', () {
      // Avrupa'da 2026-03-29 Pazar yaz saatine geçiş; 2026-10-25 kışa.
      for (final anchor in [DateTime(2026, 3, 27), DateTime(2026, 10, 22)]) {
        final w = SummaryWindow.weekOf(anchor);
        // Süre saat cinsinden 167/168/169 olabilir (dilime göre); takvim
        // sınırı aşağıdaki gün/saat iddialarıyla sınanır.
        expect(w.start.weekday, DateTime.monday);
        expect(w.start.hour, 0);
        expect(w.end.weekday, DateTime.monday);
        expect(w.end.hour, 0);
        expect(w.end, DateTime(w.start.year, w.start.month, w.start.day + 7));
      }
    });

    test('ay: ayın 1i dahil, sonraki ayın 1i hariç; Aralık → Ocak', () {
      final m = SummaryWindow.monthOf(DateTime(2026, 12, 31, 23));
      expect(m.kind, SummaryPeriodKind.month);
      expect(m.start, DateTime(2026, 12));
      expect(m.end, DateTime(2027));
      final feb = SummaryWindow.monthOf(DateTime(2028, 2, 29));
      expect(feb.start, DateTime(2028, 2));
      expect(feb.end, DateTime(2028, 3));
    });

    test('UTC çapa yerel güne çevrilir', () {
      final local = DateTime(2026, 12, 14, 0, 30);
      final w = SummaryWindow.weekOf(local.toUtc());
      expect(w, SummaryWindow.weekOf(local));
    });
  });

  group('buildPeriodDigest', () {
    final week = SummaryWindow.weekOf(DateTime(2026, 12, 16));
    final now = DateTime(2026, 12, 16, 12);

    test('yalnız alan + pencere + an ≤ now; diğerleri dışarıda', () {
      final cells = [
        _cell('in1', DateTime(2026, 12, 14), value: 2),
        _cell('in2', DateTime(2026, 12, 16, 12), value: 4), // = now: dahil
        _cell('future', DateTime(2026, 12, 16, 12, 0, 1), value: 9),
        _cell('before', DateTime(2026, 12, 13, 23, 59), value: 9),
        _cell('after', DateTime(2026, 12, 21), value: 9),
        _cell('other', DateTime(2026, 12, 15), domain: LifeDomain.life),
      ];
      final d = buildPeriodDigest(
        cells,
        domain: LifeDomain.health,
        window: week,
        now: now,
      );
      expect(d.sourceIds, ['in1', 'in2']);
      expect(d.futureExcluded, 1);
      expect(d.kinds, hasLength(1));
      final k = d.kinds.single;
      expect(k.kind, 'water');
      expect(k.count, 2);
      expect(k.days, 2);
      expect(k.valueCount, 2);
      expect(k.mean, 3);
      expect(k.min, 2);
      expect(k.max, 4);
      expect(k.first, DateTime(2026, 12, 14));
      expect(k.last, DateTime(2026, 12, 16, 12));
      expect(k.sourceIds, ['in1', 'in2']);
    });

    test('yaz saati haftası: Pazar 23:30 dahil, Pazartesi 00:00 hariç', () {
      // 2026-03-29 Pazar Avrupa'da yaz saatine geçiş günü.
      final dst = SummaryWindow.weekOf(DateTime(2026, 3, 27));
      final d = buildPeriodDigest(
        [
          _cell('in', DateTime(2026, 3, 29, 23, 30), value: 1),
          _cell('next', DateTime(2026, 3, 30), value: 1),
          _cell('prev', DateTime(2026, 3, 22, 23, 59), value: 1),
          _cell('mon', DateTime(2026, 3, 23), value: 1),
        ],
        domain: LifeDomain.health,
        window: dst,
        now: DateTime(2026, 4, 10),
      );
      expect(d.sourceIds, ['mon', 'in']);
    });

    test('ay penceresi: ay sonu dahil, sonraki ayın ilk anı hariç', () {
      final dec = SummaryWindow.monthOf(DateTime(2026, 12, 10));
      final d = buildPeriodDigest(
        [
          _cell('first', DateTime(2026, 12)),
          _cell('last', DateTime(2026, 12, 31, 23, 59)),
          _cell('jan', DateTime(2027)),
          _cell('nov', DateTime(2026, 11, 30, 23, 59)),
        ],
        domain: LifeDomain.health,
        window: dec,
        now: DateTime(2027, 2),
      );
      expect(d.sourceIds, ['first', 'last']);
      expect(d.window.kind, SummaryPeriodKind.month);
    });

    test('min/max zaman sırasından bağımsız (karışık değerler)', () {
      final d = buildPeriodDigest(
        [
          _cell('v1', DateTime(2026, 12, 14), value: 5),
          _cell('v2', DateTime(2026, 12, 15), value: 2),
          _cell('v3', DateTime(2026, 12, 16), value: 8),
        ],
        domain: LifeDomain.health,
        window: week,
        now: now,
      );
      final k = d.kinds.single;
      expect(k.min, 2);
      expect(k.max, 8);
      expect(k.mean, 5);
    });

    test(
      'aynı id, aynı recordedAt: daha geç an kazanır (sıradan bağımsız)',
      () {
        final rec = DateTime(2026, 12, 15, 3);
        // Geç ana KÜÇÜK değer: yük metni yedeği tek başına aynı sonucu vermez.
        final a = _cell('y', DateTime(2026, 12, 14), value: 7, recordedAt: rec);
        final b = _cell('y', DateTime(2026, 12, 15), value: 1, recordedAt: rec);
        for (final cells in [
          [a, b],
          [b, a],
        ]) {
          final d = buildPeriodDigest(
            cells,
            domain: LifeDomain.health,
            window: week,
            now: now,
          );
          expect(d.kinds.single.mean, 1);
          expect(d.kinds.single.first, DateTime(2026, 12, 15));
        }
      },
    );

    test('E18: açık "olmadı" 0 olarak girer ve ayrı sayılır', () {
      Cell absent(String id, DateTime at) => Cell(
        id: id,
        family: CellFamily.measurement,
        domain: LifeDomain.health,
        kind: 'water',
        label: 'water',
        occurredAt: at,
        recordedAt: at,
        provenance: Provenance.userStated,
        data: const {'absent': true},
      );
      final d = buildPeriodDigest(
        [
          _cell('w1', DateTime(2026, 12, 14), value: 2),
          _cell('w2', DateTime(2026, 12, 15), value: 2),
          _cell('w3', DateTime(2026, 12, 16), value: 2),
          absent('a1', DateTime(2026, 12, 14, 9)),
          absent('a2', DateTime(2026, 12, 15, 9)),
          _cell('none', DateTime(2026, 12, 16, 1)), // bahsedilmedi: dışarıda
        ],
        domain: LifeDomain.health,
        window: week,
        now: now,
      );
      final k = d.kinds.single;
      expect(k.count, 6);
      expect(k.valueCount, 5);
      expect(k.absentCount, 2);
      expect(k.mean, closeTo(1.2, 1e-12));
      expect(k.min, 0);
      expect(k.max, 2);
    });

    test('aynı id, tüm zaman/tür/etiket eşit: sonuç sıradan bağımsız', () {
      final rec = DateTime(2026, 12, 15, 3);
      final a = _cell('z', DateTime(2026, 12, 15), value: 1, recordedAt: rec);
      final b = _cell('z', DateTime(2026, 12, 15), value: 9, recordedAt: rec);
      PeriodDigest run(List<Cell> cs) => buildPeriodDigest(
        cs,
        domain: LifeDomain.health,
        window: week,
        now: now,
      );
      expect(run([a, b]), run([b, a]));
    });

    test('eşitlik ve hashCode: farklı alan/pencere eşit değil', () {
      final cells = [_cell('a', DateTime(2026, 12, 15), value: 1)];
      PeriodDigest run(SummaryWindow w) => buildPeriodDigest(
        cells,
        domain: LifeDomain.health,
        window: w,
        now: now,
      );
      final a = run(week);
      final b = run(SummaryWindow.weekOf(DateTime(2026, 12, 15)));
      expect(a, b);
      expect(a.hashCode, b.hashCode);
      expect(a.kinds.single.hashCode, b.kinds.single.hashCode);
      expect(run(SummaryWindow.monthOf(DateTime(2026, 12, 15))), isNot(a));
      expect(
        buildPeriodDigest(
          cells,
          domain: LifeDomain.life,
          window: week,
          now: now,
        ),
        isNot(a),
      );
      expect(week, isNot(SummaryWindow.weekOf(DateTime(2026, 12, 21))));
    });

    test('türetilmiş (inference) hücre kaynak olmaz, sayılır', () {
      final d = buildPeriodDigest(
        [
          _cell('a', DateTime(2026, 12, 15), value: 1),
          _cell(
            'inf',
            DateTime(2026, 12, 15),
            family: CellFamily.inference,
            kind: 'insight',
          ),
        ],
        domain: LifeDomain.health,
        window: week,
        now: now,
      );
      expect(d.sourceIds, ['a']);
      expect(d.derivedExcluded, 1);
      expect(d.kinds.map((k) => k.kind), ['water']);
    });

    test('sıra: kaynaklar (an, id); türler ada göre; girdi sırası önemsiz', () {
      final cells = [
        _cell('b', DateTime(2026, 12, 15, 8), kind: 'sleep', value: 7),
        _cell('a', DateTime(2026, 12, 15, 8), kind: 'water', value: 1),
        _cell('c', DateTime(2026, 12, 14, 9), kind: 'water', value: 3),
      ];
      final d1 = buildPeriodDigest(
        cells,
        domain: LifeDomain.health,
        window: week,
        now: now,
      );
      final d2 = buildPeriodDigest(
        cells.reversed.toList(),
        domain: LifeDomain.health,
        window: week,
        now: now,
      );
      expect(d1.sourceIds, ['c', 'a', 'b']);
      expect(d1.kinds.map((k) => k.kind), ['sleep', 'water']);
      expect(d1, d2);
    });

    test('aynı id bir kez; en son kaydedilen sürüm kazanır', () {
      final older = _cell(
        'x',
        DateTime(2026, 12, 15),
        value: 1,
        recordedAt: DateTime(2026, 12, 15, 1),
      );
      final newer = _cell(
        'x',
        DateTime(2026, 12, 15),
        value: 5,
        recordedAt: DateTime(2026, 12, 15, 2),
      );
      for (final cells in [
        [older, newer],
        [newer, older],
      ]) {
        final d = buildPeriodDigest(
          cells,
          domain: LifeDomain.health,
          window: week,
          now: now,
        );
        expect(d.sourceIds, ['x']);
        expect(d.kinds.single.count, 1);
        expect(d.kinds.single.mean, 5);
      }
    });

    test('sayısal olmayan ya da sonlu olmayan değer ortalamaya girmez', () {
      final d = buildPeriodDigest(
        [
          _cell('n1', DateTime(2026, 12, 14), value: double.nan),
          _cell('n2', DateTime(2026, 12, 14, 1), value: double.infinity),
          _cell('n3', DateTime(2026, 12, 14, 2), value: 'çok'),
          _cell('n4', DateTime(2026, 12, 14, 3)),
          _cell('ok', DateTime(2026, 12, 15), value: 6),
        ],
        domain: LifeDomain.health,
        window: week,
        now: now,
      );
      final k = d.kinds.single;
      expect(k.count, 5);
      expect(k.days, 2);
      expect(k.valueCount, 1);
      expect(k.mean, 6);
      expect(d.sourceIds, hasLength(5));
    });

    test('ölçüm olmayan aile: değer alanları boş', () {
      final d = buildPeriodDigest(
        [
          _cell(
            'e',
            DateTime(2026, 12, 15),
            family: CellFamily.event,
            kind: 'workout',
            value: 30,
          ),
        ],
        domain: LifeDomain.health,
        window: week,
        now: now,
      );
      final k = d.kinds.single;
      expect(k.count, 1);
      expect(k.valueCount, 0);
      expect(k.mean, isNull);
      expect(k.min, isNull);
      expect(k.max, isNull);
    });

    test('boş dönem: boş özet girdisi, isEmpty', () {
      final d = buildPeriodDigest(
        const [],
        domain: LifeDomain.vehicle,
        window: week,
        now: now,
      );
      expect(d.isEmpty, isTrue);
      expect(d.sourceIds, isEmpty);
      expect(d.kinds, isEmpty);
    });

    test('hassas kategori işaretlenir, süzülmez (rıza AI adımında)', () {
      List<String> ids(LifeDomain dom) => buildPeriodDigest(
        [_cell('s', DateTime(2026, 12, 15), domain: dom)],
        domain: dom,
        window: week,
        now: now,
      ).sourceIds;
      expect(
        buildPeriodDigest(
          const [],
          domain: LifeDomain.health,
          window: week,
          now: now,
        ).sensitiveCategory,
        'health',
      );
      expect(
        buildPeriodDigest(
          const [],
          domain: LifeDomain.finance,
          window: week,
          now: now,
        ).sensitiveCategory,
        'finance',
      );
      expect(
        buildPeriodDigest(
          const [],
          domain: LifeDomain.life,
          window: week,
          now: now,
        ).sensitiveCategory,
        isNull,
      );
      expect(ids(LifeDomain.finance), ['s']);
    });

    test('UTC saklanan an yerel güne göre pencereye girer', () {
      // Yerel Pazartesi 00:30 (UTC'de önceki gün olabilir) haftanın içinde.
      final local = DateTime(2026, 12, 14, 0, 30);
      final d = buildPeriodDigest(
        [_cell('u', local.toUtc(), value: 1)],
        domain: LifeDomain.health,
        window: week,
        now: now,
      );
      expect(d.sourceIds, ['u']);
      // Yerel Pazar 23:30 önceki haftadadır.
      final sun = DateTime(2026, 12, 13, 23, 30);
      final d2 = buildPeriodDigest(
        [_cell('p', sun.toUtc(), value: 1)],
        domain: LifeDomain.health,
        window: week,
        now: now,
      );
      expect(d2.sourceIds, isEmpty);
    });

    test('gün sayısı yerel takvim gününe göre', () {
      final d = buildPeriodDigest(
        [
          _cell('d1', DateTime(2026, 12, 15, 0, 1), value: 1),
          _cell('d2', DateTime(2026, 12, 15, 23, 59), value: 1),
          _cell('d3', DateTime(2026, 12, 16, 0, 1), value: 1),
        ],
        domain: LifeDomain.health,
        window: week,
        now: now,
      );
      expect(d.kinds.single.days, 2);
    });

    test('gün sayısı UTC saklanan anda da yerel güne göre', () {
      // Yerel gece yarısının iki yanı; UTC+3'te ikisi de UTC'de aynı gün.
      final d = buildPeriodDigest(
        [
          _cell('u1', DateTime(2026, 12, 14, 23, 30).toUtc(), value: 1),
          _cell('u2', DateTime(2026, 12, 15, 0, 30).toUtc(), value: 1),
        ],
        domain: LifeDomain.health,
        window: week,
        now: now,
      );
      expect(d.kinds.single.days, 2);
    });
  });

  group('LIFE-120b: çok büyük sonlu değerler (toplam taşması)', () {
    final week = SummaryWindow.weekOf(DateTime.utc(2026, 12, 16), clock: _utc);
    final now = DateTime.utc(2026, 12, 20);
    KindDigest one(List<double> values) => buildPeriodDigest(
      [
        for (var i = 0; i < values.length; i++)
          _cell('v$i', DateTime.utc(2026, 12, 14, i), value: values[i]),
      ],
      domain: LifeDomain.health,
      window: week,
      now: now,
      clock: _utc,
    ).kinds.single;

    test('aynı en büyük değer: ortalama sonsuz değil, değerin kendisi', () {
      const m = double.maxFinite;
      final k = one([m, m, m]);
      expect(k.mean, m);
      expect(k.mean!.isFinite, isTrue);
      expect(k.min, m);
      expect(k.max, m);
    });

    test('karışık işaretli büyük değerler: ortalama doğru ve sonlu', () {
      const m = double.maxFinite;
      final k = one([m, m, -m]);
      expect(k.mean, closeTo(m / 3, m * 1e-12));
      final neg = one([-m, -m, m]);
      expect(neg.mean, closeTo(-m / 3, m * 1e-12));
    });

    test('taşma yolunda ortalama sonlu ve [min, max] içinde', () {
      const m = double.maxFinite;
      for (final vs in [
        [m, m],
        [-m, -m, -m, -m],
        [m, m / 2, m / 4],
        [1e308, 1e308, 1e308, 1e308, 1e308],
      ]) {
        final k = one(vs);
        expect(k.mean!.isFinite, isTrue, reason: '$vs');
        expect(k.mean! >= k.min! && k.mean! <= k.max!, isTrue, reason: '$vs');
      }
    });

    test('olağan değerlerde sonuç bit bit aynı (taşmayan yol)', () {
      expect(one([0.1, 0.2, 0.3]).mean, (0.1 + 0.2 + 0.3) / 3);
    });
  });

  group('LIFE-120b: açık saat (ortam saat diliminden bağımsız)', () {
    // Tüm anlar UTC verilir; yerel takvim enjekte edilen saatle hesaplanır.
    // CI'da TZ=UTC iken de ayırt edicidir: aynı an iki saatte farklı sonuç.
    test('sistem saati: yerel duvar saati alanları', () {
      final local = DateTime(2026, 12, 14, 0, 30);
      final w = systemWallClock(local.toUtc());
      expect(w.isUtc, isTrue);
      expect([w.year, w.month, w.day, w.hour, w.minute], [2026, 12, 14, 0, 30]);
    });

    test('İstanbul (UTC+3): UTC Pazar 21:30 yerelde Pazartesi', () {
      final at = DateTime.utc(2026, 12, 13, 21, 30); // İst: Pzt 00:30
      final ist = SummaryWindow.weekOf(at, clock: _istanbul);
      final utc = SummaryWindow.weekOf(at, clock: _utc);
      expect(ist.startDay, DateTime.utc(2026, 12, 14));
      expect(ist.endDay, DateTime.utc(2026, 12, 21));
      expect(utc.startDay, DateTime.utc(2026, 12, 7));
      expect(ist, isNot(utc));
      expect(ist.contains(at, clock: _istanbul), isTrue);
      expect(ist.contains(at, clock: _utc), isFalse);
    });

    test('İstanbul: pencere ve gün sayısı enjekte saate göre', () {
      final cells = [
        _cell('a', DateTime.utc(2026, 12, 14, 20, 30), value: 1), // İst 23:30
        _cell('b', DateTime.utc(2026, 12, 14, 21, 30), value: 1), // İst 00:30
        // İst Pzt 00:00: hariç (UTC'de Pazar: dahil).
        _cell('c', DateTime.utc(2026, 12, 20, 21), kind: 'sleep'),
        // İst Pzt 00:00: dahil (UTC'de önceki Pazar: hariç).
        _cell('d', DateTime.utc(2026, 12, 13, 21), kind: 'sleep'),
      ];
      final now = DateTime.utc(2027);
      final ist = buildPeriodDigest(
        cells,
        domain: LifeDomain.health,
        window: SummaryWindow.weekOf(
          DateTime.utc(2026, 12, 16),
          clock: _istanbul,
        ),
        now: now,
        clock: _istanbul,
      );
      expect(ist.sourceIds, ['d', 'a', 'b']);
      // a İst 14 Aralık 23:30, b İst 15 Aralık 00:30: iki yerel gün.
      expect(ist.kinds.map((k) => k.kind), ['sleep', 'water']);
      expect(ist.kinds.last.days, 2);
      final utc = buildPeriodDigest(
        cells,
        domain: LifeDomain.health,
        window: SummaryWindow.weekOf(DateTime.utc(2026, 12, 16), clock: _utc),
        now: now,
        clock: _utc,
      );
      expect(utc.sourceIds, ['a', 'b', 'c']);
      // UTC'de a ve b aynı gün (14 Aralık).
      expect(utc.kinds.last.kind, 'water');
      expect(utc.kinds.last.days, 1);
    });

    test('Berlin yaz saati haftası: sınırlar duvar saatiyle', () {
      // 2026-03-29 Pazar 01:00Z yaz saatine geçiş (CET +1 → CEST +2).
      final w = SummaryWindow.weekOf(
        DateTime.utc(2026, 3, 27, 12),
        clock: _berlin,
      );
      expect(w.startDay, DateTime.utc(2026, 3, 23));
      expect(w.endDay, DateTime.utc(2026, 3, 30));
      // Başlangıç CET: Pzt 00:00 = 22 Mart 23:00Z.
      expect(w.contains(DateTime.utc(2026, 3, 22, 23), clock: _berlin), isTrue);
      expect(
        w.contains(DateTime.utc(2026, 3, 22, 22, 59), clock: _berlin),
        isFalse,
      );
      // Bitiş CEST: Pzt 00:00 = 29 Mart 22:00Z. Sabit +1 bunu Pazar sayardı.
      expect(
        w.contains(DateTime.utc(2026, 3, 29, 21, 59), clock: _berlin),
        isTrue,
      );
      expect(
        w.contains(DateTime.utc(2026, 3, 29, 22), clock: _berlin),
        isFalse,
      );
      expect(w.contains(DateTime.utc(2026, 3, 29, 22), clock: _cet), isTrue);
    });

    test('Berlin kış saatine dönüş haftası ve ay sınırı', () {
      // 2026-10-25 Pazar 01:00Z kışa dönüş; hafta 19–26 Ekim.
      final w = SummaryWindow.weekOf(
        DateTime.utc(2026, 10, 22),
        clock: _berlin,
      );
      expect(w.startDay, DateTime.utc(2026, 10, 19));
      // Başlangıç CEST: 18 Ekim 22:00Z; bitiş CET: 25 Ekim 23:00Z.
      expect(
        w.contains(DateTime.utc(2026, 10, 18, 22), clock: _berlin),
        isTrue,
      );
      expect(
        w.contains(DateTime.utc(2026, 10, 25, 22, 59), clock: _berlin),
        isTrue,
      );
      expect(
        w.contains(DateTime.utc(2026, 10, 25, 23), clock: _berlin),
        isFalse,
      );
      final oct = SummaryWindow.monthOf(
        DateTime.utc(2026, 10, 31, 23, 30), // Berlin: 1 Kasım 00:30
        clock: _berlin,
      );
      expect(oct.startDay, DateTime.utc(2026, 11));
      expect(oct.kind, SummaryPeriodKind.month);
    });

    test('İstanbul yıl değişimi haftası ve ay', () {
      final w = SummaryWindow.weekOf(
        DateTime.utc(2026, 12, 31, 22), // İst: 1 Ocak 2027 01:00
        clock: _istanbul,
      );
      expect(w.startDay, DateTime.utc(2026, 12, 28));
      expect(w.endDay, DateTime.utc(2027, 1, 4));
      final m = SummaryWindow.monthOf(
        DateTime.utc(2026, 12, 31, 22),
        clock: _istanbul,
      );
      expect(m.startDay, DateTime.utc(2027));
      expect(m.endDay, DateTime.utc(2027, 2));
    });
  });

  group('LIFE-120b: önceki dönemle karşılaştırma (saf)', () {
    test('önceki hafta ve önceki ay (Ocak → Aralık, artık yıl)', () {
      final w = SummaryWindow.weekOf(DateTime.utc(2027, 1, 1), clock: _utc);
      expect(w.previous.startDay, DateTime.utc(2026, 12, 21));
      expect(w.previous.endDay, w.startDay);
      expect(w.previous.kind, SummaryPeriodKind.week);
      final jan = SummaryWindow.monthOf(DateTime.utc(2027, 1, 15), clock: _utc);
      expect(jan.previous.startDay, DateTime.utc(2026, 12));
      expect(jan.previous.endDay, jan.startDay);
      final mar = SummaryWindow.monthOf(DateTime.utc(2028, 3, 3), clock: _utc);
      expect(mar.previous.startDay, DateTime.utc(2028, 2));
      expect(mar.previous, SummaryWindow.monthOf(DateTime.utc(2028, 2, 29)));
    });

    final cur = SummaryWindow.weekOf(DateTime.utc(2026, 12, 16), clock: _utc);
    // LIFE-120c: hafta bitmiş (koşan hafta ayrı grupta).
    final now = DateTime.utc(2026, 12, 21);
    PeriodDigest digest(SummaryWindow w, List<Cell> cells) => buildPeriodDigest(
      cells,
      domain: LifeDomain.health,
      window: w,
      now: now,
      clock: _utc,
    );

    test('tür birleşimi ada göre; sayı farkı ve ortalama farkı', () {
      final c = digest(cur, [
        _cell('c1', DateTime.utc(2026, 12, 14), value: 4),
        _cell('c2', DateTime.utc(2026, 12, 15), value: 6),
        _cell('s1', DateTime.utc(2026, 12, 15), kind: 'sleep', value: 7),
      ]);
      final p = digest(cur.previous, [
        _cell('p1', DateTime.utc(2026, 12, 8), value: 2),
        _cell(
          'r1',
          DateTime.utc(2026, 12, 9),
          kind: 'run',
          family: CellFamily.event,
        ),
      ]);
      final ch = comparePeriodDigests(c, p);
      expect(ch.map((e) => e.kind), ['run', 'sleep', 'water']);
      final run = ch[0];
      expect(run.currentCount, 0);
      expect(run.previousCount, 1);
      expect(run.countDelta, -1);
      expect(run.meanDelta, isNull);
      final sleep = ch[1];
      expect(sleep.currentCount, 1);
      expect(sleep.previousCount, 0);
      expect(sleep.meanDelta, isNull);
      final water = ch[2];
      expect(water.countDelta, 1);
      expect(water.meanDelta, 3); // 5 - 2
    });

    test('ortalama farkı temsil edilemezse yok (sonsuz değil)', () {
      const m = double.maxFinite;
      final c = digest(cur, [_cell('c', DateTime.utc(2026, 12, 14), value: m)]);
      final p = digest(cur.previous, [
        _cell('p', DateTime.utc(2026, 12, 8), value: -m),
      ]);
      final water = comparePeriodDigests(c, p).single;
      expect(water.countDelta, 0);
      expect(water.meanDelta, isNull);
    });

    test('önceki dönem değilse ya da alan farklıysa hata', () {
      final c = digest(cur, const []);
      expect(
        () => comparePeriodDigests(c, digest(cur, const [])),
        throwsArgumentError,
      );
      final otherDomain = buildPeriodDigest(
        const [],
        domain: LifeDomain.life,
        window: cur.previous,
        now: now,
        clock: _utc,
      );
      expect(() => comparePeriodDigests(c, otherDomain), throwsArgumentError);
    });
  });

  group('LIFE-120c: koşan dönem eş uzunlukla kıyaslanır', () {
    final cur = SummaryWindow.weekOf(DateTime.utc(2026, 12, 16), clock: _utc);

    test('dönem bitmediyse kesim duvar saatidir; bittiyse yok', () {
      final running = buildPeriodDigest(
        const [],
        domain: LifeDomain.health,
        window: cur,
        now: DateTime.utc(2026, 12, 16, 10),
      );
      expect(running.isPartial, isTrue);
      expect(running.through, DateTime.utc(2026, 12, 16, 10));
      final done = buildPeriodDigest(
        const [],
        domain: LifeDomain.health,
        window: cur,
        now: DateTime.utc(2026, 12, 21),
      );
      expect(done.isPartial, isFalse);
      expect(done.through, isNull);
      // 20 Aralık 21:00Z İstanbul'da 21 Aralık 00:00: İstanbul haftası bitti,
      // UTC haftası bitmedi.
      final at = DateTime.utc(2026, 12, 20, 21);
      final ist = buildPeriodDigest(
        const [],
        domain: LifeDomain.health,
        window: SummaryWindow.weekOf(
          DateTime.utc(2026, 12, 16),
          clock: _istanbul,
        ),
        now: at,
      );
      expect(ist.isPartial, isFalse);
      final utc = buildPeriodDigest(
        const [],
        domain: LifeDomain.health,
        window: cur,
        now: at,
      );
      expect(utc.isPartial, isTrue);
    });

    test('önceki hafta aynı geçen süreyle kesilir (kesim dahil)', () {
      final now = DateTime.utc(2026, 12, 16, 10);
      final cells = [
        _cell('c1', DateTime.utc(2026, 12, 15), value: 6),
        _cell('p1', DateTime.utc(2026, 12, 8), value: 2),
        _cell('p2', DateTime.utc(2026, 12, 9, 10), value: 4), // tam kesim
        _cell('p3', DateTime.utc(2026, 12, 9, 10, 1), value: 100),
        _cell('p4', DateTime.utc(2026, 12, 12), value: 100),
      ];
      final c = buildPeriodDigest(
        cells,
        domain: LifeDomain.health,
        window: cur,
        now: now,
      );
      final p = buildPreviousPeriodDigest(cells, current: c);
      expect(p.window, cur.previous);
      expect(p.through, DateTime.utc(2026, 12, 9, 10));
      expect(p.sourceIds, ['p1', 'p2']);
      expect(p.futureExcluded, 2);
      final water = comparePeriodDigests(c, p).single;
      expect(water.previousCount, 2);
      expect(water.previousMean, 3);
      expect(water.meanDelta, 3);
      expect(water.meanDeltaStatus, MeanDeltaStatus.available);
    });

    test('koşan dönem tam önceki dönemle kıyaslanmaz', () {
      final now = DateTime.utc(2026, 12, 16, 10);
      final c = buildPeriodDigest(
        const [],
        domain: LifeDomain.health,
        window: cur,
        now: now,
      );
      final fullPrevious = buildPeriodDigest(
        const [],
        domain: LifeDomain.health,
        window: cur.previous,
        now: now,
      );
      expect(fullPrevious.isPartial, isFalse);
      expect(() => comparePeriodDigests(c, fullPrevious), throwsArgumentError);
      // Tersi: bitmiş dönem kesilmiş önceki dönemle de kıyaslanmaz.
      final done = buildPeriodDigest(
        const [],
        domain: LifeDomain.health,
        window: cur,
        now: DateTime.utc(2026, 12, 21),
      );
      final cut = buildPreviousPeriodDigest(const [], current: c);
      expect(cut.isPartial, isTrue);
      expect(() => comparePeriodDigests(done, cut), throwsArgumentError);
    });

    test('İstanbul: kesim yerel duvar saatiyle hizalanır', () {
      final w = SummaryWindow.weekOf(
        DateTime.utc(2026, 12, 16),
        clock: _istanbul,
      );
      final now = DateTime.utc(2026, 12, 16, 7); // İst 10:00
      final cells = [
        _cell('in', DateTime.utc(2026, 12, 9, 6, 30)), // İst 09:30
        _cell('out', DateTime.utc(2026, 12, 9, 7, 30)), // İst 10:30
      ];
      final c = buildPeriodDigest(
        cells,
        domain: LifeDomain.health,
        window: w,
        now: now,
      );
      expect(c.through, DateTime.utc(2026, 12, 16, 10));
      final p = buildPreviousPeriodDigest(cells, current: c);
      expect(p.through, DateTime.utc(2026, 12, 9, 10));
      expect(p.sourceIds, ['in']);
    });

    test('ay: aynı gün ve saate kadar; önceki ay kısaysa tamamı', () {
      final mar = SummaryWindow.monthOf(DateTime.utc(2027, 3, 10), clock: _utc);
      final cells = [
        _cell('f15', DateTime.utc(2027, 2, 15, 9)),
        _cell('f15b', DateTime.utc(2027, 2, 15, 11)),
        _cell('f28', DateTime.utc(2027, 2, 28, 23)),
      ];
      final mid = buildPeriodDigest(
        cells,
        domain: LifeDomain.health,
        window: mar,
        now: DateTime.utc(2027, 3, 15, 10),
      );
      final pMid = buildPreviousPeriodDigest(cells, current: mid);
      expect(pMid.through, DateTime.utc(2027, 2, 15, 10));
      expect(pMid.sourceIds, ['f15']);
      final late = buildPeriodDigest(
        cells,
        domain: LifeDomain.health,
        window: mar,
        now: DateTime.utc(2027, 3, 31, 10),
      );
      expect(late.isPartial, isTrue);
      final pLate = buildPreviousPeriodDigest(cells, current: late);
      // Şubat'ın 28 günü 30 gün 10 saatten kısa: önceki ayın tamamı.
      expect(pLate.through, isNull);
      expect(pLate.sourceIds, ['f15', 'f15b', 'f28']);
      expect(comparePeriodDigests(late, pLate).single.previousCount, 3);
    });
  });

  group('LIFE-120c: saat uyumu', () {
    test('pencerenin saatinden farklı saat verilirse hata', () {
      final w = SummaryWindow.weekOf(DateTime.utc(2026, 12, 16), clock: _utc);
      expect(
        () => buildPeriodDigest(
          const [],
          domain: LifeDomain.health,
          window: w,
          now: DateTime.utc(2027),
          clock: _istanbul,
        ),
        throwsArgumentError,
      );
      // Aynı saat açıkça verilirse kabul.
      buildPeriodDigest(
        const [],
        domain: LifeDomain.health,
        window: w,
        now: DateTime.utc(2027),
        clock: _utc,
      );
    });

    test('saat verilmezse pencerenin saati kullanılır', () {
      final w = SummaryWindow.weekOf(
        DateTime.utc(2026, 12, 16),
        clock: _istanbul,
      );
      // İst Pzt 14 Aralık 00:30 (UTC'de Pazar 13 Aralık: dışarıda olurdu).
      final d = buildPeriodDigest(
        [_cell('a', DateTime.utc(2026, 12, 13, 21, 30))],
        domain: LifeDomain.health,
        window: w,
        now: DateTime.utc(2027),
      );
      expect(d.sourceIds, ['a']);
      expect(w.contains(DateTime.utc(2026, 12, 13, 21, 30)), isTrue);
    });

    test('farklı saatle kurulmuş dönemler kıyaslanmaz', () {
      final now = DateTime.utc(2027);
      final c = buildPeriodDigest(
        const [],
        domain: LifeDomain.health,
        window: SummaryWindow.weekOf(DateTime.utc(2026, 12, 16), clock: _utc),
        now: now,
      );
      // Takvim günleri aynı (7–14 Aralık), saat farklı.
      final otherClock = SummaryWindow.weekOf(
        DateTime.utc(2026, 12, 9),
        clock: _istanbul,
      );
      expect(otherClock, c.window.previous);
      final p = buildPeriodDigest(
        const [],
        domain: LifeDomain.health,
        window: otherClock,
        now: now,
      );
      expect(() => comparePeriodDigests(c, p), throwsArgumentError);
    });
  });

  group('LIFE-120c: ortalama farkı durumu', () {
    final cur = SummaryWindow.weekOf(DateTime.utc(2026, 12, 16), clock: _utc);
    final now = DateTime.utc(2026, 12, 21);
    PeriodDigest digest(SummaryWindow w, List<Cell> cells) => buildPeriodDigest(
      cells,
      domain: LifeDomain.health,
      window: w,
      now: now,
    );

    test('eksik değer ile temsil edilemeyen fark ayrışır', () {
      const m = double.maxFinite;
      final c = digest(cur, [
        _cell('w', DateTime.utc(2026, 12, 14), value: m),
        _cell('s', DateTime.utc(2026, 12, 14), kind: 'sleep', value: 7),
        _cell('t', DateTime.utc(2026, 12, 14), kind: 'steps', value: 10),
      ]);
      final p = digest(cur.previous, [
        _cell('pw', DateTime.utc(2026, 12, 8), value: -m),
        _cell('pt', DateTime.utc(2026, 12, 8), kind: 'steps', value: 4),
      ]);
      final ch = {for (final k in comparePeriodDigests(c, p)) k.kind: k};
      expect(ch['water']!.meanDelta, isNull);
      expect(ch['water']!.meanDeltaStatus, MeanDeltaStatus.notRepresentable);
      expect(ch['sleep']!.meanDelta, isNull);
      expect(ch['sleep']!.meanDeltaStatus, MeanDeltaStatus.missingValues);
      expect(ch['steps']!.meanDelta, 6);
      expect(ch['steps']!.meanDeltaStatus, MeanDeltaStatus.available);
    });
  });

  group('LIFE-120c: gün başına toplam', () {
    test('yerel gün başına toplam ve günlük toplam ortalaması', () {
      final w = SummaryWindow.weekOf(
        DateTime.utc(2026, 12, 16),
        clock: _istanbul,
      );
      final cells = [
        // İst 15 Aralık: 01:00 ve 02:00 (UTC'de 14 Aralık 22:00 ve 23:00).
        _cell('a', DateTime.utc(2026, 12, 14, 22), value: 1),
        _cell('b', DateTime.utc(2026, 12, 14, 23), value: 2),
        Cell(
          id: 'z',
          family: CellFamily.measurement,
          domain: LifeDomain.health,
          kind: 'water',
          label: 'water',
          occurredAt: DateTime.utc(2026, 12, 15, 6),
          recordedAt: DateTime.utc(2026, 12, 15, 6),
          provenance: Provenance.userStated,
          data: const {'absent': true},
        ),
        _cell('c', DateTime.utc(2026, 12, 16, 9), value: 4),
        _cell('n', DateTime.utc(2026, 12, 17, 9)), // değersiz: gün yok
      ];
      final k = buildPeriodDigest(
        cells,
        domain: LifeDomain.health,
        window: w,
        now: DateTime.utc(2027),
      ).kinds.single;
      expect(k.dayTotals, [
        DayTotal(day: DateTime.utc(2026, 12, 15), total: 3, valueCount: 3),
        DayTotal(day: DateTime.utc(2026, 12, 16), total: 4, valueCount: 1),
      ]);
      expect(k.dailyTotalMean, 3.5);
      expect(k.mean, 7 / 4);
      expect(k.days, 3);
    });

    test('gün toplamı taşarsa toplam sonsuz, ortalaması yok', () {
      const m = double.maxFinite;
      final k = buildPeriodDigest(
        [
          _cell('a', DateTime.utc(2026, 12, 14, 1), value: m),
          _cell('b', DateTime.utc(2026, 12, 14, 2), value: m),
          _cell('c', DateTime.utc(2026, 12, 15, 2), value: 1),
        ],
        domain: LifeDomain.health,
        window: SummaryWindow.weekOf(DateTime.utc(2026, 12, 16), clock: _utc),
        now: DateTime.utc(2027),
      ).kinds.single;
      expect(k.dayTotals.first.total, double.infinity);
      expect(k.dayTotals.last.total, 1);
      expect(k.dailyTotalMean, isNull);
      expect(k.mean, isNotNull);
    });

    test('değeri olmayan türde gün toplamı boş', () {
      final k = buildPeriodDigest(
        [_cell('r', DateTime.utc(2026, 12, 14), kind: 'run')],
        domain: LifeDomain.health,
        window: SummaryWindow.weekOf(DateTime.utc(2026, 12, 16), clock: _utc),
        now: DateTime.utc(2027),
      ).kinds.single;
      expect(k.dayTotals, isEmpty);
      expect(k.dailyTotalMean, isNull);
    });
  });

  group('LIFE-120c: inceleme bulguları (kenarlar)', () {
    PeriodDigest build(SummaryWindow w, DateTime now, [List<Cell>? cells]) =>
        buildPeriodDigest(
          cells ?? const [],
          domain: LifeDomain.health,
          window: w,
          now: now,
        );

    test('başlamamış dönem: kısmi ama kıyaslanamaz (sessiz kayıp yok)', () {
      final next = SummaryWindow.weekOf(
        DateTime.utc(2026, 12, 23),
        clock: _utc,
      );
      final cells = [_cell('p', DateTime.utc(2026, 12, 15), value: 1)];
      final c = build(next, DateTime.utc(2026, 12, 16, 10), cells);
      expect(c.isPartial, isTrue);
      expect(c.through!.isBefore(next.startDay), isTrue);
      expect(
        () => buildPreviousPeriodDigest(cells, current: c),
        throwsArgumentError,
      );
      final p = build(next.previous, DateTime.utc(2026, 12, 16, 10), cells);
      expect(() => comparePeriodDigests(c, p), throwsArgumentError);
    });

    test('artık yıl: 29 Mart → 29 Şubat aynı saat; 30 Mart → Şubat tamamı', () {
      final mar = SummaryWindow.monthOf(DateTime.utc(2028, 3, 10), clock: _utc);
      final p29 = buildPreviousPeriodDigest(
        const [],
        current: build(mar, DateTime.utc(2028, 3, 29, 10)),
      );
      expect(p29.through, DateTime.utc(2028, 2, 29, 10));
      final p30 = buildPreviousPeriodDigest(
        const [],
        current: build(mar, DateTime.utc(2028, 3, 30, 10)),
      );
      expect(p30.through, isNull);
    });

    test('ay: now == bitiş bütündür; Ocak → Aralık hizası', () {
      final mar = SummaryWindow.monthOf(DateTime.utc(2027, 3, 10), clock: _utc);
      expect(build(mar, DateTime.utc(2027, 4)).isPartial, isFalse);
      expect(
        build(mar, DateTime.utc(2027, 3, 31, 23, 59, 59, 999, 999)).isPartial,
        isTrue,
      );
      final jan = SummaryWindow.monthOf(DateTime.utc(2027, 1, 5), clock: _utc);
      final p = buildPreviousPeriodDigest(
        const [],
        current: build(jan, DateTime.utc(2027, 1, 10, 8)),
      );
      expect(p.window.startDay, DateTime.utc(2026, 12));
      expect(p.through, DateTime.utc(2026, 12, 10, 8));
    });

    test('Berlin: önceki hafta yaz saatine geçiş haftası, kesim CET', () {
      // Hafta 30 Mart–5 Nisan 2026 (CEST); önceki hafta 23–29 Mart (geçiş).
      final w = SummaryWindow.weekOf(DateTime.utc(2026, 4, 1), clock: _berlin);
      final now = DateTime.utc(2026, 4, 1, 8); // Berlin CEST 10:00
      final cells = [
        _cell('in', DateTime.utc(2026, 3, 25, 8, 30)), // CET 09:30
        _cell('out', DateTime.utc(2026, 3, 25, 9, 30)), // CET 10:30
      ];
      final c = buildPeriodDigest(
        cells,
        domain: LifeDomain.health,
        window: w,
        now: now,
      );
      expect(c.through, DateTime.utc(2026, 4, 1, 10));
      final p = buildPreviousPeriodDigest(cells, current: c);
      expect(p.through, DateTime.utc(2026, 3, 25, 10));
      // Sabit +2 saat 'in'i 10:30 sayıp dışarıda bırakırdı.
      expect(p.sourceIds, ['in']);
    });

    test('her çağrıda kurulan kapanış farklı saat sayılır (ret)', () {
      final w = SummaryWindow.weekOf(DateTime.utc(2026, 12, 16), clock: _utc);
      expect(
        () => buildPeriodDigest(
          const [],
          domain: LifeDomain.health,
          window: w,
          now: DateTime.utc(2027),
          clock: (at) => _utc(at),
        ),
        throwsArgumentError,
      );
    });

    test('yeni alanlar eşitliğe girer', () {
      final w = SummaryWindow.weekOf(DateTime.utc(2026, 12, 16), clock: _utc);
      expect(
        build(w, DateTime.utc(2026, 12, 16)),
        isNot(build(w, DateTime.utc(2026, 12, 17))),
      );
      expect(build(w, DateTime.utc(2027)), build(w, DateTime.utc(2028)));
      KindChange change(MeanDeltaStatus s) => KindChange(
        kind: 'k',
        currentCount: 1,
        previousCount: 1,
        currentMean: null,
        previousMean: null,
        meanDelta: null,
        meanDeltaStatus: s,
      );
      expect(
        change(MeanDeltaStatus.missingValues),
        isNot(change(MeanDeltaStatus.notRepresentable)),
      );
      KindDigest kind(List<DayTotal> totals, double? dailyMean) => KindDigest(
        kind: 'k',
        count: 1,
        days: 1,
        first: DateTime.utc(2026),
        last: DateTime.utc(2026),
        valueCount: 1,
        absentCount: 0,
        mean: 1,
        min: 1,
        max: 1,
        sourceIds: const ['a'],
        dayTotals: totals,
        dailyTotalMean: dailyMean,
      );
      final t1 = DayTotal(day: DateTime.utc(2026), total: 1, valueCount: 1);
      final t2 = DayTotal(day: DateTime.utc(2026), total: 2, valueCount: 1);
      expect(kind([t1], 1), kind([t1], 1));
      expect(kind([t1], 1).hashCode, kind([t1], 1).hashCode);
      expect(kind([t1], 1), isNot(kind([t2], 1)));
      expect(kind([t1], 1), isNot(kind([t1], 2)));
    });
  });

  group('LIFE-120c: kaynak listesi sınırı', () {
    const ids = ['a', 'b', 'c', 'd', 'e'];

    test('sıra korunur, kesilirse işaretlenir', () {
      final s = capSources(ids, 3);
      expect(s.ids, ['a', 'b', 'c']);
      expect(s.total, 5);
      expect(s.omitted, 2);
      expect(s.truncated, isTrue);
      final all = capSources(ids, 5);
      expect(all.ids, ids);
      expect(all.truncated, isFalse);
      expect(capSources(ids, 9).ids, ids);
      final none = capSources(ids, 0);
      expect(none.ids, isEmpty);
      expect(none.truncated, isTrue);
      expect(capSources(const [], 0).truncated, isFalse);
    });

    test('negatif sınır hata; dönen liste değiştirilemez', () {
      expect(() => capSources(ids, -1), throwsArgumentError);
      expect(() => capSources(ids, 2).ids.add('x'), throwsUnsupportedError);
    });
  });
}

/// Test saatleri: anı UTC'ye çevirip sabit/kurallı ofset ekler; dönen değer
/// UTC işaretli duvar saatidir (sistem saat diliminden bağımsız).
DateTime _utc(DateTime at) => at.toUtc();
DateTime _istanbul(DateTime at) => at.toUtc().add(const Duration(hours: 3));
DateTime _cet(DateTime at) => at.toUtc().add(const Duration(hours: 1));

/// Avrupa kuralı: Mart'ın son Pazarı 01:00Z → Ekim'in son Pazarı 01:00Z
/// arası CEST (+2), dışı CET (+1).
DateTime _berlin(DateTime at) {
  final u = at.toUtc();
  DateTime lastSunday(int month) {
    final last = DateTime.utc(u.year, month + 1, 0);
    return DateTime.utc(u.year, month, last.day - last.weekday % 7, 1);
  }

  final summer = !u.isBefore(lastSunday(3)) && u.isBefore(lastSunday(10));
  return u.add(Duration(hours: summer ? 2 : 1));
}
