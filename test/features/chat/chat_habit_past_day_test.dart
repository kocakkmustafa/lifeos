// Başka bir günün alışkanlığı bugünü işaretlemez.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/compute/quick_capture_parser.dart';
import 'package:lifeos/features/chat/local_life_intent.dart';

void main() {
  int done(String text, String lang) => parseLocalLife(
    text,
    habits: const [HabitInfo('m', 'Meditasyon'), HabitInfo('w', 'Walk')],
    dayOf: (raw, {sleep = false}) => captureDayOf(
      raw,
      now: DateTime(2026, 12, 22, 15),
      languageCode: lang,
      sleep: sleep,
    ),
  ).habitDones.length;

  for (final (lang, text) in [
    ('tr', '3 gün önce meditasyon yaptım'),
    ('tr', 'evvelsi gün meditasyon yaptım'),
    ('tr', 'pazartesi meditasyon yaptım'),
    ('tr', '3 Kasım meditasyon yaptım'),
    ('tr', 'hafta sonu meditasyon yaptım'),
    ('tr', 'dün meditasyon yaptım'),
    ('en', '3 days ago I did my walk'),
  ]) {
    test(
      '[$lang] $text: bugün işaretlenmez',
      () => expect(done(text, lang), 0),
    );
  }

  for (final (lang, text) in [
    ('tr', 'meditasyon yaptım'),
    ('tr', 'bugün meditasyon yaptım'),
    ('en', 'I did my walk'),
  ]) {
    test('[$lang] $text: bugün', () => expect(done(text, lang), 1));
  }
}
