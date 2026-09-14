import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/features/health/screens/bloodwork/bloodwork_catalog.dart';
import 'package:lifeos/features/health/screens/bloodwork/bloodwork_catalog_copy.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// Universal template / library browser — single discovery surface for all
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
    final all = _allEntries(AppLocalizations.of(context)!);
    final filtered = all.where((e) {
      if (_active != _LibraryDomain.all && e.domain != _active) return false;
      if (_query.trim().isEmpty) return true;
      final q = catalogSearchKey(_query);
      return catalogSearchKey(e.title).contains(q) ||
          catalogSearchKey(e.tagline).contains(q);
    }).toList();

    return LifePageScaffold(
      topBar: LifeTopBar(
        leftLabel: AppLocalizations.of(context)!.templatesUniversalTitle,
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                AppLocalizations.of(context)!.templatesUniversalTitle,
                style: LifeType.h1(context).copyWith(fontSize: 24),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
            child: TextField(
              onChanged: (v) => setState(() => _query = v),
              style: LifeType.body(context),
              decoration: InputDecoration(
                hintText: AppLocalizations.of(
                  context,
                )!.templatesUniversalSearchHint,
                hintStyle: LifeType.body(
                  context,
                ).copyWith(color: LifePalette.of(context).inkTertiary),
                prefixIcon: Icon(
                  Icons.search_rounded,
                  color: LifePalette.of(context).inkTertiary,
                  size: 18,
                ),
                filled: true,
                fillColor: LifePalette.of(context).bgInset,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(color: LifePalette.of(context).line),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(color: LifePalette.of(context).line),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(
                    color: LifePalette.of(context).accent,
                    width: 1.5,
                  ),
                ),
              ),
            ),
          ),
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              children: _LibraryDomain.values
                  .map(
                    (d) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: _DomainChip(
                        domain: d,
                        label: _domainLabel(AppLocalizations.of(context)!, d),
                        selected: _active == d,
                        onTap: () {
                          HapticFeedback.selectionClick();
                          setState(() => _active = d);
                        },
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: filtered.isEmpty
                ? _EmptyState(query: _query)
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                    itemCount: filtered.length,
                    itemBuilder: (ctx, i) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _EntryCard(entry: filtered[i]),
                    ),
                  ),
          ),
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
          icon: p.icon,
          accent: LifePalette.of(context).catalogAccent(p.accent),
          domain: _LibraryDomain.bloodwork,
          route: '/health/bloodwork/panel/${p.id}',
        ),
      ),
      // ── Breathing protocols ──
      _LibraryEntry(
        title: l10n.templatesBreathingBoxTitle,
        tagline: l10n.templatesBreathingBoxTagline,
        meta: '4-4-4-4',
        icon: Icons.crop_square_rounded,
        accent: LifePalette.of(context).accent,
        domain: _LibraryDomain.breathing,
        route: '/life/breathing',
      ),
      _LibraryEntry(
        title: l10n.templatesBreathing478Title,
        tagline: l10n.templatesBreathing478Tagline,
        meta: '4-7-8',
        icon: Icons.bedtime_rounded,
        accent: LifePalette.of(context).success,
        domain: _LibraryDomain.breathing,
        route: '/life/breathing',
      ),
      _LibraryEntry(
        title: l10n.templatesBreathingCoherentTitle,
        tagline: l10n.templatesBreathingCoherentTagline,
        meta: '5-5',
        icon: Icons.favorite_rounded,
        accent: const Color(0xFFFFB3B5),
        domain: _LibraryDomain.breathing,
        route: '/life/breathing',
      ),
      _LibraryEntry(
        title: l10n.templatesBreathingTriangleTitle,
        tagline: l10n.templatesBreathingTriangleTagline,
        meta: '3-3-3',
        icon: Icons.change_history_rounded,
        accent: LifePalette.of(context).accent,
        domain: _LibraryDomain.breathing,
        route: '/life/breathing',
      ),
      _LibraryEntry(
        title: l10n.templatesBreathingExtendedTitle,
        tagline: l10n.templatesBreathingExtendedTagline,
        meta: '4-8',
        icon: Icons.waves_rounded,
        accent: LifePalette.of(context).success,
        domain: _LibraryDomain.breathing,
        route: '/life/breathing',
      ),
      _LibraryEntry(
        title: l10n.templatesBreathingWimHofTitle,
        tagline: l10n.templatesBreathingWimHofTagline,
        meta: l10n.templatesMetaFastCycle,
        icon: Icons.ac_unit_rounded,
        accent: const Color(0xFF3B82F6),
        domain: _LibraryDomain.breathing,
        route: '/life/breathing',
      ),
      // ── Routines ──
      _LibraryEntry(
        title: l10n.templatesRoutineMorningTitle,
        tagline: l10n.templatesRoutineMorningTagline,
        meta: l10n.templatesMetaMinutes(30),
        icon: Icons.wb_sunny_rounded,
        accent: LifePalette.of(context).accent,
        domain: _LibraryDomain.routine,
        route: '/templates/library',
      ),
      _LibraryEntry(
        title: l10n.templatesRoutineEveningTitle,
        tagline: l10n.templatesRoutineEveningTagline,
        meta: l10n.templatesMetaMinutes(45),
        icon: Icons.nights_stay_rounded,
        accent: LifePalette.of(context).success,
        domain: _LibraryDomain.routine,
        route: '/templates/library',
      ),
      _LibraryEntry(
        title: l10n.templatesRoutineDeepWorkTitle,
        tagline: l10n.templatesRoutineDeepWorkTagline,
        meta: l10n.templatesMetaMinutes(90),
        icon: Icons.center_focus_strong_rounded,
        accent: LifePalette.of(context).accent,
        domain: _LibraryDomain.routine,
        route: '/templates/library',
      ),
      // ── Diet ──
      _LibraryEntry(
        title: l10n.templatesDietMediterraneanTitle,
        tagline: l10n.templatesDietMediterraneanTagline,
        meta: l10n.templatesMetaSustainable,
        icon: Icons.restaurant_rounded,
        accent: const Color(0xFFFFB3B5),
        domain: _LibraryDomain.diet,
        route: '/today/health/diet',
      ),
      _LibraryEntry(
        title: l10n.templatesDietLowCarbTitle,
        tagline: l10n.templatesDietLowCarbTagline,
        meta: l10n.templatesMetaLowCarbGrams,
        icon: Icons.eco_rounded,
        accent: LifePalette.of(context).accent,
        domain: _LibraryDomain.diet,
        route: '/today/health/diet',
      ),
      _LibraryEntry(
        title: l10n.templatesDietFasting168Title,
        tagline: l10n.templatesDietFasting168Tagline,
        meta: l10n.templatesMetaHours(16),
        icon: Icons.schedule_rounded,
        accent: LifePalette.of(context).success,
        domain: _LibraryDomain.diet,
        route: '/today/health/diet',
      ),
      // ── Workout ──
      _LibraryEntry(
        title: l10n.templatesWorkoutPplTitle,
        tagline: l10n.templatesWorkoutPplTagline,
        meta: l10n.templatesMetaDaysPerWeek(6),
        icon: Icons.fitness_center_rounded,
        accent: LifePalette.of(context).accent,
        domain: _LibraryDomain.workout,
        route: '/today/health/program/workout',
      ),
      _LibraryEntry(
        title: l10n.templatesWorkoutFullBodyTitle,
        tagline: l10n.templatesWorkoutFullBodyTagline,
        meta: l10n.templatesMetaDaysPerWeek(3),
        icon: Icons.accessibility_new_rounded,
        accent: LifePalette.of(context).accent,
        domain: _LibraryDomain.workout,
        route: '/today/health/program/workout',
      ),
      _LibraryEntry(
        title: l10n.templatesWorkoutZone2Title,
        tagline: l10n.templatesWorkoutZone2Tagline,
        meta: l10n.templatesMetaMinuteRange,
        icon: Icons.directions_run_rounded,
        accent: LifePalette.of(context).success,
        domain: _LibraryDomain.workout,
        route: '/today/health/program/cardio',
      ),
      // ── Sleep ──
      _LibraryEntry(
        title: l10n.templatesSleepHygieneTitle,
        tagline: l10n.templatesSleepHygieneTagline,
        meta: l10n.templatesMetaWeeks(2),
        icon: Icons.bedtime_rounded,
        accent: LifePalette.of(context).success,
        domain: _LibraryDomain.sleep,
        route: '/today/health/sleep',
      ),
      _LibraryEntry(
        title: l10n.templatesSleepBlueLightTitle,
        tagline: l10n.templatesSleepBlueLightTagline,
        meta: l10n.templatesMetaDaily,
        icon: Icons.visibility_off_rounded,
        accent: const Color(0xFFFFB3B5),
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

extension on _LibraryDomain {
  IconData get icon {
    switch (this) {
      case _LibraryDomain.all:
        return Icons.apps_rounded;
      case _LibraryDomain.bloodwork:
        return Icons.bloodtype_rounded;
      case _LibraryDomain.breathing:
        return Icons.air_rounded;
      case _LibraryDomain.routine:
        return Icons.refresh_rounded;
      case _LibraryDomain.diet:
        return Icons.restaurant_rounded;
      case _LibraryDomain.workout:
        return Icons.fitness_center_rounded;
      case _LibraryDomain.sleep:
        return Icons.bedtime_rounded;
    }
  }
}

class _LibraryEntry {
  final String title;
  final String tagline;
  final String meta;
  final IconData icon;
  final Color accent;
  final _LibraryDomain domain;
  final String route;

  const _LibraryEntry({
    required this.title,
    required this.tagline,
    required this.meta,
    required this.icon,
    required this.accent,
    required this.domain,
    required this.route,
  });
}

// ── Widgets ─────────────────────────────────────────────────────────

class _DomainChip extends StatelessWidget {
  final _LibraryDomain domain;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _DomainChip({
    required this.domain,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(LifeTokens.radiusPill),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected
              ? LifePalette.of(context).accent.withValues(alpha: 0.12)
              : LifePalette.of(context).bgInset,
          borderRadius: BorderRadius.circular(LifeTokens.radiusPill),
          border: Border.all(
            color: selected
                ? LifePalette.of(context).accent
                : LifePalette.of(context).line,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              domain.icon,
              size: 14,
              color: selected
                  ? LifePalette.of(context).accent
                  : LifePalette.of(context).inkSecondary,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: LifeType.body(context).copyWith(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: selected
                    ? LifePalette.of(context).accent
                    : LifePalette.of(context).inkSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EntryCard extends StatelessWidget {
  final _LibraryEntry entry;
  const _EntryCard({required this.entry});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        HapticFeedback.selectionClick();
        context.push(entry.route);
      },
      borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: LifePalette.of(context).bgInset,
          borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
          border: Border.all(color: LifePalette.of(context).line),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                color: entry.accent.withValues(alpha: 0.12),
                border: Border.all(color: entry.accent.withValues(alpha: 0.3)),
              ),
              child: Icon(entry.icon, color: entry.accent, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          entry.title,
                          style: LifeType.body(
                            context,
                          ).copyWith(fontSize: 15, fontWeight: FontWeight.w600),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Text(
                        entry.meta,
                        style: LifeType.numCaption(
                          context,
                        ).copyWith(color: entry.accent),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    entry.tagline,
                    style: LifeType.caption(context),
                    maxLines: 1,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            Icon(
              Icons.chevron_right_rounded,
              color: LifePalette.of(context).inkTertiary,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final String query;
  const _EmptyState({required this.query});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.search_off_rounded,
            size: 48,
            color: LifePalette.of(context).inkTertiary,
          ),
          const SizedBox(height: 12),
          Text(
            query.isEmpty
                ? AppLocalizations.of(context)!.templatesUniversalEmptyCategory
                : AppLocalizations.of(context)!.templatesNoResults(query),
            style: LifeType.body(context),
          ),
        ],
      ),
    );
  }
}
