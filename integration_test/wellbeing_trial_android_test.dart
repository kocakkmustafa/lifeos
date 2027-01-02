// Screen test for the Android emulator (L2-103): the score of one told night,
// the sick day question on Today and an own food target, as a guest and with an
// invented account, and after a new start. It is not run by `flutter test`:
// integration_test/android_wellbeing_trial.py builds the app with this file as
// its entry point, starts it once per phase and reads what it writes into the
// app's documents folder:
//   trial_phase   written by the script: what this start has to do
//   trial_shot    written here: "take a picture now"; the script deletes it
//   trial_result  written here: "PASS" or "FAIL: ..."
// The app's own main() runs. The accounts live on a local stack; all accounts
// and records are invented. What is checked is printed as "trial: ..." lines.
import 'dart:async';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:lifeos/app/router.dart';
import 'package:lifeos/core/database/database_boot_manager.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/services/memory_category_preferences.dart';
import 'package:lifeos/core/services/programs_repository.dart';
import 'package:lifeos/core/services/routine_repository.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/domain/core/clock.dart';
import 'package:lifeos/domain/models/education/education_task_item.dart';
import 'package:lifeos/features/education/data/repositories/education_task_repository.dart';
import 'package:lifeos/features/health/providers/health_providers_v2.dart';
import 'package:lifeos/features/health/screens/diet_detail_screen.dart';
import 'package:lifeos/features/settings/settings_screen.dart';
import 'package:lifeos/features/today/presentation/screens/sleep_front_screen.dart';
import 'package:lifeos/features/today/today_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/main.dart' as app;
import 'package:lifeos/shared/design/life_kit.dart';

import 'helpers/pump_app.dart' show pumpFor;

const _password = 'Sample-pass-1';

/// The first account of a phone takes over what a guest had; it signs in and
/// out before the guest writes, so that the guest's records stay the guest's.
const _first = 'trial-first@example.com';
const _second = 'trial-wellbeing@example.com';

const _programId = 'seed.sleep-reset-7';
const _trained = 'Trial walk';
const _kept = 'Trial reading';
const _essay = 'Trial essay';

/// What one person tells and sets; no two numbers are the same.
class _Person {
  const _Person({
    required this.lastNight,
    required this.nightBefore,
    required this.lastScore,
    required this.beforeScore,
    required this.calories,
    required this.protein,
  });

  /// Hours told for tonight and for yesterday, and the score of each.
  final int lastNight;
  final int nightBefore;
  final int lastScore;
  final int beforeScore;

  /// The own food target.
  final int calories;
  final int protein;
}

const _guest = _Person(
  lastNight: 7,
  nightBefore: 5,
  lastScore: 80,
  beforeScore: 41,
  calories: 2100,
  protein: 120,
);

const _account = _Person(
  lastNight: 8,
  nightBefore: 6,
  lastScore: 95,
  beforeScore: 50,
  calories: 1850,
  protein: 95,
);

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  testWidgets('sleep score, sick day and own food target', (tester) async {
    final documents = await getApplicationDocumentsDirectory();
    final phase = (await File(
      '${documents.path}/trial_phase',
    ).readAsString()).trim();
    final result = File('${documents.path}/trial_result');
    final trial = _Trial(tester, documents);
    try {
      await trial.startApp();
      switch (phase) {
        case 'guest':
          await trial.signIn(_first);
          await trial.signOut();
          await trial.walk(_guest, '1-guest');
        case 'guest-restarted':
          await trial.expectKept(_guest, '2-guest-after-restart');
          await trial.removeTarget('3-guest-removed');
        case 'account':
          await trial.signIn(_second);
          await trial.expectNothing('4-account-before-writing');
          await trial.walk(_account, '5-account');
        case 'account-restarted':
          expect(trial.signedIn(), _second);
          await trial.expectKept(_account, '6-account-after-restart');
          await trial.removeTarget('7-account-removed');
          await trial.signOut();
          await trial.expectSleep(_guest, '8-guest-after-account');
          await trial.expectNoTarget('8-guest-after-account');
        default:
          fail('unknown phase $phase');
      }
      // Let the session reach the disk before the app is closed.
      await pumpFor(tester, const Duration(seconds: 2));
      await result.writeAsString('PASS', flush: true);
    } catch (error, stack) {
      // Said first: the picture itself can fail.
      final where = '$stack'
          .split('\n')
          .where((line) => line.contains('wellbeing_trial'))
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

  /// Starts the app as a person does.
  Future<void> startApp() async {
    // main() installs its own error handlers; the test needs its own back.
    final onFlutterError = FlutterError.onError;
    final onPlatformError = PlatformDispatcher.instance.onError;
    await app.main();
    try {
      var opened = false;
      unawaited(DatabaseBootManager.opened.then((_) => opened = true));
      await until('database open', () => opened);
      await pumpFor(tester, const Duration(seconds: 3));
    } finally {
      FlutterError.onError = onFlutterError;
      PlatformDispatcher.instance.onError = onPlatformError;
    }
    await atHome();
  }

  /// Passes the first-run gates of whoever uses the app now (each account
  /// has its own).
  Future<void> atHome() async {
    await HiveService.writeAgeDeclaration('adult');
    await HiveService.writeMedicalDisclaimerAccepted(true);
    await HiveService.writeOnboardingCompleted(true);
    final prefs = await SharedPreferences.getInstance();
    for (final category in MemoryCategoryPreferences.categories) {
      await prefs.setBool(MemoryCategoryPreferences.key(category), true);
    }
    router.go('/home');
    router.refresh();
    await until('home screen', () => _there(find.byType(LifeDock)));
    _container().invalidate(memoryCategoryPreferencesProvider);
  }

  ProviderContainer _container() =>
      ProviderScope.containerOf(tester.element(find.byType(MaterialApp).first));

  // ── Account ─────────────────────────────────────────────────────────

  String? signedIn() => Supabase.instance.client.auth.currentUser?.email;

  Future<void> signIn(String email) async {
    unawaited(router.push('/auth'));
    await _type(find.byKey(const Key('auth_email')), email);
    await _type(find.byKey(const Key('auth_password')), _password);
    await _tap(find.byKey(const Key('auth_submit')));
    await until(
      'signed in as $email',
      () => signedIn() == email,
      seen: () => 'signed in: ${signedIn()}',
    );
    await pumpFor(tester, const Duration(seconds: 2));
    await atHome();
    _say('signed in as $email');
  }

  Future<void> signOut() async {
    unawaited(router.push('/settings'));
    await until('Settings', () => _there(find.byType(SettingsScreen)));
    await pumpFor(tester);
    await _tap(find.text(_words(SettingsScreen).settingsRowSignOutTitle));
    await _tap(find.byKey(const Key('settingsSignOutConfirm')));
    await until('signed out', () => signedIn() == null);
    await pumpFor(tester, const Duration(seconds: 2));
    await atHome();
    _say('signed out');
  }

  // ── The walk of one person ──────────────────────────────────────────

  Future<void> walk(_Person person, String step) async {
    // One night told: it has a score of its own.
    await _tell('slept ${person.lastNight} hours');
    await _expectScore(person.lastScore, '$step-one-night');
    // A second one: each night keeps its own score.
    await _tell('yesterday I slept ${person.nightBefore} hours');
    await expectSleep(person, '$step-two-nights');
    await _setTarget(person, '$step-target');
    await _sickDay('$step-sick');
  }

  /// What is still there after a new start.
  Future<void> expectKept(_Person person, String name) async {
    await expectSleep(person, '$name-sleep');
    await _expectTarget(person, '$name-target');
    await _openToday();
    expect(find.byKey(const Key('sick_day_card')), findsNothing);
    await _find(find.byKey(const Key('sick_day_mark')));
    await _expectMoved('$name: the moved plans');
    await _leave();
  }

  /// A new account sees neither the night, the target nor the mark.
  Future<void> expectNothing(String name) async {
    await _openSleep();
    expect(find.byKey(const Key('sleep_last_score')), findsNothing);
    expect(find.byKey(const Key('sleep_other_nights')), findsNothing);
    await picture('$name-sleep');
    _say('the new account sees no night');
    await _leave();
    await expectNoTarget(name);
    await _openToday();
    await _find(find.byKey(const Key('sick_day_mark')));
    expect(find.byKey(const Key('sick_day_card')), findsNothing);
    await picture('$name-today');
    _say('the new account sees no sick day mark');
    await _leave();
  }

  // ── Chat ────────────────────────────────────────────────────────────

  Future<void> _tell(String words) async {
    unawaited(router.push('/chat'));
    await _type(find.byKey(const ValueKey('chat-input')), words);
    final approve = find.text('Approve');
    final before = approve.evaluate().length;
    await _tap(find.byKey(const ValueKey('chat-send')));
    await until(
      '"$words" asks to be approved',
      () => approve.evaluate().length > before,
    );
    final saved = find.text('1 record saved.');
    final savedBefore = saved.evaluate().length;
    await _tap(approve.last);
    await until(
      '"$words" is saved',
      () => saved.evaluate().length > savedBefore,
    );
    _say('told "$words"');
    await _leave();
  }

  // ── Sleep ───────────────────────────────────────────────────────────

  Future<void> _openSleep() async {
    unawaited(router.push('/today/health/sleep'));
    await until('sleep screen', () => _there(find.byType(SleepFrontScreen)));
    await pumpFor(tester, const Duration(seconds: 1));
  }

  Future<void> _expectScore(int score, String name) async {
    await _openSleep();
    final row = find.byKey(const Key('sleep_last_score'));
    await _find(row);
    final words = _words(SleepFrontScreen).weeklyValueScore(score);
    expect(
      find.descendant(of: row, matching: find.text(words)),
      findsOneWidget,
      reason: '$name: the score of the last night',
    );
    await _expectNoWarnings(name);
    await picture(name);
    _say('the last night scores $words');
    await _leave();
  }

  Future<void> expectSleep(_Person person, String name) async {
    await _openSleep();
    final l = _words(SleepFrontScreen);
    final row = find.byKey(const Key('sleep_last_score'));
    await _find(row);
    expect(
      find.descendant(
        of: row,
        matching: find.text(l.weeklyValueScore(person.lastScore)),
      ),
      findsOneWidget,
      reason: '$name: the score of the last night',
    );
    final earlier =
        '${l.saglikStringsSleepScore}: '
        '${l.weeklyValueScore(person.beforeScore)}';
    await _find(find.textContaining(earlier));
    await _expectNoWarnings(name);
    await picture(name);
    _say('two nights score ${person.lastScore} and ${person.beforeScore}');
    await _leave();
  }

  // ── Own food target ─────────────────────────────────────────────────

  Future<void> _openFood() async {
    unawaited(router.push('/health/nutrition'));
    await until('food screen', () => _there(find.byType(DietDetailScreen)));
    await pumpFor(tester, const Duration(seconds: 1));
    await _find(find.byKey(const Key('nutrition_target_row')));
  }

  LifeRow _targetRow() =>
      tester.widget<LifeRow>(find.byKey(const Key('nutrition_target_row')));

  static String _digits(String? text) =>
      (text ?? '').replaceAll(RegExp('[^0-9]'), '');

  Future<void> _fillTarget(String calories, String protein) async {
    await _tap(find.byKey(const Key('nutrition_target_row')));
    for (final (key, value) in [('kcal', calories), ('protein', protein)]) {
      await _type(find.byKey(Key('nutrition_target_$key')), value);
    }
    await _tap(find.byKey(const Key('nutrition_target_save')));
    await until(
      'the target dialog is closed',
      () => !_there(find.byType(AlertDialog)),
    );
  }

  Future<void> _setTarget(_Person person, String name) async {
    await _openFood();
    expect(_targetRow().value, _words(DietDetailScreen).lifeTextTrkNoTarget);
    await _fillTarget('${person.calories}', '${person.protein}');
    await _leave();
    await _expectTarget(person, name);
  }

  Future<void> _expectTarget(_Person person, String name) async {
    await _openFood();
    await until(
      'the target is ${person.calories}',
      () => _digits(_targetRow().value) == '${person.calories}',
      seen: () => 'row: ${_targetRow().value}',
    );
    expect(_targetRow().subtitle, contains('${person.protein} g'));
    await _expectNoWarnings(name);
    await picture(name);
    _say('the food target is ${_targetRow().value}');
    await _leave();
  }

  Future<void> removeTarget(String name) async {
    await _openFood();
    await _fillTarget('', '');
    await _leave();
    await expectNoTarget(name);
  }

  Future<void> expectNoTarget(String name) async {
    await _openFood();
    await until(
      '$name: no target',
      () =>
          _targetRow().value == _words(DietDetailScreen).lifeTextTrkNoTarget &&
          _targetRow().subtitle == null,
      seen: () => 'row: ${_targetRow().value} ${_targetRow().subtitle}',
    );
    await picture('$name-target');
    _say('$name: no food target');
    await _leave();
  }

  // ── Sick day ────────────────────────────────────────────────────────

  Future<void> _openToday() async {
    unawaited(router.push('/today'));
    await until('Today', () => _there(find.byType(TodayScreen)));
    await pumpFor(tester, const Duration(seconds: 1));
  }

  RoutineRepository get _routines =>
      RoutineRepository(_container().read(appDatabaseProvider));
  ProgramsRepository get _programs =>
      ProgramsRepository(_container().read(appDatabaseProvider));

  static DateTime _day(int ahead) {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day + ahead);
  }

  /// A routine to skip, one to keep, a programme and a study task of today.
  Future<void> _seedPlans() async {
    for (final (name, module) in [(_trained, 'health'), (_kept, 'education')]) {
      await _routines.createCustom(
        name: name,
        moduleType: module,
        frequency: 'daily',
      );
    }
    await _programs.seedDefaultsIfEmpty();
    await _programs.enroll(_programId);
    final study = EducationTaskRepository(const SystemClock());
    await study.ensureBoxOpen();
    final today = _day(0);
    await study.addTask(
      EducationTaskItem(
        id: 'trial-essay-${signedIn() ?? 'guest'}',
        title: _essay,
        dueDate: DateTime(today.year, today.month, today.day, 17),
        createdAt: _day(-3),
      ),
    );
  }

  /// Today's skips, the programme's first day and the study task's day.
  Future<Map<String, String>> _stored() async {
    final study = EducationTaskRepository(const SystemClock());
    await study.ensureBoxOpen();
    String ymd(DateTime d) => '${d.year}-${d.month}-${d.day}';
    final out = <String, String>{};
    for (final r in await _routines.listActive()) {
      if (r.name != _trained && r.name != _kept) continue;
      final logs = await _routines.logsForRoutine(r.id);
      out[r.name] = '${logs.where((l) => l.skipped).length} skipped';
    }
    final run = (await _programs.activeEnrollments()).singleWhere(
      (e) => e.programId == _programId,
    );
    out['programme'] = ymd(run.startDate);
    out['essay'] = ymd(
      study.getTask('trial-essay-${signedIn() ?? 'guest'}')!.dueDate!,
    );
    return out;
  }

  Map<String, String> _expected({required bool moved}) {
    String ymd(DateTime d) => '${d.year}-${d.month}-${d.day}';
    return {
      _trained: moved ? '1 skipped' : '0 skipped',
      _kept: '0 skipped',
      'programme': ymd(_day(moved ? 1 : 0)),
      'essay': ymd(_day(moved ? 1 : 0)),
    };
  }

  Future<void> _expectMoved(String reason) async =>
      expect(await _stored(), _expected(moved: true), reason: reason);

  Future<void> _sickDay(String name) async {
    await _seedPlans();
    final program = (await _programs.programById(_programId))!.name;
    await _openToday();
    await _tap(find.byKey(const Key('sick_day_mark')));
    await _find(find.byKey(const Key('sick_day_put_off')));
    final l = _words(TodayScreen);
    await _find(find.text(l.sickDayAsk));
    for (final title in [_trained, _kept, program, _essay]) {
      await _find(find.widgetWithText(CheckboxListTile, title));
    }
    expect(
      await _stored(),
      _expected(moved: false),
      reason: '$name: nothing moves at the mark',
    );
    await _expectNoWarnings(name);
    await picture('$name-asked');
    await _tap(find.widgetWithText(CheckboxListTile, _kept));
    expect(
      await _stored(),
      _expected(moved: false),
      reason: '$name: nothing moves at a tick',
    );
    await _tap(find.byKey(const Key('sick_day_put_off')));
    await _find(find.text(l.sickDayCount(3)));
    await _expectMoved('$name: the ticked ones moved, the other one stayed');
    expect(find.byKey(const Key('sick_day_put_off')), findsNothing);
    await picture('$name-put-off');
    await _tap(find.byKey(const Key('sick_day_unmark')));
    await _find(find.byKey(const Key('sick_day_mark')));
    await _expectMoved('$name: taking the mark back moves nothing back');
    await picture('$name-mark-removed');
    _say('$name: asked, 3 of 4 plans put off, they stay without the mark');
    await _leave();
  }

  // ── Looking ─────────────────────────────────────────────────────────

  /// No computed health warning is on the screen now.
  Future<void> _expectNoWarnings(String name) async {
    final l = AppLocalizations.of(tester.element(find.byType(Scaffold).last))!;
    final insights = await _container().read(healthInsightsProvider.future);
    final words = {
      l.healthInsightSleepDebtTitle,
      l.healthInsightLoadSpikeTitle,
      l.healthInsightStressHighTitle,
      l.healthInsightAutonomicTitle,
      for (final insight in insights) ...[insight.title, insight.reason],
    };
    for (final said in words) {
      expect(find.textContaining(said), findsNothing, reason: '$name: $said');
    }
    _say(
      '$name: none of ${words.length} warning texts is shown '
      '(computed: ${[for (final i in insights) i.id].join(', ')})',
    );
  }

  Future<void> _leave() async {
    router.pop();
    await pumpFor(tester);
  }

  // ── Hands ───────────────────────────────────────────────────────────

  void _say(String what) => debugPrint('trial: $what');

  Future<void> _type(Finder field, String words) async {
    await _find(field);
    await tester.ensureVisible(field);
    await tester.tap(field);
    await pumpFor(tester, const Duration(milliseconds: 500));
    await tester.enterText(field, words);
    await pumpFor(tester, const Duration(milliseconds: 500));
    FocusManager.instance.primaryFocus?.unfocus();
    await pumpFor(tester);
  }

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
    lines.add('texts ${_texts()}');
    return lines.join('\n');
  }

  /// The first words on the screen, for whoever has only the log.
  List<String> _texts() => [
    for (final text in tester.widgetList<Text>(find.byType(Text).hitTestable()))
      ?text.data,
  ].take(30).toList();

  /// Waits for [finder]; a long list builds its lower part only when scrolled.
  Future<void> _find(Finder finder) async {
    for (var i = 0; i < 50 && !_there(finder); i++) {
      await pumpFor(tester, const Duration(milliseconds: 200));
    }
    if (_there(finder)) return;
    final missing = 'not on the screen: ${_name(finder)}';
    // The screen on top is the last list; its own scrollable comes first,
    // before those of its text fields.
    final list = find.byType(ListView);
    if (!_there(list)) fail('$missing; there is: ${_texts()}');
    try {
      await tester.scrollUntilVisible(
        finder,
        200,
        scrollable: find
            .descendant(of: list.last, matching: find.byType(Scrollable))
            .first,
        maxScrolls: 30,
      );
    } on StateError {
      fail('$missing; there is: ${_texts()}');
    }
  }

  AppLocalizations _words(Type screen) =>
      AppLocalizations.of(tester.element(find.byType(screen).first))!;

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
      more += '; on the screen: ${_texts()}';
    } catch (error) {
      more += ' (no detail: ${error.runtimeType})';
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
