// v2 P0 (denetim 2026-07-29): meds_management_screen'de kritik yazma
// Future'ı await edilmeden sheet kapatılıyordu — yazma patlarsa kullanıcı
// asla öğrenmiyordu. Bu test yazma başarısız olduğunda:
//   1) sheet AÇIK kalır (kullanıcı girdisi kaybolmaz),
//   2) hata SnackBar'ı gösterilir,
//   3) hiçbir öğe state'e eklenmez (sessiz veri kaybı yok).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/features/health/data/models/med_management_model.dart';
import 'package:lifeos/features/health/data/repositories/meds_management_repository.dart';
import 'package:lifeos/features/health/presentation/screens/meds_management_screen.dart';
import 'package:lifeos/features/health/providers/health_management_providers.dart';
import 'package:lifeos/l10n/app_localizations.dart';

/// saveAll her zaman patlar — disk/box yazımının başarısız olduğu senaryoyu
/// simüle eder.
class _ThrowingMedsRepository extends MedsManagementRepository {
  @override
  List<MedManagementModel> load() => [];

  @override
  Future<void> saveAll(List<MedManagementModel> items) async {
    throw Exception('simulated disk write failure');
  }
}

Future<void> _pump(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1170, 3200);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        medsManagementRepoProvider.overrideWithValue(_ThrowingMedsRepository()),
      ],
      child: const MaterialApp(
        locale: Locale('tr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: MedsManagementScreen(),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

AppLocalizations _l10n(WidgetTester tester) =>
    AppLocalizations.of(tester.element(find.byType(MedsManagementScreen)))!;

void main() {
  testWidgets(
      'yazma başarısız → sheet açık kalır, hata gösterilir, state boş kalır',
      (tester) async {
    await _pump(tester);

    // "İlaç / takviye ekle" -> sheet açılır.
    await tester.tap(find.text('İlaç / takviye ekle'));
    await tester.pumpAndSettle();

    expect(find.byType(BottomSheet), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, 'Vitamin D');
    await tester.tap(find.text('Kaydet'));
    await tester.pump(); // async onPressed'i başlat
    await tester.pumpAndSettle();

    // Sheet KAPANMADI.
    expect(find.byType(BottomSheet), findsOneWidget);
    // Hata mesajı gösterildi.
    expect(find.text(_l10n(tester).commonNotSavedSnack), findsOneWidget);
    // Girilen metin sheet'te hâlâ duruyor (kaybolmadı).
    expect(find.text('Vitamin D'), findsOneWidget);

    // Hiçbir öğe state'e eklenmedi (sessiz veri kaybı yok).
    final container = ProviderScope.containerOf(
      tester.element(find.byType(MedsManagementScreen)),
    );
    expect(container.read(medsManagementProvider).items, isEmpty);

    // SnackBar'ın varsayılan gösterim süresini (4sn) test bitmeden boşalt —
    // aksi halde bekleyen zamanlayıcı test sonunda uyarı üretebilir.
    await tester.pump(const Duration(seconds: 5));
  });
}
