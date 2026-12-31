// L2-173 — a correction refused for the missing consent: the question has
// told the person why, and that note is not replaced by a general one.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/capture/saved_record_change.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/widgets/saved_record_actions.dart';

void main() {
  for (final told in [true, false]) {
    testWidgets(told ? 'told already: no second note' : 'else: a note', (
      t,
    ) async {
      late BuildContext at;
      await t.pumpWidget(
        MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Builder(
              builder: (c) {
                at = c;
                return const SizedBox();
              },
            ),
          ),
        ),
      );
      final l = AppLocalizations.of(at)!;
      final done = changeSavedRecord(
        at,
        SavedRecordActions(
          title: 'x',
          delete: () async => told
              ? const RecordChangeAnswer.refused()
              : const RecordChangeAnswer.notDone(),
        ),
        SavedRecordChoice.delete,
      );
      await t.pumpAndSettle();
      await t.tap(find.byKey(const Key('saved_record_delete_yes')));
      await t.pumpAndSettle();
      expect(await done, isFalse);
      expect(
        find.text(l.storyHistoryNotDone),
        told ? findsNothing : findsOneWidget,
      );
    });
  }
}
