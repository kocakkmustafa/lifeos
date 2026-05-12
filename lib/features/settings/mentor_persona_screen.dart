import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/services/mentor_persona_service.dart';
import 'package:lifeos/l10n/app_localizations.dart';

/// Settings sub-screen that lets the user pick which coaching tone the AI
/// Companion / Z-Report should use. Selection is persisted via
/// [MentorPersonaService] in the encrypted Hive secure-settings box.
class MentorPersonaScreen extends ConsumerWidget {
  const MentorPersonaScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final current = ref.watch(mentorPersonaProvider);
    final theme = Theme.of(context);

    final options = <(MentorPersona, String, String)>[
      (
        MentorPersona.calm,
        l10n.mentorCalm,
        'Warm, empathetic, encouragement-first.',
      ),
      (
        MentorPersona.tough,
        l10n.mentorTough,
        'Direct, accountability-driven, no-nonsense.',
      ),
      (
        MentorPersona.stoic,
        l10n.mentorStoic,
        'Reflective, virtue-framed, Stoic philosophy.',
      ),
    ];

    return Scaffold(
      appBar: AppBar(title: Text(l10n.mentorPersona)),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          for (final option in options)
            RadioListTile<MentorPersona>(
              value: option.$1,
              groupValue: current,
              onChanged: (value) {
                if (value == null) return;
                ref.read(mentorPersonaProvider.notifier).select(value);
              },
              title: Text(
                option.$2,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  option.$3,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
