import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/services/mentor_persona_service.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/life_strings.dart';
import 'package:lifeos/shared/design/life_strings_ben_a.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// `/settings/mentor-persona` — Gümüş Erik (tuval Ben2).
///
/// Üç dikey üslup kartı (Sakin koç / Sert koç / Stoik bilge): ad, seçim
/// halkası ve örnek üslup. Seçili kart erik çerçeve + yumuşak dolgu + dolu
/// halka + "Seçili" etiketi taşır (renk tek başına anlam taşımaz).
class MentorPersonaScreen extends ConsumerWidget {
  const MentorPersonaScreen({super.key});

  // `id` (MentorPersona enum) is the stored/compared identity; only the
  // displayed `name` is localized — resolved by id in [_personaName].
  // Samples demonstrate a tone, never an observation about this user.
  static List<_PersonaInfo> _personas(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return <_PersonaInfo>[
      _PersonaInfo(
        id: MentorPersona.calm,
        samples: [
          l10n.settingsMentorCalmSample1,
          l10n.settingsMentorCalmSample2,
        ],
      ),
      _PersonaInfo(
        id: MentorPersona.tough,
        samples: [
          l10n.settingsMentorToughSample1,
          l10n.settingsMentorToughSample2,
        ],
      ),
      _PersonaInfo(
        id: MentorPersona.stoic,
        samples: [
          l10n.settingsMentorStoicSample1,
          l10n.settingsMentorStoicSample2,
        ],
      ),
    ];
  }

  /// Localized display name for a persona (storage/compare use the enum id).
  static String _personaName(AppLocalizations l10n, MentorPersona id) {
    switch (id) {
      case MentorPersona.calm:
        return l10n.settingsMentorPersonaCalmName;
      case MentorPersona.tough:
        return l10n.settingsMentorPersonaToughName;
      case MentorPersona.stoic:
        return l10n.settingsMentorPersonaStoicName;
    }
  }

  /// An erase that runs takes no choice: the tap is answered, not dropped.
  static Future<void> _choose(
    BuildContext context,
    WidgetRef ref,
    MentorPersona persona,
  ) async {
    final notifier = ref.read(mentorPersonaProvider.notifier);
    final messenger = ScaffoldMessenger.of(context);
    final notSaved = AppLocalizations.of(context)!.commonNotSavedSnack;
    final before = notifier.notTaken;
    await notifier.select(persona);
    if (notifier.notTaken == before || !context.mounted) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(notSaved)));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(mentorPersonaProvider);
    final l10n = AppLocalizations.of(context)!;

    return LifeScreenScaffold(
      title: l10n.settingsRowMentorPersonaTitle,
      showBack: true,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
          Semantics(
            header: true,
            child: Text(
              LifeType.upperOf(context, l10n.settingsMentorSectionLabel),
              style: LifeType.label(context),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.settingsMentorSaveButton,
            style: LifeType.body(context).copyWith(
              color: LifePalette.of(context).accentText,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          Text(l10n.settingsMentorIntroQuote, style: LifeType.aiVoice(context)),
          const SizedBox(height: 20),
          for (final p in _personas(context)) ...[
            _PersonaCard(
              info: p,
              name: _personaName(l10n, p.id),
              selected: current == p.id,
              onTap: () => _choose(context, ref, p.id),
            ),
            const SizedBox(height: 12),
          ],
          const SizedBox(height: 8),
          Text(l10n.settingsMentorFooter, style: LifeType.caption(context)),
        ],
      ),
    );
  }
}

class _PersonaInfo {
  final MentorPersona id;
  final List<String> samples;
  const _PersonaInfo({required this.id, required this.samples});
}

class _PersonaCard extends StatelessWidget {
  final _PersonaInfo info;
  final String name;
  final bool selected;
  final VoidCallback onTap;

  const _PersonaCard({
    required this.info,
    required this.name,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = LifePalette.of(context);
    final s = LifeStrings.of(context);
    return Semantics(
      button: true,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: selected ? p.accentSoft : p.glassCard,
              border: Border.all(
                color: selected ? p.accent : p.line,
                width: selected ? 1.5 : 1,
              ),
              borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 32),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(name, style: LifeType.cardTitle(context)),
                      ),
                      if (selected) ...[
                        Text(
                          s.aSelected,
                          style: LifeType.caption(
                            context,
                          ).copyWith(color: p.accentText),
                        ),
                        const SizedBox(width: 8),
                      ],
                      Container(
                        width: 22,
                        height: 22,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: selected ? p.accent : p.inkSecondary,
                            width: 1.5,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: selected
                            ? Container(
                                width: 12,
                                height: 12,
                                decoration: BoxDecoration(
                                  color: p.accent,
                                  shape: BoxShape.circle,
                                ),
                              )
                            : null,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  LifeType.upperOf(
                    context,
                    AppLocalizations.of(context)!.settingsMentorSampleLabel,
                  ),
                  style: LifeType.label(context),
                ),
                const SizedBox(height: 8),
                for (var i = 0; i < info.samples.length; i++) ...[
                  if (i > 0) const SizedBox(height: 8),
                  Text(
                    info.samples[i],
                    style: LifeType.aiVoice(
                      context,
                    ).copyWith(color: selected ? p.inkPrimary : p.inkSecondary),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
