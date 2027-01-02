// Screen test of the imports from files for the Android emulator (L2-156). It
// is not run by `flutter test`: the CI job builds the app with this file as its
// entry point, and integration_test/android_import_trial.py starts it once per
// phase and reads what it writes into the app's documents folder:
//   trial_phase   written by the script: what this start has to do
//   trial_pick    written here: "choose this file in the system's window";
//                 the script deletes it once it chose the file
//   trial_shot    written here: "take a picture now"; the script deletes it
//   trial_result  written here: "PASS" or "FAIL: ..."
// The app's own main() runs and the file is chosen in Android's own file
// window. The story slice, the source strip, the Daylio file source and the
// measure kind are off in the source; the CI job turns them on in its own
// copy before the build. The file and all data are invented and stay on the
// emulator.
//
// Helpers for tapping and waiting are those of device_trial_android_test.dart.
import 'dart:async';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:path_provider/path_provider.dart';

import 'package:lifeos/app/router.dart';
import 'package:lifeos/application/sources/file_adapters.dart'
    show kDaylioSourceId;
import 'package:lifeos/application/sources/source_file_import.dart';
import 'package:lifeos/application/sources/sources.dart';
import 'package:lifeos/core/database/database_boot_manager.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/features/import/presentation/import_screen.dart';
import 'package:lifeos/features/import/presentation/source_import_flow.dart';
import 'package:lifeos/features/today/presentation/screens/mood_list_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/main.dart' as app;
import 'package:lifeos/shared/design/life_kit.dart';

import 'helpers/pump_app.dart' show pumpFor;

// The file the script puts on the emulator (android_import_trial.py): three
// days to take, an earlier mood of one of them and a line without a day.
const _file = 'invented-daylio.csv';

/// Newest first, as the list of moods shows them.
const _days = [
  (day: '2026-11-04', level: 5, note: 'Invented walk in the sun'),
  (day: '2026-11-03', level: 4, note: 'Invented quiet evening'),
  (day: '2026-11-02', level: 3, note: 'Invented slow morning'),
];

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  testWidgets('device trial of the file import', (tester) async {
    final documents = await getApplicationDocumentsDirectory();
    final phase = (await File(
      '${documents.path}/trial_phase',
    ).readAsString()).trim();
    final result = File('${documents.path}/trial_result');
    final trial = _Trial(tester, documents);
    try {
      expect(
        Sources.live().all.map((a) => a.sourceId),
        contains(kDaylioSourceId),
        reason: 'the job turns the switches on and releases the Daylio source',
      );
      await trial.startApp();
      expect(
        SourceFileImports.current?.offered,
        contains(kDaylioSourceId),
        reason: 'the job releases the kind a Daylio mood goes to',
      );
      switch (phase) {
        case 'main':
          await trial.importOnceTwiceAndUndo();
        case 'restarted':
          await trial.expectNoDays('5-after-restart');
        default:
          fail('unknown phase $phase');
      }
      await result.writeAsString('PASS', flush: true);
    } catch (error, stack) {
      // Said first: the picture itself can fail.
      final where = '$stack'
          .split('\n')
          .where((line) => line.contains('import_trial'))
          .join('\n');
      final report = 'FAIL: $error\n$where';
      debugPrint(report);
      try {
        await trial.picture('failed-$phase');
      } catch (noPicture) {
        debugPrint('no picture of the failure: ${noPicture.runtimeType}');
      }
      await result.writeAsString(report, flush: true);
      rethrow;
    }
  });
}

class _Trial {
  _Trial(this.tester, this.documents);

  final WidgetTester tester;
  final Directory documents;

  /// Starts the app as a person does, then passes the first-run gates.
  Future<void> startApp() async {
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
  }

  // ── Steps ───────────────────────────────────────────────────────────

  /// Choose the file, see the counts, save, see the days; the same file
  /// again adds nothing; one undo takes the days away.
  Future<void> importOnceTwiceAndUndo() async {
    await chooseFile();
    var l = _words(find.byType(SourceImportFlow));
    await until(
      'the preview is shown',
      () => _there(find.byKey(const ValueKey('src-count-add'))),
    );
    _expectText('src-count-add', l.srcImportToAdd(3));
    _expectText('src-count-known', l.srcImportKnown(0));
    _expectText('src-count-refused', l.srcImportRefused(2));
    await picture('1-preview');
    await tapWhenThere(const ValueKey('src-save'));
    await until(
      'the import is saved',
      () => _there(find.byKey(const ValueKey('src-saved'))),
    );
    _expectText('src-saved', l.srcImportSaved(3));
    await picture('2-saved');
    await expectDays('2-days');

    // The same file on a second import screen; the first result stays below,
    // with its undo.
    await chooseFile();
    l = _words(find.byType(SourceImportFlow));
    await until(
      'the second preview is shown',
      () => _there(find.byKey(const ValueKey('src-count-known'))),
    );
    _expectText('src-count-known', l.srcImportKnown(3));
    _expectText('src-count-add', l.srcImportToAdd(0));
    expect(find.text(l.srcImportNothingNew), findsOneWidget);
    expect(find.byKey(const ValueKey('src-save')), findsNothing);
    await picture('3-same-file-again');
    await tapWhenThere(const ValueKey('src-cancel'));
    await until(
      'back on the import screen',
      () => !_there(find.byType(SourceImportFlow)),
    );
    router.pop();
    await pumpFor(tester);
    await expectDays('3-days-unchanged');

    l = _words(find.byType(SourceImportFlow));
    await tapWhenThere(const ValueKey('src-undo'));
    await until(
      'the import is undone',
      () => _there(find.byKey(const ValueKey('src-undone'))),
    );
    _expectText('src-undone', l.srcImportUndone(3));
    await picture('4-undone');
    await tapWhenThere(const ValueKey('src-close'));
    await until(
      'the result is closed',
      () => !_there(find.byType(SourceImportFlow)),
    );
    router.pop();
    await pumpFor(tester);
    await expectNoDays('4-days-gone');
  }

  /// Settings > Import > choose a file, then the file in Android's window.
  Future<void> chooseFile() async {
    unawaited(router.push('/settings/import'));
    await until(
      'the import screen is open',
      () => _there(find.byType(ImportScreen)),
    );
    final l = _words(find.byType(ImportScreen));
    // Asked before the tap: once the window is up the app draws nothing.
    final request = File('${documents.path}/trial_pick');
    await request.writeAsString(_file, flush: true);
    await _tap(find.text(l.importPickFile));
    await until('the file is chosen', () => !request.existsSync());
    await until(
      'the file is read',
      () => _there(find.byType(SourceImportFlow)),
    );
  }

  void _expectText(String key, String words) {
    final found = find.byKey(ValueKey(key));
    expect(found, findsOneWidget, reason: key);
    expect(tester.widget<Text>(found).data, words, reason: key);
  }

  // ── Looking ─────────────────────────────────────────────────────────

  /// Mood tracking, then its list: exactly the three days of the file, each
  /// with its value and note.
  Future<void> expectDays(String name) async {
    unawaited(router.push('/today/mood'));
    await tapWhenThere(const ValueKey('mood-list-open'));
    await until(
      'the list of moods is open',
      () => _there(find.byType(MoodListScreen)),
    );
    final rows = find.descendant(
      of: find.byType(MoodListScreen),
      matching: find.byType(LifeRow),
    );
    List<String> shown() => [
      for (final row in tester.widgetList<LifeRow>(rows))
        row.key is ValueKey<String>
            ? (row.key! as ValueKey<String>).value
            : '${row.key}',
    ];
    final wanted = [for (final d in _days) 'mood:${d.day}'];
    await until(
      'the list holds $wanted',
      () => shown().join() == wanted.join(),
      seen: () => 'shown: ${shown()}',
    );
    final l = _words(find.byType(MoodListScreen));
    final labels = [
      l.todayMoodLabelVeryBad,
      l.todayMoodLabelBad,
      l.todayMoodLabelNormal,
      l.todayMoodLabelGood,
      l.todayMoodLabelVeryGood,
    ];
    final list = tester.widgetList<LifeRow>(rows).toList();
    for (var i = 0; i < _days.length; i++) {
      expect(list[i].title, labels[_days[i].level - 1], reason: _days[i].day);
      expect(list[i].subtitle, contains(_days[i].note), reason: _days[i].day);
    }
    await picture(name);
    Navigator.of(tester.element(find.byType(MoodListScreen))).pop();
    await pumpFor(tester);
    router.pop();
    await pumpFor(tester);
  }

  /// The list of moods says there is none. Mood tracking offers the way to
  /// it only when a mood exists, so the screen is opened directly.
  Future<void> expectNoDays(String name) async {
    unawaited(router.push('/today/mood'));
    await pumpFor(tester, const Duration(seconds: 2));
    // The mood screen still offers its list only while it holds a mood.
    expect(find.byKey(const ValueKey('mood-list-open')), findsNothing);
    final navigator = router.routerDelegate.navigatorKey.currentState!;
    unawaited(
      navigator.push<void>(
        MaterialPageRoute(builder: (_) => const MoodListScreen()),
      ),
    );
    await until(
      'the list of moods is open',
      () => _there(find.byType(MoodListScreen)),
    );
    final rows = find.descendant(
      of: find.byType(MoodListScreen),
      matching: find.byType(LifeRow),
    );
    final empty = find.text(
      _words(find.byType(MoodListScreen)).todayMoodTrendEmpty,
    );
    await until(
      'no mood is left',
      () => _there(empty) && !_there(rows),
      seen: () => 'rows: ${rows.evaluate().length}',
    );
    expect(find.byKey(const ValueKey('mood-list-open')), findsNothing);
    await picture(name);
    navigator.pop();
    await pumpFor(tester);
    router.pop();
    await pumpFor(tester);
  }

  // ── Hands ───────────────────────────────────────────────────────────

  Future<void> tapWhenThere(Key key) => _tap(find.byKey(key));

  Future<void> _tap(Finder finder) async {
    await _find(finder);
    // A screen that is still sliding in, or a closing keyboard, would take
    // the tap: wait until the thing itself is hit. The screen may also move
    // it while it settles, so it is brought into view again on every look,
    // as a person's eyes would follow it. 150 looks of 400 ms: 60 seconds.
    for (var i = 0; i < 150; i++) {
      if (_there(finder)) {
        await tester.ensureVisible(finder.first);
      } else {
        _scrollOn();
      }
      await pumpFor(tester, const Duration(milliseconds: 400));
      if (_there(finder) && _there(finder.first.hitTestable())) {
        await tester.tap(finder.first);
        await pumpFor(tester);
        return;
      }
    }
    var why = '';
    try {
      why = _whyNotHit(finder);
    } catch (error) {
      why = 'no detail: ${error.runtimeType}';
    }
    fail('not reached within 60 seconds: ${_name(finder)} can be tapped\n$why');
  }

  /// One step through the list on top, from its end back to its start: a
  /// long list drops what was scrolled far out of view.
  void _scrollOn() {
    final list = find.byType(ListView);
    if (!_there(list)) return;
    final position = tester
        .state<ScrollableState>(
          find
              .descendant(of: list.last, matching: find.byType(Scrollable))
              .first,
        )
        .position;
    position.jumpTo(
      position.pixels >= position.maxScrollExtent
          ? 0
          : math.min(position.pixels + 200, position.maxScrollExtent),
    );
  }

  /// What is on the screen where the tap would go, for the job's log. Asked
  /// only after a failure; the data on the screen is invented.
  String _whyNotHit(Finder finder) {
    final view = tester.view;
    final ratio = view.devicePixelRatio;
    final lines = <String>[
      'route ${router.routerDelegate.currentConfiguration.uri}',
      'screen ${view.physicalSize / ratio}, keyboard '
          '${view.viewInsets.bottom / ratio}',
      'matches ${finder.evaluate().length}, barriers '
          '${find.byType(ModalBarrier).evaluate().length}, dialogs '
          '${find.byType(Dialog).evaluate().length}',
    ];
    if (_there(finder)) {
      final box = tester.renderObject<RenderBox>(finder.first);
      final rect = box.localToGlobal(Offset.zero) & box.size;
      lines.add('target $rect');
      final hit = HitTestResult();
      tester.binding.hitTestInView(hit, rect.center, view.viewId);
      for (final entry in hit.path.take(6)) {
        final target = entry.target;
        final made = target is RenderObject ? '${target.debugCreator}' : '';
        final cut = made.length > 300 ? made.substring(0, 300) : made;
        lines.add('hit ${target.runtimeType} $cut');
      }
    }
    final texts = find
        .byType(Text)
        .evaluate()
        .map((element) => (element.widget as Text).data)
        .nonNulls
        .take(40)
        .join(' | ');
    lines.add('texts $texts');
    return lines.join('\n');
  }

  /// Waits for [finder]; a long list builds its lower part only when scrolled.
  Future<void> _find(Finder finder) async {
    for (var i = 0; i < 50 && !_there(finder); i++) {
      await pumpFor(tester, const Duration(milliseconds: 200));
    }
    if (_there(finder)) return;
    // The screen on top is the last list; its own scrollable comes first,
    // before those of its text fields.
    final list = find.byType(ListView);
    if (_there(list)) {
      await tester.scrollUntilVisible(
        finder,
        200,
        scrollable: find
            .descendant(of: list.last, matching: find.byType(Scrollable))
            .first,
        maxScrolls: 30,
      );
      return;
    }
    fail('not on the screen: ${_name(finder)}');
  }

  AppLocalizations _words(Finder at) =>
      AppLocalizations.of(tester.element(at.first))!;

  bool _there(Finder finder) => finder.evaluate().isNotEmpty;

  /// What [finder] looks for, without what an earlier search found: printing
  /// that fails once the screen was built anew.
  String _name(Finder finder) => finder.toString(describeSelf: true);

  /// Waits until [done]. [seen] adds to the failure line; it is asked only
  /// then, and a fault in it never takes the place of the failure.
  Future<void> until(
    String what,
    bool Function() done, {
    String Function()? seen,
  }) async {
    for (var i = 0; i < 300; i++) {
      if (done()) return;
      await pumpFor(tester, const Duration(milliseconds: 200));
    }
    var more = '';
    try {
      if (seen != null) more = ' (${seen()})';
    } catch (error) {
      more = ' (no detail: ${error.runtimeType})';
    }
    fail('not reached within 60 seconds: $what$more');
  }

  /// Asks the host for a picture of the whole screen.
  Future<void> picture(String name) async {
    await pumpFor(tester, const Duration(milliseconds: 500));
    final request = File('${documents.path}/trial_shot');
    await request.writeAsString(name, flush: true);
    await until('picture $name', () => !request.existsSync());
  }
}
