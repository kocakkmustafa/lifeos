import 'package:flutter/foundation.dart' show visibleForTesting;

class SupabaseConfig {
  const SupabaseConfig._();

  static const supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: '',
  );
  static const supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: '',
  );

  /// Test builds carry no URL; the start tests set a fake one here.
  @visibleForTesting
  static ({String url, String key})? debugOverride;

  static String get url => debugOverride?.url ?? supabaseUrl;
  static String get anonKey => debugOverride?.key ?? supabaseAnonKey;

  static bool get isConfigured => url.isNotEmpty && anonKey.isNotEmpty;
}
