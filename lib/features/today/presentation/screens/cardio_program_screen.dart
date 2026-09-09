import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/app/di/exports/today_models.dart';
import 'package:lifeos/features/today/domain/providers/health_entry_providers.dart';
import 'package:lifeos/features/today/domain/providers/today_viewmodels_provider.dart';
import 'package:lifeos/features/today/presentation/widgets/glass_screen_scaffold.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/tokens.dart';

class CardioProgramScreen extends ConsumerStatefulWidget {
  const CardioProgramScreen({super.key});

  @override
  ConsumerState<CardioProgramScreen> createState() =>
      _CardioProgramScreenState();
}

class _CardioProgramScreenState extends ConsumerState<CardioProgramScreen> {
  final _durationController = TextEditingController();

  @override
  void dispose() {
    _durationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final date = ref.watch(todayDateProvider);
    final vm = ref.watch(cardioProgramVMProvider(date));

    return GlassScreenScaffold(
      title: AppLocalizations.of(context)!.todayCardioTitle,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: [
          // Overview
          GlassSection(
            child: Row(
              children: [
                Icon(
                  Icons.directions_run,
                  color: LifePalette.of(context).accent,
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
                          color: LifePalette.of(context).accent,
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

          // Sessions
          ...vm.sessions.map((session) {
            final sessionDone = session.isDone;
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: GlassSection(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          sessionDone
                              ? Icons.check_circle
                              : Icons.radio_button_unchecked,
                          color: sessionDone
                              ? LifePalette.of(context).accent
                              : LifePalette.of(context).inkTertiary,
                          size: 20,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                session.name,
                                style: LifeType.body(
                                  context,
                                ).copyWith(fontWeight: FontWeight.w600),
                              ),
                              if (session.zone != null)
                                Text(
                                  session.zone!,
                                  style: LifeType.caption(context).copyWith(
                                    fontSize: 11,
                                    color: LifePalette.of(context).inkTertiary,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        Text(
                          AppLocalizations.of(context)!.unitMinutesRange(
                            '${session.loggedMinutes}',
                            '${session.targetMinutes}',
                          ),
                          style: LifeType.numCaption(
                            context,
                          ).copyWith(fontSize: 12),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    // Quick add buttons
                    Row(
                      children: [5, 10, 15, 30].map((min) {
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: _quickButton(
                            context,
                            AppLocalizations.of(
                              context,
                            )!.unitMinutesShort('+$min'),
                            () => _logMinutes(
                              session.id,
                              session.name,
                              min.toDouble(),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            );
          }),

          const SizedBox(height: 16),
          // Custom add
          GlassSection(
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _durationController,
                    keyboardType: TextInputType.number,
                    style: LifeType.numInline(context),
                    decoration: InputDecoration(
                      hintText: AppLocalizations.of(
                        context,
                      )!.todayCardioCustomMinutesHint,
                      hintStyle: LifeType.body(
                        context,
                      ).copyWith(color: LifePalette.of(context).inkTertiary),
                      border: InputBorder.none,
                    ),
                  ),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: LifePalette.of(context).accent,
                    foregroundColor: LifePalette.of(context).bgPrimary,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(
                      vertical: 14,
                      horizontal: 16,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: () {
                    final min = double.tryParse(_durationController.text) ?? 0;
                    if (min > 0) {
                      _logMinutes('custom', 'Custom Session', min);
                      _durationController.clear();
                    }
                  },
                  child: Text(
                    AppLocalizations.of(context)!.todaySaveButtonAlt,
                    style: LifeType.body(context).copyWith(
                      color: LifePalette.of(context).bgPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _logMinutes(
    String sessionId,
    String sessionName,
    double minutes,
  ) async {
    final date = ref.read(todayDateProvider);
    await ref
        .read(healthEntriesProvider(date).notifier)
        .addEntry(
          DailyEntry(
            date: date,
            trackerType: TrackerTypes.cardioMinutes,
            value: minutes,
            unit: 'min',
            source: EntrySources.manual,
            meta: {'sessionId': sessionId, 'sessionName': sessionName},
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
            color: LifePalette.of(context).accent,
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

  Widget _quickButton(BuildContext context, String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: LifePalette.of(context).bgInset,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: LifePalette.of(context).line),
        ),
        child: Text(
          label,
          style: LifeType.numCaption(context).copyWith(
            color: LifePalette.of(context).accent,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
