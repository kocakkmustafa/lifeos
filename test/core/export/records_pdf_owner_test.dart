// L2-049: the PDF holds only the records of the person who asks for it.
// Two accounts and the unclaimed area on one device; the PDF of A is built
// from the real readable export and holds no row of B and none unclaimed.
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/export/full_export_service.dart';
import 'package:lifeos/core/export/records_pdf_service.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/features/finance/domain/finance_owner_scope.dart';

void main() {
  late Directory tmp;
  late AppDatabase db;

  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('records_pdf_owner');
    Hive.init(tmp.path);
    db = AppDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() async {
    ScopeService.setCurrentUserId(null);
    await db.close();
    await Hive.close();
    await tmp.delete(recursive: true);
  });

  String refOf(String? user) {
    ScopeService.setCurrentUserId(user);
    return FinanceOwnerRefs.forScope(ScopeService.currentScope());
  }

  Future<void> record(String id, String owner, String text) =>
      db.customStatement(
        'INSERT INTO records (id, owner_ref, source_ref, kind, kind_version, '
        'occurred_at, recorded_at, local_day, utc_offset_minutes, source, '
        "payload) VALUES (?, ?, ?, 'note', 1, 1766400000000, 1766400000000, "
        "'2026-12-21', 180, 'test', ?)",
        [id, owner, 'new/$id', '{"text":"$text"}'],
      );

  Future<void> hold(String id, String owner, String text) => db.customStatement(
    'INSERT INTO legacy_holds (id, owner_ref, source_ref, legacy_store, '
    "legacy_name, reason, payload, held_at) VALUES (?, ?, ?, 'hive', "
    "'old_box', 'no target', ?, 1766400000000)",
    [id, owner, 'hive/old_box/$id', '{"text":"$text"}'],
  );

  test(
    'the PDF of A holds A only; B and unclaimed rows are not in it',
    () async {
      final refB = refOf('user-B');
      final refA = refOf('user-A');
      await record('a1', refA, 'mine-A');
      await record('b1', refB, 'theirs-B');
      await record('g1', '', 'unclaimed-G');
      await hold('ha', refA, 'held-A');
      await hold('hb', refB, 'held-B');

      final zip = await FullExportService(
        databases: {'app_database': db},
        appVersion: 'test',
      ).buildZip();
      final content = const RecordsPdfService().read(zip);
      final text = content.allText.join('\n');

      expect(text, contains('mine-A'));
      expect(text, contains('held-A'));
      for (final other in ['theirs-B', 'unclaimed-G', 'held-B', refA, refB]) {
        expect(text, isNot(contains(other)), reason: other);
      }
      final kinds = {for (final k in content.kinds) k.kind: k.entries.length};
      expect(kinds['records'], 1);
      expect(kinds['legacy_holds'], 1);
      // Every file of the export has its kind in the PDF, empty ones too.
      expect(
        kinds.keys.toSet(),
        containsAll(FullExportService.userBoxes.toSet()),
      );
    },
  );
}
