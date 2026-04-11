import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/atoms/app_button.dart';
import '../../../../core/widgets/atoms/app_card.dart';
import '../../../../core/widgets/molecules/empty_state.dart';
import '../../../../core/widgets/organisms/app_bar_custom.dart';
import '../providers/education_providers.dart';

class FlashcardScreen extends ConsumerStatefulWidget {
  const FlashcardScreen({super.key});
  @override
  ConsumerState<FlashcardScreen> createState() => _FlashcardScreenState();
}

class _FlashcardScreenState extends ConsumerState<FlashcardScreen> {
  bool _showAnswer = false;
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final cardsAsync = ref.watch(flashcardsListProvider);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const AppBarCustom(title: 'Flashcards'),
      floatingActionButton: FloatingActionButton(onPressed: () {}, child: const Icon(Icons.add)),
      body: cardsAsync.when(
        data: (cards) {
          if (cards.isEmpty) return const EmptyState(icon: Icons.style, title: 'Kart yok', actionLabel: 'Kart Olustur');
          final card = cards[_currentIndex % cards.length];
          return Padding(padding: AppSpacing.screenPadding, child: Column(children: [
            Text('${_currentIndex + 1} / ${cards.length}', style: AppTypography.bodySmall),
            const SizedBox(height: AppSpacing.lg),
            Expanded(child: GestureDetector(
              onTap: () => setState(() => _showAnswer = !_showAnswer),
              child: AnimatedSwitcher(
                duration: AppSpacing.durationSlow,
                child: AppCard(
                  key: ValueKey(_showAnswer),
                  elevation: CardElevation.high,
                  child: Center(child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.xxl),
                    child: Text(_showAnswer ? card.back : card.front,
                      style: AppTypography.headlineSmall, textAlign: TextAlign.center),
                  )),
                ),
              ),
            )),
            const SizedBox(height: AppSpacing.lg),
            Text(_showAnswer ? 'Cevap' : 'Soru', style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary)),
            const SizedBox(height: AppSpacing.lg),
            if (_showAnswer) Row(children: [
              Expanded(child: AppButton(label: 'Zor', onPressed: () => _next(cards.length), variant: AppButtonVariant.danger, size: 44)),
              const SizedBox(width: AppSpacing.xs),
              Expanded(child: AppButton(label: 'Orta', onPressed: () => _next(cards.length), variant: AppButtonVariant.secondary, size: 44)),
              const SizedBox(width: AppSpacing.xs),
              Expanded(child: AppButton(label: 'Kolay', onPressed: () => _next(cards.length), size: 44)),
            ]) else AppButton(label: 'Cevabi Goster', onPressed: () => setState(() => _showAnswer = true)),
            const SizedBox(height: AppSpacing.xl),
          ]));
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => const Center(child: Text('Hata')),
      ),
    );
  }

  void _next(int total) => setState(() { _showAnswer = false; _currentIndex = (_currentIndex + 1) % total; });
}
