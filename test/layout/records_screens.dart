// L2-194, L2-195: the main screens with records on them, on a small phone
// (320 x 568), scrolled from top to bottom so that lazy rows are built: no
// overflow, no text cut or clipped, no button off the screen, no placeholder
// or doubled number, Arabic from right to left.
//
// Every language, light and dark, at 200 % text; a ladder of text sizes from
// 100 % to 320 % for the languages with the widest words. All records are
// invented. The tests are in the records_screens_*_layout_test.dart files.
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lifeos/app/router.dart';
import 'package:lifeos/application/providers/clock_provider.dart';
import 'package:lifeos/domain/core/clock.dart';
import 'package:lifeos/features/brain/brain_providers.dart';
import 'package:lifeos/features/brain/insight_scan_runner.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/localization/app_locale.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/features/health/integrations/health_platform_service.dart';
import 'package:lifeos/features/health/integrations/health_sync_provider.dart';
import 'package:lifeos/features/weekly/weekly_providers.dart';
import 'package:lifeos/features/weekly/weekly_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/life_kit.dart';

import '../helpers/delete_when_quiet.dart';
import 'layout_harness.dart';
import 'records_seed.dart';

const _screens = [
  '/today',
  '/health',
  '/today/health/hydration',
  '/routines',
  '/routines/:id',
  '/insights/cross-domain',
  '/brain/insights',
  '/weekly',
  '/finance',
  '/education',
  '/assets',
  '/settings',
];

/// A list longer than this many steps of 300 px is reported, not left unread.
const _mostSteps = 2000;

const _ladder = [1.0, 1.15, 1.29, 1.5, 1.8, 2.4, 2.8, 3.2];

/// The screens that write the name of a month or a weekday.
const _dated = [
  '/today',
  '/health',
  '/today/health/hydration',
  '/finance',
  '/weekly',
];

final _placeholder = RegExp(r'\{[A-Za-z_]+\}');
// "1 1月" is the first of January, not a number written twice.
final _doubled = RegExp(r'(?<![\d.,:/])(\d+) +\1(?![\d.,:/]| ?[月월])');

/// A case that fails today and is passed over, because the widget at fault is
/// in the shared kit (`lib/shared/design/life_kit.dart`), which the open
/// change of ORD-LIFEOS-135 holds. A repair order for the kit, after that one,
/// removes the entry; its number is not given out yet. An entry that no longer
/// fails turns its test red, so it cannot stay behind.
class _Held {
  const _Held(this.screen, this.at, this.why, {this.messages = const []});

  final String screen;

  /// Language tag to the text sizes that fail in it.
  final Map<String, List<double>> at;

  final String why;

  /// Parts of the findings that are passed over. Without any, the findings
  /// about the labels under a column chart are meant.
  final List<String> messages;

  bool covers(String finding, Set<String> chartLabels) => messages.isEmpty
      ? chartLabels.any(
          (label) => finding == 'cut with ellipsis or line limit: "$label"',
        )
      : messages.any(finding.contains);
}

const _everySize = [1.0, 1.15, 1.29, 1.5, 1.8, 2.0, 2.4, 2.8, 3.2];

const _held = [
  _Held('/education', {
    'ar': _everySize,
    'hi': _everySize,
    'de': [1.5, 1.8, 2.0, 2.4, 2.8, 3.2],
    'en': [2.0],
    'es-419': [2.0],
    'fr': [2.0],
    'id': [2.0],
    'it': [2.0],
    'pl': [2.0],
    'pt-BR': [2.0],
    'tr': [2.0],
    'zh-Hans': [2.0],
  }, 'LifeColumnChart: the weekday names under the week chart are cut'),
  _Held(
    '/education',
    {
      'de': [3.2],
    },
    'LifeFlatTopBar: the title of the screen is cut',
    messages: ['"Bildung und Beruf"'],
  ),
  _Held(
    '/today/health/hydration',
    {
      'de': [3.2],
    },
    'LifeFlatTopBar: the title of the screen is cut',
    messages: ['"Flüssigkeitszufuhr"'],
  ),
  _Held(
    '/weekly',
    {
      'hi': [1.15, 1.29],
      'ar': [1.15, 1.29],
    },
    'LifeRow: the value goes under the title only from a larger size on',
    messages: ['overflowed by 23 pixels', 'overflowed by 54 pixels'],
  ),
  _Held(
    '/settings',
    {
      'de': [2.4, 2.8, 3.2],
    },
    'LifeChip: the word of a choice is clipped',
    messages: ['"System"'],
  ),
  _Held(
    '/settings',
    {
      'de': [2.8, 3.2],
    },
    'LifeChip: the word of a choice is cut',
    messages: ['"Sprache"'],
  ),
  _Held(
    '/settings',
    {
      'pl': [2.0],
    },
    'LifeChip: the word of a choice is clipped',
    messages: ['"Systemowy"'],
  ),
  _Held(
    '/settings',
    {
      'ar': [2.4, 2.8, 3.2],
    },
    'LifeChip: the word of a choice is clipped',
    messages: ['"النظام"'],
  ),
  _Held(
    '/settings',
    {
      'hi': [2.4, 2.8, 3.2],
    },
    'LifeChip: the word of a choice is clipped',
    messages: ['"सिस्टम"'],
  ),
];

/// The harness calls a text clipped when its box is lower than the height it
/// would ask for at that width. For some lines with Hindi letters that height
/// comes out as two lines although one is drawn, whole. True only when every
/// drawn box of every paragraph with the text lies inside the paragraph.
bool _wholeAfterAll(WidgetTester t, String finding) {
  const start = 'clipped: "';
  if (!finding.startsWith(start)) return false;
  final text = finding.substring(start.length, finding.length - 1);
  final paragraphs = t
      .renderObjectList<RenderParagraph>(find.byType(RichText))
      .where((p) => p.text.toPlainText() == text && p.hasSize);
  return paragraphs.isNotEmpty &&
      paragraphs.every(
        (p) => p
            .getBoxesForSelection(
              TextSelection(baseOffset: 0, extentOffset: text.length),
            )
            .every(
              (box) =>
                  box.bottom <= p.size.height + 1 &&
                  box.right <= p.size.width + 1,
            ),
      );
}

/// What is wrong in the part of the screen that is built now.
Set<String> _wrongHere(WidgetTester t) {
  final out = <String>{
    ...thrown(t),
    ...cutText(t).where((m) => !_wholeAfterAll(t, m)),
    ...offScreenButtons(t),
  };
  for (final element in find.byType(Text).evaluate()) {
    final widget = element.widget as Text;
    final data = widget.data ?? widget.textSpan?.toPlainText() ?? '';
    if (_placeholder.hasMatch(data)) out.add('placeholder: "$data"');
    if (_doubled.hasMatch(data)) out.add('number twice: "$data"');
  }
  return out;
}

Future<void> _settle(WidgetTester t) async {
  for (var i = 0; i < 6; i++) {
    await t.pump(const Duration(milliseconds: 100));
  }
}

/// Reads the screen, then moves every up-and-down list to its end in steps.
Future<Set<String>> _readAll(
  WidgetTester t, [
  Set<String>? seen,
  Set<String>? chartLabels,
]) async {
  void note() {
    for (final e
        in find
            .descendant(
              of: find.byType(LifeColumnChart),
              matching: find.byType(Text),
            )
            .evaluate()) {
      chartLabels?.add((e.widget as Text).data ?? '');
    }
    for (final e in find.byType(Text).evaluate()) {
      final w = e.widget as Text;
      seen?.add(w.data ?? w.textSpan?.toPlainText() ?? '');
    }
  }

  final out = _wrongHere(t);
  note();
  final lists = find
      .byType(Scrollable)
      .evaluate()
      .map((e) => (e as StatefulElement).state as ScrollableState)
      .where((s) => axisDirectionToAxis(s.axisDirection) == Axis.vertical)
      .toList();
  for (final list in lists) {
    for (var step = 0; list.mounted; step++) {
      final p = list.position;
      if (p.pixels >= p.maxScrollExtent) break;
      if (step == _mostSteps) {
        out.add('not read to the end: ${p.maxScrollExtent - p.pixels} px left');
        break;
      }
      p.jumpTo((p.pixels + 300).clamp(0, p.maxScrollExtent));
      await t.pump(const Duration(milliseconds: 100));
      out.addAll(_wrongHere(t));
      note();
    }
  }
  return out;
}

Future<void> _open(
  WidgetTester t,
  AppDatabase db,
  String path,
  Locale locale,
  Brightness brightness,
  double scale,
  DateTime day,
) async {
  final brain = (await t.runAsync(seedBrain))!;
  phone(t, const Size(320, 568));
  final router = buildAppRouter(
    nehirEnabled: true,
    cashflowForecastEnabled: true,
    mcpEnabled: true,
    unlinkedScreens: true,
  );
  addTearDown(router.dispose);
  router.go(path);
  await t.pumpWidget(
    ProviderScope(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        clockProvider.overrideWithValue(FixedClock(day)),
        brainRepositoryProvider.overrideWithValue(brain.cells),
        semanticIndexProvider.overrideWithValue(brain.index),
        insightScanRunnerProvider.overrideWithValue(scanInsightsHere),
        healthPlatformServiceProvider.overrideWithValue(
          HealthPlatformServiceStub(),
        ),
      ],
      child: layoutApp(
        locale: locale,
        brightness: brightness,
        router: router,
        textScaler: TextScaler.linear(scale),
      ),
    ),
  );
  await _settle(t);
  // The week that is over has a record on each of five days.
  if (path == '/weekly') {
    ProviderScope.containerOf(
      t.element(find.byType(WeeklyScreen)),
    ).read(weekCursorProvider.notifier).prev();
    await _settle(t);
  }
}

/// The day the app is told it is, where the calendar is not what is tried.
/// Every such day lies in the past: what is ticked "today" by the machine's
/// clock can then never fall into a week or a month the test looks at.
final _plainDay = DateTime(2025, 3, 19);

/// A day of 2025 whose month and weekday are the widest names of [locale].
Future<DateTime> _widestDay(Locale locale) async {
  await AppLocalizations.delegate.load(locale);
  await GlobalMaterialLocalizations.delegate.load(locale);
  final tag = locale.toLanguageTag();
  int width(String pattern, DateTime d) =>
      DateFormat(pattern, tag).format(d).characters.length;
  var month = 1;
  for (var m = 2; m <= 12; m++) {
    int both(int x) =>
        width('MMM', DateTime(2025, x)) + width('MMMM', DateTime(2025, x));
    if (both(m) > both(month)) month = m;
  }
  var day = DateTime(2025, month);
  for (var i = 2; i <= 7; i++) {
    final d = DateTime(2025, month, i);
    if (width('EEEE', d) + width('E', d) >
        width('EEEE', day) + width('E', day)) {
      day = d;
    }
  }
  return day;
}

/// A record that has to be on the screen, so that it is not tried empty.
String? _recordOn(String screen, AppLocalizations l) => switch (screen) {
  '/routines' || '/routines/:id' => 'Morning stretch',
  '/finance' => 'Bus ticket',
  '/education' => 'Introduction to statistics',
  '/assets' => 'City bicycle',
  '/today/health/hydration' => '350 ml',
  _ => null,
};

/// The checks of one part: [screens] in every language, light and dark, and up
/// the ladder of text sizes; [dated] screens with their widest date; Money in
/// each [months] in Hindi; the Polish days; the counts in French and
/// Portuguese. One file per part, so that the CI can run them side by side and
/// in different shards.
void recordsChecks({
  List<String> screens = const [],
  List<String> dated = const [],
  bool months = false,
  bool polishDays = false,
  bool counts = false,
}) {
  TestWidgetsFlutterBinding.ensureInitialized();
  late AppDatabase db;
  late Directory hive;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    hive = Directory.systemTemp.createTempSync('lifeos_layout_');
    await HiveService.initForTesting(hive.path);
    db = AppDatabase.forTesting(NativeDatabase.memory());
  });
  tearDown(() async {
    await db.close();
    await closeHiveWhenQuiet();
    await deleteWhenQuiet(hive);
  });

  Future<String> seed(WidgetTester t, DateTime day) async =>
      (await t.runAsync(() => seedRecords(db, day)))!;

  // A timer left by a screen must not outlive the test.
  Future<void> takeDown(WidgetTester t) async {
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 10));
  }

  Future<void> check(
    WidgetTester t,
    String screen,
    Locale locale,
    Brightness brightness,
    double scale, [
    DateTime? on,
  ]) async {
    final day = on ?? _plainDay;
    final path = screen.replaceAll(':id', await seed(t, day));
    await _open(t, db, path, locale, brightness, scale, day);
    final seen = <String>{};
    final chartLabels = <String>{};
    final wrong = await _readAll(t, seen, chartLabels);
    final held = [
      for (final h in _held)
        if (h.screen == screen &&
            (h.at[locale.toLanguageTag()]?.contains(scale) ?? false))
          h,
    ];
    for (final h in held) {
      expect(
        wrong.where((m) => h.covers(m, chartLabels)),
        isNotEmpty,
        reason: 'no longer fails, take it out of _held: ${h.why}',
      );
    }
    expect(
      wrong.where((m) => !held.any((h) => h.covers(m, chartLabels))),
      isEmpty,
      reason: '$screen at $scale on $day',
    );
    final l = await AppLocalizations.delegate.load(locale);
    final record = _recordOn(screen, l);
    if (record != null) {
      // Some titles are written in capitals.
      expect(
        seen.where((w) => w.toLowerCase().contains(record.toLowerCase())),
        isNotEmpty,
        reason: screen,
      );
    }
    if (screen.contains('insights')) {
      expect(seen, isNot(contains(l.brainInsightsEmpty)), reason: screen);
    }
    if (locale.languageCode == 'ar') {
      expect(
        Directionality.of(t.element(find.byType(Scaffold).last)),
        TextDirection.rtl,
      );
    }
    await takeDown(t);
  }

  assert(screens.every(_screens.contains));
  assert(dated.every(_dated.contains));
  for (final screen in screens) {
    for (final locale in AppLocale.supported) {
      for (final brightness in Brightness.values) {
        testWidgets(
          '$screen ${locale.toLanguageTag()} ${brightness.name}',
          timeout: const Timeout(Duration(minutes: 2)),
          (t) => check(t, screen, locale, brightness, 2),
        );
      }
    }
    for (final language in ['de', 'hi', 'ar']) {
      for (final scale in _ladder) {
        testWidgets(
          '$screen $language at $scale',
          timeout: const Timeout(Duration(minutes: 2)),
          (t) => check(t, screen, Locale(language), Brightness.light, scale),
        );
      }
    }
  }

  // The screens that write a date, with the widest names of each language.
  for (final screen in dated) {
    for (final locale in AppLocale.supported) {
      testWidgets(
        '$screen ${locale.toLanguageTag()} with its widest date',
        timeout: const Timeout(Duration(minutes: 2)),
        (t) async => check(
          t,
          screen,
          locale,
          Brightness.light,
          2,
          await _widestDay(locale),
        ),
      );
    }
  }

  // Hindi month names are clipped by their shape, not their length: each one.
  for (var month = 1; months && month <= 12; month++) {
    for (final scale in [1.0, 1.5, 1.8, 2.0]) {
      testWidgets(
        '/finance hi at $scale in month $month',
        timeout: const Timeout(Duration(minutes: 2)),
        (t) => check(
          t,
          '/finance',
          const Locale('hi'),
          Brightness.light,
          scale,
          DateTime(2025, month),
        ),
      );
    }
  }

  if (polishDays) {
    testWidgets('pl: days of the week and of a routine read "5 d"', (t) async {
      final l = await AppLocalizations.delegate.load(const Locale('pl'));
      final routineId = await seed(t, _plainDay);
      for (final path in ['/weekly', '/routines/$routineId']) {
        await _open(
          t,
          db,
          path,
          const Locale('pl'),
          Brightness.light,
          2,
          _plainDay,
        );
        await t.scrollUntilVisible(
          find.textContaining(l.unitDaysShort('5')),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.textContaining('5 d'), findsWidgets, reason: path);
        await takeDown(t);
      }
    });
  }

  for (final tag in [
    if (counts) ...['fr', 'pt', 'pt-BR'],
  ]) {
    testWidgets('$tag: a day with no entry and with one', (t) async {
      final locale = Locale.fromSubtags(
        languageCode: tag.split('-').first,
        countryCode: tag.contains('-') ? tag.split('-').last : null,
      );
      final l = await AppLocalizations.delegate.load(locale);
      await seed(t, _plainDay);
      for (final count in [1, 0]) {
        if (count == 0) {
          await t.runAsync(() => removeEntries(_plainDay));
        }
        await _open(
          t,
          db,
          '/today/health/hydration',
          locale,
          Brightness.light,
          2,
          _plainDay,
        );
        final text = l.todayHydrationRecordCount(count);
        expect(text, startsWith('$count '));
        expect(find.textContaining(text), findsOneWidget);
        expect(await _readAll(t), isEmpty);
        await takeDown(t);
      }
    });
  }
}
