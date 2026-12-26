import 'package:drift/drift.dart' show TableUpdateQuery;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lifeos/app/di/meaning_remote_binding.dart';
import 'package:lifeos/app/di/search_language_provider.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/search/meaning/meaning_switch.dart';
import 'package:lifeos/core/search/meaning/meaning_vectors.dart';
import 'package:lifeos/core/search/memory_search_source.dart';
import 'package:lifeos/core/search/old_record_search.dart';
import 'package:lifeos/core/search/search_document.dart';
import 'package:lifeos/core/search/search_index.dart';
import 'package:lifeos/core/services/memory_category_preferences.dart';
import 'package:lifeos/core/services/memory_facts_service.dart';
import 'package:lifeos/core/storage/private_data_lifetime.dart';
import 'package:lifeos/core/storage/record_erasure_hook.dart';
import 'package:lifeos/data/sources/old_entries_search_source.dart'
    show closeOldTableChanges, kOldSearchedTables;

/// The meaning part of the search index: vectors made on the phone while
/// [kMeaningSearch] is on, none while it is off (the words only). With
/// [kMeaningRemote] on too, they come from the outside service behind the
/// account's own consent (L2-190); refused, the search finds the words.
final meaningEmbedderProvider = Provider<MeaningEmbedder?>(
  (ref) =>
      ref.watch(remoteMeaningEmbedderProvider) ??
      (kMeaningSearch ? const LocalGramEmbedder() : null),
);

/// The one search index of the app. It is a private data resource: an
/// erasure, a restore or an invalidation throws it away first. A change of
/// the category permission throws it away at once, so the documents of an
/// area that was just turned off are not held until the next search. Every
/// search is for the active owner only, and for the areas stored now.
///
/// It holds the records and the kept memory facts, read from the memory's
/// own store (read only, no copy written anywhere), and the money and health
/// entries saved in the stores the screens read ([OldRecordSearch]).
final searchIndexProvider = Provider<SearchIndex>((ref) {
  final db = ref.watch(appDatabaseProvider);
  final source = DatabaseSearchRecordSource(db);
  final index = SearchIndex(
    // L2-093: and the money and health entries saved in the screens' stores.
    WithOldRecords(source, old: () => OldRecordSearch.of(db)),
    activeOwner: RecordErasureHook.currentOwnerRef,
    storedAreas: () async =>
        SearchAreas.enabledMask(await SharedPreferences.getInstance()),
    memory: MemoryFactsSearchSource(MemoryFactsService.new),
    // L2-105: the words the screens show for stored values, in the language
    // of now; another language is another index.
    labels: searchLabelsOf(() => ref.read(searchLanguageProvider)),
    meaning: ref.watch(meaningEmbedderProvider),
  );
  PrivateDataResources.register(index);
  ref.listen(memoryCategoryPreferencesProvider, (_, _) => index.drop());
  ref.onDispose(() {
    PrivateDataResources.unregister(index);
    index.dispose();
    source.close();
    // L2-093: the count of the old tables' writes ends with its index.
    closeOldTableChanges(db);
  });
  return index;
});

/// L2-094: a new number after every write to a database table the search
/// reads, so an open list of hits is asked again. The memory's own store is
/// no table: it is read again with the next question or app refresh.
final searchedTablesChangedProvider = StreamProvider.autoDispose<int>((ref) {
  var count = 0;
  return ref
      .watch(appDatabaseProvider)
      .tableUpdates(
        TableUpdateQuery.allOf([
          for (final table in {'records', ...kOldSearchedTables})
            TableUpdateQuery.onTableName(table),
        ]),
      )
      .map((_) => ++count);
});
