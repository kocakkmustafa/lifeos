import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/app/di/ai_gateway_providers.dart';
import 'package:lifeos/features/today/domain/ai_parse_service.dart';

final aiParseServiceProvider = Provider<AiParseService>((ref) {
  // Production uses explicit text-sharing through the authenticated gateway.
  return AiParseService(gateway: ref.watch(aiGatewayClientProvider));
});

// aiEntryApplyServiceProvider lives in app/di/today_providers.dart
