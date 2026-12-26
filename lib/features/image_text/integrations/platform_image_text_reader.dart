/// L2-065 — the phone's own text reading behind [ImageTextReader].
///
/// iPhone: the system's text reading on the device (`ImageTextBridge` in
/// `ios/Runner/AppDelegate.swift`, channel `lifeos.image.text`). Nothing is
/// downloaded, nothing is sent.
/// Android: the model that comes with the app (`ImageTextService.kt`, same
/// channel), in a process without network. The package leaves its 32-bit ARM
/// library out (`android/app/build.gradle.kts`), so such a phone says "not
/// available" before a photo is asked for.
library;

import 'dart:ffi' show Abi;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'package:lifeos/features/image_text/domain/image_text_reader.dart';

class PlatformImageTextReader implements ImageTextReader {
  PlatformImageTextReader({
    required this.android,
    TargetPlatform? platform,
    Abi? abi,
    MethodChannel? channel,
  }) : _platform = platform ?? defaultTargetPlatform,
       _abi = abi ?? Abi.current(),
       _channel = channel ?? const MethodChannel('lifeos.image.text');

  final bool android;
  final TargetPlatform _platform;
  final Abi _abi;
  final MethodChannel _channel;

  @override
  bool get available => switch (_platform) {
    TargetPlatform.iOS => true,
    TargetPlatform.android => android && _abi != Abi.androidArm,
    _ => false,
  };

  @override
  bool get latinOnly => _platform == TargetPlatform.android;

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

  /// Android ends the process that reads. The iPhone reads inside the app
  /// and has nothing to end; its late answer is dropped by the session.
  @override
  Future<void> cancel() async {
    if (_platform != TargetPlatform.android || !available) return;
    try {
      await _channel.invokeMethod<void>('cancel');
    } on MissingPluginException {
      // No bridge, so no reading either.
    } on PlatformException {
      // The reading ends by itself at its time limit.
    }
  }
}
