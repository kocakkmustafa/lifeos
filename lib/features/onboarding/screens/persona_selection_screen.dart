import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/theme/glass_theme.dart';

/// Keys used in the (now secure) settings store for the persona feature.
const String _kPersonaKey = 'user.persona';
const String _kPersonaDashboardsKey = 'user.persona.dashboards';
const String _kPersonaSelectedAtKey = 'user.persona.selectedAt';

/// One-shot migration from SharedPreferences → encrypted Hive secure settings.
/// On first read after the upgrade, we pick up the legacy value (if any),
/// move it into Hive, and wipe the plaintext SharedPreferences copy.
Future<void> _migratePersonaFromSharedPrefs() async {
  // If Hive already holds a value we've already migrated — nothing to do.
  if (HiveService.readSecureSetting(_kPersonaKey) != null) return;

  final prefs = await SharedPreferences.getInstance();
  final legacyId = prefs.getString(_kPersonaKey);
  if (legacyId == null) return;

  final legacyDashboards = prefs.getStringList(_kPersonaDashboardsKey) ?? [];
  final legacySelectedAt = prefs.getInt(_kPersonaSelectedAtKey);

  await HiveService.writeSecureSetting(_kPersonaKey, legacyId);
  await HiveService.writeSecureSetting(
      _kPersonaDashboardsKey, legacyDashboards);
  if (legacySelectedAt != null) {
    await HiveService.writeSecureSetting(
        _kPersonaSelectedAtKey, legacySelectedAt);
  }

  // Wipe the plaintext copy so it can't be harvested by a root reader.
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

  static const _personas = <_Persona>[
    _Persona(
      id: 'athlete',
      title: 'Sporcu',
      tagline: 'Performans, recovery, antrenman',
      icon: Icons.fitness_center,
      color: Color(0xFFFF6B6B),
      defaultDashboards: ['Health', 'Recovery', 'Workout'],
    ),
    _Persona(
      id: 'professional',
      title: 'Profesyonel',
      tagline: 'Verimlilik, finans, denge',
      icon: Icons.work_outline,
      color: Color(0xFF4ECDC4),
      defaultDashboards: ['Finance', 'Today', 'Health'],
    ),
    _Persona(
      id: 'student',
      title: 'Öğrenci',
      tagline: 'Çalışma, flashcard, focus',
      icon: Icons.school_outlined,
      color: Color(0xFFFFD93D),
      defaultDashboards: ['Education', 'Today', 'Habits'],
    ),
    _Persona(
      id: 'parent',
      title: 'Ebeveyn',
      tagline: 'Aile, rutin, planlama',
      icon: Icons.family_restroom,
      color: Color(0xFFFF8FAB),
      defaultDashboards: ['Today', 'Finance', 'Health'],
    ),
    _Persona(
      id: 'retiree',
      title: 'Emekli',
      tagline: 'Sağlık, sosyal, hobi',
      icon: Icons.elderly,
      color: Color(0xFF95E1D3),
      defaultDashboards: ['Health', 'Life', 'Journal'],
    ),
    _Persona(
      id: 'entrepreneur',
      title: 'Girişimci',
      tagline: 'OKR, metric, growth',
      icon: Icons.rocket_launch,
      color: Color(0xFFC86B3C),
      defaultDashboards: ['Finance', 'Goals', 'Analytics'],
    ),
    _Persona(
      id: 'custom',
      title: 'Özel',
      tagline: 'Tüm dashboard\'lar açık, sen kur',
      icon: Icons.tune,
      color: Color(0xFF8800DE),
      defaultDashboards: [],
    ),
  ];

  Future<void> _confirm() async {
    if (_selected == null) return;
    setState(() => _saving = true);

    // Lazy migration: lift any legacy plaintext prefs → encrypted Hive.
    await _migratePersonaFromSharedPrefs();

    await HiveService.writeSecureSetting(_kPersonaKey, _selected!);
    await HiveService.writeSecureSetting(
      _kPersonaDashboardsKey,
      _personas.firstWhere((p) => p.id == _selected!).defaultDashboards,
    );
    await HiveService.writeSecureSetting(
      _kPersonaSelectedAtKey,
      DateTime.now().millisecondsSinceEpoch,
    );
    if (!mounted) return;
    setState(() => _saving = false);
    // Pop back, or navigate to /home if part of onboarding chain
    if (context.canPop()) {
      context.pop(_selected);
    } else {
      context.go('/home');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? GlassTheme.bgPrimary : GlassTheme.lightBg;
    final fg = isDark ? Colors.white : GlassTheme.lightOnSurface;
    final muted = isDark ? const Color(0xFF8A887F) : GlassTheme.lightOnSurfaceVariant;
    final accent = isDark ? GlassTheme.primary : GlassTheme.lightPrimary;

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
                      AppLocalizations.of(context)!.onboardingPersonaHeaderLabel,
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
                    style: TextStyle(
                      color: muted,
                      fontSize: 14,
                      height: 1.4,
                    ),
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
                      selected: _selected == p.id,
                      isDark: isDark,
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
                    foregroundColor: isDark ? Colors.black : Colors.white,
                    disabledBackgroundColor:
                        muted.withValues(alpha: 0.2),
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
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                          ),
                        )
                      : Text(_selected == null
                          ? AppLocalizations.of(context)!
                              .onboardingPersonaConfirmEmpty
                          : AppLocalizations.of(context)!
                              .onboardingPersonaConfirmSelected),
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
  final String title;
  final String tagline;
  final IconData icon;
  final Color color;
  final List<String> defaultDashboards;

  const _Persona({
    required this.id,
    required this.title,
    required this.tagline,
    required this.icon,
    required this.color,
    required this.defaultDashboards,
  });
}

class _PersonaCard extends StatelessWidget {
  final _Persona persona;
  final bool selected;
  final bool isDark;
  final Color fg;
  final Color muted;
  final VoidCallback onTap;

  const _PersonaCard({
    required this.persona,
    required this.selected,
    required this.isDark,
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
              ? persona.color.withValues(alpha: isDark ? 0.18 : 0.12)
              : (isDark
                  ? Colors.white.withValues(alpha: 0.04)
                  : Colors.white),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected
                ? persona.color
                : (isDark
                    ? Colors.white.withValues(alpha: 0.08)
                    : GlassTheme.lightOutlineVariant),
            width: selected ? 2 : 1,
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: persona.color.withValues(alpha: 0.35),
                    blurRadius: 24,
                    spreadRadius: 1,
                  )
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
                border: Border.all(
                  color: persona.color.withValues(alpha: 0.4),
                ),
              ),
              child: Icon(persona.icon, color: persona.color, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    persona.title,
                    style: TextStyle(
                      color: fg,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    persona.tagline,
                    style: TextStyle(
                      color: muted,
                      fontSize: 13,
                    ),
                  ),
                  if (persona.defaultDashboards.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: persona.defaultDashboards
                          .map((d) => Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: persona.color
                                      .withValues(alpha: 0.15),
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
                              ))
                          .toList(),
                    ),
                  ],
                ],
              ),
            ),
            AnimatedScale(
              scale: selected ? 1 : 0,
              duration: const Duration(milliseconds: 200),
              child: Icon(
                Icons.check_circle,
                color: persona.color,
                size: 28,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
