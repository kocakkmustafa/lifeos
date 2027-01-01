// L2-237 — a task told for a later day stands in the small later part of the
// task card on Today, with its day; what is to do today and what is done stay
// as they are. Invented values only.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/application/story/kinds/task_kind.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';
import 'package:lifeos/features/today/widgets/story_tasks_card.dart';
import 'package:lifeos/l10n/app_localizations.dart';

/// Answers from [tasks] by the port's own rules (an empty day = undated).
class _Port implements TaskStoryPort {
  _Port(this.tasks);
  final List<TaskRecord> tasks;

  @override
  Future<List<TaskRecord>> openOn(String ownerRef, String day) async => [
    for (final t in await openTasks(ownerRef))
      if (undated.contains(t.recordId) || t.day.compareTo(day) <= 0) t,
  ];

  /// Tasks without a due day whose row lies on a later day.
  final undated = <String>{};

  @override
  Future<List<TaskRecord>> doneOn(String ownerRef, String day) async => [
    for (final t in tasks)
      if (ownerRef == 'acct:a' && t.done && t.day == day) t,
  ];

  @override
  Future<List<TaskRecord>> openTasks(String ownerRef) async => [
    for (final t in tasks)
      if (ownerRef == 'acct:a' && !t.done) t,
  ];

  @override
  Future<WriteResult> write(
    KindWriteContext c, {
    required String title,
    required TaskState state,
    required String day,
    String? week,
    String? closes,
  }) => throw UnimplementedError();
}

TaskRecord _task(String title, String day, {bool done = false}) =>
    TaskRecord(recordId: 'id-$title', title: title, done: done, day: day);

void main() {
  const card = Key('story_tasks_card'), later = Key('story_tasks_later');
  final morning = DateTime(2026, 12, 24, 9);

  Future<void> show(
    WidgetTester t,
    TaskStoryPort port, {
    DateTime Function()? clock,
    Locale locale = const Locale('en'),
    String owner = 'acct:a',
    bool live = true,
    double textScale = 1,
  }) async {
    await t.pumpWidget(
      MaterialApp(
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: Scaffold(
          body: SingleChildScrollView(
            child: StoryTasksCard(
              key: UniqueKey(),
              date: DateTime(2026, 12, 24),
              clock: clock ?? () => morning,
              owner: () => owner,
              port: port,
              kinds: StoryKinds.forTest([if (live) TaskKind()]),
            ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  /// The texts of the later part, top to bottom.
  List<String> laterTexts(WidgetTester t) => [
    for (final w in t.widgetList<Text>(
      find.descendant(of: find.byKey(later), matching: find.byType(Text)),
    ))
      w.data!,
  ];

  testWidgets('today, done and later are apart; later has its day, the '
      'nearest first, one day in the order told', (t) async {
    await show(
      t,
      _Port([
        _task('far', '2027-02-01'),
        _task('late', '2026-12-20'),
        _task('now', '2026-12-24'),
        _task('b', '2026-12-26'),
        _task('a', '2026-12-26'),
        _task('near', '2026-12-25'),
        _task('did', '2026-12-24', done: true),
      ]),
    );
    expect(laterTexts(t), [
      'Later',
      ...['near', 'Fri, Dec 25'],
      ...['b', 'Sat, Dec 26'],
      ...['a', 'Sat, Dec 26'],
      ...['far', 'Mon, Feb 1, 2027'],
    ]);
    expect(find.byIcon(Icons.radio_button_unchecked), findsNWidgets(2));
    expect(find.byIcon(Icons.check_circle), findsOneWidget);
    for (final title in ['late', 'now', 'did']) {
      expect(find.text(title), findsOneWidget);
    }
  });

  testWidgets('only later tasks: the card shows the later part alone', (
    t,
  ) async {
    await show(t, _Port([_task('near', '2026-12-25')]));
    expect(laterTexts(t), ['Later', 'near', 'Fri, Dec 25']);
    expect(find.text('To do'), findsNothing);
    expect(find.text('Done today'), findsNothing);
  });

  testWidgets('no later task: no later part; no task: no card', (t) async {
    await show(t, _Port([_task('now', '2026-12-24')]));
    expect(find.byKey(card), findsOneWidget);
    expect(find.byKey(later), findsNothing);
    await show(t, _Port([]));
    expect(find.byKey(card), findsNothing);
  });

  testWidgets('another owner and a kind that is not live show no later '
      'task', (t) async {
    final port = _Port([_task('near', '2026-12-25')]);
    await show(t, port, owner: 'acct:b');
    expect(find.byKey(card), findsNothing);
    await show(t, port, live: false);
    expect(find.byKey(card), findsNothing);
  });

  testWidgets('a task without a due day stays in to do only', (t) async {
    final port = _Port([_task('open', '2026-12-30')])..undated.add('id-open');
    await show(t, port);
    expect(find.text('open'), findsOneWidget);
    expect(find.byKey(later), findsNothing);
  });

  testWidgets('at midnight the task of the new day moves to to do', (t) async {
    var now = DateTime(2026, 12, 24, 23, 59);
    await show(
      t,
      _Port([_task('near', '2026-12-25'), _task('next', '2026-12-26')]),
      clock: () => now,
    );
    expect(laterTexts(t), [
      'Later',
      'near',
      'Fri, Dec 25',
      'next',
      'Sat, Dec 26',
    ]);
    expect(find.text('To do'), findsNothing);
    now = DateTime(2026, 12, 25, 0, 1);
    await t.pump(const Duration(seconds: 31));
    await t.pumpAndSettle();
    expect(laterTexts(t), ['Later', 'next', 'Sat, Dec 26']);
    expect(find.text('To do'), findsOneWidget);
    expect(find.text('near'), findsOneWidget);
  });

  testWidgets('every language has its word and its day, also with large text '
      'on a narrow screen', (t) async {
    t.view.physicalSize = const Size(320, 640);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final port = _Port([
      _task(
        'a longer invented title that needs more than one line',
        '2026-12-25',
      ),
    ]);
    for (final locale in AppLocalizations.supportedLocales) {
      await show(t, port, locale: locale, textScale: 2);
      expect(t.takeException(), isNull, reason: '$locale');
      final [head, _, day] = laterTexts(t);
      expect(head.trim(), isNotEmpty, reason: '$locale');
      if (locale.languageCode != 'en') {
        expect(head, isNot('Later'), reason: '$locale');
        expect(day, isNot('Fri, Dec 25'), reason: '$locale');
      }
      expect(day, isNot('2026-12-25'), reason: '$locale');
    }
  });
}
