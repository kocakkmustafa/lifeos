// L2-082 — the strip shows a kind's own problem words: a routine minute
// outside 1..1440 reads the routine kind's sentence, not only "check".
// Invented values only.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/application/story/kinds/routine_kind.dart';
import 'package:lifeos/application/story/story_commit.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/features/story/confirm_strip.dart';
import 'package:lifeos/features/story/confirm_strip_view.dart';
import 'package:lifeos/features/story/kinds/kind_problem_text.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/l10n/app_localizations_en.dart';

const _owner = 'acct:a';
final _now = DateTime(2026, 12, 24, 20);

class _Port implements RoutineStoryPort {
  @override
  Future<List<RoutineRecord>> routines(String ownerRef) async =>
      ownerRef == _owner
      ? const [RoutineRecord(id: 'r1', name: 'Meditation')]
      : const [];
  @override
  Future<List<RoutineLogRecord>> logsOn(String ownerRef, String day) async =>
      const [];
  @override
  Future<Map<String, num>> numbersOn(String ownerRef, String day) async =>
      const {};
  @override
  Future<RoutineWriteAnswer> writeLog(
    KindWriteContext c, {
    required String routineId,
    required String day,
    required RoutineLogState state,
    int? minutes,
  }) => throw UnimplementedError();
  @override
  Future<RoutineWriteAnswer> createRoutine(
    KindWriteContext c, {
    required String name,
    required RoutineFrequency frequency,
    List<int> days = const [],
    int? minutes,
    String? time,
  }) => throw UnimplementedError();
}

void main() {
  final en = AppLocalizationsEn();

  test('the dispatcher gives the routine words and null for others', () {
    expect(
      kindProblemText(
        en,
        RoutineKind.kindId,
        const FieldProblem('minutes', 'range'),
      ),
      en.storyRoutineMinutesRange,
    );
    expect(
      kindProblemText(en, 'expense', const FieldProblem('minutes', 'range')),
      isNull,
    );
  });

  testWidgets('a routine minute out of range shows the routine sentence', (
    t,
  ) async {
    final kinds = StoryKinds.forTest([RoutineKind(port: _Port())]);
    final strip = ConfirmStrip(
      commit: StoryCommit(
        kinds: kinds,
        activeOwner: () => _owner,
        isUndone: (_) async => false,
        gate: () => null,
      ),
      kinds: kinds,
      clock: () => _now,
    );
    final input = StoryInput(
      inputId: 'in-1',
      text: 'I meditated for 2000 minutes',
      ownerRef: _owner,
      writtenAt: _now,
      appLanguage: 'en',
    );
    await t.runAsync(
      () => strip.add(
        proposeStory(input, kinds.all, now: _now),
        ownerRef: _owner,
      ),
    );
    expect(strip.items, isNotEmpty);
    expect(
      strip.items.single.problems,
      contains(const FieldProblem('minutes', 'range')),
    );
    await t.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SingleChildScrollView(
            child: ConfirmStripView(strip: strip, ownerRefNow: () => _owner),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(find.text(en.storyRoutineMinutesRange), findsOneWidget);
  });
}
