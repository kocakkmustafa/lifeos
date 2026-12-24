import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:lifeos/config/supabase_config.dart';
import 'package:lifeos/core/auth/auth_link.dart';
import 'package:lifeos/core/privacy/start_network_gate.dart';
import 'package:lifeos/core/services/auth_call_limit.dart';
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

  /// [initialize] gibi, ama saklanan oturum okunamadıysa da biter: istemci
  /// vardır ve sonraki başarılı okumayı dinleyicilerine bildirir. İstemci hiç
  /// kurulamadıysa hata verir.
  static Future<void> initializeClient() async {
    try {
      await initialize();
    } catch (_) {
      try {
        client;
        return;
      } catch (_) {}
      rethrow;
    }
  }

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
    if (_initialized && !_sessionReadFailed) return true;
    if (!isConfigured) return false;
    SupabaseClient? existing;
    try {
      existing = Supabase.instance.client;
    } catch (_) {}
    if (existing != null) {
      _initialized = true;
      if (_sessionReadFailed) {
        // Still unreadable: the client works, `sessionReady` stays false.
        try {
          await trackSessionRead(() => _readSessionAgain(existing!));
        } catch (_) {}
      }
      return true;
    }
    await trackSessionRead(
      () => Supabase.initialize(
        url: SupabaseConfig.url,
        // anonKey was renamed to publishableKey in supabase_flutter 2.15 (same value).
        publishableKey: SupabaseConfig.anonKey,
        authOptions: authOptions,
        // The stored session is restored locally at once (the consent record
        // belongs to its account); every request waits for the consent read.
        // A sign-in the form gave up on is dropped unread (L2-117).
        httpClient: AbandonableAuthHttpClient(StartGatedHttpClient()),
      ),
    );
    _initialized = true;
    return true;
  }

  /// Açılışta okunamayan oturumu aynı istemciye yükler: dinleyiciler bağlı
  /// kalır. Bu arada oturum açan hesabın yerine geçmez.
  static Future<void> _readSessionAgain(SupabaseClient client) async {
    final stored = await authOptions.localStorage!.accessToken();
    if (client.auth.currentSession != null) return;
    try {
      if (stored == null) throw const FormatException('no stored session');
      await client.auth.setInitialSession(stored);
    } catch (_) {
      // Bozuk kaydı SDK bekleyerek temizler; o arada oturum açan kalır.
      if (client.auth.currentSession != null) return;
      // Kayıt yok ya da bozuk: SDK açılışındaki gibi "oturum yok" bildirilir.
      // ignore: invalid_use_of_internal_member
      client.auth.notifyAllSubscribers(AuthChangeEvent.initialSession);
      return;
    }
    // SDK açılışındaki gibi: süresi dolduysa arkada yenilenir.
    client.auth.recoverSession(stored).ignore();
  }

  /// Bir e-posta bağlantısını harcayan istemci (L2-118): oturumu [app]
  /// istemcisine yazmaz, saklamaz, yenilemez.
  static GoTrueClient linkClient(SupabaseClient app) => GoTrueClient(
    url: '${SupabaseConfig.url}/auth/v1',
    headers: {...app.auth.headers},
    autoRefreshToken: false,
    httpClient: StartGatedHttpClient(),
  );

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

  /// Forgets the client so that a test can start the app again.
  @visibleForTesting
  static Future<void> debugReset() async {
    if (_initialized) await Supabase.instance.dispose();
    _initialized = false;
    _sessionReadFailed = false;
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
