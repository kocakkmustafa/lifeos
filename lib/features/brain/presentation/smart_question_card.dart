/// LIFE-118c: akıllı soru balonu (İçgörüler ekranı, E19).
///
/// Bir ölçümde olağandışı kayma ya da bugün boşluk varsa TEK soru gösterir
/// (LIFE-118a/b hesabı). Cihazdaki kayıtlardan hesaplanır; ağ, AI ve yazım
/// yok. Hassas alanlar (sağlık, finans) hafıza kategori anahtarı kapalıyken
/// ya da okunamazken hesaba hiç girmez; bilinmeyen alan sorulmaz. Kapatma ya
/// da "Sohbette yanıtla" soruyu sorulmuş sayar (tekrar sınırı ve günde bir
/// soru için kalıcı kayıt). Günlüğe hiçbir değer yazılmaz.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/core/services/memory_category_preferences.dart';
import 'package:lifeos/domain/insights/smart_question.dart';
import 'package:lifeos/domain/insights/smart_question_builder.dart';
import 'package:lifeos/features/brain/data/hidden_insights_store.dart';
import 'package:lifeos/features/brain/domain/smart_question_feed.dart';
import 'package:lifeos/features/brain/presentation/brain_insights_screen.dart'
    show brainCrossMetricInsightsProvider, brainMetricLabel;
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/life_kit.dart';

/// Sorunun "şimdi"si; testler sabit saat verir.
final smartQuestionNowProvider = Provider<DateTime Function()>(
  (_) => DateTime.now,
);

/// Sorulmuş sorular defteri; testler bellek içi karşılık verir.
final smartQuestionAskedLoaderProvider =
    Provider<Future<List<AskedQuestion>> Function()>(
      (_) => loadSmartQuestionAsked,
    );
final smartQuestionAskedRecorderProvider =
    Provider<Future<void> Function(AskedQuestion)>(
      (_) => persistSmartQuestionAsked,
    );

/// Ekranın tek sorusu; yoksa (ya da hesaplanamazsa) null.
final smartQuestionProvider = FutureProvider.autoDispose<SmartQuestion?>((
  ref,
) async {
  Set<String> enabled;
  try {
    enabled = await ref.watch(memoryCategoryPreferencesProvider.future);
  } catch (_) {
    // Okunamayan tercih: hassas kategoriler kapalı sayılır.
    enabled = const <String>{};
  }
  final view = await ref.watch(brainCrossMetricInsightsProvider.future);
  final asked = await ref.watch(smartQuestionAskedLoaderProvider)();
  return computeScreenSmartQuestion(
    byKindDay: view.byKindDay,
    domains: view.domains,
    enabledSensitive: enabled,
    asked: asked,
    today: ref.watch(smartQuestionNowProvider)(),
  );
});

class SmartQuestionCard extends ConsumerStatefulWidget {
  const SmartQuestionCard({super.key, this.onAnswer});

  /// Varsayılan: sohbeti açar (`/chat`); yanıt orada yazılır.
  final VoidCallback? onAnswer;

  @override
  ConsumerState<SmartQuestionCard> createState() => _SmartQuestionCardState();
}

class _SmartQuestionCardState extends ConsumerState<SmartQuestionCard> {
  /// Bu oturumda kapatılanlar (kalıcı kayıt yazılamazsa da gizli kalır).
  final Set<SmartQuestion> _closed = <SmartQuestion>{};

  Future<void> _markAsked(SmartQuestion q) async {
    setState(() => _closed.add(q));
    await ref.read(smartQuestionAskedRecorderProvider)(
      q.asked(ref.read(smartQuestionNowProvider)()),
    );
    if (mounted) ref.invalidate(smartQuestionProvider);
  }

  @override
  Widget build(BuildContext context) {
    final q = ref.watch(smartQuestionProvider).asData?.value;
    if (q == null || _closed.contains(q)) return const SizedBox.shrink();
    final l = AppLocalizations.of(context)!;
    final view = ref.watch(brainCrossMetricInsightsProvider).asData?.value;
    final metric = brainMetricLabel(
      context,
      view?.labels ?? const {},
      q.metricKey,
    );
    final text = switch (q) {
      ShiftQuestion(direction: ShiftDirection.up) => l.smartQuestionShiftUp(
        metric,
      ),
      ShiftQuestion() => l.smartQuestionShiftDown(metric),
      GapQuestion() => l.smartQuestionGap(metric),
    };
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Semantics(
        container: true,
        label: '${l.smartQuestionTitle}. $text',
        child: LifeInsightCard(
          key: const ValueKey('smart-question-card'),
          tag: l.smartQuestionTitle,
          text: text,
          footer: Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              LifeChip(
                key: const ValueKey('smart-question-answer'),
                label: l.smartQuestionAnswer,
                selected: true,
                onTap: () {
                  _markAsked(q);
                  (widget.onAnswer ?? () => context.push('/chat'))();
                },
              ),
              LifeChip(
                key: const ValueKey('smart-question-dismiss'),
                label: l.smartQuestionDismiss,
                onTap: () => _markAsked(q),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
