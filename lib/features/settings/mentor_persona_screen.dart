import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/services/mentor_persona_service.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// `/settings/mentor-persona` — Claude Design V2.
///
/// 1:1 port of `Mentor Persona.html`: 3 vertical persona cards (Sakin
/// Koç / Sert Koç / Stoik Bilge), each with a domain dot (sage/amber/
/// plum), name, italic sample quote with 2px hairline. Selected card
/// gets 1.5px terracotta border + accent-soft fill + filled radio.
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
        color: LifePalette.of(context).success,
        samples: [
          l10n.settingsMentorCalmSample1,
          l10n.settingsMentorCalmSample2,
        ],
      ),
      _PersonaInfo(
        id: MentorPersona.tough,
        color: LifePalette.of(context).warning,
        samples: [
          l10n.settingsMentorToughSample1,
          l10n.settingsMentorToughSample2,
        ],
      ),
      _PersonaInfo(
        id: MentorPersona.stoic,
        color: LifePalette.of(context).domainLife,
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

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(mentorPersonaProvider);
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: LifePalette.of(context).bgPrimary,
      body: SafeArea(
        child: Column(
          children: [
            // Top bar
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 6),
              child: Row(
                children: [
                  TextButton.icon(
                    onPressed: () => Navigator.of(context).maybePop(),
                    icon: Icon(
                      Icons.chevron_left,
                      size: 18,
                      color: LifePalette.of(context).inkSecondary,
                    ),
                    label: Text(
                      // v2 L-031(f) — geri butonu sabit Türkçeydi.
                      AppLocalizations.of(context)!.settingsTopBarTitle,
                      style: LifeType.body(context).copyWith(
                        fontSize: 14,
                        color: LifePalette.of(context).inkSecondary,
                      ),
                    ),
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    l10n.settingsMentorSaveButton,
                    style: LifeType.body(context).copyWith(
                      fontSize: 13,
                      color: LifePalette.of(context).accent,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(28, 12, 28, 28),
                children: [
                  Text(
                    l10n.settingsMentorSectionLabel,
                    style: LifeType.sectionLabel(context),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    l10n.settingsMentorIntroQuote,
                    style: LifeType.aiVoice(context).copyWith(fontSize: 16),
                  ),
                  const SizedBox(height: 28),
                  for (final p in _personas(context)) ...[
                    _PersonaCard(
                      info: p,
                      name: _personaName(l10n, p.id),
                      selected: current == p.id,
                      onTap: () =>
                          ref.read(mentorPersonaProvider.notifier).select(p.id),
                    ),
                    const SizedBox(height: 14),
                  ],
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.only(top: 18),
                    decoration: BoxDecoration(
                      border: Border(
                        top: BorderSide(color: LifePalette.of(context).line),
                      ),
                    ),
                    child: Text(
                      l10n.settingsMentorFooter,
                      style: LifeType.caption(context).copyWith(fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PersonaInfo {
  final MentorPersona id;
  final Color color;
  final List<String> samples;
  const _PersonaInfo({
    required this.id,
    required this.color,
    required this.samples,
  });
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
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: EdgeInsets.symmetric(
          horizontal: selected ? 19.5 : 20,
          vertical: selected ? 21.5 : 22,
        ),
        decoration: BoxDecoration(
          color: selected
              ? LifePalette.of(context).accentSoft
              : LifePalette.of(context).bgPrimary,
          border: Border.all(
            color: selected
                ? LifePalette.of(context).accent
                : LifePalette.of(context).line,
            width: selected ? 1.5 : 1,
          ),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: info.color,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    name,
                    style: LifeType.h2(context).copyWith(fontSize: 18),
                  ),
                ),
                Container(
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: selected
                          ? LifePalette.of(context).accent
                          : LifePalette.of(context).inkTertiary,
                      width: 1.5,
                    ),
                    color: selected
                        ? LifePalette.of(context).bgPrimary
                        : Colors.transparent,
                  ),
                  alignment: Alignment.center,
                  child: selected
                      ? Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            color: LifePalette.of(context).accent,
                            shape: BoxShape.circle,
                          ),
                        )
                      : null,
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              AppLocalizations.of(context)!.settingsMentorSampleLabel,
              style: LifeType.sectionLabel(context),
            ),
            const SizedBox(height: 8),
            for (var i = 0; i < info.samples.length; i++) ...[
              if (i > 0) const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.only(left: 22),
                child: Container(
                  padding: const EdgeInsets.only(left: 14),
                  decoration: BoxDecoration(
                    border: Border(
                      left: BorderSide(
                        color: selected
                            ? LifePalette.of(context).accent
                            : LifePalette.of(context).line,
                        width: 2,
                      ),
                    ),
                  ),
                  child: Text(
                    info.samples[i],
                    style: LifeType.aiVoice(context).copyWith(
                      fontSize: 14,
                      color: selected
                          ? LifePalette.of(context).inkPrimary
                          : LifePalette.of(context).inkSecondary,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
