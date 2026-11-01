import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/security/app_lock.dart';
import 'package:lifeos/core/security/local_auth_app_lock_impl.dart';

/// Uygulama kilidi doğrulayıcısı. Yalnız iOS ve Android'de gerçek; diğer
/// platformlarda ayar devre dışı görünür.
final appLockAuthenticatorProvider = Provider<AppLockAuthenticator>((ref) {
  if (!kIsWeb && (Platform.isIOS || Platform.isAndroid)) {
    return LocalAuthAppLockAuthenticator();
  }
  return const UnavailableAppLockAuthenticator();
});
