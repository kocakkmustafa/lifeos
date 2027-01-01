// Screen test for the Android emulator (L2-156). It is not run by
// `flutter test`: integration_test/android_device_trial.py builds the app with
// this file as its entry point, starts it once per phase and reads what it
// writes into the app's documents folder:
//   trial_phase   written by the script: what this start has to do
//   trial_shot    written here: "take a picture now"; the script deletes it
//   trial_result  written here: "PASS" or "FAIL: ..."
// The app's own main() runs. The story switch and the release of the measure
// kind (a said mood) are off in the source; the CI job turns both on in its
// own copy before the build. All data is invented and stays
// on the emulator.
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
import 'package:lifeos/application/story/kinds/measure_kind.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/core/database/database_boot_manager.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/domain/story/story_switch.dart';
import 'package:lifeos/features/health/presentation/screens/stress_mind_screen.dart';
import 'package:lifeos/features/today/presentation/screens/mood_list_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/main.dart' as app;
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/widgets/story_history_screen.dart';

import 'helpers/pump_app.dart' show pumpFor;

const _note = 'A quiet walk by the sea';
const _gratitude = 'Warm tea in the evening';
const _said = 'my mood was 4 out of 5 today';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  testWidgets('device trial', (tester) async {
    final documents = await getApplicationDocumentsDirectory();
    final phase = (await File(
      '${documents.path}/trial_phase',
    ).readAsString()).trim();
    final result = File('${documents.path}/trial_result');
    final trial = _Trial(tester, documents);
    try {
      expect(kStorySlice, isTrue, reason: 'the job turns the switch on');
      expect(
        StoryKinds.live().all.map((k) => k.id),
        contains(MeasureKind.kindId),
        reason: 'the job releases the kind that reads a said mood',
      );
      await trial.startApp();
      switch (phase) {
        case 'main':
          await trial.checkIn();
          await trial.sayAndReplace();
          await trial.deleteAndUndo();
          await trial.stressAndMind();
        case 'restarted':
          await trial.afterRestart();
        default:
          fail('unknown phase $phase');
      }
      await result.writeAsString('PASS', flush: true);
    } catch (error, stack) {
      // Said first: the picture itself can fail.
      final where = '$stack'
          .split('\n')
          .where((line) => line.contains('device_trial'))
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

  /// Step 1: check in 3 with a note and a gratitude line.
  Future<void> checkIn() async {
    router.go('/today');
    await pumpFor(tester);
    unawaited(router.push('/today/mood'));
    await tapWhenThere(const ValueKey('mood-form-mood-3'));
    await _type(const ValueKey('mood-form-journal'), _note);
    await _type(const ValueKey('mood-form-gratitude'), _gratitude);
    await tapWhenThere(const ValueKey('mood-form-save'));
    await pumpFor(tester, const Duration(seconds: 2));
    router.pop();
    await pumpFor(tester);
    await expectMood('1-checked-in', (l) => l.todayMoodLabelNormal);
  }

  /// Step 2: the chat says a mood on a day that has one; replace it.
  Future<void> sayAndReplace() async {
    unawaited(router.push('/chat'));
    await _send(_said);
    final replace = _byPrefix('strip-conflict-replace-');
    await until('keep or replace is offered', () => _there(replace));
    expect(_byPrefix('strip-conflict-keepExisting-'), findsOneWidget);
    await picture('2-keep-or-replace');
    await _tap(replace);
    await _tap(_byPrefix('strip-save-'));
    await until(
      'the replaced mood is saved',
      () => _there(_byPrefix('strip-undo-')),
    );
    await picture('2-replaced');
    router.pop();
    await pumpFor(tester);
    await expectMood('2-four', (l) => l.todayMoodLabelGood);
  }

  /// Step 3: delete the said mood from its history, then undo.
  Future<void> deleteAndUndo() async {
    // Health > Health timeline > "Saved from your words": the list of what
    // the chat saved.
    unawaited(router.push('/health/timeline'));
    await tapWhenThere(const Key('story_history_open'));
    final delete = _byPrefix('story_history_delete_');
    await until('the history offers delete', () => _there(delete));
    await _tap(delete);
    await tapWhenThere(const Key('story_history_delete_yes'));
    final undo = _byPrefix('story_history_undo_');
    await until('the deletion can be undone', () => _there(undo));
    await picture('3-deleted-history');

    await expectMood('3-three-again', (l) => l.todayMoodLabelNormal);
    expect(find.byType(StoryHistoryScreen), findsOneWidget);
    await _tap(undo);
    // The record counts as corrected afterwards and can be deleted again.
    await until(
      'the undo is done',
      () => _there(_byPrefix('story_history_delete_')),
    );
    await expectMood('3-four-again', (l) => l.todayMoodLabelGood);
    router.go('/home');
    await pumpFor(tester);
  }

  /// Step 4: Stress & Mind counts the day; the screen shows only a count.
  Future<void> stressAndMind() async {
    unawaited(router.push('/health/stress-analytics'));
    await until(
      'Stress & Mind is open',
      () => _there(find.byType(StressMindScreen)),
    );
    final count = find.text(
      _words(find.byType(StressMindScreen)).healthStressMoodCount(1),
    );
    await until('one mood entry is listed', () => _there(count));
    await tester.ensureVisible(count);
    await pumpFor(tester);
    await picture('4-stress-and-mind');
    router.pop();
    await pumpFor(tester);
  }

  /// Step 5: a new start of the app, the same is still there.
  Future<void> afterRestart() async {
    await expectMood('5-after-restart', (l) => l.todayMoodLabelGood);
    await stressAndMind();
  }

  // ── Looking ─────────────────────────────────────────────────────────

  /// Opens Mood tracking above the current screen, then its list of moods:
  /// one day, with the value [label], the note and the gratitude line.
  Future<void> expectMood(
    String name,
    String Function(AppLocalizations) label,
  ) async {
    unawaited(router.push('/today/mood'));
    await until(
      'Mood tracking is open',
      () => _there(find.byKey(const ValueKey('mood-list-open'))),
    );
    await tapWhenThere(const ValueKey('mood-list-open'));
    await until(
      'the list of moods is open',
      () => _there(find.byType(MoodListScreen)),
    );
    final rows = find.descendant(
      of: find.byType(MoodListScreen),
      matching: find.byType(LifeRow),
    );
    final wanted = label(_words(find.byType(MoodListScreen)));
    String? title() =>
        _there(rows) ? tester.widget<LifeRow>(rows.first).title : null;
    await until(
      'the mood of today is "$wanted"',
      () => title() == wanted,
      seen: () => 'shown: ${title()}',
    );
    expect(rows, findsOneWidget);
    final row = tester.widget<LifeRow>(rows);
    expect(row.title, wanted);
    expect(row.subtitle, contains(_note));
    expect(row.subtitle, contains(_gratitude));
    await picture(name);
    Navigator.of(tester.element(find.byType(MoodListScreen))).pop();
    await pumpFor(tester);
    router.pop();
    await pumpFor(tester);
  }

  // ── Hands ───────────────────────────────────────────────────────────

  Future<void> _send(String words) async {
    await _type(const ValueKey('chat-input'), words);
    await tapWhenThere(const ValueKey('chat-send'));
  }

  Future<void> _type(Key key, String words) async {
    final field = find.byKey(key);
    await _find(field);
    await tester.ensureVisible(field);
    await tester.tap(field);
    await pumpFor(tester, const Duration(milliseconds: 500));
    await tester.enterText(field, words);
    await pumpFor(tester, const Duration(milliseconds: 500));
    FocusManager.instance.primaryFocus?.unfocus();
    await pumpFor(tester);
  }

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

  Finder _byPrefix(String prefix) => find.byWidgetPredicate((w) {
    final key = w.key;
    return key is ValueKey<String> && key.value.startsWith(prefix);
  });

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
