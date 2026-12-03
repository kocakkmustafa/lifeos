import 'package:flutter_riverpod/misc.dart';
import 'package:lifeos/core/privacy/consent_providers.dart';
import 'package:lifeos/domain/consent/consent.dart';
import 'package:lifeos/features/health/integrations/consent_gated_health_service.dart';
import 'package:lifeos/features/health/integrations/health_sync_provider.dart';
import 'package:lifeos/features/health/integrations/health_platform_service_impl.dart';

/// Provider overrides for health platform integration.
/// This is the ONLY place where HealthPlatformServiceImpl is referenced,
/// keeping the composition root clean (lib/app/di).
///
/// LIFE-155: gerçek platform servisi R2 (sağlık verisi rızası) kapısıyla
/// sarılır; izin yokken platforma hiçbir çağrı gitmez
/// ([ConsentGatedHealthPlatformService]).
final healthIntegrationOverrides = <Override>[
  healthPlatformServiceProvider.overrideWith(
    (ref) => ConsentGatedHealthPlatformService(
      HealthPlatformServiceImpl(),
      consented: () => ref
          .read(consentSnapshotProvider)
          .isGranted(
            ConsentPurpose.health,
            accountId: ref.read(consentAccountIdProvider),
          ),
    ),
  ),
];
