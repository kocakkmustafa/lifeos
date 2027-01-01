// Screen test for the iPhone simulator: what was typed, chosen and not yet
// confirmed in the chat is there after the app was stopped from outside, and
// only for the account it was given to. It is not run by `flutter test`:
// integration_test/ios_draft_stop_trial.py builds the app with this file as
// its entry point and starts it once per step. What the script and this file
// tell each other is as in device_trial_test.dart, with one difference: after
// "PASS" this file goes on running, and the script stops the app.
//
// There is no server: the account of a step is set the way the app itself
// applies an account change. The system's photo picker is replaced, in this
// build only, by one that hands out an invented picture. All data is invented.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
// ignore: depend_on_referenced_packages, the picker of the phone is replaced here
import 'package:image_picker_platform_interface/image_picker_platform_interface.dart';
import 'package:integration_test/integration_test.dart';
import 'package:path_provider/path_provider.dart';

import 'package:lifeos/app/router.dart';
import 'package:lifeos/core/database/database_boot_manager.dart';
import 'package:lifeos/core/services/account_switch_barrier.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/features/today/data/models/daily_entry.dart';
import 'package:lifeos/features/today/domain/providers/health_entry_providers.dart';
import 'package:lifeos/main.dart' as app;
import 'package:lifeos/shared/design/life_kit.dart';

import 'helpers/pump_app.dart' show pumpFor;

const String _accountA = 'trial-account-a';
const String _accountB = 'trial-account-b';
const String _line = 'zzqx remember the blue folder';
const String _cardLine = 'drank 500 ml water';

const _input = ValueKey('chat-input');
const _send = ValueKey('chat-send');
const _plus = ValueKey('chat-plus');

/// The button of a card that writes it (`chatApprove`, English).
const String _approve = 'Approve';

class _InventedPicture extends ImagePickerPlatform {
  @override
  Future<XFile?> getImageFromSource({
    required ImageSource source,
    ImagePickerOptions options = const ImagePickerOptions(),
  }) async {
    final recorder = ui.PictureRecorder();
    Canvas(recorder)
      ..drawColor(const Color(0xFF1B6E8C), BlendMode.src)
      ..drawCircle(
        const Offset(120, 120),
        70,
        Paint()..color = const Color(0xFFF2B134),
      );
    final image = await recorder.endRecording().toImage(240, 240);
    final png = await image.toByteData(format: ui.ImageByteFormat.png);
    // Named like the picker's own copy, so that the app may move it.
    final file = File(
      '${(await getTemporaryDirectory()).path}/image_picker_trial.png',
    );
    await file.writeAsBytes(png!.buffer.asUint8List(), flush: true);
    return XFile(file.path);
  }
}

/// The picture as the chat shows it: a file of the held chat folder.
final Finder _photo = find.byWidgetPredicate(
  (widget) => switch (widget) {
    Image(image: final FileImage image) => image.file.path.contains(
      'lifeos_sohbet_taslak',
    ),
    _ => false,
  },
  description: 'the kept chat photo',
);

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  testWidgets('draft stop trial', (tester) async {
    final documents = await getApplicationDocumentsDirectory();
    final phase = (await File(
      '${documents.path}/trial_phase',
    ).readAsString()).trim();
    final result = File('${documents.path}/trial_result');
    try {
      await _startApp(tester);
      ImagePickerPlatform.instance = _InventedPicture();
      switch (phase) {
        // A types a line, does not send it, and chooses a picture.
        case 'type':
          await _as(tester, _accountA);
          await _openChat(tester);
          await _type(tester, _line);
          await tester.tap(find.byKey(_plus));
          await pumpFor(tester);
          await tester.tap(find.byIcon(Icons.photo_library_outlined));
          await _until(tester, 'the photo', () => _present(_photo));
          _sees(tester, line: _line, photos: 1);
          await _picture(tester, documents, 'typed');
        // After a stop, as A.
        case 'back':
          await _as(tester, _accountA);
          await _openChat(tester);
          await _until(tester, 'the photo', () => _present(_photo));
          await pumpFor(tester, const Duration(seconds: 2));
          _sees(tester, line: _line, photos: 1);
          await _picture(tester, documents, 'back');
        // The account changes with the chat open.
        case 'other':
          await _as(tester, _accountA);
          await _openChat(tester);
          await _until(tester, 'the photo', () => _present(_photo));
          await _as(tester, _accountB);
          await pumpFor(tester, const Duration(seconds: 2));
          _sees(tester, line: '', photos: 0);
          await _picture(tester, documents, 'other-account');
        case 'other-again':
          await _as(tester, _accountB);
          await _openChat(tester);
          await pumpFor(tester, const Duration(seconds: 4));
          _sees(tester, line: '', photos: 0);
          await _picture(tester, documents, 'other-account-after-stop');
        // Back to A: a line that gives a card, left unconfirmed.
        case 'card':
          await _as(tester, _accountA);
          await _openChat(tester);
          await _until(tester, 'the photo', () => _present(_photo));
          _sees(tester, line: _line, photos: 1);
          await _type(tester, _cardLine);
          await tester.tap(find.byKey(_send));
          await _until(tester, 'the card', () => _present(_card));
          expect(_card, findsOneWidget);
          expect(await _water(tester), isEmpty, reason: 'nothing is saved yet');
          await _picture(tester, documents, 'card');
        case 'confirm':
          await _as(tester, _accountA);
          await _openChat(tester);
          await _until(tester, 'the card again', () => _present(_card));
          await pumpFor(tester, const Duration(seconds: 2));
          expect(_card, findsOneWidget, reason: 'one card, once');
          expect(await _water(tester), isEmpty, reason: 'nothing is saved yet');
          await tester.ensureVisible(_card);
          await pumpFor(tester);
          await tester.tap(_card);
          await _until(tester, 'card written', () => !_present(_card));
          await pumpFor(tester, const Duration(seconds: 2));
          expect(await _water(tester), [500], reason: 'one record');
          await _picture(tester, documents, 'confirmed');
        // One record also after another stop; then out and in again.
        case 'sign-again':
          await _as(tester, _accountA);
          await _openChat(tester);
          await _until(tester, 'the photo', () => _present(_photo));
          await pumpFor(tester, const Duration(seconds: 4));
          expect(_card, findsNothing, reason: 'the card is not offered again');
          expect(await _water(tester), [500], reason: 'still one record');
          _sees(tester, line: '', photos: 1);
          await _as(tester, null);
          await pumpFor(tester, const Duration(seconds: 2));
          _sees(tester, line: '', photos: 0);
          await _as(tester, _accountA);
          await _until(tester, 'the photo', () => _present(_photo));
          await pumpFor(tester, const Duration(seconds: 2));
          _sees(tester, line: '', photos: 1);
          await _picture(tester, documents, 'signed-in-again');
        default:
          fail('unknown phase $phase');
      }
      await result.writeAsString('PASS', flush: true);
    } catch (error) {
      await _picture(tester, documents, 'failed-$phase');
      await result.writeAsString('FAIL: $error', flush: true);
      rethrow;
    }
    // The app stays as it is: the script stops it from outside. Ending the
    // test would take the screen down and let the chat close in order.
    while (true) {
      await pumpFor(tester);
    }
  });
}

final Finder _card = find.text(_approve);

bool _present(Finder finder) => finder.evaluate().isNotEmpty;

/// What the chat holds now: the words in the field and the pictures.
void _sees(WidgetTester tester, {required String line, required int photos}) {
  final field = tester.widget<TextField>(find.byKey(_input));
  expect(field.controller!.text, line, reason: 'the field');
  expect(_photo, findsNWidgets(photos), reason: 'the photo');
  for (final element in _photo.evaluate()) {
    final image = (element.widget as Image).image as FileImage;
    expect(image.file.existsSync(), isTrue, reason: 'the photo file');
  }
}

Future<void> _type(WidgetTester tester, String text) async {
  // A field takes no text in an integration build unless it was tapped.
  await tester.tap(find.byKey(_input));
  await pumpFor(tester);
  await tester.enterText(find.byKey(_input), text);
  await pumpFor(tester);
  expect(
    tester.widget<TextField>(find.byKey(_input)).controller!.text,
    text,
    reason: 'the keyboard input arrived',
  );
}

/// Starts the app as a person does and passes the first-run gates.
Future<void> _startApp(WidgetTester tester) async {
  // main() installs its own error handlers; the test needs its own back.
  final onFlutterError = FlutterError.onError;
  final onPlatformError = ui.PlatformDispatcher.instance.onError;
  await app.main();
  FlutterError.onError = onFlutterError;
  ui.PlatformDispatcher.instance.onError = onPlatformError;

  var opened = false;
  DatabaseBootManager.opened.then((_) => opened = true);
  await _until(tester, 'database open', () => opened);
  await pumpFor(tester, const Duration(seconds: 3));
  await HiveService.writeAgeDeclaration('adult');
  await HiveService.writeMedicalDisclaimerAccepted(true);
  await HiveService.writeOnboardingCompleted(true);
  router.go('/home');
  router.refresh();
  await _until(tester, 'home screen', () => _present(find.byType(LifeDock)));
}

/// The account of now becomes [userId] (null: signed out).
Future<void> _as(WidgetTester tester, String? userId) async {
  await AccountSwitchBarrier.switchTo(userId);
  await pumpFor(tester);
}

Future<void> _openChat(WidgetTester tester) async {
  router.push('/chat');
  await _until(tester, 'the chat', () => _present(find.byKey(_input)));
  await pumpFor(tester, const Duration(seconds: 2));
}

/// The water entries of the account of now, in ml: one value per record, of
/// any day, so that a second record is seen whatever day it was written for.
Future<List<double>> _water(WidgetTester tester) async {
  final container = ProviderScope.containerOf(
    tester.element(find.byKey(_input)),
  );
  final repository = container.read(dailyEntryRepositoryProvider);
  await repository.ensureBoxOpen();
  return [
    for (final entry in repository.listEntriesByDateRange(
      DateTime(2000),
      DateTime(2100),
      TrackerTypes.hydrationMl,
    ))
      entry.value,
  ];
}

Future<void> _until(
  WidgetTester tester,
  String what,
  bool Function() done,
) async {
  for (var i = 0; i < 300; i++) {
    if (done()) return;
    await pumpFor(tester, const Duration(milliseconds: 200));
  }
  fail('not reached within 60 seconds: $what');
}

/// Asks the host for a picture of the whole screen, status bar included.
Future<void> _picture(
  WidgetTester tester,
  Directory documents,
  String name,
) async {
  final request = File('${documents.path}/trial_shot');
  await request.writeAsString(name, flush: true);
  await _until(tester, 'picture $name', () => !request.existsSync());
}
