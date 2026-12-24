/// L2-154 — gives the strip of a surface the daily health suggestion: the
/// source strip over the live sources, the stored source status, the
/// journal's source memory and the owner keys of the secure store. Bound at
/// the write gate start whatever the switch says; while `kSourceStrip` is
/// off [Sources.live] gives no adapter, so nothing is read and no item is
/// offered.
library;

import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:lifeos/application/sources/daily_health_suggestion.dart';
import 'package:lifeos/application/sources/source_status_store.dart';
import 'package:lifeos/application/sources/source_strip.dart';
import 'package:lifeos/application/sources/sources.dart';
import 'package:lifeos/application/story/story_commit.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/core/storage/record_erasure_hook.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/sources/journal_source_memory.dart';
import 'package:lifeos/data/sources/secure_source_row_keys.dart';
import 'package:lifeos/domain/sources/source_types.dart' show SourceRowKeys;
import 'package:lifeos/features/story/story_strip_assembly.dart';

/// Binds [StoryStripSources.dailyHealth]; the named parts only for tests.
void bindDailyHealth(
  AppDatabase db, {
  @visibleForTesting Sources? sources,
  @visibleForTesting StoryKinds? kinds,
  @visibleForTesting SourceStatusStore? status,
  @visibleForTesting SourceRowKeys? keys,
  @visibleForTesting String Function()? activeOwner,
  @visibleForTesting DateTime Function()? now,
}) {
  final live = sources ?? Sources.live();
  final k = kinds ?? StoryKinds.live();
  final strip = SourceStrip(
    sources: live,
    kinds: k,
    status: status ?? const PersonalMetaSourceStatusStore(),
    commit: StoryCommit(
      kinds: k,
      activeOwner: activeOwner ?? RecordErasureHook.currentOwnerRef,
      isUndone: (journalId) {
        final read = StoryStripSources.isUndone;
        if (read == null) throw UnsupportedError('journal reader');
        return read(journalId);
      },
    ),
    memory: JournalSourceMemory(db),
    keys: keys ?? SecureSourceRowKeys(),
  );
  final offer = DailyHealthOffer(
    DailyHealthSuggestion(sources: live, strip: strip, now: now),
    now: now,
  );
  StoryStripSources.dailyHealth = offer.itemsFor;
}
