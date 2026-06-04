import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lifeos/features/brain/integrations/capture_services.dart';

/// `package:geolocator` ile gerçek [LocationService] (konum + geofence yerleri).
///
/// Swap deseni: bu impl AYRI dosyadır; DI katmanı (lib/app/di/) onu güvenli
/// [LocationServiceStub] provider'ı üzerine override eder. capture_services
/// içindeki stub/provider varsayılanlarına DOKUNULMAZ.
///
/// Sorumluluklar:
/// * [current] — GERÇEK anlık konum (`Geolocator.getCurrentPosition`). İzin
///   yoksa / servis kapalıysa / hata → `null`.
/// * [markPlace] / [places] — kullanıcının işaretlediği yerler
///   (salon/iş/okul). Basit, kalıcı: `shared_preferences` içinde JSON dizi
///   (codegen yok, crash-safe). Aynı `id` upsert eder.
/// * [visitsSince] — yer giriş-çıkışları (süre çıkarımı). Geofence enter/exit
///   ARKA PLAN izi ister (OS geofencing servisi / ayrı background isolate),
///   bu da cihaz + ayrı bir iş kalemidir. ŞİMDİLİK boş döner.
///   TODO(brain-v2): native geofence (iOS CLRegion / Android GeofencingClient)
///   veya periyodik konum örnekleme + [insideGeofence] eşleştirmesiyle ziyaret
///   kaydı üret ve burada döndür.
///
/// GÜVENLİK: her yol izin/servis/native hatasında stub gibi döner
/// (`null` / `[]` / sessiz no-op). Tüm hatalar try/catch ile yutulur.
///
/// Gerekli native izinler (manuel adımlar — pubspec eklemekle gelmez):
/// * iOS Info.plist → `NSLocationWhenInUseUsageDescription`
///   (arka plan ziyaret izi eklenirse ayrıca
///   `NSLocationAlwaysAndWhenInUseUsageDescription` + Background Modes:Location)
/// * Android Manifest → `android.permission.ACCESS_FINE_LOCATION`
///   (+ `ACCESS_COARSE_LOCATION`; arka plan için ayrıca
///   `ACCESS_BACKGROUND_LOCATION`)
///
/// DI (capture_services'daki stub varsayılanına dokunmadan, boot override'ında):
/// ```dart
/// locationServiceProvider.overrideWith(
///   (ref) => GeolocatorLocationService(),
/// ),
/// ```
class GeolocatorLocationService implements LocationService {
  GeolocatorLocationService({GeolocatorPlaces? store})
      : _store = store ?? const _PrefsPlaces();

  final GeolocatorPlaces _store;

  /// Konum servisi açık VE izin verilmiş mi? Hata → güvenli `false`.
  @override
  Future<bool> isAvailable() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) return false;
      final perm = await Geolocator.checkPermission();
      return _granted(perm);
    } catch (_) {
      return false;
    }
  }

  /// Anlık konum. Servis kapalı / izin yok-ve-reddedildi / native hata → `null`.
  ///
  /// İzin `denied` ise bir kez `requestPermission` ile sorar; `deniedForever`
  /// veya yine reddedilirse `null` döner (asla patlamaz).
  @override
  Future<GeoPoint?> current() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) return null;

      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (!_granted(perm)) return null;

      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
        ),
      );
      return GeoPoint(pos.latitude, pos.longitude);
    } catch (_) {
      return null;
    }
  }

  /// Bir yeri işaretle (kalıcı upsert; aynı `id` üzerine yazar). Hata → no-op.
  @override
  Future<void> markPlace(PlaceMarker place) async {
    try {
      final list = await _store.load();
      list.removeWhere((p) => p.id == place.id);
      list.add(place);
      await _store.save(list);
    } catch (_) {
      // Kalıcılık yazılamadı (storage erişimi yok) → sessiz no-op.
    }
  }

  /// İşaretli yerler. Hata → boş liste.
  @override
  Future<List<PlaceMarker>> places() async {
    try {
      return await _store.load();
    } catch (_) {
      return const [];
    }
  }

  /// Yer ziyaretleri. Geofence enter/exit izi arka plan ister; şimdilik boş.
  /// Ayrıntı için sınıf dökümantasyonundaki TODO(brain-v2)'ye bakınız.
  @override
  Future<List<PlaceVisit>> visitsSince(DateTime since) async {
    return const [];
  }

  /// [point] verilen [place] geofence dairesi içinde mi? (yarıçap = metre).
  /// `Geolocator.distanceBetween` (Haversine) ile mesafe ≤ yarıçap kontrolü.
  ///
  /// Arka plan ziyaret izi devreye girdiğinde örneklenen konumları yerlere
  /// eşlemek için kullanılır. Hata → güvenli `false`.
  static bool insideGeofence(GeoPoint point, PlaceMarker place) {
    try {
      final meters = Geolocator.distanceBetween(
        point.lat,
        point.lon,
        place.center.lat,
        place.center.lon,
      );
      return meters <= place.radiusMeters;
    } catch (_) {
      return false;
    }
  }

  /// İzin yeterli mi (uygulama önde konum alabilir mi)?
  static bool _granted(LocationPermission perm) =>
      perm == LocationPermission.always ||
      perm == LocationPermission.whileInUse;
}

/// İşaretli yerlerin kalıcı deposu (test için inject edilebilir).
abstract class GeolocatorPlaces {
  Future<List<PlaceMarker>> load();
  Future<void> save(List<PlaceMarker> places);
}

/// `flutter_secure_storage` tabanlı varsayılan depo — tek anahtarda JSON dizi.
/// Codegen/şema yok; Hive adapter karmaşası olmadan basit kalıcılık.
///
/// GÜVENLİK: işaretli yerler (ev/iş GPS koordinatları) hassas konum verisidir;
/// platform keychain / Keystore içinde şifreli saklanır (eski düz-metin
/// `shared_preferences` yerine). İlk yüklemede eski düz-metin tek seferlik
/// güvenli depoya taşınır ve silinir (veri kaybı yok).
class _PrefsPlaces implements GeolocatorPlaces {
  const _PrefsPlaces();

  static const _key = 'brain.geo.places.v1';

  static const FlutterSecureStorage _secure = FlutterSecureStorage(
    aOptions: AndroidOptions(),
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.first_unlock_this_device,
    ),
  );

  @override
  Future<List<PlaceMarker>> load() async {
    final raw = await _migratedRaw();
    if (raw == null || raw.isEmpty) return [];
    final decoded = jsonDecode(raw);
    if (decoded is! List) return [];
    final out = <PlaceMarker>[];
    for (final item in decoded) {
      final marker = _fromJson(item);
      if (marker != null) out.add(marker);
    }
    return out;
  }

  @override
  Future<void> save(List<PlaceMarker> places) async {
    final encoded = jsonEncode(places.map(_toJson).toList());
    await _secure.write(key: _key, value: encoded);
  }

  /// Returns the JSON blob from secure storage, performing a one-time migration
  /// of any legacy plaintext `shared_preferences` value into secure storage
  /// (and deleting the plaintext) on first access. No data loss.
  Future<String?> _migratedRaw() async {
    final secured = await _secure.read(key: _key);
    if (secured != null) return secured;

    final prefs = await SharedPreferences.getInstance();
    final legacy = prefs.getString(_key);
    if (legacy == null) return null;

    if (legacy.isNotEmpty) {
      await _secure.write(key: _key, value: legacy);
    }
    await prefs.remove(_key);
    return legacy;
  }

  static Map<String, Object?> _toJson(PlaceMarker p) => {
        'id': p.id,
        'name': p.name,
        'lat': p.center.lat,
        'lon': p.center.lon,
        'radiusMeters': p.radiusMeters,
      };

  /// Bozuk/eksik kayıtları atlar (null döner) — kalıcı veri ileri-uyumlu olsun.
  static PlaceMarker? _fromJson(Object? raw) {
    if (raw is! Map) return null;
    final id = raw['id'];
    final name = raw['name'];
    final lat = _asDouble(raw['lat']);
    final lon = _asDouble(raw['lon']);
    if (id is! String || name is! String || lat == null || lon == null) {
      return null;
    }
    final radius = _asDouble(raw['radiusMeters']) ?? 120;
    return PlaceMarker(
      id: id,
      name: name,
      center: GeoPoint(lat, lon),
      radiusMeters: radius,
    );
  }

  static double? _asDouble(Object? v) {
    if (v is num) return v.toDouble();
    if (v is String) return double.tryParse(v);
    return null;
  }
}
