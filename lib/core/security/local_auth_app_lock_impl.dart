import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';

import 'package:lifeos/core/security/app_lock.dart';

/// iOS (Face ID / Touch ID / parola) ve Android (BiometricPrompt / cihaz
/// kimlik bilgisi) için [AppLockAuthenticator]. Yalnız `lib/app/di` örnekler.
class LocalAuthAppLockAuthenticator implements AppLockAuthenticator {
  LocalAuthAppLockAuthenticator([LocalAuthentication? auth])
    : _auth = auth ?? LocalAuthentication();

  final LocalAuthentication _auth;

  @override
  Future<bool> canAuthenticate() async {
    try {
      return await _auth.isDeviceSupported();
    } on PlatformException {
      return false;
    } on LocalAuthException {
      return false;
    }
  }

  @override
  Future<AppLockOutcome> authenticate(String reason) async {
    try {
      final ok = await _auth.authenticate(
        localizedReason: reason,
        // Biyometri yoksa cihaz parolasına düşer; kullanıcı kilitlenmez.
        biometricOnly: false,
        persistAcrossBackgrounding: true,
      );
      return ok ? AppLockOutcome.success : AppLockOutcome.failed;
    } on LocalAuthException catch (e) {
      switch (e.code) {
        case LocalAuthExceptionCode.noCredentialsSet:
        case LocalAuthExceptionCode.noBiometricHardware:
        case LocalAuthExceptionCode.noBiometricsEnrolled:
          return AppLockOutcome.unavailable;
        default:
          return AppLockOutcome.failed;
      }
    } on PlatformException {
      return AppLockOutcome.failed;
    }
  }
}
