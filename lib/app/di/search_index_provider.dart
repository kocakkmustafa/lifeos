import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/search/memory_search_source.dart';
import 'package:lifeos/core/search/search_document.dart';
import 'package:lifeos/core/search/search_index.dart';
import 'package:lifeos/core/services/memory_category_preferences.dart';
import 'package:lifeos/core/services/memory_facts_service.dart';
import 'package:lifeos/core/storage/private_data_lifetime.dart';
import 'package:lifeos/core/storage/record_erasure_hook.dart';

/// The one search index of the app. It is a private data resource: an
/// erasure, a restore or an invalidation throws it away first. A change of
/// the category permission throws it away at once, so the documents of an
/// area that was just turned off are not held until the next search. Every
/// search is for the active owner only, and for the areas stored now.
///
/// It holds the records and the kept memory facts, read from the memory's
/// own store (read only, no copy written anywhere).
final searchIndexProvider = Provider<SearchIndex>((ref) {
  final source = DatabaseSearchRecordSource(ref.watch(appDatabaseProvider));
  final index = SearchIndex(
    source,
    activeOwner: RecordErasureHook.currentOwnerRef,
    storedAreas: () async =>
        SearchAreas.enabledMask(await SharedPreferences.getInstance()),
    memory: MemoryFactsSearchSource(MemoryFactsService.new),
  );
  PrivateDataResources.register(index);
  ref.listen(memoryCategoryPreferencesProvider, (_, _) => index.drop());
  ref.onDispose(() {
    PrivateDataResources.unregister(index);
    index.dispose();
    source.close();
  });
  return index;
});
