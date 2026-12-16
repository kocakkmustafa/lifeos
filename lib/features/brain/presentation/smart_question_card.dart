/// LIFE-118c: akıllı soru balonu (İçgörüler ekranı, E19).
///
/// Bir ölçümde olağandışı kayma ya da bugün boşluk varsa TEK soru gösterir
/// (LIFE-118a/b hesabı). Cihazdaki kayıtlardan hesaplanır; ağ, AI ve yazım
/// yok. Hassas alanlar (sağlık, finans) hafıza kategori anahtarı kapalıyken
/// hesaba hiç girmez; tercih ya da hesap kapsamı okunamazsa soru YOKTUR.
/// Kapatma ya da "Sohbeti aç" soruyu sorulmuş sayar (tekrar sınırı ve günde
/// bir soru için hesap başına kalıcı kayıt). Günlüğe hiçbir değer yazılmaz.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/app/di/account_scope_provider.dart';
import 'package:lifeos/core/services/memory_category_preferences.dart';
import 'package:lifeos/domain/insights/smart_question.dart';
import 'package:lifeos/domain/insights/smart_question_builder.dart';
import 'package:lifeos/features/brain/data/hidden_insights_store.dart';
import 'package:lifeos/features/brain/domain/smart_question_feed.dart';
import 'package:lifeos/features/brain/presentation/brain_insights_screen.dart'
    show brainCrossMetricInsightsProvider, brainMetricLabel;
import 'package:lifeos/features/brain/presentation/insight_text.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/life_kit.dart';

/// Sorunun "şimdi"si; testler sabit saat verir.
final smartQuestionNowProvider = Provider<DateTime Function()>(
  (_) => DateTime.now,
);

/// Sorulmuş sorular defteri (hesap kapsamı başına); testler bellek içi
/// karşılık verir.
final smartQuestionAskedLoaderProvider =
    Provider<Future<List<AskedQuestion>> Function(String scope)>(
      (_) => loadSmartQuestionAsked,
    );
final smartQuestionAskedRecorderProvider =
    Provider<Future<void> Function(String scope, AskedQuestion)>(
      (_) => persistSmartQuestionAsked,
    );

/// Etiket kararı dilden bağımsızdır: kanonik etiket var mı, yoksa kayıtta
/// saklanan etiket var mı. İkisi de yoksa ekranda ham anahtar görünürdü.
final _enL10n = lookupAppLocalizations(const Locale('en'));

/// Ekranın tek sorusu; yoksa (ya da hesaplanamazsa) null.
final smartQuestionProvider = FutureProvider.autoDispose<SmartQuestion?>((
  ref,
) async {
  final String scope;
  final Set<String> enabled;
  try {
    scope = ref.watch(accountScopeProvider).id;
    enabled = await ref.watch(memoryCategoryPreferencesProvider.future);
  } catch (_) {
    return null;
  }
  final view = await ref.watch(brainCrossMetricInsightsProvider.future);
  final asked = await ref.watch(smartQuestionAskedLoaderProvider)(scope);
  return computeScreenSmartQuestion(
    byKindDay: view.byKindDay,
    kindAreas: view.kindAreas,
    routineKinds: view.routineKinds,
    hasLabel: (k) =>
        canonicalInsightLabel(_enL10n, k) != null || view.labels.containsKey(k),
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
  /// Bu oturumda kapatılanlar, hesap kapsamıyla (kalıcı kayıt yazılamazsa da
  /// gizli kalır; başka hesabın kapatması bu hesabı etkilemez).
  final Set<(String, SmartQuestion)> _closed = <(String, SmartQuestion)>{};

  Future<void> _markAsked(String scope, SmartQuestion q) async {
    setState(() => _closed.add((scope, q)));
    await ref.read(smartQuestionAskedRecorderProvider)(
      scope,
      q.asked(ref.read(smartQuestionNowProvider)()),
    );
    if (mounted) ref.invalidate(smartQuestionProvider);
  }

  @override
  Widget build(BuildContext context) {
    final q = ref.watch(smartQuestionProvider).asData?.value;
    final scope = ref.watch(accountScopeProvider).id;
    if (q == null || _closed.contains((scope, q))) {
      return const SizedBox.shrink();
    }
    final l = AppLocalizations.of(context)!;
    final view = ref.watch(brainCrossMetricInsightsProvider).asData?.value;
    final metric = brainMetricLabel(
      context,
      view?.labels ?? const {},
      q.metricKey,
    );
    final text = switch (q) {
      ShiftQuestion() => l.smartQuestionShift(metric),
      GapQuestion() => l.smartQuestionGap(metric),
    };
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Semantics(
        container: true,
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
                onTap: () {
                  _markAsked(scope, q);
                  (widget.onAnswer ?? () => context.push('/chat'))();
                },
              ),
              LifeChip(
                key: const ValueKey('smart-question-dismiss'),
                label: l.smartQuestionDismiss,
                onTap: () => _markAsked(scope, q),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
