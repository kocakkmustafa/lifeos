import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/features/home/domain/aggregators/strategic_aggregator.dart';
import 'package:lifeos/features/home/domain/models/strategic_models.dart';
import 'package:lifeos/features/journal/domain/models/journal_entry.dart';
import 'package:lifeos/features/journal/domain/providers/journal_provider.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/theme/glass_theme.dart';
import 'package:lifeos/shared/widgets/module_empty_state.dart';

/// JournalScreen — Birebir Stitch implementation.
///
/// Two layouts switched by [Brightness]:
///   - Dark  → Night Pulse "NIGHTLY SYNC" (lime / violet on pure black)
///   - Light → LUMINA "Reflect. Process. Evolve." (deep purple on soft surface)
///
/// Live data is sourced from:
///   - [journalProvider] → Hive-backed list of journal entries, search + mood filters.
///   - [strategicSummaryProvider] → AI Z-Report sidebar metrics (life / health / finance).
/// All taps route through GoRouter — `/ai-journal` for new entries and
/// `/today/mood` for the mood tracker.
class JournalScreen extends ConsumerWidget {
  const JournalScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final journalState = ref.watch(journalProvider);
    final summaryAsync = ref.watch(strategicSummaryProvider);

    return Container(
      decoration: isDark
          ? const BoxDecoration(color: Color(0xFF000000))
          : GlassTheme.lightBackgroundGradientDecoration,
      child: SafeArea(
        bottom: false,
        child: summaryAsync.when(
          loading: () => Center(
            child: CircularProgressIndicator(
              color: isDark ? GlassTheme.primary : GlassTheme.lightPrimary,
              strokeWidth: 2,
            ),
          ),
          error: (_, __) => ModuleEmptyState(
            icon: Icons.edit_note,
            title: 'Günlük yüklenemedi',
            subtitle:
                'Veriler yüklenirken bir sorun oluştu. Lütfen tekrar deneyin.',
            ctaLabel: 'Tekrar Dene',
            accentColor:
                isDark ? GlassTheme.primary : GlassTheme.lightPrimary,
            onCtaTap: () => ref.invalidate(strategicSummaryProvider),
          ),
          data: (summary) => isDark
              ? _NightPulseJournal(
                  summary: summary,
                  state: journalState,
                  ref: ref,
                )
              : _LuminaJournal(
                  summary: summary,
                  state: journalState,
                  ref: ref,
                ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  Shared helpers
// ─────────────────────────────────────────────────────────────────────────────

const _moodOrder = <JournalMood>[
  JournalMood.veryBad,
  JournalMood.bad,
  JournalMood.neutral,
  JournalMood.good,
  JournalMood.veryGood,
];

String _moodEmojiOf(JournalMood m) {
  switch (m) {
    case JournalMood.veryBad:
      return '😢';
    case JournalMood.bad:
      return '😔';
    case JournalMood.neutral:
      return '😐';
    case JournalMood.good:
      return '😊';
    case JournalMood.veryGood:
      return '😄';
  }
}

String _moodLabelOf(JournalMood m) {
  switch (m) {
    case JournalMood.veryBad:
      return 'Low';
    case JournalMood.bad:
      return 'Down';
    case JournalMood.neutral:
      return 'Calm';
    case JournalMood.good:
      return 'Good';
    case JournalMood.veryGood:
      return 'Peak';
  }
}

String _formatEntryDate(DateTime date) {
  const months = [
    'JAN', 'FEB', 'MAR', 'APR', 'MAY', 'JUN',
    'JUL', 'AUG', 'SEP', 'OCT', 'NOV', 'DEC',
  ];
  return '${months[date.month - 1]} ${date.day.toString().padLeft(2, '0')}';
}

// ─────────────────────────────────────────────────────────────────────────────
//  NIGHT PULSE  —  dark "NIGHTLY SYNC"
// ─────────────────────────────────────────────────────────────────────────────
class _NightPulseJournal extends StatelessWidget {
  final StrategicSummary summary;
  final JournalState state;
  final WidgetRef ref;
  const _NightPulseJournal({
    required this.summary,
    required this.state,
    required this.ref,
  });

  @override
  Widget build(BuildContext context) {
    final entries = state.filteredEntries;

    return CustomScrollView(
      slivers: [
        SliverPersistentHeader(
          pinned: true,
          delegate: _NightPulseAppBar(),
        ),

        // Hero
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
            child: _NightPulseHero(summary: summary),
          ),
        ),

        // Search + mood filter row
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
            child: _NightPulseSearchAndFilters(
              state: state,
              onSearch: (q) =>
                  ref.read(journalProvider.notifier).searchEntries(q),
              onMood: (m) =>
                  ref.read(journalProvider.notifier).filterByMood(m),
              onClear: () =>
                  ref.read(journalProvider.notifier).clearFilters(),
            ),
          ),
        ),

        // AI Z-Report panel
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
            child: _NightPulseZReport(summary: summary),
          ),
        ),

        // New entry CTA
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
            child: _NightPulseNewEntryCta(
              onTap: () => context.push('/ai-journal'),
            ),
          ),
        ),

        // "STREAM" label
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 28, 24, 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'INPUT STREAM',
                  style: GlassTheme.manrope(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: GlassTheme.textSecondary,
                    letterSpacing: 2.0,
                  ),
                ),
                Text(
                  '${entries.length} ENTRIES',
                  style: GlassTheme.manrope(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: GlassTheme.primary,
                    letterSpacing: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ),

        // Entry list
        if (entries.isEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
              child: _NightPulseEmpty(
                onTap: () => context.push('/ai-journal'),
              ),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 0),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, i) {
                  final entry = entries[i];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: _NightPulseEntryCard(
                      entry: entry,
                      onDelete: () => _confirmDelete(context, entry),
                    ),
                  );
                },
                childCount: entries.length,
              ),
            ),
          ),

        const SliverPadding(padding: EdgeInsets.only(bottom: 140)),
      ],
    );
  }

  void _confirmDelete(BuildContext context, JournalEntry entry) {
    final l10n = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1F1F1F),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: Color(0x0DFFFFFF)),
        ),
        title: Text(
          l10n.deleteEntryTitle,
          style: GlassTheme.manrope(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: Colors.white,
          ),
        ),
        content: Text(
          l10n.deleteEntryConfirm,
          style: GlassTheme.manrope(
            fontSize: 13,
            color: GlassTheme.textSecondary,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.cancel,
                style: const TextStyle(color: GlassTheme.textSecondary)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              ref.read(journalProvider.notifier).deleteEntry(entry.id);
            },
            child: Text(l10n.delete,
                style: const TextStyle(color: Color(0xFFFFB4AB))),
          ),
        ],
      ),
    );
  }
}

class _NightPulseAppBar extends SliverPersistentHeaderDelegate {
  @override
  double get minExtent => 64;
  @override
  double get maxExtent => 64;

  @override
  Widget build(
      BuildContext context, double shrinkOffset, bool overlapsContent) {
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          height: 64,
          color: Colors.black.withValues(alpha: 0.8),
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.bubble_chart,
                      color: GlassTheme.primary, size: 24),
                  const SizedBox(width: 12),
                  Text(
                    'NEON_OS',
                    style: GlassTheme.manrope(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      color: GlassTheme.primary,
                      letterSpacing: 3.0,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: GlassTheme.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(99),
                      border: Border.all(
                        color: GlassTheme.primary.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Text(
                      'JOURNAL',
                      style: GlassTheme.manrope(
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                        color: GlassTheme.primary,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ),
                ],
              ),
              GestureDetector(
                onTap: () => context.push('/settings'),
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: GlassTheme.primary.withValues(alpha: 0.3),
                      width: 2,
                    ),
                  ),
                  child: const Icon(Icons.person_outline,
                      color: GlassTheme.primary, size: 20),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  bool shouldRebuild(covariant SliverPersistentHeaderDelegate oldDelegate) =>
      false;
}

class _NightPulseHero extends StatelessWidget {
  final StrategicSummary summary;
  const _NightPulseHero({required this.summary});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: GlassTheme.pillDecoration(),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: GlassTheme.primary,
                  boxShadow: [
                    BoxShadow(
                      color: GlassTheme.primary.withValues(alpha: 0.8),
                      blurRadius: 8,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'SYSTEM STATUS: SYNCHRONIZING',
                style: GlassTheme.manrope(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: GlassTheme.textSecondary,
                  letterSpacing: 2.0,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        RichText(
          text: TextSpan(
            style: GlassTheme.manrope(
              fontSize: 52,
              fontWeight: FontWeight.w900,
              color: Colors.white,
              letterSpacing: -2.0,
              height: 0.95,
            ),
            children: [
              const TextSpan(text: 'NIGHTLY\n'),
              TextSpan(
                text: 'SYNC',
                style: GlassTheme.manrope(
                  fontSize: 52,
                  fontWeight: FontWeight.w900,
                  color: GlassTheme.primary,
                  letterSpacing: -2.0,
                  height: 0.95,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'Stream of consciousness mapping active. Aligning neural patterns with the kinetic void.',
          style: GlassTheme.manrope(
            fontSize: 13,
            color: GlassTheme.textSecondary,
            height: 1.5,
          ),
        ),
      ],
    );
  }
}

class _NightPulseSearchAndFilters extends StatelessWidget {
  final JournalState state;
  final ValueChanged<String> onSearch;
  final ValueChanged<JournalMood?> onMood;
  final VoidCallback onClear;
  const _NightPulseSearchAndFilters({
    required this.state,
    required this.onSearch,
    required this.onMood,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    final selected = state.moodFilter;
    final hasActive =
        selected != null || (state.searchQuery ?? '').isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          decoration: GlassTheme.glassPanel(radius: 16),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Row(
            children: [
              const Icon(Icons.search,
                  color: GlassTheme.textSecondary, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  onChanged: onSearch,
                  style: GlassTheme.manrope(
                    fontSize: 14,
                    color: Colors.white,
                  ),
                  decoration: InputDecoration(
                    isCollapsed: true,
                    border: InputBorder.none,
                    hintText: 'Search memory fragments…',
                    hintStyle: GlassTheme.manrope(
                      fontSize: 14,
                      color: GlassTheme.textTertiary,
                    ),
                    contentPadding:
                        const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
              if (hasActive)
                GestureDetector(
                  onTap: onClear,
                  child: const Icon(Icons.close,
                      color: GlassTheme.textTertiary, size: 18),
                ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _moodChip(
                label: 'ALL',
                emoji: '✦',
                isSelected: selected == null,
                onTap: () => onMood(null),
              ),
              const SizedBox(width: 8),
              for (final m in _moodOrder) ...[
                _moodChip(
                  label: _moodLabelOf(m).toUpperCase(),
                  emoji: _moodEmojiOf(m),
                  isSelected: selected == m,
                  onTap: () => onMood(selected == m ? null : m),
                ),
                const SizedBox(width: 8),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _moodChip({
    required String label,
    required String emoji,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected
              ? GlassTheme.primary.withValues(alpha: 0.14)
              : const Color(0xFF1F1F1F),
          borderRadius: BorderRadius.circular(99),
          border: Border.all(
            color: isSelected
                ? GlassTheme.primary.withValues(alpha: 0.5)
                : const Color(0x0DFFFFFF),
            width: 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: GlassTheme.primary.withValues(alpha: 0.25),
                    blurRadius: 16,
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 14)),
            const SizedBox(width: 6),
            Text(
              label,
              style: GlassTheme.manrope(
                fontSize: 10,
                fontWeight: FontWeight.w800,
                color:
                    isSelected ? GlassTheme.primary : GlassTheme.textSecondary,
                letterSpacing: 1.2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NightPulseZReport extends StatelessWidget {
  final StrategicSummary summary;
  const _NightPulseZReport({required this.summary});

  @override
  Widget build(BuildContext context) {
    final score = summary.lifeScore.currentScore.toDouble();
    final alignPct = (score / 100).clamp(0.0, 1.0);
    final alignPctInt = (alignPct * 100).round();
    final tip = summary.life.aiSuggestions.isNotEmpty
        ? summary.life.aiSuggestions.first
        : summary.life.coachingSentence;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1F1F1F),
        borderRadius: BorderRadius.circular(20),
        border: const Border(
          left: BorderSide(color: GlassTheme.primary, width: 4),
        ),
        boxShadow: GlassTheme.neonGlowPrimary,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'AI Z-REPORT',
                style: GlassTheme.manrope(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                  letterSpacing: 0.4,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: GlassTheme.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(99),
                  border: Border.all(
                    color: GlassTheme.primary.withValues(alpha: 0.2),
                  ),
                ),
                child: Text(
                  'v2.4.0',
                  style: GlassTheme.manrope(
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                    color: GlassTheme.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'TRAJECTORY ALIGNMENT',
                style: GlassTheme.manrope(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: GlassTheme.textSecondary,
                  letterSpacing: 1.5,
                ),
              ),
              Text(
                '$alignPctInt%',
                style: GlassTheme.manrope(
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                  color: GlassTheme.primaryDim,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              value: alignPct,
              minHeight: 4,
              backgroundColor: const Color(0xFF353535),
              valueColor:
                  const AlwaysStoppedAnimation(GlassTheme.primary),
            ),
          ),
          const SizedBox(height: 22),
          Text(
            'BIO-RHYTHMS',
            style: GlassTheme.manrope(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: GlassTheme.textSecondary,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _statTile(
                  label: 'ADHERENCE',
                  value:
                      '${summary.health.totalAdherenceScore}/35',
                  accent: GlassTheme.secondary,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _statTile(
                  label: 'NET FLOW',
                  value:
                      '${summary.finance.todayChange >= 0 ? '+' : ''}${summary.finance.todayChange.toStringAsFixed(1)}%',
                  accent: GlassTheme.primaryDim,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: GlassTheme.primary.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: GlassTheme.primary.withValues(alpha: 0.2),
              ),
            ),
            child: Text(
              '"$tip"',
              style: GlassTheme.manrope(
                fontSize: 12,
                color: GlassTheme.textSecondary,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _statTile({
    required String label,
    required String value,
    required Color accent,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0x0DFFFFFF)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: GlassTheme.manrope(
              fontSize: 9,
              fontWeight: FontWeight.w700,
              color: GlassTheme.textSecondary,
              letterSpacing: 1.0,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: GlassTheme.manrope(
              fontSize: 17,
              fontWeight: FontWeight.w900,
              color: accent,
            ),
          ),
        ],
      ),
    );
  }
}

class _NightPulseNewEntryCta extends StatelessWidget {
  final VoidCallback onTap;
  const _NightPulseNewEntryCta({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        decoration: BoxDecoration(
          color: GlassTheme.primary,
          borderRadius: BorderRadius.circular(99),
          boxShadow: [
            BoxShadow(
              color: GlassTheme.primary.withValues(alpha: 0.4),
              blurRadius: 30,
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.bolt, color: Color(0xFF161E00), size: 22),
            const SizedBox(width: 10),
            Text(
              'OFFLOAD NEURAL STATE',
              style: GlassTheme.manrope(
                fontSize: 13,
                fontWeight: FontWeight.w900,
                color: const Color(0xFF161E00),
                letterSpacing: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NightPulseEntryCard extends StatelessWidget {
  final JournalEntry entry;
  final VoidCallback onDelete;
  const _NightPulseEntryCard({
    required this.entry,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: GlassTheme.glassPanel(radius: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                _formatEntryDate(entry.date),
                style: GlassTheme.manrope(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  color: GlassTheme.primary,
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(width: 10),
              Container(
                width: 4,
                height: 4,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: GlassTheme.textTertiary,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                entry.sentiment.toUpperCase(),
                style: GlassTheme.manrope(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: GlassTheme.textSecondary,
                  letterSpacing: 1.2,
                ),
              ),
              const Spacer(),
              if (entry.mood != null)
                Text(
                  _moodEmojiOf(entry.mood!),
                  style: const TextStyle(fontSize: 20),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            entry.title.isEmpty ? 'Untitled fragment' : entry.title,
            style: GlassTheme.manrope(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: Colors.white,
              height: 1.2,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 8),
          Text(
            entry.summary,
            style: GlassTheme.manrope(
              fontSize: 13,
              color: GlassTheme.textSecondary,
              height: 1.5,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          if (entry.tags.isNotEmpty) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final t in entry.tags)
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: GlassTheme.secondary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(99),
                      border: Border.all(
                        color:
                            GlassTheme.secondary.withValues(alpha: 0.25),
                      ),
                    ),
                    child: Text(
                      '#$t',
                      style: GlassTheme.manrope(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: GlassTheme.secondary,
                        letterSpacing: 0.4,
                      ),
                    ),
                  ),
              ],
            ),
          ],
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              GestureDetector(
                onTap: onDelete,
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: const Color(0x14FFB4AB),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.delete_outline,
                    color: Color(0xFFFFB4AB),
                    size: 16,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _NightPulseEmpty extends StatelessWidget {
  final VoidCallback onTap;
  const _NightPulseEmpty({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: GlassTheme.glassPanel(radius: 20),
      child: Column(
        children: [
          Icon(
            Icons.edit_note,
            size: 56,
            color: GlassTheme.primary.withValues(alpha: 0.6),
          ),
          const SizedBox(height: 16),
          Text(
            'NEURAL BUFFER EMPTY',
            style: GlassTheme.manrope(
              fontSize: 14,
              fontWeight: FontWeight.w900,
              color: Colors.white,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'No entries yet. Begin offloading your current state.',
            textAlign: TextAlign.center,
            style: GlassTheme.manrope(
              fontSize: 12,
              color: GlassTheme.textSecondary,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 18),
          GestureDetector(
            onTap: onTap,
            child: Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 18, vertical: 12),
              decoration: BoxDecoration(
                color: GlassTheme.primary.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(99),
                border: Border.all(
                  color: GlassTheme.primary.withValues(alpha: 0.4),
                ),
              ),
              child: Text(
                'CREATE FIRST ENTRY',
                style: GlassTheme.manrope(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: GlassTheme.primary,
                  letterSpacing: 1.2,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  LUMINA  —  light "Reflect. Process. Evolve."
// ─────────────────────────────────────────────────────────────────────────────
class _LuminaJournal extends StatelessWidget {
  final StrategicSummary summary;
  final JournalState state;
  final WidgetRef ref;
  const _LuminaJournal({
    required this.summary,
    required this.state,
    required this.ref,
  });

  @override
  Widget build(BuildContext context) {
    final entries = state.filteredEntries;

    return CustomScrollView(
      slivers: [
        SliverPersistentHeader(
          pinned: true,
          delegate: _LuminaAppBar(),
        ),

        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
            child: _LuminaHeader(),
          ),
        ),

        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 28, 24, 0),
            child: _LuminaSearchAndFilters(
              state: state,
              onSearch: (q) =>
                  ref.read(journalProvider.notifier).searchEntries(q),
              onMood: (m) =>
                  ref.read(journalProvider.notifier).filterByMood(m),
              onClear: () =>
                  ref.read(journalProvider.notifier).clearFilters(),
            ),
          ),
        ),

        // AI insight card
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
            child: _LuminaInsightCard(summary: summary),
          ),
        ),

        // Biometric + Finance quick cards
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
            child: Row(
              children: [
                Expanded(
                  child: _LuminaMiniCard(
                    icon: Icons.monitor_heart,
                    title: 'Biometric',
                    accent: GlassTheme.lightSecondary,
                    value:
                        '${summary.health.totalAdherenceScore}/35',
                    subtitle: 'Adherence',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _LuminaMiniCard(
                    icon: Icons.payments,
                    title: 'Financial',
                    accent: GlassTheme.lightPrimary,
                    value:
                        '${summary.finance.todayChange >= 0 ? '+' : ''}${summary.finance.todayChange.toStringAsFixed(1)}%',
                    subtitle: 'Net flow',
                  ),
                ),
              ],
            ),
          ),
        ),

        // New entry CTA
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
            child: _LuminaNewEntryCta(
              onTap: () => context.push('/ai-journal'),
            ),
          ),
        ),

        // Reflections label
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 28, 24, 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Reflections',
                  style: GlassTheme.manrope(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: GlassTheme.lightOnSurface,
                    letterSpacing: -0.4,
                  ),
                ),
                Text(
                  '${entries.length} entries',
                  style: GlassTheme.manrope(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: GlassTheme.lightPrimary,
                  ),
                ),
              ],
            ),
          ),
        ),

        if (entries.isEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
              child: _LuminaEmpty(
                onTap: () => context.push('/ai-journal'),
              ),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 0),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, i) {
                  final entry = entries[i];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: _LuminaEntryCard(
                      entry: entry,
                      onDelete: () => _confirmDelete(context, entry),
                    ),
                  );
                },
                childCount: entries.length,
              ),
            ),
          ),

        const SliverPadding(padding: EdgeInsets.only(bottom: 140)),
      ],
    );
  }

  void _confirmDelete(BuildContext context, JournalEntry entry) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: Text(
          'Delete Entry?',
          style: GlassTheme.manrope(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: GlassTheme.lightOnSurface,
          ),
        ),
        content: Text(
          'Bu kaydı silmek istediğinizden emin misiniz?',
          style: GlassTheme.manrope(
            fontSize: 13,
            color: GlassTheme.lightOnSurfaceVariant,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('İptal'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              ref.read(journalProvider.notifier).deleteEntry(entry.id);
            },
            child: const Text('Sil',
                style: TextStyle(color: GlassTheme.lightTertiary)),
          ),
        ],
      ),
    );
  }
}

class _LuminaAppBar extends SliverPersistentHeaderDelegate {
  @override
  double get minExtent => 64;
  @override
  double get maxExtent => 64;

  @override
  Widget build(
      BuildContext context, double shrinkOffset, bool overlapsContent) {
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          height: 64,
          color: Colors.white.withValues(alpha: 0.7),
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: GlassTheme.lightCard,
                    ),
                    child: const Icon(
                      Icons.auto_awesome,
                      color: GlassTheme.lightPrimary,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'LUMINA',
                    style: GlassTheme.manrope(
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      color: GlassTheme.lightPrimary,
                      letterSpacing: -0.4,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'Journal',
                    style: GlassTheme.manrope(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: GlassTheme.lightOnSurfaceVariant,
                    ),
                  ),
                ],
              ),
              GestureDetector(
                onTap: () => context.push('/settings'),
                child: const Padding(
                  padding: EdgeInsets.all(8),
                  child: Icon(
                    Icons.settings_outlined,
                    color: GlassTheme.lightOnSurfaceVariant,
                    size: 24,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  bool shouldRebuild(covariant SliverPersistentHeaderDelegate oldDelegate) =>
      false;
}

class _LuminaHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'DAILY ALIGNMENT',
          style: GlassTheme.manrope(
            fontSize: 12,
            fontWeight: FontWeight.w800,
            color: GlassTheme.lightPrimary,
            letterSpacing: 0.6,
          ),
        ),
        const SizedBox(height: 10),
        RichText(
          text: TextSpan(
            style: GlassTheme.manrope(
              fontSize: 40,
              fontWeight: FontWeight.w900,
              color: GlassTheme.lightOnSurface,
              letterSpacing: -1.2,
              height: 1.05,
            ),
            children: [
              const TextSpan(text: 'Reflect. Process. '),
              TextSpan(
                text: 'Evolve.',
                style: GlassTheme.manrope(
                  fontSize: 40,
                  fontWeight: FontWeight.w900,
                  color: GlassTheme.lightPrimary,
                  letterSpacing: -1.2,
                  height: 1.05,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'Your Z-Report bridge. Share your day, and let Lumina distill your thoughts into actionable insights.',
          style: GlassTheme.manrope(
            fontSize: 14,
            color: GlassTheme.lightOnSurfaceVariant,
            height: 1.5,
          ),
        ),
      ],
    );
  }
}

class _LuminaSearchAndFilters extends StatelessWidget {
  final JournalState state;
  final ValueChanged<String> onSearch;
  final ValueChanged<JournalMood?> onMood;
  final VoidCallback onClear;
  const _LuminaSearchAndFilters({
    required this.state,
    required this.onSearch,
    required this.onMood,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    final selected = state.moodFilter;
    final hasActive =
        selected != null || (state.searchQuery ?? '').isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: GlassTheme.lightOutlineVariant.withValues(alpha: 0.4),
            ),
            boxShadow: [
              BoxShadow(
                color: GlassTheme.lightPrimary.withValues(alpha: 0.05),
                blurRadius: 24,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
          child: Row(
            children: [
              const Icon(Icons.search,
                  color: GlassTheme.lightOnSurfaceVariant, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  onChanged: onSearch,
                  style: GlassTheme.manrope(
                    fontSize: 14,
                    color: GlassTheme.lightOnSurface,
                  ),
                  decoration: InputDecoration(
                    isCollapsed: true,
                    border: InputBorder.none,
                    hintText: 'Search reflections…',
                    hintStyle: GlassTheme.manrope(
                      fontSize: 14,
                      color: GlassTheme.lightOutline,
                    ),
                    contentPadding:
                        const EdgeInsets.symmetric(vertical: 16),
                  ),
                ),
              ),
              if (hasActive)
                GestureDetector(
                  onTap: onClear,
                  child: const Icon(Icons.close,
                      color: GlassTheme.lightOnSurfaceVariant, size: 18),
                ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _moodChip(
                label: 'All',
                emoji: '✦',
                isSelected: selected == null,
                onTap: () => onMood(null),
              ),
              const SizedBox(width: 8),
              for (final m in _moodOrder) ...[
                _moodChip(
                  label: _moodLabelOf(m),
                  emoji: _moodEmojiOf(m),
                  isSelected: selected == m,
                  onTap: () => onMood(selected == m ? null : m),
                ),
                const SizedBox(width: 8),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _moodChip({
    required String label,
    required String emoji,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? GlassTheme.lightPrimary : Colors.white,
          borderRadius: BorderRadius.circular(99),
          border: Border.all(
            color: isSelected
                ? GlassTheme.lightPrimary
                : GlassTheme.lightOutlineVariant.withValues(alpha: 0.5),
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: GlassTheme.lightPrimary.withValues(alpha: 0.25),
                    blurRadius: 16,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 14)),
            const SizedBox(width: 6),
            Text(
              label,
              style: GlassTheme.manrope(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: isSelected
                    ? Colors.white
                    : GlassTheme.lightOnSurface,
                letterSpacing: 0.2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LuminaInsightCard extends StatelessWidget {
  final StrategicSummary summary;
  const _LuminaInsightCard({required this.summary});

  @override
  Widget build(BuildContext context) {
    final tip = summary.life.aiSuggestions.isNotEmpty
        ? summary.life.aiSuggestions.first
        : summary.life.coachingSentence;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            GlassTheme.lightPrimary.withValues(alpha: 0.12),
            GlassTheme.lightPrimaryFixed.withValues(alpha: 0.12),
          ],
        ),
        borderRadius: BorderRadius.circular(32),
        border: Border.all(
          color: GlassTheme.lightPrimary.withValues(alpha: 0.08),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: GlassTheme.lightPrimary.withValues(alpha: 0.14),
                ),
                child: const Icon(
                  Icons.auto_awesome,
                  color: GlassTheme.lightPrimary,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'Lumina Insight',
                style: GlassTheme.manrope(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: GlassTheme.lightOnSurface,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.7),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '"$tip"',
              style: GlassTheme.manrope(
                fontSize: 13,
                color: GlassTheme.lightOnSurface,
                height: 1.55,
              ).copyWith(fontStyle: FontStyle.italic),
            ),
          ),
          const SizedBox(height: 14),
          GestureDetector(
            onTap: () => context.push('/today/mood'),
            child: Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(99),
                boxShadow: [
                  BoxShadow(
                    color:
                        GlassTheme.lightPrimary.withValues(alpha: 0.1),
                    blurRadius: 12,
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.mood,
                      color: GlassTheme.lightPrimary, size: 18),
                  const SizedBox(width: 8),
                  Text(
                    'LOG MOOD',
                    style: GlassTheme.manrope(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: GlassTheme.lightPrimary,
                      letterSpacing: 1.2,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LuminaMiniCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final Color accent;
  final String value;
  final String subtitle;
  const _LuminaMiniCard({
    required this.icon,
    required this.title,
    required this.accent,
    required this.value,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: GlassTheme.lightPrimary.withValues(alpha: 0.05),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: accent.withValues(alpha: 0.12),
                ),
                child: Icon(icon, color: accent, size: 18),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: GlassTheme.manrope(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: GlassTheme.lightOnSurfaceVariant,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            value,
            style: GlassTheme.manrope(
              fontSize: 24,
              fontWeight: FontWeight.w900,
              color: accent,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: GlassTheme.manrope(
              fontSize: 11,
              color: GlassTheme.lightOnSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _LuminaNewEntryCta extends StatelessWidget {
  final VoidCallback onTap;
  const _LuminaNewEntryCta({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        decoration: BoxDecoration(
          color: GlassTheme.lightPrimary,
          borderRadius: BorderRadius.circular(99),
          boxShadow: [
            BoxShadow(
              color: GlassTheme.lightPrimary.withValues(alpha: 0.25),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.add_circle_outline,
                color: Colors.white, size: 22),
            const SizedBox(width: 10),
            Text(
              'NEW REFLECTION',
              style: GlassTheme.manrope(
                fontSize: 13,
                fontWeight: FontWeight.w900,
                color: Colors.white,
                letterSpacing: 1.2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LuminaEntryCard extends StatelessWidget {
  final JournalEntry entry;
  final VoidCallback onDelete;
  const _LuminaEntryCard({
    required this.entry,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: GlassTheme.lightPrimary.withValues(alpha: 0.06),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: GlassTheme.lightPrimary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  _formatEntryDate(entry.date),
                  style: GlassTheme.manrope(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: GlassTheme.lightPrimary,
                    letterSpacing: 1.0,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                entry.sentiment,
                style: GlassTheme.manrope(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: GlassTheme.lightOnSurfaceVariant,
                ),
              ),
              const Spacer(),
              if (entry.mood != null)
                Text(
                  _moodEmojiOf(entry.mood!),
                  style: const TextStyle(fontSize: 22),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            entry.title.isEmpty ? 'Untitled reflection' : entry.title,
            style: GlassTheme.manrope(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: GlassTheme.lightOnSurface,
              letterSpacing: -0.3,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 8),
          Text(
            entry.summary,
            style: GlassTheme.manrope(
              fontSize: 13,
              color: GlassTheme.lightOnSurfaceVariant,
              height: 1.5,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          if (entry.tags.isNotEmpty) ...[
            const SizedBox(height: 14),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final t in entry.tags)
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: GlassTheme.lightSecondary
                          .withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Text(
                      '#$t',
                      style: GlassTheme.manrope(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: GlassTheme.lightSecondary,
                      ),
                    ),
                  ),
              ],
            ),
          ],
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              GestureDetector(
                onTap: onDelete,
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color:
                        GlassTheme.lightTertiary.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.delete_outline,
                    color: GlassTheme.lightTertiary,
                    size: 16,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LuminaEmpty extends StatelessWidget {
  final VoidCallback onTap;
  const _LuminaEmpty({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: GlassTheme.lightOutlineVariant.withValues(alpha: 0.4),
        ),
      ),
      child: Column(
        children: [
          Icon(
            Icons.auto_stories_outlined,
            size: 56,
            color: GlassTheme.lightPrimary.withValues(alpha: 0.6),
          ),
          const SizedBox(height: 16),
          Text(
            'No reflections yet',
            style: GlassTheme.manrope(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: GlassTheme.lightOnSurface,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Share your day and Lumina will distill it into insights.',
            textAlign: TextAlign.center,
            style: GlassTheme.manrope(
              fontSize: 12,
              color: GlassTheme.lightOnSurfaceVariant,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 18),
          GestureDetector(
            onTap: onTap,
            child: Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 18, vertical: 12),
              decoration: BoxDecoration(
                color: GlassTheme.lightPrimary,
                borderRadius: BorderRadius.circular(99),
              ),
              child: Text(
                'START REFLECTING',
                style: GlassTheme.manrope(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                  letterSpacing: 1.2,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
