import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/app/di/exports/today_models.dart';
import 'package:lifeos/features/today/domain/providers/health_entry_providers.dart';
import 'package:lifeos/features/today/domain/providers/today_viewmodels_provider.dart';
import 'package:lifeos/features/today/presentation/widgets/glass_screen_scaffold.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/tokens.dart';

class StretchProgramScreen extends ConsumerWidget {
  const StretchProgramScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final date = ref.watch(todayDateProvider);
    final vm = ref.watch(stretchProgramVMProvider(date));

    return GlassScreenScaffold(
      title: AppLocalizations.of(context)!.todayStretchTitle,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: [
          // Header
          GlassSection(
            child: Row(
              children: [
                Icon(
                  Icons.self_improvement,
                  color: LifePalette.of(context).success,
                  size: 24,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        vm.programName,
                        style: LifeType.numInline(
                          context,
                        ).copyWith(fontSize: 18, fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        AppLocalizations.of(context)!.unitMinutesRange(
                          '${vm.loggedMinutes}',
                          '${vm.targetMinutes}',
                        ),
                        style: LifeType.caption(context).copyWith(
                          color: LifePalette.of(context).success,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                _ring(context, vm.progress),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Moves checklist
          ...vm.sessions.map((move) {
            final moveDone = move.isDone;
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: GlassSection(
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: moveDone
                          ? null
                          : () => _logMove(
                              ref,
                              date,
                              move.id,
                              move.name,
                              move.targetMinutes.toDouble(),
                            ),
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: moveDone
                              ? LifePalette.of(
                                  context,
                                ).success.withValues(alpha: 0.15)
                              : LifePalette.of(context).bgInset,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: moveDone
                                ? LifePalette.of(context).success
                                : LifePalette.of(context).line,
                            width: 1.5,
                          ),
                        ),
                        child: Icon(
                          moveDone ? Icons.check : Icons.play_arrow,
                          color: moveDone
                              ? LifePalette.of(context).success
                              : LifePalette.of(context).inkTertiary,
                          size: 20,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            move.name,
                            style: LifeType.body(context).copyWith(
                              color: moveDone
                                  ? LifePalette.of(context).inkTertiary
                                  : LifePalette.of(context).inkPrimary,
                              fontWeight: FontWeight.w600,
                              decoration: moveDone
                                  ? TextDecoration.lineThrough
                                  : null,
                            ),
                          ),
                          Row(
                            children: [
                              Text(
                                AppLocalizations.of(
                                  context,
                                )!.unitMinutesShort('${move.targetMinutes}'),
                                style: LifeType.numCaption(
                                  context,
                                ).copyWith(fontSize: 11),
                              ),
                              if (move.bodyArea != null) ...[
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: LifePalette.of(
                                      context,
                                    ).success.withValues(alpha: 0.10),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    move.bodyArea!,
                                    style: LifeType.caption(context).copyWith(
                                      color: LifePalette.of(context).success,
                                      fontSize: 9,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),
                    Text(
                      AppLocalizations.of(
                        context,
                      )!.unitMinutesShort('${move.loggedMinutes}'),
                      style: LifeType.numCaption(
                        context,
                      ).copyWith(fontSize: 12),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Future<void> _logMove(
    WidgetRef ref,
    DateTime date,
    String moveId,
    String moveName,
    double minutes,
  ) async {
    await ref
        .read(healthEntriesProvider(date).notifier)
        .addEntry(
          DailyEntry(
            date: date,
            trackerType: TrackerTypes.stretchMinutes,
            value: minutes,
            unit: 'min',
            source: EntrySources.manual,
            meta: {'moveId': moveId, 'moveName': moveName},
          ),
        );
  }

  Widget _ring(BuildContext context, double progress) {
    return SizedBox(
      width: 48,
      height: 48,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CircularProgressIndicator(
            value: progress,
            backgroundColor: LifePalette.of(context).line,
            color: LifePalette.of(context).success,
            strokeWidth: 4,
          ),
          Text(
            '${(progress * 100).toInt()}%',
            style: LifeType.numCaption(
              context,
            ).copyWith(fontSize: 11, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
