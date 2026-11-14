import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// iOS Simulator DEBUG-only keychain probe (LIFE-QA-08).
///
/// `flutter build ios --simulator --no-codesign` (see holding/bin/sim-yukle.sh)
/// yields a Runner without the `keychain-access-groups` entitlement, so every
/// Keychain call fails with -34018. The dev fallbacks may engage ONLY when all
/// hold: debug build, iOS, running inside a simulator, and the keychain really
/// reports -34018. Device and release builds never reach the fallback.
bool _isIosSimulatorDebug() =>
    kDebugMode &&
    Platform.isIOS &&
    (Platform.environment.containsKey('SIMULATOR_DEVICE_NAME') ||
        Platform.resolvedExecutable.contains('/CoreSimulator/Devices/'));

@visibleForTesting
bool isKeychainEntitlementError(Object e) {
  final s = e.toString();
  return s.contains('-34018') || s.contains('entitlement');
}

Future<bool>? _cached;

/// True when the keychain is unusable because this is an unsigned simulator
/// debug build. Result is cached for the process.
Future<bool> iosSimulatorKeychainUnavailable(FlutterSecureStorage storage) {
  if (!_isIosSimulatorDebug()) return Future.value(false);
  return _cached ??= () async {
    try {
      await storage.read(key: 'lifeos_entitlement_check');
      return false;
    } catch (e) {
      return isKeychainEntitlementError(e);
    }
  }();
}
