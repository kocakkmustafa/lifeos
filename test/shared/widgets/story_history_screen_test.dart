// L2-080 — the history screen: the way in shows only while the history is
// offered; each record with its words and state; a deletion only after the
// yes; a correction from the form or from words; the undo of the snack bar
// takes back exactly that change. The history itself is tested over the
// real gate in test/app/di/story_history_binding_test.dart. Invented values.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/application/story/kinds/expense_kind.dart';
import 'package:lifeos/application/story/story_history.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/domain/story/story_origin.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/widgets/story_history_screen.dart';

const owner = 'acct:synthetic-a';
const words = 'dün markette 250 dolar harcadım';

class _NoIndex implements StoryHistoryIndex {
  @override
  Future<Map<String, StoryOriginRef>> entriesOf(String ownerRef) async =>
      const {};
}

HistoryRecord record({
  HistoryState state = HistoryState.saved,
  RecordOrigin origin = RecordOrigin.said,
}) {
  SourcedField f(String key, FieldSpec spec, Object value) => SourcedField(
    key: key,
    spec: spec,
    value: value,
    conversion: SourceConversion.confirmed,
  );
  return HistoryRecord(
    ownerRef: owner,
    recordId: 'expense:k1',
    origin: StoryOriginRef(
      inputId: 'in-1',
      itemId: 'it-1',
      kindId: ExpenseKind.kindId,
      origin: origin,
      story: words,
      start: 0,
      end: words.length,
      recordId: 'expense:k1',
    ),
    journalId: 'j-k1',
    state: state,
    at: 1,
    proposal: state == HistoryState.deleted
        ? null
        : ExpenseProposal(
            partIndex: 0,
            span: const SourceSpan(0, 0),
            income: false,
            amount: f('amount', const MoneySpec(), const Money(25000, 'USD')),
            day: f('day', const DaySpec(), '2026-12-23'),
            note: f('note', const TextSpec(), words),
            writtenAt: DateTime(2026, 12, 24),
          ),
    ops: const {WriteOp.update, WriteOp.delete},
  );
}

class _FakeHistory extends StoryHistory {
  _FakeHistory(this.records)
    : super(
        kinds: StoryKinds.forTest([ExpenseKind()]),
        index: _NoIndex(),
        journal: (_) async => null,
        activeOwner: () => owner,
      );

  List<HistoryRecord> records;
  final calls = <String>[];
  Map<String, Object?>? corrected;
  String? saidWords;
  bool? confirmed;

  @override
  Future<List<HistoryRecord>> list(String ownerRef) async =>
      ownerRef == owner ? records : const [];

  @override
  Future<HistoryResult> correct(
    HistoryRecord record,
    Map<String, Object?> fields, {
    required String ownerRefNow,
    required String actionId,
    required DateTime now,
  }) async {
    calls.add('correct');
    corrected = fields;
    return const HistoryResult(HistoryStatus.applied, journalId: 'j-edit');
  }

  @override
  Future<HistoryResult> correctFromWords(
    HistoryRecord record,
    String words, {
    required String ownerRefNow,
    required String actionId,
    required DateTime now,
    String? appLanguage,
    String? profileCurrency,
  }) async {
    calls.add('words');
    saidWords = words;
    return const HistoryResult(HistoryStatus.applied, journalId: 'j-edit');
  }

  @override
  Future<HistoryResult> delete(
    HistoryRecord record, {
    required bool confirmed,
    required String ownerRefNow,
    required String actionId,
    required DateTime now,
  }) async {
    calls.add('delete');
    this.confirmed = confirmed;
    records = [this.record(HistoryState.deleted, 'j-del')];
    return const HistoryResult(HistoryStatus.applied, journalId: 'j-del');
  }

  HistoryRecord record(HistoryState s, String jid) {
    final r = recordOf(s);
    return HistoryRecord(
      ownerRef: r.ownerRef,
      recordId: r.recordId,
      origin: r.origin,
      journalId: jid,
      state: s,
      at: 2,
      proposal: r.proposal,
      ops: r.ops,
    );
  }

  @override
  Future<HistoryResult> undo(
    HistoryRecord record,
    String journalId, {
    required String ownerRefNow,
    DateTime? now,
  }) async {
    calls.add('undo:$journalId');
    return HistoryResult(HistoryStatus.applied, journalId: journalId);
  }
}

HistoryRecord recordOf(HistoryState s) => record(state: s);

Widget app(Widget child) => MaterialApp(
  locale: const Locale('en'),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(body: child),
);

void main() {
  testWidgets('the way in is hidden while the history is not offered', (
    t,
  ) async {
    await t.pumpWidget(
      app(StoryHistoryEntry(activeOwner: () => owner, source: () => null)),
    );
    expect(find.byKey(const Key('story_history_open')), findsNothing);
  });

  testWidgets('without live kinds no history is built', (t) async {
    expect(
      storyHistoryNow(
        activeOwner: () => owner,
        kinds: StoryKinds.forTest(const []),
      ),
      isNull,
    );
  });

  testWidgets('the way in opens the list with words and state', (t) async {
    final h = _FakeHistory([record()]);
    await t.pumpWidget(
      app(StoryHistoryEntry(activeOwner: () => owner, source: () => h)),
    );
    await t.tap(find.byKey(const Key('story_history_open')));
    await t.pumpAndSettle();
    expect(find.text('Saved from your words'), findsWidgets);
    expect(find.textContaining(words), findsOneWidget);
    expect(find.textContaining('Saved ·'), findsOneWidget);
    expect(find.textContaining(r'$250.00'), findsOneWidget);
  });

  testWidgets('a record saved without asking says so, until it is deleted', (
    t,
  ) async {
    const label = 'Saved without asking';
    Future<void> show(HistoryRecord r) async {
      await t.pumpWidget(const SizedBox());
      await t.pumpWidget(
        app(
          StoryHistoryScreen(
            history: _FakeHistory([r]),
            activeOwner: () => owner,
          ),
        ),
      );
      await t.pumpAndSettle();
    }

    await show(record(origin: RecordOrigin.unconfirmed));
    expect(find.textContaining(label), findsOneWidget);
    await show(record());
    expect(find.textContaining(label), findsNothing);
    await show(
      record(origin: RecordOrigin.unconfirmed, state: HistoryState.deleted),
    );
    expect(find.textContaining(label), findsNothing);
  });

  testWidgets('an empty history says so', (t) async {
    await t.pumpWidget(
      app(
        StoryHistoryScreen(history: _FakeHistory([]), activeOwner: () => owner),
      ),
    );
    await t.pumpAndSettle();
    expect(
      find.text('Nothing has been saved from your words yet.'),
      findsOneWidget,
    );
  });

  testWidgets('a deletion only after the yes; the undo takes it back', (
    t,
  ) async {
    final h = _FakeHistory([record()]);
    await t.pumpWidget(
      app(StoryHistoryScreen(history: h, activeOwner: () => owner)),
    );
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('story_history_delete_expense:k1')));
    await t.pumpAndSettle();
    await t.tap(find.text('Cancel'));
    await t.pumpAndSettle();
    expect(h.calls, isEmpty);

    await t.tap(find.byKey(const Key('story_history_delete_expense:k1')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('story_history_delete_yes')));
    await t.pumpAndSettle();
    expect(h.calls, ['delete']);
    expect(h.confirmed, isTrue);
    expect(find.textContaining('Deleted'), findsOneWidget);

    await t.tap(
      find.descendant(of: find.byType(SnackBar), matching: find.text('Undo')),
    );
    await t.pumpAndSettle();
    expect(h.calls, ['delete', 'undo:j-del']);

    // After the snack bar the deleted record keeps its own undo.
    ScaffoldMessenger.of(
      t.element(find.byType(StoryHistoryScreen)),
    ).hideCurrentSnackBar();
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('story_history_undo_expense:k1')));
    await t.pumpAndSettle();
    expect(h.calls, ['delete', 'undo:j-del', 'undo:j-del']);
  });

  testWidgets('the form corrects amount and note', (t) async {
    final h = _FakeHistory([record()]);
    await t.pumpWidget(
      app(StoryHistoryScreen(history: h, activeOwner: () => owner)),
    );
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('story_history_correct_expense:k1')));
    await t.pumpAndSettle();
    await t.enterText(
      find.byKey(const Key('story_history_field_amount')),
      '300',
    );
    await t.enterText(
      find.byKey(const Key('story_history_field_note')),
      'pazar',
    );
    await t.tap(find.byKey(const Key('story_history_save')));
    await t.pumpAndSettle();
    expect(h.calls, ['correct']);
    expect(h.corrected, {'amount': const Money(30000, 'USD'), 'note': 'pazar'});
    expect(find.text('Done'), findsOneWidget);
  });

  testWidgets('a wrong amount writes nothing', (t) async {
    final h = _FakeHistory([record()]);
    await t.pumpWidget(
      app(StoryHistoryScreen(history: h, activeOwner: () => owner)),
    );
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('story_history_correct_expense:k1')));
    await t.pumpAndSettle();
    await t.enterText(find.byKey(const Key('story_history_field_amount')), 'x');
    await t.tap(find.byKey(const Key('story_history_save')));
    await t.pumpAndSettle();
    expect(h.calls, isEmpty);
  });

  testWidgets('a correction in words is shown first, then saved as seen', (
    t,
  ) async {
    final h = _FakeHistory([record()]);
    await t.pumpWidget(
      app(StoryHistoryScreen(history: h, activeOwner: () => owner)),
    );
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('story_history_correct_expense:k1')));
    await t.pumpAndSettle();
    await t.enterText(
      find.byKey(const Key('story_history_words')),
      'tutar 300 dolar',
    );
    await t.tap(find.byKey(const Key('story_history_save')));
    await t.pumpAndSettle();
    expect(h.calls, isEmpty, reason: 'only shown');
    // Another currency is not shown as a bare number of the record's own.
    expect(
      h.fieldsFromWords(
        h.records.single,
        'tutar 300 euro',
        now: DateTime.now(),
      ),
      isEmpty,
    );
    // The second half of a double tap saves nothing unseen.
    await t.tap(find.byKey(const Key('story_history_save')));
    await t.pump();
    expect(h.calls, isEmpty);
    await t.pump(const Duration(seconds: 1));
    final field = t.widget<TextField>(
      find.byKey(const Key('story_history_field_amount')),
    );
    expect(field.controller!.text, '300');
    expect(field.decoration!.helperText, contains('250'));
    await t.tap(find.byKey(const Key('story_history_save')));
    await t.pumpAndSettle();
    expect(h.calls, ['correct']);
    expect(h.corrected, {'amount': const Money(30000, 'USD')});
  });
}
