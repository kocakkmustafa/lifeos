// YENİ-70a (karşıt inceleme P2-3): Nehir onay kartı ve ayrıntı tutarı,
// metindeki açık para birimini gösterir; finans adayının 'tl' birimini değil.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/capture/capture_candidate_parser.dart';
import 'package:lifeos/features/nehir/nehir_b_strings.dart';

void main() {
  final now = DateTime(2026, 11, 9, 10);
  String text(String raw) =>
      NehirB.amountText(parseCaptureCandidates(raw, now: now).single);

  test('açık birim kodu gösterilir', () {
    expect(text('₩3000 market'), '3000 KRW');
    expect(text(r'R$ 120 mercado'), '120 BRL');
    expect(text('120 zł zakupy'), '120 PLN');
    expect(text('买菜 120 元'), '120 CNY');
    expect(text(r'$120 groceries'), '120 USD');
    expect(text('market 120 TL'), '120 TL');
  });

  test('¥ belirsiz: birim yazılmaz (TL de yazılmaz)', () {
    expect(text('¥120 groceries'), '120');
  });

  test('açık birim yoksa eski gösterim aynı', () {
    expect(text('su 500 ml'), '500 ml');
    expect(text('kahve 45'), '45 TL');
  });
}
