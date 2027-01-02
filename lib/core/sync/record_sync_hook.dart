/// L2-132: where a run of the encrypted sync hands over to the records. Off
/// ([RecordSyncSwitch]) nothing is opened, read or asked.
library;

import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:supabase_flutter/supabase_flutter.dart' show SupabaseClient;

import 'package:lifeos/core/crypto/sync_key_service.dart';
import 'package:lifeos/core/services/owner_refs.dart';
import 'package:lifeos/core/sync/encrypted_sync_repository.dart';
import 'package:lifeos/core/sync/encrypted_sync_sender.dart';
import 'package:lifeos/core/sync/record_sync_engine.dart';
import 'package:lifeos/core/sync/record_sync_server.dart';
import 'package:lifeos/core/sync/record_sync_switch.dart';
import 'package:lifeos/core/sync/service_pause.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/sync/sync_error_code.dart';
import 'package:lifeos/core/sync/sync_record_format.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/single_store_rows.dart';

export 'package:lifeos/core/sync/record_sync_engine.dart' show RecordSyncResult;

abstract final class RecordSyncHook {
  /// The database of the app (`lib/app/di/write_gate_runtime.dart`).
  static AppDatabase Function()? database;

  /// The clock of the phone, for a test with two that disagree.
  @visibleForTesting
  static int Function()? debugNowMs;

  /// The forms of [owner] that take part: of a released family once its
  /// screens read the records, and the tasks, which always were records.
  static Future<Set<String>> formsOf(AppDatabase db, String owner) async => {
    ...RecordSyncSwitch.alwaysRecords,
    for (final family in RecordSyncSwitch.families)
      if (await SingleStoreMarks.isOn(db, owner, family)) ...family.forms,
  };

  /// A fault of the records comes back as its code: the trackers of the run
  /// are done by then and stay so. What ends the whole run is thrown.
  static Future<RecordSyncResult> run(
    SupabaseClient client,
    EncryptedSyncSender of,
  ) async {
    final open = database;
    if (!RecordSyncSwitch.isOn || open == null) {
      return const RecordSyncResult();
    }
    final owner = FinanceOwnerRefs.forScope(of.userId);
    try {
      final db = open();
      return await RecordSyncEngine(
        db: db,
        owner: owner,
        phone: of.deviceId,
        forms: await formsOf(db, owner),
        server: RecordSyncServer(
          client: client,
          userId: of.userId,
          checkCurrent: of.checkCurrent,
          keyResolver: (owner, version) => of.runLocal(
            () => SyncKeyService.getReadKeyForVersion(owner, version),
          ),
        ),
        key: of.key,
        keyVersion: of.keyVersion,
        local: of.runLocal,
        manual: of.manual,
        nowMs: debugNowMs,
      ).run();
    } on Exception catch (error) {
      of.checkCurrent();
      if (error is BackupOperationCancelled ||
          isServicePausedError(error) ||
          error is EncryptedSyncPageException &&
              error.refusal == SyncRefusal.notYours) {
        rethrow;
      }
      return RecordSyncResult(errorCode: classifySyncError(error));
    }
  }
}
