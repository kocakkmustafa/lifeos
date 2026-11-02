// FK7 — hızlı kayıt bağlantısı ve tek seferlik ses isteği.
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/features/today/domain/quick_capture_launch.dart';

void main() {
  nativeSurfaceTests();
  test('yalnız lifeos://capture?voice=1 sesli kaydı açar', () {
    expect(isVoiceCaptureUri(Uri.parse(kQuickCaptureUri)), isTrue);
    expect(
      isVoiceCaptureUri(Uri.parse('lifeos://capture?voice=1&homeWidget')),
      isTrue,
    );
    expect(isVoiceCaptureUri(Uri.parse('lifeos://capture')), isFalse);
    expect(isVoiceCaptureUri(Uri.parse('io.supabase.lifeos://reset')), isFalse);
    expect(isVoiceCaptureUri(null), isFalse);
  });

  test('istek bir kez tüketilir', () {
    final c = ProviderContainer();
    addTearDown(c.dispose);
    final n = c.read(voiceCaptureRequestProvider.notifier);
    expect(n.pending, isFalse);
    n.request();
    expect(n.pending, isTrue);
    expect(n.consume(), isTrue);
    expect(n.consume(), isFalse);
    n.request();
    expect(n.consume(), isTrue);
  });
}

// FK7 native uçlar: iki widget aynı bağlantıyı açar; iOS köprüsü yalnız
// `lifeos://capture` alır; Android `lifeos://` şemasını dışarıya açmaz.
void nativeSurfaceTests() {
  test('Anlat widget\'ları kQuickCaptureUri açar', () {
    final swift = File(
      'ios/LifeOSWidget/LifeOSTodayWidget.swift',
    ).readAsStringSync();
    expect(swift, contains('URL(string: "$kQuickCaptureUri")'));
    expect(
      File('ios/LifeOSWidget/LifeOSWidgetBundle.swift').readAsStringSync(),
      contains('LifeOSTellWidget()'),
    );
    final kotlin = File(
      'android/app/src/main/kotlin/com/mustafakaankocak/lifeos/TellWidgetProvider.kt',
    ).readAsStringSync();
    expect(kotlin, contains('Uri.parse("$kQuickCaptureUri")'));
  });

  test('iOS köprüsü yalnız lifeos://capture alır; şema kayıtlı', () {
    final app = File('ios/Runner/AppDelegate.swift').readAsStringSync();
    final bridge = app.substring(app.indexOf('class QuickCaptureBridge'));
    expect(bridge, contains(r'$0.scheme == "lifeos" && $0.host == "capture"'));
    expect(
      File('ios/Runner/Info.plist').readAsStringSync(),
      contains('<string>lifeos</string>'),
    );
  });

  test('Android lifeos:// şemasını dışarıya açmaz', () {
    final manifest = File(
      'android/app/src/main/AndroidManifest.xml',
    ).readAsStringSync();
    expect(manifest, contains('.TellWidgetProvider'));
    expect(manifest, isNot(contains('android:scheme="lifeos"')));
  });

  test(
    'Android hızlı ayar kutucuğu aynı bağlantıyı açar, yalnız sistem bağlar',
    () {
      final tile = File(
        'android/app/src/main/kotlin/com/mustafakaankocak/lifeos/TellTileService.kt',
      ).readAsStringSync();
      expect(tile, contains('Uri.parse("$kQuickCaptureUri")'));
      expect(tile, contains('HOME_WIDGET_LAUNCH_ACTION'));
      final manifest = File(
        'android/app/src/main/AndroidManifest.xml',
      ).readAsStringSync();
      final service = manifest.substring(manifest.indexOf('.TellTileService'));
      expect(
        service.substring(0, service.indexOf('</service>')),
        allOf(
          contains('android.permission.BIND_QUICK_SETTINGS_TILE'),
          contains('android.service.quicksettings.action.QS_TILE'),
        ),
      );
    },
  );

  test('iOS Kısayollar/Siri eylemi köprüyü çağırır; başlık 14 dilde', () {
    final app = File('ios/Runner/AppDelegate.swift').readAsStringSync();
    final intent = app.substring(app.indexOf('struct TellLifeOSIntent'));
    expect(intent, contains('openAppWhenRun = true'));
    expect(intent, contains('QuickCaptureBridge.requestFromShortcut()'));
    expect(app, contains('static let captureUrl = "$kQuickCaptureUri"'));
    final dirs = Directory('ios/Runner')
        .listSync()
        .whereType<Directory>()
        .where(
          (d) => d.path.endsWith('.lproj') && !d.path.endsWith('Base.lproj'),
        );
    expect(dirs.length, 14);
    for (final d in dirs) {
      final strings = File('${d.path}/InfoPlist.strings').readAsStringSync();
      for (final k in [
        'TellIntentTitle',
        'TellIntentDescription',
        'TellIntentShortTitle',
      ]) {
        expect(strings, contains('"$k"'), reason: '${d.path} $k');
      }
    }
  });
}
