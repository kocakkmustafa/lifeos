import 'package:riverpod/riverpod.dart';

import '../../../core/domain/category_models.dart';
import '../../../core/services/app_refresh.dart';
import '../../../core/services/category_providers.dart';
import '../../../core/storage/hive_service.dart';

final archiveCenterQueryProvider =
    NotifierProvider<ArchiveCenterQueryNotifier, String>(
        ArchiveCenterQueryNotifier.new);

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

  ArchiveCenterState copyWith({
    bool? selecting,
    Set<String>? selectedIds,
  }) {
    return ArchiveCenterState(
      selecting: selecting ?? this.selecting,
      selectedIds: selectedIds ?? this.selectedIds,
    );
  }
}

final archiveCenterControllerProvider =
    NotifierProvider<ArchiveCenterController, ArchiveCenterState>(
        ArchiveCenterController.new);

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
    await TrackerWriter.updateTracker(
      id: tracker.id,
      title: tracker.title,
      isArchived: false,
      pinnedRank: null,
      setPinnedRank: true,
    );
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
    for (final tracker in trackers) {
      if (!tracker.isArchived) continue;
      await TrackerWriter.updateTracker(
        id: tracker.id,
        title: tracker.title,
        isArchived: false,
        pinnedRank: null,
        setPinnedRank: true,
      );
    }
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

  Future<void> deleteOne(Tracker tracker) async {
    if (!tracker.isArchived) return;
    
    // Delete all entries for this tracker
    final entries = HiveService.readTrackerEntries()
        .map(TrackerEntry.fromMap)
        .where((e) => e.trackerId == tracker.id)
        .toList();
    
    for (final entry in entries) {
      await HiveService.deleteTrackerEntry(entry.id);
    }
    
    // Delete the tracker itself
    await HiveService.deleteTracker(tracker.id);
    
    await HiveService.appendLog({
      'level': 'info',
      'tag': 'archive',
      'message': 'category_deleted_permanently',
      'timestamp': DateTime.now().toIso8601String(),
      'data': {'id': tracker.id, 'title': tracker.title},
    });
    
    ref.read(appRefreshProvider.notifier).bump();
  }

  Future<void> deleteMany(List<Tracker> trackers) async {
    for (final tracker in trackers) {
      if (!tracker.isArchived) continue;
      
      // Delete all entries for this tracker
      final entries = HiveService.readTrackerEntries()
          .map(TrackerEntry.fromMap)
          .where((e) => e.trackerId == tracker.id)
          .toList();
      
      for (final entry in entries) {
        await HiveService.deleteTrackerEntry(entry.id);
      }
      
      // Delete the tracker itself
      await HiveService.deleteTracker(tracker.id);
    }
    
    await HiveService.appendLog({
      'level': 'info',
      'tag': 'archive',
      'message': 'categories_deleted_permanently',
      'timestamp': DateTime.now().toIso8601String(),
      'data': {'count': trackers.length},
    });
    
    ref.read(appRefreshProvider.notifier).bump();
    clearSelection();
  }
}
