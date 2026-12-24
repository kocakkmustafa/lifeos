// L2-065 — through the REAL binding: the switch off reads nothing and asks
// for no photo; on an iPhone the phone's own reader is called over its
// channel with the crop; on Android it says "not available" without calling
// anything; closing the screen deletes the picked photo (real temp rules).

import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

import 'package:lifeos/app/di/image_text_reader_binding.dart';
import 'package:lifeos/features/brain/integrations/capture_services.dart';
import 'package:lifeos/features/image_text/domain/image_text_reader.dart';
import 'package:lifeos/features/image_text/domain/image_text_session.dart';
import 'package:lifeos/features/image_text/integrations/platform_image_text_reader.dart';

class _Paths extends PathProviderPlatform {
  _Paths(this.cache);
  final Directory cache;
  @override
  Future<String?> getTemporaryPath() async => cache.path;
}

class _Photos implements PhotoCaptureService {
  _Photos(this.path);
  final String path;
  int asked = 0;
  @override
  Future<bool> isAvailable() async => true;
  @override
  Future<String?> pickFromGallery() async {
    asked++;
    return path;
  }

  @override
  Future<String?> takePhoto() => pickFromGallery();
}

const _channel = MethodChannel('lifeos.image.text');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory root;
  late PathProviderPlatform previous;
  late File photo;
  late List<MethodCall> calls;

  setUp(() {
    root = Directory.systemTemp.createTempSync('l2_065_');
    final cache = Directory(p.join(root.path, 'cache'))..createSync();
    previous = PathProviderPlatform.instance;
    PathProviderPlatform.instance = _Paths(cache);
    photo = File(p.join(cache.path, 'image_picker_0F1E.jpg'))
      ..writeAsBytesSync([1, 2, 3]);
    calls = [];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_channel, (call) async {
          calls.add(call);
          return ['Milk 12,50', 'Total 20,00'];
        });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_channel, null);
    PathProviderPlatform.instance = previous;
    root.deleteSync(recursive: true);
  });

  ProviderContainer make(_Photos photos, {ImageTextReader? reader}) =>
      ProviderContainer(
        overrides: [
          photoCaptureServiceProvider.overrideWithValue(photos),
          if (reader != null) imageTextReaderProvider.overrideWithValue(reader),
        ],
      );

  test('switch off (the release state): no entry, no photo asked', () async {
    final photos = _Photos(photo.path);
    final c = make(photos);
    addTearDown(c.dispose);
    expect(c.read(imageTextReaderProvider), isA<NoImageTextReader>());
    expect(c.read(imageTextEntryProvider), isFalse);
    final s = c.read(imageTextSessionProvider);
    expect(await s.pick(gallery: true), ImageTextPick.unavailable);
    expect(photos.asked, 0);
    expect(calls, isEmpty);
  });

  test('on, iPhone: read on the device with the crop; closing deletes the '
      'photo', () async {
    final photos = _Photos(photo.path);
    final c = make(
      photos,
      reader: imageTextReaderFor(on: true, platform: TargetPlatform.iOS),
    );
    expect(c.read(imageTextReaderProvider), isA<PlatformImageTextReader>());
    expect(c.read(imageTextEntryProvider), isTrue);
    final sub = c.listen(imageTextSessionProvider, (_, _) {});
    final s = sub.read();
    expect(await s.pick(gallery: true), ImageTextPick.picked);
    final whole = await s.read();
    expect((whole! as ImageTextRead).lines, ['Milk 12,50', 'Total 20,00']);
    await s.read(crop: const ImageTextCrop(0.1, 0.5, 0.8, 0.25));
    expect(calls.map((x) => x.method), ['readText', 'readText']);
    expect(calls[0].arguments, {'path': photo.path});
    expect(calls[1].arguments, {
      'path': photo.path,
      'crop': {'left': 0.1, 'top': 0.5, 'width': 0.8, 'height': 0.25},
    });
    expect(photo.existsSync(), isTrue, reason: 'held while the screen reads');
    sub.close();
    c.dispose();
    await Future<void>.delayed(Duration.zero);
    await pumpEventQueue();
    expect(photo.existsSync(), isFalse, reason: 'nothing of the photo kept');
  });

  test(
    'on, Android: says not available, calls nothing, asks no photo',
    () async {
      final photos = _Photos(photo.path);
      final c = make(
        photos,
        reader: imageTextReaderFor(on: true, platform: TargetPlatform.android),
      );
      addTearDown(c.dispose);
      expect(c.read(imageTextEntryProvider), isTrue);
      final s = c.read(imageTextSessionProvider);
      expect(s.available, isFalse);
      expect(await s.pick(gallery: true), ImageTextPick.unavailable);
      expect(
        await c.read(imageTextReaderProvider).read(photo.path),
        isA<ImageTextUnavailable>(),
      );
      expect(photos.asked, 0);
      expect(calls, isEmpty);
    },
  );

  test('iPhone reader: a failed reading and a missing bridge are told '
      'apart', () async {
    final r = imageTextReaderFor(on: true, platform: TargetPlatform.iOS);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          _channel,
          (_) async => throw PlatformException(code: 'read_failed'),
        );
    expect(await r.read(photo.path), isA<ImageTextFailed>());
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          _channel,
          (_) async => throw PlatformException(code: 'unavailable'),
        );
    expect(await r.read(photo.path), isA<ImageTextUnavailable>());
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_channel, null);
    expect(await r.read(photo.path), isA<ImageTextUnavailable>());
  });
}
