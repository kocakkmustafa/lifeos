import 'package:flutter/material.dart';
import 'package:lifeos/features/home/domain/models/strategic_models.dart';

/// Analyzes all module data and picks the single most important focus for today.
///
/// Priority rules (highest to lowest):
/// 1. Declining trend (negative trendValue)
/// 2. Low adherence / low score
/// 3. Long streak break (streak == 0 in health)
/// 4. Low overall score
class DailyFocusService {
  const DailyFocusService();

  /// Returns the single most important [DailyFocus] for today based on
  /// cross-module analysis of the [StrategicSummary].
  DailyFocus determineFocus(StrategicSummary summary) {
    final candidates = <_FocusCandidate>[];

    // ── Health Analysis ──────────────────────────────────────────────────
    _analyzeHealth(summary.health, candidates);

    // ── Education Analysis ───────────────────────────────────────────────
    _analyzeEducation(summary.education, candidates);

    // ── Finance Analysis ─────────────────────────────────────────────────
    _analyzeFinance(summary.finance, candidates);

    // ── Life Analysis ────────────────────────────────────────────────────
    _analyzeLife(summary.life, candidates);

    // Sort by priority (highest first)
    candidates.sort((a, b) => b.priority.compareTo(a.priority));

    if (candidates.isEmpty) {
      return const DailyFocus(
        module: 'life',
        message: 'Her sey yolunda — bugunu keyfine bak!',
        actionLabel: 'Panoya Git',
        route: '/life-dashboard',
        icon: Icons.spa_outlined,
      );
    }

    final winner = candidates.first;
    return winner.focus;
  }

  void _analyzeHealth(HealthModuleData health, List<_FocusCandidate> out) {
    // Declining trend is highest priority
    if (health.status == ModuleStatus.declining ||
        health.status == ModuleStatus.critical) {
      out.add(const _FocusCandidate(
        priority: 100,
        focus: DailyFocus(
          module: 'health',
          message: 'Saglik metriklerin dususte — bugunu toparlanma gunu yap.',
          actionLabel: 'Saglik Paneli',
          route: '/health',
          icon: Icons.monitor_heart_outlined,
        ),
      ));
      return;
    }

    // Sleep adherence is low
    if (health.sleepAdherence <= 3) {
      out.add(const _FocusCandidate(
        priority: 90,
        focus: DailyFocus(
          module: 'health',
          message: 'Uyku borcun birikiyor — bu gece erken yat.',
          actionLabel: 'Uyku Takibi',
          route: '/health',
          icon: Icons.bedtime_outlined,
        ),
      ));
    }

    // Fitness streak broken
    if (health.fitnessStreak == 0) {
      out.add(const _FocusCandidate(
        priority: 85,
        focus: DailyFocus(
          module: 'health',
          message: 'Antrenman serin kirildi — bugün yeniden basla.',
          actionLabel: 'Antrenman',
          route: '/health',
          icon: Icons.fitness_center_outlined,
        ),
      ));
    } else if (health.fitnessAdherence <= 2) {
      out.add(_FocusCandidate(
        priority: 80,
        focus: DailyFocus(
          module: 'health',
          message:
              '${7 - health.fitnessAdherence} gundur antrenman yapmadin.',
          actionLabel: 'Antrenman',
          route: '/health',
          icon: Icons.fitness_center_outlined,
        ),
      ));
    }

    // Low total adherence
    if (health.totalAdherenceScore < 20) {
      out.add(const _FocusCandidate(
        priority: 75,
        focus: DailyFocus(
          module: 'health',
          message: 'Haftalik saglik uyumun dusuk — kucuk adimlarla basla.',
          actionLabel: 'Saglik Paneli',
          route: '/health',
          icon: Icons.monitor_heart_outlined,
        ),
      ));
    }
  }

  void _analyzeEducation(
      EducationModuleData education, List<_FocusCandidate> out) {
    if (education.status == ModuleStatus.declining ||
        education.status == ModuleStatus.critical) {
      out.add(const _FocusCandidate(
        priority: 95,
        focus: DailyFocus(
          module: 'education',
          message: 'Ogrenme momentumun dusuyor — bugün 30 dk calis.',
          actionLabel: 'Ders Plani',
          route: '/education',
          icon: Icons.school_outlined,
        ),
      ));
      return;
    }

    // Consistency streak broken
    if (education.consistencyStreak == 0) {
      out.add(const _FocusCandidate(
        priority: 82,
        focus: DailyFocus(
          module: 'education',
          message: 'Calisma serin kirildi — bugün yeniden basla.',
          actionLabel: 'Ders Plani',
          route: '/education',
          icon: Icons.school_outlined,
        ),
      ));
    }

    // Low weekly hours
    if (education.weeklyHours < 5) {
      out.add(_FocusCandidate(
        priority: 70,
        focus: DailyFocus(
          module: 'education',
          message:
              'Bu hafta sadece ${education.weeklyHours.toStringAsFixed(1)} saat calistin.',
          actionLabel: 'Calismaya Basla',
          route: '/education',
          icon: Icons.school_outlined,
        ),
      ));
    }

    // Low completion rate
    if (education.completionRate < 0.5) {
      out.add(const _FocusCandidate(
        priority: 65,
        focus: DailyFocus(
          module: 'education',
          message:
              'Tamamlama oranin %50\'nin altinda — bir gorevi bitir.',
          actionLabel: 'Gorevler',
          route: '/education',
          icon: Icons.task_alt_outlined,
        ),
      ));
    }
  }

  void _analyzeFinance(FinanceModuleData finance, List<_FocusCandidate> out) {
    if (finance.status == ModuleStatus.declining ||
        finance.status == ModuleStatus.critical) {
      out.add(const _FocusCandidate(
        priority: 95,
        focus: DailyFocus(
          module: 'finance',
          message: 'Finansal sagligin dususte — harcamalarini gozden gecir.',
          actionLabel: 'Finans Paneli',
          route: '/finance',
          icon: Icons.account_balance_wallet_outlined,
        ),
      ));
      return;
    }

    // Low savings rate
    if (finance.savingsRate < 0.1) {
      out.add(const _FocusCandidate(
        priority: 78,
        focus: DailyFocus(
          module: 'finance',
          message: 'Tasarruf oranin %10\'un altinda — butceni kontrol et.',
          actionLabel: 'Butce',
          route: '/finance',
          icon: Icons.savings_outlined,
        ),
      ));
    }

    // Negative monthly change
    if (finance.monthlyChange < 0) {
      out.add(_FocusCandidate(
        priority: 72,
        focus: DailyFocus(
          module: 'finance',
          message:
              'Bu ay portfoyun %${finance.monthlyChange.abs().toStringAsFixed(1)} deger kaybetti.',
          actionLabel: 'Portfoy',
          route: '/finance',
          icon: Icons.trending_down_outlined,
        ),
      ));
    }
  }

  void _analyzeLife(LifeModuleData life, List<_FocusCandidate> out) {
    if (life.status == ModuleStatus.declining ||
        life.status == ModuleStatus.critical) {
      out.add(const _FocusCandidate(
        priority: 93,
        focus: DailyFocus(
          module: 'life',
          message: 'Yasam dengen bozuluyor — oncelikleri gozden gecir.',
          actionLabel: 'Yasam Paneli',
          route: '/life-dashboard',
          icon: Icons.spa_outlined,
        ),
      ));
      return;
    }

    // Strategic drift
    if (life.strategicDriftWarning) {
      out.add(const _FocusCandidate(
        priority: 88,
        focus: DailyFocus(
          module: 'life',
          message: 'Stratejik sapma uyarisi — hedeflerinle hizalan.',
          actionLabel: 'Hedefler',
          route: '/life-dashboard',
          icon: Icons.gps_fixed_outlined,
        ),
      ));
    }

    // Low alignment
    if (life.alignmentScore < 5) {
      out.add(const _FocusCandidate(
        priority: 68,
        focus: DailyFocus(
          module: 'life',
          message: 'Hizalama skorun dusuk — vizyonunu guncelle.',
          actionLabel: 'Vizyon',
          route: '/life-dashboard',
          icon: Icons.spa_outlined,
        ),
      ));
    }
  }
}

class _FocusCandidate {
  final int priority;
  final DailyFocus focus;

  const _FocusCandidate({required this.priority, required this.focus});
}
