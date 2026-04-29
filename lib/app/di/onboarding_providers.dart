import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/data/repositories/onboarding_repository.dart';
import 'package:lifeos/application/services/onboarding_service.dart';
import 'package:lifeos/app/di/repository_providers.dart';

final onboardingRepositoryProvider = Provider<OnboardingRepository>((ref) {
  return OnboardingRepository(ref.watch(appDatabaseProvider));
});

/// OnboardingService wired from composition root. Presentation uses this.
final onboardingServiceProvider = Provider<OnboardingService>((ref) {
  return OnboardingService(
    ref.watch(coreWriteRepositoryProvider),
    ref.watch(healthWriteRepositoryProvider),
    ref.watch(educationWriteRepositoryProvider),
    ref.watch(financeWriteRepositoryProvider),
    ref.watch(lifeWriteRepositoryProvider),
    ref.watch(crossModuleWriteRepositoryProvider),
  );
});
