import 'package:shared_preferences/shared_preferences.dart';

import 'package:lifeos/core/integrity/failure_journal.dart';
import 'package:lifeos/core/privacy/usage_counting.dart';
import 'package:lifeos/core/services/notice_store.dart';
import 'package:lifeos/core/storage/age_lock.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/storage/hive_service.dart';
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
    await _remove(
      (key) =>
          key != FailureJournal.wipeStatePreferenceKey &&
          // L2-190: a deletion the outside meaning service still owes.
          key != MeaningForgetDebts.preferenceKey &&
          // The age lock outlives an account deletion.
          key != AgeLock.preferenceKey &&
          (fullDevice || _privateLegacyKey(key)),
    );
  }

  /// L2-225: choices that describe the guest and name no owner: the old
  /// persona, the pauses of the streak, what memory may learn and share, which
  /// reminders came.
  /// Language, look, start screen, notices and the app lock belong to the
  /// phone and stay.
  static bool _personKey(String key) =>
      key == 'user.persona' ||
      key.startsWith('user.persona.') ||
      key.startsWith('streak.paused') ||
      key == 'memory.learning' ||
      key.startsWith('memory.sensitive.') ||
      key == 'brain.storyShareFrom' ||
      // What was announced and pressed; the switch itself is the phone's.
      (key.startsWith('notice.') && key != NoticeStore.offKey);

  /// The same in the encrypted settings box: persona, mentor and the link to
  /// the phone's health data, which would read that data in again.
  static const _personSettings = [
    'user.persona',
    'user.persona.dashboards',
    'user.persona.selectedAt',
    'mentor_persona_id',
    'health_connected',
  ];

  /// Only while nobody else has records here: these keys name no owner.
  static Future<void> wipeGuest() async {
    if (!BackupLifecycle.isWiping) {
      throw StateError('Preference erasure requires an active wipe');
    }
    await _remove(_personKey);
    if (!HiveService.isSecureSettingsOpen) return;
    for (final key in _personSettings) {
      await HiveService.deleteSecureSetting(key);
      if (HiveService.readSecureSetting(key) != null) {
        throw StateError('Private settings erasure readback failed');
      }
    }
  }

  static Future<void> _remove(bool Function(String key) selected) async {
    final prefs = await SharedPreferences.getInstance();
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
