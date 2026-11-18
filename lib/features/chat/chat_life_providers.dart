// LIFE-UI-08c2 — sohbetin şükran günlüğü deposu (test için geçersiz kılınır).
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/core/storage/gratitude_journal_store.dart';

final chatGratitudeStoreProvider = Provider<GratitudeJournalStore>(
  (ref) => const GratitudeJournalStore(),
);
