// L2-049: every kind the readable export writes has a place in the PDF.
// A new table or box turns this red until it stands in recordsPdfKinds;
// until then the PDF still prints its records under "Other records".
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/export/full_export_service.dart';
import 'package:lifeos/core/export/records_pdf_kinds.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/features/brain/data/brain_database.dart';

void main() {
  test('every exported table and box has a group, and no group line is '
      'stale', () async {
    final app = AppDatabase.forTesting(NativeDatabase.memory());
    final brain = BrainDatabase(NativeDatabase.memory());
    addTearDown(app.close);
    addTearDown(brain.close);
    final service = FullExportService(
      databases: {'app_database': app, 'brain_database': brain},
      appVersion: 'test',
    );
    final exported = {
      for (final t in service.plannedTables()) t.table,
      ...FullExportService.userBoxes,
    };

    final missing = exported.where((k) => !recordsPdfKinds.containsKey(k));
    expect(missing, isEmpty, reason: 'place these kinds in recordsPdfKinds');

    final stale = recordsPdfKinds.keys.where((k) => !exported.contains(k));
    expect(stale, isEmpty, reason: 'these kinds are not exported any more');

    expect(recordsPdfKinds.values, isNot(contains(RecordsPdfGroup.unmapped)));
  });

  test('a kind without a line falls into unmapped', () {
    expect(recordsPdfGroupOf('a_table_of_tomorrow'), RecordsPdfGroup.unmapped);
    expect(recordsPdfGroupOf('finance_transactions'), RecordsPdfGroup.finance);
  });

  test('nothing excluded from the export is given a place', () {
    for (final k in [
      ...FullExportService.excludedTables.keys,
      ...FullExportService.excludedBoxes.keys,
    ]) {
      expect(recordsPdfKinds.containsKey(k), isFalse, reason: k);
    }
  });
}
