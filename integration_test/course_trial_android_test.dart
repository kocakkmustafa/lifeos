// Screen test of two courses of one name for the Android emulator (L2-094). It
// is not run by `flutter test`: the CI job builds the app with this file as its
// entry point, and integration_test/android_course_trial.py starts it once per
// phase and reads what it writes into the app's documents folder:
//   trial_phase   written by the script: what this start has to do
//   trial_ids     written here in the first phase: the ids of the records
//   trial_shot    written here: "take a picture now"; the script deletes it
//   trial_result  written here: "PASS" or "FAIL: ..."
// The app's own main() runs. The record search is off in the source; the CI
// job turns it on in its own copy before the build. All data is invented and
// stays on the emulator.
//
// Two courses are both called "Algebra". Each has two study sessions of today
// and a weekly goal of its own, with numbers that never add up to one another.
// A course, then a single session, is deleted from the record search, brought
// back, deleted for good and looked at after a new start, on the search, the
// education screen, the weekly plan, the weekly review and the analytics.
// The two can be told apart by their figures: their hits say the studied
// time, and the review and the analytics keep one line for each.
//
// Helpers for tapping and waiting are those of device_trial_android_test.dart.
import 'dart:async';
import 'dart:convert';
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

import 'package:lifeos/app/router.dart';
import 'package:lifeos/core/database/database_boot_manager.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/search/search_switch.dart';
import 'package:lifeos/core/services/memory_category_preferences.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/database/owned_rows.dart';
import 'package:lifeos/features/education/domain/services/study_log_service.dart';
import 'package:lifeos/features/education/domain/services/study_plan_service.dart';
import 'package:lifeos/features/education/education_screen.dart';
import 'package:lifeos/features/education/presentation/screens/weekly_review_screen.dart';
import 'package:lifeos/features/education/providers/courses_providers.dart';
import 'package:lifeos/features/education/screens/education_analytics_screen.dart';
import 'package:lifeos/features/education/screens/weekly_planning_screen.dart';
import 'package:lifeos/features/search/records/record_search_views.dart';
import 'package:lifeos/features/search/search_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/main.dart' as app;
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/life_strings.dart';
import 'package:lifeos/shared/design/life_strings_egitim_a.dart';
import 'package:lifeos/shared/design/life_strings_egitim_b.dart';

import 'helpers/enter_text_with_focus.dart';
import 'helpers/pump_app.dart' show pumpFor;

const _course = 'Algebra';

/// A word every session's note holds, and no course.
const _noted = 'invented';

/// The two courses: the weekly goal and the sessions of today, in minutes.
const _goals = {'first': 120, 'second': 200};
const _sessions = {
  'first-a': ('first', 25, 'invented matrices'),
  'first-b': ('first', 35, 'invented fractions'),
  'second-a': ('second', 40, 'invented vectors'),
  'second-b': ('second', 50, 'invented circles'),
};

/// The session that is deleted on its own.
const _single = 'second-a';

/// What is left: courses and sessions by the names used here.
typedef _State = ({Set<String> courses, Set<String> sessions});

final _State _all = (courses: {..._goals.keys}, sessions: {..._sessions.keys});
final _State _withoutSingle = (
  courses: _all.courses,
  sessions: _all.sessions.difference({_single}),
);
final _State _onlySecond = (courses: {'second'}, sessions: {'second-b'});

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  testWidgets('device trial of two courses of one name', (tester) async {
    final documents = await getApplicationDocumentsDirectory();
    final phase = (await File(
      '${documents.path}/trial_phase',
    ).readAsString()).trim();
    final result = File('${documents.path}/trial_result');
    final trial = _Trial(tester, documents);
    try {
      expect(kRecordSearch, isTrue, reason: 'the job turns the switch on');
      await trial.startApp();
      switch (phase) {
        case 'undo':
          await trial.deleteAndUndo();
        case 'record':
          await trial.deleteSessionForGood();
        case 'course':
          await trial.deleteCourseForGood();
        case 'last':
          await trial.afterLastStart();
        default:
          fail('unknown phase $phase');
      }
      await result.writeAsString('PASS', flush: true);
    } catch (error, stack) {
      // Said first: the picture itself can fail.
      final where = '$stack'
          .split('\n')
          .where((line) => line.contains('course_trial'))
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
  late final AppDatabase db;

  /// The record ids, by the names used here.
  Map<String, String> ids = {};

  File get _idFile => File('${documents.path}/trial_ids');

  /// Starts the app as a person does, then passes the first-run gates and
  /// turns the areas on.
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
    final prefs = await SharedPreferences.getInstance();
    for (final category in MemoryCategoryPreferences.categories) {
      await prefs.setBool(MemoryCategoryPreferences.key(category), true);
    }
    router.go('/home');
    router.refresh();
    await until('home screen', () => _there(find.byType(LifeDock)));
    final container = ProviderScope.containerOf(
      tester.element(find.byType(LifeDock)),
    );
    container.invalidate(memoryCategoryPreferencesProvider);
    db = container.read(appDatabaseProvider);
    if (_idFile.existsSync()) {
      ids = (jsonDecode(await _idFile.readAsString()) as Map).cast();
    }
  }

  // ── Steps ───────────────────────────────────────────────────────────

  Future<void> deleteAndUndo() async {
    await _seed();
    await expectState('1-both', _all);

    await deleteFound(_course, 'table:courses:${ids['first']}', undo: true);
    await expectState('2-course-back', _all);

    await deleteFound(
      _noted,
      'table:study_daily_logs:${ids[_single]}',
      undo: true,
    );
    await expectState('3-session-back', _all);
  }

  Future<void> deleteSessionForGood() async {
    await expectState('4-both-after-start', _all);
    await deleteFound(
      _noted,
      'table:study_daily_logs:${ids[_single]}',
      undo: false,
    );
    await expectState('5-session-gone', _withoutSingle);
  }

  Future<void> deleteCourseForGood() async {
    await expectState('6-session-gone-after-start', _withoutSingle);
    await deleteFound(_course, 'table:courses:${ids['first']}', undo: false);
    await expectState('7-course-gone', _onlySecond);
  }

  Future<void> afterLastStart() async {
    await expectState('8-course-gone-after-start', _onlySecond);
  }

  Future<void> _seed() async {
    final courses = CoursesRepository(db);
    for (final course in _goals.keys) {
      ids[course] = await courses.upsertCourse(
        name: _course,
        type: 'school',
        startDate: StudyLogService.dayKey(DateTime.now()),
      );
    }
    final logs = StudyLogService(db);
    for (final MapEntry(:key, value: (course, minutes, note))
        in _sessions.entries) {
      await logs.logStudy(minutes: minutes, courseId: ids[course], note: note);
      ids[key] = (await _liveSessions())
          .singleWhere((l) => l.minutesStudied == minutes)
          .id;
    }
    await StudyPlanService(
      db,
    ).saveWeeklyPlan({for (final c in _goals.keys) ids[c]!: _goals[c]!});
    await _idFile.writeAsString(jsonEncode(ids), flush: true);
  }

  Future<List<StudyDailyLogData>> _liveSessions() => (db.selectOwn(
    db.studyDailyLogs,
  )..where((t) => t.deletedAt.isNull())).get();

  /// Opens [ref] from the record search and deletes it; then takes it back
  /// with the button of the answer, or lets the answer leave.
  Future<void> deleteFound(
    String words,
    String ref, {
    required bool undo,
  }) async {
    await _openSearch(words);
    await tapWhenThere(ValueKey('record-hit-$ref'));
    await until(
      'the record is open',
      () => _there(find.byType(RecordSearchView)),
    );
    final l = _words(find.byType(RecordSearchView));
    _expectNoIds('the opened record');
    await tapWhenThere(const ValueKey('record-delete'));
    await tapWhenThere(const ValueKey('record-delete-yes'));
    await until(
      'the delete is answered',
      () => _there(find.text(l.chatDeletedOk)),
    );
    await until(
      'back at the hits',
      () => !_there(find.byType(RecordSearchView)),
    );
    if (undo) {
      await _tap(find.widgetWithText(SnackBarAction, l.stripUndo));
      await until(
        'the undo is answered',
        () => _there(find.text(l.stripUndone)),
      );
    }
    await until('the answer has left', () => !_there(find.byType(SnackBar)));
    router.pop();
    await pumpFor(tester);
  }

  /// The search screen, asked for [words].
  Future<void> _openSearch(String words) async {
    unawaited(router.push('/search'));
    await until('search screen', () => _there(find.byType(SearchScreen)));
    await pumpFor(tester);
    await enterTextWithFocus(
      tester,
      find.byType(TextField, skipOffstage: false).first,
      words,
    );
    await pumpFor(tester);
    FocusManager.instance.primaryFocus?.unfocus();
    await pumpFor(tester);
  }

  // ── Looking ─────────────────────────────────────────────────────────

  /// The records, the search and the four education screens hold exactly
  /// what [state] says, and no screen shows a record id.
  Future<void> expectState(String name, _State state) async {
    await _expectStored(name, state);
    await _expectSearch(name, state);
    await _expectEducation(name, state);
    await _expectPlan(name, state);
    await _expectReview(name, state);
    await _expectAnalytics(name, state);
  }

  int _studied(_State state) =>
      state.sessions.fold(0, (sum, s) => sum + _sessions[s]!.$2);

  int _planned(_State state) =>
      state.courses.fold(0, (sum, c) => sum + _goals[c]!);

  /// Each session still belongs to its own course, each goal to its own.
  Future<void> _expectStored(String name, _State state) async {
    final courses = await (db.selectOwn(
      db.courses,
    )..where((t) => t.deletedAt.isNull())).get();
    expect(
      {for (final c in courses) c.id: c.name},
      {for (final c in state.courses) ids[c]!: _course},
      reason: '$name: courses',
    );
    expect(
      {
        for (final l in await _liveSessions())
          l.id: (l.courseId, l.minutesStudied),
      },
      {
        for (final s in state.sessions)
          ids[s]!: (ids[_sessions[s]!.$1]!, _sessions[s]!.$2),
      },
      reason: '$name: sessions',
    );
    expect(await StudyPlanService(db).loadWeeklyPlan(), {
      for (final c in state.courses) ids[c]!: _goals[c]!,
    }, reason: '$name: goals');
    _say(
      name,
      'stored: ${state.courses.length} courses, sessions '
      '${[for (final s in state.sessions) _sessions[s]!.$2]} min, goals '
      '${[for (final c in state.courses) _goals[c]]} min',
    );
  }

  /// The sessions are found by their note; the courses' name finds them too,
  /// because a session hit names its course.
  Future<void> _expectSearch(String name, _State state) async {
    final l = _words(find.byType(LifeDock));
    // What each hit says. A course says its studied time only while another
    // course has its name.
    final sessions = {
      for (final s in state.sessions)
        'table:study_daily_logs:${ids[s]}': [
          _course,
          // The app's word for what kind of record it is.
          l.searchWordStudy,
          '${_sessions[s]!.$2} min',
          _sessions[s]!.$3,
        ],
    };
    final courses = {
      for (final c in state.courses)
        'table:courses:${ids[c]}': [
          _course,
          if (state.courses.length > 1) '${_studiedOn(c, state)} min',
        ],
    };
    await _expectHits('$name-courses', _course, {...courses, ...sessions});
    await _expectHits('$name-sessions', _noted, sessions);
  }

  int _studiedOn(String course, _State state) => state.sessions
      .where((s) => _sessions[s]!.$1 == course)
      .fold(0, (sum, s) => sum + _sessions[s]!.$2);

  Future<void> _expectHits(
    String name,
    String words,
    Map<String, List<String>> hits,
  ) async {
    final wanted = hits.keys.toSet();
    await _openSearch(words);
    Set<String> shown() => {
      for (final element in find.byWidgetPredicate((w) {
        final key = w.key;
        return key is ValueKey<String> && key.value.startsWith('record-hit-');
      }, skipOffstage: false).evaluate())
        (element.widget.key! as ValueKey<String>).value.substring(
          'record-hit-'.length,
        ),
    };
    await until(
      '$name: the search holds ${wanted.length} records',
      () => shown().length == wanted.length && shown().containsAll(wanted),
      seen: () => 'shown: ${shown()}',
    );
    for (final MapEntry(key: ref, value: said) in hits.entries) {
      final hit = find.byKey(ValueKey('record-hit-$ref'), skipOffstage: false);
      expect(
        tester.widget<LifeRow>(hit).subtitle,
        said.join(' · '),
        reason: '$name: what the hit says',
      );
    }
    _expectNoIds('$name: search');
    _say(name, 'search "$words": ${wanted.length} records; ${_texts()}');
    await picture('$name-search');
    router.pop();
    await pumpFor(tester);
  }

  Future<void> _expectEducation(String name, _State state) async {
    unawaited(router.push('/education'));
    await until('education', () => _there(find.byType(EducationScreen)));
    final s = LifeStrings.of(tester.element(find.byType(EducationScreen)));
    final total = s.eduDuration(_studied(state));
    await until(
      '$name: the week holds $total',
      () => _there(
        find.descendant(
          of: find.byType(LifeHeroCard),
          matching: find.text(total),
        ),
      ),
      seen: _texts,
    );
    _expectNoIds('$name: education');
    await _find(find.text(s.eduTodayTotal(total)));
    for (final session in _sessions.keys) {
      final row = find.byKey(ValueKey('education-study-${ids[session]}'));
      if (!state.sessions.contains(session)) {
        expect(row, findsNothing, reason: '$name: $session');
        continue;
      }
      for (final words in [_course, s.eduDuration(_sessions[session]!.$2)]) {
        expect(
          find.descendant(of: row, matching: find.text(words)),
          findsOneWidget,
          reason: '$name: $session says $words',
        );
      }
    }
    _say(name, 'education: week $total, ${state.sessions.length} sessions');
    await picture('$name-education');
    router.pop();
    await pumpFor(tester);
  }

  /// One row per course, each with its own goal.
  Future<void> _expectPlan(String name, _State state) async {
    unawaited(router.push('/education/weekly-plan'));
    await until('plan', () => _there(find.byType(WeeklyPlanningScreen)));
    final s = LifeStrings.of(tester.element(find.byType(WeeklyPlanningScreen)));
    final rows = find.descendant(
      of: find.byType(WeeklyPlanningScreen),
      matching: find.byType(LifeRow),
    );
    final wanted = [
      for (final c in state.courses) '$_course ${s.eduDuration(_goals[c]!)}',
    ]..sort();
    List<String> shown() => [
      for (final row in tester.widgetList<LifeRow>(rows))
        '${row.title} ${row.value}',
    ]..sort();
    await until(
      '$name: the plan holds $wanted',
      () => '${shown()}' == '$wanted',
      seen: () => 'shown: ${shown()}',
    );
    expect(
      find.descendant(
        of: find.byType(LifeHeroCard),
        matching: find.text(s.eduDuration(_planned(state))),
      ),
      findsOneWidget,
      reason: '$name: the planned total',
    );
    _expectNoIds('$name: plan');
    _say(name, 'plan: ${wanted.join(', ')}');
    await picture('$name-plan');
    router.pop();
    await pumpFor(tester);
  }

  /// One line per course, each with its own time and goal.
  Future<void> _expectReview(String name, _State state) async {
    unawaited(router.push('/education/weekly-review'));
    await until('review', () => _there(find.byType(WeeklyReviewScreen)));
    final s = LifeStrings.of(tester.element(find.byType(WeeklyReviewScreen)));
    final done = s.eduDuration(_studied(state));
    final planned = s.eduDuration(_planned(state));
    final head = find.text(s.eduReviewVsPlan(done, planned));
    await until(
      '$name: the review says $done of $planned',
      () => _there(head),
      seen: _texts,
    );
    _expectNoIds('$name: review');
    final lines = [
      for (final c in state.courses)
        s.eduSubjectOf(
          s.eduDuration(_studiedOn(c, state)),
          s.eduDuration(_goals[c]!),
        ),
    ];
    for (final words in lines) {
      await _find(find.text(words));
      expect(find.text(words), findsOneWidget, reason: '$name: $words');
    }
    expect(
      find.text(_course),
      findsNWidgets(state.courses.length),
      reason: '$name: one line per course',
    );
    _say(name, 'review: $done of $planned; ${lines.join(', ')}');
    await picture('$name-review');
    router.pop();
    await pumpFor(tester);
  }

  /// The route asks for the paid plan, so the screen is opened directly.
  Future<void> _expectAnalytics(String name, _State state) async {
    final navigator = router.routerDelegate.navigatorKey.currentState!;
    unawaited(
      navigator.push<void>(
        MaterialPageRoute(builder: (_) => const EducationAnalyticsScreen()),
      ),
    );
    await until(
      'analytics',
      () => _there(find.byType(EducationAnalyticsScreen)),
    );
    final s = LifeStrings.of(
      tester.element(find.byType(EducationAnalyticsScreen)),
    );
    final total = s.eduDuration(_studied(state));
    await until(
      '$name: analytics holds $total',
      () => _there(
        find.descendant(
          of: find.byType(LifeHeroCard),
          matching: find.text(total),
        ),
      ),
      seen: _texts,
    );
    _expectNoIds('$name: analytics');
    final lines = [
      for (final c in state.courses) s.eduDuration(_studiedOn(c, state)),
    ];
    for (final words in lines) {
      // A line of a course: its time, then its share of the whole.
      final line = find.textContaining(RegExp('^${RegExp.escape(words)} · '));
      await _find(line);
      expect(line, findsOneWidget, reason: '$name: the line of $words');
    }
    expect(
      find.text(_course),
      findsNWidgets(state.courses.length),
      reason: '$name: one line per course',
    );
    _say(name, 'analytics: $total; ${lines.join(', ')}');
    await picture('$name-analytics');
    navigator.pop();
    await pumpFor(tester);
  }

  void _expectNoIds(String where) {
    for (final id in ids.values) {
      expect(find.textContaining(id), findsNothing, reason: '$where: no id');
    }
  }

  void _say(String name, String what) => debugPrint('trial: $name $what');

  String _texts() => find
      .byType(Text)
      .evaluate()
      .map((element) => (element.widget as Text).data)
      .nonNulls
      .take(40)
      .join(' | ');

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
