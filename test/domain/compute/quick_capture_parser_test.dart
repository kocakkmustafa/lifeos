// v2 L3 — T13 golden korpusu: deterministik hızlı-kayıt parser sözleşmesi.
//
// Dürüstlük kilitleri: anlaşılmayan UYDURULMAZ (unknown), belirsiz yorum
// düşük-güvenle işaretlenir, absürt değerler (25 saat uyku) reddedilir.
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/domain/compute/quick_capture_parser.dart';

CapturedEntry _one(String s) {
  final r = parseQuickCapture(s);
  expect(r, hasLength(1), reason: 'tek parça beklenirdi: "$s"');
  return r.single;
}

void _expectEntry(
  String input,
  CaptureType type, {
  double? amount,
  String? unit,
  bool confident = true,
}) {
  final e = _one(input);
  expect(e.type, type, reason: '"$input"');
  if (amount != null) expect(e.amount, amount, reason: '"$input"');
  if (unit != null) expect(e.unit, unit, reason: '"$input"');
  expect(e.confident, confident, reason: '"$input" güven');
}

void main() {
  for (final input in [
    'sleep 20 s',
    'sleep 20 secs',
    'sleep 20 ticks',
    'sleep 20 fortnights',
    'run 20 miles',
    'sleep 20 min secs',
  ]) {
    test('unsupported duration expression: $input', () {
      _expectEntry(input, CaptureType.unknown);
    });
  }
  test('ordinary unitless natural phrases preserve defaults', () {
    _expectEntry('I slept 8 last night', CaptureType.sleep, amount: 8);
    _expectEntry('8 uyudum', CaptureType.sleep, amount: 8);
    _expectEntry('dün 7 uyudum', CaptureType.sleep, amount: 7);
    _expectEntry('I ran for 30 today', CaptureType.workout, amount: 30);
    _expectEntry('bugün 30 yürüdüm', CaptureType.workout, amount: 30);
    _expectEntry('I slept 8 hours last night', CaptureType.sleep, amount: 8);
  });

  test(
    'leading decimals retain value and sign; incomplete units fail closed',
    () {
      for (final input in [
        'sleep -.5h',
        'run −.5h',
        'sleep -,5h',
        'run1h30',
        'sleep20sec',
        'sleep 20 seconds',
      ]) {
        _expectEntry(input, CaptureType.unknown);
      }
      _expectEntry('sleep .5h', CaptureType.sleep, amount: .5);
      _expectEntry('sleep ,5h', CaptureType.sleep, amount: .5);
      _expectEntry('run .5h', CaptureType.workout, amount: 30);
    },
  );

  test('explicit durations preserve minutes and compound hours', () {
    _expectEntry('sleep 20 min', CaptureType.sleep, amount: 1 / 3);
    _expectEntry('uyku 7 saat 30 dk', CaptureType.sleep, amount: 7.5);
    _expectEntry('run 1h', CaptureType.workout, amount: 60);
    _expectEntry('run 0h30min', CaptureType.workout, amount: 30);
    _expectEntry('sleep 0h30min', CaptureType.sleep, amount: 0.5);
    _expectEntry('walk 1 hour 30 minutes', CaptureType.workout, amount: 90);
  });
  test('non-positive entries never become positive logs', () {
    for (final input in [
      'su -500 ml',
      'water 0 ml',
      'coffee -2',
      'kahve 0',
      'kahve 0 tl',
      'sleep -8h',
      'mood -3',
    ]) {
      _expectEntry(input, CaptureType.unknown);
    }
  });

  group('uyku (TR+EN)', () {
    test('temel biçimler', () {
      _expectEntry('8 saat uyudum', CaptureType.sleep, amount: 8);
      _expectEntry('uyku 7', CaptureType.sleep, amount: 7);
      _expectEntry('7,5 saat uyku', CaptureType.sleep, amount: 7.5);
      _expectEntry('slept 6.5 hours', CaptureType.sleep, amount: 6.5);
      _expectEntry('sleep 8h', CaptureType.sleep, amount: 8);
    });
    test('absürt değer reddedilir (25 saat)', () {
      _expectEntry('25 saat uyudum', CaptureType.unknown);
    });
  });

  group('su', () {
    test('ml / litre / bardak / çıplak sayı', () {
      _expectEntry('su 500', CaptureType.water, amount: 500, unit: 'ml');
      _expectEntry('500 ml su', CaptureType.water, amount: 500);
      _expectEntry('2 litre su', CaptureType.water, amount: 2000);
      _expectEntry('3 bardak su', CaptureType.water, amount: 750);
      _expectEntry('2 su', CaptureType.water, amount: 500); // 2 bardak
      _expectEntry('water 1.5l', CaptureType.water, amount: 1500);
      _expectEntry('2 glasses of water', CaptureType.water, amount: 500);
    });
    test('sayısız "su" uydurulmaz', () {
      _expectEntry('su', CaptureType.unknown);
    });
  });

  group('kafein vs harcama ayrımı (kritik belirsizlik kuralı)', () {
    test('para birimi varsa harcamadır', () {
      _expectEntry('kahve 45 tl', CaptureType.expense, amount: 45, unit: 'tl');
      _expectEntry('coffee 5\$', CaptureType.expense, amount: 5);
      _expectEntry('kahve 120₺', CaptureType.expense, amount: 120);
    });
    test('küçük çıplak sayı fincan sayısıdır', () {
      _expectEntry('kahve 2', CaptureType.caffeine, amount: 2, unit: 'adet');
      _expectEntry('2 kahve', CaptureType.caffeine, amount: 2);
      _expectEntry('çay 3', CaptureType.caffeine, amount: 3);
      _expectEntry('espresso', CaptureType.caffeine, amount: 1);
    });
    test('birimsiz büyük sayı fiyat okumasıdır ama DÜŞÜK GÜVEN', () {
      _expectEntry(
        'kahve 45',
        CaptureType.expense,
        amount: 45,
        confident: false,
      );
    });
    test('10-20 arası gerçekten belirsiz → unknown + düşük güven', () {
      _expectEntry('kahve 15', CaptureType.unknown, confident: false);
    });
  });

  group('harcama / gelir', () {
    test('para birimli harcamalar', () {
      _expectEntry('market 850 tl', CaptureType.expense, amount: 850);
      _expectEntry('taksi 90₺', CaptureType.expense, amount: 90);
      _expectEntry('lunch 12.50\$', CaptureType.expense, amount: 12.5);
      _expectEntry('kira 15000 lira', CaptureType.expense, amount: 15000);
    });
    test('gelir sözcükleri', () {
      _expectEntry('maaş 85000', CaptureType.income, amount: 85000);
      _expectEntry('income 500', CaptureType.income, amount: 500);
    });
    test('para birimsiz çıplak metin uydurulmaz', () {
      _expectEntry('market 850', CaptureType.unknown);
    });
  });

  group('egzersiz', () {
    test('dk / saat / birimsiz-dk varsayımı', () {
      _expectEntry('30dk koşu', CaptureType.workout, amount: 30, unit: 'dk');
      _expectEntry('koşu 45', CaptureType.workout, amount: 45);
      _expectEntry('1 saat yürüyüş', CaptureType.workout, amount: 60);
      _expectEntry('run 25 min', CaptureType.workout, amount: 25);
      _expectEntry('workout 40', CaptureType.workout, amount: 40);
    });
    test('süresiz egzersiz uydurulmaz', () {
      _expectEntry('koşu', CaptureType.unknown);
    });
  });

  group('adım & mood', () {
    test('adım', () {
      _expectEntry('8000 adım', CaptureType.steps, amount: 8000);
      _expectEntry('steps 12000', CaptureType.steps, amount: 12000);
    });
    test('mood yalnız 1-5', () {
      _expectEntry('mood 4', CaptureType.mood, amount: 4);
      _expectEntry('ruh hali 3', CaptureType.mood, amount: 3);
      _expectEntry('mood 9', CaptureType.unknown);
    });
    test('mood accepts every discrete value without rounding', () {
      for (var mood = 1; mood <= 5; mood++) {
        _expectEntry('mood $mood', CaptureType.mood, amount: mood.toDouble());
        _expectEntry('ruh hali $mood,0', CaptureType.mood,
            amount: mood.toDouble());
      }
    });
    test('fractional and out-of-range mood remain unknown in TR and EN', () {
      for (final input in [
        'mood 1.5',
        'mood 4.5',
        'ruh hali 3,5',
        'moral 2.25',
        'mood 0',
        'mood 6',
        'mood -3',
        'mood',
        'mood 4.5 usd',
        'mood 3,5 water',
      ]) {
        _expectEntry(input, CaptureType.unknown);
        expect(_one(input).amount, isNull, reason: input);
      }
    });
    test('invalid mood does not consume a separate valid segment', () {
      final entries = parseQuickCapture('ruh hali 3,5; su 500; mood 5');
      expect(entries.map((e) => e.type), [
        CaptureType.unknown,
        CaptureType.water,
        CaptureType.mood,
      ]);
      expect(entries[0].raw, 'ruh hali 3,5');
      expect(entries[1].amount, 500);
      expect(entries[2].amount, 5);
    });
  });

  group('çoklu-varlık ayrıştırma', () {
    test('virgülle üç parça', () {
      final r = parseQuickCapture('kahve 45 tl, 8 saat uyudum, su 500');
      expect(r, hasLength(3));
      expect(r[0].type, CaptureType.expense);
      expect(r[1].type, CaptureType.sleep);
      expect(r[2].type, CaptureType.water);
    });
    test('" ve " bağlacı + satır sonu', () {
      final r = parseQuickCapture('2 kahve ve 30dk koşu\nmood 5');
      expect(r.map((e) => e.type).toList(), [
        CaptureType.caffeine,
        CaptureType.workout,
        CaptureType.mood,
      ]);
    });
    test('anlaşılmayan parça korunur ama unknown kalır (uydurma yok)', () {
      final r = parseQuickCapture('su 500, bugün harikaydı');
      expect(r[0].type, CaptureType.water);
      expect(r[1].type, CaptureType.unknown);
      expect(r[1].raw, 'bugün harikaydı');
    });
  });

  test('boş girdi → boş liste', () {
    expect(parseQuickCapture('   '), isEmpty);
  });
}
