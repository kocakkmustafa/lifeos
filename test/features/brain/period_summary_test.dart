// LIFE-120d: dönem özetinin ekran kuralı (saf). Hassas alan anahtarı
// kapalıyken ve alan bilinmiyorken hiçbir sayı ya da kaynak üretilmez;
// sayılar LIFE-120a..c hesabıyla aynıdır; az veri dürüst kalır.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/brain/domain/memory_derivation.dart';
import 'package:lifeos/features/brain/domain/period_digest.dart';
import 'package:lifeos/features/brain/domain/period_summary.dart';

/// Ortamın saat diliminden bağımsız: duvar saati UTC.
DateTime _utc(DateTime at) => at.toUtc();

// 2026-12-16 Çarşamba 12:00 UTC: bu hafta 14 Ara Pazartesi'den başlar.
final _now = DateTime.utc(2026, 12, 16, 12);

Cell _m(
  String id,
  LifeDomain domain,
  String kind,
  DateTime at, {
  double? value,
  bool absent = false,
  CellFamily family = CellFamily.measurement,
}) => Cell(
  id: id,
  family: family,
  domain: domain,
  kind: kind,
  label: kind,
  occurredAt: at,
  recordedAt: at,
  provenance: Provenance.userStated,
  data: {'value': ?value, if (absent) 'absent': true},
);

/// Dokunulursa testi düşüren hücre listesi: gizli alanda depoya/hücrelere
/// hiç bakılmadığını kanıtlar.
class _Untouchable extends Iterable<Cell> {
  @override
  Iterator<Cell> get iterator =>
      throw StateError('hidden area must not read cells');
}

const _allOn = {'health', 'finance', 'relationships'};

void main() {
  group('periodSummaryAreaVisible', () {
    test('hassas alan yalnız kendi anahtarı açıkken görünür', () {
      expect(periodSummaryAreaVisible(LifeDomain.health, _allOn), isTrue);
      expect(periodSummaryAreaVisible(LifeDomain.finance, _allOn), isTrue);
      expect(periodSummaryAreaVisible(LifeDomain.health, {'finance'}), isFalse);
      expect(periodSummaryAreaVisible(LifeDomain.finance, {'health'}), isFalse);
      expect(periodSummaryAreaVisible(LifeDomain.health, const {}), isFalse);
      expect(periodSummaryAreaVisible(LifeDomain.finance, const {}), isFalse);
    });

    test('hassas olmayan alan anahtarlardan bağımsız görünür', () {
      for (final d in [
        LifeDomain.life,
        LifeDomain.education,
        LifeDomain.vehicle,
      ]) {
        expect(periodSummaryAreaVisible(d, const {}), isTrue, reason: '$d');
      }
    });

    test('bilinmeyen alan (null) hiçbir anahtarla görünmez', () {
      expect(periodSummaryAreaVisible(null, _allOn), isFalse);
      expect(periodSummaryAreaVisible(null, const {}), isFalse);
    });

    test('hafıza türetmesinin hassas eşlemesiyle tutarlı', () {
      // Her alan için: hassas kategorisi varsa görünürlük o kategorinin
      // anahtarına bağlıdır; hepsi kapalıyken hiçbir hassas alan görünmez.
      for (final d in LifeDomain.values) {
        final cat = sensitiveOfDomain(d);
        if (cat == null) {
          expect(periodSummaryAreaVisible(d, const {}), isTrue);
        } else {
          expect(periodSummaryAreaVisible(d, {cat}), isTrue, reason: '$d');
          expect(
            periodSummaryAreaVisible(d, {
              ...MemorySensitive.all.where((c) => c != cat),
            }),
            isFalse,
            reason: '$d',
          );
        }
      }
    });

    test('seçici listesi kapalı hassas alanı içermez', () {
      expect(visiblePeriodSummaryAreas(const {}), [
        LifeDomain.life,
        LifeDomain.education,
        LifeDomain.vehicle,
      ]);
      expect(visiblePeriodSummaryAreas({'health'}), [
        LifeDomain.health,
        LifeDomain.life,
        LifeDomain.education,
        LifeDomain.vehicle,
      ]);
      expect(visiblePeriodSummaryAreas(_allOn), LifeDomain.values);
    });
  });

  group('buildPeriodSummary gizli alan', () {
    for (final (area, enabled) in [
      (LifeDomain.health, <String>{'finance', 'relationships'}),
      (LifeDomain.finance, <String>{'health', 'relationships'}),
      (null, _allOn),
    ]) {
      test('$area anahtar kapalı/bilinmiyor: Hidden, hücrelere bakılmaz', () {
        final s = buildPeriodSummary(
          _Untouchable(),
          area: area,
          period: SummaryPeriodKind.week,
          now: _now,
          enabledSensitive: enabled,
          clock: _utc,
        );
        expect(s, isA<PeriodSummaryHidden>());
      });
    }

    test('anahtar açılınca aynı veri hesaplanır', () {
      final cells = [
        _m(
          'h1',
          LifeDomain.health,
          'sleep',
          DateTime.utc(2026, 12, 14, 8),
          value: 7,
        ),
      ];
      final off = buildPeriodSummary(
        cells,
        area: LifeDomain.health,
        period: SummaryPeriodKind.week,
        now: _now,
        enabledSensitive: const {},
        clock: _utc,
      );
      final on = buildPeriodSummary(
        cells,
        area: LifeDomain.health,
        period: SummaryPeriodKind.week,
        now: _now,
        enabledSensitive: {'health'},
        clock: _utc,
      );
      expect(off, isA<PeriodSummaryHidden>());
      expect((on as PeriodSummaryReady).current.sourceIds, ['h1']);
    });
  });

  group('buildPeriodSummary hesap', () {
    final cells = [
      // Bu hafta (14 Ara Pzt..): sleep 3 değer, water 1 değer.
      _m(
        's1',
        LifeDomain.life,
        'sleep',
        DateTime.utc(2026, 12, 14, 8),
        value: 6,
      ),
      _m(
        's2',
        LifeDomain.life,
        'sleep',
        DateTime.utc(2026, 12, 15, 8),
        value: 8,
      ),
      _m(
        's3',
        LifeDomain.life,
        'sleep',
        DateTime.utc(2026, 12, 16, 8),
        absent: true,
      ),
      _m(
        'w1',
        LifeDomain.life,
        'water',
        DateTime.utc(2026, 12, 15, 9),
        value: 2,
      ),
      // Önceki hafta, eş süre içinde (Pzt..Çar 12:00).
      _m(
        'p1',
        LifeDomain.life,
        'sleep',
        DateTime.utc(2026, 12, 7, 8),
        value: 5,
      ),
      _m(
        'p2',
        LifeDomain.life,
        'sleep',
        DateTime.utc(2026, 12, 8, 8),
        value: 5,
      ),
      _m(
        'pw',
        LifeDomain.life,
        'water',
        DateTime.utc(2026, 12, 8, 9),
        value: 1,
      ),
      // Önceki hafta, eş sürenin DIŞINDA (Çar 13:00): kıyasa girmez.
      _m(
        'px',
        LifeDomain.life,
        'sleep',
        DateTime.utc(2026, 12, 9, 13),
        value: 100,
      ),
      // Başka alan (sağlık): life özetine girmez.
      _m(
        'hx',
        LifeDomain.health,
        'sleep',
        DateTime.utc(2026, 12, 15, 8),
        value: 99,
      ),
      // Gelecek: girmez.
      _m(
        'fx',
        LifeDomain.life,
        'sleep',
        DateTime.utc(2026, 12, 17, 8),
        value: 99,
      ),
    ];

    PeriodSummaryReady build({int maxSources = kPeriodSummaryMaxSources}) =>
        buildPeriodSummary(
              cells,
              area: LifeDomain.life,
              period: SummaryPeriodKind.week,
              now: _now,
              enabledSensitive: const {},
              clock: _utc,
              maxSources: maxSources,
            )
            as PeriodSummaryReady;

    test('LIFE-120a..c ile aynı sayılar; başka alan ve gelecek girmez', () {
      final s = build();
      expect(s.current.sourceIds, ['s1', 's2', 'w1', 's3']);
      expect(s.previous.sourceIds, ['p1', 'p2', 'pw']);
      final sleep = s.currentKind('sleep')!;
      expect(sleep.count, 3);
      expect(sleep.valueCount, 3);
      expect(sleep.absentCount, 1);
      expect(sleep.mean, closeTo(14 / 3, 1e-12));
      final c = s.changes.firstWhere((c) => c.kind == 'sleep');
      expect(c.meanDelta, closeTo(14 / 3 - 5, 1e-12));
      expect(s.meanDeltaShown(c), isTrue);
    });

    test('tek değerli türde ortalama farkı gösterilmez', () {
      final s = build();
      final water = s.changes.firstWhere((c) => c.kind == 'water');
      // Hesap bir fark üretir (2 - 1) ama ikisi de tek değer: gösterilmez.
      expect(water.meanDeltaStatus, MeanDeltaStatus.available);
      expect(s.meanDeltaShown(water), isFalse);
    });

    test('kaynak listesi sınırlanır, eksik sayı söylenir', () {
      final s = build(maxSources: 2);
      expect(s.cited.ids, ['s1', 's2']);
      expect(s.cited.omitted, 2);
      expect([for (final c in s.sources) c.id], ['s1', 's2']);
    });

    test('kayıt yoksa boş; uydurma sayı yok', () {
      final s =
          buildPeriodSummary(
                const <Cell>[],
                area: LifeDomain.education,
                period: SummaryPeriodKind.month,
                now: _now,
                enabledSensitive: const {},
                clock: _utc,
              )
              as PeriodSummaryReady;
      expect(s.isEmpty, isTrue);
      expect(s.changes, isEmpty);
      expect(s.sources, isEmpty);
    });

    test('türetilmiş (AI çıkarımı) hücre kaynak olmaz', () {
      final s =
          buildPeriodSummary(
                [
                  _m(
                    'i1',
                    LifeDomain.life,
                    'sleep',
                    DateTime.utc(2026, 12, 14, 8),
                    value: 9,
                    family: CellFamily.inference,
                  ),
                ],
                area: LifeDomain.life,
                period: SummaryPeriodKind.week,
                now: _now,
                enabledSensitive: const {},
                clock: _utc,
              )
              as PeriodSummaryReady;
      expect(s.isEmpty, isTrue);
      expect(s.current.derivedExcluded, 1);
    });
  });
}
