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

/// Simulator detection from the process executable path / environment.
bool isIosSimulatorProcess({
  String? resolvedExecutable,
  Map<String, String>? environment,
}) {
  final exe = resolvedExecutable ?? Platform.resolvedExecutable;
  final env = environment ?? Platform.environment;
  return env.containsKey('SIMULATOR_DEVICE_NAME') ||
      exe.contains('/CoreSimulator/Devices/');
}

/// Only the keychain "missing entitlement" status code (-34018).
@visibleForTesting
bool isKeychainEntitlementError(Object e) => e.toString().contains('-34018');

final Map<FlutterSecureStorage, Future<bool>> _cache =
    Map<FlutterSecureStorage, Future<bool>>.identity();

/// Test hook: forces the gate result so wiring in EncryptionKeyManager and
/// HiveEncryptionService can be exercised on a non-iOS test host.
@visibleForTesting
bool? iosSimulatorKeychainOverride;

/// Clears the per-storage result cache (tests).
@visibleForTesting
void resetIosSimulatorKeychainCache() {
  _cache.clear();
  iosSimulatorKeychainOverride = null;
}

/// True when the keychain is unusable because this is an unsigned simulator
/// debug build. Cached per [storage] instance. All environment inputs are
/// injectable for tests; defaults are the production values.
Future<bool> iosSimulatorKeychainUnavailable(
  FlutterSecureStorage storage, {
  bool? isDebug,
  bool? isIos,
  bool? isSimulator,
  Future<void> Function()? probe,
}) {
  final forced = iosSimulatorKeychainOverride;
  if (forced != null) return Future.value(forced);
  final gate =
      (isDebug ?? kDebugMode) &&
      (isIos ?? Platform.isIOS) &&
      (isSimulator ?? isIosSimulatorProcess());
  if (!gate) return Future.value(false);
  return _cache[storage] ??= () async {
    try {
      await (probe ?? () => storage.read(key: 'lifeos_entitlement_check'))();
      return false;
    } catch (e) {
      return isKeychainEntitlementError(e);
    }
  }();
}
