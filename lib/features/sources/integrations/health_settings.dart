import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart'
    show openAppSettings;

/// L2-153: opens the settings where the person can allow health data after a
/// refused request. On Android 13 and older Health Connect is an app of its
/// own with its own settings; `HealthConnectSettings.kt` opens them and
/// answers true. On Android 14 and newer, without that app, and on the iPhone
/// the settings page of this app opens.
Future<bool> openHealthSettings({
  Future<bool> Function() appSettings = openAppSettings,
}) async {
  if (defaultTargetPlatform == TargetPlatform.android) {
    try {
      if (await healthSettingsChannel.invokeMethod<bool>('open') ?? false) {
        return true;
      }
    } on Object {
      // No answer from the phone: the settings page of the app stays the way.
    }
  }
  return appSettings();
}

/// The channel of `HealthConnectSettings.kt`.
@visibleForTesting
const healthSettingsChannel = MethodChannel('lifeos.health_connect_settings');
