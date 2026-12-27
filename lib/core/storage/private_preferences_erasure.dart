import 'package:shared_preferences/shared_preferences.dart';

import 'package:lifeos/core/integrity/failure_journal.dart';
import 'package:lifeos/core/privacy/usage_counting.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/data/search/meaning_forget_debts.dart';

/// Legacy app-owned plaintext namespaces, and the days of the first month
/// (L2-220a). Current private stores are Hive and
/// secure storage; an unmigrated preference must not survive and migrate back.
abstract final class PrivatePreferencesErasure {
  static bool _privateLegacyKey(String key) =>
      key == 'user.persona' ||
      key == UsageStateStore.key ||
      key.startsWith('user.persona.') ||
      key.startsWith('gratitude_') ||
      key.startsWith('integrity_') ||
      key == 'supabase.auth.token' ||
      key == 'supabase.auth.token-code-verifier' ||
      (key.startsWith('sb-') && key.endsWith('-auth-token'));

  static Future<void> wipe({bool fullDevice = false}) async {
    if (!BackupLifecycle.isWiping) {
      throw StateError('Preference erasure requires an active wipe');
    }
    final prefs = await SharedPreferences.getInstance();
    bool selected(String key) =>
        key != FailureJournal.wipeStatePreferenceKey &&
        // L2-190: a deletion the outside meaning service still owes.
        key != MeaningForgetDebts.preferenceKey &&
        (fullDevice || _privateLegacyKey(key));
    for (final key in prefs.getKeys().where(selected).toList()) {
      if (!await prefs.remove(key)) {
        throw StateError('Private preference erasure was not confirmed');
      }
    }
    await prefs.reload();
    if (prefs.getKeys().any(selected)) {
      throw StateError('Private preference erasure readback failed');
    }
  }
}
