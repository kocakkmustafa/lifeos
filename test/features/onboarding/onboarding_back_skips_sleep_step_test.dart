import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Onboarding geri navigasyonu, ileri yönde ATLANAN adıma düşmemeli.
///
/// Canlı denetim (2026-08-13): 2/7'de "Genel denge" seçildi → Devam → 4/7
/// açıldı (doğru; adım 2 uyku-özel olduğu için atlandı). Geri basılınca
/// **"3 / 7 · DAHA İYİ UYKU"** ekranı geldi — kullanıcının ileri yönde hiç
/// görmediği, hedefiyle alakasız uyku soruları.
///
/// Kök neden: ileri yol koşulluydu (`_sleepIntent ? _go(2) : _seedAndShow()`)
/// ama geri yol koşulsuz `_go(_step - 1)` yapıyordu.
///
/// Bu, saf mantığı widget ağacı kurmadan sınayan bir KAYNAK sözleşmesidir:
/// ekran ağır bir composition root (Drift + Hive + Riverpod) istiyor, oysa
/// korunması gereken invariant tek satırlık bir dallanma kuralı.
void main() {
  final source = File(
    'lib/features/onboarding/onboarding_v2_screen.dart',
  ).readAsStringSync();

  group('onboarding geri navigasyonu', () {
    test('geri butonu ham `_step - 1` KULLANMAZ', () {
      expect(
        source.contains('onTap: () => _go(_step - 1)'),
        isFalse,
        reason: 'Koşulsuz azaltma, uyku-dışı hedeflerde atlanan adıma düşürür',
      );
      expect(
        source
            .replaceAll(RegExp(r'\s+'), ' ')
            .contains('onTap: _savingChoice ? null : () => _go(_previousStep)'),
        isTrue,
        reason:
            'Tercih kaydı sürerken geri kapalı, sonrasında aynı atlama kuralı',
      );
    });

    test('_previousStep, uyku-dışı hedefte adım 2yi atlar', () {
      // Kuralın kendisi kaynakta duruyor mu: hedef 2 ve uyku değilse → 1.
      final normalized = source.replaceAll(RegExp(r'\s+'), ' ');
      expect(
        normalized.contains('if (target == 2 && !_sleepIntent) return 1;'),
        isTrue,
        reason: 'Geri yolu, ileri yoldaki atlama koşulunu aynalamalı',
      );
    });

    test('ileri yol hâlâ aynı koşula bağlı (iki yol birbirini aynalar)', () {
      final normalized = source.replaceAll(RegExp(r'\s+'), ' ');
      expect(
        normalized.contains('_sleepIntent ? _go(2) : _seedAndShow()'),
        isTrue,
        reason:
            'İleri koşul değişirse _previousStep de güncellenmeli — bu '
            'test ikisini birlikte kilitler',
      );
    });
  });

  group('_previousStep kuralının davranışı', () {
    // Kaynaktaki kuralın saf yeniden ifadesi; beklenen geçişleri belgeler.
    int previousStep(int step, {required bool sleepIntent}) {
      final target = step - 1;
      if (target == 2 && !sleepIntent) return 1;
      return target;
    }

    test('uyku-dışı: 4/7 (index 3) → 2/7 (index 1), uyku ekranı atlanır', () {
      expect(previousStep(3, sleepIntent: false), 1);
    });

    test('uyku hedefi: 4/7 (index 3) → 3/7 (index 2), ekran GÖSTERİLİR', () {
      expect(previousStep(3, sleepIntent: true), 2);
    });

    test('diğer adımlar normal şekilde bir geri gider', () {
      expect(previousStep(1, sleepIntent: false), 0);
      expect(previousStep(5, sleepIntent: false), 4);
      expect(previousStep(6, sleepIntent: true), 5);
    });
  });
}
