import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:lifeos/core/privacy/consent_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';

/// [ConsentDecisions]: hesabın kendi oturumuyla `consent_record` çağrısı.
class SupabaseConsentDecisions implements ConsentDecisions {
  const SupabaseConsentDecisions(this.client);
  final SupabaseClient? Function() client;

  @override
  Future<void> record(
    List<Map<String, Object>> decisions, {
    required String account,
  }) async {
    final c = client();
    final user = c?.auth.currentUser;
    if (c == null ||
        user == null ||
        user.isAnonymous ||
        user.id != account ||
        BackupLifecycle.isWiping) {
      throw const ConsentRemoteFailure('no_session');
    }
    // Oturum tam bu arada değişirse sunucu reddeder: `p_account` ≠ oturum.
    await c
        .rpc<void>(
          'consent_record',
          params: {'p_account': account, 'p_decisions': decisions},
        )
        .timeout(const Duration(seconds: 15));
  }
}
