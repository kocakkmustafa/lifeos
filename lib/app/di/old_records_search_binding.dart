/// L2-093 — the search reads the money and health entries saved in the
/// stores the screens read, next to the record table: the start binds how
/// it is read (`write_gate_runtime.dart`), the search index makes the reader
/// over its own database, and a test clears it. Only reads; the index decides by
/// the areas that are on what may come out.
library;

import 'package:lifeos/core/search/old_record_search.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/sources/old_archive_search_source.dart';
import 'package:lifeos/data/sources/old_boxes_search_source.dart';
import 'package:lifeos/data/sources/old_entries_search_source.dart';
import 'package:lifeos/data/sources/old_tables_search_source.dart';
import 'package:lifeos/data/sources/personal_words_search_source.dart';
import 'package:lifeos/features/brain/data/brain_search_source.dart';

/// Binds the readers of the old entries, of the old tables and of the words
/// typed into the brain, kept outside the record tables and in the screens'
/// per-owner boxes, and into the stores of earlier versions (L2-093 r7).
void bindOldRecordSearch() =>
    OldRecordSearch.reader = (AppDatabase db) => OldSourcesTogether([
      OldEntriesSearchSource(db),
      OldTablesSearchSource(db),
      BrainSearchSource(),
      PersonalWordsSearchSource(),
      OldBoxesSearchSource(),
      OldArchiveSearchSource(),
    ]);

/// No reader: the search reads the record table only.
void unbindOldRecordSearch() => OldRecordSearch.reader = null;
