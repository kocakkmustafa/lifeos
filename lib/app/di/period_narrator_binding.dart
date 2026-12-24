import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/app/di/ai_gateway_providers.dart';
import 'package:lifeos/core/search/period_narrator.dart';
import 'package:lifeos/core/services/ai_gateway.dart';

/// L2-101 — the period narrator of the product: the app's AI gateway, with
/// the per-action consent of the person ([AiTextGrant]) and the gateway's
/// own checks of owner, session, consent and wipe. Only the approved menu
/// text is sent.
class GatewayPeriodNarrator implements PeriodNarrator {
  const GatewayPeriodNarrator(this._client);

  final AiGatewayClient _client;

  @override
  Future<Object?> pick(AiTextGrant grant, String prompt) =>
      _client.execute(grant, AiTextTask.ask, prompt);
}

final periodNarratorProvider = Provider<PeriodNarrator>(
  (ref) => GatewayPeriodNarrator(ref.watch(aiGatewayClientProvider)),
);
