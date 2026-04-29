import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/ui/shell/app_shell.dart';
import 'package:lifeos/ui/theme/app_theme.dart';
import 'package:lifeos/ui/widgets/home/domain_card.dart';

/// `/home` — five domain rows. Each row: AI sentence, stats, sparkline, dot.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.lifeos;
    return Scaffold(
      backgroundColor: t.bgPrimary,
      body: Column(
        children: [
          const TopBar(title: 'Alanlar'),
          Expanded(
            child: ListView(
              children: [
                DomainCard(
                  label: 'Sağlık',
                  aiSentence: '"Bugün iyi durumdasın."',
                  stats: 'Readiness 78  ·  Streak 12 gün',
                  trend: const [62, 65, 68, 64, 70, 75, 78],
                  domain: 'health',
                  hasPendingAction: true,
                  onTap: () => context.go('/health'),
                ),
                DomainCard(
                  label: 'Finans',
                  aiSentence: '"Bu ay +%2.3."',
                  stats: 'Net değer ₺248.120  ·  Bütçe %68',
                  trend: const [240, 242, 244, 243, 245, 247, 248],
                  domain: 'finance',
                  onTap: () => context.go('/finance'),
                ),
                DomainCard(
                  label: 'Eğitim',
                  aiSentence: '"12 saat çalışma · 4 kurs aktif."',
                  stats: '12s · 4 kurs · 1 pomodoro bugün',
                  trend: const [1.5, 2, 1, 2.5, 1.5, 2, 1.5],
                  domain: 'education',
                  hasPendingAction: true,
                  onTap: () => context.go('/education'),
                ),
                DomainCard(
                  label: 'Yaşam',
                  aiSentence: '"Hizalama 8.2/10."',
                  stats: '3 hedef aktif  ·  hizalama 8.2',
                  trend: const [7.5, 7, 8, 7.8, 8.2, 8, 8.2],
                  domain: 'life',
                  onTap: () => context.go('/life-dashboard'),
                ),
                DomainCard(
                  label: 'Araç',
                  aiSentence: '"Servise 1.816 km kaldı."',
                  stats: '92.400 km  ·  6.4 lt/100  ·  ₺4.820 bu ay',
                  trend: const [40, 50, 45, 60, 55, 65, 70],
                  domain: 'vehicle',
                  onTap: () => context.go('/vehicle'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
