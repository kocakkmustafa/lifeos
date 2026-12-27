import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/domain/lifestyle_activity.dart';
import 'package:lifeos/core/services/app_refresh.dart';
import 'package:lifeos/core/services/lifestyle_repository.dart';
import 'package:lifeos/core/storage/saved_value_change.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/life_strings.dart';
import 'package:lifeos/shared/design/life_strings_yasam_detay.dart';
import 'package:lifeos/shared/design/tokens.dart';
import 'package:lifeos/shared/widgets/saved_record_actions.dart';

/// Yaşam tarzı — izleme listesi, kitaplık, oyun ve hobi. Gümüş Erik
/// (LIFE-UI-04): ekleme sohbette yapılır; a row opens to correct its
/// title or delete it (L2-080).
class LifestyleActivitiesScreen extends ConsumerStatefulWidget {
  const LifestyleActivitiesScreen({super.key});

  @override
  ConsumerState<LifestyleActivitiesScreen> createState() =>
      _LifestyleActivitiesScreenState();
}

class _LifestyleActivitiesScreenState
    extends ConsumerState<LifestyleActivitiesScreen> {
  int _tab = 0;

  static bool _inTab(int tab, ActivityCategory c) => switch (tab) {
    0 => c == ActivityCategory.watch,
    1 => c == ActivityCategory.read,
    _ => c == ActivityCategory.play || c == ActivityCategory.hobby,
  };

  String _status(LifeStrings s, ActivityStatus st) => switch (st) {
    ActivityStatus.todo => s.statusTodo,
    ActivityStatus.inProgress => s.statusInProgress,
    ActivityStatus.completed => s.statusCompleted,
    ActivityStatus.dropped => s.statusDropped,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final s = LifeStrings.of(context);
    final activities = ref.watch(lifestyleActivitiesProvider);
    final items = activities.where((a) => _inTab(_tab, a.category)).toList();
    final labels = [
      l10n.lifeLifestyleTabWatch,
      l10n.lifeLifestyleTabLibrary,
      l10n.lifeLifestyleTabPlay,
    ];
    final empty = [
      l10n.lifeLifestyleEmptyWatch,
      l10n.lifeLifestyleEmptyRead,
      l10n.lifeLifestyleEmptyPlay,
    ];

    return LifeScreenScaffold(
      title: s.lifestyleActivitiesTitle,
      showBack: true,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: [
          Wrap(
            spacing: 8,
            children: [
              for (var i = 0; i < labels.length; i++)
                LifeChip(
                  label: labels[i],
                  selected: _tab == i,
                  onTap: () => setState(() => _tab = i),
                ),
            ],
          ),
          const SizedBox(height: LifeTokens.space3),
          LifeCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: items.isEmpty
                ? Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Text(
                      empty[_tab],
                      style: LifeType.body(
                        context,
                      ).copyWith(color: LifePalette.of(context).inkSecondary),
                    ),
                  )
                : Column(
                    children: [
                      for (var i = 0; i < items.length; i++)
                        LifeRow(
                          title: items[i].title,
                          value: _status(s, items[i].status),
                          onTap: () => openSavedRecord(
                            context,
                            lifestyleRecord(context, items[i]),
                          ),
                          divider: i < items.length - 1,
                        ),
                    ],
                  ),
          ),
          const SizedBox(height: LifeTokens.space5),
          LifeChatLink(label: s.chatAsk),
        ],
      ),
    );
  }
}

/// The film, book, game or hobby as its list opens it.
SavedRecordActions lifestyleRecord(BuildContext context, LifestyleActivity a) {
  final slot = SavedValueSlot.lifestyle(a.id);
  final container = ProviderScope.containerOf(context, listen: false);
  void changed() => container.read(appRefreshProvider.notifier).bump();
  return SavedRecordActions(
    title: a.title,
    text: a.title,
    correctText: (t) => slot.correct({'title': t}, changed: changed),
    delete: () => slot.delete(changed: changed),
  );
}
