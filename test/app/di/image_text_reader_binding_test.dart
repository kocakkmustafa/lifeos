// L2-065 — through the REAL binding: the switch off reads nothing and asks
// for no photo; on an iPhone and on Android the phone's reader is called over
// its channel with the crop; on 32-bit Android it says "not available"
// without calling anything; closing the screen deletes the picked photo (real temp rules).

import 'dart:async';
import 'dart:ffi' show Abi;
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

import 'package:lifeos/app/di/image_text_reader_binding.dart';
import 'package:lifeos/core/localization/app_locale.dart';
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
    final s = c.read(imageTextSessionFactoryProvider)();
    expect(await s.pick(gallery: true), ImageTextPick.unavailable);
    expect(photos.asked, 0);
    expect(calls, isEmpty);
  });

  test('on, iPhone: read on the device with the crop; letting go deletes '
      'the photo', () async {
    final photos = _Photos(photo.path);
    final c = make(
      photos,
      reader: imageTextReaderFor(
        on: true,
        android: false,
        platform: TargetPlatform.iOS,
      ),
    );
    addTearDown(c.dispose);
    expect(c.read(imageTextReaderProvider), isA<PlatformImageTextReader>());
    expect(c.read(imageTextEntryProvider), isTrue);
    final s = c.read(imageTextSessionFactoryProvider)();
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
    await s.release();
    expect(photo.existsSync(), isFalse, reason: 'nothing of the photo kept');
  });

  test('on, Android: read on the phone over the same channel, with the crop; '
      'letting go deletes the photo', () async {
    final photos = _Photos(photo.path);
    final c = make(
      photos,
      reader: imageTextReaderFor(
        on: true,
        android: true,
        platform: TargetPlatform.android,
        abi: Abi.androidArm64,
      ),
    );
    addTearDown(c.dispose);
    expect(c.read(imageTextEntryProvider), isTrue);
    expect(c.read(imageTextReaderProvider).latinOnly, isTrue);
    final s = c.read(imageTextSessionFactoryProvider)();
    expect(await s.pick(gallery: true), ImageTextPick.picked);
    final whole = await s.read();
    expect((whole! as ImageTextRead).lines, ['Milk 12,50', 'Total 20,00']);
    await s.read(crop: const ImageTextCrop(0.1, 0.5, 0.8, 0.25));
    expect(calls.map((x) => x.arguments), [
      {'path': photo.path},
      {
        'path': photo.path,
        'crop': {'left': 0.1, 'top': 0.5, 'width': 0.8, 'height': 0.25},
      },
    ]);
    await s.release();
    expect(photo.existsSync(), isFalse, reason: 'nothing of the photo kept');
  });

  test('on, 32-bit Android: says not available, calls nothing, asks no '
      'photo', () async {
    final photos = _Photos(photo.path);
    final c = make(
      photos,
      reader: imageTextReaderFor(
        on: true,
        android: true,
        platform: TargetPlatform.android,
        abi: Abi.androidArm,
      ),
    );
    addTearDown(c.dispose);
    expect(c.read(imageTextEntryProvider), isTrue);
    final s = c.read(imageTextSessionFactoryProvider)();
    expect(s.available, isFalse);
    expect(await s.pick(gallery: true), ImageTextPick.unavailable);
    expect(
      await c.read(imageTextReaderProvider).read(photo.path),
      isA<ImageTextUnavailable>(),
    );
    expect(photos.asked, 0);
    expect(calls, isEmpty);
  });

  test('on, but Android not turned on yet: an Android phone says not '
      'available, asks no photo and calls nothing', () async {
    final photos = _Photos(photo.path);
    final c = make(
      photos,
      reader: imageTextReaderFor(
        on: true,
        platform: TargetPlatform.android,
        abi: Abi.androidArm64,
      ),
    );
    addTearDown(c.dispose);
    final s = c.read(imageTextSessionFactoryProvider)();
    expect(await s.pick(gallery: true), ImageTextPick.unavailable);
    expect(photos.asked, 0);
    expect(calls, isEmpty);
  });

  test('left while reading: Android is told to end the reading, the iPhone '
      'has nothing to end', () async {
    for (final (platform, told) in [
      (TargetPlatform.android, ['readText', 'cancel']),
      (TargetPlatform.iOS, ['readText']),
    ]) {
      final answer = Completer<List<String>>();
      final heard = <String>[];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(_channel, (call) async {
            heard.add(call.method);
            return call.method == 'readText' ? answer.future : null;
          });
      final c = make(
        _Photos(photo.path),
        reader: imageTextReaderFor(
          on: true,
          android: platform == TargetPlatform.android,
          platform: platform,
          abi: Abi.androidArm64,
        ),
      );
      addTearDown(c.dispose);
      final s = c.read(imageTextSessionFactoryProvider)();
      await s.pick(gallery: true);
      final late = s.read();
      await pumpEventQueue();
      await s.close();
      answer.complete(['late']);
      expect(await late, isNull);
      expect(heard, told, reason: '$platform');
    }
  });

  test('every app language is placed: Latin letters or not', () {
    expect(
      {
        for (final l in AppLocale.supported)
          if (!kLatinLetterLanguages.contains(l.languageCode)) l.languageCode,
      },
      {'ar', 'hi', 'ja', 'ko', 'zh'},
    );
    expect(
      imageTextReaderFor(
        on: true,
        android: false,
        platform: TargetPlatform.iOS,
      ).latinOnly,
      isFalse,
    );
  });

  test('iPhone reader: a failed reading and a missing bridge are told '
      'apart', () async {
    final r = imageTextReaderFor(
      on: true,
      android: false,
      platform: TargetPlatform.iOS,
    );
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
