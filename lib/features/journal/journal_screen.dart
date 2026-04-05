import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/features/journal/domain/providers/journal_provider.dart';
import 'package:lifeos/features/journal/domain/models/journal_entry.dart';
import 'package:lifeos/shared/theme/glass_theme.dart';
import 'package:lifeos/shared/widgets/glass_card.dart';
import 'package:lifeos/features/today/presentation/widgets/marble_background.dart';
import 'package:lifeos/features/journal/presentation/journal_new_entry_screen.dart';

class JournalScreen extends ConsumerStatefulWidget {
  const JournalScreen({super.key});

  @override
  ConsumerState<JournalScreen> createState() => _JournalScreenState();
}

class _JournalScreenState extends ConsumerState<JournalScreen> {
  final _searchController = TextEditingController();
  JournalMood? _selectedMood;
  bool _showFilters = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openNewEntry() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const FractionallySizedBox(
        heightFactor: 0.9,
        child: JournalNewEntryScreen(),
      ),
    );
  }

  void _onSearchChanged(String query) {
    ref.read(journalProvider.notifier).searchEntries(query);
  }

  void _onMoodFilterChanged(JournalMood? mood) {
    setState(() => _selectedMood = mood);
    ref.read(journalProvider.notifier).filterByMood(mood);
  }

  void _clearFilters() {
    setState(() {
      _searchController.clear();
      _selectedMood = null;
      _showFilters = false;
    });
    ref.read(journalProvider.notifier).clearFilters();
  }

  void _deleteEntry(String id) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: GlassTheme.black,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: GlassTheme.glassBorder, width: 1),
        ),
        title: const Text('Delete Entry?',
            style: TextStyle(color: Colors.white)),
        content: const Text('Bu kaydı silmek istediğinizden emin misiniz?',
            style: TextStyle(color: Colors.white70)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('İptal',
                style: TextStyle(color: GlassTheme.textSecondary)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              ref.read(journalProvider.notifier).deleteEntry(id);
            },
            child:
                const Text('Sil', style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final journalState = ref.watch(journalProvider);
    final entries = journalState.filteredEntries;

    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: const Text('Journal',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.tune, color: Colors.white),
            onPressed: () => setState(() => _showFilters = !_showFilters),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _openNewEntry,
        backgroundColor: GlassTheme.accentGreen,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: MarbleBackground(
        child: SafeArea(
          child: Column(
            children: [
              // Search and filter bar
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Search field
                    Container(
                      decoration: BoxDecoration(
                        color: GlassTheme.bgTertiary,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: GlassTheme.cardBorder),
                      ),
                      child: TextField(
                        controller: _searchController,
                        style: GlassTheme.bodyMedium.copyWith(
                            color: GlassTheme.textPrimary),
                        decoration: InputDecoration(
                          hintText: 'Ara...',
                          hintStyle: GlassTheme.bodyMedium
                              .copyWith(color: GlassTheme.textTertiary),
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 10),
                          prefixIcon: const Icon(Icons.search,
                              color: GlassTheme.textSecondary),
                          suffixIcon: _searchController.text.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(Icons.close,
                                      color: GlassTheme.textSecondary),
                                  onPressed: () {
                                    _searchController.clear();
                                    _onSearchChanged('');
                                  },
                                )
                              : null,
                        ),
                        onChanged: _onSearchChanged,
                      ),
                    ),
                    // Mood filter chips
                    if (_showFilters) ...[
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        children: [
                          ...[
                            JournalMood.veryBad,
                            JournalMood.bad,
                            JournalMood.neutral,
                            JournalMood.good,
                            JournalMood.veryGood,
                          ].map((mood) {
                            final isSelected = _selectedMood == mood;
                            return FilterChip(
                              label: Text(
                                mood.name,
                                style: TextStyle(
                                  color: isSelected
                                      ? Colors.white
                                      : GlassTheme.textSecondary,
                                  fontSize: 12,
                                ),
                              ),
                              selected: isSelected,
                              onSelected: (_) => _onMoodFilterChanged(
                                isSelected ? null : mood,
                              ),
                              backgroundColor: GlassTheme.bgTertiary,
                              selectedColor:
                                  GlassTheme.primary.withValues(alpha: 0.7),
                              side: BorderSide(
                                color: isSelected
                                    ? GlassTheme.primary
                                    : GlassTheme.cardBorder,
                              ),
                            );
                          }),
                          if (_selectedMood != null || _searchController.text.isNotEmpty)
                            TextButton.icon(
                              onPressed: _clearFilters,
                              icon: const Icon(Icons.close, size: 16),
                              label: const Text('Temizle'),
                              style: TextButton.styleFrom(
                                foregroundColor: GlassTheme.accentOrange,
                              ),
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              // Entries list
              Expanded(
                child: entries.isEmpty
                    ? _buildEmptyState()
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        itemCount: entries.length,
                        itemBuilder: (context, index) {
                          final entry = entries[index];
                          return _buildJournalCard(entry);
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildJournalCard(JournalEntry entry) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GlassCard(
        padding: const EdgeInsets.all(16),
        onTap: () {
          // Could open detail view here
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with date and mood
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        entry.dateKey,
                        style: const TextStyle(
                            color: GlassTheme.accentOrange,
                            fontSize: 12,
                            fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        entry.title,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Tooltip(
                  message: entry.mood?.name ?? 'No mood',
                  child: Text(
                    entry.moodEmoji,
                    style: const TextStyle(fontSize: 24),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            // Content preview
            Text(
              entry.summary,
              style: const TextStyle(color: Colors.white70, fontSize: 14),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            // Tags
            if (entry.tags.isNotEmpty) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                children: entry.tags
                    .map((tag) => Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: GlassTheme.primary.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            tag,
                            style: const TextStyle(
                                color: GlassTheme.primary, fontSize: 11),
                          ),
                        ))
                    .toList(),
              ),
            ],
            // Sentiment and delete button
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  entry.sentimentEmoji,
                  style: const TextStyle(fontSize: 14),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline,
                      color: Colors.redAccent, size: 18),
                  onPressed: () => _deleteEntry(entry.id),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.edit_note,
              size: 64, color: Colors.white.withValues(alpha: 0.2)),
          const SizedBox(height: 16),
          Text(
            'Günlüğünüz boş.',
            style: TextStyle(
                color: Colors.white.withValues(alpha: 0.8),
                fontSize: 18,
                fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Text(
            'İlk kaydınızı eklemek için + butonuna tıklayın.',
            style: TextStyle(
                color: Colors.white.withValues(alpha: 0.5), fontSize: 14),
          ),
        ],
      ),
    );
  }
}
