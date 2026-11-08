// LIFE-P0-03 — çok alanlı doğal dil → aday kayıt: 60 TR + 60 EN altın örnek.
//
// İmza: `tür|tutar|birim|gün|durum`; durum `ok` (onaya hazır), `review` (güven
// düşük/belirsiz: varsayılan seçili gelmez), `ask` (zorunlu alan eksik:
// onaylanamaz, kullanıcıya sorulur). Sabit "şimdi": 2026-11-08 (Pazar).
// Örnekler tek tek gözden geçirilmiştir; sapma = davranış değişikliği.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/capture/capture_candidate.dart';
import 'package:lifeos/domain/capture/capture_candidate_parser.dart';

final _now = DateTime(2026, 11, 8);

String _sig(CaptureCandidate c) {
  final a = c.amount == null
      ? '-'
      : (c.amount! == c.amount!.roundToDouble()
            ? c.amount!.toInt().toString()
            : c.amount.toString());
  final flag = c.missingFields.isNotEmpty
      ? 'ask'
      : (c.needsReview ? 'review' : 'ok');
  return '${c.kind.name}|$a|${c.unit ?? '-'}|${c.dateKey ?? '-'}|$flag';
}

const _goldenTr = <(String, List<String>)>[
  ('su 500', ['water|500|ml|-|ok']),
  ('2 litre su', ['water|2000|ml|-|ok']),
  ('3 bardak su', ['water|750|ml|-|ok']),
  ('8 saat uyudum', ['sleep|8|saat|-|ok']),
  ('23:30-07:00 uyudum', ['sleep|7.5|saat|-|ok']),
  ('8000 adım', ['steps|8000|adım|-|ok']),
  ('30dk koşu', ['workout|30|dk|-|ok']),
  ('kahve 3', ['caffeine|3|adet|-|ok']),
  ('kahve 85', ['expense|85|tl|-|review']),
  ('kahve 85 tl', ['expense|85|tl|-|ok']),
  ('market 850 tl', ['expense|850|tl|-|ok']),
  ('maaş 85000', ['income|85000|tl|-|ok']),
  ('mood 4', ['mood|4|-|-|ok']),
  ('ruh halim iyi', ['mood|4|-|-|review']),
  (
    'Kahve 85, su 500, 12 Kasım fatura',
    ['expense|85|tl|-|review', 'water|500|ml|-|ok', 'bill|-|-|2026-11-12|ok'],
  ),
  ('elektrik faturası 1.250,50 tl 15 Kasım', ['bill|1250.5|tl|2026-11-15|ok']),
  ('doğalgaz faturası 480 TL 20 Kasım 2026', ['bill|480|tl|2026-11-20|ok']),
  ('internet faturası yarın', ['bill|-|-|2026-11-09|ok']),
  ('su faturası', ['bill|-|-|-|ask']),
  ('kira faturası 12/11', ['bill|-|-|2026-11-12|review']),
  ('telefon faturası 25/11', ['bill|-|-|2026-11-25|ok']),
  ('doktor randevusu cuma', ['appointment|-|-|2026-11-13|ok']),
  ('diş randevusu 3 Aralık 14:30', ['appointment|-|-|2026-12-03|ok']),
  ('randevu 15 Kasım, saat 10:00', ['appointment|-|-|2026-11-15|ok']),
  ('yarın toplantı', ['appointment|-|-|2026-11-09|ok']),
  ('bugün randevu', ['appointment|-|-|2026-11-08|ok']),
  ('pazartesi toplantısı', ['appointment|-|-|2026-11-09|ok']),
  ('garanti 3 Mart 2028 buzdolabı', ['warranty|-|-|2028-03-03|ok']),
  ('buzdolabı garantisi 2028-03-03', ['warranty|-|-|2028-03-03|ok']),
  ('garanti belgesi', ['warranty|-|-|-|ask']),
  ('dekont 450 tl', ['receipt|450|tl|-|review']),
  ('dekont 450 tl 12 Kasım', ['receipt|450|tl|2025-11-12|review']),
  ('market fişi 85,50 tl dün', ['receipt|85.5|tl|2026-11-07|ok']),
  ('makbuz 1.250 tl', ['receipt|1250|tl|-|review']),
  ('fatura 450 120', ['bill|-|-|-|ask']),
  ('fatura -450', ['bill|-|-|-|ask']),
  ('31 Şubat fatura', ['bill|-|-|-|ask']),
  ('fatura 12 Kasım 15 Kasım', ['bill|-|-|-|ask']),
  ('elektrik faturası 450 usd', ['bill|450|usd|-|ask']),
  ('fatura 450 gbp', ['bill|450|-|-|ask']),
  ('kahve 85 usd', ['expense|85|tl|-|ok']),
  ('asdf qwer', ['unknown|-|-|-|ask']),
  ('   ', []),
  (
    'su 500; uyku 7 saat; adım 9000',
    ['water|500|ml|-|ok', 'sleep|7|saat|-|ok', 'steps|9000|adım|-|ok'],
  ),
  ('su 500 ve kahve 2', ['water|500|ml|-|ok', 'caffeine|2|adet|-|ok']),
  ('mood 3.5', ['unknown|-|-|-|ask']),
  ('-5 tl market', ['unknown|-|-|-|ask']),
  ('12 Kasım', ['unknown|-|-|-|ask']),
  ('garanti 2 yıl', ['warranty|-|-|-|ask']),
  ('randevu 12.11.2026', ['appointment|-|-|2026-11-12|review']),
  ('fatura 15 Kasım\'da', ['bill|-|-|2026-11-15|ok']),
  ('randevu 5 mayıs', ['appointment|-|-|2027-05-05|review']),
  ('randevu 29 şubat', ['appointment|-|-|2028-02-29|review']),
  ('fatura 12 market', ['bill|12|-|-|ask']),
  ('dekont 120 eur 3 Kasım', ['receipt|120|eur|2026-11-03|ok']),
  (
    'su faturası 95 tl, elektrik faturası 410 tl',
    ['bill|95|tl|-|ask', 'bill|410|tl|-|ask'],
  ),
  (
    'randevu salı, toplantı çarşamba',
    ['appointment|-|-|2026-11-10|ok', 'appointment|-|-|2026-11-11|ok'],
  ),
  ('koşu 45 dk, 6 saat uyku', ['workout|45|dk|-|ok', 'sleep|6|saat|-|ok']),
  ('kafein 2', ['caffeine|2|adet|-|ok']),
  (
    'garanti 1 Ocak 2030, fatura 2 Ocak',
    ['warranty|-|-|2030-01-01|ok', 'bill|-|-|2027-01-02|review'],
  ),
];

const _goldenEn = <(String, List<String>)>[
  ('water 500', ['water|500|ml|-|ok']),
  ('2 liters of water', ['water|2000|ml|-|ok']),
  ('3 glasses of water', ['water|750|ml|-|ok']),
  ('slept 8 hours', ['sleep|8|saat|-|ok']),
  ('slept 23:15-6:45', ['sleep|7.5|saat|-|ok']),
  ('8000 steps', ['steps|8000|adım|-|ok']),
  ('ran 30 min', ['workout|30|dk|-|ok']),
  ('coffee 3', ['caffeine|3|adet|-|ok']),
  ('coffee 85', ['expense|85|tl|-|review']),
  ('coffee 85 usd', ['expense|85|tl|-|ok']),
  ('groceries 85 usd', ['expense|85|tl|-|ok']),
  ('salary 5000', ['income|5000|tl|-|ok']),
  ('mood 4', ['mood|4|-|-|ok']),
  ('mood good', ['mood|4|-|-|review']),
  (
    'coffee 85, water 500, bill due Nov 12',
    ['expense|85|tl|-|review', 'water|500|ml|-|ok', 'bill|-|-|2026-11-12|ok'],
  ),
  ('electric bill 1,250.50 usd Nov 15', ['bill|1250.5|usd|2026-11-15|ok']),
  ('gas bill \$480 Nov 20, 2026', ['bill|480|usd|2026-11-20|ok']),
  ('internet bill tomorrow', ['bill|-|-|2026-11-09|ok']),
  ('water bill', ['bill|-|-|-|ask']),
  ('rent invoice 11/12', ['bill|-|-|2026-11-12|review']),
  ('phone bill 11/25', ['bill|-|-|2026-11-25|ok']),
  ('doctor appointment friday', ['appointment|-|-|2026-11-13|ok']),
  ('dentist appointment Dec 3 2:30pm', ['appointment|-|-|2026-12-03|ok']),
  ('appointment Nov 15, 10:00', ['appointment|-|-|2026-11-15|ok']),
  ('meeting tomorrow', ['appointment|-|-|2026-11-09|ok']),
  ('appointment today', ['appointment|-|-|2026-11-08|ok']),
  ('meeting monday', ['appointment|-|-|2026-11-09|ok']),
  ('warranty March 3 2028 fridge', ['warranty|-|-|2028-03-03|ok']),
  ('fridge warranty 2028-03-03', ['warranty|-|-|2028-03-03|ok']),
  ('warranty card', ['warranty|-|-|-|ask']),
  ('receipt \$45', ['receipt|45|usd|-|review']),
  ('receipt 45 usd Nov 12', ['receipt|45|usd|2025-11-12|review']),
  ('grocery receipt 85.50 usd yesterday', ['receipt|85.5|usd|2026-11-07|ok']),
  ('receipt 1,250 usd', ['receipt|1250|usd|-|review']),
  ('bill 450 120', ['bill|-|-|-|ask']),
  ('bill -450', ['bill|-|-|-|ask']),
  ('bill Feb 31', ['bill|-|-|-|ask']),
  ('bill Nov 12 Nov 15', ['bill|-|-|-|ask']),
  ('invoice 450 eur', ['bill|450|eur|-|ask']),
  ('bill 450 gbp', ['bill|450|-|-|ask']),
  ('coffee 85 eur', ['expense|85|tl|-|ok']),
  ('asdf qwer', ['unknown|-|-|-|ask']),
  ('   ', []),
  (
    'water 500; sleep 7 hours; steps 9000',
    ['water|500|ml|-|ok', 'sleep|7|saat|-|ok', 'steps|9000|adım|-|ok'],
  ),
  ('water 500 and coffee 2', ['water|500|ml|-|ok', 'caffeine|2|adet|-|ok']),
  ('mood 3.5', ['unknown|-|-|-|ask']),
  ('-5 usd groceries', ['unknown|-|-|-|ask']),
  ('Nov 12', ['unknown|-|-|-|ask']),
  ('warranty 2 years', ['warranty|-|-|-|ask']),
  ('appointment 11/12/2026', ['appointment|-|-|2026-11-12|review']),
  ('bill due Nov 15th', ['bill|-|-|2026-11-15|ok']),
  ('appointment May 5', ['appointment|-|-|2027-05-05|review']),
  ('appointment Feb 29', ['appointment|-|-|2028-02-29|review']),
  ('bill for 12 items', ['bill|-|-|-|ask']),
  ('receipt 120 eur Nov 3', ['receipt|120|eur|2026-11-03|ok']),
  (
    'water bill 95 usd, electric bill 410 usd',
    ['bill|95|usd|-|ask', 'bill|410|usd|-|ask'],
  ),
  (
    'appointment tuesday, meeting wednesday',
    ['appointment|-|-|2026-11-10|ok', 'appointment|-|-|2026-11-11|ok'],
  ),
  ('run 45 min, slept 6 hours', ['workout|45|dk|-|ok', 'sleep|6|saat|-|ok']),
  ('caffeine 2', ['caffeine|2|adet|-|ok']),
  (
    'warranty Jan 1 2030, bill Jan 2',
    ['warranty|-|-|2030-01-01|ok', 'bill|-|-|2027-01-02|review'],
  ),
];

void main() {
  group('golden TR (gün/ay sırası)', () {
    for (final (i, g) in _goldenTr.indexed) {
      test('tr${i + 1}: ${g.$1}', () {
        final got = parseCaptureCandidates(g.$1, now: _now).map(_sig).toList();
        expect(got, g.$2);
      });
    }
  });

  group('golden EN (ay/gün sırası)', () {
    for (final (i, g) in _goldenEn.indexed) {
      test('en${i + 1}: ${g.$1}', () {
        final got = parseCaptureCandidates(
          g.$1,
          now: _now,
          dayFirst: false,
        ).map(_sig).toList();
        expect(got, g.$2);
      });
    }
  });

  group('120 örnek üzerinde sözleşme değişmezleri', () {
    final all = [
      for (final g in _goldenTr) ...parseCaptureCandidates(g.$1, now: _now),
      for (final g in _goldenEn)
        ...parseCaptureCandidates(g.$1, now: _now, dayFirst: false),
    ];

    test('hiçbir aday onaysız kalıcıya hazır gelmez', () {
      expect(all, isNotEmpty);
      expect(all.where((c) => c.canPersist), isEmpty);
      expect(all.every((c) => c.status == CandidateStatus.pending), isTrue);
    });

    test('eksik alanlı aday onaylanamaz (uydurma yok)', () {
      for (final c in all.where((c) => c.missingFields.isNotEmpty)) {
        expect(() => c.confirm(_now), throwsStateError, reason: c.raw);
      }
    });

    test('eksiksiz aday onaylanınca kalıcıya hazırdır', () {
      for (final c in all.where((c) => c.missingFields.isEmpty)) {
        expect(c.confirm(_now).canPersist, isTrue, reason: c.raw);
      }
    });

    test('tutar varsa sonlu ve pozitiftir; tarihli türde tarih geçerlidir', () {
      for (final c in all) {
        if (c.amount != null) {
          expect(c.amount!.isFinite && c.amount! > 0, isTrue, reason: c.raw);
        }
        if (c.date != null) {
          expect(c.date!.year, inInclusiveRange(2000, 2100), reason: c.raw);
        }
      }
    });

    test('güven 0..1 aralığında', () {
      for (final c in all) {
        expect(c.provenance.confidence, inInclusiveRange(0, 1));
      }
    });
  });

  group('belirsizlik ve yanlış pozitif korumaları (reviewer bulguları)', () {
    List<String> sig(String t, {bool dayFirst = true}) =>
        parseCaptureCandidates(
          t,
          now: _now,
          dayFirst: dayFirst,
        ).map(_sig).toList();

    test('fatura numarası ve adet/süre tutar sayılmaz', () {
      expect(sig('Invoice #4521 due Nov 12', dayFirst: false), [
        'bill|-|-|2026-11-12|ok',
      ]);
      expect(sig('3 aylık fatura 12 Kasım'), ['bill|-|-|2026-11-12|ok']);
      expect(sig('fatura no 778 450 tl 12 Kasım'), [
        'bill|450|tl|2026-11-12|ok',
      ]);
    });

    test('ay adı + sayı + para birimi: tutar tarih sanılmaz', () {
      expect(sig('Mart 20 TL fatura'), ['bill|20|tl|-|ask']);
      expect(sig('Şubat 80 TL fatura'), ['bill|80|tl|-|ask']);
    });

    test('iki haneli yıllı sayısal tarih uydurulmaz', () {
      expect(sig('dekont 450 tl 12.11.26'), ['receipt|450|tl|-|review']);
      expect(sig('fatura 12.11.26'), ['bill|-|-|-|ask']);
    });

    test('"pazar" çok anlamlıdır: kontrol edilir, seçili gelmez', () {
      expect(sig('pazar randevu'), ['appointment|-|-|2026-11-15|review']);
    });

    test('"yarın" takvim günü hesabıyla bulunur (24 saat eklenmez)', () {
      final c = parseCaptureCandidates(
        'yarın randevu',
        now: DateTime(2026, 3, 28),
      ).single;
      expect(c.dateKey, '2026-03-29');
    });

    test('" and " yalnız iki yanında rakam varsa böler', () {
      // Eski hızlı-kayıt gibi tek gider; "and" yüzünden ikiye bölünmez.
      expect(sig('bread and butter 45 tl'), ['expense|45|tl|-|ok']);
      expect(
        parseCaptureCandidates('water 500 and coffee 2', now: _now).length,
        2,
      );
      expect(
        parseCaptureCandidates('water 500 and coffee', now: _now).length,
        1,
      );
    });
  });
}
