import 'package:flutter_riverpod/flutter_riverpod.dart';

/// L2-224 — the clock of the decision screens (afford, weekly support,
/// experiment); a test sets its own day.
final decisionClockProvider = Provider<DateTime Function()>(
  (ref) => DateTime.now,
);
