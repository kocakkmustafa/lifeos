import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/features/brain/brain_persistence.dart';
import 'package:lifeos/features/brain/brain_providers.dart';
import 'package:lifeos/features/brain/data/in_memory_brain_repository.dart';
import 'package:lifeos/features/brain/data/in_memory_semantic_index.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/brain/domain/semantic_index.dart';
import 'package:lifeos/features/brain/integrations/local_ai_service.dart';
import 'package:lifeos/features/brain/presentation/brain_setup_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/atoms.dart';

/// AI'sız (model yok) stub — `embed` boş döner → indexAndLink güvenli no-op.
/// Tohumlama deterministik akışının (upsert) AI olmadan da çalıştığını doğrular.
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

/// Test yüzeyini uzun tutar → uzun kurulum formu tek ekrana sığar, ListView
/// içindeki "Beynimi oluştur" butonu ekran-dışı kalmaz (tap güvenli).
void _useTallView(WidgetTester tester) {
  tester.view.physicalSize = const Size(1000, 4000);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Widget _harness({
  required InMemoryBrainRepository repo,
  required SemanticIndex index,
  required LocalAiService ai,
}) {
  // Gerçek GoRouter: ekran tohumlama sonrası `/today`'e gider; bu rota
  // GoRouter.of(context).go(...) çağrısının güvenli çözülmesi için gerekir.
  final router = GoRouter(
    initialLocation: '/brain/setup',
    routes: [
      GoRoute(
        path: '/brain/setup',
        builder: (_, _) => const BrainSetupScreen(),
      ),
      GoRoute(
        path: '/today',
        builder: (_, _) =>
            const Scaffold(body: Center(child: Text('TODAY_STUB'))),
      ),
    ],
  );
  return ProviderScope(
    overrides: [
      brainRepositoryProvider.overrideWithValue(repo),
      semanticIndexProvider.overrideWithValue(index),
      localAiServiceProvider.overrideWithValue(ai),
      // L-027: normal (şifreli kalıcı) oturum; düşüş kipinde kurulum ekranı
      // başarı yerine uyarı gösterir (brain_storage_honesty_test.dart).
      brainStorageModeProvider.overrideWithValue(BrainStorageMode.encrypted),
    ],
    child: MaterialApp.router(
      routerConfig: router,
      locale: const Locale('tr'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
    ),
  );
}

void main() {
  testWidgets('ekran exception\'sız render olur ve tüm bölümler görünür', (
    tester,
  ) async {
    _useTallView(tester);
    await tester.pumpWidget(
      _harness(
        repo: InMemoryBrainRepository(),
        index: InMemorySemanticIndex(),
        ai: _StubAi(),
      ),
    );
    await tester.pump();

    // Başlık + üst açıklama (cihazda kalır / gizlilik vurgusu).
    expect(find.text('Beynini tohumla'), findsOneWidget);
    expect(find.textContaining('CİHAZINDA kalır'), findsOneWidget);
    // Local AI availability is conditional; optional network use is disclosed.
    // privacyHook3 since 04d1947b: optional online AI needs per-request consent.
    expect(
      find.textContaining('İsteğe bağlı online AI için bağlantı'),
      findsOneWidget,
    );
    expect(find.textContaining('internete hiç çıkmadan'), findsNothing);

    // Tüm bölüm etiketleri.
    expect(find.text('🩺 SAĞLIK PROFİLİ'), findsOneWidget);
    expect(find.text('🪞 ŞU ANKİ BEN'), findsOneWidget);
    expect(find.text('✨ HAYALİMDEKİ BEN'), findsOneWidget);
    expect(find.text('🎯 HEDEFLER'), findsOneWidget);

    // Sağlık alt-bölümlerinin 4 etiketi.
    expect(find.text('Hastalıklar'), findsOneWidget);
    expect(find.text('Alerjiler'), findsOneWidget);
    expect(find.text('İlaçlar'), findsOneWidget);
    expect(find.text('Takviyeler'), findsOneWidget);

    // Aksiyon butonları.
    expect(find.widgetWithText(LifeButton, 'Beynimi oluştur'), findsOneWidget);
    expect(find.widgetWithText(LifeButton, 'Şimdilik geç'), findsOneWidget);

    // Disclaimer dipnotu daima var.
    expect(find.textContaining('teşhis/yatırım tavsiyesi'), findsOneWidget);
  });

  testWidgets(
    'bilgi yokken "Beynimi oluştur" → uyarı, beyne dokunmaz (cellCount 0)',
    (tester) async {
      _useTallView(tester);
      final repo = InMemoryBrainRepository();
      await tester.pumpWidget(
        _harness(repo: repo, index: InMemorySemanticIndex(), ai: _StubAi()),
      );
      await tester.pump();

      await tester.tap(find.widgetWithText(LifeButton, 'Beynimi oluştur'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      // Hiç bilgi yok → nazik uyarı, hücre oluşmadı.
      expect(find.textContaining('en az bir bilgi ekle'), findsOneWidget);
      expect(await repo.cellCount(), 0);
    },
  );

  testWidgets('hastalık + hedef ekle + şu-anki-ben yaz → "Beynimi oluştur" → '
      'beyinde disease + stated_goal + current_self hücreleri oluşur', (
    tester,
  ) async {
    _useTallView(tester);
    final repo = InMemoryBrainRepository();
    final index = InMemorySemanticIndex();
    await tester.pumpWidget(_harness(repo: repo, index: index, ai: _StubAi()));
    await tester.pump();

    // 1) Bir hastalık ekle (Hastalıklar bölümünün TextField'ı → "Ekle").
    final diseaseField = find.ancestor(
      of: find.text('Hastalıklar'),
      matching: find.byType(Column),
    );
    final diseaseInput = find.descendant(
      of: diseaseField.first,
      matching: find.byType(TextField),
    );
    await tester.enterText(diseaseInput.first, 'Tip 2 diyabet');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();
    // Chip belirdi.
    expect(find.text('Tip 2 diyabet'), findsOneWidget);

    // 2) Bir hedef ekle (Hedeflerin bölümü).
    final goalField = find.ancestor(
      of: find.text('Hedeflerin'),
      matching: find.byType(Column),
    );
    final goalInput = find.descendant(
      of: goalField.first,
      matching: find.byType(TextField),
    );
    await tester.enterText(goalInput.first, 'Maraton koşmak');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();
    expect(find.text('Maraton koşmak'), findsOneWidget);

    // 3) "Şu anki ben" çok-satırlı alanına yaz.
    final currentSelfField = find.ancestor(
      of: find.text('🪞 ŞU ANKİ BEN'),
      matching: find.byType(ListView),
    );
    // Çok-satırlı alanları minLines: 3 ile bul (TagSection'lardan ayrışır).
    final multiline = find.byWidgetPredicate(
      (w) => w is TextField && w.minLines == 3,
    );
    expect(multiline, findsWidgets); // şu-anki + hayalimdeki = 2 alan
    await tester.enterText(multiline.first, 'Yorgun ama umutlu biriyim');
    await tester.pump();
    // currentSelfField yalnızca alanın varlığını güvenceler.
    expect(currentSelfField, findsOneWidget);

    // 4) Beynimi oluştur.
    await tester.tap(find.widgetWithText(LifeButton, 'Beynimi oluştur'));
    await tester.pump(); // setState: _seeding = true
    await tester.pump(const Duration(milliseconds: 50)); // seed döngüsü çözülür

    // Beyinde beklenen hücreler oluştu (seedFromOnboarding → upsertCell).
    expect(await repo.cellCount(), greaterThan(0));

    final cells = await repo.queryCells();
    expect(
      cells.any((c) => c.kind == 'disease' && c.label == 'Tip 2 diyabet'),
      isTrue,
    );
    expect(
      cells.any((c) => c.kind == 'stated_goal' && c.label == 'Maraton koşmak'),
      isTrue,
    );
    expect(
      cells.any(
        (c) =>
            c.kind == 'current_self' && c.label == 'Yorgun ama umutlu biriyim',
      ),
      isTrue,
    );

    // Aile/provenance doğrulaması: hepsi userStated.
    final disease = cells.firstWhere((c) => c.kind == 'disease');
    expect(disease.family, CellFamily.entity);
    expect(disease.provenance, Provenance.userStated);
    final goal = cells.firstWhere((c) => c.kind == 'stated_goal');
    expect(goal.family, CellFamily.goal);

    // Başarı durumu UI'da görünür.
    expect(find.textContaining('Beynin'), findsWidgets);
    expect(find.text('BEYİN · KURULDU'), findsOneWidget);

    // 700ms gecikme sonrası `/today`'e yönlendirir → bekleyen timer'ı boşalt.
    await tester.pump(const Duration(milliseconds: 750));
    await tester.pumpAndSettle();
    expect(find.text('TODAY_STUB'), findsOneWidget);
  });

  testWidgets('eklenen etiket × ile kaldırılır', (tester) async {
    _useTallView(tester);
    await tester.pumpWidget(
      _harness(
        repo: InMemoryBrainRepository(),
        index: InMemorySemanticIndex(),
        ai: _StubAi(),
      ),
    );
    await tester.pump();

    final allergyField = find.ancestor(
      of: find.text('Alerjiler'),
      matching: find.byType(Column),
    );
    final allergyInput = find.descendant(
      of: allergyField.first,
      matching: find.byType(TextField),
    );
    await tester.enterText(allergyInput.first, 'Fıstık');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();
    expect(find.text('Fıstık'), findsOneWidget);

    // Chip'e dokun → kaldırılır.
    await tester.tap(find.text('Fıstık'));
    await tester.pump();
    expect(find.text('Fıstık'), findsNothing);
  });
}
