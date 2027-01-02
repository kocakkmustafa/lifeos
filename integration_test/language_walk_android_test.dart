// Screen test of the main screens in every language at the largest text size,
// for the Android emulator (L2-194, L2-195). It is not run by `flutter test`:
// the CI job builds the app with this file as its entry point, and
// integration_test/android_language_walk.py sets Android's font size to its
// largest step and starts the app a few times, each start with its own few
// languages so that none runs long, and reads what this file writes into the
// app's documents folder:
//   trial_phase   written by the script: "walk1", "walk2" and so on
//   trial_shot    written here: "take a picture now"; the script deletes it
//   trial_result  written here: "PASS" or "FAIL: ..."
// The app's own main() runs and the language is changed inside the running
// app. All data is invented and stays on the emulator.
//
// Red on: a layout error, a text still holding a bracket placeholder, a screen
// that does not appear or a language that is not applied. Every screen of
// every language is walked before the test fails, so one run shows all.
import 'dart:async';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:path_provider/path_provider.dart';

import 'package:lifeos/app/router.dart';
import 'package:lifeos/core/auth/auth_link.dart';
import 'package:lifeos/core/database/database_boot_manager.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/localization/app_locale.dart';
import 'package:lifeos/core/localization/locale_preferences.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/features/brain/presentation/brain_insights_screen.dart';
import 'package:lifeos/features/health/health_screen.dart';
import 'package:lifeos/features/routines/routines_list_screen.dart';
import 'package:lifeos/features/settings/settings_screen.dart';
import 'package:lifeos/features/today/today_screen.dart';
import 'package:lifeos/main.dart' as app;
import 'package:lifeos/shared/design/life_kit.dart';

import 'helpers/pump_app.dart' show pumpFor;
import 'helpers/record_search_seed.dart';

/// The main screens: the name of the picture, the path and the screen.
const _screens = <(String, String, Type)>[
  ('today', '/today', TodayScreen),
  ('health', '/health', HealthScreen),
  ('routines', '/routines', RoutinesListScreen),
  ('insights', '/insights/cross-domain', BrainInsightsScreen),
  ('settings', '/settings', SettingsScreen),
];

/// The languages of one start; android_language_walk.py has the same count of
/// starts.
const _perStart = 5;
const _starts = 3;

/// A placeholder that was never filled in, or a key shown instead of words.
final _bracket = RegExp(r'\{[^{}\n]*\}|\[[^\[\]\n]*\]');

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  testWidgets('every language at the largest text size', (tester) async {
    final documents = await getApplicationDocumentsDirectory();
    final result = File('${documents.path}/trial_result');
    final walk = _Walk(tester, documents);
    try {
      final phase = (await File(
        '${documents.path}/trial_phase',
      ).readAsString()).trim();
      final start = int.parse(phase.replaceFirst('walk', ''));
      expect(
        AppLocale.supported.length,
        lessThanOrEqualTo(_perStart * _starts),
        reason: 'a language would be left out: one more start is needed',
      );
      // The first start writes the records; the later ones find them.
      await walk.startApp(writeRecords: start == 1);
      await walk.languages(
        AppLocale.supported.skip((start - 1) * _perStart).take(_perStart),
      );
      // An error outside a screen's walk must not end in "PASS".
      final stray = tester.takeException();
      if (stray != null) walk.faults.add('outside the screens: $stray');
      expect(
        walk.faults,
        isEmpty,
        reason: '${walk.faults.length} fault(s):\n${walk.faults.join('\n')}',
      );
      await result.writeAsString('PASS', flush: true);
    } catch (error) {
      final report = walk.faults.isEmpty
          ? 'FAIL: $error'
          : 'FAIL: ${walk.faults.length} fault(s)\n${walk.faults.join('\n')}';
      debugPrint(report);
      await result.writeAsString(report, flush: true);
      rethrow;
    }
  });
}

class _Walk {
  _Walk(this.tester, this.documents);

  final WidgetTester tester;
  final Directory documents;

  /// One line per language, screen and kind of fault.
  final faults = <String>{};

  /// Starts the app as a person does, passes the first-run gates and, when
  /// asked, writes the invented records.
  Future<void> startApp({required bool writeRecords}) async {
    // main() installs its own error handlers; the test needs its own back.
    final onFlutterError = FlutterError.onError;
    final onPlatformError = PlatformDispatcher.instance.onError;
    await app.main();
    FlutterError.onError = onFlutterError;
    PlatformDispatcher.instance.onError = onPlatformError;

    var opened = false;
    unawaited(DatabaseBootManager.opened.then((_) => opened = true));
    await until('database open', () => opened);
    await pumpFor(tester, const Duration(seconds: 3));
    await HiveService.writeAgeDeclaration('adult');
    await HiveService.writeMedicalDisclaimerAccepted(true);
    await HiveService.writeOnboardingCompleted(true);
    router.go('/home');
    router.refresh();
    await until('home screen', () => _there(find.byType(LifeDock)));
    if (!writeRecords) return;
    await seedSearchRecords(
      _container().read(appDatabaseProvider),
      DateTime.now(),
    );
  }

  ProviderContainer _container() =>
      ProviderScope.containerOf(tester.element(find.byType(LifeDock)));

  Future<void> languages(Iterable<Locale> chosenOnes) async {
    for (final locale in chosenOnes) {
      final tag = locale.toLanguageTag();
      router.go('/home');
      await until('home screen', () => _there(find.byType(LifeDock)));
      final chosen = await _container()
          .read(localePreferencesProvider.notifier)
          .select(tag);
      expect(chosen, isTrue, reason: 'language $tag can be chosen');
      await pumpFor(tester);
      for (final (name, path, screen) in _screens) {
        await _walkScreen(locale, tag, name, path, screen);
      }
    }
  }

  Future<void> _walkScreen(
    Locale locale,
    String tag,
    String name,
    String path,
    Type screen,
  ) async {
    final where = '$tag $name';
    void fault(String what) => faults.add('$where: $what');

    // A page outside the frame first, so that the screen and the dock are
    // built anew and a layout error of this language is reported again.
    router.go(kAuthLinkRefusedPath);
    await pumpFor(tester, const Duration(milliseconds: 300));

    final onError = FlutterError.onError;
    FlutterError.onError = (details) {
      fault('error: ${details.exceptionAsString().split('\n').first}');
    };
    try {
      router.go(path);
      final found = find.byType(screen);
      for (var i = 0; i < 100 && !_there(found); i++) {
        await pumpFor(tester, const Duration(milliseconds: 200));
      }
      if (!_there(found)) {
        fault('the screen is missing');
        await picture('$tag-$name-missing');
        return;
      }
      await pumpFor(tester);

      final context = tester.element(found.first);
      final applied = Localizations.localeOf(context);
      if (applied.languageCode != locale.languageCode) {
        fault('shown in ${applied.toLanguageTag()}');
      }
      if (tag == 'ar' && Directionality.of(context) != TextDirection.rtl) {
        fault('not laid out from right to left');
      }
      final size = MediaQuery.textScalerOf(context).scale(14);
      if (size < 14 * 1.5) {
        fault('the text size is not the large one (14 is shown as $size)');
      }

      await picture('$tag-$name');
      var texts = _readTexts(fault);
      // Down to the end, so that the lower rows are built, laid out and read.
      final list = _mainList(found);
      if (list != null) {
        for (var i = 0; i < 60; i++) {
          final position = list.position;
          if (position.pixels >= position.maxScrollExtent) break;
          position.jumpTo(
            math.min(
              position.pixels + position.viewportDimension * 0.85,
              position.maxScrollExtent,
            ),
          );
          await pumpFor(tester, const Duration(milliseconds: 200));
          texts += _readTexts(fault);
        }
      }
      if (texts == 0) fault('the screen holds no text');
      if (_there(find.byType(ErrorWidget))) fault('an error box is shown');
      if (_there(find.byType(Dialog)) || _there(find.byType(BottomSheet))) {
        fault('a dialog or sheet covers the screen');
      }
    } finally {
      FlutterError.onError = onError;
    }
  }

  /// The longest list of the screen that runs up and down.
  ScrollableState? _mainList(Finder screen) {
    ScrollableState? longest;
    final lists = find.descendant(
      of: screen.first,
      matching: find.byType(Scrollable),
    );
    for (final state in tester.stateList<ScrollableState>(lists)) {
      final position = state.position;
      if (axisDirectionToAxis(state.axisDirection) != Axis.vertical ||
          !position.hasContentDimensions) {
        continue;
      }
      if (longest == null ||
          position.maxScrollExtent > longest.position.maxScrollExtent) {
        longest = state;
      }
    }
    return longest;
  }

  /// Every text on the screen, icons aside; says how many there are.
  int _readTexts(void Function(String) fault) {
    var count = 0;
    for (final text in tester.widgetList<RichText>(find.byType(RichText))) {
      final words = text.text.toPlainText(includeSemanticsLabels: false).trim();
      if (words.isEmpty || words.runes.every((r) => r >= 0xE000)) continue;
      count++;
      if (_bracket.hasMatch(words)) fault('a text in brackets: "$words"');
    }
    return count;
  }

  bool _there(Finder finder) => finder.evaluate().isNotEmpty;

  Future<void> until(String what, bool Function() done) async {
    for (var i = 0; i < 300; i++) {
      if (done()) return;
      await pumpFor(tester, const Duration(milliseconds: 200));
    }
    fail('not reached within 60 seconds: $what');
  }

  /// Asks the host for a picture of the whole screen.
  Future<void> picture(String name) async {
    final request = File('${documents.path}/trial_shot');
    await request.writeAsString(name, flush: true);
    await until('picture $name', () => !request.existsSync());
  }
}
