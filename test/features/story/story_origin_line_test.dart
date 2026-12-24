// L2-063 — the original sentence at the record: shown for a story-written
// record (with its words emphasised), nothing for another owner or a record
// without an origin; the expense detail screen carries it.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/application/story/story_history.dart';
import 'package:lifeos/domain/story/story_origin.dart';
import 'package:lifeos/features/finance/domain/finance_story_expense.dart';
import 'package:lifeos/features/finance/finance_transactions_screen.dart';
import 'package:lifeos/features/story/story_origin_line.dart';
import 'package:lifeos/l10n/app_localizations.dart';

import '../ui05/finans_a_harness.dart';

const _story = 'dün markette 85 lira harcadım';

StoryOriginRef _ref(String record) => StoryOriginRef(
  inputId: 'in-1',
  itemId: 'in-1:0:0',
  kindId: 'expense',
  origin: RecordOrigin.said,
  story: _story,
  start: 13,
  end: 20,
  recordId: record,
);

class _Index implements StoryHistoryIndex {
  _Index(this.byOwner);
  final Map<String, Map<String, StoryOriginRef>> byOwner;
  @override
  Future<Map<String, StoryOriginRef>> entriesOf(String ownerRef) async =>
      byOwner[ownerRef] ?? const {};
}

void main() {
  tearDown(() => StoryHistoryIndexes.current = null);

  Widget host(
    String? record, {
    String owner = 'acct:a',
    Locale locale = const Locale('en'),
  }) => MaterialApp(
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(
      body: StoryOriginLine(recordId: record, ownerRefNow: () => owner),
    ),
  );

  void bind() => StoryHistoryIndexes.current = _Index({
    'acct:a': {'j-1': _ref('expense:k1')},
  });

  testWidgets('a story-written record shows the sentence, words emphasised', (
    t,
  ) async {
    bind();
    await t.pumpWidget(host('expense:k1'));
    await t.pumpAndSettle();
    expect(find.byKey(const ValueKey('story-origin-line')), findsOneWidget);
    expect(find.textContaining(_story, findRichText: true), findsOneWidget);
    final rich = t
        .widgetList<RichText>(
          find.descendant(
            of: find.byKey(const ValueKey('story-origin-line')),
            matching: find.byType(RichText),
          ),
        )
        .firstWhere((w) => w.text.toPlainText() == _story);
    final bold = <String>[];
    rich.text.visitChildren((s) {
      if (s is TextSpan && s.style?.fontWeight == FontWeight.w700) {
        bold.add(s.text!);
      }
      return true;
    });
    expect(bold, ['85 lira']);
    expect(find.text('From your words'), findsOneWidget);
    expect(find.text('In your words'), findsOneWidget);
  });

  testWidgets('the title follows the app language', (t) async {
    bind();
    await t.pumpWidget(host('expense:k1', locale: const Locale('tr')));
    await t.pumpAndSettle();
    expect(find.text('Senin sözlerinden'), findsOneWidget);
    expect(find.text('From your words'), findsNothing);
  });

  testWidgets('another owner sees nothing', (t) async {
    bind();
    await t.pumpWidget(host('expense:k1', owner: 'acct:b'));
    await t.pumpAndSettle();
    expect(find.byKey(const ValueKey('story-origin-line')), findsNothing);
  });

  testWidgets('a record without an origin, or none bound, shows nothing', (
    t,
  ) async {
    bind();
    await t.pumpWidget(host('expense:other'));
    await t.pumpAndSettle();
    expect(find.byKey(const ValueKey('story-origin-line')), findsNothing);
    StoryHistoryIndexes.current = null;
    await t.pumpWidget(host('expense:k1'));
    await t.pumpAndSettle();
    expect(find.byKey(const ValueKey('story-origin-line')), findsNothing);
  });

  test('the movement id maps to the record id the origin keeps', () {
    expect(storyRecordIdOfTx('stx-2026-12-23:k:1:2'), 'expense:k:1:2');
    expect(storyRecordIdOfTx('tx-1'), isNull);
  });

  testWidgets('the expense detail screen shows it for its own story record', (
    t,
  ) async {
    StoryHistoryIndexes.current = _Index({
      'guest': {'j-1': _ref('expense:k1')},
    });
    await pumpFinansA(
      t,
      FinanceTransactionDetailScreen(
        tx: finTx('stx-2026-12-23:k1', 'expense', 85),
      ),
    );
    await t.pumpAndSettle();
    expect(find.byKey(const ValueKey('story-origin-line')), findsOneWidget);
  });

  testWidgets('the expense detail screen of a plain record shows none', (
    t,
  ) async {
    StoryHistoryIndexes.current = _Index({
      'guest': {'j-1': _ref('expense:k1')},
    });
    await pumpFinansA(
      t,
      FinanceTransactionDetailScreen(tx: finTx('tx-1', 'expense', 85)),
    );
    await t.pumpAndSettle();
    expect(find.byKey(const ValueKey('story-origin-line')), findsNothing);
  });
}
