import 'dart:ui';
import 'package:flutter/material.dart';

import 'package:lifeos/features/today/presentation/widgets/marble_background.dart';
import 'package:lifeos/shared/theme/glass_theme.dart';

// ─── Data Models ────────────────────────────────────────────────────

class _RoutineItem {
  final String name;
  final IconData icon;

  const _RoutineItem(this.name, this.icon);
}

class _RoutineTemplate {
  final String name;
  final String description;
  final String frequency;
  final String estimatedTime;
  final String difficulty; // Kolay, Orta, Zor
  final List<_RoutineItem> items;

  const _RoutineTemplate({
    required this.name,
    required this.description,
    required this.frequency,
    required this.estimatedTime,
    required this.difficulty,
    required this.items,
  });
}

class _TemplateCategory {
  final String name;
  final IconData icon;
  final Color color;
  final List<_RoutineTemplate> templates;

  const _TemplateCategory({
    required this.name,
    required this.icon,
    required this.color,
    required this.templates,
  });
}

// ─── Template Data ──────────────────────────────────────────────────

final List<_TemplateCategory> _categories = [
  const _TemplateCategory(
    name: 'Sabah Rutini',
    icon: Icons.wb_sunny_outlined,
    color: Color(0xFFFFD43B),
    templates: [
      _RoutineTemplate(
        name: 'Sabah Rutini',
        description:
            'Güne enerjik başlamak için ideal sabah rutini. Erken kalkış, hidrasyon ve hareketle güne hazırlan.',
        frequency: 'Her gün',
        estimatedTime: '~60 dk',
        difficulty: 'Orta',
        items: [
          _RoutineItem('Erken Kalkış (06:00)', Icons.alarm),
          _RoutineItem('Su İç (1 bardak)', Icons.water_drop_outlined),
          _RoutineItem('10dk Meditasyon', Icons.self_improvement),
          _RoutineItem('15dk Egzersiz/Stretching', Icons.fitness_center),
          _RoutineItem('Soğuk Duş', Icons.shower_outlined),
          _RoutineItem('Günlük Hedef Belirleme', Icons.flag_outlined),
          _RoutineItem('Sağlıklı Kahvaltı', Icons.restaurant_outlined),
        ],
      ),
    ],
  ),
  const _TemplateCategory(
    name: 'Akşam Rutini',
    icon: Icons.nightlight_outlined,
    color: Color(0xFFDA77F2),
    templates: [
      _RoutineTemplate(
        name: 'Akşam Rutini',
        description:
            'Günü değerlendir, yarına hazırlan ve kaliteli uyku için zihni sakinleştir.',
        frequency: 'Her gün',
        estimatedTime: '~45 dk',
        difficulty: 'Kolay',
        items: [
          _RoutineItem('Günlük Z-Raporu', Icons.summarize_outlined),
          _RoutineItem('Yarınki Plan', Icons.checklist_outlined),
          _RoutineItem('10dk Okuma', Icons.menu_book_outlined),
          _RoutineItem('Ekran Kapatma (21:00)', Icons.phone_disabled_outlined),
          _RoutineItem(
              'Meditasyon/Nefes Egzersizi', Icons.air_outlined),
          _RoutineItem('Minnettar Günlüğü', Icons.favorite_outline),
        ],
      ),
    ],
  ),
  const _TemplateCategory(
    name: 'Fitness',
    icon: Icons.fitness_center,
    color: Color(0xFFFF6B6B),
    templates: [
      _RoutineTemplate(
        name: 'Fitness Rutini',
        description:
            'Haftalık antrenman programı ile fiziksel sağlığını ve dayanıklılığını artır.',
        frequency: 'Haftalık',
        estimatedTime: '~5 saat/hafta',
        difficulty: 'Zor',
        items: [
          _RoutineItem('Haftada 4 gün antrenman', Icons.calendar_today),
          _RoutineItem('3x Kardiyo (30dk)', Icons.directions_run),
          _RoutineItem('2x Stretching (15dk)', Icons.accessibility_new),
          _RoutineItem('10.000 adım/gün', Icons.directions_walk),
          _RoutineItem('Protein hedefi takibi', Icons.restaurant),
        ],
      ),
    ],
  ),
  const _TemplateCategory(
    name: 'Beslenme',
    icon: Icons.restaurant_menu,
    color: Color(0xFF51CF66),
    templates: [
      _RoutineTemplate(
        name: 'Sağlıklı Beslenme',
        description:
            'Dengeli beslenme alışkanlıkları ile enerji seviyeni yüksek tut.',
        frequency: 'Her gün',
        estimatedTime: 'Sürekli',
        difficulty: 'Orta',
        items: [
          _RoutineItem('3 ana öğün + 2 ara öğün', Icons.lunch_dining),
          _RoutineItem('2.5L su/gün', Icons.water_drop),
          _RoutineItem('Şeker azaltma', Icons.do_not_disturb_alt),
          _RoutineItem('Sebze/meyve takibi', Icons.eco_outlined),
        ],
      ),
    ],
  ),
  const _TemplateCategory(
    name: 'Kişisel Gelişim',
    icon: Icons.trending_up,
    color: Color(0xFF4DABF7),
    templates: [
      _RoutineTemplate(
        name: 'Kişisel Gelişim',
        description:
            'Her gün biraz daha ilerle. Okuma, öğrenme ve pratik ile kendini geliştir.',
        frequency: 'Her gün',
        estimatedTime: '~60 dk/gün',
        difficulty: 'Orta',
        items: [
          _RoutineItem('30dk/gün okuma', Icons.auto_stories),
          _RoutineItem('Online kurs (1 ders/gün)', Icons.school_outlined),
          _RoutineItem('Yeni beceri pratik', Icons.build_outlined),
          _RoutineItem('Haftalık değerlendirme', Icons.assessment_outlined),
        ],
      ),
    ],
  ),
  const _TemplateCategory(
    name: 'Finansal Disiplin',
    icon: Icons.account_balance_wallet_outlined,
    color: Color(0xFF00D1B2),
    templates: [
      _RoutineTemplate(
        name: 'Finansal Disiplin',
        description:
            'Harcamalarını kontrol altına al, birikim hedeflerine ulaş.',
        frequency: 'Günlük + Haftalık',
        estimatedTime: '~10 dk/gün',
        difficulty: 'Kolay',
        items: [
          _RoutineItem(
              'Günlük harcama kaydı', Icons.edit_note_outlined),
          _RoutineItem(
              'Haftalık bütçe kontrolü', Icons.pie_chart_outline),
          _RoutineItem(
              'Aylık tasarruf hedefi', Icons.savings_outlined),
          _RoutineItem(
              'Gereksiz harcama farkındalığı', Icons.warning_amber_outlined),
        ],
      ),
    ],
  ),
];

// ─── Screen ─────────────────────────────────────────────────────────

class RoutineTemplatesScreen extends StatefulWidget {
  const RoutineTemplatesScreen({super.key});

  @override
  State<RoutineTemplatesScreen> createState() => _RoutineTemplatesScreenState();
}

class _RoutineTemplatesScreenState extends State<RoutineTemplatesScreen> {
  int _selectedCategoryIndex = 0;
  final Set<String> _activatedTemplates = {};

  @override
  Widget build(BuildContext context) {
    final category = _categories[_selectedCategoryIndex];

    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new,
              color: Colors.white70, size: 20),
          tooltip: 'Geri',
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'Rutin Şablonları',
          style: TextStyle(
            color: GlassTheme.textPrimary,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
      ),
      body: MarbleBackground(
        child: SafeArea(
          child: Column(
            children: [
              // ── Category Chips ──
              SizedBox(
                height: 48,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: _categories.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final cat = _categories[index];
                    final selected = index == _selectedCategoryIndex;
                    return GestureDetector(
                      onTap: () =>
                          setState(() => _selectedCategoryIndex = index),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: selected
                              ? cat.color.withValues(alpha: 0.2)
                              : GlassTheme.cardGlass,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: selected
                                ? cat.color.withValues(alpha: 0.6)
                                : GlassTheme.cardBorder,
                            width: 1,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(cat.icon,
                                size: 16,
                                color: selected
                                    ? cat.color
                                    : GlassTheme.textSecondary),
                            const SizedBox(width: 6),
                            Text(
                              cat.name,
                              style: TextStyle(
                                color: selected
                                    ? cat.color
                                    : GlassTheme.textSecondary,
                                fontSize: 13,
                                fontWeight: selected
                                    ? FontWeight.w600
                                    : FontWeight.w400,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),

              // ── Template Cards ──
              Expanded(
                child: ListView.separated(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  itemCount: category.templates.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final template = category.templates[index];
                    final isActivated =
                        _activatedTemplates.contains(template.name);
                    return _TemplateCard(
                      template: template,
                      color: category.color,
                      isActivated: isActivated,
                      onActivate: () {
                        setState(() {
                          if (isActivated) {
                            _activatedTemplates.remove(template.name);
                          } else {
                            _activatedTemplates.add(template.name);
                          }
                        });
                        if (!isActivated) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                  '${template.name} rutinlerine eklendi!'),
                              backgroundColor:
                                  category.color.withValues(alpha: 0.9),
                              behavior: SnackBarBehavior.floating,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12)),
                            ),
                          );
                        }
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Template Card Widget ───────────────────────────────────────────

class _TemplateCard extends StatelessWidget {
  final _RoutineTemplate template;
  final Color color;
  final bool isActivated;
  final VoidCallback onActivate;

  const _TemplateCard({
    required this.template,
    required this.color,
    required this.isActivated,
    required this.onActivate,
  });

  Color _difficultyColor(String difficulty) {
    switch (difficulty) {
      case 'Kolay':
        return const Color(0xFF51CF66);
      case 'Orta':
        return const Color(0xFFFFD43B);
      case 'Zor':
        return const Color(0xFFFF6B6B);
      default:
        return GlassTheme.textSecondary;
    }
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: const Color(0xFF101014).withValues(alpha: 0.6),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isActivated
                  ? color.withValues(alpha: 0.4)
                  : Colors.white.withValues(alpha: 0.08),
              width: 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Header ──
              Row(
                children: [
                  Expanded(
                    child: Text(
                      template.name,
                      style: const TextStyle(
                        color: GlassTheme.textPrimary,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (isActivated)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.check_circle, color: color, size: 14),
                          const SizedBox(width: 4),
                          Text('Aktif',
                              style: TextStyle(
                                  color: color,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),

              // ── Description ──
              Text(
                template.description,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.6),
                  fontSize: 13,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 14),

              // ── Meta chips ──
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  _MetaChip(
                      icon: Icons.repeat,
                      label: template.frequency,
                      color: GlassTheme.textSecondary),
                  _MetaChip(
                      icon: Icons.schedule,
                      label: template.estimatedTime,
                      color: GlassTheme.textSecondary),
                  _MetaChip(
                      icon: Icons.speed,
                      label: template.difficulty,
                      color: _difficultyColor(template.difficulty)),
                ],
              ),
              const SizedBox(height: 16),

              // ── Items ──
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.03),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                      color: Colors.white.withValues(alpha: 0.05)),
                ),
                child: Column(
                  children: template.items.asMap().entries.map((entry) {
                    final item = entry.value;
                    final isLast = entry.key == template.items.length - 1;
                    return Column(
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 28,
                              height: 28,
                              decoration: BoxDecoration(
                                color: color.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Icon(item.icon, size: 14, color: color),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                item.name,
                                style: TextStyle(
                                  color:
                                      Colors.white.withValues(alpha: 0.85),
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (!isLast) const SizedBox(height: 10),
                      ],
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 16),

              // ── Activate Button ──
              SizedBox(
                width: double.infinity,
                height: 46,
                child: ElevatedButton(
                  onPressed: onActivate,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isActivated
                        ? Colors.white.withValues(alpha: 0.08)
                        : color,
                    foregroundColor:
                        isActivated ? GlassTheme.textSecondary : Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                    elevation: 0,
                  ),
                  child: Text(
                    isActivated ? 'Devre Dışı Bırak' : 'Aktif Et',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                      color: isActivated
                          ? GlassTheme.textSecondary
                          : GlassTheme.bgPrimary,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Meta Chip ──────────────────────────────────────────────────────

class _MetaChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _MetaChip({
    required this.icon,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 5),
          Text(label,
              style:
                  TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}
