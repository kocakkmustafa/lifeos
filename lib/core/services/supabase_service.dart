import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:lifeos/config/supabase_config.dart';
import 'package:lifeos/core/services/secure_local_storage.dart';

class SupabaseService {
  static bool _initialized = false;

  static bool get isConfigured => SupabaseConfig.isConfigured;

  static Future<bool> initialize() async {
    if (_initialized) return true;
    if (!isConfigured) return false;
    try {
      Supabase.instance.client;
      _initialized = true;
      return true;
    } catch (_) {}
    await Supabase.initialize(
      url: SupabaseConfig.supabaseUrl,
      // anonKey was renamed to publishableKey in supabase_flutter 2.15 (same value).
      publishableKey: SupabaseConfig.supabaseAnonKey,
      // PKCE auth flow + session token stored in the platform keychain /
      // encrypted Keystore instead of plaintext SharedPreferences.
      authOptions: const FlutterAuthClientOptions(
        authFlowType: AuthFlowType.pkce,
        localStorage: SecureLocalStorage(),
      ),
    );
    _initialized = true;
    return true;
  }

  static bool get isReady => _initialized;

  static SupabaseClient? get clientOrNull {
    if (!_initialized) return null;
    try {
      return Supabase.instance.client;
    } catch (_) {
      return null;
    }
  }

  static SupabaseClient get client => Supabase.instance.client;
}
