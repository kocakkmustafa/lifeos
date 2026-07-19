// v2 L2.3 — fresh-start gün kuralı (Dai/Milkman/Riis 2014).
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/features/today/widgets/now_card.dart';

void main() {
  test('Pazartesi ve ayın 1\'i fresh-start günüdür', () {
    expect(NowCard.isFreshStartDay(DateTime(2026, 7, 20)), isTrue); // Pzt
    expect(NowCard.isFreshStartDay(DateTime(2026, 8, 1)), isTrue); // ay başı
  });

  test('sıradan günler fresh-start değildir', () {
    expect(NowCard.isFreshStartDay(DateTime(2026, 7, 18)), isFalse); // Cmt
    expect(NowCard.isFreshStartDay(DateTime(2026, 7, 22)), isFalse); // Çar
  });
}
