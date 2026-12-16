// DEFTER L-027 sözleşmesi: "şifreli" iddiası KANITA bağlıdır.
//
// Şifreli beyin DB'si açılamazsa factory sessizce bellek-içi DB'ye düşüyor
// (uygulama açılsın diye bilinçli tasarım) ama Beyin Ayarları KOŞULSUZ
// "%100 cihazında, şifreli (sqlite3mc)" diyordu ve kurulum ekranı her durumda
// "X hücre oluşturuldu" başarı mesajı veriyordu. Kullanıcı, o oturumda
// yazdığı hiçbir şeyin kalıcı olmadığını öğrenemiyordu. İki bağımsız ajan
// aynı bulguyu çıkardı.
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/features/brain/brain_persistence.dart';
import 'package:lifeos/features/brain/data/brain_database.dart';
import 'package:lifeos/features/brain/presentation/brain_settings_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';

Widget _harness({required BrainStorageMode mode}) => ProviderScope(
  overrides: [brainStorageModeProvider.overrideWithValue(mode)],
  child: const MaterialApp(
    locale: Locale('tr'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: BrainSettingsScreen(),
  ),
);

void main() {
  late AppLocalizations l10n;

  setUpAll(() async {
    l10n = await AppLocalizations.delegate.load(const Locale('tr'));
  });

  test('varsayılan durum KANITSIZ kabul edilir (şifreli DEĞİL)', () {
    final c = ProviderContainer();
    addTearDown(c.dispose);
    // Boot override'ı gelmediyse beyin in-memory varsayılanlarla çalışır —
    // bu yüzden varsayılan iddia "kalıcı değil" olmalı; iddia yalnız
    // kanıtlandığında yükselir.
    expect(c.read(brainStorageModeProvider), BrainStorageMode.inMemoryFallback);
  });

  test('persistentBrainOverrides gerçek açılış kipini taşır', () {
    final db = BrainDatabase(NativeDatabase.memory());
    addTearDown(db.close);

    // Varsayılan KANITSIZ taraftır: kip açıkça geçilmedikçe "şifreli"
    // iddiası kurulmaz (denetim bulgusu).
    final implicit = ProviderContainer(overrides: persistentBrainOverrides(db));
    addTearDown(implicit.dispose);
    expect(
      implicit.read(brainStorageModeProvider),
      BrainStorageMode.inMemoryFallback,
    );

    final ok = ProviderContainer(
      overrides: persistentBrainOverrides(db, mode: BrainStorageMode.encrypted),
    );
    addTearDown(ok.dispose);
    expect(ok.read(brainStorageModeProvider), BrainStorageMode.encrypted);

    final degraded = ProviderContainer(
      overrides: persistentBrainOverrides(
        db,
        mode: BrainStorageMode.inMemoryFallback,
      ),
    );
    addTearDown(degraded.dispose);
    expect(
      degraded.read(brainStorageModeProvider),
      BrainStorageMode.inMemoryFallback,
    );
  });

  testWidgets('şifreli açılışta gizlilik iddiası kurulur', (tester) async {
    await tester.pumpWidget(_harness(mode: BrainStorageMode.encrypted));
    await tester.pump();

    expect(find.text(l10n.brainSettingsPrivacyCard), findsOneWidget);
    expect(find.text(l10n.brainStorageFallbackWarning), findsNothing);
  });

  testWidgets('bellek-içi düşüşte "şifreli" DENMEZ, uyarı gösterilir', (
    tester,
  ) async {
    await tester.pumpWidget(_harness(mode: BrainStorageMode.inMemoryFallback));
    await tester.pump();

    expect(
      find.text(l10n.brainSettingsPrivacyCard),
      findsNothing,
      reason: 'kanıtlanmamış şifreleme iddiası kurulamaz',
    );
    expect(find.text(l10n.brainStorageFallbackWarning), findsOneWidget);
  });
}
