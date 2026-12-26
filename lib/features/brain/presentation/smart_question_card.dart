/// LIFE-118c: akıllı soru balonu (İçgörüler ekranı, E19).
///
/// Bir ölçümde olağandışı kayma ya da bugün boşluk varsa TEK soru gösterir
/// (LIFE-118a/b hesabı). Cihazdaki kayıtlardan hesaplanır; ağ, AI ve yazım
/// yok. Hassas alanlar (sağlık, finans) hafıza kategori anahtarı kapalıyken
/// hesaba hiç girmez; tercih ya da hesap kapsamı okunamazsa soru YOKTUR.
/// Kapatma ya da "Sohbeti aç" soruyu sorulmuş sayar (tekrar sınırı ve günde
/// bir soru için hesap başına kalıcı kayıt). Günlüğe hiçbir değer yazılmaz.
///
/// L2-100: the answer is ONE record. With the story slice on, "Open chat"
/// on a gap question (no value today yet) leaves one draft line naming the
/// metric in the chat's input (never sent by itself); the sentence the person finishes goes through the confirm
/// strip and the write gate like any other, so it becomes one record with
/// its undo. A question closed or answered is gone at once and does not come
/// again: a second tap does nothing, and the ledger keeps it away on the next
/// start. While the slice is off the card is exactly the earlier one.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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
import 'package:lifeos/shared/chat_entry/chat_entry_request.dart';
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

/// L2-100: where the answer leaves its draft line for the chat; null = no
/// draft (the card is the earlier one). The composition root binds it to the
/// chat's draft while the story slice is on (`lib/app/di`).
final smartQuestionDraftSinkProvider = Provider<void Function(String line)?>(
  (_) => null,
);

/// L2-100: the metrics whose answer the chat can store right now; null = no
/// limit (the card is the earlier one). A question about any other metric
/// would close with nothing stored, so it is not asked. Bound by the
/// composition root while the story slice is on (`lib/app/di`).
final smartQuestionStorableProvider = Provider<Set<String>?>((_) => null);

/// [current] chat draft with the answer's [line] added on its own line, once:
/// the person's half-written text stays, and a line already there is not
/// added again. The trailing space lets the value follow the words.
String smartQuestionDraftWith(String current, String line) {
  final add = '${line.trim()} ';
  if (current.split('\n').any((l) => l.trim() == add.trim())) return current;
  final kept = current.trimRight();
  return kept.isEmpty ? add : '$kept\n$add';
}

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
  final storable = ref.watch(smartQuestionStorableProvider);
  final view = await ref.watch(brainCrossMetricInsightsProvider.future);
  final asked = await ref.watch(smartQuestionAskedLoaderProvider)(scope);
  return computeScreenSmartQuestion(
    byKindDay: storable == null
        ? view.byKindDay
        : {
            for (final e in view.byKindDay.entries)
              if (storable.contains(e.key)) e.key: e.value,
          },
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
  /// gizli kalır; başka hesabın kapatması bu hesabı etkilemez). L2-100: by
  /// metric and kind, not by the values, so a value saved meanwhile does not
  /// bring a closed question back.
  final Set<(String, String, SmartQuestionKind)> _closed = {};

  static (String, String, SmartQuestionKind) _id(
    String scope,
    SmartQuestion q,
  ) => (scope, q.metricKey, q.kind);

  /// False when [q] was closed already: a second tap before the card is
  /// gone does nothing (one draft, one chat page, one ledger entry).
  bool _close(String scope, SmartQuestion q) {
    if (_closed.contains(_id(scope, q))) return false;
    setState(() => _closed.add(_id(scope, q)));
    return true;
  }

  Future<void> _markAsked(String scope, SmartQuestion q) async {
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
    if (q == null || _closed.contains(_id(scope, q))) {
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
                  if (!_close(scope, q)) return;
                  // Only a gap asks for a value: today has none yet, so the
                  // finished line is the day's one record. A shift has its
                  // value already; a second one is not asked for.
                  if (q is GapQuestion) {
                    ref
                        .read(smartQuestionDraftSinkProvider)
                        ?.call(l.smartQuestionDraft(metric));
                  }
                  _markAsked(scope, q);
                  (widget.onAnswer ??
                      () => ChatEntryPort.open(
                        context,
                        const ChatEntryRequest(
                          origin: ChatEntryOrigin.question,
                        ),
                      ))();
                },
              ),
              LifeChip(
                key: const ValueKey('smart-question-dismiss'),
                label: l.smartQuestionDismiss,
                onTap: () {
                  if (_close(scope, q)) _markAsked(scope, q);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
