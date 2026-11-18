import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/features/health/screens/bloodwork/bloodwork_catalog.dart';
import 'package:lifeos/features/health/screens/bloodwork/bloodwork_catalog_copy.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/life_strings.dart';
import 'package:lifeos/shared/design/life_strings_yasam_detay.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// Universal template / library browser — single discovery surface (Gümüş Erik, LIFE-UI-04) for all
/// curated content packs: blood panels, breathing protocols, workout/diet/
/// sleep templates. Tap to jump into the relevant module.
class UniversalTemplateScreen extends StatefulWidget {
  const UniversalTemplateScreen({super.key});

  @override
  State<UniversalTemplateScreen> createState() =>
      _UniversalTemplateScreenState();
}

class _UniversalTemplateScreenState extends State<UniversalTemplateScreen> {
  _LibraryDomain _active = _LibraryDomain.all;
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final s = LifeStrings.of(context);
    final pal = LifePalette.of(context);
    final all = _allEntries(l10n);
    final filtered = all.where((e) {
      if (_active != _LibraryDomain.all && e.domain != _active) return false;
      if (_query.trim().isEmpty) return true;
      final q = catalogSearchKey(_query);
      return catalogSearchKey(e.title).contains(q) ||
          catalogSearchKey(e.tagline).contains(q);
    }).toList();

    OutlineInputBorder border(Color c, [double w = 1]) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(LifeTokens.radiusInput),
      borderSide: BorderSide(color: c, width: w),
    );

    return LifeScreenScaffold(
      title: l10n.templatesUniversalTitle,
      showBack: true,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: [
          TextField(
            onChanged: (v) => setState(() => _query = v),
            style: LifeType.body(context),
            decoration: InputDecoration(
              hintText: l10n.templatesUniversalSearchHint,
              hintStyle: LifeType.body(
                context,
              ).copyWith(color: pal.inkSecondary),
              prefixIcon: Icon(
                Icons.search_rounded,
                color: pal.inkSecondary,
                size: 20,
              ),
              filled: true,
              fillColor: pal.glassCard,
              border: border(pal.line),
              enabledBorder: border(pal.line),
              focusedBorder: border(pal.accent, 1.5),
            ),
          ),
          const SizedBox(height: LifeTokens.space2),
          SizedBox(
            height: kLifeTouchTarget,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                for (final d in _LibraryDomain.values)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: LifeChip(
                      label: _domainLabel(l10n, d),
                      selected: _active == d,
                      onTap: () {
                        HapticFeedback.selectionClick();
                        setState(() => _active = d);
                      },
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: LifeTokens.space3),
          if (filtered.isEmpty)
            LifeCard(
              child: Text(
                _query.isEmpty
                    ? l10n.templatesUniversalEmptyCategory
                    : l10n.templatesNoResults(_query),
                style: LifeType.body(context),
              ),
            )
          else
            for (final d in _LibraryDomain.values)
              if (d != _LibraryDomain.all &&
                  filtered.any((e) => e.domain == d)) ...[
                Text(
                  LifeType.upperOf(context, _domainLabel(l10n, d)),
                  style: LifeType.label(context),
                ),
                const SizedBox(height: LifeTokens.space2),
                LifeCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 4,
                  ),
                  child: Column(
                    children: [
                      for (final e
                          in filtered.where((e) => e.domain == d).toList())
                        LifeRow(
                          title: e.title,
                          subtitle: e.tagline,
                          value: e.meta,
                          divider:
                              e != filtered.where((x) => x.domain == d).last,
                          onTap: () {
                            HapticFeedback.selectionClick();
                            context.push(e.route);
                          },
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: LifeTokens.space4),
              ],
          const SizedBox(height: LifeTokens.space2),
          Text(s.templatesChatHint, style: LifeType.caption(context)),
          const SizedBox(height: LifeTokens.space2),
          LifeChatLink(label: s.chatAdd),
        ],
      ),
    );
  }

  List<_LibraryEntry> _allEntries(AppLocalizations l10n) {
    final entries = <_LibraryEntry>[
      // ── Blood panels ──
      ...kBloodPanels.map(
        (p) => _LibraryEntry(
          title: p.nameOf(l10n),
          tagline: p.taglineOf(l10n),
          meta: l10n.templatesMetaMarkerCount(p.markerIds.length),
          domain: _LibraryDomain.bloodwork,
          route: '/health/bloodwork/panel/${p.id}',
        ),
      ),
      // ── Breathing protocols ──
      _LibraryEntry(
        title: l10n.templatesBreathingBoxTitle,
        tagline: l10n.templatesBreathingBoxTagline,
        meta: '4-4-4-4',
        domain: _LibraryDomain.breathing,
        route: '/life/breathing',
      ),
      _LibraryEntry(
        title: l10n.templatesBreathing478Title,
        tagline: l10n.templatesBreathing478Tagline,
        meta: '4-7-8',
        domain: _LibraryDomain.breathing,
        route: '/life/breathing',
      ),
      _LibraryEntry(
        title: l10n.templatesBreathingCoherentTitle,
        tagline: l10n.templatesBreathingCoherentTagline,
        meta: '5-5',
        domain: _LibraryDomain.breathing,
        route: '/life/breathing',
      ),
      _LibraryEntry(
        title: l10n.templatesBreathingTriangleTitle,
        tagline: l10n.templatesBreathingTriangleTagline,
        meta: '3-3-3',
        domain: _LibraryDomain.breathing,
        route: '/life/breathing',
      ),
      _LibraryEntry(
        title: l10n.templatesBreathingExtendedTitle,
        tagline: l10n.templatesBreathingExtendedTagline,
        meta: '4-8',
        domain: _LibraryDomain.breathing,
        route: '/life/breathing',
      ),
      _LibraryEntry(
        title: l10n.templatesBreathingWimHofTitle,
        tagline: l10n.templatesBreathingWimHofTagline,
        meta: l10n.templatesMetaFastCycle,
        domain: _LibraryDomain.breathing,
        route: '/life/breathing',
      ),
      // ── Routines ──
      _LibraryEntry(
        title: l10n.templatesRoutineMorningTitle,
        tagline: l10n.templatesRoutineMorningTagline,
        meta: l10n.templatesMetaMinutes(30),
        domain: _LibraryDomain.routine,
        route: '/templates/library',
      ),
      _LibraryEntry(
        title: l10n.templatesRoutineEveningTitle,
        tagline: l10n.templatesRoutineEveningTagline,
        meta: l10n.templatesMetaMinutes(45),
        domain: _LibraryDomain.routine,
        route: '/templates/library',
      ),
      _LibraryEntry(
        title: l10n.templatesRoutineDeepWorkTitle,
        tagline: l10n.templatesRoutineDeepWorkTagline,
        meta: l10n.templatesMetaMinutes(90),
        domain: _LibraryDomain.routine,
        route: '/templates/library',
      ),
      // ── Diet ──
      _LibraryEntry(
        title: l10n.templatesDietMediterraneanTitle,
        tagline: l10n.templatesDietMediterraneanTagline,
        meta: l10n.templatesMetaSustainable,
        domain: _LibraryDomain.diet,
        route: '/today/health/diet',
      ),
      _LibraryEntry(
        title: l10n.templatesDietLowCarbTitle,
        tagline: l10n.templatesDietLowCarbTagline,
        meta: l10n.templatesMetaLowCarbGrams,
        domain: _LibraryDomain.diet,
        route: '/today/health/diet',
      ),
      _LibraryEntry(
        title: l10n.templatesDietFasting168Title,
        tagline: l10n.templatesDietFasting168Tagline,
        meta: l10n.templatesMetaHours(16),
        domain: _LibraryDomain.diet,
        route: '/today/health/diet',
      ),
      // ── Workout ──
      _LibraryEntry(
        title: l10n.templatesWorkoutPplTitle,
        tagline: l10n.templatesWorkoutPplTagline,
        meta: l10n.templatesMetaDaysPerWeek(6),
        domain: _LibraryDomain.workout,
        route: '/today/health/program/workout',
      ),
      _LibraryEntry(
        title: l10n.templatesWorkoutFullBodyTitle,
        tagline: l10n.templatesWorkoutFullBodyTagline,
        meta: l10n.templatesMetaDaysPerWeek(3),
        domain: _LibraryDomain.workout,
        route: '/today/health/program/workout',
      ),
      _LibraryEntry(
        title: l10n.templatesWorkoutZone2Title,
        tagline: l10n.templatesWorkoutZone2Tagline,
        meta: l10n.templatesMetaMinuteRange,
        domain: _LibraryDomain.workout,
        route: '/today/health/program/cardio',
      ),
      // ── Sleep ──
      _LibraryEntry(
        title: l10n.templatesSleepHygieneTitle,
        tagline: l10n.templatesSleepHygieneTagline,
        meta: l10n.templatesMetaWeeks(2),
        domain: _LibraryDomain.sleep,
        route: '/today/health/sleep',
      ),
      _LibraryEntry(
        title: l10n.templatesSleepBlueLightTitle,
        tagline: l10n.templatesSleepBlueLightTagline,
        meta: l10n.templatesMetaDaily,
        domain: _LibraryDomain.sleep,
        route: '/today/health/sleep',
      ),
    ];
    return entries;
  }

  String _domainLabel(AppLocalizations l10n, _LibraryDomain d) {
    switch (d) {
      case _LibraryDomain.all:
        return l10n.templatesDomainAll;
      case _LibraryDomain.bloodwork:
        return l10n.templatesDomainBloodwork;
      case _LibraryDomain.breathing:
        return l10n.templatesDomainBreathing;
      case _LibraryDomain.routine:
        return l10n.templatesDomainRoutine;
      case _LibraryDomain.diet:
        return l10n.templatesDomainDiet;
      case _LibraryDomain.workout:
        return l10n.templatesDomainWorkout;
      case _LibraryDomain.sleep:
        return l10n.templatesDomainSleep;
    }
  }
}

// ── Models ──────────────────────────────────────────────────────────

enum _LibraryDomain { all, bloodwork, breathing, routine, diet, workout, sleep }

class _LibraryEntry {
  final String title;
  final String tagline;
  final String meta;
  final _LibraryDomain domain;
  final String route;

  const _LibraryEntry({
    required this.title,
    required this.tagline,
    required this.meta,
    required this.domain,
    required this.route,
  });
}
