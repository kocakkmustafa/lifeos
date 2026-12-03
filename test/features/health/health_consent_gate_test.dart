import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/health/data/models/health_timeseries_models.dart';
import 'package:lifeos/features/health/integrations/consent_gated_health_service.dart';
import 'package:lifeos/features/health/integrations/health_platform_service.dart';
import 'package:lifeos/features/health/integrations/health_sync_provider.dart';

/// Her çağrıyı sayan sağlık platformu: izin kapalıyken sayaç 0 kalmalı.
class _CountingHealth extends HealthPlatformServiceStub {
  final calls = <String>[];
  var available = true;

  @override
  Future<bool> isAvailable() async {
    calls.add('isAvailable');
    return available;
  }

  @override
  Future<Map<HealthDataType, HealthPermissionStatus>> requestPermissions(
    List<HealthDataType> types,
  ) async {
    calls.add('requestPermissions');
    return {for (final t in types) t: HealthPermissionStatus.authorized};
  }

  @override
  Future<Map<HealthDataType, HealthPermissionStatus>> checkPermissions(
    List<HealthDataType> types,
  ) async {
    calls.add('checkPermissions');
    return {for (final t in types) t: HealthPermissionStatus.authorized};
  }

  @override
  Future<int> fetchSteps(DateTime from, DateTime to) async {
    calls.add('fetchSteps');
    return 42;
  }
}

/// Platformun HER yöntemini sayar (servis düzeyindeki kapı için).
class _AllCounting extends HealthPlatformServiceStub {
  final calls = <String>[];

  @override
  Future<bool> isAvailable() async {
    calls.add('isAvailable');
    return true;
  }

  @override
  Future<Map<HealthDataType, HealthPermissionStatus>> requestPermissions(
    List<HealthDataType> types,
  ) async {
    calls.add('requestPermissions');
    return {for (final t in types) t: HealthPermissionStatus.authorized};
  }

  @override
  Future<Map<HealthDataType, HealthPermissionStatus>> checkPermissions(
    List<HealthDataType> types,
  ) async {
    calls.add('checkPermissions');
    return {for (final t in types) t: HealthPermissionStatus.authorized};
  }

  @override
  Future<List<BiometricReading>> fetchBiometrics({
    required HealthDataType type,
    required DateTime from,
    required DateTime to,
  }) async {
    calls.add('fetchBiometrics');
    return [
      BiometricReading(
        timestamp: from,
        metricKey: 'hr',
        value: 60,
        unit: 'bpm',
      ),
    ];
  }

  @override
  Future<int> fetchSteps(DateTime from, DateTime to) async {
    calls.add('fetchSteps');
    return 42;
  }

  @override
  Future<Map<String, int>> fetchSleepStages(DateTime date) async {
    calls.add('fetchSleepStages');
    return {'deep': 30};
  }

  @override
  Future<List<WorkoutRecord>> fetchWorkouts(DateTime from, DateTime to) async {
    calls.add('fetchWorkouts');
    return const [];
  }

  @override
  Future<List<DateTime>> fetchMenstruationDays(
    DateTime from,
    DateTime to,
  ) async {
    calls.add('fetchMenstruationDays');
    return [from];
  }

  @override
  Future<bool> requestMenstruationPermission() async {
    calls.add('requestMenstruationPermission');
    return true;
  }
}

void main() {
  group('R2 kapalıyken sağlık platformuna çağrı 0', () {
    test('connect: izin istemez, okumaz, hata consent_required', () async {
      final health = _CountingHealth();
      final notifier = HealthSyncNotifier(health, healthConsented: () => false);
      expect(await notifier.connect(), isFalse);
      expect(health.calls, isEmpty);
      expect(notifier.state.error, HealthSyncNotifier.consentRequiredError);
      expect(notifier.state.connected, isFalse);
      notifier.dispose();
    });

    test('syncNow: bağlı görünse bile okumaz', () async {
      final health = _CountingHealth();
      var consent = true;
      final notifier = HealthSyncNotifier(
        health,
        healthConsented: () => consent,
      );
      expect(await notifier.connect(), isTrue);
      expect(health.calls, contains('fetchSteps'));
      health.calls.clear();
      consent = false; // R2 geri çekildi
      await notifier.syncNow();
      expect(health.calls, isEmpty);
      expect(notifier.state.error, HealthSyncNotifier.consentRequiredError);
      notifier.dispose();
    });

    test('izin açıkken bağlanır ve okur (pozitif kontrol)', () async {
      final health = _CountingHealth();
      final notifier = HealthSyncNotifier(health, healthConsented: () => true);
      expect(await notifier.connect(), isTrue);
      expect(notifier.state.connected, isTrue);
      expect(notifier.state.dailyData?.steps, 42);
      notifier.dispose();
    });
  });

  group(
    'servis düzeyinde R2 kapısı: bildiriciyi kullanmayan yollar da kapalı',
    () {
      final from = DateTime(2026, 12, 3);
      final to = from.add(const Duration(days: 1));

      Future<void> useEverything(ConsentGatedHealthPlatformService s) async {
        await s.isAvailable();
        await s.requestPermissions(HealthDataType.values);
        await s.checkPermissions(HealthDataType.values);
        await s.fetchBiometrics(
          type: HealthDataType.heartRate,
          from: from,
          to: to,
        );
        await s.fetchSteps(from, to);
        await s.fetchSleepStages(from);
        await s.fetchWorkouts(from, to);
        await s.fetchMenstruationDays(from, to);
        await s.requestMenstruationPermission();
      }

      test(
        'izin kapalıyken iç servise HİÇ çağrı gitmez; boş/yok cevap döner',
        () async {
          final inner = _AllCounting();
          final s = ConsentGatedHealthPlatformService(
            inner,
            consented: () => false,
          );
          await useEverything(s);
          expect(inner.calls, isEmpty);
          expect(await s.isAvailable(), isFalse);
          expect(await s.fetchSteps(from, to), 0);
          expect(await s.fetchSleepStages(from), isEmpty);
          expect(await s.fetchWorkouts(from, to), isEmpty);
          expect(await s.fetchMenstruationDays(from, to), isEmpty);
          expect(await s.requestMenstruationPermission(), isFalse);
          expect(
            await s.fetchBiometrics(
              type: HealthDataType.heartRate,
              from: from,
              to: to,
            ),
            isEmpty,
          );
          final perms = await s.requestPermissions([HealthDataType.steps]);
          expect(
            perms.values,
            everyElement(HealthPermissionStatus.unavailable),
          );
          final checked = await s.checkPermissions([HealthDataType.steps]);
          expect(
            checked.values,
            everyElement(HealthPermissionStatus.unavailable),
          );
        },
      );

      test(
        'izin açıkken dokuz yöntemin hepsi iç servise geçer (pozitif kontrol)',
        () async {
          final inner = _AllCounting();
          final s = ConsentGatedHealthPlatformService(
            inner,
            consented: () => true,
          );
          await useEverything(s);
          expect(inner.calls.toSet(), {
            'isAvailable',
            'requestPermissions',
            'checkPermissions',
            'fetchBiometrics',
            'fetchSteps',
            'fetchSleepStages',
            'fetchWorkouts',
            'fetchMenstruationDays',
            'requestMenstruationPermission',
          });
          expect(await s.fetchSteps(from, to), 42);
        },
      );

      test(
        'geri çekme bir sonraki çağrıyı hemen durdurur (her çağrıda güncel kayıt)',
        () async {
          final inner = _AllCounting();
          var consent = true;
          final s = ConsentGatedHealthPlatformService(
            inner,
            consented: () => consent,
          );
          expect(await s.fetchSteps(from, to), 42);
          consent = false;
          inner.calls.clear();
          expect(await s.fetchSteps(from, to), 0);
          expect(inner.calls, isEmpty);
        },
      );
    },
  );
}
