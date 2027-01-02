// L2-058 (M20) — a subscription told in the quick entry: name, sum, currency
// and rhythm in the 14 languages, or nothing at all. The sentences of the
// fixture were written without a look at the code; names and sums are made up.
// No native speaker read them.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/compute/quick_capture_subscription.dart';

import '../../support/amount_measurement.dart';

CaptureSubscription? _read(String lang, String text, {String? home}) =>
    captureSubscriptionOf(text, languageCode: lang, profileCurrency: home);

void main() {
  const clear = <(String, String, String, double, String, String)>[
    ('tr', 'Netflix aboneliğim aylık 229 TL', 'Netflix', 229, 'TRY', 'monthly'),
    (
      'tr',
      'spor salonu üyeliği aylık 1.400 lira, bugün ödedim',
      'spor salonu',
      1400,
      'TRY',
      'monthly',
    ),
    (
      'en',
      r'my Spotify subscription is $10.99 a month',
      'Spotify',
      10.99,
      'USD',
      'monthly',
    ),
    ('en', r'gym membership, $40 a month, paid', 'gym', 40, 'USD', 'monthly'),
    ('de', 'Netflix-Abo 13,99 € monatlich', 'Netflix', 13.99, 'EUR', 'monthly'),
    (
      'fr',
      'abonnement Netflix 13,49 € par mois',
      'Netflix',
      13.49,
      'EUR',
      'monthly',
    ),
    (
      'es',
      'suscripción a Netflix 12,99 euros al mes',
      'Netflix',
      12.99,
      'EUR',
      'monthly',
    ),
    (
      'it',
      'Abbonamento a Netflix da 12,99 euro al mese',
      'Netflix',
      12.99,
      'EUR',
      'monthly',
    ),
    (
      'pt',
      'Assinatura da Netflix de 39,90 reais por mês',
      'Netflix',
      39.9,
      'BRL',
      'monthly',
    ),
    (
      'pl',
      'subskrypcja Spotify 23,99 zł na miesiąc',
      'Spotify',
      23.99,
      'PLN',
      'monthly',
    ),
    (
      'id',
      'langganan Netflix Rp 54000 per bulan',
      'Netflix',
      54000,
      'IDR',
      'monthly',
    ),
    ('ja', 'Netflixのサブスク、月額1490 JPY', 'Netflix', 1490, 'JPY', 'monthly'),
    ('ko', '넷플릭스 구독 월 ₩13500', '넷플릭스', 13500, 'KRW', 'monthly'),
    ('zh', 'Netflix订阅每月98元', 'Netflix', 98, 'CNY', 'monthly'),
    (
      'hi',
      'Netflix सब्सक्रिप्शन ₹199 हर महीने',
      'Netflix',
      199,
      'INR',
      'monthly',
    ),
    ('ar', r'اشتراك نتفليكس $10 شهريا', 'نتفليكس', 10, 'USD', 'monthly'),
    (
      'en',
      r'Annual Prime membership renewed for $139',
      'Prime',
      139,
      'USD',
      'yearly',
    ),
  ];
  for (final (lang, text, name, amount, currency, period) in clear) {
    test('$lang: "$text" is the subscription $name', () {
      final s = _read(lang, text);
      expect(
        (s?.name, s?.amount, s?.currency, s?.period),
        (name, amount, currency, period),
      );
    });
  }

  const none = <String, List<(String, String)>>{
    'a payment without a rhythm': [
      ('en', r'Netflix $15.49'),
      ('tr', 'Netflix 229 TL ödedim'),
      ('tr', 'yazılım aboneliğine 15 dolar ödedim'),
    ],
    'no currency': [('en', 'Netflix 15.49 a month')],
    'an end': [
      ('en', r'cancelled Netflix, $15 a month'),
      ('tr', 'Netflix aboneliği iptal, aylık 229 TL'),
      ('de', 'Netflix Abo gekündigt, 13,99 € im Monat'),
      ('es', 'cancelé Netflix, 12,99 € al mes'),
      ('it', "ho disdetto l'abbonamento Netflix da 12 euro al mese"),
      ('pt', 'cancelei a assinatura da Netflix de 39,90 reais por mês'),
      ('pl', 'anulowałem Netflix 49 zł miesięcznie'),
    ],
    'a wish, a plan, a question': [
      ('en', r'I want a Netflix subscription, $15 a month'),
      ('en', r'thinking of a gym subscription, $40 a month'),
      ('en', r'do I need a Netflix subscription for $15 a month?'),
      ('tr', 'Netflix aboneliği aylık 229 TL olsa alırım'),
      ('fr', 'je veux un abonnement Netflix à 13 € par mois'),
      ('es', 'si Netflix cuesta 10 € al mes'),
    ],
    'a price that somebody quotes': [
      ('en', r'a gym membership costs $45 a month here'),
      ('en', r'gym membership near me is $30 a month'),
    ],
    "another person's": [
      ('en', r"my brother's Netflix is $15 a month"),
      ('tr', "Ayşe'nin Netflix aboneliği aylık 229 TL"),
    ],
    'no subscription at all': [
      ('en', 'membership fee got paid monthly 900 dollars'),
      ('tr', 'kira aylık 20000 TL'),
      ('en', r'salary $3000 a month'),
      ('en', r'dinner $15 a month'),
      ('de', 'Miete 800 € monatlich'),
    ],
    'two of them, or a count': [
      ('en', r'Netflix $15 a month and Spotify $10 a month'),
      ('en', r'twice a month Netflix $5'),
    ],
  };
  none.forEach((reason, texts) {
    test('no subscription is read: $reason', () {
      for (final (lang, text) in texts) {
        expect(_read(lang, text), isNull, reason: text);
      }
    });
  });

  test('the day of the month is kept and the next one is found', () {
    final s = _read(
      'tr',
      "Spotify üyeliğim aylık 99 TL, ayın 5'inde çekiliyor",
    );
    expect((s?.name, s?.day), ('Spotify', 5));
    expect(
      captureNextMonthDay(5, DateTime(2026, 12, 24)),
      DateTime(2027, 1, 5),
    );
    expect(
      captureNextMonthDay(24, DateTime(2026, 12, 24)),
      DateTime(2026, 12, 24),
    );
    // February has no 31st: no day is made up.
    expect(captureNextMonthDay(31, DateTime(2027, 2, 3)), isNull);
  });

  final set =
      (jsonDecode(
                File(
                  'test/fixtures/capture/subscriptions.json',
                ).readAsStringSync(),
              )
              as List)
          .cast<Map<String, dynamic>>();

  test('the written set: nothing else is read as a subscription, and what is '
      'read has the right sum and rhythm', () {
    final offered = <String, int>{};
    for (final e in set) {
      final lang = e['lang'] as String;
      final text = e['text'] as String;
      final s = _read(lang, text);
      if (e['want'] != 'subscription') {
        expect(s, isNull, reason: text);
      } else if (s != null) {
        expect(
          (s.amount, s.period),
          ((e['amount'] as num).toDouble(), e['period']),
          reason: text,
        );
        // "iCloud storage" for "iCloud": its own words, never another name.
        expect(
          s.name.toLowerCase(),
          startsWith((e['name'] as String).toLowerCase()),
          reason: text,
        );
        offered[lang] = (offered[lang] ?? 0) + 1;
      }
    }
    expect(set.map((e) => e['lang']).toSet(), hasLength(14));
    // Floor of 2027-01-02: 55 of 112. The rest stays what it was before.
    expect(offered.values.fold(0, (a, b) => a + b), greaterThanOrEqualTo(55));
  });

  test('a payment with a rhythm that names no clear subscription is asked, '
      'never one sure expense', () {
    for (final (lang, text) in const [
      ('de', 'Zeitungsabo kostet mich monatlich 29 Euro'),
      ('fr', "l'appli de musique me coûte 11,99 euros par mois"),
      ('es', 'la cuota del gimnasio son 32 euros al mes'),
      ('it', "rinnovato l'antivirus, 40 euro all'anno"),
      ('pt', 'tenho a assinatura do Público por 60 € ao ano'),
      ('pl', 'siłownia, mój karnet, 129 zł na miesiąc'),
      ('id', 'iuran member gym aku Rp 250000 sebulan'),
      ('zh', '健身房月卡自动续费，每个月299元'),
      ('ar', 'عضوية النادي الرياضي تنسحب مني 30 € كل شهر'),
    ]) {
      final got = amountsOfQuickEntry(text, lang);
      expect(got.records, isEmpty, reason: text);
      expect(got.asked, ['expense'], reason: text);
    }
    // No rhythm, or no subscription at all: as before.
    for (final (lang, text, record) in const [
      ('de', 'Mittagessen 12 Euro', 'expense 12 EUR'),
      ('es', 'taxi 9 euros', 'expense 9 EUR'),
    ]) {
      expect(amountsOfQuickEntry(text, lang).records, [record]);
    }
  });
}
