import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/owned_box.dart';

/// L2-018: the owner of the records shown. Changes with the account and when
/// records move; dependent providers rebuild.
final ownedRecordsProvider =
    Provider<({String scope, int generation, int moves})>((ref) {
      final changes = Listenable.merge([ScopeService.changes, OwnedBox.moves]);
      void onChange() => ref.invalidateSelf();
      changes.addListener(onChange);
      ref.onDispose(() => changes.removeListener(onChange));
      return (
        scope: ScopeService.currentScope(),
        generation: ScopeService.generation,
        moves: OwnedBox.moves.value,
      );
    });
