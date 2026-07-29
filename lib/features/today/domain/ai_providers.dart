import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/features/brain/integrations/local_ai_service.dart';
import 'package:lifeos/features/today/domain/ai_parse_service.dart';

final aiParseServiceProvider = Provider<AiParseService>((ref) {
  // v2 F1: bulut kapalıyken (store build'i) cihaz-içi Gemma yedeği —
  // localAiServiceProvider main.dart'ta gerçek FlutterGemma impl'iyle
  // override edilir; testlerde varsayılan güvenli stub kalır.
  return AiParseService(localAi: ref.watch(localAiServiceProvider));
});

// aiEntryApplyServiceProvider lives in app/di/today_providers.dart
