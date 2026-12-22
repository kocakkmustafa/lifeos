// Dilin tek okuduğu miktar, gün söylenince de yeniden sorulmaz.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/capture/capture_candidate_days.dart';
import 'package:lifeos/domain/capture/capture_candidate_parser.dart';
import 'package:lifeos/features/chat/local_chat_intent.dart';

void main() {
  final now = DateTime(2026, 12, 22, 15);

  for (final (lang, text, amount) in [
    ('tr', 'dün maaş 85.000', 85000.0),
    ('de', 'gestern Miete 1.500 EUR', 1500.0),
  ]) {
    test('[$lang] $text', () {
      final p = parseLocalChat(text, now: now, languageCode: lang);
      expect(p.needAmount.length, 0);
      expect(p.ready.single.amount, amount);
      expect(p.ready.single.date, DateTime(2026, 12, 21));
      final c = parseCaptureCandidates(text, now: now, languageCode: lang);
      expect(captureAmountSure(c.single, languageCode: lang), true);
    });
  }

  test('iki okuma da olası: miktar sorulur', () {
    final p = parseLocalChat(
      'yesterday rent 1.500 EUR',
      now: now,
      languageCode: 'en',
    );
    expect(p.ready.length, 0);
    expect(p.needAmount.length, 1);
  });
}
