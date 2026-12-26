import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:lifeos/core/privacy/start_network_gate.dart';
import 'package:lifeos/core/privacy/usage_counting.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';

/// [UsageMarkPort]: `usage_mark` with the account's own session. The server
/// keeps the mark only while the account's consent to counting is on.
class SupabaseUsageMarks implements UsageMarkPort {
  const SupabaseUsageMarks(this.client);
  final SupabaseClient? Function() client;

  @override
  Future<UsageAnswer> send(
    String account,
    UsageMark mark,
    DateTime week,
  ) async {
    final c = client();
    final user = c?.auth.currentUser;
    if (c == null ||
        user == null ||
        user.isAnonymous ||
        user.id != account ||
        BackupLifecycle.isWiping ||
        !StartNetworkGate.isOpen) {
      throw UsageNotSent('no_session');
    }
    final Object? answer;
    try {
      answer = await c
          .rpc<Object?>(
            'usage_mark',
            params: {
              'p_account': account,
              'p_event': mark.wire,
              'p_cohort_week': UsageCounting.wireDay(week),
            },
          )
          .timeout(const Duration(seconds: 15));
    } on PostgrestException catch (e) {
      // The server will never take this mark. Every other error (session,
      // account, network) is tried again at the next opening.
      if (e.message == 'invalid_mark') return UsageAnswer.refused;
      rethrow;
    }
    return switch (answer) {
      'counted' => UsageAnswer.counted,
      'already' => UsageAnswer.already,
      'consent_required' => UsageAnswer.consentRequired,
      'too_early' => UsageAnswer.tooEarly,
      _ => UsageAnswer.refused,
    };
  }
}
