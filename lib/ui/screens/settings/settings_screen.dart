import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:lifeos/ui/shell/app_shell.dart';
import 'package:lifeos/ui/theme/app_theme.dart';
import 'package:lifeos/ui/theme/tokens.dart';
import 'package:lifeos/ui/widgets/atoms/atoms.dart';

/// `/settings` — Ben sekmesi. Profile, premium, backup, privacy, theme, lang.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.lifeos;
    return Scaffold(
      backgroundColor: t.bgPrimary,
      body: Column(
        children: [
          const TopBar(title: 'Ben'),
          Expanded(
            child: ListView(
              children: [
                const SizedBox(height: AppSpace.s4),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpace.s5),
                  child: Row(
                    children: [
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          color: t.bgInset,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(Icons.person, color: t.inkTertiary, size: 28),
                      ),
                      const SizedBox(width: AppSpace.s4),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Mustafa Kaan',
                                style: Theme.of(context).textTheme.titleMedium),
                            Text('kocakmkaan@gmail.com',
                                style: TextStyle(
                                    fontSize: 13, color: t.inkTertiary)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpace.s5),
                _SettingsGroup(
                  label: 'Hesap',
                  items: [
                    _SettingsItem(
                        icon: Icons.person_outline,
                        title: 'Kişisel bilgi',
                        onTap: () => context.go('/settings/profile')),
                    _SettingsItem(
                        icon: Icons.lock_outline,
                        title: 'Gizlilik & şifreleme',
                        onTap: () => context.go('/settings/privacy')),
                  ],
                ),
                _SettingsGroup(
                  label: 'Veri',
                  items: [
                    _SettingsItem(
                        icon: Icons.cloud_sync_outlined,
                        title: 'Yedekleme & senkron',
                        onTap: () => context.go('/settings/backup')),
                    _SettingsItem(
                        icon: Icons.file_download_outlined,
                        title: 'Dışa aktar (CSV / JSON / PDF)',
                        onTap: () => context.go('/settings/export')),
                    _SettingsItem(
                        icon: Icons.archive_outlined,
                        title: 'Arşiv merkezi',
                        onTap: () => context.go('/archive')),
                  ],
                ),
                _SettingsGroup(
                  label: 'Görünüm',
                  items: [
                    _SettingsItem(
                        icon: Icons.color_lens_outlined,
                        title: 'İnce ayar (tema, yoğunluk)',
                        trailing: 'Sistem',
                        onTap: () => context.go('/settings/tweaks')),
                    _SettingsItem(
                        icon: Icons.translate_outlined,
                        title: 'Dil',
                        trailing: 'Türkçe',
                        onTap: () => context.go('/settings/tweaks')),
                  ],
                ),
                _SettingsGroup(
                  label: 'Bağlantılar',
                  items: [
                    _SettingsItem(
                        icon: Icons.health_and_safety_outlined,
                        title: 'Sağlık (HealthKit / Health Connect)',
                        onTap: () => context.go('/settings/health-connect')),
                    _SettingsItem(
                        icon: Icons.notifications_outlined,
                        title: 'Bildirimler',
                        onTap: () => context.go('/settings/notifications')),
                  ],
                ),
                _SettingsGroup(
                  label: 'Kütüphaneler (kanıt-tabanlı)',
                  items: [
                    _SettingsItem(
                        icon: Icons.fitness_center_outlined,
                        title: 'Antrenman programları',
                        trailing: 'ACSM / NSCA',
                        onTap: () => context.go('/health/programs')),
                    _SettingsItem(
                        icon: Icons.sports_gymnastics_outlined,
                        title: 'Egzersiz kütüphanesi',
                        trailing: '35+ form ipucu',
                        onTap: () => context.go('/health/exercises')),
                    _SettingsItem(
                        icon: Icons.restaurant_menu_outlined,
                        title: 'Beslenme planları',
                        trailing: 'Akdeniz / DASH / IF',
                        onTap: () => context.go('/health/diet-plans')),
                    _SettingsItem(
                        icon: Icons.self_improvement_outlined,
                        title: 'Meditasyon programları',
                        trailing: 'MBSR / Box / NSDR',
                        onTap: () => context.go('/health/meditation')),
                    _SettingsItem(
                        icon: Icons.savings_outlined,
                        title: 'Finans stratejileri',
                        trailing: '50/30/20 / FIRE / DCA',
                        onTap: () => context.go('/finance/strategies')),
                  ],
                ),
                _SettingsGroup(
                  label: 'İleri özellikler',
                  items: [
                    _SettingsItem(
                        icon: Icons.account_balance_outlined,
                        title: 'Borç yönetimi',
                        onTap: () => context.go('/finance/debt')),
                    _SettingsItem(
                        icon: Icons.timeline_outlined,
                        title: 'FIRE projeksiyonu',
                        onTap: () => context.go('/finance/fire')),
                    _SettingsItem(
                        icon: Icons.shield_outlined,
                        title: 'Risk skoru (portföy)',
                        onTap: () => context.go('/finance/risk')),
                    _SettingsItem(
                        icon: Icons.pie_chart_outline,
                        title: 'Bütçe kuralları (50/30/20)',
                        onTap: () => context.go('/finance/budget-rules')),
                    _SettingsItem(
                        icon: Icons.show_chart,
                        title: 'Performans (Sharpe/Sortino)',
                        onTap: () => context.go('/finance/performance')),
                    _SettingsItem(
                        icon: Icons.style_outlined,
                        title: 'Spaced repetition (FSRS)',
                        onTap: () => context.go('/education/flashcards')),
                    _SettingsItem(
                        icon: Icons.emoji_events_outlined,
                        title: 'Gamification (XP & rozet)',
                        onTap: () => context.go('/education/gamification')),
                    _SettingsItem(
                        icon: Icons.trending_up_outlined,
                        title: 'Büyüme akışı + ROI',
                        onTap: () => context.go('/education/growth')),
                    _SettingsItem(
                        icon: Icons.list_alt_outlined,
                        title: 'Rutin şablonları',
                        onTap: () => context.go('/education/routines')),
                    _SettingsItem(
                        icon: Icons.calendar_view_week_outlined,
                        title: '12-hafta planı',
                        onTap: () =>
                            context.go('/life-dashboard/quarterly')),
                    _SettingsItem(
                        icon: Icons.hexagon_outlined,
                        title: 'Yaşam dengesi (radar)',
                        onTap: () => context.go('/life-dashboard/radar')),
                    _SettingsItem(
                        icon: Icons.flight_takeoff_outlined,
                        title: 'Özgürlük simülatörü',
                        onTap: () => context.go('/life-dashboard/freedom')),
                    _SettingsItem(
                        icon: Icons.equalizer_outlined,
                        title: 'Kişisel temel (baselines)',
                        onTap: () => context.go('/baselines')),
                  ],
                ),
                _SettingsGroup(
                  label: 'Premium',
                  items: [
                    _SettingsItem(
                        icon: Icons.workspace_premium_outlined,
                        title: 'Premium özellikler',
                        trailing: 'Yakında',
                        onTap: () {}),
                  ],
                ),
                _SettingsGroup(
                  label: 'Hakkında',
                  items: [
                    _SettingsItem(
                        icon: Icons.info_outline,
                        title: 'Sürüm',
                        trailing: 'v1.0.0+3',
                        onTap: () {}),
                    _SettingsItem(
                        icon: Icons.privacy_tip_outlined,
                        title: 'Gizlilik politikası',
                        onTap: () => launchUrl(Uri.parse(
                            'https://kocakkmustafa.github.io/lifeos-policies/privacy.html'))),
                    _SettingsItem(
                        icon: Icons.description_outlined,
                        title: 'Hizmet şartları',
                        onTap: () => launchUrl(Uri.parse(
                            'https://kocakkmustafa.github.io/lifeos-policies/terms.html'))),
                    _SettingsItem(
                        icon: Icons.bug_report_outlined,
                        title: 'Tanı & log',
                        onTap: () => context.go('/settings/diagnostics')),
                  ],
                ),
                const SizedBox(height: AppSpace.s8),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingsGroup extends StatelessWidget {
  final String label;
  final List<_SettingsItem> items;
  const _SettingsGroup({required this.label, required this.items});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpace.s5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpace.s5),
            child: SectionHeader(label),
          ),
          ...items,
        ],
      ),
    );
  }
}

class _SettingsItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? trailing;
  final VoidCallback? onTap;
  const _SettingsItem({
    required this.icon,
    required this.title,
    this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.lifeos;
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(
            horizontal: AppSpace.s5, vertical: AppSpace.s3),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: t.line)),
        ),
        child: Row(
          children: [
            Icon(icon, size: 20, color: t.inkSecondary),
            const SizedBox(width: AppSpace.s3),
            Expanded(
              child: Text(title,
                  style: TextStyle(fontSize: 14, color: t.inkPrimary)),
            ),
            if (trailing != null)
              Padding(
                padding: const EdgeInsets.only(right: AppSpace.s2),
                child: Text(trailing!,
                    style: TextStyle(fontSize: 13, color: t.inkTertiary)),
              ),
            Icon(Icons.arrow_forward_ios, size: 12, color: t.inkTertiary),
          ],
        ),
      ),
    );
  }
}
