import 'package:flutter_riverpod/misc.dart';

import 'package:lifeos/app/di/ai_gateway_providers.dart';
import 'package:lifeos/app/di/mcp_providers.dart';
import 'package:lifeos/core/privacy/ai_gateway_consent_remote.dart';
import 'package:lifeos/core/privacy/consent_providers.dart';
import 'package:lifeos/core/privacy/consent_service.dart';
import 'package:lifeos/core/privacy/supabase_consent_decisions.dart';
import 'package:lifeos/core/services/supabase_service.dart';
import 'package:lifeos/features/health/integrations/health_sync_provider.dart';
import 'package:lifeos/features/settings/domain/mcp_connect_service.dart';

/// İzin altyapısının uygulama bağlantısı (LIFE-155): sunucu rıza kaydı ve
/// izin sonuçları (sağlık eşitlemesini kes, dış erişim belirteçlerini iptal
/// et). Çekirdek yalnız arayüzleri tanır; gerçekleştirmeler yalnız burada
/// takılır (`lib/main.dart` geçersiz kılma listesine eklenir).
final consentOverrides = <Override>[
  consentRemoteOverride,
  consentDecisionsOverride,
  consentEffectsOverride,
  // L2-167: the server side of external access (off with the release switch).
  mcpRemoteOverride(),
];

/// Sunucu rıza kaydı: `ai-gateway` PUT / DELETE.
final consentRemoteOverride = consentRemoteProvider.overrideWith(
  (ref) => AiGatewayConsentRemote(ref.watch(aiGatewayClientProvider)),
);

/// Her kararın sürümü ve zamanı, hesabı olan kişi için sunucuda (L4).
final consentDecisionsOverride = consentDecisionsProvider.overrideWith(
  (ref) => SupabaseConsentDecisions(() => SupabaseService.clientOrNull),
);

/// İzin sonuçları: sağlık bağlantısını kes, açık MCP belirteçlerini iptal et.
/// Ayrı dışa açıktır: testler sunucu ucunu değiştirip sonuçları gerçek
/// sağlayıcılarla sınar.
final consentEffectsOverride = consentEffectsProvider.overrideWith(
  (ref) => CoreConsentEffects(
    onHealthWithdrawn: () => ref.read(healthSyncProvider.notifier).disconnect(),
    onExternalWithdrawn: () async {
      await ref.read(mcpConnectServiceProvider).revokeAll();
      ref.invalidate(mcpTokensProvider);
    },
  ),
);
