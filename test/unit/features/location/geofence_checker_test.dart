import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/features/location/domain/usecases/geofence_checker.dart';
import 'package:lifeos/shared/database/app_database.dart';

void main() {
  late GeofenceChecker checker;

  setUp(() {
    checker = GeofenceChecker();
  });

  UserLocation _makeLocation({
    required double lat,
    required double lng,
    double radius = 150,
    String name = 'Test',
  }) {
    return UserLocation(
      id: 1,
      userId: 1,
      name: name,
      locationType: 'custom',
      latitude: lat,
      longitude: lng,
      radiusMeters: radius,
      isActive: true,
      createdAt: DateTime.now().toUtc(),
    );
  }

  group('GeofenceChecker', () {
    test('detects position inside fence', () {
      final fence = _makeLocation(lat: 41.0082, lng: 28.9784, radius: 500);
      final result = checker.checkFences(
        lat: 41.0082,
        lng: 28.9784,
        fences: [fence],
      );
      expect(result, hasLength(1));
    });

    test('rejects position outside fence', () {
      final fence = _makeLocation(lat: 41.0082, lng: 28.9784, radius: 100);
      final result = checker.checkFences(
        lat: 42.0, // far away
        lng: 29.0,
        fences: [fence],
      );
      expect(result, isEmpty);
    });

    test('handles empty fence list', () {
      final result = checker.checkFences(
        lat: 41.0082,
        lng: 28.9784,
        fences: [],
      );
      expect(result, isEmpty);
    });

    test('detects multiple fences', () {
      final fence1 = _makeLocation(
          lat: 41.0082, lng: 28.9784, radius: 500, name: 'A');
      final fence2 = _makeLocation(
          lat: 41.0082, lng: 28.9784, radius: 1000, name: 'B');
      final result = checker.checkFences(
        lat: 41.0085,
        lng: 28.9786,
        fences: [fence1, fence2],
      );
      expect(result.length, 2);
    });
  });
}
