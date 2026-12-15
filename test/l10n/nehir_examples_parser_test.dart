// LIFE-019b2: Nehir örnek çipleri dokununca doğrudan girdi olarak gider; kayıt
// ve soru ayrıştırıcıları yalnız tr/en tanır. Her dilin örneği ayrıştırılabilir
// kalmalı (çevrilmiş örnek kapsamDisiSoru/anlasilmadi'ya düşerdi).
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/capture/capture_candidate_parser.dart';
import 'package:lifeos/features/nehir/nehir_niyet.dart';
import 'package:lifeos/l10n/app_localizations.dart';

void main() {
  final now = DateTime(2026, 11, 9, 10);

  for (final locale in AppLocalizations.supportedLocales) {
    final tag = locale.toLanguageTag();
    test('nehir örnekleri ayrıştırılır: $tag', () {
      final t = lookupAppLocalizations(locale);
      final dayFirst = locale.languageCode != 'en';
      NehirNiyet niyet(String s) => nehirNiyet(
        s,
        now,
        parseCaptureCandidates(s, now: now, dayFirst: dayFirst),
      );

      expect(niyet(t.nehirExample1), NehirNiyet.kayit, reason: t.nehirExample1);
      expect(
        niyet(t.nehirExample2),
        NehirNiyet.hafizaSorusu,
        reason: t.nehirExample2,
      );
      expect(
        niyet(t.nehirExample3),
        NehirNiyet.hafizaSorusu,
        reason: t.nehirExample3,
      );
    });
  }
}
