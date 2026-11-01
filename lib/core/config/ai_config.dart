/// Provider credentials, models, prices and user quotas live only on the server.
class AiConfig {
  static const gatewayEnabled = bool.fromEnvironment(
    'ENABLE_AI_GATEWAY',
    defaultValue: false,
  );
  // Closed compatibility surface: old build defines can no longer enable direct
  // provider traffic or inject a provider key into this Dart configuration.
  static const cloudAiEnabled = false;
  static const apiKey = '';
  static const modelName = '';
  static bool get isConfigured => false;
}
