import 'package:flutter/foundation.dart';
import 'package:meta/meta.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/features/journal/domain/models/journal_entry.dart';

final journalProvider =
    StateNotifierProvider<JournalProvider, JournalState>((ref) {
  return JournalProvider();
});

class JournalState {
  final List<JournalEntry> entries;
  final List<JournalEntry> filteredEntries;
  final bool isLoading;
  final String? error;
  final String? searchQuery;
  final JournalMood? moodFilter;
  final List<String> tagFilter;

  const JournalState({
    this.entries = const [],
    this.filteredEntries = const [],
    this.isLoading = false,
    this.error,
    this.searchQuery,
    this.moodFilter,
    this.tagFilter = const [],
  });

  JournalState copyWith({
    List<JournalEntry>? entries,
    List<JournalEntry>? filteredEntries,
    bool? isLoading,
    String? error,
    String? searchQuery,
    JournalMood? moodFilter,
    List<String>? tagFilter,
  }) {
    return JournalState(
      entries: entries ?? this.entries,
      filteredEntries: filteredEntries ?? this.filteredEntries,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      searchQuery: searchQuery ?? this.searchQuery,
      moodFilter: moodFilter ?? this.moodFilter,
      tagFilter: tagFilter ?? this.tagFilter,
    );
  }
}

class JournalProvider extends StateNotifier<JournalState> {
  static const String _journalBox = 'journal_entries';

  JournalProvider() : super(const JournalState()) {
    _initialize();
  }

  void _initialize() {
    _loadEntries();
  }

  /// Load all entries from Hive and sort by date descending
  void _loadEntries() {
    try {
      final entries = _readJournalEntries();
      entries.sort((a, b) => b.date.compareTo(a.date));
      state = state.copyWith(entries: entries, filteredEntries: entries);
    } catch (e) {
      debugPrint('Failed to load journal entries: $e');
      state = state.copyWith(error: 'Failed to load journal entries');
    }
  }

  /// Add a new journal entry
  /// Girdiyi diske yazar. **Dönüş değeri YAZMANIN sonucudur.**
  ///
  /// v2 L-067: eskiden yazma ve liste tazeleme aynı `try` içindeydi ve ekran
  /// `state.error`'a bakıyordu. `_saveEntry` BAŞARILI olup `_loadEntries()`
  /// hata atarsa `state.error` doluyordu → kullanıcı kırmızı "Kaydedilemedi"
  /// görüyor, metin kutuda kalıyor, tekrar kaydedince ÇİFT KAYIT oluşuyordu.
  /// Yazma sonucu artık çağırana doğrudan döner; okuma hatası ayrı raporlanır.
  /// `@useResult`: adversarial tur (2026-07-28) L-067'nin ÜÇÜNCÜ çağıranının
  /// (`finance_screen`) dönüşü yok saydığını buldu — metin kaybı + sahte
  /// "Kaydedildi". Metin taramalı bir kapı bunu yakalayamıyordu (çağrı
  /// gerçekten yazma DENİYORDU, sadece SONUCU kontrol edilmiyordu).
  /// Bu anotasyon analizciyi kapı yapar: dönüşü kullanmayan her çağıran
  /// `flutter analyze` ile kırılır.
  @useResult
  Future<bool> addEntry(JournalEntry entry) async {
    try {
      await _saveEntry(entry);
    } catch (e) {
      state = state.copyWith(error: 'Failed to add entry: $e');
      return false;
    }
    // Yazma diskte. Listeyi tazelemek AYRI bir iş; başarısız olursa kendi
    // hatasını yazar ama bu "kaydedilemedi" DEMEK DEĞİLDİR.
    _loadEntries();
    return true;
  }

  /// Update an existing entry
  Future<void> updateEntry(JournalEntry entry) async {
    try {
      await _saveEntry(entry);
      _loadEntries();
    } catch (e) {
      state = state.copyWith(error: 'Failed to update entry: $e');
    }
  }

  /// Delete an entry by ID
  Future<void> deleteEntry(String id) async {
    try {
      final rawData = HiveService.readBox(_journalBox) as List?;
      if (rawData != null) {
        final entries = rawData
            .whereType<Map<dynamic, dynamic>>()
            .map((item) {
              final map = Map<String, dynamic>.from(item);
              return JournalEntry.fromMap(map);
            })
            .where((e) => e.id != id)
            .toList();

        final data = entries.map((e) => e.toMap()).toList();
        await HiveService.writeBox(_journalBox, data);
      }
      _loadEntries();
    } catch (e) {
      state = state.copyWith(error: 'Failed to delete entry: $e');
    }
  }

  /// Search entries by query (searches title and content)
  void searchEntries(String query) {
    final trimmed = query.trim().toLowerCase();
    state = state.copyWith(searchQuery: query);

    if (trimmed.isEmpty) {
      state = state.copyWith(filteredEntries: state.entries);
      return;
    }

    final filtered = state.entries
        .where((entry) =>
            entry.title.toLowerCase().contains(trimmed) ||
            entry.content.toLowerCase().contains(trimmed) ||
            entry.tags.any((tag) => tag.toLowerCase().contains(trimmed)))
        .toList();

    state = state.copyWith(filteredEntries: filtered);
  }

  /// Filter entries by mood
  void filterByMood(JournalMood? mood) {
    state = state.copyWith(moodFilter: mood);
    _applyAllFilters();
  }

  /// Filter entries by tags
  void filterByTags(List<String> tags) {
    state = state.copyWith(tagFilter: tags);
    _applyAllFilters();
  }

  /// Apply all active filters
  void _applyAllFilters() {
    var filtered = state.entries;

    // Apply mood filter
    if (state.moodFilter != null) {
      filtered =
          filtered.where((e) => e.mood == state.moodFilter).toList();
    }

    // Apply tag filter
    if (state.tagFilter.isNotEmpty) {
      filtered = filtered
          .where((e) => state.tagFilter.every((tag) => e.tags.contains(tag)))
          .toList();
    }

    // Apply search filter
    if ((state.searchQuery ?? '').isNotEmpty) {
      final query = state.searchQuery!.toLowerCase();
      filtered = filtered
          .where((entry) =>
              entry.title.toLowerCase().contains(query) ||
              entry.content.toLowerCase().contains(query) ||
              entry.tags.any((tag) => tag.toLowerCase().contains(query)))
          .toList();
    }

    state = state.copyWith(filteredEntries: filtered);
  }

  /// Clear all filters
  void clearFilters() {
    state = state.copyWith(
      searchQuery: null,
      moodFilter: null,
      tagFilter: const [],
      filteredEntries: state.entries,
    );
  }

  /// Get entries for a specific date
  List<JournalEntry> getEntriesForDate(DateTime date) {
    final dateKey = date.toIso8601String().split('T').first;
    return state.entries
        .where((e) => e.dateKey == dateKey)
        .toList();
  }

  /// Get entries for a date range
  List<JournalEntry> getEntriesInRange(DateTime start, DateTime end) {
    return state.entries
        .where((e) => e.date.isAfter(start) && e.date.isBefore(end))
        .toList();
  }

  /// Get all unique tags from all entries
  List<String> getAllTags() {
    final tags = <String>{};
    for (final entry in state.entries) {
      tags.addAll(entry.tags);
    }
    return tags.toList()..sort();
  }

  /// Get entry by ID
  JournalEntry? getEntryById(String id) {
    try {
      return state.entries.firstWhere((e) => e.id == id);
    } catch (_) {
      return null;
    }
  }

  /// Save an entry to Hive
  Future<void> _saveEntry(JournalEntry entry) async {
    try {
      final rawData = HiveService.readBox(_journalBox) as List?;
      final List<Map<String, dynamic>> entries = [];

      if (rawData != null) {
        for (final item in rawData) {
          if (item is Map<dynamic, dynamic>) {
            final map = Map<String, dynamic>.from(item);
            final e = JournalEntry.fromMap(map);
            if (e.id != entry.id) {
              entries.add(e.toMap());
            }
          }
        }
      }

      // Add the new/updated entry
      entries.add(entry.toMap());

      // Save back to Hive
      await HiveService.writeBox(_journalBox, entries);
    } catch (e) {
      debugPrint('Failed to save entry: $e');
      rethrow;
    }
  }

  /// Read all journal entries from Hive
  List<JournalEntry> _readJournalEntries() {
    try {
      final rawData = HiveService.readBox(_journalBox) as List?;
      if (rawData == null || rawData.isEmpty) return [];

      return rawData
          .whereType<Map<dynamic, dynamic>>()
          .map((item) {
            final map = Map<String, dynamic>.from(item);
            return JournalEntry.fromMap(map);
          })
          .toList()
          .cast<JournalEntry>();
    } catch (e) {
      debugPrint('Failed to read journal entries: $e');
      return [];
    }
  }

  /// Migrate legacy daily notes to journal entries (one-time migration)
  Future<void> migrateLegacyNotes() async {
    try {
      final legacyNotes = HiveService.readDailyNotes();
      if (legacyNotes.isEmpty) return;

      final existingIds = state.entries.map((e) => e.id).toSet();

      for (final note in legacyNotes) {
        final dateKeyStr = note['dateKey'] as String?;
        final noteContent = note['note'] as String? ?? '';

        if (dateKeyStr == null || dateKeyStr.isEmpty || noteContent.isEmpty) {
          continue;
        }

        // Skip if we've already migrated this
        if (existingIds.contains(dateKeyStr)) {
          continue;
        }

        try {
          final date = DateTime.parse(dateKeyStr);
          final lines = noteContent.split('\n');
          final title = lines.isNotEmpty ? lines.first : 'Journal Entry';

          final entry = JournalEntry.create(
            date: date,
            title: title,
            content: noteContent,
            sentiment: 'neutral',
          );

          await _saveEntry(entry);
        } catch (_) {
          // Skip malformed entries
        }
      }

      _loadEntries();
    } catch (e) {
      debugPrint('Failed to migrate legacy notes: $e');
    }
  }
}
