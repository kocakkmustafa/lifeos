import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// Keys used in the (now secure) settings store for the persona feature.
const String _kPersonaKey = 'user.persona';
const String _kPersonaDashboardsKey = 'user.persona.dashboards';
const String _kPersonaSelectedAtKey = 'user.persona.selectedAt';

/// One-shot migration from SharedPreferences → encrypted Hive secure settings.
/// On first read after the upgrade, we pick up the legacy value (if any),
/// move it into Hive, and wipe the plaintext SharedPreferences copy.
Future<void> _migratePersonaFromSharedPrefs(BackupOperation operation) async {
  // If Hive already holds a value we've already migrated — nothing to do.
  if (HiveService.readSecureSetting(_kPersonaKey) != null) return;

  final prefs = await SharedPreferences.getInstance();
  operation.checkCurrent();
  final legacyId = prefs.getString(_kPersonaKey);
  if (legacyId == null) return;

  final legacyDashboards = prefs.getStringList(_kPersonaDashboardsKey) ?? [];
  final legacySelectedAt = prefs.getInt(_kPersonaSelectedAtKey);

  await HiveService.writeSecureSetting(_kPersonaKey, legacyId);
  operation.checkCurrent();
  await HiveService.writeSecureSetting(
    _kPersonaDashboardsKey,
    legacyDashboards,
  );
  if (legacySelectedAt != null) {
    operation.checkCurrent();
    await HiveService.writeSecureSetting(
      _kPersonaSelectedAtKey,
      legacySelectedAt,
    );
  }

  // Wipe the plaintext copy so it can't be harvested by a root reader.
  operation.checkCurrent();
  await prefs.remove(_kPersonaKey);
  await prefs.remove(_kPersonaDashboardsKey);
  await prefs.remove(_kPersonaSelectedAtKey);
}

/// 7-Persona Selection — onboarding extension. Presents 7 archetypes
/// (Sporcu, Profesyonel, Öğrenci, Ebeveyn, Emekli, Girişimci, Özel)
/// as glass cards. Selected persona is persisted to the encrypted Hive
/// `secure_settings` box under key 'user.persona' and the dashboard,
/// default goals, and AI suggestions can branch on it.
class PersonaSelectionScreen extends StatefulWidget {
  const PersonaSelectionScreen({super.key});

  @override
  State<PersonaSelectionScreen> createState() => _PersonaSelectionScreenState();
}

class _PersonaSelectionScreenState extends State<PersonaSelectionScreen> {
  String? _selected;
  bool _saving = false;

  // NOTE: `id` is the stable identity persisted to Hive and used in
  // equality checks (`p.id == _selected`). Only the displayed `title` /
  // `tagline` are localized — resolved by id in [_personaTitle] /
  // [_personaTagline] so storage + comparison stay untouched.
  static const _personas = <_Persona>[
    _Persona(
      id: 'athlete',
      icon: Icons.fitness_center,
      color: Color(0xFFFF6B6B),
      defaultDashboards: ['Health', 'Recovery', 'Workout'],
    ),
    _Persona(
      id: 'professional',
      icon: Icons.work_outline,
      color: Color(0xFF4ECDC4),
      defaultDashboards: ['Finance', 'Today', 'Health'],
    ),
    _Persona(
      id: 'student',
      icon: Icons.school_outlined,
      color: Color(0xFFFFD93D),
      defaultDashboards: ['Education', 'Today', 'Habits'],
    ),
    _Persona(
      id: 'parent',
      icon: Icons.family_restroom,
      color: Color(0xFFFF8FAB),
      defaultDashboards: ['Today', 'Finance', 'Health'],
    ),
    _Persona(
      id: 'retiree',
      icon: Icons.elderly,
      color: Color(0xFF95E1D3),
      defaultDashboards: ['Health', 'Life', 'Journal'],
    ),
    _Persona(
      id: 'entrepreneur',
      icon: Icons.rocket_launch,
      color: Color(0xFFC86B3C),
      defaultDashboards: ['Finance', 'Goals', 'Analytics'],
    ),
    _Persona(
      id: 'custom',
      icon: Icons.tune,
      color: Color(0xFF8800DE),
      defaultDashboards: [],
    ),
  ];

  /// Localized display title for a persona id (storage uses the id).
  static String _personaTitle(AppLocalizations l10n, String id) {
    switch (id) {
      case 'athlete':
        return l10n.onboardingPersonaAthleteTitle;
      case 'professional':
        return l10n.onboardingPersonaProfessionalTitle;
      case 'student':
        return l10n.onboardingPersonaStudentTitle;
      case 'parent':
        return l10n.onboardingPersonaParentTitle;
      case 'retiree':
        return l10n.onboardingPersonaRetireeTitle;
      case 'entrepreneur':
        return l10n.onboardingPersonaEntrepreneurTitle;
      case 'custom':
      default:
        return l10n.onboardingPersonaCustomTitle;
    }
  }

  /// Localized display tagline for a persona id.
  static String _personaTagline(AppLocalizations l10n, String id) {
    switch (id) {
      case 'athlete':
        return l10n.onboardingPersonaAthleteTagline;
      case 'professional':
        return l10n.onboardingPersonaProfessionalTagline;
      case 'student':
        return l10n.onboardingPersonaStudentTagline;
      case 'parent':
        return l10n.onboardingPersonaParentTagline;
      case 'retiree':
        return l10n.onboardingPersonaRetireeTagline;
      case 'entrepreneur':
        return l10n.onboardingPersonaEntrepreneurTagline;
      case 'custom':
      default:
        return l10n.onboardingPersonaCustomTagline;
    }
  }

  Future<void> _confirm() async {
    final selected = _selected;
    if (selected == null || _saving || BackupLifecycle.isWiping) return;
    setState(() => _saving = true);
    try {
      await BackupLifecycle.run((operation) async {
        await _migratePersonaFromSharedPrefs(operation);
        operation.checkCurrent();
        await HiveService.writeSecureSetting(_kPersonaKey, selected);
        operation.checkCurrent();
        await HiveService.writeSecureSetting(
          _kPersonaDashboardsKey,
          _personas.firstWhere((p) => p.id == selected).defaultDashboards,
        );
        operation.checkCurrent();
        await HiveService.writeSecureSetting(
          _kPersonaSelectedAtKey,
          DateTime.now().millisecondsSinceEpoch,
        );
      });
    } catch (_) {
      if (mounted && !BackupLifecycle.isWiping) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context)!.genericError)),
        );
      }
      return;
    } finally {
      if (mounted) setState(() => _saving = false);
    }
    if (!mounted) return;
    // Pop back, or navigate to /home if part of onboarding chain
    if (context.canPop()) {
      context.pop(selected);
    } else {
      context.go('/home');
    }
  }

  @override
  Widget build(BuildContext context) {
    // Resolve the active palette without changing the onboarding layout.
    final bg = LifePalette.of(context).bgPrimary;
    final fg = LifePalette.of(context).inkPrimary;
    final muted = LifePalette.of(context).inkSecondary;
    final accent = LifePalette.of(context).accent;

    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
              child: Row(
                children: [
                  IconButton(
                    icon: Icon(Icons.arrow_back, color: fg),
                    onPressed: () => context.canPop()
                        ? context.pop()
                        : context.go('/onboarding'),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      AppLocalizations.of(
                        context,
                      )!.onboardingPersonaHeaderLabel,
                      style: TextStyle(
                        color: muted,
                        fontSize: 12,
                        letterSpacing: 2.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppLocalizations.of(context)!.onboardingPersonaTitle,
                    style: TextStyle(
                      color: fg,
                      fontSize: 32,
                      fontWeight: FontWeight.w800,
                      height: 1.1,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    AppLocalizations.of(context)!.onboardingPersonaSubtitle,
                    style: TextStyle(color: muted, fontSize: 14, height: 1.4),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Cards grid
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  for (final p in _personas)
                    _PersonaCard(
                      persona: p,
                      title: _personaTitle(AppLocalizations.of(context)!, p.id),
                      tagline: _personaTagline(
                        AppLocalizations.of(context)!,
                        p.id,
                      ),
                      selected: _selected == p.id,
                      fg: fg,
                      muted: muted,
                      onTap: () => setState(() => _selected = p.id),
                    ),
                  const SizedBox(height: 100),
                ],
              ),
            ),

            // Confirm button
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              child: SizedBox(
                width: double.infinity,
                height: 56,
                child: FilledButton(
                  onPressed: _selected == null || _saving ? null : _confirm,
                  style: FilledButton.styleFrom(
                    backgroundColor: accent,
                    foregroundColor: LifePalette.of(context).onAccent,
                    disabledBackgroundColor: muted.withValues(alpha: 0.2),
                    disabledForegroundColor: muted,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    textStyle: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.5,
                    ),
                  ),
                  child: _saving
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(strokeWidth: 2.5),
                        )
                      : Text(
                          _selected == null
                              ? AppLocalizations.of(
                                  context,
                                )!.onboardingPersonaConfirmEmpty
                              : AppLocalizations.of(
                                  context,
                                )!.onboardingPersonaConfirmSelected,
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Persona {
  final String id;
  final IconData icon;
  final Color color;
  final List<String> defaultDashboards;

  const _Persona({
    required this.id,
    required this.icon,
    required this.color,
    required this.defaultDashboards,
  });
}

class _PersonaCard extends StatelessWidget {
  final _Persona persona;
  final String title;
  final String tagline;
  final bool selected;
  final Color fg;
  final Color muted;
  final VoidCallback onTap;

  const _PersonaCard({
    required this.persona,
    required this.title,
    required this.tagline,
    required this.selected,
    required this.fg,
    required this.muted,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: selected
              ? persona.color.withValues(alpha: 0.12)
              : LifePalette.of(context).bgElevated,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected ? persona.color : LifePalette.of(context).line,
            width: selected ? 2 : 1,
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: persona.color.withValues(alpha: 0.35),
                    blurRadius: 24,
                    spreadRadius: 1,
                  ),
                ]
              : null,
        ),
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: persona.color.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: persona.color.withValues(alpha: 0.4)),
              ),
              child: Icon(persona.icon, color: persona.color, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: fg,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(tagline, style: TextStyle(color: muted, fontSize: 13)),
                  if (persona.defaultDashboards.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: persona.defaultDashboards
                          .map(
                            (d) => Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: persona.color.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                d,
                                style: TextStyle(
                                  color: persona.color,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  ],
                ],
              ),
            ),
            AnimatedScale(
              scale: selected ? 1 : 0,
              duration: const Duration(milliseconds: 200),
              child: Icon(Icons.check_circle, color: persona.color, size: 28),
            ),
          ],
        ),
      ),
    );
  }
}
