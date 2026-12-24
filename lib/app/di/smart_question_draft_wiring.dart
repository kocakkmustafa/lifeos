import 'package:flutter_riverpod/misc.dart';

import 'package:lifeos/domain/story/story_switch.dart';
import 'package:lifeos/features/brain/presentation/smart_question_card.dart';
import 'package:lifeos/features/chat/chat_draft.dart';

/// L2-100 — composition root: the smart question card's answer leaves its
/// draft line in the chat's input. The card does not import the chat; this
/// file is the one place that ties the two. While the story slice is off
/// ([on] false) nothing is bound and the card is the earlier one.
List<Override> smartQuestionDraftOverrides({bool on = kStorySlice}) => [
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
