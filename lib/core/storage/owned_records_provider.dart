import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/owned_box.dart';
import 'package:lifeos/core/sync/record_arrivals.dart';

/// L2-018: the owner of the records shown. Changes with the account and when
/// records move or come from another phone; dependent providers rebuild.
final ownedRecordsProvider =
    Provider<({String scope, int generation, int moves, int arrivals})>((ref) {
      final changes = Listenable.merge([
        ScopeService.changes,
        OwnedBox.moves,
        recordArrivals,
      ]);
      void onChange() => ref.invalidateSelf();
      changes.addListener(onChange);
      ref.onDispose(() => changes.removeListener(onChange));
      return (
        scope: ScopeService.currentScope(),
        generation: ScopeService.generation,
        moves: OwnedBox.moves.value,
        arrivals: recordArrivals.value,
      );
    });
