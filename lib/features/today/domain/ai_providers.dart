import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/features/today/domain/ai_parse_service.dart';

final aiParseServiceProvider = Provider<AiParseService>((ref) {
  return const AiParseService();
});

// aiEntryApplyServiceProvider lives in app/di/today_providers.dart
