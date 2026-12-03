import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/health/data/models/health_timeseries_models.dart';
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
}
