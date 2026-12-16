// LIFE-120a (E21 adım 1): alan + dönem özet GİRDİSİ. Saf hesap: yazım yok,
// AI yok, metin yok. Testler TZ UTC, Europe/Istanbul ve Europe/Berlin altında
// koşulur (yerel takvim günü sınırları).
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
}
