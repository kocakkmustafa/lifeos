import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:lifeos/config/supabase_config.dart';
import 'package:lifeos/core/auth/auth_link.dart';
import 'package:lifeos/core/privacy/start_network_gate.dart';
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
      url: SupabaseConfig.url,
      // anonKey was renamed to publishableKey in supabase_flutter 2.15 (same value).
      publishableKey: SupabaseConfig.anonKey,
      authOptions: authOptions,
      // The stored session is restored locally at once (the consent record
      // belongs to its account); every request waits for the consent read.
      httpClient: StartGatedHttpClient(),
    );
    _initialized = true;
    return true;
  }

  /// Forgets the client so that a test can start the app again.
  @visibleForTesting
  static Future<void> debugReset() async {
    if (_initialized) await Supabase.instance.dispose();
    _initialized = false;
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
