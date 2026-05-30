import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/services/routine_repository.dart';
import 'package:lifeos/features/health/integrations/routine_health_sync.dart';
import 'package:lifeos/features/routines/routine_analytics.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// Loads every active routine + its completion logs and folds them into the
/// pure [computeRoutineAnalytics] aggregate.
final routineAnalyticsProvider = FutureProvider<RoutineAnalytics>((ref) async {
  final repo = ref.watch(routineRepositoryProvider);
  final routines = await repo.listActive();
  final inputs = <RoutineAnalyticsInput>[];
  for (final r in routines) {
    final logs = await repo.logsForRoutine(r.id);
    inputs.add(RoutineAnalyticsInput(
      name: r.name,
      moduleType: r.moduleType,
      completedDates:
          logs.where((l) => l.completed).map((l) => l.date).toList(),
    ));
  }
  return computeRoutineAnalytics(inputs);
});

/// `/routines/insights` — aggregate, multi-routine analytics (Habitify-parity):
/// totals, 30-day consistency, the most-consistent routine, strongest weekday,
/// and a per-module breakdown.
class RoutineInsightsScreen extends ConsumerWidget {
  const RoutineInsightsScreen({super.key});

  static const _moduleLabels = <String, String>{
    'health': 'Sağlık',
    'life': 'Yaşam',
    'education': 'Eğitim',
    'finance': 'Finans',
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(routineAnalyticsProvider);
    return LifePageScaffold(
      topBar: const LifeTopBar(leftLabel: 'İçgörüler'),
      child: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Text('Yüklenemedi: $e',
                style: LifeType.body(context), textAlign: TextAlign.center),
          ),
        ),
        data: (a) {
          if (a.activeRoutines == 0) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Text(
                  'Henüz rutin yok. Birkaç rutin ekleyip tamamladıkça '
                  'içgörülerin burada belirir.',
                  style: LifeType.body(context),
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }
          final modules = a.completionsByModule.entries.toList()
            ..sort((x, y) => y.value.compareTo(x.value));
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 40),
            children: [
              Text('Rutin İçgörüleri',
                  style: LifeType.h1(context).copyWith(fontSize: 24)),
              const SizedBox(height: LifeTokens.space5),
              Row(children: [
                _stat(context, 'Aktif rutin', '${a.activeRoutines}'),
                const SizedBox(width: 12),
                _stat(context, 'Toplam tamamlama', '${a.totalCompletions}'),
              ]),
              const SizedBox(height: 12),
              Row(children: [
                _stat(context, 'Son 30 gün', '${a.last30Completions}'),
                const SizedBox(width: 12),
                _stat(context, 'Tutarlılık',
                    '%${(a.avgConsistency30d * 100).round()}'),
              ]),
              const SizedBox(height: LifeTokens.space6),
              if (a.topRoutineName != null)
                _insightRow(context, Icons.emoji_events_outlined,
                    'En istikrarlı',
                    '${a.topRoutineName} · son 30 günde ${a.topRoutineLast30} kez'),
              if (a.strongestWeekday != null)
                _insightRow(context, Icons.calendar_today_outlined,
                    'En güçlü günün', a.strongestWeekday!),
              const SizedBox(height: LifeTokens.space6),
              if (modules.isNotEmpty) ...[
                Text('MODÜL DAĞILIMI', style: LifeType.sectionLabel(context)),
                const SizedBox(height: 8),
                for (final e in modules)
                  _moduleBar(context, _moduleLabels[e.key] ?? e.key, e.value,
                      a.totalCompletions),
              ],
              const SizedBox(height: LifeTokens.space6),
              Text('SAĞLIK', style: LifeType.sectionLabel(context)),
              const SizedBox(height: 8),
              const _HealthSyncButton(),
              const SizedBox(height: 8),
              Text(
                'Apple Health / Health Connect\'ten adım, uyku ve antrenman '
                'verisini okuyup eşleşen rutinleri otomatik tamamlar. '
                'İzin cihazda istenir.',
                style: LifeType.caption(context),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _stat(BuildContext c, String label, String value) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: LifeTokens.bgInset,
          borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
          border: Border.all(color: LifeTokens.line),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(value, style: LifeType.numLarge(c).copyWith(fontSize: 24)),
            const SizedBox(height: 2),
            Text(label, style: LifeType.caption(c)),
          ],
        ),
      ),
    );
  }

  Widget _insightRow(
      BuildContext c, IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Icon(icon, size: 18, color: LifeTokens.accent),
          const SizedBox(width: 10),
          Text('$label: ', style: LifeType.caption(c)),
          Expanded(
            child: Text(value,
                style: LifeType.body(c)
                    .copyWith(fontWeight: FontWeight.w600, fontSize: 14)),
          ),
        ],
      ),
    );
  }

  Widget _moduleBar(BuildContext c, String label, int value, int total) {
    final frac = total == 0 ? 0.0 : value / total;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Expanded(child: Text(label, style: LifeType.caption(c))),
            Text('$value', style: LifeType.numCaption(c)),
          ]),
          const SizedBox(height: 4),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: frac,
              minHeight: 6,
              backgroundColor: LifeTokens.bgInset,
              color: LifeTokens.accent,
            ),
          ),
        ],
      ),
    );
  }
}

/// One-tap "read Apple Health / Health Connect and auto-complete matching
/// routines" action. Owns its own busy state + feedback. Gracefully reports
/// when no platform health data is available (simulator / permission denied).
class _HealthSyncButton extends ConsumerStatefulWidget {
  const _HealthSyncButton();

  @override
  ConsumerState<_HealthSyncButton> createState() => _HealthSyncButtonState();
}

class _HealthSyncButtonState extends ConsumerState<_HealthSyncButton> {
  bool _busy = false;

  Future<void> _sync() async {
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    var completed = 0;
    var failed = false;
    try {
      completed = await ref.read(routineHealthSyncProvider).syncToday();
    } catch (_) {
      failed = true;
    }
    if (!mounted) return;
    setState(() => _busy = false);
    ref.invalidate(routineAnalyticsProvider);
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          failed
              ? 'Sağlık verisi okunamadı — cihazda izin gerekli.'
              : completed > 0
                  ? '✓ $completed rutin sağlık verisinden tamamlandı.'
                  : 'Tamamlanacak eşleşen sağlık verisi bulunamadı.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: _busy ? null : _sync,
        icon: _busy
            ? const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Icon(Icons.favorite_outline, size: 18),
        label: Text(_busy ? 'Eşitleniyor…' : 'Sağlık verisiyle eşitle'),
      ),
    );
  }
}
