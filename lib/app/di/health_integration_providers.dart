import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/features/health/integrations/health_sync_provider.dart';
import 'package:lifeos/features/health/integrations/health_platform_service_impl.dart';

/// Provider overrides for health platform integration.
/// This is the ONLY place where HealthPlatformServiceImpl is referenced,
/// keeping the composition root clean (lib/app/di).
final healthIntegrationOverrides = <Override>[
  healthPlatformServiceProvider.overrideWithValue(HealthPlatformServiceImpl()),
];
