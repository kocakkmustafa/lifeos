import 'package:lifeos/features/brain/brain_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/features/brain/brain_providers.dart';
import 'package:lifeos/features/brain/data/in_memory_brain_repository.dart';
import 'package:lifeos/features/brain/data/in_memory_semantic_index.dart';
import 'package:lifeos/features/brain/domain/semantic_index.dart';
import 'package:lifeos/features/brain/integrations/capture_services.dart';
import 'package:lifeos/features/brain/integrations/local_ai_service.dart';
import 'package:lifeos/features/brain/presentation/z_report_screen.dart';
import 'package:lifeos/core/services/premium_service.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/app/di/ai_gateway_providers.dart';

/// Premium-grant stub: Z-Raporu AI ingest is a Pro feature, so the flow tests
/// run as an entitled user.
class _PremiumAll extends PremiumService {
  const _PremiumAll();
  @override
  bool hasAccess(PremiumFeature feature) => true;
}

/// Konfigüre edilebilir sahte ses yakalama — `stop()` istenen yolu döndürür,
/// böylece transkripsiyon dalı (model varmış gibi) gerçek plugin/izin olmadan
/// test edilir.
class _FakeAudio implements AudioCaptureService {
  _FakeAudio({this.stopPath = '/tmp/a.m4a'});

  final String? stopPath;
  bool recording = false;

  @override
  Future<bool> isAvailable() async => true;
  @override
  Future<void> start() async => recording = true;
  @override
  Future<String?> stop() async {
    recording = false;
    return stopPath;
  }

  @override
  Future<bool> isRecording() async => recording;
}

/// Konfigüre edilebilir sahte foto yakalama — `takePhoto`/`pickFromGallery`
/// sabit bir yol döndürür (gerçek dosya gerektirmez; Image.file errorBuilder
/// ile zarif düşer).
class _FakePhoto implements PhotoCaptureService {
  static const String path = '/tmp/meal.jpg';

  @override
  Future<bool> isAvailable() async => true;
  @override
  Future<String?> takePhoto() async => path;
  @override
  Future<String?> pickFromGallery() async => path;
}

/// Model VARMIŞ gibi davranan sahte cihaz-içi AI:
///  * `transcribe` → sabit transkript ("2 litre su içtim"),
///  * `extractStructured` → tek `water` metriği,
///  * `embed` → sabit [1,0] (indeksleme dalı çalışır).
class _FakeAi implements LocalAiService {
  _FakeAi({this.transcript = '2 litre su içtim'});

  final String transcript;

  @override
  Future<bool> isAvailable() async => true;
  @override
  Future<AiModelInfo> activeModel() async => AiModelInfo.none;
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
  ) async => const {
    'metrics': [
      {
        'metricKind': 'water',
        'domain': 'health',
        'value': 2,
        'kind': 'increment',
        'unit': 'L',
      },
    ],
  };
  @override
  Future<String> transcribe(
    String audioPath, {
    String locale = 'tr-TR',
  }) async => transcript;
  @override
  Future<String> describeImage(String imagePath, String prompt) async => '';
}

/// Test yüzeyini uzun tutar → kısa Z-Rapor ekranı tek ekrana sığar, ListView
/// içindeki "Günü beyne işle" butonu ekran-dışı kalmaz (tap güvenli).
void _useTallView(WidgetTester tester) {
  tester.view.physicalSize = const Size(1000, 3000);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Widget _harness({
  required InMemoryBrainRepository repo,
  required SemanticIndex index,
  required LocalAiService ai,
  AudioCaptureService? audio,
  PhotoCaptureService? photo,
  Future<bool> Function()? openSettings,
}) {
  return ProviderScope(
    overrides: [
      brainRepositoryProvider.overrideWithValue(repo),
      semanticIndexProvider.overrideWithValue(index),
      localAiServiceProvider.overrideWithValue(ai),
      // Explicit local fixture; production AI requires separate gateway consent.
      brainServiceProvider.overrideWith(
        (ref) => BrainService(
          repo: ref.watch(brainRepositoryProvider),
          index: ref.watch(semanticIndexProvider),
          ai: ref.watch(localAiServiceProvider),
          checkCurrent: ref.watch(brainSessionProvider).checkCurrent,
        ),
      ),
      audioCaptureServiceProvider.overrideWithValue(audio ?? _FakeAudio()),
      photoCaptureServiceProvider.overrideWithValue(photo ?? _FakePhoto()),
      premiumServiceProvider.overrideWithValue(const _PremiumAll()),
      // This file tests the AI journey itself, so the provider is live
      // (entry gating by availability is covered in ai_availability_test).
      aiAvailableProvider.overrideWith((ref) async => true),
    ],
    child: MaterialApp(
      locale: const Locale('tr'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: ZReportScreen(openSettings: openSettings),
    ),
  );
}

// ── DEFTER L-029(b): fotoğraflar GERÇEKTEN analiz edilir ─────────────────
//
// Eskiden `_photoPaths` yalnız boşluk kontrolünde kullanılıyordu;
// `describeImage()`'ın kod tabanında 0 çağrısı vardı — ama arayüz "AI hazır
// olunca otomatik analiz edilir" diyordu. Kullanıcı fotoğraf çekiyor, girdi
// sayılıyor, veri uçuyordu.

/// describeImage çağrılarını kaydeden, açıklamayı transkripte katan sahte AI.
class _VisionAi implements LocalAiService {
  _VisionAi({this.description = 'Bir tabak mercimek çorbası ve 2 dilim ekmek'});

  final String description;
  final List<String> describedPaths = [];
  final List<String> extractedTexts = [];

  @override
  Future<bool> isAvailable() async => true;
  @override
  Future<AiModelInfo> activeModel() async => AiModelInfo.none;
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
  ) async {
    extractedTexts.add(prompt);
    return const {
      'metrics': [
        {
          'metricKind': 'water',
          'domain': 'health',
          'value': 1,
          'kind': 'increment',
          'unit': 'L',
        },
      ],
    };
  }

  @override
  Future<String> transcribe(
    String audioPath, {
    String locale = 'tr-TR',
  }) async => '';
  @override
  Future<String> describeImage(String imagePath, String prompt) async {
    describedPaths.add(imagePath);
    return description;
  }
}

/// Mikrofon izni reddedilmiş cihaz: `start()` throw etmeden no-op döner
/// (RecordAudioCaptureService sözleşmesi), izin yok → isAvailable false.
class _DeniedAudio implements AudioCaptureService {
  @override
  Future<bool> isAvailable() async => false;
  @override
  Future<void> start() async {}
  @override
  Future<String?> stop() async => null;
  @override
  Future<bool> isRecording() async => false;
}

void _micDeniedTests() {
  testWidgets('LIFE-UX-06: izin reddi → kayıt yok, ret mesajı + Ayarları aç', (
    tester,
  ) async {
    _useTallView(tester);
    var settingsOpened = 0;
    await tester.pumpWidget(
      _harness(
        repo: InMemoryBrainRepository(),
        index: InMemorySemanticIndex(),
        ai: _FakeAi(),
        audio: _DeniedAudio(),
        openSettings: () async {
          settingsOpened++;
          return true;
        },
      ),
    );
    await tester.pump();

    await tester.tap(find.widgetWithText(LifeButton, 'Kaydı başlat'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    // Kayıt durumu "kayıt yok": durdur düğmesi / kayıt göstergesi yok.
    expect(find.text('Kaydediliyor'), findsNothing);
    expect(find.widgetWithText(LifeButton, 'Kaydı durdur'), findsNothing);
    expect(find.widgetWithText(LifeButton, 'Kaydı başlat'), findsOneWidget);
    // Anlaşılır ret mesajı + ayarlar eylemi.
    expect(find.textContaining('Mikrofon izni reddedildi'), findsOneWidget);
    await tester.tap(find.widgetWithText(LifeButton, 'Ayarları aç'));
    await tester.pump();
    expect(settingsOpened, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'LIFE-UX-06: izin var ama kayıt başlamadı → genel hata, ayar yok',
    (tester) async {
      _useTallView(tester);
      await tester.pumpWidget(
        _harness(
          repo: InMemoryBrainRepository(),
          index: InMemorySemanticIndex(),
          ai: _FakeAi(),
          audio: _GrantedButSilentAudio(),
        ),
      );
      await tester.pump();

      await tester.tap(find.widgetWithText(LifeButton, 'Kaydı başlat'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.text('Kaydediliyor'), findsNothing);
      expect(find.textContaining('Mikrofon başlatılamadı'), findsOneWidget);
      expect(find.widgetWithText(LifeButton, 'Ayarları aç'), findsNothing);
    },
  );
}

class _GrantedButSilentAudio extends _DeniedAudio {
  @override
  Future<bool> isAvailable() async => true;
}

void _photoTests() {
  testWidgets(
    'fotoğraf → describeImage çağrılır, açıklama GÖRÜNÜR transkripte düşer, '
    'beyne ancak kullanıcı onaylayınca yazılır',
    (tester) async {
      _useTallView(tester);
      final ai = _VisionAi();
      await tester.pumpWidget(
        _harness(
          repo: InMemoryBrainRepository(),
          index: InMemorySemanticIndex(),
          ai: ai,
        ),
      );
      await tester.pump();

      await tester.tap(find.widgetWithText(LifeButton, 'Fotoğraf çek'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      // 1. basış: yalnız açıklama üretilir ve METNE eklenir — beyne YAZILMAZ.
      await tester.tap(find.widgetWithText(LifeButton, 'Günü beyne işle'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(ai.describedPaths, [_FakePhoto.path]);
      expect(
        find.text('Bir tabak mercimek çorbası ve 2 dilim ekmek'),
        findsOneWidget,
        reason: 'kullanıcı modelin ne gördüğünü GÖRMELİ ve düzeltebilmeli',
      );
      expect(
        ai.extractedTexts,
        isEmpty,
        reason: 'onaysız yazım yok — kullanıcı görmeden beyne gitmez',
      );

      // 2. basış: kullanıcı metni onayladı → şimdi işlenir.
      await tester.tap(find.widgetWithText(LifeButton, 'Günü beyne işle'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(ai.extractedTexts.single, contains('mercimek çorbası'));
      expect(
        ai.describedPaths.length,
        1,
        reason: 'ikinci basışta fotoğraf yeniden açıklanmaz',
      );
    },
  );

  testWidgets(
    'AI fotoğrafı açıklayamazsa kullanıcı UYARILIR (sessiz yutma yok)',
    (tester) async {
      _useTallView(tester);
      final ai = _VisionAi(description: '');
      await tester.pumpWidget(
        _harness(
          repo: InMemoryBrainRepository(),
          index: InMemorySemanticIndex(),
          ai: ai,
        ),
      );
      await tester.pump();

      await tester.tap(find.widgetWithText(LifeButton, 'Fotoğraf çek'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      await tester.tap(find.widgetWithText(LifeButton, 'Günü beyne işle'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.textContaining('analiz edilemedi'), findsOneWidget);
      expect(
        ai.extractedTexts,
        isEmpty,
        reason: 'açıklanamayan fotoğraftan uydurma çıkarım yapılmaz',
      );
    },
  );
}

void main() {
  _photoTests();
  _micDeniedTests();

  testWidgets('ekran exception\'sız render olur ve 3 bölüm görünür', (
    tester,
  ) async {
    _useTallView(tester);
    await tester.pumpWidget(
      _harness(
        repo: InMemoryBrainRepository(),
        index: InMemorySemanticIndex(),
        ai: _FakeAi(),
      ),
    );
    await tester.pump();

    // Başlık + üç bölüm etiketi render oldu.
    expect(find.text('Günü beyne işle'), findsWidgets);
    expect(find.text('🎙 SESLİ RAPOR'), findsOneWidget);
    expect(find.text('🍽 YEMEK FOTOĞRAFI'), findsOneWidget);
    expect(find.text('📝 GÜNÜ İŞLE'), findsOneWidget);

    // Kayıt başlat butonu + işle butonu var.
    expect(find.widgetWithText(LifeButton, 'Kaydı başlat'), findsOneWidget);
    expect(find.widgetWithText(LifeButton, 'Günü beyne işle'), findsOneWidget);

    // Disclaimer dipnotu daima var.
    expect(find.textContaining('teşhis/yatırım tavsiyesi'), findsOneWidget);
  });

  testWidgets('boş girdi + "Günü işle" → nazik bilgi, beyne dokunmaz', (
    tester,
  ) async {
    _useTallView(tester);
    final repo = InMemoryBrainRepository();
    final index = InMemorySemanticIndex();
    await tester.pumpWidget(_harness(repo: repo, index: index, ai: _FakeAi()));
    await tester.pump();

    await tester.tap(find.widgetWithText(LifeButton, 'Günü beyne işle'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    // Hiç girdi yok → nazik bilgi, hücre oluşmadı.
    expect(
      find.textContaining('önce gününü birkaç cümleyle anlat'),
      findsOneWidget,
    );
    expect(await repo.cellCount(), 0);
  });

  testWidgets(
    'elle yazılan transkript + "Günü işle" → ingestZReport çağrılır, sonuç gösterilir',
    (tester) async {
      _useTallView(tester);
      final repo = InMemoryBrainRepository();
      final index = InMemorySemanticIndex();
      await tester.pumpWidget(
        _harness(repo: repo, index: index, ai: _FakeAi()),
      );
      await tester.pump();

      // Transkripti elle yaz (model olmadan da yazılabilir akışı).
      await tester.enterText(find.byType(TextField), 'bugün 2 litre su içtim');
      await tester.pump();

      await tester.tap(find.widgetWithText(LifeButton, 'Günü beyne işle'));
      await tester.pump(); // setState: _ingesting = true
      await tester.pump(
        const Duration(milliseconds: 50),
      ); // ingest future çözülür

      // First action only previews normalized measurements; save is explicit.
      expect(await repo.cellCount(), 0);
      expect(await index.size(), 0);
      expect(find.text('Kaydetmeden önce kontrol et'), findsOneWidget);
      await tester.tap(
        find.widgetWithText(LifeButton, 'Seçili ölçümleri kaydet'),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      final cells = await repo.queryCells();
      expect(cells, isNotEmpty);
      expect(cells.any((c) => c.kind == 'water'), isTrue);

      // Sonuç UI'da görünür: "N ölçüm beyne işlendi" + metrik satırı + indeks dolu.
      expect(find.textContaining('ölçüm beyne işlendi'), findsOneWidget);
      expect(cells.single.data['value'], 2000);
      expect(await index.size(), greaterThan(0));
    },
  );

  testWidgets('kayıt başlat → durdur: transkript alanına düşer (transcribe)', (
    tester,
  ) async {
    _useTallView(tester);
    await tester.pumpWidget(
      _harness(
        repo: InMemoryBrainRepository(),
        index: InMemorySemanticIndex(),
        ai: _FakeAi(transcript: '2 litre su içtim'),
        audio: _FakeAudio(stopPath: '/tmp/a.m4a'),
      ),
    );
    await tester.pump();

    // Başlat → kayıt göstergesi belirir.
    await tester.tap(find.widgetWithText(LifeButton, 'Kaydı başlat'));
    await tester.pump();
    expect(find.text('Kaydediliyor'), findsOneWidget);
    expect(find.widgetWithText(LifeButton, 'Kaydı durdur'), findsOneWidget);

    // Durdur → transcribe future çözülür → metin TextField'a düşer.
    await tester.tap(find.widgetWithText(LifeButton, 'Kaydı durdur'));
    await tester.pump(); // setState: _transcribing = true
    await tester.pump(const Duration(milliseconds: 50)); // transcribe çözülür

    expect(find.text('2 litre su içtim'), findsOneWidget);
  });
}
