import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce_flutter/hive_ce_flutter.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/domain/models/health/workout_session.dart';
import 'package:lifeos/domain/models/health/recovery_log.dart';
import 'package:lifeos/domain/models/health/routine_type.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

class MockPathProviderPlatform extends Fake
    with MockPlatformInterfaceMixin
    implements PathProviderPlatform {
  @override
  Future<String?> getApplicationSupportPath() async {
    return Directory.systemTemp.createTempSync().path;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    PathProviderPlatform.instance = MockPathProviderPlatform();
    final dir = await getApplicationSupportDirectory();
    Hive.init(dir.path);
    await HiveService.initForTesting(dir.path);
  });

  group('Health & Performance Branch', () {
    test('WorkoutSession serializes to Map correctly', () {
      final session = WorkoutSession(
        id: 'w1',
        timestamp: DateTime.now(),
        type: RoutineType.strength,
        programName: 'PPL',
        performanceNote: 'Strong',
      );
      final map = session.toMap();
      expect(map['category'], 'workout');
      expect(map['type'], 'strength');
      expect(map['programName'], 'PPL');
    });

    test('Readiness score calculation', () {
      final log = RecoveryLog(
        sleepQuality: 80,
        sorenessMap: ['Knee', 'Elbow'],
      );
      // readiness = (80 / 100 * 0.6 * 10) + ((10 - 2) * 0.4)
      // = 4.8 + 3.2 = 8.0
      expect(log.readinessScore, closeTo(8.0, 0.1));
    });

    test('Supplement Inventory tracking', () async {
      final supplement = {
        'name': 'Creatine',
        'currentServings': 30,
        'warningLevel': 5,
      };
      await HiveService.addSupplement(supplement);

      await HiveService.updateSupplementStock('Creatine', -1);

      final items = HiveService.readSupplementInventory();
      final creatine = items.firstWhere((i) => i['name'] == 'Creatine');
      expect(creatine['currentServings'], 29);
    });
  });
}
