/// L2-065 — the phone's own text reading behind [ImageTextReader].
///
/// iPhone: the system's text reading on the device (`ImageTextBridge` in
/// `ios/Runner/AppDelegate.swift`, channel `lifeos.image.text`). Nothing is
/// downloaded, nothing is sent.
/// Android: not available until its on-device reading is decided. The
/// channel is not even called there, and no other reading stands in.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'package:lifeos/features/image_text/domain/image_text_reader.dart';

class PlatformImageTextReader implements ImageTextReader {
  PlatformImageTextReader({TargetPlatform? platform, MethodChannel? channel})
    : _platform = platform ?? defaultTargetPlatform,
      _channel = channel ?? const MethodChannel('lifeos.image.text');

  final TargetPlatform _platform;
  final MethodChannel _channel;

  @override
  bool get available => _platform == TargetPlatform.iOS;

  @override
  Future<ImageTextResult> read(
    String imagePath, {
    ImageTextCrop crop = ImageTextCrop.whole,
  }) async {
    if (!available) return const ImageTextUnavailable();
    try {
      final lines = await _channel.invokeListMethod<String>('readText', {
        'path': imagePath,
        if (!crop.isWhole) 'crop': crop.toMap(),
      });
      if (lines == null) return const ImageTextFailed();
      return ImageTextRead(List.unmodifiable(lines));
    } on MissingPluginException {
      return const ImageTextUnavailable();
    } on PlatformException catch (e) {
      return e.code == 'unavailable'
          ? const ImageTextUnavailable()
          : const ImageTextFailed();
    }
  }
}
