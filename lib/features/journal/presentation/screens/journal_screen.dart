import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/atoms/app_card.dart';
import '../../../../core/widgets/atoms/app_text_field.dart';
import '../../../../core/widgets/molecules/empty_state.dart';
import '../providers/journal_providers.dart';
import 'journal_entry_screen.dart';

class JournalScreen extends ConsumerWidget {
  const JournalScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final entriesAsync = ref.watch(journalEntriesProvider);
    return Scaffold(
      backgroundColor: AppColors.background,
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const JournalEntryScreen())),
        child: const Icon(Icons.edit),
      ),
      body: SafeArea(child: Column(children: [
        Padding(padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.md, AppSpacing.md, AppSpacing.sm),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Gunluk', style: AppTypography.headlineLarge),
            const SizedBox(height: AppSpacing.sm),
            AppTextField(hint: 'Ara...', prefixIcon: Icons.search),
          ])),
        Expanded(child: entriesAsync.when(
          data: (entries) => entries.isEmpty
              ? const EmptyState(icon: Icons.auto_stories, title: 'Henuz yazi yok', actionLabel: 'Yaz')
              : ListView.builder(padding: AppSpacing.screenPaddingH, itemCount: entries.length, itemBuilder: (_, i) {
                  final e = entries[i];
                  return Padding(padding: const EdgeInsets.only(bottom: AppSpacing.xs), child: AppCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('${e.month}/${e.year}', style: AppTypography.labelMedium.copyWith(color: AppColors.textSecondary)),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(e.narrative, style: AppTypography.bodyMedium, maxLines: 3, overflow: TextOverflow.ellipsis),
                  ])));
                }),
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) => const Center(child: Text('Hata')),
        )),
      ])),
    );
  }
}
