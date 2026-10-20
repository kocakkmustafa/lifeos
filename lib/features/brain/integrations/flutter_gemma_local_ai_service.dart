// flutter_gemma 1.x modüler mimarisi: core API + LiteRT-LM inference/embedding
// backend'i. LifeOS kendi Drift/GraphRAG katmanını kullandığı için Qdrant RAG
// modülü kasıtlı olarak bağlı değilir.
//
// TASARIM (değişmedi): Tüm flutter_gemma API yüzeyi BU dosyada toplanır
// ([LocalAiService] soyutlamasının amacı — model dünyası aylar içinde eskiyor;
// motor değişimi tek dosyada kalsın). Motor/model HAZIR değilken HER metot
// [LocalAiServiceStub] gibi GÜVENLİ boş döner (generate→'', embed→[], extract→{},
// vision/transcribe→'') ve ASLA exception sızdırmaz.
//
// AKTİVASYON DURUMU:
//   * generate          → GERÇEK (InferenceModelSession.getResponse).
//   * embed             → GERÇEK (EmbeddingGemma 300M, EmbeddingModel.generateEmbedding).
//   * extractStructured → GERÇEK function-calling (InferenceChat + Tool) Gemma 4'te;
//                          değilse generate + JSON-parse fallback.
//   * describeImage     → GERÇEK multimodal (enableVisionModality + Message.withImage)
//                          çok-modlu modelde; değilse boş.
//   * transcribe        → Gemma 3n E4B native ses VARSA (Message.withAudio); değilse
//                          boş — üst katman platform STT kullanır.
//
// DI: app/di'da `localAiServiceProvider`'ı `FlutterGemmaLocalAiService(...)` ile
// override et + uygulama boot'unda bir kez `FlutterGemma.initialize()` çağır ve
// (opsiyonel) `ensureReady()` ile modeli arka planda indir/yükle. (Bu dosya o
// override gelene kadar derlenen ölü kod olarak kalır — kimseyi bozmaz.)

import 'dart:convert';
import 'dart:io' show File;
import 'dart:typed_data' show Uint8List;

import 'package:flutter_gemma/core/utils/file_name_utils.dart';
import 'package:flutter_gemma/flutter_gemma.dart';
import 'package:flutter_gemma_litertlm/flutter_gemma_litertlm.dart';

import 'package:lifeos/core/services/provider_credential_store.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/features/brain/integrations/local_ai_service.dart';

typedef ProviderCredentialResolver =
    Future<ProviderSecret> Function(ProviderId provider);
typedef ActiveGemmaModelLoader = Future<bool> Function(GemmaModelSpec spec);
typedef GatedGemmaModelInstaller =
    Future<bool> Function(GemmaModelSpec spec, String token);
typedef GatedGemmaEmbedderInstaller = Future<void> Function(String token);

/// LifeOS'un tek cihaz-içi motorunu ve embedding backend'ini kaydeder.
/// Qualcomm NPU runtime'ı kaydedilmez; LiteRT-LM GPU'yu dener ve CPU'ya düşer.
Future<void> initializeLifeOsGemmaRuntime() => FlutterGemma.initialize(
  inferenceEngines: const [LiteRtLmEngine()],
  embeddingBackends: const [LiteRtEmbeddingBackend()],
);

/// Matched EmbeddingGemma 300M seq1024 TFLite + SentencePiece pair from the
/// locked flutter_gemma 1.7.0 catalog, pinned to the published LiteRT revision.
/// Gemma license/access remains gated; downloads still require consent and a
/// verified Hugging Face credential. These are separate from inference weights.
const String _kEmbeddingGemmaModelUrl =
    'https://huggingface.co/litert-community/embeddinggemma-300m/resolve/459f1d37fec9635eb1730ebdbc219bfc3226c8e7/embeddinggemma-300M_seq1024_mixed-precision.tflite';
const String _kEmbeddingGemmaTokenizerUrl =
    'https://huggingface.co/litert-community/embeddinggemma-300m/resolve/459f1d37fec9635eb1730ebdbc219bfc3226c8e7/sentencepiece.model';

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

/// `--dart-define=GEMMA_PROFILE=basic|standard|full` değerini profile çevirir.
///
/// Tanınmayan/boş/null değer → [fallback] (varsayılan **standard** = Gemma 4
/// E2B). Cihaz testinde flagship'te tam çok-modlu (E4B + native ses) yolu
/// denemek için `full` geçilebilir; ≤4GB cihazda `basic` (1B).
///
/// NOT (polish): ileride bunun yerini cihaz-RAM otomatik tiering'i alabilir
/// (`device_info_plus` ile fiziksel bellek → profil). Şimdilik açık seçim +
/// güvenli fallback (yeni bağımlılık eklemeden, sıfır risk).
GemmaModelProfile gemmaProfileFromName(
  String? name, {
  GemmaModelProfile fallback = GemmaModelProfile.standard,
}) {
  switch (name?.trim().toLowerCase()) {
    case 'basic':
      return GemmaModelProfile.basic;
    case 'standard':
      return GemmaModelProfile.standard;
    case 'full':
      return GemmaModelProfile.full;
    default:
      return fallback;
  }
}

/// Bir [GemmaModelProfile] için somut model parametreleri (model dosyası,
/// indirme URL'i, yetenekler). flutter_gemma'ya geçirilecek tek gerçek kaynak.
///
/// URL/dosya adları HuggingFace'teki LiteRT-LM (`.litertlm`) varyantlarına
/// göre kuruluma geçirilir.
class GemmaModelSpec {
  /// Arayüze raporlanan model kimliği (örn. 'gemma-4-e2b').
  final String modelId;

  /// LocalAiService.activeModel() için tier eşlemesi.
  final AiTier tier;

  /// Bu model dosyasının HuggingFace indirme URL'i (gated → HF token gerekir).
  /// Boş bırakılırsa o profil indirilemez (servis güvenli boş yola düşer) —
  /// gerçek `.task`/`.litertlm` URL'ini HF model kartından doldur.
  final String downloadUrl;

  /// flutter_gemma `ModelType` — üretim/function-calling şablonunu belirler.
  final ModelType modelType;

  /// Model dosya tipi (.task MediaPipe / .litertlm LiteRT-LM / .bin-.tflite).
  final ModelFileType fileType;

  /// Bu modelin/cihazın gerçekten sunabildiği yetenekler.
  final Set<AiCapability> capabilities;

  /// Üretim için maksimum bağlam token tavanı (getActiveModel maxTokens).
  final int maxTokens;

  /// Çok-modlu (görsel) destek açık mı (Gemma 4 E2B/E4B + uygun cihaz).
  final bool supportImage;

  /// Native ses (STT) destekli mi (yalnız Gemma 3n/4 E4B). [transcribe] bunu
  /// bekler; kapalıysa transkripsiyon üst-katman platform STT'sine bırakılır.
  final bool supportAudio;

  /// LifeOS runtime ilkesi: düşük bellek profili CPU, diğerleri GPU.
  /// LiteRT-LM GPU açılamazsa kendi içinde CPU'ya failover eder.
  final PreferredBackend preferredBackend;

  const GemmaModelSpec({
    required this.modelId,
    required this.tier,
    required this.downloadUrl,
    required this.modelType,
    required this.capabilities,
    this.fileType = ModelFileType.task,
    this.maxTokens = 2048,
    this.supportImage = false,
    this.supportAudio = false,
    required this.preferredBackend,
  });

  /// Profilden somut spec'e — model seçiminin TEK kaynağı.
  ///
  /// URL'ler flutter_gemma 1.7.0'ın KENDİ test edilmiş model kataloğundan
  /// alınmıştır (example `Model` enum + `rag/embedding_models.dart` — yazarın
  /// doğruladığı çalışan değerler):
  ///   * basic    → Gemma 3 1B IT `.litertlm`      (gemmaIt, ~0.5GB, GATED)
  ///   * standard → Gemma 4 E2B IT  `.litertlm`    (gemma4,  ~2.4GB, UNGATED)
  ///   * full     → Gemma 4 E4B IT  `.litertlm`    (gemma4,  ~4.3GB, UNGATED, +ses)
  /// Katalogdaki uzak erişim kısıtları uygulamanın indirme ilkesinden ayrıdır.
  /// LifeOS, tüm yeni model indirmelerinde indirme onayı ve doğrulanmış
  /// Hugging Face kimlik bilgisi ister.
  factory GemmaModelSpec.forProfile(GemmaModelProfile profile) {
    switch (profile) {
      case GemmaModelProfile.basic:
        return const GemmaModelSpec(
          modelId: 'gemma-3-1b',
          tier: AiTier.basic,
          // Gemma 3 1B IT int4 (~0.5GB, yalnız metin) — ≤4GB cihaz fallback'i.
          // GATED (needsAuth:true) → HF token gerekir. modelType gemmaIt: native
          // tool-token YOK; bu yüzden functionCall yeteneği VERİLMEDİ →
          // extractStructured JSON-only fallback'e gider (1B için doğru yol).
          downloadUrl:
              'https://huggingface.co/litert-community/Gemma3-1B-IT/resolve/main/Gemma3-1B-IT_multi-prefill-seq_q4_ekv4096.litertlm',
          modelType: ModelType.gemmaIt,
          fileType: ModelFileType.litertlm,
          capabilities: {AiCapability.generate},
          maxTokens: 1024, // LiteRT-LM'nin bilinen en düşük KV-cache tavanı.
          supportImage: false,
          supportAudio: false,
          preferredBackend: PreferredBackend.cpu,
        );
      case GemmaModelProfile.standard:
        return const GemmaModelSpec(
          modelId: 'gemma-4-e2b',
          tier: AiTier.standard,
          // Gemma 4 E2B IT (~2.4GB) — metin + görsel + native function-calling
          // token'ları (ModelType.gemma4). Katalogda UNGATED (needsAuth:false);
          // LifeOS yeni indirmede yine doğrulanmış kimlik bilgisi ister.
          // .litertlm build ses encoder de içerir ama ses yeteneği
          // tiering gereği `full`'a saklandı (bu tier yalnız görsel).
          downloadUrl:
              'https://huggingface.co/litert-community/gemma-4-E2B-it-litert-lm/resolve/main/gemma-4-E2B-it.litertlm',
          modelType: ModelType.gemma4,
          fileType: ModelFileType.litertlm,
          capabilities: {
            AiCapability.generate,
            AiCapability.functionCall,
            AiCapability.vision,
          },
          maxTokens: 4096,
          supportImage: true,
          supportAudio: false,
          preferredBackend: PreferredBackend.gpu,
        );
      case GemmaModelProfile.full:
        return const GemmaModelSpec(
          modelId: 'gemma-4-e4b',
          tier: AiTier.full,
          // Gemma 4 E4B IT (~4.3GB) — TAM çok-modlu: metin + görsel + native ses.
          // UNGATED (needsAuth:false). .litertlm build native ses encoder içerir
          // (.task İÇERMEZ → transcribe/ses için .litertlm ŞART).
          downloadUrl:
              'https://huggingface.co/litert-community/gemma-4-E4B-it-litert-lm/resolve/main/gemma-4-E4B-it.litertlm',
          modelType: ModelType.gemma4,
          fileType: ModelFileType.litertlm,
          capabilities: {
            AiCapability.generate,
            AiCapability.functionCall,
            AiCapability.vision,
            AiCapability.transcribe, // E4B native ses (yalnız .litertlm)
          },
          maxTokens: 4096,
          supportImage: true,
          supportAudio: true,
          preferredBackend: PreferredBackend.gpu,
        );
    }
  }
}

PreferredBackend preferredBackendForProfile(GemmaModelProfile profile) =>
    GemmaModelSpec.forProfile(profile).preferredBackend;

/// LifeOS bu sürümde yalnız CPU/GPU'yu destekler. Dışarıdan gelen NPU
/// isteği sessizce profil varsayılanına döner; böylece opsiyonel Qualcomm
/// kitapları paketlenmeden runtime NPU yoluna giremez.
PreferredBackend lifeOsBackendFor(
  GemmaModelSpec spec,
  PreferredBackend? requested,
) => switch (requested) {
  PreferredBackend.cpu => PreferredBackend.cpu,
  PreferredBackend.gpu => PreferredBackend.gpu,
  PreferredBackend.npu || null => spec.preferredBackend,
};

/// `flutter_gemma` (MediaPipe/LiteRT-LM) tabanlı GERÇEK cihaz-içi AI motoru.
///
/// Yaşam döngüsü: [ensureReady] (lazy init) → indirme/yükleme → çağrılar.
/// [activeModel]/[isAvailable] yalnızca model gerçekten indirilmiş+yüklenmişse
/// hazır raporlar. Motor yokken tüm çağrılar güvenli boş döner ([LocalAiServiceStub]
/// davranışı korunur) — asla patlamaz.
class FlutterGemmaLocalAiService
    implements LocalAiService, PurposefulEmbeddingService {
  final ProviderCredentialResolver _credentialResolver;
  final Future<bool> Function()? _installedProbe;
  final Future<void> Function(String token)? _downloadInitializer;
  final ActiveGemmaModelLoader? _activeModelLoader;
  final GatedGemmaModelInstaller? _gatedModelInstaller;
  final GatedGemmaEmbedderInstaller? _gatedEmbedderInstaller;
  final bool Function() _downloadConsent;
  final bool _usesInjectedModelSeams;

  /// Aktif model profili (cihaz-tiering kararı). Kurulumda override edilebilir;
  /// model seçiminin TEK noktası.
  final GemmaModelProfile profile;

  /// `basic` profile düşmek için fallback (örn. standard yüklenemezse).
  final GemmaModelProfile fallbackProfile;

  /// EmbeddingGemma 300M kurulu/erişilebilir mi (RAG için). Embedder ayrı
  /// indirilir; yoksa [embed] boş liste döner.
  final bool embeddingEnabled;

  /// Model yüklemede tercih edilen backend (gpu/cpu). null → profil ilkesi.
  /// NPU isteği [lifeOsBackendFor] tarafından profil ilkesine indirgenir.
  final PreferredBackend? preferredBackend;

  /// Çözümlenmiş aktif spec — [profile]'dan üretilir. Düşük-RAM fallback'te
  /// [_init] içinde [fallbackProfile]'a yeniden atanabilir.
  GemmaModelSpec _spec;

  /// flutter_gemma yüklü/aktif inference modeli. null ⇒ model yüklü değil.
  InferenceModel? _inferenceModel;

  /// EmbeddingGemma model handle'ı (yüklendiyse). null ⇒ embedder yok.
  EmbeddingModel? _embeddingModel;

  /// Model dosyası cihaza indirildi + aktif spec olarak ayarlandı mı.
  bool _downloaded = false;

  /// `_inferenceModel` başarıyla oluşturuldu/yüklendi mi.
  bool _loaded = false;

  /// Aynı anda iki kez init'i önleyen tek-uçuş guard'ı.
  Future<void>? _initFuture;
  bool _initializing = false;
  bool _consentDeferred = false;

  FlutterGemmaLocalAiService({
    required this._credentialResolver,
    Future<bool> Function()? isModelInstalled,
    Future<void> Function(String token)? initializeForDownload,
    ActiveGemmaModelLoader? loadActiveModel,
    GatedGemmaModelInstaller? installModelForDownload,
    GatedGemmaEmbedderInstaller? installEmbedderForDownload,
    EmbeddingModel? loadedEmbedder,
    bool Function()? downloadConsent,
    this.profile = GemmaModelProfile.standard,
    this.fallbackProfile = GemmaModelProfile.basic,
    this.embeddingEnabled = true,
    this.preferredBackend,
  }) : _installedProbe = isModelInstalled,
       _downloadInitializer = initializeForDownload,
       _activeModelLoader = loadActiveModel,
       _gatedModelInstaller = installModelForDownload,
       _gatedEmbedderInstaller = installEmbedderForDownload,
       _embeddingModel = loadedEmbedder,
       _downloadConsent = downloadConsent ?? hasDownloadConsent,
       _usesInjectedModelSeams =
           isModelInstalled != null || initializeForDownload != null,
       _spec = GemmaModelSpec.forProfile(profile);

  // ─────────────────────────────────────────────────────────────────────────
  // Yaşam döngüsü
  // ─────────────────────────────────────────────────────────────────────────

  /// Apple 4.2.3(ii): büyük model indirmesi yalnızca kullanıcının boyut +
  /// hücresel-veri uyarısıyla verdiği açık onaydan sonra başlayabilir. Onay
  /// bir kez verilir ve kalıcıdır (app_meta) — sonraki boot'larda
  /// [ensureReady] kaldığı yerden devam eder.
  static const String _kDownloadConsentMetaKey = 'gemmaDownloadConsentV1';

  static bool hasDownloadConsent() {
    try {
      return (HiveService.readAppMeta()?[_kDownloadConsentMetaKey] as bool?) ??
          false;
    } catch (_) {
      return false; // Hive hazır değilse güvenli taraf: indirme yok.
    }
  }

  static Future<void> grantDownloadConsent() async {
    try {
      final meta = HiveService.readAppMeta() ?? {};
      await HiveService.writeAppMeta({...meta, _kDownloadConsentMetaKey: true});
    } catch (_) {
      // Kalıcılaşamazsa bir dahaki sefere yeniden sorulur.
    }
  }

  /// Lazy init: model indir (gerekirse) + yükle. İdempotent ve tek-uçuş —
  /// eşzamanlı çağrılar aynı Future'ı paylaşır. ASLA patlamaz; başarısızlıkta
  /// `_loaded=false` kalır ve sonraki çağrılar güvenli boş döner.
  ///
  /// Onay kapısı: kullanıcı indirmeyi onaylamadan HİÇBİR
  /// isAvailable()/activeModel() çağrısı indirme tetikleyemez — Brain
  /// Settings ekranının açılışındaki status okuması dahil (4.2.3(ii)).
  Future<void> ensureReady() {
    if (!_initializing && _consentDeferred) {
      try {
        if (_downloadConsent()) _initFuture = null;
      } catch (_) {
        // Onay okunamazsa hazır modeli koru; yeni indirme başlatma.
      }
    }
    return _initFuture ??= _runInitAttempt();
  }

  Future<void> _runInitAttempt() async {
    _initializing = true;
    _consentDeferred = false;
    try {
      await _init();
    } finally {
      _initializing = false;
      if (!_loaded) _initFuture = null;
    }
  }

  /// [ensureReady] için açık alias (üst-katman okunabilirliği).
  Future<void> init() => ensureReady();

  Future<void> _init() async {
    ProviderSecret? downloadCredential;

    Future<T> withDownloadCredential<T>(
      Future<T> Function(String token) install,
    ) async {
      void requireConsent() {
        if (!_downloadConsent()) {
          _consentDeferred = true;
          throw StateError('modelDownloadConsentRequired');
        }
      }

      requireConsent();
      final secret = downloadCredential ??= await _credentialResolver(
        ProviderId.huggingFace,
      );
      requireConsent();
      return secret.use((token) {
        requireConsent();
        return install(token);
      });
    }

    try {
      var allowFurtherDownloads = true;
      if (!_loaded) {
        final installed = await _isInstalled(_spec, primary: true);
        if (installed) {
          _downloaded = true;
          _loaded = await _loadInstalled(_spec);
        } else {
          try {
            await withDownloadCredential<void>((token) async {
              final initializer = _downloadInitializer;
              if (initializer != null) {
                await initializer(token);
              } else {
                await FlutterGemma.installModel(
                  modelType: _spec.modelType,
                  fileType: _spec.fileType,
                ).fromNetwork(_spec.downloadUrl, token: token).install();
              }
            });
            _downloaded = true;
            _loaded = await _loadActive(_spec);
          } catch (_) {
            allowFurtherDownloads = false;
            _loaded = false;
          }
        }

        // Düşük-RAM fallback: kurulu modeli kimlik bilgisi olmadan aç.
        if (!_loaded && fallbackProfile != profile) {
          final fallback = GemmaModelSpec.forProfile(fallbackProfile);
          var loadedFallback = false;
          if (fallback.downloadUrl.isNotEmpty) {
            if (await _isInstalled(fallback)) {
              loadedFallback = await _loadInstalled(fallback);
            } else if (allowFurtherDownloads) {
              try {
                loadedFallback = await withDownloadCredential<bool>(
                  (token) => _installAndLoad(fallback, token),
                );
              } catch (_) {
                loadedFallback = false;
              }
            }
          }
          if (loadedFallback) {
            _spec = fallback;
            _loaded = true;
          }
        }
      }

      // EmbeddingGemma (RAG) — ana modelden BAĞIMSIZ; biri olmadan diğeri
      //    çalışabilir. Başarısızlık embed()'i sessizce devre dışı bırakır.
      if (embeddingEnabled && _embeddingModel == null) {
        if (!await _loadInstalledEmbedder() && allowFurtherDownloads) {
          try {
            await withDownloadCredential<void>(_installAndLoadEmbedder);
          } catch (_) {
            _embeddingModel = null;
          }
        }
      }
    } catch (_) {
      // İsteğe bağlı hazırlık hatası, çalışan inference modelini kapatmaz.
      if (_inferenceModel == null && !_usesInjectedModelSeams) {
        _loaded = false;
      }
    }
  }

  InferenceModelSpec _runtimeSpec(GemmaModelSpec spec) => InferenceModelSpec(
    name: FileNameUtils.getBaseName(
      Uri.parse(spec.downloadUrl).pathSegments.last,
    ),
    modelSource: ModelSource.network(spec.downloadUrl),
    modelType: spec.modelType,
    fileType: spec.fileType,
    replacePolicy: ModelReplacePolicy.keep,
  );

  EmbeddingModelSpec _runtimeEmbeddingSpec() => EmbeddingModelSpec(
    name: 'model',
    modelSource: ModelSource.network(_kEmbeddingGemmaModelUrl),
    tokenizerSource: ModelSource.network(_kEmbeddingGemmaTokenizerUrl),
    replacePolicy: ModelReplacePolicy.keep,
  );

  Future<bool> _isInstalled(GemmaModelSpec spec, {bool primary = false}) async {
    try {
      final probe = _installedProbe;
      if (probe != null) {
        // Enjekte edilen eski probe yalnız ana modelin durumunu tanımlar.
        return primary ? await probe() : false;
      }
      final manager = FlutterGemmaPlugin.instance.modelManager;
      await manager.ensureInitialized();
      return await manager.isModelInstalled(_runtimeSpec(spec));
    } catch (_) {
      return false;
    }
  }

  Future<bool> _loadInstalled(GemmaModelSpec spec) async {
    try {
      if (_activeModelLoader == null) {
        final manager = FlutterGemmaPlugin.instance.modelManager;
        await manager.ensureInitialized();
        final runtime = _runtimeSpec(spec);
        if (!await manager.isModelInstalled(runtime)) return false;
        // Yalnız yerel aktivasyon: bir dosya kaybolursa yükleyici hata verir.
        manager.setActiveModel(runtime);
      }
      return await _loadActive(spec);
    } catch (_) {
      return false;
    }
  }

  Future<bool> _loadInstalledEmbedder() async {
    try {
      final manager = FlutterGemmaPlugin.instance.modelManager;
      await manager.ensureInitialized();
      final runtime = _runtimeEmbeddingSpec();
      if (!await manager.isModelInstalled(runtime)) return false;
      manager.setActiveModel(runtime);
      _embeddingModel = await FlutterGemma.getActiveEmbedder(
        preferredBackend: lifeOsBackendFor(
          GemmaModelSpec.forProfile(profile),
          preferredBackend,
        ),
      );
      return _embeddingModel != null;
    } catch (_) {
      _embeddingModel = null;
      return false;
    }
  }

  /// Verilen spec'i (gerekirse) indirir, aktif yapar ve yükler.
  /// Başarıyı (`_inferenceModel != null`) döner; URL boşsa/hata olursa false.
  Future<bool> _installAndLoad(GemmaModelSpec spec, String token) async {
    if (spec.downloadUrl.isEmpty) return false;
    try {
      final injected = _gatedModelInstaller;
      if (injected != null) {
        final installed = await injected(spec, token);
        if (installed) _downloaded = true;
        return installed;
      }
      // İndir + aktif inference modeli olarak ayarla (idempotent: zaten
      // kuruluysa indirmeyi atlar, yine de aktif yapar).
      await FlutterGemma.installModel(
        modelType: spec.modelType,
        fileType: spec.fileType,
      ).fromNetwork(spec.downloadUrl, token: token).install();
      _downloaded = true;

      // Aktif modeli runtime parametreleriyle yükle (inference handle).
      _inferenceModel = await FlutterGemma.getActiveModel(
        maxTokens: spec.maxTokens,
        preferredBackend: lifeOsBackendFor(spec, preferredBackend),
        supportImage: spec.supportImage,
        supportAudio: spec.supportAudio,
      );
      return _inferenceModel != null;
    } catch (_) {
      return false;
    }
  }

  Future<bool> _loadActive(GemmaModelSpec spec) async {
    try {
      _downloaded = true;
      final injected = _activeModelLoader;
      if (injected != null) return await injected(spec);
      _inferenceModel = await FlutterGemma.getActiveModel(
        maxTokens: spec.maxTokens,
        preferredBackend: lifeOsBackendFor(spec, preferredBackend),
        supportImage: spec.supportImage,
        supportAudio: spec.supportAudio,
      );
      return _inferenceModel != null;
    } catch (_) {
      return false;
    }
  }

  /// EmbeddingGemma 300M'i (gerekirse) indirir + aktif embedder yapar + yükler.
  Future<void> _installAndLoadEmbedder(String token) async {
    try {
      final injected = _gatedEmbedderInstaller;
      if (injected != null) {
        await injected(token);
        return;
      }
      await FlutterGemma.installEmbedder()
          .modelFromNetwork(_kEmbeddingGemmaModelUrl, token: token)
          .tokenizerFromNetwork(_kEmbeddingGemmaTokenizerUrl, token: token)
          .install();
      _embeddingModel = await FlutterGemma.getActiveEmbedder(
        preferredBackend: lifeOsBackendFor(
          GemmaModelSpec.forProfile(profile),
          preferredBackend,
        ),
      );
    } catch (_) {
      _embeddingModel = null; // embed() güvenli boş döner
    }
  }

  /// Modeli ve embedder'ı serbest bırak.
  Future<void> dispose() async {
    try {
      await _inferenceModel?.close();
    } catch (_) {
      // yut
    }
    try {
      await _embeddingModel?.close();
    } catch (_) {
      // yut
    } finally {
      _inferenceModel = null;
      _embeddingModel = null;
      _loaded = false;
      _initFuture = null;
      _consentDeferred = false;
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  // LocalAiService
  // ─────────────────────────────────────────────────────────────────────────

  @override
  Future<bool> isAvailable() async {
    await ensureReady();
    return _downloaded &&
        _loaded &&
        (_inferenceModel != null || _usesInjectedModelSeams);
  }

  @override
  Future<AiModelInfo> activeModel() async {
    await ensureReady();
    if (!_loaded) return AiModelInfo.none;
    // v2 AI şeffaflığı (denetim 2026-07-29): kapasiteler STATİK spec'ten
    // geliyordu, çalışma zamanı gerçeğinden değil. `AiCapability.embed`
    // hiçbir profilde tanımlı DEĞİL — ama `embed()` gerçekten çalışıyor ve
    // beyin hücrelerinin indekslenmesi/soru-cevap dayanağı buna bağlı.
    // Sonuç: kullanıcı "anlamsal arama çalışıyor mu?" sorusunun cevabını
    // hiçbir yerde göremiyordu; grounded=false gördüğünde nedenini
    // bilemiyordu. Kapasite listesi artık gerçeği söylüyor.
    return AiModelInfo(
      modelId: _spec.modelId,
      tier: _spec.tier,
      downloaded: _downloaded,
      loaded: _loaded,
      capabilities: {
        ..._spec.capabilities,
        if (_embeddingModel != null) AiCapability.embed,
      },
    );
  }

  @override
  Future<String> generate(
    String prompt, {
    int maxTokens = 1024,
    double temperature = 0.7,
  }) async {
    if (!await isAvailable()) return '';
    final model = _inferenceModel;
    if (model == null) return '';
    InferenceModelSession? session;
    try {
      // Tek-atış üretim: oturum aç → sorgu ekle → yanıtı al → oturumu kapat.
      session = await model.createSession(
        temperature: temperature,
        topK: 40,
        topP: 0.95,
      );
      await session.addQueryChunk(Message.text(text: prompt, isUser: true));
      final out = await session.getResponse();
      return out;
      // NOT: flutter_gemma maxTokens'ı OTURUM değil MODEL düzeyinde alır
      // (getActiveModel.maxTokens). Çağrı-başı daha kısa çıktı için ya modeli o
      // tavanla yükle ya da çıktıyı üst katmanda kırp. `maxTokens` parametresi
      // imza uyumu için tutuluyor.
    } catch (_) {
      return '';
    } finally {
      try {
        await session?.close();
      } catch (_) {
        // yut
      }
    }
  }

  @override
  Future<List<double>> embed(String text) =>
      embedFor(text, purpose: EmbeddingPurpose.document);

  @override
  Future<List<double>> embedFor(
    String text, {
    required EmbeddingPurpose purpose,
  }) async {
    // Pasif embed() model indirme/yükleme ASLA tetiklemez: embedder hazır
    // değilse sadece boş dön. (Eski arka-plan unawaited(ensureReady()) kickoff'u
    // iOS sim'de multi-GB Gemma indirmesini başlatıp ilk-açılışı kilitliyordu —
    // sim-doğrulandı.) İndirme YALNIZCA açık kullanıcı aksiyonuyla başlar
    // (brain settings UI → isAvailable()/ensureReady()); model yüklendikten
    // sonra embed() gerçek vektör döndürür.
    final embedder = _embeddingModel;
    if (!embeddingEnabled || embedder == null) {
      // Embedder ana inference model'den AYRI; yokken RAG semantik arama devre
      // dışı. (HF token/indirme yoksa _installAndLoadEmbedder sessizce atlar.)
      return const [];
    }
    try {
      // The locked SDK adds the canonical prefix exactly once. Keep raw text
      // unchanged here; query and document tasks are intentionally distinct.
      final vector = await embedder.generateEmbedding(
        text,
        taskType: switch (purpose) {
          EmbeddingPurpose.document => TaskType.retrievalDocument,
          EmbeddingPurpose.query => TaskType.retrievalQuery,
        },
      );
      return vector;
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
    final model = _inferenceModel;
    if (model == null) return const {};

    final supportsFunctionCalls = _spec.capabilities.contains(
      AiCapability.functionCall,
    );

    try {
      if (supportsFunctionCalls) {
        // GERÇEK function-calling yolu (Gemma 4 native tool tokens).
        // jsonSchema → tek "extract" Tool'a sar; modeli ZORUNLU tool moduyla
        // çalıştır ve akıştan FunctionCallResponse.args'ı yakala. Structured
        // yanıt yalnız InferenceChat akışında (generateChatResponseAsync) gelir;
        // ham session yalnız düz metin döndürür — bu yüzden Chat kullanıyoruz.
        final tool = Tool(
          name: 'extract',
          description:
              'Verilen metinden istenen yapılandırılmış alanları çıkar.',
          parameters: jsonSchema,
        );
        InferenceChat? chat;
        try {
          chat = await model.createChat(
            temperature: 0.2,
            topK: 40,
            tools: [tool],
            supportsFunctionCalls: true,
            modelType: _spec.modelType,
            toolChoice: ToolChoice.required,
          );
          await chat.addQuery(Message.text(text: prompt, isUser: true));

          Map<String, Object?> args = const {};
          await for (final r in chat.generateChatResponseAsync()) {
            if (r is FunctionCallResponse) {
              args = Map<String, Object?>.from(r.args);
              break;
            }
            if (r is ParallelFunctionCallResponse && r.calls.isNotEmpty) {
              args = Map<String, Object?>.from(r.calls.first.args);
              break;
            }
          }
          if (args.isNotEmpty) return args;
          // Model tool çağırmadıysa (boş geldiyse) JSON-parse fallback'e düş.
        } finally {
          try {
            await chat?.session.close();
          } catch (_) {
            // yut
          }
        }
      }

      // FALLBACK: function-calling yoksa/boş geldiyse → JSON iste + ham çıktıyı
      // parse et. Şema, modele JSON-only kısıt olarak verilir; serbest çıktıya
      // güvenme, sadece geçerli JSON-object kabul edilir.
      final guided = _jsonOnlyPrompt(prompt, jsonSchema);
      final raw = await generate(guided, maxTokens: 1024, temperature: 0.2);
      return _tryParseJsonObject(raw);
    } catch (_) {
      return const {};
    }
  }

  @override
  Future<String> transcribe(String audioPath, {String locale = 'tr-TR'}) async {
    // This local-model path requires actual audio/transcribe capabilities.
    // The optional BCP47 locale is only a prompt hint; native recognizer
    // availability and per-language recognition quality are separate concerns.
    if (!await isAvailable()) return '';
    final model = _inferenceModel;
    if (model == null) return '';
    if (!_spec.supportAudio ||
        !_spec.capabilities.contains(AiCapability.transcribe)) {
      // Bu tier'da native ses yok; transkripsiyon üst-katman platform STT'de.
      return '';
    }
    InferenceModelSession? session;
    try {
      final bytes = await File(audioPath).readAsBytes();
      session = await model.createSession(
        temperature: 0.2,
        topK: 1,
        enableAudioModality: true,
      );
      await session.addQueryChunk(
        Message.withAudio(
          text: 'Bu sesi olduğu gibi metne dök ($locale).',
          audioBytes: Uint8List.fromList(bytes),
          isUser: true,
        ),
      );
      final out = await session.getResponse();
      return out;
    } catch (_) {
      return '';
    } finally {
      try {
        await session?.close();
      } catch (_) {
        // yut
      }
    }
  }

  @override
  Future<String> describeImage(String imagePath, String prompt) async {
    if (!await isAvailable()) return '';
    final model = _inferenceModel;
    if (model == null) return '';
    if (!_spec.supportImage ||
        !_spec.capabilities.contains(AiCapability.vision)) {
      // Çok-modlu olmayan modelde görsel yok. Üst katman bunu bilmeli (yalnız
      // metin tier'da fotoğraf akışı kapalı).
      return '';
    }
    InferenceModelSession? session;
    try {
      // Gemma 4 multimodal — görseli byte olarak Message'a ekle.
      final bytes = await File(imagePath).readAsBytes();
      session = await model.createSession(
        temperature: 0.4,
        topK: 40,
        enableVisionModality: true,
      );
      await session.addQueryChunk(
        Message.withImage(
          text: prompt,
          imageBytes: Uint8List.fromList(bytes),
          isUser: true,
        ),
      );
      final out = await session.getResponse();
      return out; // SADECE yemek-sınıfı + porsiyon-kategorisi (kaba).
    } catch (_) {
      return '';
    } finally {
      try {
        await session?.close();
      } catch (_) {
        // yut
      }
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
