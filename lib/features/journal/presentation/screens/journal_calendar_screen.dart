import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../../shared/database/app_database.dart';
import '../providers/journal_providers.dart';
import 'journal_entry_screen.dart';

const _monthNames = [
  '',
  'Ocak',
  'Subat',
  'Mart',
  'Nisan',
  'Mayis',
  'Haziran',
  'Temmuz',
  'Agustos',
  'Eylul',
  'Ekim',
  'Kasim',
  'Aralik',
];

const _dayLabels = ['Pzt', 'Sal', 'Car', 'Per', 'Cum', 'Cmt', 'Paz'];

class JournalCalendarScreen extends ConsumerStatefulWidget {
  const JournalCalendarScreen({super.key});

  @override
  ConsumerState<JournalCalendarScreen> createState() =>
      _JournalCalendarScreenState();
}

class _JournalCalendarScreenState
    extends ConsumerState<JournalCalendarScreen> {
  late DateTime _currentMonth;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _currentMonth = DateTime(now.year, now.month);
  }

  void _prevMonth() {
    setState(() {
      _currentMonth = DateTime(
        _currentMonth.year,
        _currentMonth.month - 1,
      );
    });
  }

  void _nextMonth() {
    setState(() {
      _currentMonth = DateTime(
        _currentMonth.year,
        _currentMonth.month + 1,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final entriesAsync = ref.watch(journalEntriesProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Gunluk Takvim')),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.tertiary,
        foregroundColor: AppColors.background,
        onPressed: () async {
          await Navigator.of(context).push<void>(
            MaterialPageRoute(builder: (_) => const JournalEntryScreen()),
          );
          ref.invalidate(journalEntriesProvider);
        },
        child: const Icon(Icons.add),
      ),
      body: SafeArea(
        child: entriesAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('Hata: $e')),
          data: (entries) {
            // Determine which days have entries based on month/year
            final entryMonths = <String>{};
            for (final e in entries) {
              entryMonths.add('${e.year}-${e.month}');
            }

            return Column(
              children: [
                // Month navigation
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                    vertical: AppSpacing.md,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.chevron_left,
                            color: AppColors.textPrimary),
                        onPressed: _prevMonth,
                      ),
                      Text(
                        '${_monthNames[_currentMonth.month]} ${_currentMonth.year}',
                        style: AppTextStyles.titleLarge,
                      ),
                      IconButton(
                        icon: const Icon(Icons.chevron_right,
                            color: AppColors.textPrimary),
                        onPressed: _nextMonth,
                      ),
                    ],
                  ),
                ),

                // Day of week headers
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                  child: Row(
                    children: _dayLabels
                        .map((d) => Expanded(
                              child: Center(
                                child: Text(d, style: AppTextStyles.label),
                              ),
                            ))
                        .toList(),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),

                // Calendar grid
                _CalendarGrid(
                  month: _currentMonth,
                  hasEntry: entryMonths.contains(
                    '${_currentMonth.year}-${_currentMonth.month}',
                  ),
                  onDayTap: (day) {
                    // Show entries for that day — navigate to entry screen
                    Navigator.of(context).push<void>(
                      MaterialPageRoute(
                        builder: (_) => JournalEntryScreen(
                          initialDate: DateTime(
                            _currentMonth.year,
                            _currentMonth.month,
                            day,
                          ),
                        ),
                      ),
                    );
                  },
                ),

                const SizedBox(height: AppSpacing.lg),

                // Entries for the current month
                Expanded(
                  child: _MonthEntries(
                    entries: entries,
                    year: _currentMonth.year,
                    month: _currentMonth.month,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _CalendarGrid extends StatelessWidget {
  const _CalendarGrid({
    required this.month,
    required this.hasEntry,
    required this.onDayTap,
  });

  final DateTime month;
  final bool hasEntry;
  final void Function(int day) onDayTap;

  @override
  Widget build(BuildContext context) {
    final firstDay = DateTime(month.year, month.month, 1);
    final daysInMonth =
        DateTime(month.year, month.month + 1, 0).day;
    // Monday = 1, Sunday = 7
    final startWeekday = firstDay.weekday; // 1 = Monday
    final today = DateTime.now();

    final cells = <Widget>[];

    // Empty cells before first day
    for (var i = 1; i < startWeekday; i++) {
      cells.add(const SizedBox.shrink());
    }

    // Day cells
    for (var d = 1; d <= daysInMonth; d++) {
      final isToday = today.year == month.year &&
          today.month == month.month &&
          today.day == d;

      cells.add(
        GestureDetector(
          onTap: () => onDayTap(d),
          child: Container(
            alignment: Alignment.center,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 32,
                  height: 32,
                  alignment: Alignment.center,
                  decoration: isToday
                      ? BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.primary.withValues(alpha: 0.2),
                          border:
                              Border.all(color: AppColors.primary, width: 1),
                        )
                      : null,
                  child: Text(
                    '$d',
                    style: AppTextStyles.bodySmall.copyWith(
                      color: isToday
                          ? AppColors.primary
                          : AppColors.textPrimary,
                    ),
                  ),
                ),
                if (hasEntry)
                  Container(
                    width: 4,
                    height: 4,
                    margin: const EdgeInsets.only(top: 2),
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.tertiary,
                    ),
                  ),
              ],
            ),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: GridView.count(
        crossAxisCount: 7,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        childAspectRatio: 1.0,
        children: cells,
      ),
    );
  }
}

class _MonthEntries extends StatelessWidget {
  const _MonthEntries({
    required this.entries,
    required this.year,
    required this.month,
  });

  final List<JournalEntry> entries;
  final int year;
  final int month;

  @override
  Widget build(BuildContext context) {
    final filtered = entries
        .where((e) => e.year == year && e.month == month)
        .toList();

    if (filtered.isEmpty) {
      return Center(
        child: Text(
          'Bu ay icin kayit yok',
          style: AppTextStyles.bodyMedium,
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      itemCount: filtered.length,
      itemBuilder: (_, i) {
        final entry = filtered[i];
        return Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
          child: GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.auto_stories,
                        size: 16, color: AppColors.tertiary),
                    const SizedBox(width: AppSpacing.sm),
                    Text(
                      '${_monthNames[entry.month]} ${entry.year}',
                      style: AppTextStyles.titleSmall
                          .copyWith(color: AppColors.tertiary),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  entry.narrative,
                  style: AppTextStyles.bodyMedium,
                  maxLines: 4,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
