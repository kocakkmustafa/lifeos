import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/core/storage/hive_service.dart';

/// Manages premium feature gating.
/// Provides a clean API for checking feature access throughout the app.
class PremiumService {
  const PremiumService();

  /// In development mode, all features are unlocked
  static const bool kDevMode = true; // Set to false for production

  /// Check if user has premium access.
  bool get isPremium {
    if (kDevMode) return true;
    final meta = HiveService.readAppMeta() ?? {};
    return meta['isPremium'] as bool? ?? false;
  }

  /// Check if a specific feature is available.
  bool hasAccess(PremiumFeature feature) {
    if (isPremium) return true;
    return _freeFeatures.contains(feature);
  }

  /// Activate premium (called after successful purchase verification).
  Future<void> activatePremium({
    required String transactionId,
    required DateTime expiresAt,
  }) async {
    final meta = HiveService.readAppMeta() ?? {};
    await HiveService.writeAppMeta({
      ...meta,
      'isPremium': true,
      'premiumTransactionId': transactionId,
      'premiumExpiresAt': expiresAt.toIso8601String(),
    });
  }

  /// Deactivate premium (expired or cancelled).
  Future<void> deactivatePremium() async {
    final meta = HiveService.readAppMeta() ?? {};
    await HiveService.writeAppMeta({
      ...meta,
      'isPremium': false,
    });
  }

  /// Check premium expiry.
  bool get isExpired {
    final meta = HiveService.readAppMeta() ?? {};
    final expiresStr = meta['premiumExpiresAt'] as String?;
    if (expiresStr == null) return true;
    final expires = DateTime.tryParse(expiresStr);
    if (expires == null) return true;
    return DateTime.now().isAfter(expires);
  }

  /// Get premium tier description for UI.
  PremiumTier get currentTier {
    if (!isPremium) return PremiumTier.free;
    if (isExpired) return PremiumTier.expired;
    return PremiumTier.premium;
  }
}

/// Features that can be gated behind premium.
enum PremiumFeature {
  aiJournalAnalysis,
  crossDomainInsights,
  advancedAnalytics,
  exportPdf,
  cloudSync,
  unlimitedTrackers,
  healthConnect,
  customThemes,
}

/// Features available in free tier.
const _freeFeatures = {
  PremiumFeature.unlimitedTrackers, // basic tracking is always free
};

enum PremiumTier { free, premium, expired }

final premiumServiceProvider = Provider<PremiumService>((ref) {
  return const PremiumService();
});

final isPremiumProvider = Provider<bool>((ref) {
  return ref.watch(premiumServiceProvider).isPremium;
});
