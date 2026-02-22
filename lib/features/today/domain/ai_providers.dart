import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/database/database_provider.dart';
import 'ai_parse_service.dart';
import 'ai_entry_apply_service.dart';

final aiParseServiceProvider = Provider<AiParseService>((ref) {
  return const AiParseService();
});

final aiEntryApplyServiceProvider = Provider<AiEntryApplyService>((ref) {
  final db = ref.watch(appDatabaseV2Provider);
  return AiEntryApplyService(db);
});
