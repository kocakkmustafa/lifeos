// Screen test of the record search on the iPhone simulator. It is not run by
// `flutter test`: integration_test/ios_record_search_trial.py turns the record
// search on in its own copy of the source, builds the app with this file as
// its entry point and starts it once per language. What the script and this
// file tell each other is as in device_trial_test.dart. All data is invented.
import 'dart:io';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lifeos/app/router.dart';
import 'package:lifeos/core/database/database_boot_manager.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/search/search_switch.dart';
import 'package:lifeos/core/services/memory_category_preferences.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/main.dart' as app;
import 'package:lifeos/shared/design/life_kit.dart';

import 'helpers/pump_app.dart' show pumpFor;
import 'helpers/record_search_seed.dart';
import 'helpers/record_search_steps.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  testWidgets('record search trial', (tester) async {
    final documents = await getApplicationDocumentsDirectory();
    final language = (await File(
      '${documents.path}/trial_phase',
    ).readAsString()).trim();
    final result = File('${documents.path}/trial_result');
    try {
      expect(kRecordSearch, isTrue, reason: 'this copy must have it on');
      await _startApp(tester);
      await askRecordSearch(
        tester,
        language,
        settle: () => pumpFor(tester, const Duration(milliseconds: 700)),
        picture: (name) => _picture(tester, documents, name),
      );
      await result.writeAsString('PASS', flush: true);
    } catch (error) {
      await _picture(tester, documents, 'failed');
      await result.writeAsString('FAIL: $error', flush: true);
      rethrow;
    }
  });
}

/// Starts the app as a person does, passes the first-run gates, turns the
/// areas on, writes the invented records and opens the search.
Future<void> _startApp(WidgetTester tester) async {
  // main() installs its own error handlers; the test needs its own back.
  final onFlutterError = FlutterError.onError;
  final onPlatformError = PlatformDispatcher.instance.onError;
  await app.main();
  FlutterError.onError = onFlutterError;
  PlatformDispatcher.instance.onError = onPlatformError;

  var opened = false;
  DatabaseBootManager.opened.then((_) => opened = true);
  await _until(tester, 'database open', () => opened);
  await pumpFor(tester, const Duration(seconds: 3));
  await HiveService.writeAgeDeclaration('adult');
  await HiveService.writeMedicalDisclaimerAccepted(true);
  await HiveService.writeOnboardingCompleted(true);
  final prefs = await SharedPreferences.getInstance();
  for (final category in MemoryCategoryPreferences.categories) {
    await prefs.setBool(MemoryCategoryPreferences.key(category), true);
  }
  router.go('/home');
  router.refresh();
  await _until(
    tester,
    'home screen',
    () => find.byType(LifeDock).evaluate().isNotEmpty,
  );

  final container = ProviderScope.containerOf(
    tester.element(find.byType(LifeDock)),
  );
  container.invalidate(memoryCategoryPreferencesProvider);
  await seedSearchRecords(container.read(appDatabaseProvider), DateTime.now());
  router.push('/search');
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
