// L2-081 — Today shows the tasks told in the chat: to do apart from done
// today, read through the port for the signed-in owner; nothing while the
// task kind is not live or no port is bound. Invented values only.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/application/story/kinds/task_kind.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';
import 'package:lifeos/features/story/story_area_refresh.dart';
import 'package:lifeos/features/today/widgets/story_tasks_card.dart';
import 'package:lifeos/l10n/app_localizations.dart';

class _Port implements TaskStoryPort {
  final asked = <String>[];

  @override
  Future<List<TaskRecord>> openOn(String ownerRef, String day) async {
    asked.add('open:$ownerRef:$day');
    return ownerRef == 'acct:a'
        ? const [
            TaskRecord(
              recordId: 't1',
              title: 'raporu yaz',
              done: false,
              day: '',
            ),
          ]
        : const [];
  }

  @override
  Future<List<TaskRecord>> doneOn(String ownerRef, String day) async {
    asked.add('done:$ownerRef:$day');
    return ownerRef == 'acct:a'
        ? const [
            TaskRecord(
              recordId: 't2',
              title: 'faturayı öde',
              done: true,
              day: '',
            ),
          ]
        : const [];
  }

  @override
  Future<List<TaskRecord>> openTasks(String ownerRef) async => const [];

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

Widget app(Widget child) => MaterialApp(
  locale: const Locale('en'),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(body: child),
);

void main() {
  final live = StoryKinds.forTest([TaskKind()]);
  final day = DateTime(2026, 12, 24, 9);

  testWidgets('to do and done today are shown apart', (t) async {
    final port = _Port();
    await t.pumpWidget(
      app(
        StoryTasksCard(
          date: day,
          clock: () => day,
          owner: () => 'acct:a',
          port: port,
          kinds: live,
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(port.asked, ['open:acct:a:2026-12-24', 'done:acct:a:2026-12-24']);
    expect(find.text('To do'), findsOneWidget);
    expect(find.text('Done today'), findsOneWidget);
    expect(find.text('raporu yaz'), findsOneWidget);
    expect(find.text('faturayı öde'), findsOneWidget);
  });

  testWidgets('another owner sees nothing', (t) async {
    await t.pumpWidget(
      app(
        StoryTasksCard(
          date: day,
          clock: () => day,
          owner: () => 'acct:b',
          port: _Port(),
          kinds: live,
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(find.byKey(const Key('story_tasks_card')), findsNothing);
  });

  testWidgets('nothing while the task kind is not live', (t) async {
    final port = _Port();
    await t.pumpWidget(
      app(
        StoryTasksCard(
          date: day,
          clock: () => day,
          owner: () => 'acct:a',
          port: port,
          kinds: StoryKinds.forTest(const []),
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(port.asked, isEmpty);
    expect(find.byKey(const Key('story_tasks_card')), findsNothing);
  });

  testWidgets('read again while shown; the day of the clock after midnight', (
    t,
  ) async {
    final port = _Port();
    var now = DateTime(2026, 12, 24, 23, 59);
    await t.pumpWidget(
      app(
        StoryTasksCard(
          date: DateTime(2026, 12, 24),
          owner: () => 'acct:a',
          port: port,
          kinds: live,
          clock: () => now,
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(port.asked.last, 'done:acct:a:2026-12-24');
    now = DateTime(2026, 12, 25, 0, 1);
    await t.pump(const Duration(seconds: 31));
    await t.pumpAndSettle();
    expect(port.asked.last, 'done:acct:a:2026-12-25');
  });

  testWidgets('desk 19 C: a strip save or undo in the chat reads the tasks '
      'again at once, not after the 30 s tick', (t) async {
    final port = _Port();
    await t.pumpWidget(
      app(
        StoryTasksCard(
          date: day,
          owner: () => 'acct:a',
          port: port,
          kinds: live,
          clock: () => day,
        ),
      ),
    );
    await t.pumpAndSettle();
    final before = port.asked.length;
    storyWrites.value++;
    await t.pump();
    await t.pumpAndSettle();
    expect(port.asked.length, greaterThan(before));
  });
}
