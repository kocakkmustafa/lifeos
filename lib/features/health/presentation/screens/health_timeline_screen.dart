import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/app/di/owned_records_provider.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/domain/write_gate/write_types.dart'
    show ownerRefForScope;
import 'package:lifeos/features/health/domain/services/preventive_screening_service.dart';
import 'package:lifeos/features/health/presentation/widgets/health_detail_parts.dart';
import 'package:lifeos/features/health/providers/health_providers_v2.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/life_strings.dart';
import 'package:lifeos/shared/design/tokens.dart';
import 'package:lifeos/shared/widgets/story_history_screen.dart';

/// Sağlık zaman çizelgesi (LIFE-UI-04, Gümüş Erik): önleyici tarama
/// hatırlatmaları ve kilometre taşları. Yalnız okur.
class HealthTimelineScreen extends ConsumerWidget {
  const HealthTimelineScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reminders = ref.watch(preventiveRemindersProvider);
    final bloodTests = ref.watch(bloodTestsProvider).valueIfRead ?? const [];
    final documents =
        ref.watch(medicalDocumentsProvider).valueIfRead ?? const [];
    final l10n = AppLocalizations.of(context)!;
    final s = LifeStrings.of(context);
    final overdue = reminders.where((r) => r.isOverdue).toList();
    final upcoming = reminders.where((r) => !r.isOverdue).take(4).toList();

    LifeRow reminderRow(PreventiveReminder r, bool last) => LifeRow(
      title: r.title,
      subtitle: r.ageRationale.isEmpty ? null : r.ageRationale,
      value: r.nextDue == null ? null : healthShortDate(context, r.nextDue!),
      divider: !last,
    );

    // Gerçek kayıtlardan geçmiş: kan tahlilleri + tıbbi belgeler, yeniden eskiye.
    final history = <({DateTime date, String title, String? sub})>[
      for (final b in bloodTests)
        (date: b.date, title: l10n.healthBloodworkMenu, sub: b.labName),
      for (final d in documents) (date: d.date, title: d.title, sub: null),
    ]..sort((a, b) => b.date.compareTo(a.date));
    final recent = history.take(8).toList();

    return LifeScreenScaffold(
      title: l10n.healthTimelineScreenTitle,
      showBack: true,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: [
          // L2-080: water and sleep said in the chat are corrected, deleted
          // and undone in the story history (shown while it is offered).
          StoryHistoryEntry(
            activeOwner: () => ownerRefForScope(ScopeService.currentScope()),
          ),
          if (overdue.isNotEmpty) ...[
            HealthSectionLabel(l10n.healthTimelineDueOverdue),
            LifeCard(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  for (var i = 0; i < overdue.length; i++)
                    reminderRow(overdue[i], i == overdue.length - 1),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],
          if (upcoming.isNotEmpty) ...[
            HealthSectionLabel(l10n.healthTimelineUpcoming),
            LifeCard(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  for (var i = 0; i < upcoming.length; i++)
                    reminderRow(upcoming[i], i == upcoming.length - 1),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.healthTimelinePreventiveDisclaimer,
              style: LifeType.caption(context),
            ),
            const SizedBox(height: 16),
          ],
          if (recent.isNotEmpty) ...[
            HealthSectionLabel(l10n.healthTimelineHistory),
            LifeCard(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  for (var i = 0; i < recent.length; i++)
                    LifeRow(
                      title: recent[i].title,
                      subtitle: recent[i].sub,
                      value: healthShortDate(context, recent[i].date),
                      divider: i != recent.length - 1,
                    ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 20),
          LifeChatLink(label: s.chatAsk),
          const HealthNotMedical(),
        ],
      ),
    );
  }
}
