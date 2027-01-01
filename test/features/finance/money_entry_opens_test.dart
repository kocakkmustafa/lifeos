// L2-080 — an expense or income in Transactions opens: corrected, deleted
// after a yes, and the change taken back, by taps on the real screens.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/data/database/app_database.dart'
    show FinanceTransactionData;
import 'package:lifeos/domain/capture/saved_record_change.dart';
import 'package:lifeos/features/finance/finance_transactions_screen.dart';
import 'package:lifeos/features/today/domain/quick_capture_providers.dart';
import 'package:lifeos/features/today/domain/saved_money_change.dart';
import 'package:lifeos/l10n/app_localizations_tr.dart';

import '../ui05/finans_a_harness.dart';

class _Change implements SavedMoneyChange {
  final asked = <String>[];

  RecordChangeAnswer _answer(String what) {
    asked.add(what);
    return RecordChangeAnswer(
      RecordChange.done,
      undo: () async {
        asked.add('undo');
        return RecordChange.done;
      },
    );
  }

  @override
  Future<RecordChangeAnswer> correct(
    String id,
    double amount, {
    double? shown,
  }) async => _answer('correct $id $amount');
  @override
  Future<RecordChangeAnswer> delete(String id, {double? shown}) async =>
      _answer('delete $id');
  @override
  Future<void> finishPending() async {}
}

void main() {
  final tr = AppLocalizationsTr();
  late _Change change;

  /// The list, then a tap on the movement of [amount].
  Future<void> open(
    WidgetTester t, {
    double width = 390,
    double scale = 1,
    FinanceTransactionData? tx,
  }) {
    change = _Change();
    return pumpFinansA(
      t,
      ProviderScope(
        overrides: [savedMoneyChangeProvider.overrideWithValue(change)],
        child: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => UncontrolledProviderScope(
                      container: ProviderScope.containerOf(context),
                      child: FinanceTransactionDetailScreen(
                        tx: tx ?? sampleTxs.first,
                      ),
                    ),
                  ),
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
      width: width,
      scale: scale,
    ).then((_) async {
      await t.tap(find.text('open'));
      await t.pumpAndSettle();
    });
  }

  Future<void> press(WidgetTester t, String key) async {
    await t.ensureVisible(find.byKey(Key(key)));
    await t.pumpAndSettle();
    await t.tap(find.byKey(Key(key)));
    await t.pumpAndSettle();
  }

  testWidgets('a new amount corrects it, the page closes, undo stays', (
    t,
  ) async {
    await open(t);
    await press(t, 'saved_record_correct');
    await t.enterText(find.byKey(const Key('saved_record_value')), '650');
    await press(t, 'saved_record_save');
    expect(change.asked, ['correct a 650.0']);
    expect(find.byType(FinanceTransactionDetailScreen), findsNothing);
    await t.tap(find.text(tr.stripUndo));
    await t.pumpAndSettle();
    expect(change.asked.last, 'undo');
    expect(find.text(tr.stripUndone), findsOneWidget);
  });

  testWidgets('deleted only after a yes', (t) async {
    await open(t);
    await press(t, 'saved_record_delete');
    await t.tap(find.text(tr.cancel));
    await t.pumpAndSettle();
    expect(change.asked, isEmpty);
    expect(find.byType(FinanceTransactionDetailScreen), findsOneWidget);
    await press(t, 'saved_record_delete');
    await press(t, 'saved_record_delete_yes');
    expect(change.asked, ['delete a']);
    expect(find.byType(FinanceTransactionDetailScreen), findsNothing);
  });

  testWidgets('a movement of a story is one too while the story is off', (
    t,
  ) async {
    await open(t, tx: finTx('stx-2026-11-18:k', 'expense', 85));
    expect(find.byKey(const Key('story_history_open')), findsNothing);
    await press(t, 'saved_record_delete');
    await press(t, 'saved_record_delete_yes');
    expect(change.asked, ['delete stx-2026-11-18:k']);
  });

  testWidgets('an imported row is only deleted', (t) async {
    for (final id in ['imp-x-1', 'imr-x-1']) {
      await open(t, tx: finTx(id, 'expense', 85));
      expect(find.byType(FinanceTransactionDetailScreen), findsOneWidget);
      expect(find.byKey(const Key('saved_record_correct')), findsNothing);
      await press(t, 'saved_record_delete');
      await press(t, 'saved_record_delete_yes');
      expect(change.asked, ['delete $id']);
      expect(find.byType(FinanceTransactionDetailScreen), findsNothing);
      await t.tap(find.text(tr.stripUndo));
      await t.pumpAndSettle();
      expect(change.asked.last, 'undo');
    }
  });

  testWidgets('small phone, large letters: nothing overflows', (t) async {
    await open(t, width: 320, scale: 2);
    expect(t.takeException(), isNull);
    await press(t, 'saved_record_correct');
    expect(t.takeException(), isNull);
  });
}
