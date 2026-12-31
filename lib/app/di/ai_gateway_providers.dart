import 'dart:async';
import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/config/supabase_config.dart';
import 'package:lifeos/core/config/ai_config.dart';
import 'package:lifeos/core/privacy/consent_providers.dart';
import 'package:lifeos/core/privacy/health_consent_report.dart';
import 'package:lifeos/core/privacy/start_network_gate.dart';
import 'package:lifeos/domain/consent/ai_task_consent.dart';
import 'package:lifeos/domain/consent/consent.dart';
import 'package:lifeos/core/services/ai_gateway.dart';
import 'package:lifeos/core/services/auth_service.dart';
import 'package:lifeos/core/services/supabase_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/features/brain/brain_providers.dart';

/// Yerel rıza kapısının kararı (LIFE-155): [task] bu hesapta açık mı. Kayıt
/// boşsa, hesap başkasınınsa ya da izin eksikse KAPALI. Sunucu tarafı ayrıca
/// kendi kaydını sorar; bu yalnız ağa HİÇ gitmemenin kapısıdır.
bool aiConsentAllows(
  ConsentSnapshot snapshot,
  AiTextTask task,
  String accountId,
) => aiTaskAvailability(snapshot, task.wire, accountId: accountId).available;

/// L2-173: whether an AI request of [accountId] has to wait. Only where the AI
/// may get health data at all (R6), and only until the server has the health
/// consent given here; asking sends the record again at once.
bool aiHealthReportWaits(Ref ref, String accountId) {
  final store = ref.read(consentStoreProvider);
  if (!store.read().isGranted(ConsentPurpose.aiHealth, accountId: accountId) ||
      !HealthConsentReport.waits(accountId, store: store)) {
    return false;
  }
  unawaited(ref.read(consentServiceProvider).sendDecisions());
  return true;
}

final aiGatewayClientProvider = Provider<AiGatewayClient>((ref) {
  final client = StartGatedHttpClient.failing();
  ref.onDispose(client.close);
  final url = Uri.tryParse(SupabaseConfig.supabaseUrl);
  return AiGatewayClient(
    enabled: AiConfig.gatewayEnabled && SupabaseConfig.isConfigured,
    endpoint: (url != null && url.scheme == 'https')
        ? url.replace(
            path: '/functions/v1/ai-gateway',
            query: null,
            fragment: null,
          )
        : Uri.https('gateway-disabled.invalid', '/'),
    publishableKey: SupabaseConfig.supabaseAnonKey,
    client: client,
    session: () {
      final current = SupabaseService.clientOrNull?.auth.currentSession;
      if (current == null ||
          current.expiresAt == null ||
          current.expiresAt! <= DateTime.now().millisecondsSinceEpoch ~/ 1000) {
        return null;
      }
      try {
        // Used to bind local consent; the server independently verifies the JWT.
        final claims = jsonDecode(
          utf8.decode(
            base64Url.decode(
              base64Url.normalize(current.accessToken.split('.')[1]),
            ),
          ),
        );
        final id = claims['session_id'];
        if (id is! String || id.isEmpty) return null;
        return AiGatewaySession(current.user.id, id, current.accessToken);
      } catch (_) {
        return null;
      }
    },
    epoch: () => ref.read(brainSessionProvider),
    isWiping: () =>
        BackupLifecycle.isWiping || !ref.read(brainSessionProvider).isCurrent,
    // Yerel rıza kapısı (LIFE-155): her çağrıda güncel kayıt okunur.
    consentAllows: (task, accountId) =>
        aiConsentAllows(ref.read(consentSnapshotProvider), task, accountId),
    healthReportWaits: (accountId) => aiHealthReportWaits(ref, accountId),
  );
});

/// Whether online AI may be offered right now: the build has the gateway,
/// the user is signed in, and the server reports a configured provider
/// ([AiGatewayClient.checkAvailable], metadata only). Re-checked when the
/// signed-in user changes. Rule 2026-10-23: until the provider key
/// exists server side, AI entry points and AI promises stay hidden; once it
/// exists they appear without a new build (trial/subscriber rule is server
/// side).
final aiAvailableProvider = FutureProvider<bool>((ref) async {
  final client = ref.watch(aiGatewayClientProvider);
  ref.watch(authUserProvider.select((user) => user.asData?.value?.id));
  return client.checkAvailable();
});

/// Synchronous view for widgets: unknown (loading/error) counts as hidden.
bool watchAiAvailable(WidgetRef ref) =>
    ref.watch(aiAvailableProvider).asData?.value ?? false;
