import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:health/health.dart' as sdk;
import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/features/health/integrations/health_platform_service.dart';
import 'package:lifeos/features/health/integrations/health_platform_service_impl.dart';
import 'package:lifeos/features/health/integrations/health_sync_provider.dart';

class _HealthFixture extends sdk.Health {
  _HealthFixture({this.apple = false});

  final bool apple;
  bool dialogResult = true;
  bool noTypes = false;
  bool failRequest = false;
  final blocked = <sdk.HealthDataType>{};
  final granted = <sdk.HealthDataType>{};
  final requests = <List<sdk.HealthDataType>>[];
  final accesses = <List<sdk.HealthDataAccess>?>[];
  final checks = <List<sdk.HealthDataType>>[];
  final reads = <List<sdk.HealthDataType>>[];

  @override
  sdk.HealthPlatformType get platformType => apple
      ? sdk.HealthPlatformType.appleHealth
      : sdk.HealthPlatformType.googleHealthConnect;

  @override
  bool isDataTypeAvailable(sdk.HealthDataType type) =>
      !noTypes &&
      !blocked.contains(type) &&
      (apple ? sdk.dataTypeKeysIOS : sdk.dataTypeKeysAndroid).contains(type);

  @override
  Future<bool> requestAuthorization(
    List<sdk.HealthDataType> types, {
    List<sdk.HealthDataAccess>? permissions,
  }) async {
    requests.add(List.of(types));
    accesses.add(permissions == null ? null : List.of(permissions));
    if (failRequest) throw StateError('synthetic native request failure');
    // Match the native failure: one unsupported type rejects the whole request.
    if (types.any((type) => !isDataTypeAvailable(type))) return false;
    return dialogResult;
  }

  @override
  Future<bool?> hasPermissions(
    List<sdk.HealthDataType> types, {
    List<sdk.HealthDataAccess>? permissions,
  }) async {
    checks.add(List.of(types));
    if (apple) return null; // HealthKit intentionally hides READ grants.
    return types.every(granted.contains);
  }

  @override
  Future<List<sdk.HealthDataPoint>> getHealthDataFromTypes({
    required List<sdk.HealthDataType> types,
    Map<sdk.HealthDataType, sdk.HealthDataUnit>? preferredUnits,
    required DateTime startTime,
    required DateTime endTime,
    int? limit,
    List<sdk.RecordingMethod> recordingMethodsToFilter = const [],
  }) async {
    reads.add(List.of(types));
    return [];
  }
}

const _connectionTypes = [
  HealthDataType.steps,
  HealthDataType.heartRate,
  HealthDataType.heartRateVariability,
  HealthDataType.sleepAnalysis,
  HealthDataType.workout,
  HealthDataType.weight,
  HealthDataType.bloodOxygen,
];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('connection handshake uses real encrypted settings', () {
    late Directory directory;
    late HealthSyncNotifier notifier;
    setUp(() async {
      directory = await Directory.systemTemp.createTemp(
        'lifeos_health_handshake_',
      );
      final cipher = HiveAesCipher(List.generate(32, (index) => index));
      EncryptedBoxOpener.debugCipherProvider = () async => cipher;
      await HiveService.initForTesting(directory.path, cipher: cipher);
      ScopeService.setCurrentUserId(null);
    });
    tearDown(() async {
      notifier.dispose();
      await Hive.close();
      EncryptedBoxOpener.debugCipherProvider = null;
      ScopeService.setCurrentUserId(null);
      await directory.delete(recursive: true);
    });
    for (final apple in [true, false]) {
      for (final granted in [true, false]) {
        test(
          'apple=$apple completed-or-partial=$granted preserves honest state',
          () async {
            final sdkHealth = _HealthFixture(apple: apple);
            if (apple) {
              sdkHealth.dialogResult = granted;
            } else if (granted) {
              sdkHealth.granted.add(sdk.HealthDataType.STEPS);
            }
            notifier = HealthSyncNotifier(
              HealthPlatformServiceImpl(health: sdkHealth),
              healthConsented: () => true,
            );
            expect(await notifier.connect(), granted);
            expect(
              sdkHealth.requests.expand((types) => types),
              isNot(contains(sdk.HealthDataType.HEART_RATE_VARIABILITY_RMSSD)),
            );
            expect(
              sdkHealth.requests.expand((types) => types),
              isNot(contains(sdk.HealthDataType.HEART_RATE_VARIABILITY_SDNN)),
            );
            expect(notifier.state.connected, granted);
            expect(
              HiveService.readSecureSetting('health_connected') == true,
              granted,
            );
            // A type read and thrown away is a prompt nobody should see:
            // nothing shows heart rate, weight or blood oxygen, so a
            // connection never asks for them and never reads them.
            const unused = [
              sdk.HealthDataType.HEART_RATE,
              sdk.HealthDataType.WEIGHT,
              sdk.HealthDataType.BLOOD_OXYGEN,
            ];
            for (final type in unused) {
              expect(
                sdkHealth.requests.expand((types) => types),
                isNot(contains(type)),
              );
              expect(
                sdkHealth.reads.expand((types) => types),
                isNot(contains(type)),
              );
            }
            if (granted) {
              expect(notifier.state.dailyData?.steps, 0);
            }
          },
        );
      }
    }

    test('Android revocation clears the snapshot and exposes denial', () async {
      final sdkHealth = _HealthFixture()..granted.add(sdk.HealthDataType.STEPS);
      notifier = HealthSyncNotifier(
        HealthPlatformServiceImpl(health: sdkHealth),
        healthConsented: () => true,
      );
      expect(await notifier.connect(), isTrue);
      expect(notifier.state.lastSyncTime, isNotNull);
      sdkHealth.granted.clear();
      sdkHealth.reads.clear();
      await notifier.syncNow();
      expect(notifier.state.connected, isFalse);
      expect(notifier.state.error, isNotNull);
      expect(notifier.state.syncInProgress, isFalse);
      expect(notifier.state.dailyData, isNull);
      expect(notifier.state.lastSyncTime, isNull);
      expect(HiveService.readSecureSetting('health_connected'), isFalse);
      expect(sdkHealth.reads, isEmpty);
    });

    test('Android partial permission reads only the granted signal', () async {
      final sdkHealth = _HealthFixture()..granted.add(sdk.HealthDataType.STEPS);
      notifier = HealthSyncNotifier(
        HealthPlatformServiceImpl(health: sdkHealth),
        healthConsented: () => true,
      );
      expect(await notifier.connect(), isTrue);
      sdkHealth.reads.clear();
      await notifier.syncNow();
      expect(notifier.state.connected, isTrue);
      expect(notifier.state.error, isNull);
      expect(sdkHealth.reads.expand((types) => types).toSet(), {
        sdk.HealthDataType.STEPS,
      });
    });

    test('Apple unknown READ status still permits a read attempt', () async {
      final sdkHealth = _HealthFixture(apple: true);
      notifier = HealthSyncNotifier(
        HealthPlatformServiceImpl(health: sdkHealth),
        healthConsented: () => true,
      );
      expect(await notifier.connect(), isTrue);
      sdkHealth.reads.clear();
      await notifier.syncNow();
      expect(notifier.state.connected, isTrue);
      expect(notifier.state.error, isNull);
      expect(sdkHealth.reads, isNotEmpty);
      expect(sdkHealth.requests, hasLength(1));
    });
  });

  for (final apple in [false, true]) {
    final platform = apple ? 'Apple Health' : 'Health Connect';
    test(
      '$platform requests seven supported types with explicit READ only',
      () async {
        final sdkHealth = _HealthFixture(apple: apple);
        final service = HealthPlatformServiceImpl(health: sdkHealth);
        await service.requestPermissions(_connectionTypes);
        final requested = sdkHealth.requests.single;
        expect(requested, hasLength(7));
        expect(requested.every(sdkHealth.isDataTypeAvailable), isTrue);
        expect(
          requested,
          contains(
            apple
                ? sdk.HealthDataType.HEART_RATE_VARIABILITY_SDNN
                : sdk.HealthDataType.HEART_RATE_VARIABILITY_RMSSD,
          ),
        );
        expect(
          requested,
          contains(
            apple
                ? sdk.HealthDataType.SLEEP_IN_BED
                : sdk.HealthDataType.SLEEP_SESSION,
          ),
        );
        expect(
          sdkHealth.accesses.single,
          List.filled(7, sdk.HealthDataAccess.READ),
        );
        expect(
          requested,
          isNot(contains(sdk.HealthDataType.MENSTRUATION_FLOW)),
        );
      },
    );
  }

  test(
    'Android partial grant is read back per type, not promoted to all',
    () async {
      final sdkHealth = _HealthFixture()..granted.add(sdk.HealthDataType.STEPS);
      final service = HealthPlatformServiceImpl(health: sdkHealth);
      final result = await service.requestPermissions(_connectionTypes);
      expect(result[HealthDataType.steps], HealthPermissionStatus.authorized);
      for (final type in _connectionTypes.where(
        (type) => type != HealthDataType.steps,
      )) {
        expect(result[type], HealthPermissionStatus.denied);
      }
      expect(
        sdkHealth.checks.where((types) => types.length == 1),
        hasLength(7),
      );
    },
  );

  test(
    'empty or unsupported request does not open a permission prompt',
    () async {
      final sdkHealth = _HealthFixture()..noTypes = true;
      final service = HealthPlatformServiceImpl(health: sdkHealth);
      expect(await service.requestPermissions([]), isEmpty);
      final result = await service.requestPermissions(_connectionTypes);
      expect(result.values, everyElement(HealthPermissionStatus.unavailable));
      expect(sdkHealth.requests, isEmpty);
    },
  );

  test('duplicate logical sleep types share one native READ request', () async {
    final sdkHealth = _HealthFixture();
    await HealthPlatformServiceImpl(health: sdkHealth).requestPermissions([
      HealthDataType.sleepAnalysis,
      HealthDataType.sleepStages,
    ]);
    expect(sdkHealth.requests.single, [sdk.HealthDataType.SLEEP_SESSION]);
    expect(sdkHealth.accesses.single, [sdk.HealthDataAccess.READ]);
  });

  test(
    'already granted Android permissions do not request another prompt',
    () async {
      final sdkHealth = _HealthFixture()
        ..granted.addAll(sdk.dataTypeKeysAndroid);
      final result = await HealthPlatformServiceImpl(
        health: sdkHealth,
      ).requestPermissions(_connectionTypes);
      expect(result.values, everyElement(HealthPermissionStatus.authorized));
      expect(sdkHealth.requests, isEmpty);
    },
  );

  test(
    'unsupported type does not poison a supported permission request',
    () async {
      final sdkHealth = _HealthFixture()
        ..blocked.add(sdk.HealthDataType.HEART_RATE);
      final result = await HealthPlatformServiceImpl(
        health: sdkHealth,
      ).requestPermissions([HealthDataType.steps, HealthDataType.heartRate]);
      expect(sdkHealth.requests.single, [sdk.HealthDataType.STEPS]);
      expect(result, {
        HealthDataType.steps: HealthPermissionStatus.denied,
        HealthDataType.heartRate: HealthPermissionStatus.unavailable,
      });
    },
  );

  test(
    'native request failure stays retryable without authorizing anything',
    () async {
      final sdkHealth = _HealthFixture()..failRequest = true;
      final service = HealthPlatformServiceImpl(health: sdkHealth);
      expect(
        (await service.requestPermissions([HealthDataType.steps])).values,
        [HealthPermissionStatus.denied],
      );
      sdkHealth.failRequest = false;
      sdkHealth.granted.add(sdk.HealthDataType.STEPS);
      expect(
        (await service.requestPermissions([HealthDataType.steps])).values,
        [HealthPermissionStatus.authorized],
      );
    },
  );

  test('Apple READ status remains unknown after a completed request', () async {
    final sdkHealth = _HealthFixture(apple: true);
    final service = HealthPlatformServiceImpl(health: sdkHealth);
    expect((await service.requestPermissions([HealthDataType.steps])).values, [
      HealthPermissionStatus.notDetermined,
    ]);
    expect((await service.checkPermissions([HealthDataType.steps])).values, [
      HealthPermissionStatus.notDetermined,
    ]);
  });

  test(
    'failed permission request never becomes an unknown or granted result',
    () async {
      final sdkHealth = _HealthFixture(apple: true)..dialogResult = false;
      final service = HealthPlatformServiceImpl(health: sdkHealth);
      expect(
        (await service.requestPermissions([HealthDataType.steps])).values,
        [HealthPermissionStatus.denied],
      );
    },
  );

  test('Android sleep reads never request unsupported SLEEP_IN_BED', () async {
    final sdkHealth = _HealthFixture();
    await HealthPlatformServiceImpl(
      health: sdkHealth,
    ).fetchSleepStages(DateTime(2026, 9, 13));
    expect(sdkHealth.reads, isNotEmpty);
    expect(
      sdkHealth.reads
          .expand((types) => types)
          .every(sdkHealth.isDataTypeAvailable),
      isTrue,
    );
  });

  test('legacy sdnn-only records never receive Android RMSSD data', () async {
    final sdkHealth = _HealthFixture();
    final readings = await HealthPlatformServiceImpl(
      health: sdkHealth,
    ).fetchHRV(DateTime(2026, 9, 12), DateTime(2026, 9, 13));
    expect(readings, isEmpty);
    expect(sdkHealth.reads, isEmpty);
  });

  test(
    'unavailable biometric never reaches native read or permission check',
    () async {
      final sdkHealth = _HealthFixture()..noTypes = true;
      final service = HealthPlatformServiceImpl(health: sdkHealth);
      await service.fetchBiometrics(
        type: HealthDataType.heartRateVariability,
        from: DateTime(2026, 9, 12),
        to: DateTime(2026, 9, 13),
      );
      expect(
        (await service.checkPermissions([
          HealthDataType.heartRateVariability,
        ])).values,
        [HealthPermissionStatus.unavailable],
      );
      expect(sdkHealth.reads, isEmpty);
      expect(sdkHealth.checks, isEmpty);
    },
  );
}
