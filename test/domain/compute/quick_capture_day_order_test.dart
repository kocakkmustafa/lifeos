// L2-059 — sayısal kısa tarihin gün/ay sırası: dil ve yerden tek kural;
// yer bilinmiyorsa (ülkesiz İngilizce, Kanada) iki okuması olan tarih sorulur.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/capture/capture_candidate_parser.dart';
import 'package:lifeos/domain/compute/quick_capture_parser.dart';
import 'package:lifeos/shared/capture_day_order.dart';

final _now = DateTime(2026, 12, 22, 14, 30);

CaptureDay _day(String s, bool? dayFirst, {String lang = 'en'}) =>
    captureDayOf(s, now: _now, dayFirst: dayFirst, languageCode: lang);

void main() {
  group('captureDayFirst: dil ve yer', () {
    for (final (lang, country, want) in <(String, String?, bool?)>[
      ('en', 'US', false),
      ('en', 'us', false),
      ('en', 'PR', false),
      ('en', 'GU', false),
      ('en', 'PH', false),
      ('en', 'GB', true),
      ('en', 'IE', true),
      ('en', 'AU', true),
      ('en', 'NZ', true),
      ('en', 'IN', true),
      ('en', 'ZA', true),
      ('en', 'TR', true),
      ('en', null, null),
      ('en', '', null),
      ('en', 'CA', null),
      ('en', 'ca', null),
      ('fr', 'CA', true),
      ('es', 'US', null), // L2-060: iki sıra da yaygın, sorulur
      ('es', 'MX', true),
      ('tr', 'US', true),
      ('pt', 'BR', true),
    ]) {
      test('$lang-$country → $want', () {
        expect(
          captureDayFirst(languageCode: lang, countryCode: country),
          want,
        );
      });
    }

    test('İngilizce dışındaki 13 dil ülkesiz de gün önce', () {
      for (final lang in [
        'tr', 'de', 'es', 'fr', 'it', 'pt', 'pl', 'ar', 'hi', 'id', //
      ]) {
        expect(captureDayFirst(languageCode: lang), isTrue, reason: lang);
      }
    });

    test('ja, ko, zh ay önce; Hong Kong ve Makao gün önce', () {
      for (final (lang, country) in [
        ('ja', 'JP'), ('ja', null), ('ko', 'KR'), ('zh', 'CN'), ('zh', 'TW'), //
        ('zh', null),
      ]) {
        expect(
          captureDayFirst(languageCode: lang, countryCode: country),
          isFalse,
          reason: '$lang-$country',
        );
      }
      expect(captureDayFirst(languageCode: 'zh', countryCode: 'HK'), isTrue);
      expect(captureDayFirst(languageCode: 'zh', countryCode: 'MO'), isTrue);
    });
  });

  group('captureDayOf: iki okuması olan tarih', () {
    for (final s in ['10/11 taxi \$20', 'taxi \$20 on 05/06/2026']) {
      test('yer bilinmiyor → sorulur: $s', () {
        final d = _day(s, null);
        expect((d.open, d.date), (true, null));
      });
    }

    test('gün önce ve ay önce ayrı günü okur', () {
      expect(_day('10/11 taxi \$20', true).date, DateTime(2026, 11, 10));
      expect(_day('10/11 taxi \$20', false).date, DateTime(2026, 10, 11));
      expect(_day('taxi \$20 on 05/06/2026', true).date, DateTime(2026, 6, 5));
      expect(_day('taxi \$20 on 05/06/2026', false).date, DateTime(2026, 5, 6));
    });

    test('tek okuması olan tarih yer bilinmeden de çözülür', () {
      for (final (s, date) in <(String, DateTime)>[
        ('13/11 taxi \$20', DateTime(2026, 11, 13)),
        ('11/13 taxi \$20', DateTime(2026, 11, 13)),
        ('11/11 taxi \$20', DateTime(2026, 11, 11)),
        ('taxi \$20 on 06/13/2026', DateTime(2026, 6, 13)),
      ]) {
        final d = _day(s, null);
        expect((d.open, d.date), (false, date), reason: s);
      }
    });

    test('ja/ko/zh yıl-ay-gün sırasını kendisi tutar', () {
      for (final lang in ['ja', 'ko', 'zh']) {
        final d = _day('10/11 タクシー 2000円', null, lang: lang);
        expect((d.open, d.date), (false, DateTime(2026, 10, 11)), reason: lang);
      }
    });
  });

  group('parseCaptureCandidates: yer bilinmiyor', () {
    test('iki okuması olan tarih gözden geçirilir', () {
      final c = parseCaptureCandidates(
        'appointment 05/06/2027',
        now: _now,
        dayFirst: null,
      );
      expect(c.single.needsReview, isTrue);
      // Yer bilinmiyorsa gün uydurulmaz: tarih boş kalır, sorulur.
      expect(c.single.date, isNull);
      expect(
        parseCaptureCandidates(
          'appointment 05/06/2027',
          now: _now,
          dayFirst: true,
        ).single.date,
        DateTime(2027, 6, 5),
      );
    });

    test('ja arayüzünde belge yolu da ay önce okur', () {
      final c = parseCaptureCandidates(
        'appointment 03/04/2027',
        now: _now,
        dayFirst: captureDayFirst(languageCode: 'ja', countryCode: 'JP'),
      );
      expect(c.single.date, DateTime(2027, 3, 4));
    });

    test('tek okuması olan tarih doğru güne düşer', () {
      for (final (s, date) in <(String, DateTime)>[
        ('appointment 13/06/2027', DateTime(2027, 6, 13)),
        ('appointment 06/13/2027', DateTime(2027, 6, 13)),
      ]) {
        final c = parseCaptureCandidates(s, now: _now, dayFirst: null);
        expect(c.single.date, date, reason: s);
      }
    });
  });

  group('captureDayFirstOf: arayüz dili, yoksa cihazın ülkesi', () {
    Future<bool?> read(
      WidgetTester tester,
      Locale app,
      Locale device,
    ) async {
      tester.platformDispatcher.localeTestValue = device;
      addTearDown(tester.platformDispatcher.clearLocaleTestValue);
      bool? got;
      await tester.pumpWidget(
        Localizations(
          locale: app,
          delegates: const [DefaultWidgetsLocalizations.delegate],
          child: Builder(
            builder: (context) {
              got = captureDayFirstOf(context);
              return const SizedBox();
            },
          ),
        ),
      );
      return got;
    }

    testWidgets('uygulama en-GB → gün önce', (tester) async {
      expect(
        await read(tester, const Locale('en', 'GB'), const Locale('en', 'US')),
        isTrue,
      );
    });
    testWidgets('uygulama en, cihaz en-US → ay önce', (tester) async {
      expect(
        await read(tester, const Locale('en'), const Locale('en', 'US')),
        isFalse,
      );
    });
    testWidgets('uygulama en, cihaz ülkesiz → sorulur', (tester) async {
      expect(await read(tester, const Locale('en'), const Locale('en')), isNull);
    });
    testWidgets('uygulama en, cihaz en-CA → sorulur', (tester) async {
      expect(
        await read(tester, const Locale('en'), const Locale('en', 'CA')),
        isNull,
      );
    });
    testWidgets('uygulama tr, cihaz en-US → gün önce', (tester) async {
      expect(
        await read(tester, const Locale('tr'), const Locale('en', 'US')),
        isTrue,
      );
    });
  });
}
