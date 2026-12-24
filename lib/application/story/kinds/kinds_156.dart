import 'package:lifeos/application/story/kinds/habit_check_kind.dart';
import 'package:lifeos/application/story/kinds/journal_entry_kind.dart';
import 'package:lifeos/domain/story/story_kind.dart';

/// Kinds of L2-156: the writers of source records that no story gives (a
/// habit check, a journal entry). Off.
List<StoryKind> kinds156() => [HabitCheckKind(), JournalEntryKind()];
