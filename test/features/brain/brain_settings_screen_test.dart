import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/features/brain/brain_persistence.dart';
import 'package:lifeos/features/brain/brain_providers.dart';
import 'package:lifeos/features/brain/data/in_memory_brain_repository.dart';
import 'package:lifeos/features/brain/data/brain_store.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/brain/integrations/local_ai_service.dart';
import 'package:lifeos/features/brain/presentation/brain_settings_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/atoms.dart';

/// Model YOK stub — `isAvailable` false + `activeModel` none. Ekranın
/// "AI beyni henüz indirilmedi" dalını test etmeyi sağlar.
class _StubAi implements LocalAiService {
  @override
  Future<bool> isAvailable() async => false;
  @override
  Future<AiModelInfo> activeModel() async => AiModelInfo.none;
  @override
  Future<String> generate(
    String prompt, {
    int maxTokens = 1024,
    double temperature = 0.7,
  }) async => '';
  @override
  Future<List<double>> embed(String text) async => const [];
  @override
  Future<Map<String, Object?>> extractStructured(
    String prompt,
    Map<String, Object?> jsonSchema,
  ) async => const {};
  @override
  Future<String> transcribe(
    String audioPath, {
    String locale = 'tr-TR',
  }) async => '';
  @override
  Future<String> describeImage(String imagePath, String prompt) async => '';
}

/// Model VARMIŞ gibi davranan sahte AI — indirilmiş + yüklü + standart katman +
/// yeteneklerle. Ekranın "model var" durum dalını (tier/yetenek) test eder.
class _FakeReadyAi implements LocalAiService {
  @override
  Future<bool> isAvailable() async => true;
  @override
  Future<AiModelInfo> activeModel() async => const AiModelInfo(
    modelId: 'gemma-4-e2b',
    tier: AiTier.standard,
    downloaded: true,
    loaded: true,
    capabilities: {AiCapability.generate, AiCapability.embed},
  );
  @override
  Future<String> generate(
    String prompt, {
    int maxTokens = 1024,
    double temperature = 0.7,
  }) async => '';
  @override
  Future<List<double>> embed(String text) async => const [1.0, 0.0];
  @override
  Future<Map<String, Object?>> extractStructured(
    String prompt,
    Map<String, Object?> jsonSchema,
  ) async => const {};
  @override
  Future<String> transcribe(
    String audioPath, {
    String locale = 'tr-TR',
  }) async => '';
  @override
  Future<String> describeImage(String imagePath, String prompt) async => '';
}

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

Widget _harness({
  required InMemoryBrainRepository repo,
  required LocalAiService ai,
}) {
  return ProviderScope(
    overrides: [
      brainStoreProvider.overrideWithValue(BrainStore.memory(repository: repo)),
      localAiServiceProvider.overrideWithValue(ai),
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
  testWidgets(
    'ekran render olur: gizlilik kartı + bölümler + hücre sayısı görünür',
    (tester) async {
      _useTallView(tester);
      final repo = await _populatedRepo(count: 3);
      await tester.pumpWidget(_harness(repo: repo, ai: _StubAi()));
      // FutureProvider'lar (model durumu + hücre sayısı) çözülür.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      // Başlık + bölüm etiketleri.
      expect(find.text('Beyin Ayarları'), findsWidgets); // top bar + başlık
      expect(find.text('🔒 GİZLİLİK'), findsOneWidget);
      expect(find.text('🧩 AI MODEL DURUMU'), findsOneWidget);
      expect(find.text('📊 BEYİN İSTATİSTİĞİ'), findsOneWidget);
      expect(find.text('🗑 BEYNİ SIFIRLA'), findsOneWidget);

      // Local records do not imply that every optional operation is offline.
      expect(
        find.textContaining('Beyin kayıtları bu cihazda tutulur'),
        findsOneWidget,
      );
      expect(
        find.textContaining('isteğe bağlı veri kaynakları ağ bağlantısı'),
        findsOneWidget,
      );
      expect(find.textContaining('%100 cihazında'), findsNothing);
      expect(find.textContaining('Hiçbir kişisel veri'), findsNothing);

      // Hücre sayısı insan-okur biçimde görünür.
      expect(find.textContaining('3 bilgi hücresi'), findsOneWidget);

      // Aksiyon butonları.
      expect(
        find.widgetWithText(LifeButton, 'Beyin AI\'sını indir'),
        findsOneWidget,
      );
      expect(find.widgetWithText(LifeButton, 'Beyni sıfırla'), findsOneWidget);

      // Disclaimer dipnotu daima var.
      expect(
        find.textContaining('teşhis veya yatırım tavsiyesi değildir'),
        findsOneWidget,
      );
    },
  );

  testWidgets('model yok (stub): "AI beyni henüz indirilmedi" gösterir', (
    tester,
  ) async {
    _useTallView(tester);
    final repo = await _populatedRepo(count: 2);
    await tester.pumpWidget(_harness(repo: repo, ai: _StubAi()));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    // Stub → isAvailable false + tier none → "henüz indirilmedi" dalı.
    expect(find.textContaining('AI beyni henüz indirilmedi'), findsOneWidget);
    // Model var dalının satırları GÖRÜNMEZ.
    expect(find.text('gemma-4-e2b'), findsNothing);
  });

  testWidgets('model var (fake): tier + yetenek rozetleri gösterir', (
    tester,
  ) async {
    _useTallView(tester);
    final repo = await _populatedRepo(count: 1);
    await tester.pumpWidget(_harness(repo: repo, ai: _FakeReadyAi()));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    // Model satırları + tier + durum.
    expect(find.text('gemma-4-e2b'), findsOneWidget);
    expect(find.textContaining('Standart'), findsOneWidget);
    expect(find.text('Yüklü'), findsOneWidget);
    // Yetenek rozetleri.
    expect(find.text('Metin üretimi'), findsOneWidget);
    expect(find.text('Anlamsal arama'), findsOneWidget);
    // "henüz indirilmedi" GÖRÜNMEZ.
    expect(find.textContaining('henüz indirilmedi'), findsNothing);
  });

  testWidgets(
    '"Beyin AI\'sını indir" → 4.2.3(ii) onay dialogu → onayla → GERÇEK indirme tetiklenir',
    (tester) async {
      _useTallView(tester);
      final repo = await _populatedRepo(count: 1);
      await tester.pumpWidget(_harness(repo: repo, ai: _StubAi()));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      await tester.tap(find.widgetWithText(LifeButton, 'Beyin AI\'sını indir'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      // Apple 4.2.3(ii): indirme başlamadan ÖNCE boyut + Wi-Fi uyarılı onay.
      expect(find.text('AI modeli indirilsin mi?'), findsOneWidget);
      expect(find.textContaining('2,4 GB'), findsOneWidget);

      // Onayla → gerçek indirme/yükleme yolu tetiklenir → "indiriliyor"
      // snackbar'ı. (Stub AI olduğundan akış sonunda güvenli başarısızlık
      // döner, ama tetiklenen yol GERÇEK.)
      await tester.tap(find.widgetWithText(ElevatedButton, 'İndir'));
      await tester.pump(); // dialog kapanır
      await tester.pump(); // snackbar belirir

      expect(find.textContaining('indiriliyor'), findsOneWidget);

      // Async akış otursun (stub isAvailable=false çözülür) → patlama yok.
      await tester.pump(const Duration(milliseconds: 50));
    },
  );

  testWidgets('"Beyin AI\'sını indir" → İptal → indirme tetiklenmez', (
    tester,
  ) async {
    _useTallView(tester);
    final repo = await _populatedRepo(count: 1);
    await tester.pumpWidget(_harness(repo: repo, ai: _StubAi()));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    await tester.tap(find.widgetWithText(LifeButton, 'Beyin AI\'sını indir'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    await tester.tap(find.widgetWithText(TextButton, 'İptal'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    // Onay verilmedi → indirme yolu hiç tetiklenmedi (snackbar yok).
    expect(find.textContaining('indiriliyor'), findsNothing);
  });

  testWidgets(
    'beyni sıfırla → onayla → tüm hücreler silinir (cellCount 0) + geri bildirim',
    (tester) async {
      _useTallView(tester);
      final repo = await _populatedRepo(count: 4);
      expect(await repo.cellCount(), 4);

      await tester.pumpWidget(_harness(repo: repo, ai: _StubAi()));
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

      // Geri bildirim snackbar'ı.
      expect(find.text('Beynin sıfırlandı.'), findsOneWidget);
    },
  );

  testWidgets('beyni sıfırla → İptal → hücreler korunur (cellCount değişmez)', (
    tester,
  ) async {
    _useTallView(tester);
    final repo = await _populatedRepo(count: 3);

    await tester.pumpWidget(_harness(repo: repo, ai: _StubAi()));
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
    await tester.pumpWidget(_harness(repo: repo, ai: _StubAi()));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.textContaining('henüz bilgi hücresi yok'), findsOneWidget);
  });
}
