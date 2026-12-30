import 'dart:async';
import 'dart:io';

import 'package:lifeos/features/brain/brain_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:lifeos/application/providers/clock_provider.dart';
import 'package:lifeos/domain/core/clock.dart';
import 'package:lifeos/domain/consent/data_destinations.dart';
import 'package:lifeos/shared/widgets/data_destination_text.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

import 'package:lifeos/features/brain/brain_providers.dart';
import 'package:lifeos/features/brain/data/in_memory_brain_repository.dart';
import 'package:lifeos/features/brain/data/in_memory_semantic_index.dart';
import 'package:lifeos/features/brain/domain/semantic_index.dart';
import 'package:lifeos/features/brain/integrations/brain_embedder.dart';
import 'package:lifeos/features/brain/integrations/capture_services.dart';
import 'package:lifeos/features/brain/presentation/z_report_screen.dart';
import 'package:lifeos/features/z_raporu/domain/services/voice_recording_service.dart';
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

class _MovingClock implements Clock {
  _MovingClock(this.at);
  DateTime at;
  @override
  DateTime now() => at;
}

/// Konfigüre edilebilir sahte ses yakalama — gerçek plugin/izin olmadan kayıt
/// başlat/durdur akışı test edilir. (Dosya yolu artık hiçbir modele gitmez;
/// transkript yalnız platform konuşma tanımadan gelir.)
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

/// Sahte platform konuşma tanıma: kayıtla paralel dinler; `stopListening`
/// ayarlanan metni döndürür. Gerçek `speech_to_text` plugin'i çağrılmaz.
class _FakeSpeech extends Fake implements VoiceRecordingService {
  _FakeSpeech({this.stopText = ''});

  final String stopText;
  final localeIds = <String>[];
  int initializeCalls = 0;
  int stopCalls = 0;

  @override
  Future<bool> initialize() async {
    initializeCalls++;
    return true;
  }

  @override
  Future<SpeechListenResult> startListening({required String localeId}) async {
    localeIds.add(localeId);
    return SpeechListenResult.requested;
  }

  @override
  Future<String> stopListening() async {
    stopCalls++;
    return stopText;
  }

  @override
  Future<void> dispose() async {}
}

/// Gömme sahte uygulaması: sabit [1,0] → indeksleme dalı çalışır.
class _FakeEmbedder implements BrainEmbedder {
  const _FakeEmbedder();
  @override
  Future<List<double>> embed(
    String text, {
    EmbeddingPurpose purpose = EmbeddingPurpose.document,
  }) async => const [1.0, 0.0];
}

/// Sahte çıkarıcı: her transkripte tek `water` metriği döndürür ve aldığı
/// transkriptleri kaydeder (gateway yokken `BrainService.extractor` yolu).
class _Extractor {
  final List<String> calls = [];

  Future<Map<String, Object?>> call(String transcript) async {
    calls.add(transcript);
    return const {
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
  }
}

/// "olmadı" çıkarıcısı: değersiz `absent: true` metrik döndürür.
class _AbsentExtractor extends _Extractor {
  @override
  Future<Map<String, Object?>> call(String transcript) async {
    calls.add(transcript);
    return const {
      'metrics': [
        {'metricKind': 'caffeine', 'domain': 'health', 'absent': true},
      ],
    };
  }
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
  required _Extractor extractor,
  AudioCaptureService? audio,
  PhotoCaptureService? photo,
  VoiceRecordingService? speech,
  Future<bool> Function()? openSettings,
  Clock? clock,
}) {
  return ProviderScope(
    overrides: [
      if (clock != null) clockProvider.overrideWithValue(clock),
      brainRepositoryProvider.overrideWithValue(repo),
      semanticIndexProvider.overrideWithValue(index),
      // Explicit local fixture; production AI requires separate gateway consent.
      brainServiceProvider.overrideWith(
        (ref) => BrainService(
          repo: ref.watch(brainRepositoryProvider),
          index: ref.watch(semanticIndexProvider),
          embedder: const _FakeEmbedder(),
          extractor: extractor.call,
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
      home: ZReportScreen(
        // Platform STT HER ZAMAN başlatılır; gerçek plugin yerine sahte.
        createVoiceRecordingService: () => speech ?? _FakeSpeech(),
        openSettings: openSettings,
      ),
    ),
  );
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

class _CachePath extends PathProviderPlatform {
  _CachePath(this.cache);
  final Directory cache;
  @override
  Future<String?> getTemporaryPath() async => cache.path;
}

class _FilePhoto extends _FakePhoto {
  _FilePhoto(this.file);
  final File file;
  @override
  Future<String?> pickFromGallery() async => file.path;
}

class _HeldPhoto extends _FakePhoto {
  _HeldPhoto(this.picked);
  final Completer<String?> picked;
  @override
  Future<String?> pickFromGallery() => picked.future;
}

void _temporaryFileTests() {
  testWidgets('L2-021: ekran seçici açıkken kapanırsa fotoğraf kopyası yine '
      'silinir', (tester) async {
    _useTallView(tester);
    final previous = PathProviderPlatform.instance;
    final cache = Directory.systemTemp.createTempSync('lifeos_zreport_');
    PathProviderPlatform.instance = _CachePath(cache);
    addTearDown(() {
      PathProviderPlatform.instance = previous;
      cache.deleteSync(recursive: true);
    });
    final photo = File('${cache.path}/scaled_a.jpg')..writeAsStringSync('x');
    final picked = Completer<String?>();
    await tester.pumpWidget(
      _harness(
        repo: InMemoryBrainRepository(),
        index: InMemorySemanticIndex(),
        extractor: _Extractor(),
        photo: _HeldPhoto(picked),
      ),
    );
    await tester.pump();
    await tester.tap(find.widgetWithText(LifeButton, 'Galeriden seç'));
    await tester.pump();
    await tester.pumpWidget(const SizedBox());
    picked.complete(photo.path);
    await tester.pump(const Duration(milliseconds: 50));
    expect(photo.existsSync(), isFalse);
  });

  testWidgets('L2-021: ses dosyası kayıt bitince, fotoğraf kopyası ekran '
      'kapanınca silinir', (tester) async {
    _useTallView(tester);
    final previous = PathProviderPlatform.instance;
    final cache = Directory.systemTemp.createTempSync('lifeos_zreport_');
    PathProviderPlatform.instance = _CachePath(cache);
    addTearDown(() {
      PathProviderPlatform.instance = previous;
      cache.deleteSync(recursive: true);
    });
    final audio = File('${cache.path}/zreport_1.m4a')..writeAsStringSync('x');
    final photo = File('${cache.path}/scaled_a.jpg')..writeAsStringSync('x');
    await tester.pumpWidget(
      _harness(
        repo: InMemoryBrainRepository(),
        index: InMemorySemanticIndex(),
        extractor: _Extractor(),
        audio: _FakeAudio(stopPath: audio.path),
        photo: _FilePhoto(photo),
      ),
    );
    await tester.pump();
    await tester.tap(find.widgetWithText(LifeButton, 'Kaydı başlat'));
    await tester.pump(const Duration(milliseconds: 50));
    expect(audio.existsSync(), isTrue);
    await tester.tap(find.widgetWithText(LifeButton, 'Kaydı durdur'));
    await tester.pump(const Duration(milliseconds: 50));
    expect(audio.existsSync(), isFalse);

    await tester.tap(find.widgetWithText(LifeButton, 'Galeriden seç'));
    await tester.pump(const Duration(milliseconds: 50));
    expect(photo.existsSync(), isTrue, reason: 'ekranda gösteriliyor');
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 50));
    expect(photo.existsSync(), isFalse);
  });
}

void _micDeniedTests() {
  testWidgets('L2-177: where the voice goes is said from the one table, '
      'above the record button', (tester) async {
    _useTallView(tester);
    await tester.pumpWidget(
      _harness(
        repo: InMemoryBrainRepository(),
        index: InMemorySemanticIndex(),
        extractor: _Extractor(),
      ),
    );
    await tester.pump();
    final l = lookupAppLocalizations(const Locale('tr'));
    final line = find.byKey(const ValueKey('z-report-voice-destination'));
    expect(tester.widget<Text>(line).data, dataFlowLine(l, DataFlow.voice));
    expect(
      tester.getTopLeft(line).dy,
      lessThan(
        tester.getTopLeft(find.widgetWithText(LifeButton, 'Kaydı başlat')).dy,
      ),
    );
  });

  testWidgets('LIFE-UX-06: izin reddi → kayıt yok, ret mesajı + Ayarları aç', (
    tester,
  ) async {
    _useTallView(tester);
    var settingsOpened = 0;
    final speech = _FakeSpeech();
    await tester.pumpWidget(
      _harness(
        repo: InMemoryBrainRepository(),
        index: InMemorySemanticIndex(),
        extractor: _Extractor(),
        audio: _DeniedAudio(),
        speech: speech,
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
    // Mikrofon açılmadıysa platform konuşma tanıma da başlatılmaz.
    expect(speech.initializeCalls, 0);
    expect(speech.localeIds, isEmpty);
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
          extractor: _Extractor(),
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

// ── LIFE-093: fotoğraflar ANALİZ EDİLMEZ — ekran bunu açıkça söyler ───────
//
// Telefonda yapay zekâ modeli yok (flutter_gemma kaldırıldı). Eskiden foto
// açıklaması modelden gelirdi; şimdi fotoğraf yalnız önizlenir, işleme tek
// basışta metinden yapılır ve "analiz edilmedi" kartı (sessiz yutma yok)
// gösterilir.
void _photoTests() {
  testWidgets('fotoğraf + metin → TEK basışta işlenir (ara adım yok), fotoğraf '
      'çözümlenmez ve "analiz edilmedi" kartı görünür', (tester) async {
    _useTallView(tester);
    final extractor = _Extractor();
    await tester.pumpWidget(
      _harness(
        repo: InMemoryBrainRepository(),
        index: InMemorySemanticIndex(),
        extractor: extractor,
      ),
    );
    await tester.pump();
    final l10n = AppLocalizations.of(
      tester.element(find.byType(ZReportScreen)),
    )!;

    await tester.enterText(find.byType(TextField), 'bugün 2 litre su içtim');
    await tester.pump();
    await tester.tap(find.widgetWithText(LifeButton, 'Fotoğraf çek'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    // Tek basış: model açıklaması ara adımı YOK; metin doğrudan işlenir.
    await tester.tap(find.widgetWithText(LifeButton, 'Günü beyne işle'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(
      extractor.calls.single,
      'bugün 2 litre su içtim',
      reason: 'yalnız kullanıcı metni çıkarıcıya gider; foto açıklaması yok',
    );
    expect(find.text(l10n.brainZReportPhotosNotAnalyzed), findsOneWidget);
    expect(find.text(l10n.brainZReportAutoAnalyzed), findsNothing);
    expect(find.text(l10n.brainZReportPhotosPartlyAnalyzed), findsNothing);
    // Önizleme geldi (ikinci basış gerekmedi) ve metin alanı değişmedi.
    expect(find.text(l10n.brainZReportPreviewTitle), findsOneWidget);
    // L2-177: read without the online AI: no AI mark.
    expect(find.byKey(const ValueKey('ai-made-tag')), findsNothing);
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      'bugün 2 litre su içtim',
    );
  });

  testWidgets(
    'yalnız fotoğraf (metin yok) → kullanıcı UYARILIR: analiz edilmedi, '
    'çıkarıcı çağrılmaz, beyne yazılmaz',
    (tester) async {
      _useTallView(tester);
      final repo = InMemoryBrainRepository();
      final extractor = _Extractor();
      await tester.pumpWidget(
        _harness(
          repo: repo,
          index: InMemorySemanticIndex(),
          extractor: extractor,
        ),
      );
      await tester.pump();
      final l10n = AppLocalizations.of(
        tester.element(find.byType(ZReportScreen)),
      )!;

      await tester.tap(find.widgetWithText(LifeButton, 'Fotoğraf çek'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(
        find.text(l10n.brainZReportPhotosNotAnalyzed),
        findsNothing,
        reason: 'kart işleme SONRASI çıkar; yalnız fotoğraf eklemek göstermez',
      );

      await tester.tap(find.widgetWithText(LifeButton, 'Günü beyne işle'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text(l10n.brainZReportPhotosNotAnalyzed), findsOneWidget);
      expect(find.text(l10n.brainZReportAutoAnalyzed), findsNothing);
      expect(find.text(l10n.brainZReportPhotosPartlyAnalyzed), findsNothing);
      expect(
        extractor.calls,
        isEmpty,
        reason: 'fotoğraftan uydurma çıkarım yapılmaz',
      );
      expect(await repo.cellCount(), 0);
    },
  );
}

void main() {
  _photoTests();
  _micDeniedTests();
  _temporaryFileTests();

  testWidgets('ekran exception\'sız render olur ve 3 bölüm görünür', (
    tester,
  ) async {
    _useTallView(tester);
    await tester.pumpWidget(
      _harness(
        repo: InMemoryBrainRepository(),
        index: InMemorySemanticIndex(),
        extractor: _Extractor(),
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
    final extractor = _Extractor();
    await tester.pumpWidget(
      _harness(repo: repo, index: index, extractor: extractor),
    );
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
    expect(extractor.calls, isEmpty);
  });

  testWidgets(
    'elle yazılan transkript + "Günü işle" → ingestZReport çağrılır, sonuç gösterilir',
    (tester) async {
      _useTallView(tester);
      final repo = InMemoryBrainRepository();
      final index = InMemorySemanticIndex();
      final extractor = _Extractor();
      await tester.pumpWidget(
        _harness(repo: repo, index: index, extractor: extractor),
      );
      await tester.pump();

      // Transkripti elle yaz (platform STT olmadan da yazılabilir akışı).
      await tester.enterText(find.byType(TextField), 'bugün 2 litre su içtim');
      await tester.pump();

      await tester.tap(find.widgetWithText(LifeButton, 'Günü beyne işle'));
      await tester.pump(); // setState: _ingesting = true
      await tester.pump(
        const Duration(milliseconds: 50),
      ); // ingest future çözülür

      expect(extractor.calls, ['bugün 2 litre su içtim']);
      // First action only previews normalized measurements; save is explicit.
      expect(await repo.cellCount(), 0);
      expect(await index.size(), 0);
      expect(find.text('Kaydetmeden önce kontrol et'), findsOneWidget);
      // Fotoğraf yok → "analiz edilmedi" kartı çıkmaz.
      expect(
        find.text(
          AppLocalizations.of(
            tester.element(find.byType(ZReportScreen)),
          )!.brainZReportPhotosNotAnalyzed,
        ),
        findsNothing,
      );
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

  testWidgets('the review names the day it saves to, after midnight too', (
    tester,
  ) async {
    _useTallView(tester);
    final repo = InMemoryBrainRepository();
    final clock = _MovingClock(DateTime(2025, 3, 14, 23, 58));
    await tester.pumpWidget(
      _harness(
        repo: repo,
        index: InMemorySemanticIndex(),
        extractor: _Extractor(),
        clock: clock,
      ),
    );
    await tester.pump();
    await tester.enterText(find.byType(TextField), 'bugün 2 litre su içtim');
    await tester.pump();
    await tester.tap(find.widgetWithText(LifeButton, 'Günü beyne işle'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    final shown = DateFormat.yMMMEd('tr').format(DateTime(2025, 3, 14));
    expect(find.text(shown), findsOneWidget);
    clock.at = DateTime(2025, 3, 15, 0, 2);
    tester.element(find.byType(ZReportScreen)).markNeedsBuild();
    await tester.pump();
    expect(find.text(shown), findsOneWidget);
    await tester.tap(
      find.widgetWithText(LifeButton, 'Seçili ölçümleri kaydet'),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect((await repo.queryCells()).single.occurredAt, DateTime(2025, 3, 14));
  });

  testWidgets(
    'LIFE-117b: olmadı (absent) hücre önizlemede "olmadı" görünür, "—" yok; '
    'değerli hücre eski biçimde',
    (tester) async {
      _useTallView(tester);
      final repo = InMemoryBrainRepository();
      await tester.pumpWidget(
        _harness(
          repo: repo,
          index: InMemorySemanticIndex(),
          extractor: _AbsentExtractor(),
        ),
      );
      await tester.pump();
      await tester.enterText(find.byType(TextField), 'bugün kafein olmadı');
      await tester.pump();
      await tester.tap(find.widgetWithText(LifeButton, 'Günü beyne işle'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.text('Kaydetmeden önce kontrol et'), findsOneWidget);
      expect(find.text('olmadı'), findsOneWidget);
      expect(find.text('—'), findsNothing);
      expect(find.text('— adet'), findsNothing);
    },
  );

  testWidgets('LIFE-117b: değerli hücre önizlemede sayı + birim gösterir', (
    tester,
  ) async {
    _useTallView(tester);
    await tester.pumpWidget(
      _harness(
        repo: InMemoryBrainRepository(),
        index: InMemorySemanticIndex(),
        extractor: _Extractor(),
      ),
    );
    await tester.pump();
    await tester.enterText(find.byType(TextField), 'bugün 2 litre su içtim');
    await tester.pump();
    await tester.tap(find.widgetWithText(LifeButton, 'Günü beyne işle'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.textContaining('2000'), findsWidgets);
    expect(find.text('olmadı'), findsNothing);
  });

  testWidgets(
    'kayıt başlat → platform STT HER ZAMAN başlar; durdur → STT metni alana düşer',
    (tester) async {
      _useTallView(tester);
      final speech = _FakeSpeech(stopText: '2 litre su içtim');
      await tester.pumpWidget(
        _harness(
          repo: InMemoryBrainRepository(),
          index: InMemorySemanticIndex(),
          extractor: _Extractor(),
          audio: _FakeAudio(stopPath: '/tmp/a.m4a'),
          speech: speech,
        ),
      );
      await tester.pump();

      // Başlat → kayıt göstergesi belirir ve platform konuşma tanıma açılır
      // (model yok; tek transkript kaynağı budur).
      await tester.tap(find.widgetWithText(LifeButton, 'Kaydı başlat'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.text('Kaydediliyor'), findsOneWidget);
      expect(find.widgetWithText(LifeButton, 'Kaydı durdur'), findsOneWidget);
      expect(speech.initializeCalls, 1);
      expect(speech.localeIds, ['tr']);

      // Durdur → platform STT metni TextField'a düşer.
      await tester.tap(find.widgetWithText(LifeButton, 'Kaydı durdur'));
      await tester.pump(); // setState: _transcribing = true
      await tester.pump(const Duration(milliseconds: 50)); // STT çözülür

      expect(speech.stopCalls, 1);
      expect(find.text('2 litre su içtim'), findsOneWidget);
      expect(find.widgetWithText(LifeButton, 'Kaydı başlat'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'kayıt durunca STT metni boşsa elle yazılan metin KORUNUR; doluysa '
    'mevcut metnin altına eklenir',
    (tester) async {
      _useTallView(tester);
      // 1) STT boş: mevcut metin aynen kalır.
      await tester.pumpWidget(
        _harness(
          repo: InMemoryBrainRepository(),
          index: InMemorySemanticIndex(),
          extractor: _Extractor(),
          speech: _FakeSpeech(stopText: '   '),
        ),
      );
      await tester.pump();
      await tester.enterText(find.byType(TextField), 'elle yazdım');
      await tester.pump();

      await tester.tap(find.widgetWithText(LifeButton, 'Kaydı başlat'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      await tester.tap(find.widgetWithText(LifeButton, 'Kaydı durdur'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text,
        'elle yazdım',
        reason: 'boş STT sonucu kullanıcının metnini silmez',
      );

      // 2) STT dolu: mevcut metin korunur, STT metni yeni satıra eklenir.
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(
        _harness(
          repo: InMemoryBrainRepository(),
          index: InMemorySemanticIndex(),
          extractor: _Extractor(),
          speech: _FakeSpeech(stopText: '8 bin adım attım'),
        ),
      );
      await tester.pump();
      await tester.enterText(find.byType(TextField), 'elle yazdım');
      await tester.pump();

      await tester.tap(find.widgetWithText(LifeButton, 'Kaydı başlat'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      await tester.tap(find.widgetWithText(LifeButton, 'Kaydı durdur'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text,
        'elle yazdım\n8 bin adım attım',
      );
      expect(tester.takeException(), isNull);
    },
  );
}
