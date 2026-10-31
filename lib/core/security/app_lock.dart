import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Uygulama kilidi (F5.1, docs/design/anlati-alan-mentor.md §10).
///
/// Kilit bir ERİŞİM katmanıdır, şifreleme değildir: veriler zaten Hive AES ve
/// sqlite3mc ile cihazda şifreli. Bu yüzden cihazda kimlik doğrulama kalmazsa
/// (biyometri ve parola kaldırıldıysa) kilit kullanıcıyı kendi verisinden
/// kilitlemez; açık kalır ve ayar yine görünür.
enum AppLockOutcome { success, failed, unavailable }

abstract interface class AppLockAuthenticator {
  /// Cihaz biyometri ya da cihaz parolası ile doğrulama yapabiliyor mu?
  Future<bool> canAuthenticate();

  /// Sistem doğrulama penceresini açar. [reason] kullanıcıya gösterilir.
  Future<AppLockOutcome> authenticate(String reason);
}

/// Desteklenmeyen platformlar ve testler için: hiçbir zaman doğrulayamaz.
class UnavailableAppLockAuthenticator implements AppLockAuthenticator {
  const UnavailableAppLockAuthenticator();

  @override
  Future<bool> canAuthenticate() async => false;

  @override
  Future<AppLockOutcome> authenticate(String reason) async =>
      AppLockOutcome.unavailable;
}

/// Arka planda bu süreden uzun kalınca dönüşte yeniden kilitlenir.
const Duration kAppLockGrace = Duration(seconds: 30);

/// Kilit tercihi. Hassas veri değildir (yalnız bir anahtar); cihaz tercihi
/// olarak SharedPreferences'ta durur.
class AppLockPreferences extends AsyncNotifier<bool> {
  static const String key = 'app_lock.enabled';

  @override
  Future<bool> build() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(key) ?? false;
  }

  Future<void> setEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    if (!await prefs.setBool(key, enabled)) {
      throw StateError('App lock preference was not saved');
    }
    state = AsyncData(enabled);
  }
}

/// Okuma hatası (ör. eklenti yok) yeniden denenmez; kapı hata durumunu
/// "kilit kapalı" sayar. Kilit erişim katmanıdır, veri zaten şifrelidir.
final appLockEnabledProvider = AsyncNotifierProvider<AppLockPreferences, bool>(
  AppLockPreferences.new,
  retry: (_, _) => null,
);
