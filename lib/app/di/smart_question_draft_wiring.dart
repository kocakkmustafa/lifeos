import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';

import 'package:lifeos/app/di/ai_gateway_providers.dart';
import 'package:lifeos/application/story/kinds/measure_kind.dart';
import 'package:lifeos/domain/story/story_switch.dart';
import 'package:lifeos/features/brain/presentation/smart_question_card.dart';
import 'package:lifeos/features/chat/chat_draft.dart';
import 'package:lifeos/features/story/health_measure_port.dart';

/// The metrics a finished sentence is stored for without AI: the measures the
/// story's health port has a row for, by their insight key.
final Set<String> storyStorableMetrics = {
  for (final t in MeasureType.values)
    if (HealthMeasurePort.rowOf(t) != null) t.name,
};

/// L2-100 — composition root: the smart question card's answer leaves its
/// draft line in the chat's input. The card does not import the chat; this
/// file is the one place that ties the two. While the story slice is off
/// ([on] false) nothing is bound and the card is the earlier one.
///
/// It also says which metrics may be asked: with online AI every one, without
/// it (or while that is not known) only what the confirm strip can store.
List<Override> smartQuestionDraftOverrides({bool on = kStorySlice}) => [
  if (on)
    smartQuestionStorableProvider.overrideWith(
      (ref) => ref.watch(aiAvailableProvider).asData?.value ?? false
          ? null
          : storyStorableMetrics,
    ),
  if (on)
    smartQuestionDraftSinkProvider.overrideWith(
      (ref) => (line) {
        final draft = ref.container.read(chatDraftProvider.notifier);
        draft.set(
          smartQuestionDraftWith(ref.container.read(chatDraftProvider), line),
        );
      },
    ),
];
