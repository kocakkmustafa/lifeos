/// L2-096 — binds the chat's memory control to the stores of the memory
/// screen. After a change from the chat the screen's providers are read
/// again, so both show the same.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/application/memory/memory_chat_control.dart';
import 'package:lifeos/core/services/memory_category_preferences.dart';
import 'package:lifeos/core/services/memory_facts_service.dart';
import 'package:lifeos/core/services/routine_notification_service.dart';
import 'package:lifeos/features/settings/memory_control_port.dart';

final memoryChatControlProvider = Provider<MemoryChatControl>((ref) {
  return MemoryChatControl(
    MemoryFactsControlPort(
      ref.watch(memoryFactsServiceProvider),
      onChanged: () async {
        ref.invalidate(memoryCategoryPreferencesProvider);
        ref.invalidate(memoryLearningProvider);
        await ref.read(memoryFactsProvider.notifier).refresh();
        // As the screen does: the mentor notice follows the new facts and
        // switches. A notice that cannot be set changes no answer.
        try {
          ref
              .read(routineNotificationServiceProvider)
              .rearmMentorNotice()
              .ignore();
        } on Object {
          // no notice
        }
      },
    ),
  );
});
