import 'package:flutter/material.dart';

import 'package:lifeos/core/services/subscription_service.dart';
import 'package:lifeos/features/paywall/paywall_screen.dart';

/// Backwards-compatible entrypoint kept for callers that still trigger the
/// "old" upgrade prompt. Forwards to the new full-screen paywall and routes
/// the user through the StoreKit / Play Billing flow.
///
/// Tier entitlement is owned solely by [PremiumService] (free / plus / pro);
/// per-feature gating is done at the action with `hasAccess(...)`. There is no
/// domain-level lock — all five life domains are free, matching the paywall.
Future<void> showPaywallSheet(
  BuildContext context, {
  required String domain,
  SubscriptionTier highlight = SubscriptionTier.pro,
}) async {
  await showPaywall(
    context,
    highlight: highlight,
    contextLabel: domain,
  );
}
