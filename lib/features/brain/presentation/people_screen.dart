import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import 'package:lifeos/core/services/memory_category_preferences.dart';
import 'package:lifeos/features/brain/data/people_store.dart';
import 'package:lifeos/features/brain/domain/person_card.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/tokens.dart' hide LifeDomain;

/// FK3 — kişi kartları. Yalnız cihazda; K3 "ilişkiler" kapalıysa kartlar
/// gizlenir (silinmez) ve yalnız açıklama görünür.
class PeopleScreen extends ConsumerWidget {
  const PeopleScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final enabledSensitive =
        ref.watch(memoryCategoryPreferencesProvider).value ?? const <String>{};
    final on = enabledSensitive.contains('relationships');
    final cards = on ? ref.watch(personCardsProvider) : const <PersonCard>[];
    final date = DateFormat.yMMMd(
      Localizations.localeOf(context).toLanguageTag(),
    );

    return Scaffold(
      appBar: AppBar(title: Text(l10n.peopleTitle)),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            on ? l10n.peopleIntro : l10n.peopleOff,
            key: ValueKey(on ? 'people-intro' : 'people-off'),
            style: LifeType.body(context),
          ),
          const SizedBox(height: 20),
          if (on && cards.isEmpty)
            Text(l10n.peopleEmpty, style: LifeType.caption(context)),
          for (final c in cards)
            ListTile(
              key: ValueKey('person-card-${c.id}'),
              contentPadding: EdgeInsets.zero,
              title: Text(c.name),
              subtitle: Text(
                [
                  l10n.peopleMentionCount(c.mentions.length),
                  if (c.lastSeen != null)
                    l10n.peopleLastSeen(_day(date, c.lastSeen!)),
                ].join(' · '),
              ),
              onTap: () => _showDetail(context, ref, c),
            ),
        ],
      ),
    );
  }

  /// Kayıtlar gün anahtarıyla ('2026-11-02') saklanır; görünümde yerel biçim.
  static String _day(DateFormat format, String key) {
    final d = DateTime.tryParse(key);
    return d == null ? key : format.format(d);
  }

  Future<void> _showDetail(
    BuildContext context,
    WidgetRef ref,
    PersonCard card,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final date = DateFormat.yMMMd(
      Localizations.localeOf(context).toLanguageTag(),
    );
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.all(20),
          children: [
            Text(card.name, style: LifeType.h2(sheetContext)),
            const SizedBox(height: 12),
            for (final m in card.mentions.reversed)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(m.snippet),
                subtitle: Text(_day(date, m.date)),
              ),
            const SizedBox(height: 12),
            TextButton.icon(
              key: const ValueKey('person-card-delete'),
              icon: const Icon(Icons.delete_outline),
              label: Text(l10n.delete),
              onPressed: () async {
                final ok = await showDialog<bool>(
                  context: sheetContext,
                  builder: (d) => AlertDialog(
                    title: Text(l10n.peopleDeleteTitle),
                    content: Text(l10n.peopleDeleteBody),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.of(d).pop(false),
                        child: Text(l10n.cancel),
                      ),
                      FilledButton(
                        key: const ValueKey('person-card-delete-confirm'),
                        onPressed: () => Navigator.of(d).pop(true),
                        child: Text(l10n.delete),
                      ),
                    ],
                  ),
                );
                if (ok != true) return;
                await ref.read(peopleStoreProvider).remove(card.id);
                ref.read(peopleRevisionProvider.notifier).state++;
                if (sheetContext.mounted) Navigator.of(sheetContext).pop();
              },
            ),
          ],
        ),
      ),
    );
  }
}
