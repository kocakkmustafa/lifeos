import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/application/providers/app_day_provider.dart';
import 'package:lifeos/core/error/app_failure_from.dart';
import 'package:lifeos/core/services/routine_repository.dart';
import 'package:lifeos/core/services/streak_preferences.dart';
import 'package:lifeos/domain/compute/habit_strength.dart';
import 'package:lifeos/domain/compute/routine_compute_service.dart';
import 'package:lifeos/domain/models/cross_module/routine.dart';
import 'package:lifeos/domain/models/cross_module/routine_log.dart';
import 'package:lifeos/features/brain/routine_brain_sync.dart';
import 'package:lifeos/features/routines/domain/routine_frequency_label.dart';
import 'package:lifeos/features/routines/routines_list_screen.dart';
import 'package:lifeos/features/routines/widgets/routine_heatmap.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/life_strings.dart';
import 'package:lifeos/shared/design/life_strings_rutin.dart';
import 'package:lifeos/shared/design/tokens.dart';
import 'package:lifeos/shared/widgets/failure_detail.dart';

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

String _dayKey(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

/// Son [weeks] haftanın (Pzt–Paz, sonuncusu içinde bulunulan hafta) tamamlanan
/// gün sayıları, en eskiden en yeniye. Saf hesap; çökmesiz.
List<int> weeklyCompletionCounts(
  Set<String> completedDates, {
  DateTime? now,
  int weeks = 12,
}) {
  final today = now ?? DateTime.now();
  final endSunday = today.add(Duration(days: 7 - today.weekday));
  return [
    for (var w = 0; w < weeks; w++)
      () {
        final weekEnd = endSunday.subtract(Duration(days: 7 * (weeks - 1 - w)));
        var n = 0;
        for (var d = 0; d < 7; d++) {
          final date = weekEnd.subtract(Duration(days: d));
          if (date.isAfter(today)) continue;
          if (completedDates.contains(_dayKey(date))) n++;
        }
        return n;
      }(),
  ];
}

/// `/routines/:id` — Rutin ayrıntısı (tuval Egitim5). Salt okur: düzenleme ve
/// silme ekranda yoktur. Kalan eylem: bugünü "tamam" işaretleme (yürütme
/// eylemi; kayıt ve beyin köprüsü eskisi gibi).
class RoutineDetailScreen extends ConsumerWidget {
  final String routineId;

  const RoutineDetailScreen({super.key, required this.routineId});

  Future<void> _complete(BuildContext context, WidgetRef ref, Routine r) async {
    final l10n = AppLocalizations.of(context)!;
    final brainSync = ref.read(routineBrainSyncProvider);
    final completedAt = DateTime.now();
    await ref.read(routineRepositoryProvider).markCompleted(r.id, completedAt);
    // Beyin köprüsü: tamamlama beyni besler → içgörü/öneri.
    await brainSync.ingestCompletion(routineId: r.id, date: completedAt);
    ref.invalidate(_routineDetailProvider(routineId));
    ref.invalidate(activeRoutinesProvider);
    ref.invalidate(routineListItemsProvider);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        content: Text(l10n.routinesCompletedSnack(r.name)),
        duration: const Duration(milliseconds: 1400),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final s = LifeStrings.of(context);
    ref.watch(appDayProvider); // done today, streak and week count anew
    final async = ref.watch(_routineDetailProvider(routineId));
    final showStreak =
        ref.watch(streakPreferencesProvider).value?.enabled ?? false;

    return LifeScreenScaffold(
      title: s.routineScreenTitle,
      showBack: true,
      child: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(32),
            child: FailureDetailBlock(
              failure: appFailureFrom(e, st),
              style: LifeType.body(
                context,
              ).copyWith(color: LifePalette.of(context).danger),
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
            isPaused: ref
                .watch(streakPreferencesProvider)
                .value
                ?.pausedPredicate(),
          );
          final doneToday = completedDates.contains(_dayKey(DateTime.now()));
          final weekly = weeklyCompletionCounts(completedDates);
          final reminder = _reminderTimeOf(r);
          final type = _typeLabelOf(r, l10n);
          final identity = _metaString(r, 'identityStatement');
          final template = _templateSourceText(r);

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
            children: [
              // D5 (LIFE-130): seri sayısı, en iyi seri ve esneklik notu yalnız
              // tercih açıkken görünür; kapalıyken güç ve son 30 gün gösterilir.
              if (showStreak)
                LifeHeroCard(
                  label: r.name,
                  value: '${stats.currentStreak}',
                  caption: stats.freezeActive
                      ? '${s.routineStreakCaption} · ${s.routineFreezeNote}'
                      : s.routineStreakCaption,
                  stats: [
                    LifeHeroStat(
                      s.routineLongest,
                      s.routineDaysShort(stats.longestStreak),
                    ),
                    LifeHeroStat(
                      s.routineStrength,
                      s.rutinPctOf100(stats.strength),
                    ),
                    LifeHeroStat(
                      s.routineLast30,
                      s.routineDaysShort(stats.last30Count),
                    ),
                  ],
                )
              else
                LifeHeroCard(
                  label: r.name,
                  value: s.rutinPctOf100(stats.strength),
                  caption: s.routineStrength,
                  stats: [
                    LifeHeroStat(
                      s.routineLast30,
                      s.routineDaysShort(stats.last30Count),
                    ),
                  ],
                ),
              const SizedBox(height: 16),
              LifeCard(
                title: s.routineTodayTitle,
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        doneToday ? s.routineDoneToday : s.routineWaitingToday,
                        style: LifeType.body(context).copyWith(
                          fontWeight: FontWeight.w600,
                          color: doneToday
                              ? LifePalette.of(context).accentText
                              : null,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Flexible(
                      child: FilledButton(
                        onPressed: doneToday
                            ? null
                            : () => _complete(context, ref, r),
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(
                            kLifeTouchTarget,
                            kLifeTouchTarget,
                          ),
                          backgroundColor: LifePalette.of(context).accent,
                          foregroundColor: LifePalette.of(context).onAccent,
                        ),
                        child: Text(
                          doneToday ? s.routineMarkedDone : s.routineMarkDone,
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              LifeCard(
                title: s.routineDetailsTitle,
                child: Column(
                  children: [
                    _KvRow(s.routineKvArea, _moduleLabel(l10n, r.moduleType)),
                    _KvRow(
                      s.routineKvFrequency,
                      RoutineFrequency.label(l10n, r.frequency),
                    ),
                    if (showStreak)
                      _KvRow(
                        s.routineKvStreakType,
                        r.streakType == 'flexible'
                            ? l10n.routinesPillGentleStreak
                            : l10n.routinesPillStrictStreak,
                      ),
                    if (r.critical) _KvRow(s.routineKvCritical, s.routineYes),
                    if (reminder != null) _KvRow(s.routineKvReminder, reminder),
                    if (type != null) _KvRow(s.routineKvTracking, type),
                    if (identity != null) _KvRow(s.routineKvIdentity, identity),
                    if (template != null)
                      _KvRow(s.routineKvTemplate, template, divider: false),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              LifeCard(
                title: s.heatmapTitle,
                child: RoutineHeatmap(
                  completedDates: completedDates,
                  skippedDates: skippedDates,
                ),
              ),
              const SizedBox(height: 16),
              LifeCard(
                title: s.weeklyTitle,
                child: _WeeklyChart(counts: weekly),
              ),
              ..._recentNotesBlock(context, s, logs),
              const SizedBox(height: 16),
              LifeChatLink(label: s.chatAsk),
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
    bool Function(DateTime day)? isPaused,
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
      isPaused: isPaused,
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

  /// Üst düzey meta alanını (string) okur; yoksa null.
  static String? _metaString(Routine r, String key) {
    try {
      final decoded = jsonDecode(r.metadataJson);
      if (decoded is Map<String, dynamic>) {
        final v = decoded[key];
        if (v is String && v.trim().isNotEmpty) return v.trim();
      }
    } catch (_) {}
    return null;
  }

  /// Şablondan gelen rutinde kaynak: "çerçeve · yazar"; yoksa null.
  static String? _templateSourceText(Routine r) {
    try {
      final decoded = jsonDecode(r.metadataJson);
      if (decoded is Map<String, dynamic>) {
        final src = decoded['templateSource'];
        if (src is Map<String, dynamic>) {
          final parts = <String>[
            if ((src['framework'] as String?)?.isNotEmpty ?? false)
              src['framework'] as String,
            if ((src['author'] as String?)?.isNotEmpty ?? false)
              src['author'] as String,
          ];
          if (parts.isNotEmpty) return parts.join(' · ');
        }
      }
    } catch (_) {}
    return null;
  }

  /// Son 5 gün notu (salt okur; not girişi ekranda yoktur). Yoksa boş.
  List<Widget> _recentNotesBlock(
    BuildContext context,
    LifeStrings s,
    List<RoutineLog> logs,
  ) {
    final withNotes =
        logs.where((l) => (l.note ?? '').trim().isNotEmpty).toList()
          ..sort((a, b) => b.date.compareTo(a.date));
    if (withNotes.isEmpty) return const [];
    return [
      const SizedBox(height: 16),
      LifeCard(
        title: s.routineNotesTitle,
        child: Column(
          children: [
            for (final l in withNotes.take(5))
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: SizedBox(
                  width: double.infinity,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l.value != null
                            ? '${_formatNoteDate(l.date)} · ${_trimNum(l.value!)}'
                            : _formatNoteDate(l.date),
                        style: LifeType.caption(context),
                      ),
                      Text(l.note!.trim(), style: LifeType.body(context)),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    ];
  }

  /// 'YYYY-MM-DD' -> 'DD.MM'.
  static String _formatNoteDate(String iso) {
    final parts = iso.split('-');
    if (parts.length == 3) return '${parts[2]}.${parts[1]}';
    return iso;
  }

  static String _trimNum(double v) {
    if (!v.isFinite) return '—';
    return v == v.roundToDouble() ? v.toInt().toString() : v.toString();
  }

  static String _moduleLabel(AppLocalizations l10n, String m) => switch (m) {
    'health' => l10n.lifeModuleHealth,
    'education' => l10n.lifeModuleEducation,
    'finance' => l10n.lifeModuleFinance,
    'life' => l10n.lifeModuleLife,
    _ => m,
  };
}

/// Etiket + değer: dar ekranda / büyük yazıda alt alta sarar, taşmaz.
class _KvRow extends StatelessWidget {
  final String label;
  final String value;
  final bool divider;
  const _KvRow(this.label, this.value, {this.divider = true});

  @override
  Widget build(BuildContext context) {
    final p = LifePalette.of(context);
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(minHeight: LifeRow.minHeight),
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        border: divider ? Border(bottom: BorderSide(color: p.line)) : null,
      ),
      alignment: Alignment.centerLeft,
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 12,
        runSpacing: 2,
        children: [
          Text(label, style: LifeType.caption(context)),
          Text(
            value,
            style: LifeType.body(context).copyWith(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

/// Son 12 haftanın haftalık tamamlanan gün sayıları (sütun grafik + metin).
class _WeeklyChart extends StatelessWidget {
  final List<int> counts;
  const _WeeklyChart({required this.counts});

  @override
  Widget build(BuildContext context) {
    final s = LifeStrings.of(context);
    final total = counts.fold<int>(0, (a, b) => a + b);
    if (total == 0) {
      return Text(s.weeklyEmpty, style: LifeType.caption(context));
    }
    final best = counts.reduce((a, b) => a > b ? a : b);
    // Sütun altı etiketi o haftanın gün sayısıdır; her 3 sütunda bir ve
    // sonuncuda yazılır (büyük yazıda sıkışmayı önler). Tam değerler özet
    // cümlesinde ve ekran okuyucu açıklamasında vardır.
    final labels = [
      for (var i = 0; i < counts.length; i++)
        (i % 3 == 0 || i == counts.length - 1) ? '${counts[i]}' : '',
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LifeColumnChart(
          values: [for (final c in counts) c.toDouble()],
          labels: labels,
          target: null,
          semanticLabel: s.weeklyChartLabel(counts.join(', ')),
        ),
        const SizedBox(height: 8),
        Text(s.weeklySummary(total, best), style: LifeType.caption(context)),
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
