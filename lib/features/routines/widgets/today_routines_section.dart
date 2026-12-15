import 'dart:async' show unawaited;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/core/services/review_prompt_service.dart';
import 'package:lifeos/core/services/routine_repository.dart';
import 'package:lifeos/core/services/streak_preferences.dart';
import 'package:lifeos/features/health/integrations/routine_health_sync.dart';
import 'package:lifeos/features/routines/domain/routine_frequency_label.dart';
import 'package:lifeos/features/routines/routines_list_screen.dart';
import 'package:lifeos/features/brain/routine_brain_sync.dart';
import 'package:lifeos/features/today/domain/providers/health_entry_providers.dart';
import 'package:lifeos/features/today/widgets/day_summary_card.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// A compact "RUTİNLERİM" section for the Today screen.
///
/// Shows up to 5 of the user's active routines with one-tap complete.
/// Empty state nudges toward the template library so the section never
/// looks stale. "Tümünü gör" deep-links into the full routines list.
///
/// Designed to drop straight into `today_screen.dart`'s ListView between
/// the ritual block and the domain rows.
class TodayRoutinesSection extends ConsumerWidget {
  const TodayRoutinesSection({super.key, this.maxItems = 5});

  final int maxItems;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final async = ref.watch(activeRoutinesProvider);
    final showStreak =
        ref.watch(streakPreferencesProvider).value?.enabled ?? false;

    return async.when(
      loading: () => const SizedBox.shrink(),
      error: (_, _) => const SizedBox.shrink(),
      data: (routines) {
        if (routines.isEmpty) return _emptyTeaser(context);
        final visible = routines.take(maxItems).toList();
        final remaining = routines.length - visible.length;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  AppLocalizations.of(context)!.routinesTodaySectionLabel,
                  style: LifeType.sectionLabel(context),
                ),
                const Spacer(),
                GestureDetector(
                  onTap: () => context.push('/routines'),
                  child: Text(
                    remaining > 0
                        ? '${AppLocalizations.of(context)!.routinesTodaySeeAll} (+$remaining)'
                        : AppLocalizations.of(context)!.routinesTodaySeeAll,
                    style: LifeType.caption(context).copyWith(
                      color: LifePalette.of(context).accent,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: LifeTokens.space2),
            ...visible.map(
              (r) => _RoutineRow(
                name: r.name,
                meta:
                    '${_moduleLabel(l10n, r.moduleType)} · ${RoutineFrequency.label(l10n, r.frequency)}',
                // D5 (LIFE-130): esnek-seri ipucu yalnız seri tercihi açıkken.
                isKind: showStreak && r.streakType == 'flexible',
                // 2.6: HealthKit/Health Connect ile otomatik tamamlanan
                // rutinler (metadata'da healthSource) görünür rozet alır.
                isHealthTracked:
                    healthHintForMetadata(r.id, r.metadataJson) != null,
                onComplete: () async {
                  final brainSync = ref.read(routineBrainSyncProvider);
                  final completedAt = DateTime.now();
                  await ref
                      .read(routineRepositoryProvider)
                      .markCompleted(r.id, completedAt);
                  // v2 L8.3 — çapraz-özet kartı donmasın: rutin sayısı
                  // yazımdan hemen sonra tazelenir.
                  ref.invalidate(
                    daySummaryRoutinesProvider(ref.read(todayDateProvider)),
                  );
                  // Beyin köprüsü: tamamlama beyni besler (içgörü için).
                  await brainSync.ingestCompletion(
                    routineId: r.id,
                    date: completedAt,
                  );
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      behavior: SnackBarBehavior.floating,
                      content: Text(
                        AppLocalizations.of(
                          context,
                        )!.routinesTodayCompletedSnack(r.name),
                      ),
                      duration: const Duration(milliseconds: 1400),
                    ),
                  );
                  // Faz 1.7: pozitif an — review istemi guard'ları
                  // serviste (≥7 aktif gün, 90g cooldown, ömür boyu ≤3).
                  unawaited(
                    ref
                        .read(reviewPromptServiceProvider)
                        .recordPositiveMoment(),
                  );
                  // v2 L9.2 — widget güncellemesi ARTIK burada değil:
                  // RoutineRepository.markCompleted'in merkezî
                  // onMutated kancası tetikler (mühür fix P1, bkz.
                  // lib/app/di/home_widget_providers.dart).
                },
                // L2.2: bilinçli atlama — kutlama yok, beyin-ingest yok;
                // yalnız kayıt + yargısız onay snack'i.
                onSkip: () async {
                  await ref
                      .read(routineRepositoryProvider)
                      .markSkipped(r.id, DateTime.now());
                  // v2 L8.3 — atlama da RoutineLogs'a yazar; kart tazelenir.
                  ref.invalidate(
                    daySummaryRoutinesProvider(ref.read(todayDateProvider)),
                  );
                  // v2 L9.2 — ana-ekran widget'ı için ek çağrı GEREKMEZ:
                  // güncelleme markSkipped'in merkezî onMutated kancasından
                  // gelir (mühür fix P1).
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      behavior: SnackBarBehavior.floating,
                      content: Text(
                        AppLocalizations.of(
                          context,
                        )!.routinesTodaySkippedSnack(r.name),
                      ),
                      duration: const Duration(milliseconds: 1400),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _emptyTeaser(BuildContext context) {
    return GestureDetector(
      onTap: () => context.push('/templates/library'),
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: LifePalette.of(context).accentSoft.withValues(alpha: 0.35),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            Icon(
              Icons.add_task,
              color: LifePalette.of(context).accent.withValues(alpha: 0.85),
              size: 20,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppLocalizations.of(context)!.routinesTodayEmptyTitle,
                    style: LifeType.body(
                      context,
                    ).copyWith(fontWeight: FontWeight.w600),
                  ),
                  Text(
                    AppLocalizations.of(context)!.routinesTodayEmptySubtitle,
                    style: LifeType.caption(context),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right,
              size: 18,
              color: LifePalette.of(
                context,
              ).inkSecondary.withValues(alpha: 0.6),
            ),
          ],
        ),
      ),
    );
  }

  /// Modül makine anahtarını GÖSTERİM etiketine çevirir.
  /// Eskiden burada sabit Türkçe vardı ('Sağlık'/'Eğitim'/'Finans'/'Yaşam') ve
  /// Today ana ekranında 10 dilin hepsinde Türkçe basılıyordu.
  static String _moduleLabel(AppLocalizations l10n, String m) {
    switch (m) {
      case 'health':
        return l10n.homeDomainHealth;
      case 'education':
        return l10n.homeDomainEducation;
      case 'finance':
        return l10n.homeDomainFinance;
      case 'life':
      default:
        return l10n.homeDomainLife;
    }
  }
}

class _RoutineRow extends StatefulWidget {
  final String name;
  final String meta;
  final bool isKind;
  final bool isHealthTracked;
  final Future<void> Function() onComplete;

  /// v2 L2.2 — "bugünü bilinçli atla" (uzun-basış menüsünden).
  final Future<void> Function() onSkip;

  const _RoutineRow({
    required this.name,
    required this.meta,
    required this.isKind,
    this.isHealthTracked = false,
    required this.onComplete,
    required this.onSkip,
  });

  @override
  State<_RoutineRow> createState() => _RoutineRowState();
}

class _RoutineRowState extends State<_RoutineRow> {
  /// Kutlama standardı (Faz 1.3): tamamlama anında haptic + ≤300ms ikon
  /// "pop"u. Animasyon repo yazımından ÖNCE oynar ki satır aktif listeden
  /// düşmeden görünür olsun; akışı bloklamaz, atlanabilir dozda kısa.
  bool _celebrating = false;

  Future<void> _handleComplete() async {
    if (_celebrating) return;
    HapticFeedback.mediumImpact();
    setState(() => _celebrating = true);
    await Future<void>.delayed(const Duration(milliseconds: 280));
    await widget.onComplete();
    if (mounted) setState(() => _celebrating = false);
  }

  /// Uzun-basış menüsü (L2.2): tamamla / bugünü bilinçli atla. Atlama
  /// "günah" değil VERİDİR — seri ve güç cezasız, gün eksen dışı kalır.
  Future<void> _showActions() async {
    final l10n = AppLocalizations.of(context)!;
    Widget row(IconData icon, String title, String sub, VoidCallback onTap) =>
        InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            child: Row(
              children: [
                Icon(
                  icon,
                  size: 20,
                  color: LifePalette.of(context).inkSecondary,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: LifeType.h2(context).copyWith(fontSize: 15),
                      ),
                      Text(
                        sub,
                        style: LifeType.caption(context).copyWith(fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: LifePalette.of(context).bgPrimary,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              row(
                Icons.check_circle_outline,
                l10n.routinesTodayCompleteAction,
                widget.name,
                () {
                  Navigator.of(ctx).pop();
                  _handleComplete();
                },
              ),
              row(
                Icons.redo,
                l10n.routinesSkipToday,
                l10n.routinesSkipTodaySub,
                () {
                  Navigator.of(ctx).pop();
                  widget.onSkip();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onLongPress: _showActions,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          widget.name,
                          style: LifeType.body(context).copyWith(fontSize: 15),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (widget.isHealthTracked)
                        Padding(
                          padding: const EdgeInsets.only(left: 4),
                          child: Tooltip(
                            message: AppLocalizations.of(
                              context,
                            )!.routinesTodayHealthTrackedTooltip,
                            child: Icon(
                              Icons.favorite,
                              size: 11,
                              color: LifePalette.of(context).domainHealth,
                            ),
                          ),
                        ),
                      if (widget.isKind)
                        Padding(
                          padding: const EdgeInsets.only(left: 4),
                          child: Tooltip(
                            message: AppLocalizations.of(
                              context,
                            )!.routinesTodayGentleStreakTooltip,
                            child: Icon(
                              Icons.spa,
                              size: 12,
                              color: LifePalette.of(
                                context,
                              ).inkSecondary.withValues(alpha: 0.7),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 1),
                  Text(
                    widget.meta,
                    style: LifeType.caption(context).copyWith(
                      color: LifePalette.of(context).inkSecondary,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: _handleComplete,
              icon: AnimatedScale(
                scale: _celebrating ? 1.35 : 1.0,
                duration: const Duration(milliseconds: 240),
                curve: Curves.easeOutBack,
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 160),
                  child: Icon(
                    _celebrating
                        ? Icons.check_circle
                        : Icons.check_circle_outline,
                    key: ValueKey(_celebrating),
                    color: _celebrating
                        ? LifePalette.of(context).success
                        : LifePalette.of(context).accent,
                    size: 22,
                  ),
                ),
              ),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
              tooltip: AppLocalizations.of(
                context,
              )!.routinesTodayCompleteTooltip,
            ),
          ],
        ),
      ),
    );
  }
}
