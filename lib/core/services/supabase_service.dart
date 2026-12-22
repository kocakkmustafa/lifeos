import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:lifeos/config/supabase_config.dart';
import 'package:lifeos/core/auth/auth_link.dart';
import 'package:lifeos/core/services/secure_local_storage.dart';

class SupabaseService {
  static bool _initialized = false;

  /// PKCE auth flow + session token stored in the platform keychain /
  /// encrypted Keystore instead of plaintext SharedPreferences.
  @visibleForTesting
  static const authOptions = FlutterAuthClientOptions(
    authFlowType: AuthFlowType.pkce,
    localStorage: SecureLocalStorage(),
    // Hazır oturum taşıyan ya da https bağlantı hesabı değiştiremez (L2-118).
    detectSessionInUriPredicate: isAuthCallbackLink,
  );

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
      authOptions: authOptions,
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
