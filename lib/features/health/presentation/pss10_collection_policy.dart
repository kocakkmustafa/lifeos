import 'package:flutter_riverpod/flutter_riverpod.dart';

/// User-approved pause of new questionnaire collection while usage/translation
/// permissions remain unresolved. No runtime setting or persisted opt-in enables
/// this in production; tests may override it to retain neutral-scoring coverage.
/// Existing result objects and other stress tracking are not mutated here.
final pss10CollectionEnabledProvider = Provider<bool>((ref) => false);
