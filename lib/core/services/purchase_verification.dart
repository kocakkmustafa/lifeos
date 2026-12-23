import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:in_app_purchase/in_app_purchase.dart' show PurchaseDetails;
import 'package:supabase_flutter/supabase_flutter.dart'
    show FunctionException, SupabaseClient;

import 'package:lifeos/core/services/supabase_service.dart';

/// Why a restore the user asked for brought no right. Ordered: when one restore
/// answers several purchases, the later value is the more useful one to show.
///
/// None of these ever changes the entitlement stored on the device.
enum RestoreRefusal {
  /// No clear answer (offline, a time limit, a server or store failure).
  unreachable,

  /// The store or the server does not confirm an active purchase of this buyer.
  notConfirmed,

  /// There is no signed-in account the purchase could belong to.
  signIn,

  /// The purchase belongs to another account.
  otherAccount,
}

/// Carries [RestoreRefusal]s to the screens. A store can deliver a restored
/// purchase after the restore call returned, so this is a stream and not a
/// return value.
class RestoreRefusals {
  final _controller = StreamController<RestoreRefusal>.broadcast();

  Stream<RestoreRefusal> get stream => _controller.stream;

  /// Counts the restores, so that a screen tells only the one it started.
  int get restores => _restores;
  int _restores = 0;

  void restoreStarted() => _restores++;

  void add(RestoreRefusal refusal) {
    if (!_controller.isClosed) _controller.add(refusal);
  }

  Future<void> dispose() => _controller.close();
}

/// The server's answer about one purchase: a row to read again, or a refusal.
class PurchaseCheck {
  const PurchaseCheck.answered({
    required this.active,
    this.productId,
    this.originalTransactionId,
  }) : refusal = null,
       noAnswer = false;

  const PurchaseCheck.refused(
    RestoreRefusal this.refusal, {
    this.noAnswer = false,
  }) : active = false,
       productId = null,
       originalTransactionId = null;

  final RestoreRefusal? refusal;

  /// Nothing came back at all (offline or a time limit). An unclear answer
  /// about one purchase says nothing about the next one; this does.
  final bool noAnswer;

  /// The stored status can still carry a right. The row decides, not this flag.
  final bool active;
  final String? productId;
  final String? originalTransactionId;
}

/// Asks the server to check a restored purchase with the store and to bind it
/// to the signed-in account (`/verify`, L2-181). The server alone decides; the
/// answer is never an entitlement by itself.
class PurchaseVerifier {
  const PurchaseVerifier({
    SupabaseClient? client,
    this.timeout = const Duration(seconds: 25),
  }) : _clientOverride = client;

  final SupabaseClient? _clientOverride;

  /// The server may still finish after this; the row is read once more then.
  final Duration timeout;

  static const _entitledStatuses = {'active', 'in_grace_period', 'cancelled'};

  /// Only for a restore the user asked for: `bindUnlinked` lets the server bind
  /// a purchase that names no account.
  Future<PurchaseCheck> check(PurchaseDetails purchase) async {
    final client = _clientOverride ?? SupabaseService.clientOrNull;
    if (client?.auth.currentSession == null) {
      return const PurchaseCheck.refused(RestoreRefusal.signIn);
    }
    final proof = purchase.verificationData.serverVerificationData;
    final String function;
    final Map<String, Object> body;
    if (purchase.verificationData.source == 'google_play') {
      function = 'google-rtdn/verify';
      body = {'purchaseToken': proof, 'productId': purchase.productID};
    } else {
      function = 'apple-asn-v2/verify';
      body = {
        'transactionId': purchase.purchaseID ?? '',
        // StoreKit 2 gives the signed transaction. StoreKit 1 gives an app
        // receipt, which the server does not read.
        if (proof.split('.').length == 3) 'signedTransaction': proof,
      };
    }
    try {
      final response = await client!.functions
          .invoke(function, body: {...body, 'bindUnlinked': true})
          .timeout(timeout);
      final data = response.data;
      if (data is! Map || data['ok'] != true) {
        return const PurchaseCheck.refused(RestoreRefusal.unreachable);
      }
      return PurchaseCheck.answered(
        active: _entitledStatuses.contains(
          data['subscription_status'] ?? data['status'],
        ),
        productId: data['product_id'] as String?,
        originalTransactionId: data['original_transaction_id'] as String?,
      );
    } on FunctionException catch (error) {
      final details = error.details;
      return PurchaseCheck.refused(
        refusalFor(error.status, details is Map ? details['error'] : null),
        // The client reports a request that never got an answer as status 0.
        noAnswer: error.status == 0,
      );
    } catch (_) {
      return const PurchaseCheck.refused(
        RestoreRefusal.unreachable,
        noAnswer: true,
      );
    }
  }

  /// Only an answer that names the reason is a verdict; everything else is
  /// "could not check".
  static RestoreRefusal refusalFor(int status, Object? code) {
    if (status == 401) return RestoreRefusal.signIn;
    if (status == 403) {
      return switch (code) {
        'owner_conflict' ||
        'account_token_mismatch' ||
        'account_id_mismatch' => RestoreRefusal.otherAccount,
        'account_token_missing' ||
        'account_id_missing' ||
        'not_the_purchaser' => RestoreRefusal.notConfirmed,
        _ => RestoreRefusal.unreachable,
      };
    }
    // A bare 404 is a missing route, not a missing purchase.
    if (status == 400 || (status == 404 && code == 'transaction_not_found')) {
      return RestoreRefusal.notConfirmed;
    }
    return RestoreRefusal.unreachable;
  }
}

final restoreRefusalsProvider = Provider<RestoreRefusals>((ref) {
  final refusals = RestoreRefusals();
  ref.onDispose(refusals.dispose);
  return refusals;
});
