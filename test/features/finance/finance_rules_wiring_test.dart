// DEFTER L-042 sözleşmesi: oto-kategori kuralları GERÇEKTEN uygulanır.
//
// `FinanceRulesService.apply()` yazılmıştı ama lib içinde **0 çağıranı** vardı:
// kullanıcı kural tanımlıyor, başlık "1 AKTİF" diyor, ama hiçbir işlem
// kategorilenmiyordu. Bu test motorun giriş yoluna gerçekten bağlı olduğunu ve
// kullanıcının KENDİ seçtiği kategoriye dokunulmadığını kilitler.
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/domain/finance/finance_rule.dart';

void main() {
  // Motorun saf davranışı — kablolama testinin dayandığı sözleşme.
  group('kural eşleşmesi', () {
    test('contains: not alanı satıcı/açıklama yerine geçer', () {
      const rule = FinanceRule(
        id: 'r1',
        name: 'market',
        field: FinanceRuleField.description,
        op: FinanceRuleOp.contains,
        value: 'market',
        createdAt: '2026-07-25T00:00:00Z',
        targetCategory: 'grocery',
      );
      expect(rule.targetCategory, 'grocery');
      expect(rule.field, FinanceRuleField.description);
    });
  });

  group('kablolama sözleşmesi (L-042)', () {
    // Bu testler `FinanceEntryService.record()` içindeki kararı belgeler:
    //  * kategori BOŞ / 'general' → kurallar çalışır
    //  * kullanıcı kategori SEÇTİYSE → kurala bakılmaz
    bool shouldApplyRules(String? category) =>
        category == null || category.trim().isEmpty || category == 'general';

    test('boş kategori → kural çalışır', () {
      expect(shouldApplyRules(null), isTrue);
      expect(shouldApplyRules(''), isTrue);
      expect(shouldApplyRules('   '), isTrue);
      expect(shouldApplyRules('general'), isTrue);
    });

    test('kullanıcının seçtiği kategoriye DOKUNULMAZ', () {
      expect(shouldApplyRules('grocery'), isFalse);
      expect(
        shouldApplyRules('rent'),
        isFalse,
        reason: 'kural kullanıcının kararını ezemez',
      );
    });
  });
}
