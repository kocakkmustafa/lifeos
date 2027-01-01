/// The delete of a day total told in the chat (a training, steps), found by
/// the record search, and its undo. What the day's own entries hold in the
/// total stays; it is theirs to delete.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lifeos/core/services/account_switch_barrier.dart';
import 'package:lifeos/core/storage/record_erasure_hook.dart';
import 'package:lifeos/features/brain/brain_service.dart';
import 'package:lifeos/features/brain/data/brain_search_source.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/brain/story_day_cells.dart';
import 'package:lifeos/features/today/domain/quick_capture_providers.dart';

class FoundDayTotals {
  FoundDayTotals(this._ref);
  final Ref _ref;

  /// The totals that went just now: the cell as it was, whose it was, when.
  final _gone = <String, ({Cell cell, String owner, DateTime at})>{};

  static bool holds(String cellId) =>
      kBrainDayTotalKinds.any((kind) => cellId.startsWith('$kind:'));

  bool undoable(String cellId) =>
      _gone[cellId]?.owner == RecordErasureHook.currentOwnerRef();

  bool has(String cellId) => _gone.containsKey(cellId);

  void forget(String cellId) => _gone.remove(cellId);

  Future<void> delete(String cellId) =>
      RecordErasureHook.guard<void>(['cell:$cellId'], () async {
        final repo = _ref.read(brainServiceProvider).repo;
        final cell = await repo.cellById(cellId);
        if (cell == null) return;
        final owner = RecordErasureHook.currentOwnerRef();
        final share = storyShareOf(cell);
        if (share > 0) {
          // A capture that is tried again finds its own part and adds nothing.
          await repo.upsertCell(
            cell.copyWith(
              data: {
                ...cell.data,
                'value': share,
                'base': 0,
                if (cell.data['contributions'] case final Map parts)
                  'contributions': {for (final key in parts.keys) '$key': 0},
              },
            ),
          );
        } else {
          await _ref.read(captureEraseStoresProvider).removeBrainCell(cellId);
        }
        _gone[cellId] = (cell: cell, owner: owner, at: DateTime.now());
      });

  /// False when it is no longer [owner]'s turn, the brain was reset since, or
  /// the day was told anew: nothing is written over.
  Future<bool> undo(String cellId, {required String owner}) =>
      AccountSwitchBarrier.hold(
        () => RecordErasureHook.guard<bool>(['cell:$cellId'], () async {
          final was = _gone.remove(cellId);
          if (was == null ||
              was.owner != owner ||
              RecordErasureHook.currentOwnerRef() != owner) {
            return false;
          }
          final reset = StoryShareReset.of(
            await SharedPreferences.getInstance(),
          );
          if (reset != null && reset.isAfter(was.at)) return false;
          final brain = _ref.read(brainServiceProvider);
          final now = await brain.repo.cellById(cellId);
          final share = storyShareOf(was.cell);
          final left = (now?.data['value'] as num?)?.toDouble() ?? 0;
          if (storyShareOf(now) != share || left != share) return false;
          await brain.repo.upsertCell(was.cell);
          await brain.indexAndLink(was.cell);
          return true;
        }),
      );
}
