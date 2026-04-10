import 'dart:math';

import '../../../../shared/database/app_database.dart';

/// Checks if a given position is within any registered geofence.
class GeofenceChecker {
  /// Returns the list of locations the user is currently inside.
  List<UserLocation> checkFences({
    required double lat,
    required double lng,
    required List<UserLocation> fences,
  }) {
    return fences.where((f) {
      final distance = _haversine(lat, lng, f.latitude, f.longitude);
      return distance <= f.radiusMeters;
    }).toList();
  }

  /// Haversine distance in meters.
  double _haversine(double lat1, double lon1, double lat2, double lon2) {
    const r = 6371000.0; // Earth radius in meters
    final dLat = _toRad(lat2 - lat1);
    final dLon = _toRad(lon2 - lon1);
    final a = sin(dLat / 2) * sin(dLat / 2) +
        cos(_toRad(lat1)) * cos(_toRad(lat2)) * sin(dLon / 2) * sin(dLon / 2);
    final c = 2 * atan2(sqrt(a), sqrt(1 - a));
    return r * c;
  }

  double _toRad(double deg) => deg * pi / 180;
}
