/// L2-102 — the ways to the ritual a person sees: one card on Today while a
/// slot is due (with "not now" off for the owner), and one Settings row that
/// switches the ritual off and on again.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/features/ritual/ritual_providers.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/chat_entry/chat_entry_request.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// One card on Today, only while a slot is due for the signed-in owner. Its
/// tap goes through the one way into the chat (L2-086), which checks the
/// ledger again.
class RitualTodayCard extends ConsumerWidget {
  const RitualTodayCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ritualOn) return const SizedBox.shrink();
    final slot = ref.watch(ritualDueProvider).asData?.value;
    if (slot == null) return const SizedBox.shrink();
    final resumed = ref.read(ritualDueProvider.notifier).resumed;
    final l10n = AppLocalizations.of(context)!;
    final morning = slot == RitualSlot.morning;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: LifeCard(
        key: const ValueKey('ritual-today-card'),
        onTap: () => ChatEntryPort.open(
          context,
          ChatEntryRequest(
            origin: ChatEntryOrigin.ritual,
            screen: '/today',
            ritual: slot.name,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    morning ? l10n.ritualTitleMorning : l10n.ritualTitleEvening,
                    style: LifeType.cardTitle(context),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    resumed ? l10n.ritualCardContinue : l10n.ritualCardStart,
                    key: ValueKey(
                      resumed ? 'ritual-card-continue' : 'ritual-card-start',
                    ),
                    style: LifeType.caption(context),
                  ),
                ],
              ),
            ),
            IconButton(
              key: const ValueKey('ritual-card-off'),
              tooltip: l10n.ritualTurnOff,
              constraints: const BoxConstraints(
                minWidth: kLifeTouchTarget,
                minHeight: kLifeTouchTarget,
              ),
              onPressed: () => _turnOff(context, ref),
              icon: const Icon(Icons.notifications_off_outlined, size: 20),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _turnOff(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.maybeOf(context);
    // Said on the next frame: the write makes Today build again, and its
    // scaffold is back with the messenger only then.
    void say(String text) => WidgetsBinding.instance.addPostFrameCallback(
      (_) => messenger?.showSnackBar(SnackBar(content: Text(text))),
    );
    try {
      await setRitualOff(ref, true);
      say(l10n.ritualOffSaid);
    } on Object {
      say(l10n.ritualChoiceNotKept);
    }
  }
}

/// The Settings row: the ritual on or off for the signed-in owner.
class RitualSettingsRow extends ConsumerWidget {
  const RitualSettingsRow({super.key, this.divider = true});

  final bool divider;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ritualOn) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context)!;
    final choice = ref.watch(ritualOffProvider);
    final off = choice.asData?.value;
    final p = LifePalette.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        border: divider ? Border(bottom: BorderSide(color: p.line)) : null,
      ),
      child: SwitchListTile.adaptive(
        key: const ValueKey('ritual-settings-switch'),
        contentPadding: EdgeInsets.zero,
        title: Text(l10n.ritualSettingsTitle, style: LifeType.body(context)),
        subtitle: Text(
          choice.hasError ? l10n.nehirLoadError : l10n.ritualSettingsSub,
          style: LifeType.caption(context),
        ),
        value: off == false,
        onChanged: off == null
            ? null
            : (on) async {
                final messenger = ScaffoldMessenger.maybeOf(context);
                try {
                  // The row reads again with the due slot.
                  await setRitualOff(ref, !on);
                } on Object {
                  messenger?.showSnackBar(
                    SnackBar(content: Text(l10n.ritualChoiceNotKept)),
                  );
                }
              },
      ),
    );
  }
}
