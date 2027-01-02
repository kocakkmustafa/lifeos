import 'package:flutter/foundation.dart' show visibleForTesting;

import 'package:lifeos/core/config/runtime_flags.dart';
import 'package:lifeos/domain/registry/record_forms.dart';

/// L2-132: whether the rows of the record store travel, and which of them.
abstract final class RecordSyncSwitch {
  @visibleForTesting
  static bool? debugOverride;

  /// Off in every build. It counts only in a build with the sync, and runs
  /// only inside a run of the encrypted sync.
  static bool get isOn =>
      debugOverride ?? (kCloudSyncAvailable && kRecordSyncAvailable);

  /// Forms of the released families. Each needs its two-phone test
  /// (`record_sync_kinds_test.dart`) before it stands here; a form that is
  /// missing stays on the phone.
  static const Set<SingleStoreFamily> families = {
    SingleStoreFamily.moneyPlans,
    SingleStoreFamily.recurringPayments,
    SingleStoreFamily.holdings,
    SingleStoreFamily.things,
    SingleStoreFamily.lifePlans,
  };

  /// The forms whose screens can show a record with an open choice.
  static Set<String> get formsWithChoices => {
    ...alwaysRecords,
    for (final f in families) ...f.forms,
  };

  /// Tasks are records from the start and have no family.
  static const Set<String> alwaysRecords = {'task'};
}
