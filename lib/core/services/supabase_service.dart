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

  static Future<bool>? _initializing;
  static bool _sessionReadFailed = false;

  /// Süren kurulum paylaşılır: açılıştaki ertelenmiş çağrı ile ona yetişen bir
  /// e-posta bağlantısı (L2-118) SDK'yı iki kez kurmaz.
  static Future<bool> initialize() =>
      _initializing ??= _initialize().whenComplete(() => _initializing = null);

  /// Saklanan oturum okundu mu? SDK istemcisi, oturum anahtarlıktan okunmadan
  /// ÖNCE var olur; okuma hata verirse "kimse oturum açmamış" görünür ama
  /// bilinmiyordur. Hesap değiştirecek iş yalnız `true` iken başlar.
  static Future<bool> sessionReady() async {
    if (isConfigured) {
      try {
        await initialize();
      } catch (_) {
        return false;
      }
    }
    if (_sessionReadFailed) return false;
    try {
      Supabase.instance.client;
      return true;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> _initialize() async {
    if (_initialized) return true;
    if (!isConfigured) return false;
    try {
      Supabase.instance.client;
      _initialized = true;
      return true;
    } catch (_) {}
    await trackSessionRead(
      () => Supabase.initialize(
        url: SupabaseConfig.supabaseUrl,
        // anonKey was renamed to publishableKey in supabase_flutter 2.15 (same value).
        publishableKey: SupabaseConfig.supabaseAnonKey,
        authOptions: authOptions,
      ),
    );
    _initialized = true;
    return true;
  }

  @visibleForTesting
  static Future<void> trackSessionRead(Future<Object?> Function() start) async {
    try {
      await start();
      _sessionReadFailed = false;
    } catch (_) {
      _sessionReadFailed = true;
      rethrow;
    }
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
