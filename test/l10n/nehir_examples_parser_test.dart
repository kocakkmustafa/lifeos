// LIFE-019b2: Nehir örnek çipleri dokununca doğrudan girdi olarak gider; kayıt
// ve soru ayrıştırıcıları yalnız tr/en tanır. Her dilin örneği ayrıştırılabilir
// kalmalı (çevrilmiş örnek kapsamDisiSoru/anlasilmadi'ya düşerdi).
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/capture/capture_candidate_parser.dart';
import 'package:lifeos/domain/memory/memory_question_parser.dart';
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

      // Niyet yetmez: çevrilmiş soru, İngilizcesiyle aynı konu ve aynı dönemi
      // vermeli. ("bald"/"bientôt" tanınmayınca dönem `all` olur ve süresi
      // geçmiş garantiler de listelenir; böyle bir çeviri burada düşer.)
      final en = lookupAppLocalizations(const Locale('en'));
      for (final (local, english) in [
        (t.nehirExample2, en.nehirExample2),
        (t.nehirExample3, en.nehirExample3),
      ]) {
        final got = MemoryQuestionParser.parse(local, now);
        final want = MemoryQuestionParser.parse(english, now);
        expect(want, isNotNull, reason: english);
        expect(got, isNotNull, reason: '$tag "$local"');
        expect(got!.topic, want!.topic, reason: '$tag "$local" konu');
        expect(got.period, want.period, reason: '$tag "$local" dönem');
      }
    });
  }

  // YENI-70c: her dilin nehirExample3'ü, Türkçe örnekle aynı konu ve dönemi
  // vermeli (garanti + yaklaşan).
  test('nehirExample3: her dil Türkçe ile aynı konu ve dönem', () {
    final tr = lookupAppLocalizations(const Locale('tr'));
    final want = MemoryQuestionParser.parse(tr.nehirExample3, now)!;
    for (final locale in AppLocalizations.supportedLocales) {
      final tag = locale.toLanguageTag();
      final text = lookupAppLocalizations(locale).nehirExample3;
      final got = MemoryQuestionParser.parse(text, now);
      expect(got, isNotNull, reason: '$tag "$text"');
      expect(got!.topic, want.topic, reason: '$tag "$text" konu');
      expect(got.period, want.period, reason: '$tag "$text" dönem');
    }
  });
}
