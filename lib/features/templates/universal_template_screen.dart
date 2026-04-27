import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/shared/theme/glass_theme.dart';
import 'package:lifeos/shared/widgets/glass_card.dart';
import 'package:lifeos/features/health/screens/bloodwork/bloodwork_catalog.dart';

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
    final all = _allEntries();
    final filtered = all.where((e) {
      if (_active != _LibraryDomain.all && e.domain != _active) return false;
      if (_query.trim().isEmpty) return true;
      final q = _query.toLowerCase();
      return e.title.toLowerCase().contains(q) ||
          e.tagline.toLowerCase().contains(q);
    }).toList();

    return Scaffold(
      backgroundColor: GlassTheme.bgPrimary,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded,
              color: GlassTheme.textPrimary, size: 20),
          tooltip: 'Geri',
          onPressed: () => context.pop(),
        ),
        title: Text('Kütüphane',
            style: GlassTheme.manrope(
                fontSize: 18, fontWeight: FontWeight.w600)),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: TextField(
                onChanged: (v) => setState(() => _query = v),
                style: GlassTheme.bodyLarge,
                decoration: InputDecoration(
                  hintText: 'Şablon, panel, protokol ara…',
                  hintStyle: GlassTheme.bodyMedium,
                  prefixIcon: const Icon(Icons.search_rounded,
                      color: GlassTheme.textTertiary),
                  filled: true,
                  fillColor: GlassTheme.cardGlass,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(GlassTheme.radiusMd),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            SizedBox(
              height: 40,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: _LibraryDomain.values
                    .map((d) => Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: _DomainChip(
                            domain: d,
                            selected: _active == d,
                            onTap: () {
                              HapticFeedback.selectionClick();
                              setState(() => _active = d);
                            },
                          ),
                        ))
                    .toList(),
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: filtered.isEmpty
                  ? _EmptyState(query: _query)
                  : ListView.builder(
                      padding:
                          const EdgeInsets.fromLTRB(16, 8, 16, 24),
                      itemCount: filtered.length,
                      itemBuilder: (ctx, i) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _EntryCard(entry: filtered[i]),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  List<_LibraryEntry> _allEntries() {
    final entries = <_LibraryEntry>[
      // ── Blood panels ──
      ...kBloodPanels.map((p) => _LibraryEntry(
            title: p.name,
            tagline: p.tagline,
            meta: '${p.markerIds.length} marker',
            icon: p.icon,
            accent: p.accent,
            domain: _LibraryDomain.bloodwork,
            route: '/health/bloodwork/panel/${p.id}',
          )),
      // ── Breathing protocols ──
      const _LibraryEntry(
          title: 'Kutu nefes',
          tagline: 'Denge ve odaklanma',
          meta: '4-4-4-4',
          icon: Icons.crop_square_rounded,
          accent: GlassTheme.primary,
          domain: _LibraryDomain.breathing,
          route: '/life/breathing'),
      const _LibraryEntry(
          title: '4-7-8 tekniği',
          tagline: 'Uyku öncesi sakinleşme',
          meta: '4-7-8',
          icon: Icons.bedtime_rounded,
          accent: GlassTheme.secondary,
          domain: _LibraryDomain.breathing,
          route: '/life/breathing'),
      const _LibraryEntry(
          title: 'Tutarlı solunum',
          tagline: 'Kalp atış hızı değişkenliği',
          meta: '5-5',
          icon: Icons.favorite_rounded,
          accent: Color(0xFFFFB3B5),
          domain: _LibraryDomain.breathing,
          route: '/life/breathing'),
      const _LibraryEntry(
          title: 'Üçgen nefes',
          tagline: 'Basit başlangıç',
          meta: '3-3-3',
          icon: Icons.change_history_rounded,
          accent: GlassTheme.primary,
          domain: _LibraryDomain.breathing,
          route: '/life/breathing'),
      const _LibraryEntry(
          title: 'Uzatılmış nefes',
          tagline: 'Parasempatik aktivasyon',
          meta: '4-8',
          icon: Icons.waves_rounded,
          accent: GlassTheme.secondary,
          domain: _LibraryDomain.breathing,
          route: '/life/breathing'),
      const _LibraryEntry(
          title: 'Wim Hof',
          tagline: 'Enerji ve dayanıklılık',
          meta: 'Hızlı döngü',
          icon: Icons.ac_unit_rounded,
          accent: Color(0xFF3B82F6),
          domain: _LibraryDomain.breathing,
          route: '/life/breathing'),
      // ── Routines ──
      const _LibraryEntry(
          title: 'Sabah rutini',
          tagline: 'İdeal bir güne başlangıç',
          meta: '30 dk',
          icon: Icons.wb_sunny_rounded,
          accent: GlassTheme.primary,
          domain: _LibraryDomain.routine,
          route: '/routines/templates'),
      const _LibraryEntry(
          title: 'Akşam rutini',
          tagline: 'Dinlenme ve hazırlık',
          meta: '45 dk',
          icon: Icons.nights_stay_rounded,
          accent: GlassTheme.secondary,
          domain: _LibraryDomain.routine,
          route: '/routines/templates'),
      const _LibraryEntry(
          title: 'Derin iş bloğu',
          tagline: '90 dk odak seansı',
          meta: '90 dk',
          icon: Icons.center_focus_strong_rounded,
          accent: GlassTheme.primary,
          domain: _LibraryDomain.routine,
          route: '/routines/templates'),
      // ── Diet ──
      const _LibraryEntry(
          title: 'Akdeniz diyeti',
          tagline: 'Dengeli uzun vade',
          meta: 'Sürdürülebilir',
          icon: Icons.restaurant_rounded,
          accent: Color(0xFFFFB3B5),
          domain: _LibraryDomain.diet,
          route: '/today/health/diet'),
      const _LibraryEntry(
          title: 'Düşük karbonhidrat',
          tagline: 'Kan şekeri kontrolü',
          meta: '< 100 g karb',
          icon: Icons.eco_rounded,
          accent: GlassTheme.primary,
          domain: _LibraryDomain.diet,
          route: '/today/health/diet'),
      const _LibraryEntry(
          title: 'Aralıklı oruç 16/8',
          tagline: 'Metabolik fleksibilite',
          meta: '16 saat',
          icon: Icons.schedule_rounded,
          accent: GlassTheme.secondary,
          domain: _LibraryDomain.diet,
          route: '/today/health/diet'),
      // ── Workout ──
      const _LibraryEntry(
          title: 'Push / Pull / Legs',
          tagline: 'Klasik hipertrofi',
          meta: '6 gün / hafta',
          icon: Icons.fitness_center_rounded,
          accent: GlassTheme.primary,
          domain: _LibraryDomain.workout,
          route: '/today/health/program/workout'),
      const _LibraryEntry(
          title: 'Full body',
          tagline: 'Başlangıç düzeyi',
          meta: '3 gün / hafta',
          icon: Icons.accessibility_new_rounded,
          accent: GlassTheme.primary,
          domain: _LibraryDomain.workout,
          route: '/today/health/program/workout'),
      const _LibraryEntry(
          title: 'Zone 2 kardiyo',
          tagline: 'Mitokondriyal kapasite',
          meta: '45-60 dk',
          icon: Icons.directions_run_rounded,
          accent: GlassTheme.secondary,
          domain: _LibraryDomain.workout,
          route: '/today/health/program/cardio'),
      // ── Sleep ──
      const _LibraryEntry(
          title: 'Uyku hijyeni protokolü',
          tagline: 'Sirkadiyen sıfırlama',
          meta: '2 hafta',
          icon: Icons.bedtime_rounded,
          accent: GlassTheme.secondary,
          domain: _LibraryDomain.sleep,
          route: '/today/health/sleep'),
      const _LibraryEntry(
          title: 'Mavi ışık diyeti',
          tagline: 'Melatonin koruması',
          meta: 'Günlük',
          icon: Icons.visibility_off_rounded,
          accent: Color(0xFFFFB3B5),
          domain: _LibraryDomain.sleep,
          route: '/today/health/sleep'),
    ];
    return entries;
  }
}

// ── Models ──────────────────────────────────────────────────────────

enum _LibraryDomain {
  all,
  bloodwork,
  breathing,
  routine,
  diet,
  workout,
  sleep,
}

extension on _LibraryDomain {
  String get label {
    switch (this) {
      case _LibraryDomain.all:
        return 'Hepsi';
      case _LibraryDomain.bloodwork:
        return 'Kan';
      case _LibraryDomain.breathing:
        return 'Nefes';
      case _LibraryDomain.routine:
        return 'Rutin';
      case _LibraryDomain.diet:
        return 'Beslenme';
      case _LibraryDomain.workout:
        return 'Antrenman';
      case _LibraryDomain.sleep:
        return 'Uyku';
    }
  }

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
  final bool selected;
  final VoidCallback onTap;
  const _DomainChip(
      {required this.domain, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected
              ? GlassTheme.primary.withValues(alpha: 0.15)
              : GlassTheme.cardGlass,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected ? GlassTheme.primary : GlassTheme.cardBorder,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(domain.icon,
                size: 14,
                color: selected
                    ? GlassTheme.primary
                    : GlassTheme.textSecondary),
            const SizedBox(width: 6),
            Text(domain.label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: selected
                      ? GlassTheme.primary
                      : GlassTheme.textPrimary,
                )),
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
    return GlassCard(
      onTap: () {
        HapticFeedback.selectionClick();
        context.push(entry.route);
      },
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(GlassTheme.radiusMd),
              color: entry.accent.withValues(alpha: 0.12),
              border: Border.all(color: entry.accent.withValues(alpha: 0.3)),
            ),
            child: Icon(entry.icon, color: entry.accent, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(entry.title,
                          style: GlassTheme.manrope(
                              fontSize: 15, fontWeight: FontWeight.w600),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis),
                    ),
                    Text(entry.meta,
                        style: GlassTheme.label
                            .copyWith(color: entry.accent)),
                  ],
                ),
                const SizedBox(height: 2),
                Text(entry.tagline,
                    style: GlassTheme.bodySmall, maxLines: 1),
              ],
            ),
          ),
          const SizedBox(width: 6),
          const Icon(Icons.chevron_right_rounded,
              color: GlassTheme.textTertiary, size: 20),
        ],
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
          const Icon(Icons.search_off_rounded,
              size: 48, color: GlassTheme.textTertiary),
          const SizedBox(height: 12),
          Text(
            query.isEmpty
                ? 'Bu kategoride içerik yok'
                : '"$query" için sonuç yok',
            style: GlassTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}
