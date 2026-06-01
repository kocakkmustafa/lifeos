import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/core/services/routine_notification_service.dart';
import 'package:lifeos/core/services/routine_repository.dart';
import 'package:lifeos/domain/models/cross_module/routine.dart';
import 'package:lifeos/domain/models/cross_module/routine_log.dart';
import 'package:lifeos/features/routines/routines_list_screen.dart';
import 'package:lifeos/features/routines/widgets/routine_heatmap.dart';
import 'package:lifeos/features/routines/widgets/value_checkin_sheet.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/features/brain/routine_brain_sync.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// Loads a single routine + its log history for the detail screen.
final _routineDetailProvider = FutureProvider.autoDispose
    .family<({Routine routine, List<RoutineLog> logs}), String>(
  (ref, id) async {
    final repo = ref.watch(routineRepositoryProvider);
    final routine = await repo.byId(id);
    if (routine == null) {
      throw StateError('Routine not found: $id');
    }
    final logs = await repo.logsForRoutine(id, days: 365);
    return (routine: routine, logs: logs);
  },
);

/// `/routines/:id` — detail screen for a single routine.
///
/// Shows the routine name + meta, the current streak (kind or strict),
/// a 12-week completion heatmap, and a "Bugün tamamla" CTA.
class RoutineDetailScreen extends ConsumerWidget {
  final String routineId;

  const RoutineDetailScreen({super.key, required this.routineId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(_routineDetailProvider(routineId));

    return LifePageScaffold(
      topBar: const LifeTopBar(leftLabel: 'Rutin'),
      child: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Text('Yüklenemedi: $e',
                style: LifeType.body(context)
                    .copyWith(color: LifeTokens.danger),
                textAlign: TextAlign.center),
          ),
        ),
        data: (bundle) {
          final r = bundle.routine;
          final logs = bundle.logs;
          final completedDates = logs
              .where((l) => l.completed)
              .map((l) => l.date)
              .toSet();
          final stats = _computeStats(completedDates,
              kindStreak: r.streakType == 'flexible');

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 40),
            children: [
              // Title block
              Text(r.name,
                  style: LifeType.h1(context).copyWith(fontSize: 26)),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  _Pill(
                      label: _moduleLabel(r.moduleType),
                      icon: _moduleIcon(r.moduleType),
                      color: _moduleColor(r.moduleType)),
                  _Pill(
                      label: r.frequency,
                      icon: Icons.repeat,
                      color: LifeTokens.inkSecondary),
                  if (r.critical)
                    _Pill(
                        label: 'Kritik',
                        icon: Icons.priority_high,
                        color: LifeTokens.accent),
                  _Pill(
                      label:
                          r.streakType == 'flexible' ? 'Nazik streak' : 'Sıkı streak',
                      icon: r.streakType == 'flexible'
                          ? Icons.spa
                          : Icons.local_fire_department,
                      color: LifeTokens.inkSecondary),
                  if (_reminderTimeOf(r) != null)
                    _Pill(
                        label: 'Her gün ${_reminderTimeOf(r)}',
                        icon: Icons.alarm,
                        color: LifeTokens.accent),
                  if (_typeLabelOf(r) != null)
                    _Pill(
                        label: _typeLabelOf(r)!,
                        icon: _typeIconOf(r),
                        color: LifeTokens.accent.withValues(alpha: 0.85)),
                ],
              ),

              // Identity statement (Atoms-inspired "why / who" — metadata.identityStatement)
              ..._identityBlock(context, r),

              // Template source attribution (when routine was created
              // from a preset template — pulled from metadata.templateSource)
              ..._templateSourceBlock(context, r),

              const SizedBox(height: LifeTokens.space6),

              // Streak stats
              Row(children: [
                _StatBlock(
                    label: _isAvoid(r) ? 'Temiz seri' : 'Mevcut seri',
                    value: '${stats.currentStreak} gün'),
                const SizedBox(width: 12),
                _StatBlock(
                    label: 'En uzun seri',
                    value: '${stats.longestStreak} gün'),
                const SizedBox(width: 12),
                _StatBlock(
                    label: 'Son 30 gün',
                    value: '${stats.last30Count} tamamlama'),
              ]),

              // Kind-streak grace / recovery copy (2-Day Rule — Lally 2010)
              if (r.streakType == 'flexible' && stats.currentStreak > 0) ...[
                const SizedBox(height: 12),
                _GraceNote(
                    freezeActive: stats.freezeActive, isAvoid: _isAvoid(r)),
              ],

              // Milestone badges — 7 / 30 / 100-day achievements (best streak)
              const SizedBox(height: LifeTokens.space4),
              _MilestoneBadges(longestStreak: stats.longestStreak),

              const SizedBox(height: LifeTokens.space6),

              // Heatmap
              Text('SON 12 HAFTA',
                  style: LifeType.sectionLabel(context)),
              const SizedBox(height: LifeTokens.space2),
              RoutineHeatmap(completedDates: completedDates),

              const SizedBox(height: LifeTokens.space6),

              // Consistency trend — 7-day rolling completion rate (smooths the
              // fragile binary streak so one missed day doesn't erase progress)
              Text('TUTARLILIK · 7 GÜNLÜK ORTALAMA',
                  style: LifeType.sectionLabel(context)),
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
                icon: Icon(Icons.edit_outlined,
                    size: 18, color: LifeTokens.accent),
                label: Text('Düzenle',
                    style: LifeType.body(context).copyWith(
                        color: LifeTokens.accent,
                        fontWeight: FontWeight.w600)),
                style: OutlinedButton.styleFrom(
                  side: BorderSide(
                      color: LifeTokens.accent.withValues(alpha: 0.6)),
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
                  if (_typeLabelOf(r) != null) {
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
                      .markCompleted(r.id, completedAt,
                          value: value, note: note);
                  // Beyin köprüsü: elle giriş beyni de besler → içgörü/öneri.
                  await ref.read(routineBrainSyncProvider).ingestCompletion(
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
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                    behavior: SnackBarBehavior.floating,
                    content: Text('✓ "${r.name}" bugün tamamlandı'),
                    duration: const Duration(milliseconds: 1400),
                  ));
                },
                icon: const Icon(Icons.check_circle, size: 20),
                label: Text('Bugün tamamla',
                    style: LifeType.body(context).copyWith(
                      color: LifeTokens.bgPrimary,
                      fontWeight: FontWeight.w600,
                    )),
                style: ElevatedButton.styleFrom(
                  backgroundColor: LifeTokens.accent,
                  foregroundColor: LifeTokens.bgPrimary,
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
                      title: const Text('Rutini sil?'),
                      content: Text(
                          '"${r.name}" silinecek. Bu işlem geri alınabilir değil.'),
                      actions: [
                        TextButton(
                            onPressed: () => Navigator.pop(ctx, false),
                            child: const Text('Vazgeç')),
                        FilledButton(
                          onPressed: () => Navigator.pop(ctx, true),
                          style: FilledButton.styleFrom(
                              backgroundColor: LifeTokens.danger),
                          child: const Text('Sil'),
                        ),
                      ],
                    ),
                  );
                  if (confirmed != true) return;
                  await ref
                      .read(routineRepositoryProvider)
                      .softDelete(r.id);
                  await ref
                      .read(routineNotificationServiceProvider)
                      .cancel(r.id);
                  // ignore: unused_result
                  ref.refresh(activeRoutinesProvider);
                  if (!context.mounted) return;
                  context.pop();
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                    behavior: SnackBarBehavior.floating,
                    content: Text('"${r.name}" silindi'),
                  ));
                },
                icon: Icon(Icons.delete_outline,
                    size: 18,
                    color: LifeTokens.danger.withValues(alpha: 0.85)),
                label: Text('Rutini sil',
                    style: LifeType.body(context).copyWith(
                        color: LifeTokens.danger.withValues(alpha: 0.85))),
              ),
            ],
          );
        },
      ),
    );
  }

  _Stats _computeStats(Set<String> completedDates,
      {required bool kindStreak}) {
    if (completedDates.isEmpty) {
      return const _Stats(currentStreak: 0, longestStreak: 0, last30Count: 0);
    }
    final today = DateTime.now();
    final dates = completedDates.map(DateTime.parse).toList()..sort();

    // Current streak: walk back from today, allow 1 "freeze" day for kind streak.
    int current = 0;
    var cursor = today;
    var freezeUsed = false;
    while (true) {
      final key =
          '${cursor.year}-${cursor.month.toString().padLeft(2, '0')}-${cursor.day.toString().padLeft(2, '0')}';
      if (completedDates.contains(key)) {
        current++;
        cursor = cursor.subtract(const Duration(days: 1));
        continue;
      }
      if (kindStreak && !freezeUsed) {
        // Allow exactly one miss before breaking the streak.
        freezeUsed = true;
        cursor = cursor.subtract(const Duration(days: 1));
        continue;
      }
      break;
    }

    // Longest streak: scan sorted unique dates, compute max consecutive run.
    int longest = 0;
    int run = 0;
    DateTime? prev;
    for (final d in dates) {
      if (prev != null && d.difference(prev).inDays == 1) {
        run++;
      } else {
        run = 1;
      }
      if (run > longest) longest = run;
      prev = d;
    }

    // Last 30 days count
    final thirty = today.subtract(const Duration(days: 30));
    final last30 = dates.where((d) => d.isAfter(thirty)).length;

    return _Stats(
      currentStreak: current,
      longestStreak: longest,
      last30Count: last30,
      freezeActive: kindStreak && freezeUsed && current > 0,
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
  static String? _typeLabelOf(Routine r) {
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
            return '$target dk';
          }
          if (kind == 'targetByDate' && target != null) {
            final deadline = DateTime.tryParse(t['deadline'] as String? ?? '');
            if (deadline != null) {
              final daysLeft = deadline.difference(DateTime.now()).inDays;
              return '$target ${unit ?? ''} · $daysLeft gün'.trim();
            }
            return '$target ${unit ?? ''}'.trim();
          }
          if (kind == 'avoid') return 'Bırakma';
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

  /// Whether the routine is an avoidance ("Bırakma") habit — drives the
  /// "clean day" streak framing and recovery copy.
  static bool _isAvoid(Routine r) {
    try {
      final decoded = jsonDecode(r.metadataJson);
      if (decoded is Map<String, dynamic>) {
        final t = decoded['type'];
        if (t is Map<String, dynamic>) return t['kind'] == 'avoid';
      }
    } catch (_) {}
    return false;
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

    final tagParts = <String>[
      if (framework != null) framework,
      if (author != null) author,
    ];

    return [
      const SizedBox(height: LifeTokens.space4),
      Container(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        decoration: BoxDecoration(
          color: LifeTokens.accentSoft.withValues(alpha: 0.30),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Icon(Icons.menu_book_outlined,
                  size: 14,
                  color: LifeTokens.inkSecondary.withValues(alpha: 0.9)),
              const SizedBox(width: 6),
              Text(
                'ŞABLON KAYNAĞI',
                style: LifeType.caption(context).copyWith(
                  fontSize: 10,
                  letterSpacing: 0.8,
                  fontWeight: FontWeight.w700,
                  color: LifeTokens.inkSecondary,
                ),
              ),
            ]),
            if (tagParts.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                tagParts.join(' · '),
                style: LifeType.body(context).copyWith(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            if (rationale != null && rationale.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                rationale,
                style: LifeType.caption(context).copyWith(
                  fontStyle: FontStyle.italic,
                  color: LifeTokens.inkSecondary,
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
          color: LifeTokens.accent.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(10),
          border:
              Border.all(color: LifeTokens.accent.withValues(alpha: 0.25)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Icon(Icons.self_improvement_outlined,
                  size: 14, color: LifeTokens.accent),
              const SizedBox(width: 6),
              Text(
                'KİMLİK · NEDEN',
                style: LifeType.caption(context).copyWith(
                  fontSize: 10,
                  letterSpacing: 0.8,
                  fontWeight: FontWeight.w700,
                  color: LifeTokens.accent,
                ),
              ),
            ]),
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
    final withNotes = logs
        .where((l) => (l.note ?? '').trim().isNotEmpty)
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    if (withNotes.isEmpty) return const [];
    final recent = withNotes.take(5);
    return [
      Text('NOTLAR', style: LifeType.sectionLabel(context)),
      const SizedBox(height: LifeTokens.space2),
      for (final l in recent)
        Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
          decoration: BoxDecoration(
            color: LifeTokens.bgInset,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: LifeTokens.line),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.event_note_outlined,
                      size: 12, color: LifeTokens.inkTertiary),
                  const SizedBox(width: 6),
                  Text(
                    _formatNoteDate(l.date),
                    style: LifeType.caption(context).copyWith(
                      fontSize: 11,
                      color: LifeTokens.inkTertiary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (l.value != null) ...[
                    const Spacer(),
                    Text(
                      _trimNum(l.value!),
                      style: LifeType.numCaption(context)
                          .copyWith(color: LifeTokens.accent),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 4),
              Text(
                l.note!.trim(),
                style: LifeType.body(context).copyWith(fontSize: 13, height: 1.4),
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

  static Color _moduleColor(String m) {
    switch (m) {
      case 'health':
        return const Color(0xFFB85C5C);
      case 'education':
        return const Color(0xFF5C7AB8);
      case 'finance':
        return const Color(0xFF6B8E5A);
      case 'life':
      default:
        return LifeTokens.accent;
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

  static String _moduleLabel(String m) {
    switch (m) {
      case 'health':
        return 'Sağlık';
      case 'education':
        return 'Eğitim';
      case 'finance':
        return 'Finans';
      case 'life':
      default:
        return 'Yaşam';
    }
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
  const _Stats({
    required this.currentStreak,
    required this.longestStreak,
    required this.last30Count,
    this.freezeActive = false,
  });
}

/// Recovery copy for the kind ("Nazik") streak's one grace day — makes the
/// otherwise-invisible 2-Day Rule visible and motivational. Echoes the
/// Lally (2010) finding that a single missed day does not break habit
/// formation (cited in the seed templates' evidence cards).
class _GraceNote extends StatelessWidget {
  final bool freezeActive;
  final bool isAvoid;
  const _GraceNote({required this.freezeActive, this.isAvoid = false});

  @override
  Widget build(BuildContext context) {
    final color = freezeActive ? LifeTokens.warning : LifeTokens.success;
    final icon = freezeActive
        ? Icons.shield_moon_outlined
        : Icons.volunteer_activism_outlined;
    final String text;
    if (isAvoid) {
      text = freezeActive
          ? 'Bir kez kaydın — bugün temiz kal, serin sürsün. Tek bir kayma her şeyi bozmaz.'
          : 'Nazik streak: 1 kayma hakkın var. Bir kez kayarsan seri kırılmaz — ertesi gün temize dön.';
    } else {
      text = freezeActive
          ? 'Telafi günün devrede — serini korumak için bugün tamamla. Bir günü kaçırmak alışkanlığı bozmaz, ama "iki kez üst üste atlama".'
          : 'Nazik streak: haftada 1 telafi hakkın var. Bir günü kaçırırsan seri kırılmaz — ertesi gün geri dön, yeter.';
    }
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 15, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: LifeType.caption(context).copyWith(height: 1.4),
            ),
          ),
        ],
      ),
    );
  }
}

/// Milestone achievement badges at psychologically salient streak counts
/// (7 / 30 / 100 days), based on the best streak ever reached. Earned badges
/// glow in the accent colour; unreached ones show a muted lock as a goal.
class _MilestoneBadges extends StatelessWidget {
  final int longestStreak;
  const _MilestoneBadges({required this.longestStreak});

  static const _milestones = [
    (7, 'İlk Hafta', Icons.looks_one_outlined),
    (30, 'Bir Ay', Icons.workspace_premium_outlined),
    (100, 'Yüz Gün', Icons.military_tech_outlined),
  ];

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (final m in _milestones) ...[
          Expanded(child: _badge(context, m.$1, m.$2, m.$3)),
          if (m.$1 != 100) const SizedBox(width: 8),
        ],
      ],
    );
  }

  Widget _badge(BuildContext context, int days, String label, IconData icon) {
    final earned = longestStreak >= days;
    final color = earned ? LifeTokens.accent : LifeTokens.inkTertiary;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: earned
            ? LifeTokens.accent.withValues(alpha: 0.10)
            : LifeTokens.bgInset,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: earned
              ? LifeTokens.accent.withValues(alpha: 0.30)
              : LifeTokens.line,
        ),
      ),
      child: Column(
        children: [
          Icon(earned ? icon : Icons.lock_outline, size: 18, color: color),
          const SizedBox(height: 4),
          Text(
            '$days',
            style: LifeType.numInline(context)
                .copyWith(color: color, fontWeight: FontWeight.w700),
          ),
          Text(
            label,
            textAlign: TextAlign.center,
            style: LifeType.caption(context).copyWith(fontSize: 10, color: color),
          ),
        ],
      ),
    );
  }
}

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
        'Birkaç gün tamamladıkça tutarlılık eğrin burada belirir.',
        style: LifeType.caption(context),
      );
    }
    return SizedBox(
      height: 140,
      child: LineChart(
        LineChartData(
          gridData: const FlGridData(
              show: true, drawVerticalLine: false, horizontalInterval: 25),
          titlesData: const FlTitlesData(
            topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles:
                AxisTitles(sideTitles: SideTitles(showTitles: false)),
            bottomTitles:
                AxisTitles(sideTitles: SideTitles(showTitles: false)),
            leftTitles: AxisTitles(
                sideTitles: SideTitles(
                    showTitles: true, reservedSize: 28, interval: 50)),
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
              color: LifeTokens.accent,
              barWidth: 2.5,
              isStrokeCapRound: true,
              dotData: const FlDotData(show: false),
              belowBarData: BarAreaData(
                show: true,
                color: LifeTokens.accent.withValues(alpha: 0.12),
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
          Text(label,
              style: LifeType.caption(context).copyWith(
                color: color,
                fontWeight: FontWeight.w600,
                fontSize: 11,
              )),
        ],
      ),
    );
  }
}

class _StatBlock extends StatelessWidget {
  final String label;
  final String value;
  const _StatBlock({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: LifeTokens.accentSoft.withValues(alpha: 0.35),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label.toUpperCase(),
                style: LifeType.caption(context).copyWith(
                  fontSize: 10,
                  letterSpacing: 0.8,
                  fontWeight: FontWeight.w600,
                  color: LifeTokens.inkSecondary,
                )),
            const SizedBox(height: 4),
            Text(value,
                style: LifeType.h1(context).copyWith(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                )),
          ],
        ),
      ),
    );
  }
}
