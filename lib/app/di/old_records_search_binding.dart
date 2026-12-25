/// L2-093 — the search reads the money and health entries saved in the
/// stores the screens read, next to the record table: the start binds how
/// it is read (`write_gate_runtime.dart`), the search index makes the reader
/// over its own database, and a test clears it. Only reads; the index decides by
/// the areas that are on what may come out.
library;

import 'package:lifeos/core/search/old_record_search.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/sources/old_entries_search_source.dart';

/// Binds the reader of the old entries.
void bindOldRecordSearch() =>
    OldRecordSearch.reader = (AppDatabase db) => OldEntriesSearchSource(db);

/// No reader: the search reads the record table only.
void unbindOldRecordSearch() => OldRecordSearch.reader = null;
