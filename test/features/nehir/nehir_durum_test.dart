// LIFE-UX-04 (f): §6 durum etiketleri tablosu + algılandı biçimi.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/domain/capture/capture_candidate.dart';
import 'package:lifeos/features/nehir/nehir_model.dart';
import 'package:lifeos/features/nehir/nehir_satir_karti.dart';
import 'package:lifeos/features/nehir/nehir_strings.dart';
import 'package:lifeos/shared/design/aurora_glass.dart';
import 'package:lifeos/shared/design/tokens.dart';

import 'nehir_test_harness.dart';

void main() {
  final bugun = DateTime(2026, 11, 9);
  final dun = DateTime(2026, 11, 8);
  final yarin = DateTime(2026, 11, 10);

  group('rutin durumu', () {
    test('tamamlanmadı → Planlanan, tamamlandı → Gerçekleşen', () {
      expect(
        nehirRutinDurumu(completed: false, skipped: false),
        NehirDurum.planlanan,
      );
      expect(
        nehirRutinDurumu(completed: true, skipped: false),
        NehirDurum.gerceklesen,
      );
    });
    test('tamamlama atlamayı yener; yalnız atlama → Atlandı', () {
      expect(
        nehirRutinDurumu(completed: true, skipped: true),
        NehirDurum.gerceklesen,
      );
      expect(
        nehirRutinDurumu(completed: false, skipped: true),
        NehirDurum.atlandi,
      );
    });
  });

  group('onaylı aday durumu (§6)', () {
    final harcama = onayliAday(
      CandidateKind.expense,
      'Kahve',
      bugun,
      amount: 45,
      unit: 'TL',
    );
    final randevu = onayliAday(CandidateKind.appointment, 'Diş', bugun);
    final dekont = onayliAday(CandidateKind.receipt, 'Dekont', bugun);

    test('ölçüm/finans kaydı her günde Gerçekleşen', () {
      for (final g in [dun, bugun, yarin]) {
        expect(
          nehirAdayDurumu(harcama, gun: g, bugun: bugun),
          NehirDurum.gerceklesen,
        );
      }
    });
    test('tarihli belge: bugün/gelecek Planlanan, geçmiş Onaylı', () {
      expect(
        nehirAdayDurumu(randevu, gun: bugun, bugun: bugun),
        NehirDurum.planlanan,
      );
      expect(
        nehirAdayDurumu(randevu, gun: yarin, bugun: bugun),
        NehirDurum.planlanan,
      );
      expect(
        nehirAdayDurumu(randevu, gun: dun, bugun: bugun),
        NehirDurum.onayli,
      );
    });
    test('dekont Onaylı; geçmiş randevu "yapıldı" denmez', () {
      expect(
        nehirAdayDurumu(dekont, gun: bugun, bugun: bugun),
        NehirDurum.onayli,
      );
      expect(
        nehirAdayDurumu(randevu, gun: dun, bugun: bugun),
        isNot(NehirDurum.gerceklesen),
      );
    });
  });

  test('her durumun etiketi TR ve EN\'de dolu ve birbirinden ayrı', () {
    for (final s in [NehirStrings.tr, NehirStrings.en]) {
      final etiketler = NehirDurum.values.map(s.durumEtiketi).toList();
      expect(etiketler.every((e) => e.isNotEmpty), isTrue);
      expect(etiketler.toSet().length, NehirDurum.values.length);
    }
    expect(NehirStrings.tr.durumEtiketi(NehirDurum.planlanan), 'Planlanan');
    expect(NehirStrings.tr.durumEtiketi(NehirDurum.onayli), 'Onaylı');
    expect(NehirStrings.tr.durumEtiketi(NehirDurum.gerceklesen), 'Gerçekleşen');
    expect(
      NehirStrings.tr.durumEtiketi(NehirDurum.algilandi),
      'Algılandı · onay bekliyor',
    );
  });

  test('Pazartesi başlangıçlı hafta başı', () {
    expect(nehirHaftaBasi(DateTime(2026, 11, 9)), DateTime(2026, 11, 9));
    expect(nehirHaftaBasi(DateTime(2026, 11, 15)), DateTime(2026, 11, 9));
    expect(nehirHaftaBasi(DateTime(2026, 11, 1)), DateTime(2026, 10, 26));
  });

  group('Algılandı biçimi (§6): kesik çizgi + simge + etiket', () {
    Future<void> pumpKart(WidgetTester t, {required bool solid}) =>
        t.pumpWidget(
          MaterialApp(
            home: AuroraSettings(
              reduceGlass: solid,
              child: const Scaffold(
                body: NehirSatirKarti(
                  strings: NehirStrings.tr,
                  satir: NehirSatir(
                    id: 'x',
                    baslik: 'Elektrik faturası',
                    durum: NehirDurum.algilandi,
                  ),
                ),
              ),
            ),
          ),
        );

    testWidgets('etiket + ✋ simge + kesik kenar boyacısı', (t) async {
      await pumpKart(t, solid: false);
      expect(find.text('Algılandı · onay bekliyor'), findsOneWidget);
      expect(find.byIcon(Icons.front_hand_outlined), findsOneWidget);
      final boya = t.widgetList<CustomPaint>(
        find.descendant(
          of: find.byType(NehirSatirKarti),
          matching: find.byType(CustomPaint),
        ),
      );
      expect(boya.any((c) => c.foregroundPainter != null), isTrue);
    });

    testWidgets('camı azalt: opak bgElevated; değilse camsı alfa', (t) async {
      DecoratedBox kutu() => t.widget<DecoratedBox>(
        find
            .descendant(
              of: find.byType(NehirSatirKarti),
              matching: find.byType(DecoratedBox),
            )
            .first,
      );
      await pumpKart(t, solid: true);
      expect((kutu().decoration as BoxDecoration).color, LifeTokens.bgElevated);
      await pumpKart(t, solid: false);
      final camsi = (kutu().decoration as BoxDecoration).color!;
      expect(camsi, isNot(LifeTokens.bgElevated));
      expect(camsi.a, lessThan(1));
    });
  });
}
