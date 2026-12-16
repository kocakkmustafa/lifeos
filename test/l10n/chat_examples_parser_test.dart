// LIFE-019d: sohbetin "şöyle yaz" örnekleri (chatExample*) yerel ayrıştırıcıdan
// doğru tür ve miktarla geçmeli; ayrıştırıcı yalnız tr/en anahtar sözcük
// tanıdığından çevrilemeyen örnekler ARB'de İngilizce kalır. Ayrıca PDF içe
// aktarma sayfa sınırı iletisi her dilde {max} taşımalı.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/capture/capture_candidate.dart';
import 'package:lifeos/domain/capture/capture_candidate_parser.dart';
import 'package:lifeos/domain/compute/quick_capture_parser.dart';
import 'package:lifeos/l10n/app_localizations.dart';

/// YENİ-69 (b) + YENİ-70a: örnek tutarların para birimi dile uygun.
/// es-419 ve ar: "$" (bölgede ortak gösterim; uygulamanın varsayılan profil
/// para birimi de USD). es ve pt, es-419 ve pt-BR'nin birebir türetilmiş
/// takma adlarıdır (shipped_locales_test); onları izler. ja "¥" belirsizdir
/// (JPY/CNY): JPY profiliyle JPY'dir.
const _exampleCurrency = <String, String>{
  'en': 'USD',
  'es-419': 'USD',
  'es': 'USD',
  'ar': 'USD',
  'de': 'EUR',
  'fr': 'EUR',
  'it': 'EUR',
  'ja': 'JPY',
  'ko': 'KRW',
  'hi': 'INR',
  'zh': 'CNY',
  'zh-Hans': 'CNY',
  'pt-BR': 'BRL',
  'pt': 'BRL',
  'id': 'IDR',
  'pl': 'PLN',
};

void main() {
  final now = DateTime(2026, 11, 9, 10);

  for (final locale in AppLocalizations.supportedLocales) {
    final tag = locale.toLanguageTag();
    final t = lookupAppLocalizations(locale);
    final dayFirst = locale.languageCode != 'en';

    test('örnek tutarların para birimi dile uygun: $tag', () {
      final want = _exampleCurrency[tag] ?? 'TRY';
      for (final text in [t.chatExampleExpense, t.chatExampleIncome]) {
        expect(
          captureExplicitCurrencyCode(text, profileCurrency: want),
          want,
          reason: '$tag "$text"',
        );
        // Profil birimiyle kaydedilebilir, başka birimle reddedilir.
        final entry = parseQuickCapture(text).single;
        expect(captureCurrencyMatches(entry, want), isTrue, reason: text);
        expect(
          captureCurrencyMatches(entry, want == 'TRY' ? 'USD' : 'TRY'),
          isFalse,
          reason: text,
        );
      }
    });

    // Dürüst not: gider örneği, çevrilmiş kelime anlaşıldığı için değil,
    // "sayı + para birimi" varsayılanı gider olduğu için geçer
    // (quick_capture_parser).
    // Gelir/su/uyku/ruh hali anahtar sözcükleri yalnız tr/en; o örnekler
    // İngilizce kalır ("3000 TL Gehalt" gider sayılırdı).
    test('chat örnekleri ayrıştırılır (gider: sayı + TL varsayılanı gider): '
        '$tag', () {
      final cases = <(String, CandidateKind, double)>[
        (t.chatExampleWater, CandidateKind.water, 500),
        (t.chatExampleSleep, CandidateKind.sleep, 7),
        (t.chatExampleExpense, CandidateKind.expense, 120),
        (t.chatExampleIncome, CandidateKind.income, 3000),
        (t.chatExampleMood, CandidateKind.mood, 4),
      ];
      for (final (text, kind, amount) in cases) {
        final r = parseCaptureCandidates(text, now: now, dayFirst: dayFirst);
        expect(
          r.any((c) => c.kind == kind && c.amount == amount),
          isTrue,
          reason:
              '$tag "$text" -> ${r.map((c) => "${c.kind.name}/${c.amount}")}',
        );
      }
    });

    test('PDF sayfa sınırı iletisi {max} taşır: $tag', () {
      expect(t.importPdfTooManyPages(37), contains('37'));
    });
  }
}
