// LIFE-UI-08c2 — sohbetin şükran günlüğü deposu (test için geçersiz kılınır).
// LIFE-UI-10 — sohbetin yaşam tarzı deposu (aynı kalıp).
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/core/domain/lifestyle_activity.dart';
import 'package:lifeos/core/services/lifestyle_repository.dart';
import 'package:lifeos/core/storage/gratitude_journal_store.dart';
import 'package:lifeos/core/storage/hive_service.dart';

final chatGratitudeStoreProvider = Provider<GratitudeJournalStore>(
  (ref) => const GratitudeJournalStore(),
);

/// Sohbetin yaşam tarzı kaydı yolu: okuma + ekleme + silme. Üretimde
/// [LifestyleWriter] / Hive; testte bellekte.
abstract interface class ChatLifestyleStore {
  List<LifestyleActivity> all();
  Future<void> add(LifestyleActivity activity);
  Future<void> update(LifestyleActivity activity);
  Future<void> delete(String id);
}

class HiveChatLifestyleStore implements ChatLifestyleStore {
  const HiveChatLifestyleStore();

  @override
  List<LifestyleActivity> all() {
    final out = <LifestyleActivity>[];
    for (final raw in HiveService.readLifestyleActivities()) {
      // Aynı kutudaki başka biçimli satırlar (yaşam faktörleri) atlanır.
      try {
        out.add(LifestyleActivity.fromMap(raw));
      } catch (_) {}
    }
    return out;
  }

  @override
  Future<void> add(LifestyleActivity activity) =>
      LifestyleWriter.addActivity(activity);

  @override
  Future<void> update(LifestyleActivity activity) =>
      LifestyleWriter.updateActivity(activity);

  @override
  Future<void> delete(String id) => LifestyleWriter.deleteActivity(id);
}

final chatLifestyleStoreProvider = Provider<ChatLifestyleStore>(
  (ref) => const HiveChatLifestyleStore(),
);
