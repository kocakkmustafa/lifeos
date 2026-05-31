import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Günlük yakalama I/O soyutlamaları (ses Z-rapor · yemek foto · konum/geofence).
///
/// Tümü arayüz + güvenli stub (uygulama plugin/izin olmadan derlenir/çalışır).
/// GERÇEK impl'ler cihaz fazında gelir: ses=`record`, foto=`image_picker`,
/// konum=`geolocator` (+ Info.plist/Health Connect izinleri — manuel adımlar).
/// LocalAiService/PublicDataGateway ile aynı swap deseni.

// ─── Modeller ────────────────────────────────────────────────────────────────

class GeoPoint {
  final double lat;
  final double lon;
  const GeoPoint(this.lat, this.lon);
}

/// Kullanıcının işaretlediği yer (salon/iş/okul...) — geofence check-in için.
class PlaceMarker {
  final String id;
  final String name;
  final GeoPoint center;
  final double radiusMeters;
  const PlaceMarker({
    required this.id,
    required this.name,
    required this.center,
    this.radiusMeters = 120,
  });
}

/// Bir yere giriş-çıkış (süre çıkarımı). [exit] null = hâlâ içeride.
class PlaceVisit {
  final String placeId;
  final DateTime enter;
  final DateTime? exit;
  const PlaceVisit({required this.placeId, required this.enter, this.exit});

  Duration? get duration => exit?.difference(enter);
}

// ─── Ses (Z-rapor) ───────────────────────────────────────────────────────────

abstract class AudioCaptureService {
  Future<bool> isAvailable();

  /// Kaydı başlat. Mikrofon izni cihazda istenir.
  Future<void> start();

  /// Kaydı durdur → ses dosyası yolu (yoksa null). Üst katman bunu
  /// LocalAiService.transcribe'a verir.
  Future<String?> stop();

  Future<bool> isRecording();
}

class AudioCaptureServiceStub implements AudioCaptureService {
  const AudioCaptureServiceStub();
  @override
  Future<bool> isAvailable() async => false;
  @override
  Future<void> start() async {}
  @override
  Future<String?> stop() async => null;
  @override
  Future<bool> isRecording() async => false;
}

// ─── Foto (yemek) ────────────────────────────────────────────────────────────

abstract class PhotoCaptureService {
  Future<bool> isAvailable();

  /// Kamerayla çek → dosya yolu (iptal/izin yok → null).
  Future<String?> takePhoto();

  /// Galeriden seç → dosya yolu.
  Future<String?> pickFromGallery();
}

class PhotoCaptureServiceStub implements PhotoCaptureService {
  const PhotoCaptureServiceStub();
  @override
  Future<bool> isAvailable() async => false;
  @override
  Future<String?> takePhoto() async => null;
  @override
  Future<String?> pickFromGallery() async => null;
}

// ─── Konum / geofence ────────────────────────────────────────────────────────

abstract class LocationService {
  Future<bool> isAvailable();

  /// Anlık kaba konum (izin cihazda istenir).
  Future<GeoPoint?> current();

  /// Bir yeri işaretle (salon/iş/okul) — geofence varsayılan mod.
  Future<void> markPlace(PlaceMarker place);

  Future<List<PlaceMarker>> places();

  /// [since]'tan beri yer giriş-çıkışları (süre çıkarımı için).
  Future<List<PlaceVisit>> visitsSince(DateTime since);
}

class LocationServiceStub implements LocationService {
  const LocationServiceStub();
  @override
  Future<bool> isAvailable() async => false;
  @override
  Future<GeoPoint?> current() async => null;
  @override
  Future<void> markPlace(PlaceMarker place) async {}
  @override
  Future<List<PlaceMarker>> places() async => const [];
  @override
  Future<List<PlaceVisit>> visitsSince(DateTime since) async => const [];
}

// ─── Provider'lar (cihaz fazında gerçek impl ile override) ───────────────────

final audioCaptureServiceProvider = Provider<AudioCaptureService>(
  (ref) => const AudioCaptureServiceStub(),
);
final photoCaptureServiceProvider = Provider<PhotoCaptureService>(
  (ref) => const PhotoCaptureServiceStub(),
);
final locationServiceProvider = Provider<LocationService>(
  (ref) => const LocationServiceStub(),
);
