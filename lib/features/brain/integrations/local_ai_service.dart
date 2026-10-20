import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Cihaz-içi AI yeteneklerinin TEK soyutlaması.
///
/// Risk mitigasyonu (Stage-1 araştırma): model dünyası aylar içinde eskiyor
/// (Gemma 3→4 örneği). Tüm yükleme/üretim/embedding/STT/vizyon/function-call
/// bu arayüzün arkasında toplanır → motor değişimi tek dosyada olur.
///
/// Gerçek implementasyon Faz 1'de gelir: `flutter_gemma` + Gemma 4 E2B/E4B
/// (çok-modlu) + EmbeddingGemma 300M + platform STT. Şimdilik
/// [LocalAiServiceStub] ile uygulama derlenir/çalışır (model yokken zarif düşer).
enum AiCapability { generate, embed, functionCall, transcribe, vision }

/// Retrieval inputs need different model prompts. Never prepend these in UI.
enum EmbeddingPurpose { document, query }

/// Optional purpose-aware embedding capability; document API stays compatible.
/// Production retrieval also needs a verified document-space identity before
/// it may compare persisted vectors; purpose alone does not establish that.
abstract interface class PurposefulEmbeddingService {
  Future<List<double>> embedFor(
    String text, {
    required EmbeddingPurpose purpose,
  });
}

/// Cihaz sınıfına göre seçilen aktif metin/çok-modlu motor.
enum AiTier {
  /// ≤4GB: yalnız metin (Gemma 3 1B/270M), çok-modlu kapalı.
  basic,

  /// 6GB: Gemma 4 E2B + RAG.
  standard,

  /// 8GB+/NPU: Gemma 4 E4B tam çok-modlu.
  full,

  /// Model henüz indirilmedi/yüklenmedi.
  none,
}

class AiModelInfo {
  final String modelId; // 'gemma-4-e2b', 'gemma-3-1b'...
  final AiTier tier;
  final bool downloaded;
  final bool loaded;
  final Set<AiCapability> capabilities;

  const AiModelInfo({
    required this.modelId,
    required this.tier,
    required this.downloaded,
    required this.loaded,
    this.capabilities = const {},
  });

  static const none = AiModelInfo(
    modelId: 'none',
    tier: AiTier.none,
    downloaded: false,
    loaded: false,
  );
}

abstract class LocalAiService {
  /// Cihaz + model gerçekten hazır mı (yoksa çağrılar güvenli boş döner).
  Future<bool> isAvailable();

  Future<AiModelInfo> activeModel();

  /// Serbest üretim. Türkçe kalite riski → çağıran şablon/slot + kural-doğrulama
  /// uygular; ham serbest çıktıya güvenme.
  Future<String> generate(
    String prompt, {
    int maxTokens = 1024,
    double temperature = 0.7,
  });

  /// EmbeddingGemma 300M — anlamsal bağ/RAG için vektör.
  Future<List<double>> embed(String text);

  /// Function-calling ile yapılandırılmış çıkarım (Z-rapor → JSON entity).
  /// [jsonSchema] beklenen şema; dönen Map güven/doğrulamadan geçirilmeli.
  Future<Map<String, Object?>> extractStructured(
    String prompt,
    Map<String, Object?> jsonSchema,
  );

  /// Audio -> text for a capable local model. Optional [locale] is a BCP47
  /// language hint (callers pass the app's Locale.toLanguageTag()); it is not
  /// an OS recognizer locale ID or proof of per-language model capability.
  /// Platform speech recognition belongs to VoiceRecordingService separately.
  Future<String> transcribe(String audioPath, {String locale = 'tr-TR'});

  /// Yemek fotoğrafı → SADECE 'yemek-sınıfı + porsiyon-kategorisi' (kaba,
  /// düzenlenebilir). Besin DEĞERLERİ buradan ÇIKMAZ — food-DB'den gelir.
  Future<String> describeImage(String imagePath, String prompt);
}

/// Model yokken güvenli no-op — uygulama cihaz/model olmadan da derlenir/çalışır
/// (HealthPlatformServiceStub deseni). Faz 1'de flutter_gemma impl'i override eder.
class LocalAiServiceStub implements LocalAiService {
  const LocalAiServiceStub();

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

/// DI'da Faz 1'de gerçek flutter_gemma implementasyonuyla override edilir
/// (healthPlatformServiceProvider deseni).
final localAiServiceProvider = Provider<LocalAiService>(
  (ref) => const LocalAiServiceStub(),
);
