import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/atoms/app_card.dart';
import '../../../../core/widgets/atoms/app_progress_bar.dart';
import '../../../../core/widgets/molecules/empty_state.dart';
import '../../../../core/widgets/organisms/app_bar_custom.dart';
import '../providers/education_providers.dart';

class ReadingListScreen extends ConsumerWidget {
  const ReadingListScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final booksAsync = ref.watch(booksListProvider);
    return DefaultTabController(length: 3, child: Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBarCustom(title: 'Okuma Listesi', bottom: TabBar(
        tabs: const [Tab(text: 'Okunacak'), Tab(text: 'Okunuyor'), Tab(text: 'Bitti')],
        labelColor: AppColors.primary, unselectedLabelColor: AppColors.textTertiary, indicatorColor: AppColors.primary,
      )),
      floatingActionButton: FloatingActionButton(onPressed: () {}, child: const Icon(Icons.add)),
      body: booksAsync.when(
        data: (books) => TabBarView(children: [
          _BookList(books: books.where((b) => b.status == 'toRead').toList()),
          _BookList(books: books.where((b) => b.status == 'reading').toList()),
          _BookList(books: books.where((b) => b.status == 'completed').toList()),
        ]),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => const Center(child: Text('Hata')),
      ),
    ));
  }
}

class _BookList extends StatelessWidget {
  const _BookList({required this.books});
  final List<dynamic> books;
  @override
  Widget build(BuildContext context) {
    if (books.isEmpty) return const EmptyState(icon: Icons.menu_book, title: 'Kitap yok', actionLabel: 'Ekle');
    return ListView.builder(
      padding: AppSpacing.screenPadding,
      itemCount: books.length,
      itemBuilder: (_, i) {
        final b = books[i];
        return Padding(padding: const EdgeInsets.only(bottom: AppSpacing.xs), child: AppCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(b.title, style: AppTypography.bodyLarge),
          Text(b.author ?? '', style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary)),
          if (b.totalPages > 0) ...[
            const SizedBox(height: AppSpacing.xs),
            AppProgressBar(value: b.currentPage / b.totalPages, showLabel: true),
          ],
        ])));
      },
    );
  }
}
