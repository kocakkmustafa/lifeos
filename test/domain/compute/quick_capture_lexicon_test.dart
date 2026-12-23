// YENİ-70 (b): gelir / uyku / su sözcükleri 12 ürün dilinde. Her dilde olumlu
// örnekler hem parseQuickCapture hem parseCaptureCandidates yolundan geçer;
// olumsuz örnekler yanlış pozitif korumasıdır (bileşik sözcük, fatura, CJK
// bitişik yazı). Emin olunmayan her şey "unknown" kalır.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/capture/capture_candidate.dart';
import 'package:lifeos/domain/capture/capture_candidate_parser.dart';
import 'package:lifeos/domain/compute/quick_capture_parser.dart';

typedef _Case = (String text, CaptureType type, double amount);

const _kindOf = {
  CaptureType.workout: CandidateKind.workout,
  CaptureType.income: CandidateKind.income,
  CaptureType.sleep: CandidateKind.sleep,
  CaptureType.water: CandidateKind.water,
  CaptureType.expense: CandidateKind.expense,
  CaptureType.caffeine: CandidateKind.caffeine,
  CaptureType.unknown: CandidateKind.unknown,
};

final _now = DateTime(2026, 12, 16, 10);

CapturedEntry _single(String text) {
  final entries = parseQuickCapture(text);
  expect(entries, hasLength(1), reason: text);
  return entries.single;
}

void _expectPositive(_Case c) {
  final (text, type, amount) = c;
  final entry = _single(text);
  expect(entry.type, type, reason: text);
  expect(entry.amount, closeTo(amount, 1e-9), reason: text);
  final candidates = parseCaptureCandidates(text, now: _now);
  expect(candidates, hasLength(1), reason: text);
  expect(candidates.single.kind, _kindOf[type], reason: text);
  expect(candidates.single.amount, closeTo(amount, 1e-9), reason: text);
}

/// Olumsuz: tür [type] olmalı (varsayılan unknown) ve her iki yolda aynı.
void _expectNegative(String text, [CaptureType type = CaptureType.unknown]) {
  expect(_single(text).type, type, reason: text);
  final candidates = parseCaptureCandidates(text, now: _now);
  expect(candidates, hasLength(1), reason: text);
  expect(candidates.single.kind, _kindOf[type], reason: text);
}

const _income = CaptureType.income;
const _sleep = CaptureType.sleep;
const _water = CaptureType.water;
void main() {
  final positives = <String, List<_Case>>{
    'de': [
      ('3000 € Gehalt', _income, 3000),
      ('Gehalt 3000', _income, 3000),
      ('Ich habe 8 Stunden geschlafen', _sleep, 8),
      ('Schlaf 7,5 Std', _sleep, 7.5),
      ('Ich habe 500 ml Wasser getrunken', _water, 500),
      ('2 Liter Wasser', _water, 2000),
      ('3 Gläser Wasser', _water, 750),
    ],
    'es': [
      ('Salario 3000 €', _income, 3000),
      ('su salario 3000', _income, 3000),
      ('Dormí 8 horas anoche', _sleep, 8),
      ('Bebí 500 ml de agua hoy', _water, 500),
      ('2 litros de agua', _water, 2000),
    ],
    'pt': [
      ('Salário 3000 €', _income, 3000),
      ('Dormi 8 horas ontem à noite', _sleep, 8),
      ('Bebi 500 ml de água hoje', _water, 500),
      ('3 copos de água', _water, 750),
    ],
    'fr': [
      ('Salaire 3000 €', _income, 3000),
      ("J'ai dormi 8 heures", _sleep, 8),
      ("J'ai bu 500 ml d'eau", _water, 500),
      ('2 litres d’eau', _water, 2000),
    ],
    'it': [
      ('Stipendio 3000 €', _income, 3000),
      ('Ho dormito 8 ore', _sleep, 8),
      ('Ho bevuto 500 ml di acqua', _water, 500),
      ('3 bicchieri di acqua', _water, 750),
    ],
    'id': [
      ('Gaji 5000000', _income, 5000000),
      ('Saya tidur 8 jam semalam', _sleep, 8),
      ('Saya minum 500 ml air hari ini', _water, 500),
      ('2 gelas air putih', _water, 500),
    ],
    'pl': [
      ('Pensja 3000 €', _income, 3000),
      ('Spałem 8 godzin', _sleep, 8),
      ('Wypiłem 500 ml wody', _water, 500),
      ('2 szklanki wody', _water, 500),
    ],
    'ja': [
      // 円 ayrıştırıcıda para birimi değil (profil denetimi yok) → birimsiz.
      ('給料 300000', _income, 300000),
      ('昨夜は8時間寝ました', _sleep, 8),
      ('水を500ml飲みました', _water, 500),
      ('2リットルの水を飲んだ', _water, 2000),
    ],
    'ko': [
      ('월급 3000000', _income, 3000000),
      ('어제 8시간 잤어요', _sleep, 8),
      ('물 500ml 마셨어요', _water, 500),
      ('물을 2리터 마셨어요', _water, 2000),
    ],
    'zh': [
      ('工资 3000元', _income, 3000),
      ('我昨晚睡了8小时', _sleep, 8),
      ('今天喝了500毫升水', _water, 500),
      ('喝了2升水', _water, 2000),
      ('今天喝了3杯水', _water, 750),
    ],
    'hi': [
      ('वेतन 30000', _income, 30000),
      ('आज 8 घंटे सोया', _sleep, 8),
      ('मैंने 500 ml पानी पिया', _water, 500),
      ('2 गिलास पानी', _water, 500),
    ],
    'ar': [
      ('راتب 3000', _income, 3000),
      ('نمت 8 ساعات', _sleep, 8),
      ('شربت 500 مل ماء', _water, 500),
      ('شربت 2 لتر ماء', _water, 2000),
    ],
  };

  for (final MapEntry(key: lang, value: cases) in positives.entries) {
    group('olumlu: $lang', () {
      for (final c in cases) {
        test(c.$1, () => _expectPositive(c));
      }
    });
  }

  test('her dilde gelir, uyku ve su olumlu örneği var', () {
    expect(positives.keys, hasLength(12));
    for (final MapEntry(key: lang, value: cases) in positives.entries) {
      for (final type in [_income, _sleep, _water]) {
        expect(cases.any((c) => c.$2 == type), isTrue, reason: '$lang $type');
      }
    }
  });

  test('büyük/küçük harf ve aksan: sınır sınıfı Latin dışı harfleri taşır', () {
    _expectPositive(('GEHALT 3000', _income, 3000));
    _expectPositive(('DORMÍ 8 HORAS', _sleep, 8));
    _expectPositive(('3 GLÄSER WASSER', _water, 750));
    _expectPositive(('2 litros de ÁGUA', _water, 2000));
  });

  test('saat aralığı diğer dillerde de uyku sayılır', () {
    _expectPositive(('23:30-07:00 geschlafen', _sleep, 7.5));
    _expectPositive(('dormí 23:00-07:00', _sleep, 8));
  });

  group('olumsuz: yanlış pozitif koruması', () {
    test('de', () {
      _expectNegative('Schlafsack 80 €', CaptureType.expense);
      _expectNegative('Wasser 40 €', CaptureType.expense);
      _expectNegative('Wasserball 3 Stunden');
      _expectNegative('Schlafzimmer 8');
      _expectNegative('Ich habe 8 Kilometer geschlafen');
    });
    test('es', () {
      _expectNegative('dormitorio 2000 €', CaptureType.expense);
      _expectNegative('agua 40 €', CaptureType.expense);
      _expectNegative('dormitorio 8');
      _expectNegative('Bebí 5 kg de agua');
    });
    test('pt', () {
      _expectNegative('Conta de água 40 €', CaptureType.expense);
      _expectNegative('Dormi 8 quilos');
    });
    test('fr', () {
      _expectNegative('eau de toilette 50 €', CaptureType.expense);
      _expectNegative("J'ai dormi 8 kilos");
      _expectNegative('bureau 8');
    });
    test('it', () {
      _expectNegative('acqua minerale 40 €', CaptureType.expense);
      _expectNegative('acquario 8');
      _expectNegative('Ho dormito 8 chili');
    });
    test('id', () {
      _expectNegative('kamar tidur 500 TL', CaptureType.expense);
      _expectNegative('tempat tidur 2000 TL', CaptureType.expense);
      _expectNegative('tidur 8 kilo');
    });
    test('pl', () {
      _expectNegative('woda 40 €', CaptureType.expense);
      _expectNegative('wodociągi 8');
      _expectNegative('Spałem 8 kilometrów');
    });
    test('ja: bitişik yazıda tek karakter yanlış pozitif vermez', () {
      _expectNegative('水曜日に 8 回');
      _expectNegative('香水 3000円');
      _expectNegative('水道代 3000円');
      _expectNegative('水道代 3000 €', CaptureType.expense);
      _expectNegative('睡眠薬 20 €', CaptureType.expense);
      _expectNegative('給料日 3000円');
      // Yanlış pozitif sonraki kuralları gölgelemez (su adımı kahveyi almaz).
      _expectNegative('水曜日 coffee 2', CaptureType.caffeine);
      _expectNegative('睡眠薬 coffee 2', CaptureType.caffeine);
    });
    test('zh: bitişik yazıda tek karakter yanlış pozitif vermez', () {
      _expectNegative('香水 300 €', CaptureType.expense);
      _expectNegative('水费 50 €', CaptureType.expense);
      _expectNegative('水费 50');
      _expectNegative('水果 30');
      _expectNegative('矿泉水 5');
      _expectNegative('睡衣 200 €', CaptureType.expense);
      _expectNegative('我喝了500克水');
      _expectNegative('香水 coffee 2', CaptureType.caffeine);
      _expectNegative('水费 coffee 2', CaptureType.caffeine);
    });
    test('ko', () {
      _expectNegative('물가 3000');
      _expectNegative('수면제 20 €', CaptureType.expense);
      _expectNegative('잠실 3');
      _expectNegative('물 500마리 마셨어요');
    });
    test('hi', () {
      _expectNegative('पानीपूरी 50 €', CaptureType.expense);
      _expectNegative('पानीपूरी 50');
    });
    test('ar', () {
      _expectNegative('نماء 500');
      _expectNegative('شربت 500 كيلو ماء');
    });
    test('tutar yoksa ya da çelişiyorsa uydurma yok', () {
      _expectNegative('Gehalt');
      _expectNegative('Salario 0');
      _expectNegative('Ich habe geschlafen');
      _expectNegative('Ich habe 8 Stunden 30 Minuten 5 geschlafen');
    });
  });

  group('düzeltme turu (PR #609)', () {
    test('id: tek başına "air" İngilizce sözcüğü yutmaz', () {
      // Lexicon öncesi sonuç korunur: unknown (kalan sözcük "air"/"squats"/
      // "fresh" egzersiz kuralında tanınmaz); su ya da başka tür DEĞİL.
      // L2-058: süresi yazılı yürüyüş kayıttır; "air" onu suya çevirmez.
      _expectPositive(('20 min walk in fresh air', CaptureType.workout, 20));
      _expectNegative('air squats 10 min');
      _expectNegative('air 500');
      _expectPositive(('Saya minum 500 ml air hari ini', _water, 500));
      _expectPositive(('2 gelas air', _water, 500));
    });

    test('ja/ko: "ミリリットル"/"밀리리터" içindeki "リットル"/"리터" litre sayılmaz', () {
      _expectPositive(('水を500ミリリットル飲みました', _water, 500));
      _expectPositive(('물 500밀리리터 마셨어요', _water, 500));
    });

    test(
      'gelir adımı: çarpan, çoklu sayı, vergi/ödeme ve bilinmeyen sözcük',
      () {
        for (final text in [
          '給料 30万円',
          '월급 300만원',
          'Gaji 5 juta',
          'Gaji 5.000.000',
          'Gehalt 3000 Prämie 500',
          'Impôt sur le revenu 500 €',
          'Imposto de renda 500 €',
          'Pajak penghasilan 500000',
          'Gehalt Putzfrau bezahlt 200 €',
          'Gehalt 3 k',
          'Steuer Gehalt 3000',
        ]) {
          _expectNegative(text);
        }
      },
    );

    test('ikinci inceleme turu: virgüllü binlik, 円/원/rmb, iki anlamlı söz', () {
      for (final text in [
        // Virgüllü ya da 3+ haneli ayraç: binlik mi ondalık mı belirsiz.
        '월급 300,000',
        '工资 8,000',
        'वेतन 25,000',
        'راتب 5,000',
        '給料 300,000円',
        'salario 1,500',
        'Gehalt 3,000 €',
        'Gehalt 03.2025',
        // Ayrıştırıcının para birimi saymadığı işaretler.
        '給料 300000円',
        '월급 3000원',
        '工资 3000 rmb',
        // İki anlamlı: ne gelir ne gider.
        'Vencimento 1200 €',
        '수입 5000 ₩',
      ]) {
        _expectNegative(text);
      }
      // Ondalık virgül (iki hane) ve ayraçsız tutar korunur.
      _expectPositive(('Gehalt 3,5', _income, 3.5));
      _expectPositive(('Gehalt 3000 €', _income, 3000));
    });

    test('pt: tekil "vencimento" (fatura son tarihi) gelir değil', () {
      _expectNegative('Vencimento boleto 300');
      _expectPositive(('Vencimentos 3000', _income, 3000));
    });

    test('cümle sonu noktalaması harf sayılmaz', () {
      _expectPositive(('我昨晚睡了8小时。', _sleep, 8));
      _expectPositive(('8時間寝ました。', _sleep, 8));
      _expectPositive(('आज 8 घंटे सोया।', _sleep, 8));
      _expectPositive(('نمت 8 ساعات؟', _sleep, 8));
      _expectPositive(('شربت 500 مل، ماء', _water, 500));
      _expectPositive(('今天喝了3杯水、', _water, 750));
    });

    test('çift anlamlı sözcükler: hi "सोना" (altın), ko "수입" (ithalat)', () {
      _expectNegative('수입 맥주 5000');
      _expectNegative('सोना 8');
    });

    test('Arapça-Hint / Devanagari / tam genişlik rakamlar unknown kalır', () {
      _expectNegative('نمت ٨ ساعات');
      _expectNegative('आज ८ घंटे सोया');
      _expectNegative('我昨晚睡了８小时');
    });
  });

  test('mevcut TR/EN davranışı değişmez', () {
    _expectPositive(('8 saat uyudum', _sleep, 8));
    _expectPositive(('slept 7.5h', _sleep, 7.5));
    _expectPositive(('2 litre su', _water, 2000));
    _expectPositive(('drank 500 ml water', _water, 500));
    _expectPositive(('maaş 85000', _income, 85000));
    _expectPositive(('income 500', _income, 500));
  });
}
