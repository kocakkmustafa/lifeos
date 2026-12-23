import 'package:flutter/foundation.dart';
import 'package:lifeos/core/error/app_failure.dart';
import 'package:lifeos/core/error/app_failure_from.dart';
import 'package:meta/meta.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:uuid/uuid.dart';
import 'package:lifeos/app/di/repository_providers.dart';
import 'package:lifeos/core/services/app_refresh.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/data/repositories/journal_gate_writer.dart';
import 'package:lifeos/domain/models/cross_module/daily_entry.dart';
import 'package:lifeos/features/journal/domain/models/journal_entry.dart';

final journalProvider = StateNotifierProvider<JournalProvider, JournalState>((
  ref,
) {
  // v2 E3 (denetim 2026-07-29): /weekly "Günlük girişi" metriğinin
  // (kLifeEntryCount ← Drift dailyEntries.hasLifeEntry) onboarding dışında
  // HİÇBİR runtime yazarı yoktu — metrik yapısal olarak donuktu. Gerçek
  // kullanıcı eylemi = günlük kaydı; başarılı her kayıtta gün satırının
  // hasLifeEntry bayrağı kaldırılır (upsert; diğer modül bayrakları korunur,
  // yazım LogChangedEvent yayar → özet arka planda tazelenir).
  late final JournalProvider notifier;
  // LIFE-249: hesap değişince ya da kayıt dışarıdan değişince (appRefresh;
  // ör. misafir günlüğünün taşınması) liste yeniden yüklenir.
  ref.listen(appRefreshProvider, (_, _) => notifier.reloadIfStale());
  return notifier = JournalProvider(
    onEntryPersisted: (date) async {
      final dateStr =
          '${date.year.toString().padLeft(4, '0')}-'
          '${date.month.toString().padLeft(2, '0')}-'
          '${date.day.toString().padLeft(2, '0')}';
      final existing = await ref
          .read(crossModuleReadRepositoryProvider)
          .getDailyEntry(dateStr);
      if (existing?.hasLifeEntry == true) return; // zaten işaretli
      final now = DateTime.now().toUtc();
      await ref
          .read(crossModuleWriteRepositoryProvider)
          .insertDailyEntry(
            DailyEntry(
              id: existing?.id ?? const Uuid().v4(),
              date: dateStr,
              hasHealthEntry: existing?.hasHealthEntry ?? false,
              hasEducationEntry: existing?.hasEducationEntry ?? false,
              hasFinanceEntry: existing?.hasFinanceEntry ?? false,
              hasLifeEntry: true,
              createdAt: existing?.createdAt ?? now,
              updatedAt: now,
            ),
          );
    },
  );
});

class JournalState {
  final List<JournalEntry> entries;
  final List<JournalEntry> filteredEntries;
  final bool isLoading;
  final AppFailure? error;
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
    AppFailure? error,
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
  /// Listenin yüklendiği hesap kapsamı.
  String _loadedScope = ScopeService.currentScope();

  /// Hesap değiştiyse ya da diskteki liste ekrandakinden farklıysa (ör.
  /// misafir günlüğü hesap değişiminden SONRA bu hesaba taşındı) listeyi
  /// yeniden yükler. Değişiklik yoksa yüklemez (arama/süzgeç korunur).
  void reloadIfStale() {
    if (_loadedScope != ScopeService.currentScope() || _storedIdsChanged()) {
      _loadEntries();
    }
  }

  bool _storedIdsChanged() {
    final stored = {for (final e in _readJournalEntries()) e.id};
    final loaded = {for (final e in state.entries) e.id};
    return stored.length != loaded.length || !stored.containsAll(loaded);
  }

  JournalProvider({this.onEntryPersisted}) : super(const JournalState()) {
    _initialize();
  }

  /// v2 E3: başarılı kayıt sonrası çağrılan metrik köprüsü (Drift
  /// dailyEntries.hasLifeEntry). Köprü hatası GÜNLÜĞÜ etkilemez — yazım
  /// zaten diskte; yalnız haftalık metrik o gün eksik kalır.
  final Future<void> Function(DateTime date)? onEntryPersisted;

  void _initialize() {
    _loadEntries();
  }

  /// Load all entries from Hive and sort by date descending
  void _loadEntries() {
    try {
      _loadedScope = ScopeService.currentScope();
      final entries = _readJournalEntries();
      entries.sort((a, b) => b.date.compareTo(a.date));
      state = state.copyWith(entries: entries, filteredEntries: entries);
    } catch (e) {
      debugPrint('Failed to load journal entries: $e');
      state = state.copyWith(
        error: const StorageFailure(cause: 'Failed to load journal entries'),
      );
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
    } catch (e, st) {
      state = state.copyWith(error: appFailureFrom(e, st));
      return false;
    }
    // Yazma diskte. Metrik köprüsü (E3) ayrı ve yumuşak: hatası günlük
    // yazımını "başarısız" YAPMAZ (veri diskte), yalnız loglanır.
    final hook = onEntryPersisted;
    if (hook != null) {
      try {
        await hook(entry.date);
      } catch (e) {
        debugPrint('Journal→dailyEntries köprüsü başarısız: $e');
      }
    }
    // Listeyi tazelemek AYRI bir iş; başarısız olursa kendi
    // hatasını yazar ama bu "kaydedilemedi" DEMEK DEĞİLDİR.
    _loadEntries();
    return true;
  }

  /// Update an existing entry
  Future<void> updateEntry(JournalEntry entry) async {
    try {
      await _saveEntry(entry);
      _loadEntries();
    } catch (e, st) {
      state = state.copyWith(error: appFailureFrom(e, st));
    }
  }

  /// Delete an entry by ID
  ///
  /// v2 P2 (adversarial tur 2026-07-29): silme köprüyü ÇAĞIRMIYORDU — bir
  /// günün tek günlük girişi silinse bile `/weekly` "Günlük girişi" o günü
  /// saymaya devam ediyordu (L-044'ün "silinen rutin hâlâ %100" vakasının
  /// yeni hâli). Silinen girdinin günü köprüye bildirilir; köprü o günde
  /// başka giriş kalmadıysa bayrağı düşürür.
  Future<void> deleteEntry(String id) async {
    final removedDate = getEntryById(id)?.date;
    final scope = ScopeService.currentScope(); // await'ten önce
    try {
      // L2-041: kalıcı silme; silinen metin günlüğün geri alma verisinde
      // kalmaz (JournalGateWriter.erase).
      await JournalGateWriter.erase(
        scope,
        (m) => JournalEntry.fromMap(m).id == id,
      );
      _loadEntries();
      final hook = onEntryPersisted;
      if (hook != null && removedDate != null) {
        try {
          await hook(removedDate);
        } catch (e) {
          debugPrint('Journal→dailyEntries köprüsü (silme) başarısız: $e');
        }
      }
    } catch (e, st) {
      state = state.copyWith(error: appFailureFrom(e, st));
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
        .where(
          (entry) =>
              entry.title.toLowerCase().contains(trimmed) ||
              entry.content.toLowerCase().contains(trimmed) ||
              entry.tags.any((tag) => tag.toLowerCase().contains(trimmed)),
        )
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
      filtered = filtered.where((e) => e.mood == state.moodFilter).toList();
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
          .where(
            (entry) =>
                entry.title.toLowerCase().contains(query) ||
                entry.content.toLowerCase().contains(query) ||
                entry.tags.any((tag) => tag.toLowerCase().contains(query)),
          )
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
    return state.entries.where((e) => e.dateKey == dateKey).toList();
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
    final scope = ScopeService.currentScope(); // await'ten önce
    try {
      // L2-041: yazma kapısından; liste yazım anında güncel listeden kurulur.
      await JournalGateWriter.save(scope, (current) {
        final entries = <Map<String, dynamic>>[];
        for (final map in current) {
          final e = JournalEntry.fromMap(map);
          if (e.id != entry.id) entries.add(e.toMap());
        }
        entries.add(entry.toMap());
        return entries;
      });
    } catch (e) {
      debugPrint('Failed to save entry: $e');
      rethrow;
    }
  }

  /// Read all journal entries from Hive
  List<JournalEntry> _readJournalEntries() {
    try {
      return HiveService.readJournalEntriesRaw()
          .map(JournalEntry.fromMap)
          .toList();
    } catch (e) {
      debugPrint('Failed to read journal entries: $e');
      return [];
    }
  }

  // v2 L-089: `migrateLegacyNotes()` SİLİNDİ. 0 çağıranlıydı, idempotent
  // değildi (id eşleşme kontrolü dateKey'e bakıyordu, id'ler UUID) ve
  // docstring'i "ezer" derken kod birleştiriyordu. Kanıt: legacy kutuya
  // yazan tek UI v3.3'te (2026-02) kalktı, ilk mağaza build'i Haziran 2026 —
  // hiçbir gerçek kullanıcıda legacy not yok. Eski bir YEDEK geri yüklenirse
  // 'notes' bölümü artık restore sınırında (HiveService.restoreBackupFromJson)
  // deterministik id'yle journal girdisine çevriliyor.
}
