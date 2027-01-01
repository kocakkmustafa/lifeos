import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/services/app_refresh.dart';
import 'package:lifeos/core/services/premium_service.dart';
import 'package:lifeos/core/services/purchase_verification.dart';
import 'package:lifeos/core/services/subscription_service.dart';
import 'package:lifeos/features/paywall/restore_refusal_text.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/tokens.dart';
import 'package:lifeos/shared/widgets/staying_snack_bar.dart';

/// Tells a paying user that their purchase was never attributed to their
/// account, and offers to repair it.
///
/// LIFEOS-P0-05, the independent review's finding (a): `isEntitlementVerified`
/// had ZERO production consumers, so a verified and an unverified entitlement
/// granted byte-identical access and the field asserted an invariant the app
/// did not keep. This widget is that consumer.
///
/// It never gates anything. The decision (2026-08-20) was a prompt
/// rather than a downgrade: every premium gate in this app is client-side, so
/// revoking an unconfirmed grant buys almost nothing against someone able to
/// patch the binary, while reliably taking access from people who paid.
///
/// Who actually sees this: buyers whose purchase carried no store account
/// token — the population `v_unattributed_purchases` counts server-side. Their
/// `subscriptions` row has a NULL user_id, so `reconcileFromServer` filtering
/// on user_id can never reach it, and they would lose it on a reinstall.
/// Retrying finds a row already verified for this account, or asks the server
/// to bind the unattributed purchase to it once (L2-181). It never moves a
/// purchase that belongs to another account; the refusal is told instead.
class EntitlementRepairBanner extends ConsumerStatefulWidget {
  const EntitlementRepairBanner({super.key});

  @override
  ConsumerState<EntitlementRepairBanner> createState() =>
      _EntitlementRepairBannerState();
}

class _EntitlementRepairBannerState
    extends ConsumerState<EntitlementRepairBanner> {
  bool _busy = false;

  // Refusals of the restore this banner started. While it runs they are
  // collected and the most useful one is told at the end, if it still matters.
  bool _asked = false;
  int _restore = 0;
  bool _collecting = false;
  RestoreRefusal? _refusal;
  StreamSubscription<RestoreRefusal>? _refusals;

  @override
  void initState() {
    super.initState();
    _refusals = ref.read(restoreRefusalsProvider).stream.listen((refusal) {
      if (!mounted || !_asked) return;
      // Another screen has started its own restore since and tells that one.
      if (ref.read(restoreRefusalsProvider).restores != _restore) {
        _asked = false;
        return;
      }
      if (_refusal == null || refusal.index > _refusal!.index) {
        _refusal = refusal;
      }
      if (!_collecting) _tell();
    });
  }

  void _tell() {
    final refusal = _refusal;
    if (refusal == null) return;
    _asked = false;
    _refusal = null;
    // Repaired by another purchase of the same restore: nothing to explain.
    if (!ref.read(premiumServiceProvider).needsEntitlementRepair) {
      ScaffoldMessenger.of(context).settle(Matter.purchase);
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      stayingSnackBar(
        restoreRefusalText(AppLocalizations.of(context)!, refusal),
        matter: Matter.purchase,
      ),
    );
  }

  @override
  void dispose() {
    unawaited(_refusals?.cancel());
    super.dispose();
  }

  Future<void> _repair() async {
    setState(() => _busy = true);
    try {
      // Cheapest first: the row may already exist and simply never have been
      // read on this device.
      await ref.read(premiumServiceProvider).reconcileFromServer();
      if (ref.read(premiumServiceProvider).needsEntitlementRepair) {
        _asked = true;
        _collecting = true;
        _refusal = null;
        _restore = ref.read(restoreRefusalsProvider).restores + 1;
        await ref.read(subscriptionServiceProvider).restorePurchases();
        if (mounted) _tell();
      }
    } catch (_) {
      _asked = false;
      _refusal = null;
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context)!.genericError)),
        );
      }
    } finally {
      _collecting = false;
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    // appRefreshProvider is what actually makes this reactive, and the R2
    // review was right that the previous comment here was false:
    // premiumServiceProvider is a plain Provider returning a const service, so
    // it never invalidates and watching it alone rebuilds nothing. The
    // entitlement lives in Hive, and HiveService's change notifier bumps
    // appRefreshProvider — so that is the one to watch. Without it a
    // background reconcile (which runs on every app resume) would leave a
    // stale banner on screen for as long as Settings stays open.
    ref.watch(appRefreshProvider);
    if (!ref.watch(premiumServiceProvider).needsEntitlementRepair) {
      return const SizedBox.shrink();
    }
    final l10n = AppLocalizations.of(context)!;
    return Container(
      margin: const EdgeInsets.only(bottom: LifeTokens.space4),
      padding: const EdgeInsets.all(LifeTokens.space4),
      decoration: BoxDecoration(
        color: LifePalette.of(
          context,
        ).solidOf(LifePalette.of(context).warning.withValues(alpha: 0.12)),
        borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.entitlementRepairTitle, style: LifeType.h2(context)),
          const SizedBox(height: LifeTokens.space2),
          Text(l10n.entitlementRepairBody, style: LifeType.body(context)),
          const SizedBox(height: LifeTokens.space3),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton(
              style: TextButton.styleFrom(
                foregroundColor: LifePalette.of(context).accentText,
                minimumSize: const Size(48, 48),
              ),
              onPressed: _busy ? null : _repair,
              child: Text(
                _busy
                    ? l10n.entitlementRepairBusy
                    : l10n.entitlementRepairAction,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
