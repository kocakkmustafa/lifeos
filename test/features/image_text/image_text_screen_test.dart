// L2-065 — the caller and the screen through the real binding: the journal
// entry shows the entry only with the reader bound; a picked photo is read
// on the device, figures are marked, a wrong figure is fixed, a part is read
// again, and only the corrected text lands in the entry field (nothing is
// saved). Android reads Latin letters only and says so; in a language with
// other letters, or on a 32-bit phone, no photo is asked for.

import 'dart:ffi' show Abi;
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

import 'package:lifeos/app/di/image_text_reader_binding.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/features/brain/integrations/capture_services.dart';
import 'package:lifeos/features/today/presentation/screens/ai_journal_entry_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';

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

class _Paths extends PathProviderPlatform {
  _Paths(this.cache);
  final Directory cache;
  @override
  Future<String?> getTemporaryPath() async => cache.path;
}

// A 4x2 PNG, so the crop area has a real size.
final _png = <int>[
  0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0x00, 0x00, 0x00, 0x0D, //
  0x49, 0x48, 0x44, 0x52, 0x00, 0x00, 0x00, 0x04, 0x00, 0x00, 0x00, 0x02, //
  0x08, 0x02, 0x00, 0x00, 0x00, 0xF0, 0xCA, 0xEA, 0x34, 0x00, 0x00, 0x00, //
  0x10, 0x49, 0x44, 0x41, 0x54, 0x78, 0x9C, 0x63, 0xF8, 0xCF, 0xC0, 0x00, //
  0x47, 0x0C, 0xC8, 0x1C, 0x00, 0x6F, 0xAA, 0x07, 0xF9, 0x80, 0xDC, 0x00, //
  0x28, 0x00, 0x00, 0x00, 0x00, 0x49, 0x45, 0x4E, 0x44, 0xAE, 0x42, 0x60, //
  0x82, //
];

void main() {
  late Directory dir;
  late File photo;
  late List<MethodCall> calls;
  late PathProviderPlatform previous;

  setUp(() {
    dir = Directory.systemTemp.createTempSync('l2_065_screen_');
    // The picker's copy in the app's temporary root (an own copy).
    photo = File('${dir.path}/image_picker_1.png')..writeAsBytesSync(_png);
    previous = PathProviderPlatform.instance;
    PathProviderPlatform.instance = _Paths(dir);
    calls = [];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_channel, (call) async {
          calls.add(call);
          final crop = (call.arguments as Map)['crop'];
          return crop == null ? ['Milk 12,58', 'Thank you'] : ['Total 20,00'];
        });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_channel, null);
    PathProviderPlatform.instance = previous;
    dir.deleteSync(recursive: true);
  });

  Future<void> pump(
    WidgetTester tester, {
    PhotoCaptureService? photos,
    TargetPlatform? platform,
    Abi? abi,
    Locale locale = const Locale('en'),
  }) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          if (photos != null)
            photoCaptureServiceProvider.overrideWithValue(photos),
          if (platform != null)
            imageTextReaderProvider.overrideWithValue(
              imageTextReaderFor(
                on: true,
                android: platform == TargetPlatform.android,
                platform: platform,
                abi: abi,
              ),
            ),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: locale,
          home: const AiJournalEntryScreen(),
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('switch off: the journal entry offers no photo reading', (
    tester,
  ) async {
    await pump(tester);
    expect(find.byKey(const Key('aiJournal.readPhoto')), findsNothing);
  });

  testWidgets('iPhone: read, fix a figure, read a part, use the text', (
    tester,
  ) async {
    final photos = _Photos(photo.path);
    await pump(tester, photos: photos, platform: TargetPlatform.iOS);
    await tester.tap(find.byKey(const Key('aiJournal.readPhoto')));
    await tester.pumpAndSettle();
    expect(find.text('Text from a photo'), findsOneWidget);
    expect(calls, isEmpty, reason: 'nothing read before a photo is chosen');

    await tester.runAsync(() async {
      await tester.tap(find.byKey(const Key('imageText.gallery')));
      await tester.pump();
      // Let the file image decode so the crop area gets its size.
      for (var i = 0; i < 20; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
        await tester.pump();
        if (find.byKey(const Key('imageText.cropArea')).evaluate().isNotEmpty) {
          break;
        }
      }
    });
    await tester.pump();
    expect(photos.asked, 1);
    expect(calls.single.arguments, {'path': photo.path});
    expect(find.byKey(const Key('imageText.figure.0')), findsOneWidget);
    expect(find.byKey(const Key('imageText.figure.1')), findsNothing);
    expect(find.byKey(const Key('imageText.checkFigures')), findsOneWidget);

    // Fix the wrongly read figure.
    await tester.enterText(
      find.byKey(const Key('imageText.line.0')),
      'Milk 12,50',
    );
    await tester.pumpAndSettle();

    // Crop: a drag over the lower half, then read only that part.
    final area = find.byKey(const Key('imageText.cropArea'));
    expect(area, findsOneWidget);
    final box = tester.getRect(area);
    await tester.dragFrom(
      box.topLeft + Offset(box.width * 0.05, box.height * 0.55),
      Offset(box.width * 0.9, box.height * 0.4),
    );
    await tester.pump();
    await tester.ensureVisible(find.byKey(const Key('imageText.readPart')));
    await tester.tap(find.byKey(const Key('imageText.readPart')));
    await tester.pumpAndSettle();
    final crop = (calls.last.arguments as Map)['crop'] as Map;
    expect(crop['top'] as double, closeTo(0.55, 0.05));
    expect(crop['height'] as double, closeTo(0.4, 0.05));
    expect(find.text('Total 20,00'), findsOneWidget);

    // The whole photo again, fix, use.
    await tester.ensureVisible(find.byKey(const Key('imageText.whole')));
    await tester.tap(find.byKey(const Key('imageText.whole')));
    await tester.pumpAndSettle();
    expect((calls.last.arguments as Map).containsKey('crop'), isFalse);
    await tester.enterText(
      find.byKey(const Key('imageText.line.0')),
      'Milk 12,50',
    );
    await tester.pump();
    await tester.ensureVisible(find.byKey(const Key('imageText.use')));
    await tester.tap(find.byKey(const Key('imageText.use')));
    await tester.pumpAndSettle();

    expect(find.text('Text from a photo'), findsNothing);
    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.controller!.text, 'Milk 12,50\nThank you');
    // Leaving the screen let the photo go: nothing of it is kept.
    await tester.runAsync(() async {
      for (var i = 0; i < 50 && photo.existsSync(); i++) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
    });
    expect(photo.existsSync(), isFalse);
  });

  testWidgets('back without using: the field stays empty, the photo goes', (
    tester,
  ) async {
    await pump(
      tester,
      photos: _Photos(photo.path),
      platform: TargetPlatform.iOS,
    );
    await tester.tap(find.byKey(const Key('aiJournal.readPhoto')));
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      await tester.tap(find.byKey(const Key('imageText.gallery')));
      await Future<void>.delayed(const Duration(milliseconds: 50));
    });
    await tester.pumpAndSettle();
    expect(find.text('Milk 12,58'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.controller!.text, isEmpty);
    await tester.runAsync(() async {
      for (var i = 0; i < 50 && photo.existsSync(); i++) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
    });
    expect(photo.existsSync(), isFalse);
  });

  testWidgets('another account before "use": its text never lands', (
    tester,
  ) async {
    addTearDown(() => ScopeService.setCurrentUserId(null));
    ScopeService.setCurrentUserId('owner-a');
    await pump(
      tester,
      photos: _Photos(photo.path),
      platform: TargetPlatform.iOS,
    );
    await tester.tap(find.byKey(const Key('aiJournal.readPhoto')));
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      await tester.tap(find.byKey(const Key('imageText.gallery')));
      await Future<void>.delayed(const Duration(milliseconds: 50));
    });
    await tester.pumpAndSettle();
    expect(find.text('Milk 12,58'), findsOneWidget);
    ScopeService.setCurrentUserId('owner-b');
    await tester.ensureVisible(find.byKey(const Key('imageText.use')));
    await tester.tap(find.byKey(const Key('imageText.use')));
    await tester.pumpAndSettle();
    expect(find.text('Milk 12,58'), findsNothing);
    expect(find.text('Text from a photo'), findsOneWidget);
    await tester.runAsync(() async {
      for (var i = 0; i < 50 && photo.existsSync(); i++) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
    });
    expect(photo.existsSync(), isFalse);
    await tester.pageBack();
    await tester.pumpAndSettle();
    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.controller!.text, isEmpty);
  });

  testWidgets('another account or a wipe while the text is open, before or '
      'after "use": it is gone at once', (tester) async {
    addTearDown(() => ScopeService.setCurrentUserId(null));
    for (final (used, wiped) in [
      (false, false),
      (true, false),
      (false, true),
      (true, true),
    ]) {
      if (!photo.existsSync()) photo.writeAsBytesSync(_png);
      ScopeService.setCurrentUserId('a');
      await pump(
        tester,
        photos: _Photos(photo.path),
        platform: TargetPlatform.iOS,
      );
      await tester.tap(find.byKey(const Key('aiJournal.readPhoto')));
      await tester.pumpAndSettle();
      await tester.runAsync(() async {
        await tester.tap(find.byKey(const Key('imageText.gallery')));
        await Future<void>.delayed(const Duration(milliseconds: 50));
      });
      await tester.pumpAndSettle();
      expect(find.text('Milk 12,58'), findsOneWidget);
      if (used) {
        await tester.ensureVisible(find.byKey(const Key('imageText.use')));
        await tester.tap(find.byKey(const Key('imageText.use')));
        await tester.pumpAndSettle();
        expect(find.textContaining('Milk 12,58'), findsOneWidget);
      }
      if (wiped) {
        await tester.runAsync(() => BackupLifecycle.wipe(() async {}));
      } else {
        ScopeService.setCurrentUserId('b');
      }
      await tester.pumpAndSettle();
      expect(
        find.textContaining('Milk'),
        findsNothing,
        reason: 'used: $used, wiped: $wiped',
      );
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('Android: says which letters it reads, then reads', (
    tester,
  ) async {
    await pump(
      tester,
      photos: _Photos(photo.path),
      platform: TargetPlatform.android,
      abi: Abi.androidArm64,
    );
    await tester.tap(find.byKey(const Key('aiJournal.readPhoto')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('imageText.latinOnly')), findsOneWidget);
    await tester.runAsync(() async {
      await tester.tap(find.byKey(const Key('imageText.gallery')));
      await Future<void>.delayed(const Duration(milliseconds: 50));
    });
    await tester.pumpAndSettle();
    expect(find.text('Milk 12,58'), findsOneWidget);
    await tester.ensureVisible(find.byKey(const Key('imageText.use')));
    await tester.tap(find.byKey(const Key('imageText.use')));
    await tester.pumpAndSettle();
    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.controller!.text, 'Milk 12,58\nThank you');
  });

  testWidgets('Android in a language with other letters: a plain answer, no '
      'photo asked, nothing read; the iPhone still reads there', (
    tester,
  ) async {
    for (final locale in const [
      Locale('ja'),
      Locale('ar'),
      Locale('hi'),
      Locale('ko'),
      Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hans'),
    ]) {
      final photos = _Photos(photo.path);
      await pump(
        tester,
        photos: photos,
        platform: TargetPlatform.android,
        abi: Abi.androidArm64,
        locale: locale,
      );
      await tester.tap(find.byKey(const Key('aiJournal.readPhoto')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('imageText.otherLetters')), findsOneWidget);
      expect(find.byKey(const Key('imageText.gallery')), findsNothing);
      expect(find.byKey(const Key('imageText.camera')), findsNothing);
      expect(
        find.text(lookupAppLocalizations(locale).imageTextIntro),
        findsNothing,
        reason: 'no photo is read here, so nothing is said about one',
      );
      expect(photos.asked, 0);
      expect(calls, isEmpty);
      await tester.pumpWidget(const SizedBox());
    }
    await pump(
      tester,
      photos: _Photos(photo.path),
      platform: TargetPlatform.iOS,
      locale: const Locale('ja'),
    );
    await tester.tap(find.byKey(const Key('aiJournal.readPhoto')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('imageText.otherLetters')), findsNothing);
    expect(find.byKey(const Key('imageText.latinOnly')), findsNothing);
    expect(find.byKey(const Key('imageText.gallery')), findsOneWidget);
  });

  testWidgets('32-bit Android: says it cannot read, asks for no photo', (
    tester,
  ) async {
    final photos = _Photos(photo.path);
    await pump(
      tester,
      photos: photos,
      platform: TargetPlatform.android,
      abi: Abi.androidArm,
    );
    await tester.tap(find.byKey(const Key('aiJournal.readPhoto')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('imageText.unavailable')), findsOneWidget);
    expect(find.byKey(const Key('imageText.gallery')), findsNothing);
    expect(photos.asked, 0);
    expect(calls, isEmpty);
  });
}
