import 'package:image_picker/image_picker.dart';

import 'package:lifeos/features/brain/integrations/capture_services.dart';

/// `package:image_picker` ile gerçek [PhotoCaptureService] (yemek fotoğrafı).
///
/// Swap deseni: bu impl AYRI dosyadır; DI katmanı (lib/app/di/) onu güvenli
/// [PhotoCaptureServiceStub] provider'ı üzerine override eder. capture_services
/// içindeki stub/provider varsayılanlarına DOKUNULMAZ.
///
/// GÜVENLİK: kullanıcı iptal eder / izin reddedilir / native patlarsa → `null`
/// (stub gibi). Hiçbir yol crash etmez; tüm hatalar try/catch ile yutulur.
/// Çıktı: seçilen/çekilen görüntünün dosya yolu (`XFile.path`).
///
/// Gerekli native izinler (manuel adımlar — pubspec eklemekle gelmez):
/// * iOS Info.plist → `NSCameraUsageDescription`,
///   `NSPhotoLibraryUsageDescription`
/// * Android Manifest → `android.permission.CAMERA`
///   (galeri seçimi modern Android'de Photo Picker ile izin gerektirmez)
///
/// DI (capture_services'daki stub varsayılanına dokunmadan, boot override'ında):
/// ```dart
/// photoCaptureServiceProvider.overrideWith(
///   (ref) => ImagePickerPhotoCaptureService(),
/// ),
/// ```
class ImagePickerPhotoCaptureService implements PhotoCaptureService {
  ImagePickerPhotoCaptureService({ImagePicker? picker})
      : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  /// Picker runtime izni kendi yönetir → her zaman `true` (kullanılabilir).
  @override
  Future<bool> isAvailable() async => true;

  /// Kamerayla çek → dosya yolu. İptal/izin yok/hata → `null`.
  @override
  Future<String?> takePhoto() => _pick(ImageSource.camera);

  /// Galeriden seç → dosya yolu. İptal/izin yok/hata → `null`.
  @override
  Future<String?> pickFromGallery() => _pick(ImageSource.gallery);

  /// Ortak seçim yolu. `pickImage` iptalde `null` döner; native exception
  /// (izin/kamera yok) güvenli `null`'a indirgenir.
  Future<String?> _pick(ImageSource source) async {
    try {
      final file = await _picker.pickImage(source: source);
      return file?.path;
    } catch (_) {
      return null;
    }
  }
}
