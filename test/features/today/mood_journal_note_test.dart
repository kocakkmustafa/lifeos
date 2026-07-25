// DEFTER L-034 / L-039 sözleşmesi: günlük METNİ hem yazılmalı hem GÖRÜNMELİ.
//
// İki bulgu aynı eksik boruyu paylaşıyordu:
//   • L-039 — mood ekranındaki "Günlük notu" ve "Şükran notu" alanları
//     doldurulup "Kaydedildi ✓" gösteriliyordu ama metin HİÇBİR yere
//     yazılmıyordu (submit yalnız mood+energy+factors taşıyordu). Sahte-
//     kaydetme kapısı bunu YAKALAMADI: ekran gerçek bir persistence
//     provider'ı çağırıyor, sadece iki alanı düşürüyordu (L-033'te kayda
//     geçen bilinen sınır).
//   • L-034 — Daylio import'unda yılların günlük metni sink imzasında not
//     olmadığı için atılıyordu.
//
// Bu test yazımı DA görünürlüğü DE kilitler: not kaydedilmezse ya da ekranda
// listelenmezse kırılır.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/features/brain/brain_service.dart';
import 'package:lifeos/features/brain/data/in_memory_brain_repository.dart';
import 'package:lifeos/features/brain/data/in_memory_semantic_index.dart';
import 'package:lifeos/features/brain/integrations/local_ai_service.dart';
import 'package:lifeos/features/brain/mood_brain_controller.dart';
import 'package:lifeos/features/today/presentation/screens/mood_tracker_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';

void main() {
  late InMemoryBrainRepository repo;
  late MoodBrainController controller;

  setUp(() {
    // Test yüzeyi varsayılanı (800×600) bu uzun ekranı dikeyde, test
    // fontunun (Ahem — her glif kare) emoji satırını yatayda taşırıyor.
    // İkisi de ürün hatası değil, ölçüm ortamı artefaktı; yüzeyi büyütüyoruz.
    final view = TestWidgetsFlutterBinding.ensureInitialized().platformDispatcher
        .implicitView!;
    view.physicalSize = const Size(1000, 2400);
    view.devicePixelRatio = 1.0;
    addTearDown(() {
      view.resetPhysicalSize();
      view.resetDevicePixelRatio();
    });

    repo = InMemoryBrainRepository();
    controller = MoodBrainController(BrainService(
      repo: repo,
      index: InMemorySemanticIndex(),
      ai: const LocalAiServiceStub(),
    ));
  });

  Widget harness() => ProviderScope(
        overrides: [
          moodBrainControllerProvider.overrideWithValue(controller),
        ],
        child: MaterialApp(
          locale: const Locale('tr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          // Test fontu (Ahem) gerçek fonttan belirgin geniş/uzun ölçülür ve
          // 7-günlük grafiğin sabit yükseklikli bar sütununu taşırır. Ölçek
          // kısılarak ölçüm artefaktı elenir; ürün kodu değişmez.
          builder: (context, child) =>
              MediaQuery.withClampedTextScaling(maxScaleFactor: 0.7, child: child!),
          home: const MoodTrackerScreen(),
        ),
      );

  Future<String?> noteOf(DateTime day) async {
    final key =
        '${day.year}-${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}';
    final cell = await repo.cellById('mood:$key');
    return cell?.data['note'] as String?;
  }

  testWidgets('yazılan günlük notu GERÇEKTEN kaydedilir (L-039)',
      (tester) async {
    await tester.pumpWidget(harness());
    await tester.pumpAndSettle();

    final fields = find.byType(TextField);
    expect(fields, findsNWidgets(2), reason: 'şükran + günlük alanları');
    await tester.enterText(fields.at(0), 'sabah yürüyüşü');
    await tester.enterText(fields.at(1), 'uzun ama iyi bir gündü');

    await tester.tap(find.byType(ElevatedButton));
    await tester.pumpAndSettle();

    final saved = await noteOf(DateTime.now());
    expect(saved, 'uzun ama iyi bir gündü',
        reason: '"Kaydedildi" diyen ekran gerçekten yazmalı');
  });

  testWidgets('kaydedilen not ekranda GÖRÜNÜR (yazım tek başına yetmez)',
      (tester) async {
    await controller.submitMoodOnly(4, DateTime.now(),
        note: 'Daylio günlüğümden gelen satır');

    await tester.pumpWidget(harness());
    await tester.pumpAndSettle();

    // Not iki yerde görünür: "son girişler" listesinde ve (bugünün kaydı
    // olduğu için) düzenlenebilir günlük alanında — ikincisi silme/düzeltme
    // için gerekli, çünkü boş alan artık "sil" anlamına geliyor.
    expect(find.text('Daylio günlüğümden gelen satır'), findsWidgets);
    final l10n = await AppLocalizations.delegate.load(const Locale('tr'));
    expect(find.text(l10n.brainMoodHistoryRecentEntries), findsOneWidget);
  });

  testWidgets('not yokken bölüm hiç çizilmez (boş vaat yok)', (tester) async {
    await controller.submitMoodOnly(3, DateTime.now());

    await tester.pumpWidget(harness());
    await tester.pumpAndSettle();

    final l10n = await AppLocalizations.delegate.load(const Locale('tr'));
    expect(find.text(l10n.brainMoodHistoryRecentEntries), findsNothing);
  });
}
