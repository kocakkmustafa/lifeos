class AiConfig {
  static const String apiKey =
      String.fromEnvironment('GEMINI_API_KEY', defaultValue: '');
  static const String modelName =
      String.fromEnvironment('GEMINI_MODEL', defaultValue: 'gemini-1.5-flash');

  /// Compile-time kill switch for ALL cloud AI (Gemini) traffic.
  ///
  /// Store build'leri bununla KAPALI çıkar: Apple 5.1.2(i) (Kasım 2025),
  /// kişisel verinin üçüncü taraf AI'ya gönderilmesinden önce açık kullanıcı
  /// onayı + nereye gittiğinin beyanını şart koşar — LifeOS'ta henüz böyle
  /// bir consent akışı yok ve Gemini prompt'ları kimlik bağlamı (yaş,
  /// rahatsızlıklar, ilaçlar) içeriyor. Consent ekranı gelene kadar tüm LLM
  /// çağrıları cihazda kalır (Gemma / Foundation Models). Yerel testte açmak
  /// için: --dart-define=ENABLE_CLOUD_AI=true (+ GEMINI_API_KEY).
  static const bool cloudAiEnabled =
      bool.fromEnvironment('ENABLE_CLOUD_AI', defaultValue: false);

  static bool get isConfigured => cloudAiEnabled && apiKey.isNotEmpty;
}
