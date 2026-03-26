import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/integrity/integrity_checker.dart';

/// IntegrityChecker built from canonical DB. Debug UI uses this; avoids direct database_provider in presentation.
final integrityCheckerProvider = Provider<IntegrityChecker>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return IntegrityChecker(db);
});
