// L2-153 — after a refused request "Open settings" leads to the settings where
// health access can be given: Health Connect's own on Android 13 and older,
// the settings page of the app everywhere else. The phone's answer is a
// stand-in; which intent goes out per Android version is tested in
// HealthConnectSettingsTest.kt (run by CI through Gradle).
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/application/sources/health_source_connect.dart';
import 'package:lifeos/application/sources/source_strip.dart';
import 'package:lifeos/domain/sources/source_adapter.dart'
    show SourceCancelFlag;
import 'package:lifeos/domain/sources/source_types.dart';
import 'package:lifeos/features/sources/health_source_connect_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';

const _healthConnect = MethodChannel('lifeos.health_connect_settings');
const _appPage = MethodChannel('flutter.baseflow.com/permissions/methods');

/// A source whose request the person refused.
class _RefusedWay implements HealthSourceConnect {
  @override
  Future<SourceStatus?> status(SourceId id) async => null;

  @override
  Future<HealthReadChoice> choice(SourceId id) async =>
      const HealthReadChoice(offered: ['sleep'], types: {'sleep'}, days: 7);

  @override
  Future<HealthConnectRead> connect(
    SourceId id, {
    Set<String>? types,
    int? days,
    SourceCancelFlag? cancel,
  }) async => HealthConnectRead(
    sourceId: id,
    batch: SourceBatch(
      ownerRef: 'acct:a',
      status: SourceStatus(sourceId: id, state: SourceState.refused),
      items: const [],
    ),
  );

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

void main() {
  final opened = <String>[];

  /// [answer]: what the phone says to `open`.
  void phone(Future<Object?> Function() answer) {
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(_healthConnect, (call) {
      opened.add('health connect: ${call.method}');
      return answer();
    });
    messenger.setMockMethodCallHandler(_appPage, (call) async {
      opened.add('app page: ${call.method}');
      return true;
    });
    addTearDown(() {
      messenger.setMockMethodCallHandler(_healthConnect, null);
      messenger.setMockMethodCallHandler(_appPage, null);
    });
  }

  setUp(opened.clear);

  Future<void> tapOpenSettings(WidgetTester t, String sourceId) async {
    await t.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: HealthSourceConnectScreen(
          connector: _RefusedWay(),
          sourceId: sourceId,
        ),
      ),
    );
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('health-connect-go')));
    await t.pumpAndSettle();
    expect(opened, isEmpty, reason: 'nothing opens before the tap');
    await t.tap(find.byKey(const ValueKey('health-open-settings')));
    await t.pumpAndSettle();
  }

  final android = TargetPlatformVariant.only(TargetPlatform.android);
  final iPhone = TargetPlatformVariant.only(TargetPlatform.iOS);

  testWidgets('Android 13 and older: Health Connect opens, and only it', (
    t,
  ) async {
    phone(() async => true);
    await tapOpenSettings(t, 'health_connect');
    expect(opened, ['health connect: open']);
  }, variant: android);

  testWidgets('Android 14 and newer, or no Health Connect app: the settings '
      'page of the app opens', (t) async {
    phone(() async => false);
    await tapOpenSettings(t, 'health_connect');
    expect(opened, ['health connect: open', 'app page: openAppSettings']);
  }, variant: android);

  testWidgets('an error or no answer from the phone: the settings page of '
      'the app opens', (t) async {
    phone(() async => throw PlatformException(code: 'error'));
    await tapOpenSettings(t, 'health_connect');
    expect(opened, ['health connect: open', 'app page: openAppSettings']);

    opened.clear();
    phone(() async => throw MissingPluginException());
    await t.tap(find.byKey(const ValueKey('health-open-settings')));
    await t.pumpAndSettle();
    expect(opened, ['health connect: open', 'app page: openAppSettings']);
  }, variant: android);

  testWidgets('iPhone: the settings page of the app opens, nothing else is '
      'asked', (t) async {
    phone(() async => true);
    await tapOpenSettings(t, 'healthkit');
    expect(opened, ['app page: openAppSettings']);
  }, variant: iPhone);

  test('Dart, the activity and the Kotlin file name the same channel', () {
    const package = 'android/app/src/main/kotlin/com/mustafakaankocak/lifeos';
    String code(String name) => File(
      '$package/$name',
    ).readAsStringSync().replaceAll(RegExp(r'//[^\n]*'), '');
    expect(
      code('HealthConnectSettings.kt'),
      contains('const val CHANNEL = "${_healthConnect.name}"'),
    );
    expect(
      code('MainActivity.kt'),
      contains('HealthConnectSettings.attach(this, messenger)'),
    );
  });
}
