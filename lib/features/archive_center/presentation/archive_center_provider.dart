import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/domain/category_models.dart';
import 'package:lifeos/core/services/app_refresh.dart';
import 'package:lifeos/core/services/category_providers.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/services/tracker_erasure_service.dart';

final archiveCenterQueryProvider =
    NotifierProvider<ArchiveCenterQueryNotifier, String>(
      ArchiveCenterQueryNotifier.new,
    );

class ArchiveCenterQueryNotifier extends Notifier<String> {
  @override
  String build() => '';

  void setQuery(String value) {
    state = value;
  }
}

final archivedCategoriesProvider = Provider<List<Tracker>>((ref) {
  ref.watch(appRefreshProvider);
  final all = ref.watch(allTrackersProvider);
  final archived = all.where((c) => c.isArchived).toList();
  archived.sort((a, b) => b.updatedAtEpochMs.compareTo(a.updatedAtEpochMs));
  return archived;
});

final filteredArchivedCategoriesProvider = Provider<List<Tracker>>((ref) {
  final query = ref.watch(archiveCenterQueryProvider).trim().toLowerCase();
  final archived = ref.watch(archivedCategoriesProvider);
  if (query.isEmpty) return archived;
  return archived.where((c) => c.title.toLowerCase().contains(query)).toList();
});

class ArchiveCenterState {
  final bool selecting;
  final Set<String> selectedIds;

  const ArchiveCenterState({
    required this.selecting,
    required this.selectedIds,
  });

  ArchiveCenterState copyWith({bool? selecting, Set<String>? selectedIds}) {
    return ArchiveCenterState(
      selecting: selecting ?? this.selecting,
      selectedIds: selectedIds ?? this.selectedIds,
    );
  }
}

final archiveCenterControllerProvider =
    NotifierProvider<ArchiveCenterController, ArchiveCenterState>(
      ArchiveCenterController.new,
    );

class ArchiveCenterController extends Notifier<ArchiveCenterState> {
  @override
  ArchiveCenterState build() {
    return const ArchiveCenterState(selecting: false, selectedIds: {});
  }

  void toggleSelectionMode() {
    if (state.selecting) {
      state = const ArchiveCenterState(selecting: false, selectedIds: {});
    } else {
      state = state.copyWith(selecting: true);
    }
  }

  void toggleSelection(String id) {
    final next = Set<String>.from(state.selectedIds);
    if (next.contains(id)) {
      next.remove(id);
    } else {
      next.add(id);
    }
    state = state.copyWith(selectedIds: next);
  }

  void clearSelection() {
    state = state.copyWith(selectedIds: {});
  }

  Future<void> unarchiveOne(Tracker tracker) async {
    if (!tracker.isArchived) return;
    await TrackerWriter.unarchiveTrackers([tracker.id]);
    await HiveService.appendLog({
      'level': 'info',
      'tag': 'archive',
      'message': 'category_unarchived',
      'timestamp': DateTime.now().toIso8601String(),
      'data': {'id': tracker.id, 'title': tracker.title},
    });
    ref.read(appRefreshProvider.notifier).bump();
  }

  Future<void> unarchiveMany(List<Tracker> trackers) async {
    await TrackerWriter.unarchiveTrackers(trackers.map((t) => t.id));
    await HiveService.appendLog({
      'level': 'info',
      'tag': 'archive',
      'message': 'categories_unarchived',
      'timestamp': DateTime.now().toIso8601String(),
      'data': {'count': trackers.length},
    });
    ref.read(appRefreshProvider.notifier).bump();
    clearSelection();
  }

  Future<TrackerErasureResult> deleteOne(Tracker tracker) =>
      deleteMany([tracker]);

  Future<TrackerErasureResult> deleteMany(List<Tracker> trackers) async {
    final result = await TrackerErasureService.deleteArchived(
      trackers.map((t) => t.id),
    );
    if (ref.mounted) {
      ref.read(appRefreshProvider.notifier).bump();
      clearSelection();
    }
    return result;
  }
}
