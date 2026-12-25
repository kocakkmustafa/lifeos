// Kayıt satırının biçimi gösterim anındaki uygulama dilini izler: birim
// sözcüğü, binlik işareti ve yüzde işaretinin yeri. Saklanan değer (sayı +
// birim kodu) dilden bağımsızdır; Türkçe kod İngilizce uygulamada görünmez.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:lifeos/features/chat/chat_strings.dart';
import 'package:lifeos/features/chat/local_life_intent.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/life_format.dart';
import 'package:lifeos/shared/design/life_units.dart';

void main() {
  tearDown(() => Intl.defaultLocale = null);

  final tr = lookupAppLocalizations(const Locale('tr'));
  final en = lookupAppLocalizations(const Locale('en'));

  test('one record: Turkish app and English app', () {
    // Saklanan kayıt: uyku 7 saat, su 2500 ml, 1,5 saat ders.
    expect(ChatStrings(tr).amount(7, 'saat'), '7 sa');
    expect(ChatStrings(en).amount(7, 'saat'), '7 h');
    expect(ChatStrings(tr).amount(2500, 'ml'), '2.500 ml');
    expect(ChatStrings(en).amount(2500, 'ml'), '2,500 ml');
    expect(ChatStrings(tr).amount(1.5, 'saat'), '1,5 sa');
    expect(ChatStrings(en).amount(1.5, 'saat'), '1.5 h');
    expect(ChatStrings(tr).amount(45, 'dk'), '45 dk');
    expect(ChatStrings(en).amount(45, 'dk'), '45 min');
    expect(ChatStrings(en).amount(3, 'adet'), '3 ×');
    expect(ChatStrings(en).amount(8000, 'adım'), '8,000');

    Intl.defaultLocale = 'tr';
    expect(lifePercent(0), '%0');
    expect(lifeGrouped(2500), '2.500');
    Intl.defaultLocale = 'en';
    expect(lifePercent(0), '0%');
    expect(lifeGrouped(2500), '2,500');
    expect(lifeGrouped(-2500), '−2,500');
  });

  test(
    'chat: a told goal target keeps every digit, a money amount on the confirm card keeps every digit',
    () {
      GoalCandidate g(double v) =>
          GoalCandidate(title: 'x', target: v, unit: 'ml', raw: '');
      expect(ChatStrings(en).goalRow(g(0.005)), contains('0.005 ml'));
      expect(ChatStrings(tr).goalRow(g(0.005)), contains('0,005 ml'));
      expect(ChatStrings(tr).goalRow(g(12500)), contains('12.500 ml'));
      expect(ChatStrings(en).goalRow(g(1234.5)), contains('1,234.5 ml'));
      expect(ChatStrings(en).number(12430.456), '12,430.456');
      expect(ChatStrings(en).number(2.555), '2.555');
      expect(ChatStrings(tr).number(12430), '12.430');
    },
  );

  test('percent sign and thousands mark follow the language', () {
    Intl.defaultLocale = 'de';
    expect(lifePercent(62), '62 %');
    expect(lifeGrouped(12430), '12.430');
    Intl.defaultLocale = 'fr';
    expect(lifePercent(62), endsWith('%'));
    expect(lifePercent(62), startsWith('62'));
    expect(lifeGrouped(12430), isNot(contains('.')));
    expect(lifeGrouped(12430), isNot(contains(',')));
    // Dil yoksa eski Türkçe biçim (testler ve uygulama öncesi).
    Intl.defaultLocale = null;
    expect(lifePercent(62), '%62');
    expect(lifeGrouped(12430), '12.430');
    // Açık dil, varsayılandan önce gelir.
    Intl.defaultLocale = 'en';
    expect(lifeGrouped(12430, locale: 'tr'), '12.430');
    expect(lifePercent(62, locale: 'tr'), '%62');
    expect(lifeMoney(12430, locale: 'tr'), '12.430 ₺');
    expect(lifeDecimal(1.25, locale: 'tr'), '1,25');
    expect(lifeDecimal(-1.5, locale: 'en'), '−1.5');
    expect(lifeDecimal(-1.5, locale: 'tr'), '−1,5');
    expect(lifeDecimal(1234.5, locale: 'en', twoDigits: true), '1,234.50');
    expect(lifeDecimal(1234.5, locale: 'tr', twoDigits: true), '1.234,50');
    expect(lifeDecimal(-0.004, locale: 'en'), '0');
    expect(lifeDecimal(double.nan, locale: 'en'), '—');
    expect(lifePercent(-5, locale: 'en'), '−5%');
    expect(lifePercent(-5, locale: 'tr'), '%-5');
    expect(lifePercent(double.infinity, locale: 'en'), '0%');
  });

  test(
    'all app languages: no Turkish code or Turkish mark outside Turkish',
    () {
      for (final locale in AppLocalizations.supportedLocales) {
        final l10n = lookupAppLocalizations(locale);
        final tag = locale.toLanguageTag();
        Intl.defaultLocale = tag;
        final hours = lifeAmountWithUnit(l10n, 7, 'saat');
        final water = lifeAmountWithUnit(l10n, 2500, 'ml');
        final pct = lifePercent(0);
        expect(hours, isNot(contains('saat')), reason: tag);
        expect(hours, endsWith(' ${l10n.saglikStringsHourUnit}'), reason: tag);
        expect(water, endsWith(' ml'), reason: tag);
        if (locale.languageCode == 'tr') {
          expect(water, '2.500 ml');
          expect(pct, '%0');
        } else {
          final grouped = NumberFormat.decimalPattern(
            l10n.localeName,
          ).format(2500);
          expect(water, '$grouped ml', reason: tag);
          expect(pct, NumberFormat.percentPattern(tag).format(0), reason: tag);
          expect(pct, isNot(startsWith('%')), reason: '$tag: $pct');
        }
      }
    },
  );
}
