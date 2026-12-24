// YENİ-70a: hızlı kayıt ayrıştırıcısı ¥ ₩ ₹ R$ Rp zł 元 ve kodlarını açık
// para birimi olarak tanır. Tutar dönüştürülmez; eşleşme yine profil birimiyle.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/capture/capture_candidate.dart';
import 'package:lifeos/domain/capture/capture_candidate_parser.dart';
import 'package:lifeos/domain/compute/quick_capture_parser.dart';

CapturedEntry _one(String raw) {
  final r = parseQuickCapture(raw);
  expect(r, hasLength(1), reason: raw);
  return r.single;
}

void main() {
  group('simge önde ve sonda tanınır', () {
    const cases = <String, (String, double)>{
      '₩3000 market': ('KRW', 3000),
      'market 3000₩': ('KRW', 3000),
      '₹500 groceries': ('INR', 500),
      'groceries 500 ₹': ('INR', 500),
      r'R$ 120 mercado': ('BRL', 120),
      r'120 R$ mercado': ('BRL', 120),
      r'r$45 mercado': ('BRL', 45),
      'Rp 50000 belanja': ('IDR', 50000),
      'belanja 50000 Rp': ('IDR', 50000),
      'Rp50000 belanja': ('IDR', 50000),
      'zakupy 120 zł': ('PLN', 120),
      'zł 120 zakupy': ('PLN', 120),
      'zakupy 120zł': ('PLN', 120),
      '买菜 120 元': ('CNY', 120),
      '买菜 120元': ('CNY', 120),
      '元120 买菜': ('CNY', 120),
      'market 120 JPY': ('JPY', 120),
      'market 120 krw': ('KRW', 120),
      'market 120 INR': ('INR', 120),
      'market 120 BRL': ('BRL', 120),
      'market 120 IDR': ('IDR', 120),
      'market 120 PLN': ('PLN', 120),
      'market 120 CNY': ('CNY', 120),
    };
    for (final MapEntry(key: raw, value: (code, amount)) in cases.entries) {
      test(raw, () {
        final e = _one(raw);
        expect(e.type, CaptureType.expense);
        expect(e.amount, amount);
        expect(captureNeedsCurrencyContext(e), isTrue);
        expect(captureExplicitCurrencyCode(raw), code);
        expect(captureCurrencyMatches(e, code), isTrue);
        expect(captureCurrencyMatches(e, code.toLowerCase()), isTrue);
        expect(captureCurrencyMatches(e, 'TRY'), isFalse);
        expect(captureCurrencyMatches(e, 'USD'), isFalse);
        expect(captureCurrencyMatches(e, null), isFalse);
      });
    }
  });

  test('gelir sözcüğüyle yeni birim gelir olur', () {
    final e = _one('3000 ₩ salary');
    expect(e.type, CaptureType.income);
    expect(e.amount, 3000);
    expect(captureCurrencyMatches(e, 'KRW'), isTrue);
  });

  group('¥ belirsiz: yalnız JPY ya da CNY profiliyle eşleşir', () {
    for (final raw in ['¥120 groceries', 'groceries 120¥', '￥120 groceries']) {
      test(raw, () {
        final e = _one(raw);
        expect(e.type, CaptureType.expense);
        expect(e.amount, 120);
        expect(captureExplicitCurrencyCode(raw), isNull);
        expect(captureExplicitCurrencyCode(raw, profileCurrency: 'JPY'), 'JPY');
        expect(captureExplicitCurrencyCode(raw, profileCurrency: 'cny'), 'CNY');
        expect(
          captureExplicitCurrencyCode(raw, profileCurrency: 'TRY'),
          isNull,
        );
        expect(captureCurrencyMatches(e, 'JPY'), isTrue);
        expect(captureCurrencyMatches(e, 'CNY'), isTrue);
        expect(captureCurrencyMatches(e, 'KRW'), isFalse);
        expect(captureCurrencyMatches(e, 'TRY'), isFalse);
        expect(captureCurrencyMatches(e, null), isFalse);
      });
    }
  });

  test(r'R$ USD sayılmaz; $ tek başına yine USD', () {
    expect(captureExplicitCurrencyCode(r'R$ 120 mercado'), 'BRL');
    expect(captureExplicitCurrencyCode(r'$120 groceries'), 'USD');
    expect(captureExplicitCurrencyCode(r'US$ 120 groceries'), 'USD');
    expect(captureCurrencyMatches(_one(r'R$ 120 mercado'), 'USD'), isFalse);
  });

  // L2-059: profil listesindeki birimler artık kendi koduyla okunur.
  group('profil listesindeki birimler kendi koduyla okunur', () {
    for (final (raw, code, type) in <(String, String, CaptureType)>[
      ('coffee 10 GBP', 'GBP', CaptureType.expense),
      ('income 10£', 'GBP', CaptureType.income),
      (r'coffee 10 C$', 'CAD', CaptureType.expense),
      (r'coffee 10 A$', 'AUD', CaptureType.expense),
      (r'market 10 HK$', 'HKD', CaptureType.expense),
    ]) {
      test(raw, () {
        expect((_one(raw).type, _one(raw).amount), (type, 10));
        expect(captureExplicitCurrencyCode(raw), code);
        expect(captureCurrencyMatches(_one(raw), 'USD'), isFalse);
      });
    }
  });

  group('çelişen birimler anlaşılmadı kalır', () {
    for (final raw in [
      '₩3000 TL market',
      r'R$ 120 USD',
      '¥120 元 market',
      'zakupy 120 zł EUR',
      'Rp 500 €',
    ]) {
      test(raw, () => expect(_one(raw).type, CaptureType.unknown));
    }
  });

  group('sıfır ondalıklı birimde ayraçlı sayı uydurulmaz', () {
    for (final raw in [
      '¥1,500 groceries',
      '₩15.000 market',
      'Rp 50.000 belanja',
      'market 1,5 JPY',
    ]) {
      test(raw, () => expect(_one(raw).type, CaptureType.unknown));
    }
  });

  group('yeni birimde binlik görünümlü sayı uydurulmaz', () {
    for (final raw in [r'R$ 1.234 mercado', '₹1,500 groceries', '1.200 zł']) {
      test(raw, () => expect(_one(raw).type, CaptureType.unknown));
    }
    test('ondalık kalır: R\$ 12,50', () {
      final e = _one(r'R$ 12,50 mercado');
      expect(e.type, CaptureType.expense);
      expect(e.amount, 12.5);
    });
  });

  group('"Rp" ve 元 yalnız sayıya bitişikse birimdir', () {
    test('sayısız Rp birim değil', () {
      expect(captureExplicitCurrencyCode('Rp belanja'), isNull);
      expect(_one('Rp belanja').type, CaptureType.unknown);
    });
    test('küçük harf "rp" birim değil (sayıyla bile)', () {
      expect(captureExplicitCurrencyCode('rp 500'), isNull);
    });
    test('元気 para birimi değil: su kaydı bozulmaz', () {
      final e = _one('元気 water 500 ml');
      expect(captureExplicitCurrencyCode('元気 water 500 ml'), isNull);
      expect(e.type, isNot(CaptureType.expense));
    });
  });

  group('kafein koruması: yeni simgeli tutar fincan sayılmaz', () {
    for (final raw in ['kahve ₩3000', 'coffee ¥5', 'coffee 5 zł']) {
      test(raw, () {
        final e = _one(raw);
        expect(e.type, CaptureType.expense);
        expect(e.type, isNot(CaptureType.caffeine));
      });
    }
  });

  test(r'belge adayında R$ "usd" etiketi almaz; $ yine usd', () {
    final now = DateTime(2026, 11, 9, 10);
    final brl = parseCaptureCandidates(r'fatura R$ 120', now: now).single;
    expect(brl.kind, CandidateKind.bill);
    expect(brl.amount, 120);
    expect(brl.unit, isNull);
    final usd = parseCaptureCandidates(r'fatura $120', now: now).single;
    expect(usd.unit, 'usd');
  });

  group('karşıt inceleme: CJK sözcüğündeki 元 birim değil', () {
    for (final raw in ['单元 3 market', '公元2026 market', '3 元素 market']) {
      test(raw, () {
        expect(captureExplicitCurrencyCode(raw), isNull);
        expect(captureNeedsCurrencyContext(_one(raw)), isFalse);
      });
    }
  });

  group(r'karşıt inceleme: harf önekli $ USD değil', () {
    test(r'BR$ 50 market', () {
      expect(_one(r'BR$ 50 market').type, CaptureType.unknown);
      expect(captureExplicitCurrencyCode(r'BR$ 50 market'), isNull);
    });
    // L2-059: listedeki dolarlar kendi birimidir, USD değil.
    for (final (raw, code) in [
      (r'MX$ 50', 'MXN'),
      (r'S$ 50', 'SGD'),
      (r'AU$ 50', 'AUD'),
    ]) {
      test(raw, () {
        expect(captureExplicitCurrencyCode(raw), code);
        expect(captureCurrencyMatches(_one(raw), 'USD'), isFalse);
      });
    }
  });

  test('Rp. biçimi', () {
    expect(captureExplicitCurrencyCode('Rp. 5000 belanja'), 'IDR');
    expect(_one('Rp. 5000 belanja').amount, 5000);
  });

  group('belge adayında yeni birimde ayraçlı tutar uydurulmaz', () {
    final now = DateTime(2026, 11, 9, 10);
    for (final raw in ['fatura ₹1,50,000', 'fatura ¥1,500', 'dekont ₩15.000']) {
      test(raw, () {
        final c = parseCaptureCandidates(raw, now: now).single;
        expect(c.amount, isNull);
        expect(c.provenance.confidence, lessThanOrEqualTo(0.5));
      });
    }
    test('tarih ayracı tutarı belirsiz yapmaz: fatura ¥1500 12.11.2026', () {
      final c = parseCaptureCandidates(
        'fatura ¥1500 12.11.2026',
        now: now,
      ).single;
      expect(c.amount, 1500);
    });
    test('eski birimde davranış aynı: fatura 1.500 TL', () {
      final c = parseCaptureCandidates('fatura 1.500 TL', now: now).single;
      expect(c.amount, 1500);
    });
  });

  test('eski üç birim değişmedi', () {
    expect(captureExplicitCurrencyCode('kahve 10 TL'), 'TRY');
    expect(captureExplicitCurrencyCode(r'coffee 10$'), 'USD');
    expect(captureExplicitCurrencyCode('salary 10€'), 'EUR');
    expect(captureExplicitCurrencyCode('market 1.500 TL'), 'TRY');
    expect(_one('market 1.500 TL').type, CaptureType.expense);
  });
}
