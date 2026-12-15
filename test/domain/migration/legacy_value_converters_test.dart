import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/migration/legacy_value_converters.dart';
import 'package:lifeos/domain/registry/kind_registry.dart';
import 'package:lifeos/domain/registry/local_day.dart';
import 'package:lifeos/domain/registry/money.dart';
import 'package:lifeos/domain/registry/registry_envelope.dart';
import 'package:lifeos/domain/registry/registry_validator.dart';

const int _now = 1800000000000;
const String _uuid = '123e4567-e89b-12d3-a456-426614174000';

Money _ok(ConversionResult<Money> r) => (r as ConversionOk<Money>).value;

ConversionResult<Money> _money(double a, {String? c = 'TRY', String? def}) =>
    convertLegacyMoney(a, currency: c, defaultCurrency: def);

void main() {
  group('para: küçük birim üssü', () {
    final table = <String, int>{
      'TRY': 2,
      'USD': 2,
      'EUR': 2,
      'JPY': 0,
      'KRW': 0,
      'KWD': 3,
      'BHD': 3,
      'JOD': 3,
      'OMR': 3,
      'TND': 3,
    };
    table.forEach((code, exp) {
      test('$code üs $exp', () {
        expect(currencyMinorUnitExponent(code), exp);
        final m = _ok(_money(12.5, c: code));
        expect(m.currency, code);
        // 12.5 * 10^exp (0 üslüde yarım-uzağa: 13)
        expect(m.amountMinor, exp == 0 ? 13 : 125 * _pow10(exp - 1));
      });
    });

    test('üssü 2 olmayan TÜM kodlar (bağımsız liste)', () {
      const expected = <String, int>{
        'BIF': 0, 'CLP': 0, 'DJF': 0, 'GNF': 0, 'ISK': 0, 'JPY': 0, //
        'KMF': 0, 'KRW': 0, 'PYG': 0, 'RWF': 0, 'UGX': 0, 'UYI': 0,
        'VND': 0, 'VUV': 0, 'XAF': 0, 'XOF': 0, 'XPF': 0,
        'BHD': 3, 'IQD': 3, 'JOD': 3, 'KWD': 3, 'LYD': 3, 'OMR': 3, 'TND': 3,
        'CLF': 4, 'UYW': 4,
      };
      expected.forEach((code, exp) {
        expect(currencyMinorUnitExponent(code), exp, reason: code);
        expect(_ok(_money(1, c: code)).amountMinor, _pow10(exp), reason: code);
      });
    });

    test('üs 2 kümesi: hepsi 2, 132 kod, üssü başka olanlarla kesişmez', () {
      expect(kExponent2CurrencyCodes.length, 132);
      for (final code in kExponent2CurrencyCodes) {
        expect(currencyMinorUnitExponent(code), 2, reason: code);
        expect(_ok(_money(1, c: code)).amountMinor, 100, reason: code);
      }
      for (final code in ['VND', 'KWD', 'CLF', 'JPY']) {
        expect(kExponent2CurrencyCodes.contains(code), isFalse, reason: code);
      }
    });

    test('bilinmeyen ama biçimi geçerli kod -> hata, uydurma yok', () {
      final r = _money(1, c: 'ZZZ');
      expect(r, isA<ConversionFailed<Money>>());
      expect((r as ConversionFailed).reason, ConversionFailure.unknownCurrency);
    });
  });

  group('para: yuvarlama', () {
    final cases = <double, int>{
      0.1 + 0.2: 30,
      2.675: 268, // ondalık metin 2.675 -> yarım-uzağa
      1.005: 101,
      0.005: 1,
      0.004: 0,
      0.0: 0,
      1234.56: 123456,
      -2.675: -268,
      -12.34: -1234,
      -0.005: -1,
      1e-7: 0,
      123456789.12: 12345678912,
    };
    cases.forEach((v, want) {
      test('$v -> $want', () => expect(_ok(_money(v)).amountMinor, want));
    });

    test(
      '-0.0 -> 0 (eksi sıfır, map anahtarında 0.0 ile çakıştığı için ayrı)',
      () {
        final m = _ok(_money(-0.0));
        expect(m.amountMinor, 0);
        expect(m.amountMinor.isNegative, isFalse);
      },
    );
    test('sıfırdan farklı tutar 0e yuvarlanırsa sessiz Ok(0)', () {
      expect(_ok(_money(0.004)).amountMinor, 0);
      expect(_ok(_money(-0.004)).amountMinor, 0);
    });
    test('JPY 0.5 yarım-uzağa 1, -0.5 -> -1, 0.4 -> 0', () {
      expect(_ok(_money(0.5, c: 'JPY')).amountMinor, 1);
      expect(_ok(_money(-0.5, c: 'JPY')).amountMinor, -1);
      expect(_ok(_money(0.4, c: 'JPY')).amountMinor, 0);
    });
    test('KWD üç hane', () {
      expect(_ok(_money(1.2345, c: 'KWD')).amountMinor, 1235);
    });
  });

  group('para: sınır / taşma / NaN', () {
    test('NaN ve sonsuz', () {
      for (final v in [double.nan, double.infinity, double.negativeInfinity]) {
        final r = _money(v);
        expect((r as ConversionFailed).reason, ConversionFailure.notFinite);
      }
    });
    test('taşma', () {
      expect(
        (_money(1e17) as ConversionFailed).reason,
        ConversionFailure.overflow,
      );
      expect(
        (_money(-1e300) as ConversionFailed).reason,
        ConversionFailure.overflow,
      );
      expect(
        (_money(1e21, c: 'JPY') as ConversionFailed).reason,
        ConversionFailure.overflow,
      );
    });
    test('int64 sınırı: -2^63 kabul, +2^63 red, 2^63-1 kabul', () {
      final p63 = BigInt.one << 63;
      expect(int64FromMagnitude(p63, negative: true), -9223372036854775808);
      expect(int64FromMagnitude(p63, negative: false), isNull);
      expect(
        int64FromMagnitude(p63 - BigInt.one, negative: false),
        9223372036854775807,
      );
      expect(int64FromMagnitude(p63 + BigInt.one, negative: true), isNull);
      expect(int64FromMagnitude(BigInt.zero, negative: true), 0);
    });
    test('int64 içindeki büyük değer geçer', () {
      expect(_ok(_money(9e16)).amountMinor, 9000000000000000000);
      expect(_ok(_money(9e18, c: 'JPY')).amountMinor, 9000000000000000000);
    });
    test('para birimi yok/boş -> karar; varsayılan varsa kullanılır', () {
      for (final c in [null, '', '  ']) {
        final r = _money(1, c: c);
        expect(
          (r as ConversionNeedsDecision).reason,
          DecisionReason.currencyMissing,
        );
      }
      expect(_ok(_money(1, c: '', def: 'USD')).currency, 'USD');
      expect(_ok(_money(1, c: 'EUR', def: 'USD')).currency, 'EUR');
    });
    test('geçersiz para birimi -> karar', () {
      for (final c in ['try', 'TR', 'TRYX', '123', 'T-Y']) {
        final r = _money(1, c: c);
        expect(
          (r as ConversionNeedsDecision).reason,
          DecisionReason.currencyInvalid,
          reason: c,
        );
      }
    });
  });

  group('sahip', () {
    test("'' -> guest, dolu aynen", () {
      expect(convertLegacyOwnerRef(''), 'guest');
      expect(convertLegacyOwnerRef('   '), 'guest');
      expect(convertLegacyOwnerRef('user-1'), 'user-1');
      expect(convertLegacyOwnerRef(' guest'), ' guest');
    });
  });

  group('zaman', () {
    ConversionResult<LegacyTime> t(
      String date, {
      DateTime? created,
      int off = 0,
      int now = _now,
    }) => convertLegacyTime(
      date: date,
      createdAt: created ?? DateTime.utc(2026, 12, 1, 10),
      utcOffsetMinutes: off,
      nowMs: now,
    );
    LegacyTime ok(ConversionResult<LegacyTime> r) =>
        (r as ConversionOk<LegacyTime>).value;

    test('UTC: gün başı', () {
      final v = ok(t('2026-03-05'));
      expect(v.occurredAt, DateTime.utc(2026, 3, 5).millisecondsSinceEpoch);
      expect(v.localDay, '2026-03-05');
      expect(
        v.recordedAt,
        DateTime.utc(2026, 12, 1, 10).millisecondsSinceEpoch,
      );
    });
    test('ofset +03:00: gün başı UTC bir önceki gün 21:00', () {
      final v = ok(t('2026-03-05', off: 180));
      expect(v.occurredAt, DateTime.utc(2026, 3, 4, 21).millisecondsSinceEpoch);
      expect(v.localDay, '2026-03-05');
    });
    test('ofset taraması -720..840 dk, 15 dk adım: localDay gidiş-dönüş', () {
      for (var off = -720; off <= 840; off += 15) {
        final v = ok(t('2026-03-05', off: off));
        expect(LocalDay.fromUtc(v.occurredAt, off).toString(), '2026-03-05');
        expect(
          v.occurredAt,
          DateTime.utc(2026, 3, 5).millisecondsSinceEpoch - off * 60000,
          reason: '$off',
        );
      }
    });
    test('ofset -05:00 ve +14:00 / -12:00 uçları gün kaydırmaz', () {
      for (final off in [-720, -300, 0, 330, 545, 840]) {
        final v = ok(t('2026-12-31', off: off));
        expect(v.localDay, '2026-12-31', reason: '$off');
      }
    });
    test(
      'gece yarısı sınırı: createdAt 23:59:59 / 00:00:00 yerel gün ayrı',
      () {
        // occurredAt yalnız date metninden gelir; createdAt günü etkilemez.
        final a = ok(
          t(
            '2026-06-30',
            created: DateTime.utc(2026, 6, 30, 23, 59, 59),
            off: 180,
          ),
        );
        final b = ok(
          t('2026-07-01', created: DateTime.utc(2026, 6, 30, 21), off: 180),
        );
        expect(a.localDay, '2026-06-30');
        expect(b.localDay, '2026-07-01');
        expect(
          b.occurredAt,
          DateTime.utc(2026, 6, 30, 21).millisecondsSinceEpoch,
        );
      },
    );
    test('artık gün ve geçersiz tarih', () {
      expect(ok(t('2028-02-29')).localDay, '2028-02-29');
      for (final d in [
        '2026-02-30',
        '2026-13-01',
        '26-01-01',
        '',
        '2026-1-1',
      ]) {
        expect(
          (t(d) as ConversionFailed).reason,
          ConversionFailure.invalidDate,
          reason: d,
        );
      }
    });
    test('geçersiz ofset', () {
      expect(
        (t('2026-01-01', off: 841) as ConversionFailed).reason,
        ConversionFailure.invalidOffset,
      );
    });
    test('1970 öncesi geçersiz zaman', () {
      expect(
        (t('1969-12-31') as ConversionFailed).reason,
        ConversionFailure.invalidTimestamp,
      );
    });
    test('recordedAt < occurredAt serbest (geçmişe kayıt)', () {
      final v = ok(t('2026-12-20', created: DateTime.utc(2026, 12, 1)));
      expect(v.recordedAt < v.occurredAt, isTrue);
    });
    test('recordedAt gelecek -> hata; tam şimdi serbest', () {
      final created = DateTime.fromMillisecondsSinceEpoch(
        _now + 1,
        isUtc: true,
      );
      expect(
        (t('2026-12-01', created: created) as ConversionFailed).reason,
        ConversionFailure.recordedInFuture,
      );
      final exact = DateTime.fromMillisecondsSinceEpoch(_now, isUtc: true);
      expect(t('2026-12-01', created: exact), isA<ConversionOk<LegacyTime>>());
    });
  });

  group('doğrulayıcı ile uçtan uca', () {
    const validator = RegistryValidator(nowMs: _nowFn);

    test('dönüştürülen değerlerle kurulan zarf geçerli (eksi tutar dahil)', () {
      for (final off in [-720, 0, 180, 840]) {
        final time =
            (convertLegacyTime(
                      date: '2026-11-30',
                      createdAt: DateTime.utc(2026, 12, 1, 8),
                      utcOffsetMinutes: off,
                      nowMs: _now,
                    )
                    as ConversionOk<LegacyTime>)
                .value;
        for (final amount in [-12.34, 0.1 + 0.2, 2.675]) {
          final money = _ok(_money(amount));
          final env = RegistryEnvelope(
            id: _uuid,
            ownerRef: convertLegacyOwnerRef(''),
            kind: kKindAsset,
            kindVersion: 1,
            occurredAt: time.occurredAt,
            recordedAt: time.recordedAt,
            localDay: time.localDay,
            utcOffsetMinutes: time.utcOffsetMinutes,
            source: RegistrySource.sync,
            revision: 1,
            payload: {
              'name': 'eski kayıt',
              'assetType': 'cash',
              ...money.toJson(),
            },
          );
          expect(validator.validate(env), isEmpty, reason: '$off $amount');
        }
      }
    });

    test('movement: pozitif tutar geçer', () {
      final time =
          (convertLegacyTime(
                    date: '2026-11-30',
                    createdAt: DateTime.utc(2026, 12, 1),
                    utcOffsetMinutes: 180,
                    nowMs: _now,
                  )
                  as ConversionOk<LegacyTime>)
              .value;
      final env = RegistryEnvelope(
        id: _uuid,
        ownerRef: 'guest',
        kind: kKindMovement,
        kindVersion: 1,
        occurredAt: time.occurredAt,
        recordedAt: time.recordedAt,
        localDay: time.localDay,
        utcOffsetMinutes: 180,
        source: RegistrySource.sync,
        revision: 1,
        payload: {...(_ok(_money(99.99))).toJson(), 'direction': 'out'},
      );
      expect(validator.validate(env), isEmpty);
    });
  });

  group('sonuç ve değer türleri', () {
    test('toString teşhis metni sonucu ve nedeni taşır', () {
      expect(_money(1), isA<ConversionOk<Money>>());
      expect(_money(1).toString(), contains('ConversionOk'));
      expect(_money(1).toString(), contains('TRY'));
      expect(
        _money(double.nan).toString(),
        'ConversionFailed(ConversionFailure.notFinite)',
      );
      expect(
        _money(1, c: '').toString(),
        'ConversionNeedsDecision(DecisionReason.currencyMissing)',
      );
    });

    test('LegacyTime eşitlik, hashCode ve toString', () {
      LegacyTime mk({int occurred = 1, String day = '2026-01-01'}) =>
          LegacyTime(
            occurredAt: occurred,
            recordedAt: 2,
            localDay: day,
            utcOffsetMinutes: 180,
          );
      expect(mk(), mk());
      expect(mk().hashCode, mk().hashCode);
      expect(mk() == mk(occurred: 9), isFalse);
      expect(mk() == mk(day: '2026-01-02'), isFalse);
      expect(
        mk() ==
            const LegacyTime(
              occurredAt: 1,
              recordedAt: 3,
              localDay: '2026-01-01',
              utcOffsetMinutes: 180,
            ),
        isFalse,
      );
      expect(
        mk() ==
            const LegacyTime(
              occurredAt: 1,
              recordedAt: 2,
              localDay: '2026-01-01',
              utcOffsetMinutes: 0,
            ),
        isFalse,
      );
      expect(mk() == Object(), isFalse);
      expect(mk().toString(), 'LegacyTime(1, 2, 2026-01-01, 180)');
    });
  });
}

int _nowFn() => _now;

int _pow10(int n) {
  var r = 1;
  for (var i = 0; i < n; i++) {
    r *= 10;
  }
  return r;
}
