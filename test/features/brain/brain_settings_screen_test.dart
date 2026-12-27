import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/features/brain/story_day_cells.dart';
import 'package:lifeos/features/brain/brain_persistence.dart';
import 'package:lifeos/features/brain/brain_providers.dart';
import 'package:lifeos/features/brain/data/in_memory_brain_repository.dart';
import 'package:lifeos/features/brain/data/brain_store.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/brain/presentation/brain_settings_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Test yüzeyini uzun tutar → uzun ayar listesi tek ekrana sığar, ListView
/// içindeki "Beyni sıfırla" butonu ekran-dışı kalmaz (tap güvenli).
void _useTallView(WidgetTester tester) {
  tester.view.physicalSize = const Size(1000, 4000);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

/// Birkaç bilgi hücresiyle dolu in-memory repo üretir → hücre sayısı testlenir.
Future<InMemoryBrainRepository> _populatedRepo({int count = 3}) async {
  final repo = InMemoryBrainRepository();
  final at = DateTime(2026, 5, 1, 9);
  for (var i = 0; i < count; i++) {
    await repo.upsertCell(
      Cell(
        id: 'cell-$i',
        family: CellFamily.measurement,
        domain: LifeDomain.health,
        kind: 'water',
        label: 'su',
        occurredAt: at,
        recordedAt: at,
        provenance: Provenance.userStated,
        data: const {'value': 2.0},
      ),
    );
  }
  return repo;
}

Widget _harness({required InMemoryBrainRepository repo}) {
  return ProviderScope(
    overrides: [
      brainStoreProvider.overrideWithValue(BrainStore.memory(repository: repo)),
      // L-027: bu testler NORMAL (şifreli kalıcı) oturumu kurgular; depolama
      // kipi artık iddianın koşuludur (düşüş kipi ayrı dosyada sınanır:
      // brain_storage_honesty_test.dart).
      brainStorageModeProvider.overrideWithValue(BrainStorageMode.encrypted),
    ],
    child: const MaterialApp(
      locale: Locale('tr'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: BrainSettingsScreen(),
    ),
  );
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets(
    'ekran render olur: gizlilik kartı + bölümler + hücre sayısı görünür',
    (tester) async {
      _useTallView(tester);
      final repo = await _populatedRepo(count: 3);
      await tester.pumpWidget(_harness(repo: repo));
      // FutureProvider'lar (model durumu + hücre sayısı) çözülür.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      // Başlık + bölüm etiketleri.
      expect(find.text('Beyin Ayarları'), findsWidgets); // top bar + başlık
      expect(find.text('🔒 GİZLİLİK'), findsOneWidget);
      expect(find.text('ÇEVRİMİÇİ AI'), findsOneWidget);
      expect(find.text('📊 BEYİN İSTATİSTİĞİ'), findsOneWidget);
      expect(find.text('🗑 BEYNİ SIFIRLA'), findsOneWidget);

      // Local records do not imply that every optional operation is offline.
      expect(
        find.textContaining('Beyin kayıtları bu cihazda tutulur'),
        findsOneWidget,
      );
      expect(
        find.textContaining(
          'İsteğe bağlı çevrimiçi AI yalnız her istekte onayladığın metni',
        ),
        findsOneWidget,
      );
      expect(find.textContaining('%100 cihazında'), findsNothing);
      expect(find.textContaining('Hiçbir kişisel veri'), findsNothing);

      // Hücre sayısı insan-okur biçimde görünür.
      expect(find.textContaining('3 bilgi hücresi'), findsOneWidget);

      // Aksiyon butonları.
      expect(
        find.widgetWithText(LifeButton, 'Beyin AI\'sını indir'),
        findsNothing,
      );
      expect(find.widgetWithText(LifeButton, 'Beyni sıfırla'), findsOneWidget);

      // Disclaimer dipnotu daima var.
      expect(
        find.textContaining('teşhis veya yatırım tavsiyesi değildir'),
        findsOneWidget,
      );
    },
  );

  testWidgets('online AI açıklaması: limitler sunucuda, model rozeti yok', (
    tester,
  ) async {
    _useTallView(tester);
    final repo = await _populatedRepo(count: 2);
    await tester.pumpWidget(_harness(repo: repo));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('ÇEVRİMİÇİ AI'), findsOneWidget);
    expect(
      find.textContaining(
        'Günlük limitler ve kullanılabilirlik sunucuda belirlenir',
      ),
      findsOneWidget,
    );
    expect(
      find.textContaining('Manuel kayıt AI olmadan çalışır'),
      findsOneWidget,
    );
    // Telefonda model yok (LIFE-093): eski model/rozet satırları GÖRÜNMEZ.
    expect(find.text('gemma-4-e2b'), findsNothing);
    expect(find.text('Yüklü'), findsNothing);
  });

  testWidgets(
    'beyni sıfırla → onayla → tüm hücreler silinir (cellCount 0) + geri bildirim',
    (tester) async {
      _useTallView(tester);
      final repo = await _populatedRepo(count: 4);
      expect(await repo.cellCount(), 4);

      await tester.pumpWidget(_harness(repo: repo));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      // Sıfırla butonuna bas → onay dialog'u açılır.
      await tester.tap(find.widgetWithText(LifeButton, 'Beyni sıfırla'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      // Dialog görünür (başlık + geri-alınamaz uyarısı).
      expect(find.text('Beyni sıfırla'), findsWidgets);
      expect(find.textContaining('geri alınamaz'), findsOneWidget);

      // Dialog'daki onay butonuna (ElevatedButton) bas.
      await tester.tap(find.byType(ElevatedButton));
      await tester.pump(); // dialog kapanır + _resetting = true
      await tester.pump(
        const Duration(milliseconds: 50),
      ); // silme döngüsü çözülür

      // Beyin sıfırlandı.
      expect(await repo.cellCount(), 0);
      // L2-100: what stories said before the reset is not learned again.
      expect(
        StoryShareReset.of(await SharedPreferences.getInstance()),
        isNotNull,
      );

      // Geri bildirim snackbar'ı.
      expect(find.text('Beynin sıfırlandı.'), findsOneWidget);
    },
  );

  testWidgets('beyni sıfırla → İptal → hücreler korunur (cellCount değişmez)', (
    tester,
  ) async {
    _useTallView(tester);
    final repo = await _populatedRepo(count: 3);

    await tester.pumpWidget(_harness(repo: repo));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    await tester.tap(find.widgetWithText(LifeButton, 'Beyni sıfırla'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    // İptal'e bas → hiçbir şey silinmez.
    await tester.tap(find.widgetWithText(TextButton, 'İptal'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(await repo.cellCount(), 3);
  });

  testWidgets('boş beyin → "henüz bilgi hücresi yok" bilgi kartı görünür', (
    tester,
  ) async {
    _useTallView(tester);
    final repo = InMemoryBrainRepository();
    await tester.pumpWidget(_harness(repo: repo));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.textContaining('henüz bilgi hücresi yok'), findsOneWidget);
  });
}
