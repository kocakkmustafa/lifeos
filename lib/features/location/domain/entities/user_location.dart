class UserLocationEntity {
  final int? id;
  final int userId;
  final String name;
  final String locationType; // home, gym, work, shopping, custom
  final double latitude;
  final double longitude;
  final double radiusMeters;
  final bool isActive;

  const UserLocationEntity({
    this.id,
    required this.userId,
    required this.name,
    required this.locationType,
    required this.latitude,
    required this.longitude,
    this.radiusMeters = 150.0,
    this.isActive = true,
  });
}
