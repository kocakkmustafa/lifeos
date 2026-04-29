class AiConfig {
  static const String apiKey =
      String.fromEnvironment('GEMINI_API_KEY', defaultValue: '');
  static const String modelName =
      String.fromEnvironment('GEMINI_MODEL', defaultValue: 'gemini-1.5-flash');

  static bool get isConfigured => apiKey.isNotEmpty;
}
