import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import 'package:lifeos/features/today/domain/receipt_scan_service.dart';

/// FK6 gerçek uçlar. DI: `main.dart` açılış override'ı.
///
/// Kamera yalnız [ReceiptImageSource.capture] çağrılınca açılır; sistem izni
/// de o an (ilk kez) istenir. Galeri yok: fiş tarama yalnız kameradır.
class ImagePickerReceiptSource implements ReceiptImageSource {
  ImagePickerReceiptSource({ImagePicker? picker})
    : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  @override
  Future<String?> capture() async {
    try {
      final file = await _picker.pickImage(
        source: ImageSource.camera,
        // OCR için yeterli; bellekte ve geçici dosyada daha az yer.
        maxWidth: 2400,
        // Konum/EXIF meta verisi istenmez (fotoğraf arşivi izni de gerekmez).
        requestFullMetadata: false,
      );
      return file?.path;
    } catch (_) {
      return null;
    }
  }
}

/// Cihazdaki metin tanıma: iOS'ta Apple Vision (`AppDelegate.swift`),
/// Android'de uygulamayla gelen ML Kit modeli (`MainActivity.kt`).
/// Model indirme ya da ağ çağrısı yok.
class PlatformReceiptTextReader implements ReceiptTextReader {
  const PlatformReceiptTextReader();

  static const _channel = MethodChannel('lifeos.receipt.ocr');

  @override
  Future<List<String>?> readLines(String imagePath) async {
    try {
      final lines = await _channel.invokeListMethod<String>('readLines', {
        'path': imagePath,
      });
      return lines;
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }
}
