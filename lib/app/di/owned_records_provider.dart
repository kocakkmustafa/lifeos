import 'package:flutter_riverpod/flutter_riverpod.dart';

export 'package:lifeos/core/storage/owned_records_provider.dart';

extension OwnedValue<T> on AsyncValue<T> {
  /// The value, or null after a failed read (`value` keeps the one before).
  T? get valueIfRead => hasError ? null : value;
}
