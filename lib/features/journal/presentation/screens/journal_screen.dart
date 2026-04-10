import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../../shared/ai/gemma_service.dart';
import '../../../../shared/database/app_database.dart';
import '../../../today/presentation/providers/today_providers.dart';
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

class JournalScreen extends ConsumerStatefulWidget {
  const JournalScreen({super.key});

  @override
  ConsumerState<JournalScreen> createState() => _JournalScreenState();
}

class _JournalScreenState extends ConsumerState<JournalScreen> {
  bool _isGenerating = false;
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final entriesAsync = ref.watch(journalEntriesProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Yasam Gunlugu')),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.tertiary,
        foregroundColor: AppColors.background,
        onPressed: _isGenerating ? null : _generateForCurrentMonth,
        child: _isGenerating
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.background,
                ),
              )
            : const Icon(Icons.auto_awesome),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Search bar
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.sm,
              ),
              child: TextField(
                style: AppTextStyles.bodyMedium,
                decoration: InputDecoration(
                  hintText: 'Ay ara...',
                  hintStyle: AppTextStyles.bodySmall,
                  prefixIcon: Icon(Icons.search,
                      color: AppColors.textTertiary),
                  filled: true,
                  fillColor: AppColors.surfaceLow,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
                onChanged: (v) => setState(() => _searchQuery = v.toLowerCase()),
              ),
            ),

            Expanded(
              child: entriesAsync.when(
                loading: () =>
                    const Center(child: CircularProgressIndicator()),
                error: (e, _) => Center(child: Text('Hata: $e')),
                data: (entries) {
                  final filtered = _searchQuery.isEmpty
                      ? entries
                      : entries.where((e) {
                          final name =
                              _monthNames[e.month].toLowerCase();
                          return name.contains(_searchQuery) ||
                              '${e.year}'.contains(_searchQuery);
                        }).toList();

                  if (filtered.isEmpty) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        child: GlassCard(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.auto_stories,
                                  size: 48,
                                  color: AppColors.textTertiary),
                              const SizedBox(height: AppSpacing.md),
                              Text(
                                'Henuz hikaye olusturulmadi.\nSag alttaki butona dokunarak bu ayin hikayesini olustur.',
                                style: AppTextStyles.bodyMedium,
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg,
                      vertical: AppSpacing.sm,
                    ),
                    itemCount: filtered.length,
                    itemBuilder: (_, i) =>
                        _JournalCard(entry: filtered[i]),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _generateForCurrentMonth() async {
    setState(() => _isGenerating = true);

    try {
      final now = DateTime.now();
      final userId = await ref.read(currentUserIdProvider.future);
      final dao = ref.read(journalDaoProvider);

      // Check if entry already exists
      final existing = await dao.getEntry(userId, now.year, now.month);
      if (existing != null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                  '${_monthNames[now.month]} ${now.year} icin hikaye zaten mevcut.'),
            ),
          );
        }
        return;
      }

      final prompt =
          'Kullanicinin ${_monthNames[now.month]} ${now.year} ayina ait '
          'yasam verilerini ozetle ve kisa bir narratif hikaye yaz. '
          'Motivasyon verici ve icgorulu bir ton kullan.';

      final narrative = await GemmaService.instance.generate(prompt);

      await dao.insertEntry(
        JournalEntriesCompanion.insert(
          userId: userId,
          year: now.year,
          month: now.month,
          narrative: narrative,
          createdAt: DateTime.now().toUtc(),
        ),
      );

      ref.invalidate(journalEntriesProvider);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Hikaye olusturulamadi')),
        );
      }
    } finally {
      if (mounted) setState(() => _isGenerating = false);
    }
  }
}

class _JournalCard extends StatelessWidget {
  const _JournalCard({required this.entry});

  final JournalEntry entry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: GlassCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.calendar_month,
                    size: 18, color: AppColors.tertiary),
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
              maxLines: 6,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
