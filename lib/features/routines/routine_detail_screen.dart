import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/core/services/routine_notification_service.dart';
import 'package:lifeos/core/services/routine_repository.dart';
import 'package:lifeos/domain/compute/habit_strength.dart';
import 'package:lifeos/domain/compute/routine_compute_service.dart';
import 'package:lifeos/domain/models/cross_module/routine.dart';
import 'package:lifeos/domain/models/cross_module/routine_log.dart';
import 'package:lifeos/features/routines/routines_list_screen.dart';
import 'package:lifeos/features/routines/widgets/routine_heatmap.dart';
import 'package:lifeos/features/routines/widgets/value_checkin_sheet.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/features/brain/presentation/streak_views.dart';
import 'package:lifeos/features/brain/routine_brain_sync.dart';
import 'package:lifeos/features/routines/domain/routine_frequency_label.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// Loads a single routine + its log history for the detail screen.
final _routineDetailProvider = FutureProvider.autoDispose
    .family<({Routine routine, List<RoutineLog> logs}), String>((
      ref,
      id,
    ) async {
      final repo = ref.watch(routineRepositoryProvider);
      final routine = await repo.byId(id);
      if (routine == null) {
        throw StateError('Routine not found: $id');
      }
      final logs = await repo.logsForRoutine(id, days: 365);
      return (routine: routine, logs: logs);
    });

/// `/routines/:id` — detail screen for a single routine.
///
/// Shows the routine name + meta, the current streak (kind or strict),
/// a 12-week completion heatmap, and a "Bugün tamamla" CTA.
class RoutineDetailScreen extends ConsumerWidget {
  final String routineId;

  const RoutineDetailScreen({super.key, required this.routineId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final async = ref.watch(_routineDetailProvider(routineId));

    return LifePageScaffold(
      topBar: LifeTopBar(leftLabel: l10n.routinesDetailTopBarTitle),
      child: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Text(
              l10n.miscLoadFailed(e),
              style: LifeType.body(
                context,
              ).copyWith(color: LifePalette.of(context).danger),
              textAlign: TextAlign.center,
            ),
          ),
        ),
        data: (bundle) {
          final r = bundle.routine;
          final logs = bundle.logs;
          final completedDates = logs
              .where((l) => l.completed)
              .map((l) => l.date)
              .toSet();
          // Bilinçli atlanan günler (L2.2) — completion kazanır.
          final skippedDates =
              logs
                  .where((l) => l.skipped && !l.completed)
                  .map((l) => l.date)
                  .toSet()
                ..removeAll(completedDates);
          final stats = _computeStats(
            completedDates,
            skippedDates: skippedDates,
            routine: r,
          );

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 40),
            children: [
              // Title block
              Text(r.name, style: LifeType.h1(context).copyWith(fontSize: 26)),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  _Pill(
                    label: _moduleLabel(context, r.moduleType),
                    icon: _moduleIcon(r.moduleType),
                    color: _moduleColor(context, r.moduleType),
                  ),
                  _Pill(
                    label: RoutineFrequency.label(
                      AppLocalizations.of(context)!,
                      r.frequency,
                    ),
                    icon: Icons.repeat,
                    color: LifePalette.of(context).inkSecondary,
                  ),
                  if (r.critical)
                    _Pill(
                      label: l10n.routinesPillCritical,
                      icon: Icons.priority_high,
                      color: LifePalette.of(context).accent,
                    ),
                  _Pill(
                    label: r.streakType == 'flexible'
                        ? l10n.routinesPillGentleStreak
                        : l10n.routinesPillStrictStreak,
                    icon: r.streakType == 'flexible'
                        ? Icons.spa
                        : Icons.local_fire_department,
                    color: LifePalette.of(context).inkSecondary,
                  ),
                  if (_reminderTimeOf(r) != null)
                    _Pill(
                      label: l10n.routinesEveryDayAt(_reminderTimeOf(r)!),
                      icon: Icons.alarm,
                      color: LifePalette.of(context).accent,
                    ),
                  if (_typeLabelOf(r, l10n) != null)
                    _Pill(
                      label: _typeLabelOf(r, l10n)!,
                      icon: _typeIconOf(r),
                      color: LifePalette.of(
                        context,
                      ).accent.withValues(alpha: 0.85),
                    ),
                ],
              ),

              // Identity statement (Atoms-inspired "why / who" — metadata.identityStatement)
              ..._identityBlock(context, r),

              // Template source attribution (when routine was created
              // from a preset template — pulled from metadata.templateSource)
              ..._templateSourceBlock(context, r),

              const SizedBox(height: LifeTokens.space6),

              // Streak — affedici görünüm (Claude Design): mevcut/en uzun seri +
              // freeze rozeti + (kırıldıysa) "yeniden başla" pozitif tonu.
              StreakStatusBar(
                current: stats.currentStreak,
                longest: stats.longestStreak,
                freezeActive: stats.freezeActive,
              ),

              // Alışkanlık gücü — binary seriyi yumuşatan dereceli skor
              // (v2 L2.1; yakın günler ağır basar, kaçırma sıfırlamaz).
              const SizedBox(height: LifeTokens.space4),
              _StrengthBar(strength: stats.strength),

              // Kilometre taşı rozetleri (7 / 30 / 100 gün).
              const SizedBox(height: LifeTokens.space4),
              MilestoneBadges(best: stats.longestStreak),

              const SizedBox(height: LifeTokens.space6),

              // Heatmap
              Text(
                l10n.routinesHeatmapSectionLabel,
                style: LifeType.sectionLabel(context),
              ),
              const SizedBox(height: LifeTokens.space2),
              RoutineHeatmap(
                completedDates: completedDates,
                skippedDates: skippedDates,
              ),

              const SizedBox(height: LifeTokens.space6),

              // Consistency trend — 7-day rolling completion rate (smooths the
              // fragile binary streak so one missed day doesn't erase progress)
              Text(
                l10n.routinesConsistencySectionLabel,
                style: LifeType.sectionLabel(context),
              ),
              const SizedBox(height: LifeTokens.space2),
              _ConsistencyChart(completedDates: completedDates),

              const SizedBox(height: LifeTokens.space6),

              // Recent per-day notes (RoutineLog.note — Slice 7)
              ..._recentNotesBlock(context, logs),

              // Edit button
              OutlinedButton.icon(
                onPressed: () async {
                  await context.push('/routines/${r.id}/edit');
                  // Refresh on return — edit may have changed fields
                  // ignore: unused_result
                  ref.refresh(_routineDetailProvider(routineId));
                },
                icon: Icon(
                  Icons.edit_outlined,
                  size: 18,
                  color: LifePalette.of(context).accent,
                ),
                label: Text(
                  l10n.routinesEditButton,
                  style: LifeType.body(context).copyWith(
                    color: LifePalette.of(context).accent,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  side: BorderSide(
                    color: LifePalette.of(
                      context,
                    ).accent.withValues(alpha: 0.6),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 10),

              // Complete today CTA. For non-Checkbox routines a sheet
              // captures the per-day value + optional note (faz 1.2.3);
              // Checkbox routines stay one-tap.
              ElevatedButton.icon(
                onPressed: () async {
                  double? value;
                  String? note;
                  if (_typeLabelOf(r, l10n) != null) {
                    final result = await showValueCheckInSheet(
                      context: context,
                      routine: r,
                    );
                    if (result == null) return; // cancelled
                    value = result.value;
                    note = result.note;
                  }
                  final completedAt = DateTime.now();
                  await ref
                      .read(routineRepositoryProvider)
                      .markCompleted(
                        r.id,
                        completedAt,
                        value: value,
                        note: note,
                      );
                  // Beyin köprüsü: elle giriş beyni de besler → içgörü/öneri.
                  await ref
                      .read(routineBrainSyncProvider)
                      .ingestCompletion(
                        routineId: r.id,
                        date: completedAt,
                        value: value,
                        note: note,
                      );
                  // ignore: unused_result
                  ref.refresh(_routineDetailProvider(routineId));
                  // ignore: unused_result
                  ref.refresh(activeRoutinesProvider);
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      behavior: SnackBarBehavior.floating,
                      content: Text(l10n.routinesCompletedSnack(r.name)),
                      duration: const Duration(milliseconds: 1400),
                    ),
                  );
                },
                icon: const Icon(Icons.check_circle, size: 20),
                label: Text(
                  l10n.routinesCompleteTodayButton,
                  style: LifeType.body(context).copyWith(
                    color: LifePalette.of(context).bgPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: LifePalette.of(context).accent,
                  foregroundColor: LifePalette.of(context).bgPrimary,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  elevation: 0,
                ),
              ),

              const SizedBox(height: 12),
              TextButton.icon(
                onPressed: () async {
                  final confirmed = await showDialog<bool>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: Text(l10n.routinesDeleteConfirmTitle),
                      content: Text(l10n.routinesDeleteConfirm(r.name)),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(ctx, false),
                          child: Text(l10n.routinesDeleteCancel),
                        ),
                        FilledButton(
                          onPressed: () => Navigator.pop(ctx, true),
                          style: FilledButton.styleFrom(
                            backgroundColor: LifePalette.of(context).danger,
                          ),
                          child: Text(l10n.routinesDeleteConfirmButton),
                        ),
                      ],
                    ),
                  );
                  if (confirmed != true) return;
                  await ref.read(routineRepositoryProvider).softDelete(r.id);
                  await ref
                      .read(routineNotificationServiceProvider)
                      .cancel(r.id);
                  // ignore: unused_result
                  ref.refresh(activeRoutinesProvider);
                  if (!context.mounted) return;
                  context.pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      behavior: SnackBarBehavior.floating,
                      content: Text(l10n.routinesDeletedSnack(r.name)),
                    ),
                  );
                },
                icon: Icon(
                  Icons.delete_outline,
                  size: 18,
                  color: LifePalette.of(context).danger.withValues(alpha: 0.85),
                ),
                label: Text(
                  l10n.routinesDeleteRoutineButton,
                  style: LifeType.body(context).copyWith(
                    color: LifePalette.of(
                      context,
                    ).danger.withValues(alpha: 0.85),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  /// v2 L2.1: yerel walk-back hesabı (3. paralel streak motoru) söküldü —
  /// TEK doğruluk kaynağı `RoutineComputeService.computeRoutineStreak`
  /// (programlı-gün ekseni + grace motoru; Today kartıyla artık aynı sayı).
  _Stats _computeStats(
    Set<String> completedDates, {
    Set<String> skippedDates = const {},
    required Routine routine,
  }) {
    if (completedDates.isEmpty) {
      return const _Stats(
        currentStreak: 0,
        longestStreak: 0,
        last30Count: 0,
        strength: 0,
      );
    }
    final today = DateTime.now();
    const svc = RoutineComputeService();
    final streak = svc.computeRoutineStreak(
      logs: [
        for (final k in completedDates) {'date': k, 'completed': true},
        for (final k in skippedDates)
          {'date': k, 'completed': false, 'skipped': true},
      ],
      streakType: routine.streakType,
      frequencyType: routine.frequencyType,
      specificDaysJson: routine.specificDays,
    );

    final thirty = today.subtract(const Duration(days: 30));
    final last30 = completedDates
        .map(DateTime.parse)
        .where((d) => d.isAfter(thirty))
        .length;

    return _Stats(
      currentStreak: streak.current,
      longestStreak: streak.longest,
      last30Count: last30,
      freezeActive: streak.freezeActive,
      strength: computeHabitStrength(
        completedDayKeys: completedDates,
        skippedDayKeys: skippedDates,
        today: today,
        frequencyType: routine.frequencyType,
        specificDaysJson: routine.specificDays,
      ),
    );
  }

  // ── Local helpers ──────────────────────────────────────────────────

  static String? _reminderTimeOf(Routine r) {
    try {
      final decoded = jsonDecode(r.metadataJson);
      if (decoded is Map<String, dynamic>) {
        final t = decoded['reminderTime'];
        if (t is String && t.isNotEmpty) return t;
      }
    } catch (_) {}
    return null;
  }

  /// Human-readable label of the routine's tracker type. Returns null for
  /// `checkbox` (the default — no extra pill needed).
  static String? _typeLabelOf(Routine r, AppLocalizations l10n) {
    try {
      final decoded = jsonDecode(r.metadataJson);
      if (decoded is Map<String, dynamic>) {
        final t = decoded['type'];
        if (t is Map<String, dynamic>) {
          final kind = t['kind'] as String?;
          final target = t['target'];
          final unit = t['unit'] as String?;
          if (kind == 'quantity' && target != null) {
            return '$target ${unit ?? ''}'.trim();
          }
          if (kind == 'duration' && target != null) {
            return l10n.unitMinutesShort('$target');
          }
          if (kind == 'targetByDate' && target != null) {
            final deadline = DateTime.tryParse(t['deadline'] as String? ?? '');
            if (deadline != null) {
              final daysLeft = deadline.difference(DateTime.now()).inDays;
              return '$target ${unit ?? ''} · ${l10n.unitDaysShort('$daysLeft')}'
                  .trim();
            }
            return '$target ${unit ?? ''}'.trim();
          }
          if (kind == 'avoid') return l10n.routineTypeAvoidLabel;
        }
      }
    } catch (_) {}
    return null;
  }

  static IconData _typeIconOf(Routine r) {
    try {
      final decoded = jsonDecode(r.metadataJson);
      if (decoded is Map<String, dynamic>) {
        final t = decoded['type'];
        if (t is Map<String, dynamic>) {
          final kind = t['kind'] as String?;
          if (kind == 'quantity') return Icons.numbers;
          if (kind == 'duration') return Icons.timer_outlined;
          if (kind == 'targetByDate') return Icons.event;
          if (kind == 'avoid') return Icons.do_not_disturb_on_outlined;
        }
      }
    } catch (_) {}
    return Icons.check_box_outlined;
  }

  /// Render a small attribution block when this routine was created
  /// from a preset template — shows the framework + author + rationale
  /// in a muted card. Returns an empty list when no source data.
  List<Widget> _templateSourceBlock(BuildContext context, Routine r) {
    Map<String, dynamic>? src;
    try {
      final decoded = jsonDecode(r.metadataJson);
      if (decoded is Map<String, dynamic>) {
        final s = decoded['templateSource'];
        if (s is Map<String, dynamic>) src = s;
      }
    } catch (_) {}
    if (src == null) return const [];

    final framework = src['framework'] as String?;
    final author = src['author'] as String?;
    final rationale = src['templateRationale'] as String?;
    if (framework == null && author == null && rationale == null) {
      return const [];
    }

    final tagParts = <String>[?framework, ?author];

    return [
      const SizedBox(height: LifeTokens.space4),
      Container(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        decoration: BoxDecoration(
          color: LifePalette.of(context).accentSoft.withValues(alpha: 0.30),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.menu_book_outlined,
                  size: 14,
                  color: LifePalette.of(
                    context,
                  ).inkSecondary.withValues(alpha: 0.9),
                ),
                const SizedBox(width: 6),
                Text(
                  AppLocalizations.of(context)!.routinesTemplateSourceLabel,
                  style: LifeType.caption(context).copyWith(
                    fontSize: 10,
                    letterSpacing: 0.8,
                    fontWeight: FontWeight.w700,
                    color: LifePalette.of(context).inkSecondary,
                  ),
                ),
              ],
            ),
            if (tagParts.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                tagParts.join(' · '),
                style: LifeType.body(
                  context,
                ).copyWith(fontSize: 14, fontWeight: FontWeight.w600),
              ),
            ],
            if (rationale != null && rationale.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                rationale,
                style: LifeType.caption(context).copyWith(
                  fontStyle: FontStyle.italic,
                  color: LifePalette.of(context).inkSecondary,
                ),
              ),
            ],
          ],
        ),
      ),
    ];
  }

  /// Identity statement block — the user's "I want to become X" framing
  /// captured at creation (metadata.identityStatement). Empty list if none.
  List<Widget> _identityBlock(BuildContext context, Routine r) {
    String? identity;
    try {
      final decoded = jsonDecode(r.metadataJson);
      if (decoded is Map<String, dynamic>) {
        final v = decoded['identityStatement'];
        if (v is String && v.trim().isNotEmpty) identity = v.trim();
      }
    } catch (_) {}
    if (identity == null) return const [];

    return [
      const SizedBox(height: LifeTokens.space4),
      Container(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        decoration: BoxDecoration(
          color: LifePalette.of(context).accent.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: LifePalette.of(context).accent.withValues(alpha: 0.25),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.self_improvement_outlined,
                  size: 14,
                  color: LifePalette.of(context).accent,
                ),
                const SizedBox(width: 6),
                Text(
                  AppLocalizations.of(context)!.routinesIdentityLabel,
                  style: LifeType.caption(context).copyWith(
                    fontSize: 10,
                    letterSpacing: 0.8,
                    fontWeight: FontWeight.w700,
                    color: LifePalette.of(context).accent,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              identity,
              style: LifeType.body(context).copyWith(
                fontSize: 14,
                fontStyle: FontStyle.italic,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    ];
  }

  /// Recent per-day notes (the optional free-text recorded with a completion
  /// via the value check-in sheet). Surfaces the latest 5; empty list if none.
  List<Widget> _recentNotesBlock(BuildContext context, List<RoutineLog> logs) {
    final withNotes =
        logs.where((l) => (l.note ?? '').trim().isNotEmpty).toList()
          ..sort((a, b) => b.date.compareTo(a.date));
    if (withNotes.isEmpty) return const [];
    final recent = withNotes.take(5);
    return [
      Text(
        AppLocalizations.of(context)!.routinesNotesLabel,
        style: LifeType.sectionLabel(context),
      ),
      const SizedBox(height: LifeTokens.space2),
      for (final l in recent)
        Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
          decoration: BoxDecoration(
            color: LifePalette.of(context).bgInset,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: LifePalette.of(context).line),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.event_note_outlined,
                    size: 12,
                    color: LifePalette.of(context).inkTertiary,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    _formatNoteDate(l.date),
                    style: LifeType.caption(context).copyWith(
                      fontSize: 11,
                      color: LifePalette.of(context).inkTertiary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (l.value != null) ...[
                    const Spacer(),
                    Text(
                      _trimNum(l.value!),
                      style: LifeType.numCaption(
                        context,
                      ).copyWith(color: LifePalette.of(context).accent),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 4),
              Text(
                l.note!.trim(),
                style: LifeType.body(
                  context,
                ).copyWith(fontSize: 13, height: 1.4),
              ),
            ],
          ),
        ),
      const SizedBox(height: LifeTokens.space6),
    ];
  }

  /// 'YYYY-MM-DD' -> 'DD.MM' for compact note timestamps.
  static String _formatNoteDate(String iso) {
    final parts = iso.split('-');
    if (parts.length == 3) return '${parts[2]}.${parts[1]}';
    return iso;
  }

  static String _trimNum(double v) =>
      v == v.roundToDouble() ? v.toInt().toString() : v.toString();

  static Color _moduleColor(BuildContext context, String m) {
    switch (m) {
      case 'health':
        return LifePalette.of(context).isDark
            ? LifePalette.of(context).domainHealth
            : const Color(0xFFB85C5C);
      case 'education':
        return LifePalette.of(context).isDark
            ? LifePalette.of(context).domainEducation
            : const Color(0xFF5C7AB8);
      case 'finance':
        return LifePalette.of(context).isDark
            ? LifePalette.of(context).domainFinance
            : const Color(0xFF6B8E5A);
      case 'life':
      default:
        return LifePalette.of(context).accent;
    }
  }

  static IconData _moduleIcon(String m) {
    switch (m) {
      case 'health':
        return Icons.favorite_outline;
      case 'education':
        return Icons.menu_book_outlined;
      case 'finance':
        return Icons.savings_outlined;
      case 'life':
      default:
        return Icons.spa_outlined;
    }
  }

  /// v2 L-031(c) — sabit Türkçe etiketler yerine çeviri (aynı dosyada
  /// zaten doğru l10n örneği vardı).
  static String _moduleLabel(BuildContext context, String m) => switch (m) {
    'health' => AppLocalizations.of(context)!.lifeModuleHealth,
    'education' => AppLocalizations.of(context)!.lifeModuleEducation,
    'finance' => AppLocalizations.of(context)!.lifeModuleFinance,
    'life' => AppLocalizations.of(context)!.lifeModuleLife,
    _ => m,
  };
}

/// Dereceli alışkanlık gücü çubuğu (v2 L2.1) — Loop habit-strength deseni.
/// Şeffaflık: değer + kuralın tek-cümle açıklaması birlikte gösterilir.
class _StrengthBar extends StatelessWidget {
  const _StrengthBar({required this.strength});
  final double strength;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final pct = strength.round();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                l10n.routinesStrengthLabel,
                style: LifeType.sectionLabel(context),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              l10n.weeklyValuePercent(pct),
              style: LifeType.numCaption(context),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(3),
          child: Container(
            height: 6,
            color: LifePalette.of(context).bgInset,
            alignment: Alignment.centerLeft,
            child: FractionallySizedBox(
              widthFactor: (strength / 100).clamp(0.0, 1.0),
              child: Container(color: LifePalette.of(context).accent),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          l10n.routinesStrengthHint,
          style: LifeType.caption(
            context,
          ).copyWith(fontSize: 11, color: LifePalette.of(context).inkTertiary),
        ),
      ],
    );
  }
}

class _Stats {
  final int currentStreak;
  final int longestStreak;
  final int last30Count;

  /// True when the current (kind) streak is being held together by the one
  /// allowed "freeze"/grace day — i.e. a recent miss was bridged. Drives the
  /// recovery copy. Does not change the streak count itself.
  final bool freezeActive;

  /// Dereceli alışkanlık gücü 0-100 (recency-ağırlıklı; sıfırlanmaz).
  final double strength;
  const _Stats({
    required this.currentStreak,
    required this.longestStreak,
    required this.last30Count,
    this.freezeActive = false,
    this.strength = 0,
  });
}

/// Recovery copy for the kind ("Nazik") streak's one grace day — makes the
/// otherwise-invisible 2-Day Rule visible and motivational. Echoes the
/// 7-day rolling completion-rate trend over the last 12 weeks. Smooths the
/// fragile binary streak into a line so a single missed day doesn't visually
/// erase progress — a documented retention lever vs. raw streak graphs.
class _ConsistencyChart extends StatelessWidget {
  final Set<String> completedDates;
  const _ConsistencyChart({required this.completedDates});

  static const _days = 84; // 12 weeks — matches the heatmap window
  static const _window = 7;

  List<FlSpot> _series() {
    final today = DateTime.now();
    String key(DateTime d) =>
        '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
    final spots = <FlSpot>[];
    for (int i = 0; i < _days; i++) {
      // i=0 is the oldest day in the window; i=_days-1 is today.
      final day = today.subtract(Duration(days: _days - 1 - i));
      var hits = 0;
      for (int w = 0; w < _window; w++) {
        if (completedDates.contains(key(day.subtract(Duration(days: w))))) {
          hits++;
        }
      }
      spots.add(FlSpot(i.toDouble(), hits / _window * 100));
    }
    return spots;
  }

  @override
  Widget build(BuildContext context) {
    final spots = _series();
    if (!spots.any((s) => s.y > 0)) {
      return Text(
        AppLocalizations.of(context)!.routinesConsistencyChartEmpty,
        style: LifeType.caption(context),
      );
    }
    // Keep the inherited text size while reserving enough space for every tick.
    final titleStyle = DefaultTextStyle.of(context).style;
    final textScaler = MediaQuery.textScalerOf(context);
    final textDirection = Directionality.of(context);
    final locale = Localizations.localeOf(context);
    const titleSpace = 8.0;
    var titleWidth = 28.0 - titleSpace;
    var titleHeight = 0.0;
    for (final label in const ['0', '50', '100']) {
      final painter = TextPainter(
        text: TextSpan(text: label, style: titleStyle),
        textScaler: textScaler,
        textDirection: textDirection,
        locale: locale,
        maxLines: 1,
      )..layout();
      if (painter.width > titleWidth) titleWidth = painter.width;
      if (painter.height > titleHeight) titleHeight = painter.height;
      painter.dispose();
    }
    return SizedBox(
      height: 140,
      child: LineChart(
        LineChartData(
          gridData: const FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: 25,
          ),
          titlesData: FlTitlesData(
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            bottomTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: titleWidth.ceilToDouble() + titleSpace,
                interval: 50,
                getTitlesWidget: (_, meta) => SideTitleWidget(
                  // fl_chart caches title size; refresh it when text resizes.
                  key: ValueKey((meta.formattedValue, titleHeight)),
                  meta: meta,
                  space: titleSpace,
                  fitInside: SideTitleFitInsideData.fromTitleMeta(
                    meta,
                    distanceFromEdge: 0,
                  ),
                  child: Text(
                    meta.formattedValue,
                    style: titleStyle,
                    textScaler: textScaler,
                    textDirection: textDirection,
                    locale: locale,
                    maxLines: 1,
                    softWrap: false,
                  ),
                ),
              ),
            ),
          ),
          borderData: FlBorderData(show: false),
          minX: 0,
          maxX: (_days - 1).toDouble(),
          minY: 0,
          maxY: 100,
          lineBarsData: [
            LineChartBarData(
              spots: spots,
              isCurved: true,
              color: LifePalette.of(context).accent,
              barWidth: 2.5,
              isStrokeCapRound: true,
              dotData: const FlDotData(show: false),
              belowBarData: BarAreaData(
                show: true,
                color: LifePalette.of(context).accent.withValues(alpha: 0.12),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  const _Pill({required this.label, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          Flexible(
            fit: FlexFit.loose,
            child: Text(
              label,
              style: LifeType.caption(context).copyWith(
                color: color,
                fontWeight: FontWeight.w600,
                fontSize: 11,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
