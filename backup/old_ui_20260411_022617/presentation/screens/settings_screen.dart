import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../today/presentation/providers/today_providers.dart';
import '../../../analytics/presentation/screens/weekly_review_screen.dart';
import '../../../analytics/presentation/screens/analytics_dashboard_screen.dart';
import '../../../analytics/presentation/screens/analytics_tabs_screen.dart';
import '../../../analytics/presentation/screens/correlation_matrix_screen.dart';
import '../../../analytics/presentation/screens/summary_history_screen.dart';
import '../../../ai_coach/presentation/screens/chat_screen.dart';
import '../../../life_score/presentation/screens/life_score_screen.dart';
import '../../../correlation/presentation/screens/insights_screen.dart';
import '../../../location/presentation/screens/location_setup_screen.dart';
import '../../../alter_ego/presentation/screens/alter_ego_screen.dart';
import '../../../shadow/presentation/screens/shadow_screen.dart';
import '../../../energy/presentation/screens/energy_budget_screen.dart';
import '../../../decisions/presentation/screens/decisions_screen.dart';
import '../../../journal/presentation/screens/journal_screen.dart';
import '../../../persona/presentation/screens/persona_screen.dart';
import '../../../predictive/presentation/screens/predictive_screen.dart';
import '../../../premium/presentation/screens/paywall_screen.dart';
import '../../../home/presentation/screens/home_screen.dart';
import '../../../routines/presentation/screens/routine_list_screen.dart';
import '../../../vault/presentation/screens/vault_screen.dart';
import '../../../custom_metrics/presentation/screens/custom_metric_screen.dart';
import '../../../health/presentation/screens/barcode_scanner_screen.dart';
import '../../../health/presentation/screens/body_composition_screen.dart';
import '../../../health/presentation/screens/hydration_screen.dart';
import '../../../finance/presentation/screens/net_worth_screen.dart';
import '../../../finance/presentation/screens/envelope_budget_screen.dart';
import '../../../finance/presentation/screens/debt_payoff_screen.dart';
import '../../../finance/presentation/screens/investment_screen.dart';
import '../../../education/presentation/screens/pomodoro_screen.dart';
import '../../../education/presentation/screens/reading_list_screen.dart';
import '../../../education/presentation/screens/course_tracker_screen.dart';
import '../../../education/presentation/screens/flashcard_screen.dart';
import '../../../life/presentation/screens/breathing_exercise_screen.dart';
import '../../../life/presentation/screens/gratitude_screen.dart';
import '../../../life/presentation/screens/social_tracker_screen.dart';
import '../../../life/presentation/screens/digital_detox_screen.dart';
import '../../../life/presentation/screens/outdoor_tracker_screen.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userIdAsync = ref.watch(currentUserIdProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Ayarlar')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            // Profile
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Profil', style: AppTextStyles.titleMedium),
                  const SizedBox(height: AppSpacing.sm),
                  userIdAsync.when(
                    data: (id) => Text('Kullanıcı ID: $id',
                        style: AppTextStyles.bodyMedium),
                    loading: () => const CircularProgressIndicator(),
                    error: (_, _) => const Text('Hata'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            // ── Genel ──
            _SectionHeader(title: 'Genel'),
            _NavTile(
              icon: Icons.palette,
              color: AppColors.tertiary,
              title: 'Tema',
              subtitle: 'Dark Glassmorphism (sabit)',
            ),
            _NavTile(
              icon: Icons.notifications,
              color: AppColors.secondary,
              title: 'Bildirimler',
              subtitle: 'Günlük hatırlatıcılar',
              trailing: Switch(
                value: true,
                onChanged: (_) {},
                activeThumbColor: AppColors.primary,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            // ── Günlük ──
            _SectionHeader(title: 'Günlük'),
            _NavTile(
              icon: Icons.dashboard,
              color: AppColors.primary,
              title: 'Dashboard',
              onTap: () => _push(context, const HomeScreen()),
            ),
            _NavTile(
              icon: Icons.checklist,
              color: AppColors.secondary,
              title: 'Rutinler',
              onTap: () => _push(context, const RoutineListScreen()),
            ),
            _NavTile(
              icon: Icons.auto_stories,
              color: AppColors.tertiary,
              title: 'Life Journal',
              onTap: () => _push(context, const JournalScreen()),
            ),
            _NavTile(
              icon: Icons.lock,
              color: AppColors.info,
              title: 'Vault',
              onTap: () => _push(context, const VaultScreen()),
            ),
            const SizedBox(height: AppSpacing.lg),

            // ── AI & Analiz ──
            _SectionHeader(title: 'AI & Analiz'),
            _NavTile(
              icon: Icons.smart_toy,
              color: AppColors.primary,
              title: 'AI Koç',
              onTap: () => _push(context, const ChatScreen()),
            ),
            _NavTile(
              icon: Icons.speed,
              color: AppColors.secondary,
              title: 'Life Score\u2122',
              onTap: () => _push(context, const LifeScoreScreen()),
            ),
            _NavTile(
              icon: Icons.analytics,
              color: AppColors.tertiary,
              title: 'Analytics',
              onTap: () => _push(context, const AnalyticsTabsScreen()),
            ),
            _NavTile(
              icon: Icons.bar_chart,
              color: AppColors.primary,
              title: 'Analytics Dashboard',
              onTap: () => _push(context, const AnalyticsDashboardScreen()),
            ),
            _NavTile(
              icon: Icons.grid_on,
              color: AppColors.secondary,
              title: 'Korelasyon Matrisi',
              onTap: () => _push(context, const CorrelationMatrixScreen()),
            ),
            _NavTile(
              icon: Icons.insights,
              color: AppColors.info,
              title: 'Insights',
              onTap: () => _push(context, const InsightsScreen()),
            ),
            _NavTile(
              icon: Icons.history,
              color: AppColors.tertiary,
              title: 'Özet Geçmişi',
              onTap: () => _push(context, const SummaryHistoryScreen()),
            ),
            _NavTile(
              icon: Icons.bar_chart,
              color: AppColors.primary,
              title: 'Haftalık Özet',
              onTap: () => _push(context, const WeeklyReviewScreen()),
            ),
            const SizedBox(height: AppSpacing.lg),

            // ── Sağlık ──
            _SectionHeader(title: 'Sağlık'),
            _NavTile(
              icon: Icons.qr_code_scanner,
              color: AppColors.primary,
              title: 'Barkod Tarayıcı',
              onTap: () => _push(context, const BarcodeScannerScreen()),
            ),
            _NavTile(
              icon: Icons.monitor_weight,
              color: AppColors.secondary,
              title: 'Vücut Kompozisyonu',
              onTap: () => _push(context, const BodyCompositionScreen()),
            ),
            _NavTile(
              icon: Icons.water_drop,
              color: AppColors.info,
              title: 'Su Takibi',
              onTap: () => _push(context, const HydrationScreen()),
            ),
            const SizedBox(height: AppSpacing.lg),

            // ── Finans ──
            _SectionHeader(title: 'Finans'),
            _NavTile(
              icon: Icons.account_balance,
              color: AppColors.primary,
              title: 'Net Worth',
              onTap: () => _push(context, const NetWorthScreen()),
            ),
            _NavTile(
              icon: Icons.mail,
              color: AppColors.secondary,
              title: 'Zarf Bütçesi',
              onTap: () => _push(context, const EnvelopeBudgetScreen()),
            ),
            _NavTile(
              icon: Icons.credit_card_off,
              color: AppColors.tertiary,
              title: 'Borç Planlama',
              onTap: () => _push(context, const DebtPayoffScreen()),
            ),
            _NavTile(
              icon: Icons.trending_up,
              color: AppColors.info,
              title: 'Yatırım Takibi',
              onTap: () => _push(context, const InvestmentScreen()),
            ),
            const SizedBox(height: AppSpacing.lg),

            // ── Eğitim ──
            _SectionHeader(title: 'Eğitim'),
            _NavTile(
              icon: Icons.timer,
              color: AppColors.primary,
              title: 'Pomodoro',
              onTap: () => _push(context, const PomodoroScreen()),
            ),
            _NavTile(
              icon: Icons.menu_book,
              color: AppColors.secondary,
              title: 'Okuma Listesi',
              onTap: () => _push(context, const ReadingListScreen()),
            ),
            _NavTile(
              icon: Icons.school,
              color: AppColors.tertiary,
              title: 'Kurs Takibi',
              onTap: () => _push(context, const CourseTrackerScreen()),
            ),
            _NavTile(
              icon: Icons.style,
              color: AppColors.info,
              title: 'Flashcards',
              onTap: () => _push(context, const FlashcardScreen()),
            ),
            const SizedBox(height: AppSpacing.lg),

            // ── Yaşam ──
            _SectionHeader(title: 'Yaşam'),
            _NavTile(
              icon: Icons.air,
              color: AppColors.primary,
              title: 'Nefes Egzersizi',
              onTap: () => _push(context, const BreathingExerciseScreen()),
            ),
            _NavTile(
              icon: Icons.favorite,
              color: AppColors.tertiary,
              title: 'Şükran Günlüğü',
              onTap: () => _push(context, const GratitudeScreen()),
            ),
            _NavTile(
              icon: Icons.people,
              color: AppColors.secondary,
              title: 'Sosyal Bağlantılar',
              onTap: () => _push(context, const SocialTrackerScreen()),
            ),
            _NavTile(
              icon: Icons.phone_android,
              color: AppColors.info,
              title: 'Dijital Detoks',
              onTap: () => _push(context, const DigitalDetoxScreen()),
            ),
            _NavTile(
              icon: Icons.park,
              color: AppColors.primary,
              title: 'Açık Hava Takibi',
              onTap: () => _push(context, const OutdoorTrackerScreen()),
            ),
            const SizedBox(height: AppSpacing.lg),

            // ── Kişisel Gelişim ──
            _SectionHeader(title: 'Kişisel Gelişim'),
            _NavTile(
              icon: Icons.face,
              color: AppColors.tertiary,
              title: 'Alter Ego',
              onTap: () => _push(context, const AlterEgoScreen()),
            ),
            _NavTile(
              icon: Icons.track_changes,
              color: AppColors.secondary,
              title: 'Taahhüt Takibi',
              onTap: () => _push(context, const ShadowScreen()),
            ),
            _NavTile(
              icon: Icons.battery_charging_full,
              color: AppColors.primary,
              title: 'Enerji Bütçesi',
              onTap: () => _push(context, const EnergyBudgetScreen()),
            ),
            _NavTile(
              icon: Icons.gavel,
              color: AppColors.info,
              title: 'Karar Arşivi',
              onTap: () => _push(context, const DecisionsScreen()),
            ),
            _NavTile(
              icon: Icons.psychology,
              color: AppColors.secondary,
              title: 'Kişilik Analizi',
              onTap: () => _push(context, const PersonaScreen()),
            ),
            _NavTile(
              icon: Icons.warning_amber,
              color: AppColors.tertiary,
              title: 'Tahminler',
              onTap: () => _push(context, const PredictiveScreen()),
            ),
            const SizedBox(height: AppSpacing.lg),

            // ── Veri & Metrik ──
            _SectionHeader(title: 'Veri & Metrik'),
            _NavTile(
              icon: Icons.location_on,
              color: AppColors.primary,
              title: 'Konumlar',
              onTap: () => _push(context, const LocationSetupScreen()),
            ),
            _NavTile(
              icon: Icons.dashboard_customize,
              color: AppColors.secondary,
              title: 'Özel Metrikler',
              onTap: () => _push(context, const CustomMetricScreen()),
            ),
            _NavTile(
              icon: Icons.download,
              color: AppColors.info,
              title: 'Veri Export (JSON)',
              subtitle: 'Yakında',
            ),
            const SizedBox(height: AppSpacing.lg),

            // ── Premium ──
            _NavTile(
              icon: Icons.workspace_premium,
              color: const Color(0xFFFBBF24),
              title: 'Premium',
              onTap: () => _push(context, const PaywallScreen()),
            ),

            const SizedBox(height: AppSpacing.xl),
            Center(
              child: Text(
                'LifeOS v5.0.0',
                style: AppTextStyles.bodySmall,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _push(BuildContext context, Widget screen) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => screen),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Text(title, style: AppTextStyles.titleSmall),
    );
  }
}

class _NavTile extends StatelessWidget {
  const _NavTile({
    required this.icon,
    required this.color,
    required this.title,
    this.subtitle,
    this.onTap,
    this.trailing,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: GlassCard(
        child: ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Icon(icon, color: color),
          title: Text(title, style: AppTextStyles.bodyLarge),
          subtitle: subtitle != null
              ? Text(subtitle!, style: AppTextStyles.bodySmall)
              : null,
          trailing: trailing ??
              (onTap != null
                  ? Icon(Icons.chevron_right,
                      color: AppColors.textSecondary)
                  : null),
          onTap: onTap,
        ),
      ),
    );
  }
}
