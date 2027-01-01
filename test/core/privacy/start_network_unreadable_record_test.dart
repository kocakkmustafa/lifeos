// L2-024: a box that is open but whose record cannot be read keeps the network
// shut, and the crash report choice stored in that record counts as no.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lifeos/core/privacy/consent_store.dart';
import 'package:lifeos/core/privacy/crash_reporting_gate.dart';
import 'package:lifeos/core/privacy/start_network_gate.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/domain/consent/consent.dart';

import '../../helpers/consent_fixtures.dart';

void main() {
  late Directory dir;
  late String? Function() previousOwner;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    resetConsentProcessState();
    StartNetworkGate.debugReset();
    dir = await Directory.systemTemp.createTemp('lifeos_unreadable_record_');
    await HiveService.initForTesting(dir.path);
    previousOwner = ConsentLocal.ownerId;
    ConsentLocal.ownerId = () => 'fixture-user';
  });

  tearDown(() async {
    ConsentLocal.ownerId = previousOwner;
    StartNetworkGate.debugReset();
    resetConsentProcessState();
    await Hive.deleteFromDisk();
    await dir.delete(recursive: true);
  });

  /// Leaves a value of the wrong type where the settings record is read: the
  /// box opens, reading the record throws.
  Future<void> spoilSettingsRecord() async {
    await Hive.box<Map>('app_meta').close();
    final raw = await Hive.openBox<dynamic>('app_meta');
    await raw.put('meta', 'not a record');
    await raw.close();
    await Hive.openBox<Map>('app_meta');
  }

  test('an unreadable record keeps the network shut', () async {
    await spoilSettingsRecord();
    expect(() => HiveService.readAppMeta(orThrow: true), throwsA(anything));

    var sent = 0;
    final client = StartGatedHttpClient.failing(
      MockClient((_) async {
        sent++;
        return http.Response('', 200);
      }),
    );
    await SecureSettingsConsentStore.persistBootClosure();

    expect(StartNetworkGate.isOpen, isFalse);
    await expectLater(
      client.get(Uri.parse('https://example.invalid/')),
      throwsA(isA<http.ClientException>()),
    );
    expect(sent, 0);
  });

  test('an unreadable crash report choice counts as no', () async {
    await HiveService.writeCrashReportingEnabled(true);
    expect(
      await const SecureSettingsConsentStore().write(
        consentFixture(granted: {ConsentPurpose.crashReport}),
      ),
      isTrue,
    );
    expect(crashReportingAllowed(), isTrue);

    await spoilSettingsRecord();

    expect(HiveService.readCrashReportingEnabled(), isFalse);
    expect(crashReportingAllowed(), isFalse);
  });
}
