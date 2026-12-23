import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/app/di/account_scope_provider.dart';
import 'package:lifeos/core/storage/owned_box.dart';

/// L2-018: the owner of the records shown. Changes with the account and when
/// records move; dependent providers rebuild.
final ownedRecordsProvider = Provider<({AccountScope scope, int moves})>((ref) {
  void onMove() => ref.invalidateSelf();
  OwnedBox.moves.addListener(onMove);
  ref.onDispose(() => OwnedBox.moves.removeListener(onMove));
  return (scope: ref.watch(accountScopeProvider), moves: OwnedBox.moves.value);
});

extension OwnedValue<T> on AsyncValue<T> {
  /// The value, or null after a failed read (`value` keeps the one before).
  T? get valueIfRead => hasError ? null : value;
}
