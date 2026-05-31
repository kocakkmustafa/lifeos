// REQUIRES flutter_gemma (pubspec'e eklenemedi: flutter_gemma >=0.15.x
// transitively `sqlite3 ^3.x` ister; LifeOS `drift 2.21.0` üzerinden
// `sqlite3 ^2.4.3` (=2.x) pinler + `sqlcipher_flutter_libs` ile şifreli DB
// kullanır. İki ana sürüm karşılıklı dışlayan. flutter_gemma'yı eklemek için
// önce SQLCipher'lı DB yığınının `sqlite3 ^3.x` destekleyen bir drift sürümüne
// taşınması gerekir — bu, store-ready v1.5.0 build'i için ayrı/riskli bir iş.)
//
// ÇÖZÜM YOLU (bağımlılık çakışması giderildiğinde):
//   1. pubspec.yaml → `flutter_gemma: ^0.16.3` ekle, `flutter pub get`.
//   2. Bu dosyanın başına `import 'package:flutter_gemma/flutter_gemma.dart';`
//      ekle.
//   3. Aşağıdaki `// FG:` ile işaretli her TODO bloğunda, yerine konan iskelet
//      kodu DOĞRULANMIŞ flutter_gemma 0.16.x çağrılarıyla değiştir. Çağrı
//      adları/imzaları yorumlarda verildi (pub.dev + GitHub README ile teyitli).
//   4. main.dart'ta (veya DI köründe) bir kez:
//        FlutterGemma.initialize(
//          huggingFaceToken: const String.fromEnvironment('HUGGINGFACE_TOKEN'),
//          maxDownloadRetries: 10,
//        );
//   5. lib/app/di/...'da localAiServiceProvider'ı bu sınıfla override et
//      (mevcut LocalAiServiceStub yerine). Bu dosya o override gelene kadar
//      ölü kod olarak derlenir.
//
// TASARIM: Tüm flutter_gemma API yüzeyi BU dosyada toplanır (LocalAiService
// soyutlamasının amacı — Stage-1 risk notu: model dünyası aylar içinde eskiyor).
// İskelet, motor yokken `LocalAiServiceStub` gibi GÜVENLİ boş döner; asla
// patlamaz. Bu sayede `dart analyze` temiz, uygulama derlenir, gerçek motor
// tek dosyalık bir değişiklikle devreye girer.

import 'dart:async';
import 'dart:convert';

import 'package:lifeos/features/brain/integrations/local_ai_service.dart';

/// Cihaz RAM sınıfına göre seçilecek model profili.
///
/// `flutter_gemma` modeli RUNTIME indirir (assete gömülü değil) → seçim TEK
/// yerde (`GemmaModelProfile`) toplanır ve [FlutterGemmaLocalAiService] kurulumu
/// sırasında override edilebilir. Varsayılan **standard (Gemma 4 E2B)**; düşük
/// RAM'de **basic (1B)** fallback.
enum GemmaModelProfile {
  /// ≤4GB cihaz: yalnız metin, 1B. Çok-modlu KAPALI.
  basic,

  /// 6GB cihaz (VARSAYILAN): Gemma 4 E2B, metin + (cihaz destekliyorsa) görsel.
  standard,

  /// 8GB+/NPU: Gemma 4 E4B tam çok-modlu.
  full,
}

/// Bir [GemmaModelProfile] için somut model parametreleri (model dosyası,
/// indirme URL'i, yetenekler). flutter_gemma'ya geçirilecek tek gerçek kaynak.
///
/// URL/dosya adları HuggingFace'teki LiteRT-LM (`.litertlm`) / MediaPipe
/// (`.task`) varyantlarına göre kuruluma geçirilir; burada SABİT tutulmaz ki
/// model güncellemesi kod değişikliği gerektirmesin.
class GemmaModelSpec {
  /// Arayüze raporlanan model kimliği (örn. 'gemma-4-e2b').
  final String modelId;

  /// LocalAiService.activeModel() için tier eşlemesi.
  final AiTier tier;

  /// Bu model dosyasının HuggingFace indirme URL'i (gated → HF token gerekir).
  final String downloadUrl;

  /// flutter_gemma `ModelType` adının string karşılığı — gerçek enum'a
  /// kurulumda map'lenir (`ModelType.gemma4` / `ModelType.gemmaIt` ...).
  /// flutter_gemma import edilemediği için burada string tutulur.
  final String modelTypeName;

  /// Bu modelin/cihazın gerçekten sunabildiği yetenekler.
  final Set<AiCapability> capabilities;

  /// Üretim için maksimum bağlam token tavanı (createModel maxTokens).
  final int maxTokens;

  /// Çok-modlu (görsel) destek açık mı (Gemma 4 E2B/E4B + uygun cihaz).
  final bool supportImage;

  const GemmaModelSpec({
    required this.modelId,
    required this.tier,
    required this.downloadUrl,
    required this.modelTypeName,
    required this.capabilities,
    this.maxTokens = 2048,
    this.supportImage = false,
  });

  /// Profilden somut spec'e — model seçiminin TEK kaynağı.
  ///
  /// URL'ler PLACEHOLDER (HuggingFace repo yolları kuruluma/secrets'a taşınır).
  /// Gerçek dosya adlarını HF model kartından doldur (örn.
  /// `google/gemma-3n-E2B-it-litert-lm`).
  factory GemmaModelSpec.forProfile(GemmaModelProfile profile) {
    switch (profile) {
      case GemmaModelProfile.basic:
        return const GemmaModelSpec(
          modelId: 'gemma-3-1b',
          tier: AiTier.basic,
          downloadUrl: '', // FG: HF .litertlm/.task URL'i (1B, metin)
          modelTypeName: 'gemmaIt', // ModelType.gemmaIt
          capabilities: {
            AiCapability.generate,
            AiCapability.functionCall,
          },
          maxTokens: 2048,
          supportImage: false,
        );
      case GemmaModelProfile.standard:
        return const GemmaModelSpec(
          modelId: 'gemma-4-e2b',
          tier: AiTier.standard,
          downloadUrl: '', // FG: HF .litertlm/.task URL'i (Gemma 4 E2B)
          modelTypeName: 'gemma4', // ModelType.gemma4
          capabilities: {
            AiCapability.generate,
            AiCapability.functionCall,
            AiCapability.vision,
          },
          maxTokens: 4096,
          supportImage: true,
        );
      case GemmaModelProfile.full:
        return const GemmaModelSpec(
          modelId: 'gemma-4-e4b',
          tier: AiTier.full,
          downloadUrl: '', // FG: HF .litertlm/.task URL'i (Gemma 4 E4B)
          modelTypeName: 'gemma4', // ModelType.gemma4
          capabilities: {
            AiCapability.generate,
            AiCapability.functionCall,
            AiCapability.vision,
          },
          maxTokens: 4096,
          supportImage: true,
        );
    }
  }
}

/// `flutter_gemma` (MediaPipe/LiteRT-LM) tabanlı GERÇEK cihaz-içi AI motoru.
///
/// İSKELET DURUMU: flutter_gemma henüz pubspec'e eklenemediği için (dosya başı
/// notuna bak) bu sınıf arayüzü doğru yansıtır ama gerçek inference YAPMAZ —
/// [LocalAiServiceStub] gibi güvenli boş döner. `// FG:` işaretli her bölüm,
/// bağımlılık eklendiğinde tek tek gerçek çağrıyla doldurulacak DELİK'tir.
///
/// Yaşam döngüsü: [ensureReady] (lazy init) → indirme/yükleme → çağrılar.
/// [activeModel]/[isAvailable] yalnızca model gerçekten indirilmiş+yüklenmişse
/// hazır raporlar.
class FlutterGemmaLocalAiService implements LocalAiService {
  /// Aktif model profili (cihaz-tiering kararı). Kurulumda override edilebilir;
  /// model seçiminin TEK noktası.
  final GemmaModelProfile profile;

  /// `basic` profile düşmek için fallback (örn. standard yüklenemezse).
  final GemmaModelProfile fallbackProfile;

  /// EmbeddingGemma 300M kurulu/erişilebilir mi (RAG için). Embedder ayrı
  /// indirilir; yoksa [embed] boş liste döner.
  final bool embeddingEnabled;

  /// Çözümlenmiş aktif spec — [profile]'dan üretilir. flutter_gemma eklenince
  /// düşük-RAM fallback'te [_init] içinde [fallbackProfile]'a YENİDEN atanacağı
  /// için `final` DEĞİL (şimdilik atama tek; o satır açılınca mutasyon başlar).
  // ignore: prefer_final_fields
  GemmaModelSpec _spec;

  /// flutter_gemma `InferenceModel` instance'ı için saklama yeri.
  /// İskelette `Object?` (gerçek tip import edilemiyor); eklenince
  /// `InferenceModel?` yapılacak. null ⇒ model yüklü değil.
  Object? _inferenceModel;

  /// EmbeddingGemma model handle'ı (yüklendiyse). Gerçek tip:
  /// `EmbeddingModel?` / `initializedEmbeddingModel`.
  Object? _embeddingModel;

  /// Model dosyası cihaza indirildi mi (flutter_gemma `isModelInstalled`).
  bool _downloaded = false;

  /// `_inferenceModel` başarıyla oluşturuldu/yüklendi mi.
  bool _loaded = false;

  /// Aynı anda iki kez init'i önleyen tek-uçuş guard'ı.
  Future<void>? _initFuture;

  FlutterGemmaLocalAiService({
    this.profile = GemmaModelProfile.standard,
    this.fallbackProfile = GemmaModelProfile.basic,
    this.embeddingEnabled = true,
  }) : _spec = GemmaModelSpec.forProfile(profile);

  // ─────────────────────────────────────────────────────────────────────────
  // Yaşam döngüsü
  // ─────────────────────────────────────────────────────────────────────────

  /// Lazy init: model indir (gerekirse) + yükle. İdempotent ve tek-uçuş —
  /// eşzamanlı çağrılar aynı Future'ı paylaşır. ASLA patlamaz; başarısızlıkta
  /// `_loaded=false` kalır ve sonraki çağrılar güvenli boş döner.
  Future<void> ensureReady() => _initFuture ??= _init();

  /// [ensureReady] için açık alias (üst-katman okunabilirliği).
  Future<void> init() => ensureReady();

  Future<void> _init() async {
    try {
      // FG: 1) İndirme durumu kontrolü
      //   _downloaded = await FlutterGemma.isModelInstalled(_spec.modelId);
      //
      // FG: 2) İndirilmemişse network'ten kur (builder pattern + progress):
      //   if (!_downloaded && _spec.downloadUrl.isNotEmpty) {
      //     await FlutterGemma.installModel(
      //       modelType: _modelTypeFromName(_spec.modelTypeName),
      //     )
      //       .fromNetwork(_spec.downloadUrl,
      //           token: const String.fromEnvironment('HUGGINGFACE_TOKEN'))
      //       .withProgress((p) {/* TODO: indirme ilerlemesi UI'a yay */})
      //       .install();
      //     _downloaded = true;
      //   }
      //
      // FG: 3) Modeli yükle (aktif inference handle):
      //   _inferenceModel = await FlutterGemma.getActiveModel(
      //     maxTokens: _spec.maxTokens,
      //     preferredBackend: PreferredBackend.gpu, // cihaza göre cpu/npu
      //     supportImage: _spec.supportImage,
      //     supportFunctionCalls:
      //         _spec.capabilities.contains(AiCapability.functionCall),
      //   );
      //   _loaded = _inferenceModel != null;
      //
      // FG: 4) (opsiyonel) düşük-RAM fallback: getActiveModel OOM/başarısızsa
      //   _spec = GemmaModelSpec.forProfile(fallbackProfile); ve tekrar dene.
      //
      // FG: 5) EmbeddingGemma (RAG):
      //   if (embeddingEnabled) {
      //     await FlutterGemma.installEmbedder()
      //       .modelFromNetwork(<embeddinggemma .tflite url>, token: ...)
      //       .tokenizerFromNetwork(<tokenizer url>, token: ...)
      //       .install();
      //     _embeddingModel =
      //         FlutterGemmaPlugin.instance.initializedEmbeddingModel;
      //   }

      // İSKELET: motor yok → hazır değil.
      _downloaded = false;
      _loaded = false;
    } catch (_) {
      // Stage-1 gizlilik/sağlamlık: init asla patlamaz; boş yola düşülür.
      _downloaded = false;
      _loaded = false;
    }
  }

  /// Modeli ve oturumları serbest bırak. flutter_gemma `model.close()`.
  Future<void> dispose() async {
    try {
      // FG: await (_inferenceModel as InferenceModel?)?.close();
    } catch (_) {
      // yut
    } finally {
      _inferenceModel = null;
      _embeddingModel = null;
      _loaded = false;
      _initFuture = null;
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  // LocalAiService
  // ─────────────────────────────────────────────────────────────────────────

  @override
  Future<bool> isAvailable() async {
    await ensureReady();
    // _inferenceModel != null, _loaded ile eşgüdümlü ek güvenlik: handle
    // gerçekten kuruluysa hazır say (flutter_gemma eklenince createSession bu
    // handle üzerinden çağrılır).
    return _downloaded && _loaded && _inferenceModel != null;
  }

  @override
  Future<AiModelInfo> activeModel() async {
    await ensureReady();
    if (!_loaded) return AiModelInfo.none;
    return AiModelInfo(
      modelId: _spec.modelId,
      tier: _spec.tier,
      downloaded: _downloaded,
      loaded: _loaded,
      capabilities: _spec.capabilities,
    );
  }

  @override
  Future<String> generate(
    String prompt, {
    int maxTokens = 1024,
    double temperature = 0.7,
  }) async {
    if (!await isAvailable()) return '';
    try {
      // FG: Tek-atış üretim — oturum aç, sorgu ekle, yanıtı al, oturumu kapat.
      //   final session = await (_inferenceModel as InferenceModel)
      //       .createSession(
      //     temperature: temperature,
      //     topK: 40,
      //     topP: 0.95,
      //   );
      //   await session.addQueryChunk(
      //       Message.text(text: prompt, isUser: true));
      //   final out = await session.getResponse(); // String
      //   await session.close();
      //   return out;
      //
      // NOT: flutter_gemma maxTokens'ı OTURUM değil MODEL düzeyinde alır
      // (createModel/getActiveModel.maxTokens). Çağrı-başı daha kısa çıktı için
      // ya modeli o tavanla yükle ya da çıktıyı üst katmanda kırp. `maxTokens`
      // parametresi imza uyumu için tutuluyor.
      return '';
    } catch (_) {
      return '';
    }
  }

  @override
  Future<List<double>> embed(String text) async {
    await ensureReady();
    if (!embeddingEnabled || _embeddingModel == null) {
      // TODO(brain-v2): EmbeddingGemma indirilince burayı doldur. Embedder
      // ana inference model'den AYRI; yokken RAG semantik arama devre dışı.
      return const [];
    }
    try {
      // FG: EmbeddingGemma 300M ile tek metin → vektör.
      //   final batch = await (_embeddingModel as EmbeddingModel)
      //       .generateEmbeddings(
      //     [text],
      //     taskType: TaskType.retrievalDocument,
      //   ); // List<List<double>>
      //   return batch.isEmpty ? const [] : batch.first;
      return const [];
    } catch (_) {
      return const [];
    }
  }

  @override
  Future<Map<String, Object?>> extractStructured(
    String prompt,
    Map<String, Object?> jsonSchema,
  ) async {
    if (!await isAvailable()) return const {};

    final supportsFunctionCalls =
        _spec.capabilities.contains(AiCapability.functionCall);

    try {
      if (supportsFunctionCalls) {
        // FG: GERÇEK function-calling yolu.
        //   1) jsonSchema → flutter_gemma `Tool`'a sar (tek "extract" aracı):
        //        final tool = Tool(
        //          name: 'extract',
        //          description: 'Verilen metinden yapılandırılmış alanları çıkar',
        //          inputSchema: jsonSchema,
        //        );
        //   2) Oturumu araçla aç:
        //        final session = await (_inferenceModel as InferenceModel)
        //            .createSession(tools: [tool], temperature: 0.2);
        //        await session.addQueryChunk(
        //            Message.text(text: prompt, isUser: true));
        //   3) Akıştan FunctionCallResponse yakala:
        //        Map<String, Object?> args = const {};
        //        await for (final r in session.getResponseAsync()) {
        //          if (r is FunctionCallResponse) { args = r.args; break; }
        //        }
        //        await session.close();
        //        return args;
        return const {};
      }

      // FALLBACK: function-calling yoksa → JSON iste + ham çıktıyı parse et.
      // Şema, modele JSON-only kısıt olarak verilir; serbest çıktıya güvenme,
      // sadece geçerli JSON-object kabul edilir.
      final guided = _jsonOnlyPrompt(prompt, jsonSchema);
      final raw = await generate(guided, maxTokens: 1024, temperature: 0.2);
      return _tryParseJsonObject(raw);
    } catch (_) {
      return const {};
    }
  }

  @override
  Future<String> transcribe(
    String audioPath, {
    String locale = 'tr-TR',
  }) async {
    // Birincil yol = platform STT (üst katman: speech_to_text, cihazda/ücretsiz/
    // Türkçe). Bu motor yalnızca Gemma 4 NATIVE ses desteği varsa devreye girer.
    await ensureReady();
    if (!_spec.capabilities.contains(AiCapability.transcribe)) {
      // TODO(brain-v2): Gemma 4 native ses geldiğinde Message audio chunk ile
      // doldur. Şimdilik transkripsiyon üst-katman platform STT'de.
      return '';
    }
    try {
      // FG: (ses destekli model + Message audio API'si geldiğinde)
      //   audioPath → bytes → Message audio chunk → getResponse().
      return '';
    } catch (_) {
      return '';
    }
  }

  @override
  Future<String> describeImage(String imagePath, String prompt) async {
    if (!await isAvailable()) return '';
    if (!_spec.supportImage ||
        !_spec.capabilities.contains(AiCapability.vision)) {
      // TODO(brain-v2): Çok-modlu olmayan modelde görsel yok. Üst katman bunu
      // bilmeli (yalnız metin tier'da fotoğraf akışı kapalı).
      return '';
    }
    try {
      // FG: Gemma 4 multimodal — görseli byte olarak Message'a ekle.
      //   final bytes = await File(imagePath).readAsBytes();
      //   final session = await (_inferenceModel as InferenceModel)
      //       .createSession(supportImage: true, temperature: 0.4);
      //   await session.addQueryChunk(
      //     Message.withImages(text: prompt, imageBytes: [bytes], isUser: true),
      //   );
      //   final out = await session.getResponse();
      //   await session.close();
      //   return out; // SADECE yemek-sınıfı + porsiyon-kategorisi (kaba).
      return '';
    } catch (_) {
      return '';
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Yardımcılar (motor-bağımsız — şimdiden test edilebilir)
  // ─────────────────────────────────────────────────────────────────────────

  /// function-calling yokken modele "yalnız JSON" kısıtı veren sarmalayıcı.
  String _jsonOnlyPrompt(String prompt, Map<String, Object?> jsonSchema) {
    final schemaStr = jsonEncode(jsonSchema);
    return 'Aşağıdaki şemaya UYAN ve SADECE geçerli JSON döndür '
        '(açıklama/markdown YOK).\n'
        'Şema: $schemaStr\n\n'
        'Girdi:\n$prompt\n\n'
        'JSON:';
  }

  /// Ham metinden ilk geçerli JSON-object'i çıkarır (model bazen JSON'ı
  /// metne/```json bloğuna sarar). Object değilse veya parse edilemezse `{}`.
  Map<String, Object?> _tryParseJsonObject(String raw) {
    if (raw.isEmpty) return const {};
    final start = raw.indexOf('{');
    final end = raw.lastIndexOf('}');
    if (start < 0 || end <= start) return const {};
    final candidate = raw.substring(start, end + 1);
    try {
      final decoded = jsonDecode(candidate);
      if (decoded is Map<String, Object?>) return decoded;
      if (decoded is Map) {
        return decoded.map((k, v) => MapEntry(k.toString(), v));
      }
      return const {};
    } catch (_) {
      return const {};
    }
  }
}
