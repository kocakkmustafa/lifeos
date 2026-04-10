import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../../shared/database/app_database.dart';
import '../providers/journal_providers.dart';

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

class JournalSearchScreen extends ConsumerStatefulWidget {
  const JournalSearchScreen({super.key});

  @override
  ConsumerState<JournalSearchScreen> createState() =>
      _JournalSearchScreenState();
}

class _JournalSearchScreenState
    extends ConsumerState<JournalSearchScreen> {
  String _query = '';
  int? _filterYear;
  int? _filterMonth;

  @override
  Widget build(BuildContext context) {
    final entriesAsync = ref.watch(journalEntriesProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Gunluk Ara')),
      body: SafeArea(
        child: Column(
          children: [
            // Search field
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.sm,
              ),
              child: TextField(
                style: AppTextStyles.bodyMedium,
                decoration: InputDecoration(
                  hintText: 'Anahtar kelime ara...',
                  hintStyle: AppTextStyles.bodySmall,
                  prefixIcon:
                      Icon(Icons.search, color: AppColors.textTertiary),
                  filled: true,
                  fillColor: AppColors.surfaceLow,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
                onChanged: (v) => setState(() => _query = v.toLowerCase()),
              ),
            ),

            // Filters row
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              child: Row(
                children: [
                  // Year filter
                  Expanded(
                    child: GlassCard(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                        vertical: AppSpacing.xs,
                      ),
                      child: DropdownButton<int?>(
                        value: _filterYear,
                        isExpanded: true,
                        dropdownColor: AppColors.surface,
                        underline: const SizedBox.shrink(),
                        hint: Text('Yil', style: AppTextStyles.bodySmall),
                        style: AppTextStyles.bodyMedium,
                        items: [
                          const DropdownMenuItem(
                              value: null, child: Text('Tum yillar')),
                          for (var y = DateTime.now().year;
                              y >= 2020;
                              y--)
                            DropdownMenuItem(value: y, child: Text('$y')),
                        ],
                        onChanged: (v) => setState(() => _filterYear = v),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  // Month filter
                  Expanded(
                    child: GlassCard(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                        vertical: AppSpacing.xs,
                      ),
                      child: DropdownButton<int?>(
                        value: _filterMonth,
                        isExpanded: true,
                        dropdownColor: AppColors.surface,
                        underline: const SizedBox.shrink(),
                        hint: Text('Ay', style: AppTextStyles.bodySmall),
                        style: AppTextStyles.bodyMedium,
                        items: [
                          const DropdownMenuItem(
                              value: null, child: Text('Tum aylar')),
                          for (var m = 1; m <= 12; m++)
                            DropdownMenuItem(
                                value: m, child: Text(_monthNames[m])),
                        ],
                        onChanged: (v) => setState(() => _filterMonth = v),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            // Results
            Expanded(
              child: entriesAsync.when(
                loading: () =>
                    const Center(child: CircularProgressIndicator()),
                error: (e, _) => Center(child: Text('Hata: $e')),
                data: (entries) {
                  var filtered = entries;

                  if (_query.isNotEmpty) {
                    filtered = filtered
                        .where((e) =>
                            e.narrative.toLowerCase().contains(_query))
                        .toList();
                  }

                  if (_filterYear != null) {
                    filtered = filtered
                        .where((e) => e.year == _filterYear)
                        .toList();
                  }

                  if (_filterMonth != null) {
                    filtered = filtered
                        .where((e) => e.month == _filterMonth)
                        .toList();
                  }

                  if (filtered.isEmpty) {
                    return Center(
                      child: Text(
                        'Sonuc bulunamadi',
                        style: AppTextStyles.bodyMedium,
                      ),
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.lg),
                    itemCount: filtered.length,
                    itemBuilder: (_, i) => _SearchResultCard(
                      entry: filtered[i],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SearchResultCard extends StatelessWidget {
  const _SearchResultCard({required this.entry});

  final JournalEntry entry;

  @override
  Widget build(BuildContext context) {
    final preview = entry.narrative.length > 120
        ? '${entry.narrative.substring(0, 120)}...'
        : entry.narrative;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: GlassCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.calendar_month,
                    size: 14, color: AppColors.tertiary),
                const SizedBox(width: AppSpacing.xs),
                Text(
                  '${_monthNames[entry.month]} ${entry.year}',
                  style: AppTextStyles.titleSmall
                      .copyWith(color: AppColors.tertiary),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              preview,
              style: AppTextStyles.bodyMedium,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
