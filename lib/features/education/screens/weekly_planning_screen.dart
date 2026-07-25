import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/features/education/domain/services/study_plan_service.dart';
import 'package:lifeos/features/education/providers/courses_providers.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';
import 'package:lifeos/l10n/app_localizations.dart';

class WeeklyPlanningScreen extends ConsumerStatefulWidget {
  const WeeklyPlanningScreen({super.key});

  @override
  ConsumerState<WeeklyPlanningScreen> createState() =>
      _WeeklyPlanningScreenState();
}

class _WeeklyPlanningScreenState extends ConsumerState<WeeklyPlanningScreen> {
  final _targetHoursController = TextEditingController(text: '15');
  // Map courseId -> hours
  final Map<String, double> _courseAllocations = {};

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _targetHoursController.dispose();
    super.dispose();
  }

  /// Kayıtlı plan bir kez yüklendi mi (kullanıcının o anki düzenlemesini
  /// her rebuild'de ezmemek için).
  bool _hydrated = false;

  @override
  Widget build(BuildContext context) {
    // v2 L-028b — eski kaynak `educationProvider` kursları HER ZAMAN boş
    // döndürüyordu; gerçek kurs listesi Drift'tedir.
    final courses = ref.watch(coursesListProvider).value ?? const <CourseData>[];
    final savedPlan = ref.watch(weeklyStudyPlanProvider).value;

    if (!_hydrated && savedPlan != null) {
      _hydrated = true;
      for (final course in courses) {
        final mins = savedPlan[course.id];
        if (mins != null && mins > 0) {
          _courseAllocations[course.id] = mins / 60.0;
        }
      }
    }

    return LifePageScaffold(
      topBar: LifeTopBar(leftLabel: AppLocalizations.of(context)!.educationWeeklyPlanAppBar),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(AppLocalizations.of(context)!.educationWeeklyPlanGoalLabel,
                style: LifeType.sectionLabel(context)),
            const SizedBox(height: 6),
            Text(AppLocalizations.of(context)!.educationWeeklyPlanSetGoal,
                style: LifeType.h1(context).copyWith(fontSize: 24)),
            const SizedBox(height: 16),
            TextField(
              controller: _targetHoursController,
              keyboardType: TextInputType.number,
              style: LifeType.body(context),
              decoration: InputDecoration(
                labelText: AppLocalizations.of(context)!.educationWeeklyPlanTotalHours,
                labelStyle: LifeType.caption(context),
                filled: true,
                fillColor: LifeTokens.bgInset,
                border: OutlineInputBorder(
                  borderSide: const BorderSide(color: LifeTokens.line),
                  borderRadius:
                      BorderRadius.circular(LifeTokens.radiusInput),
                ),
                suffixText: AppLocalizations.of(context)!.unitHourShort,
              ),
            ),
            const SizedBox(height: LifeTokens.space5),
            Text(AppLocalizations.of(context)!.educationWeeklyPlanAllocate,
                style: LifeType.sectionLabel(context)),
            const SizedBox(height: 6),
            Text(AppLocalizations.of(context)!.educationWeeklyPlanDistribute,
                style: LifeType.caption(context)),
            const SizedBox(height: 12),
            if (courses.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Center(
                  child: Text(AppLocalizations.of(context)!.educationWeeklyPlanNoCourses,
                      style: LifeType.body(context).copyWith(
                          color: LifeTokens.inkTertiary)),
                ),
              ),
            ...courses.map((course) {
              final allocated = _courseAllocations[course.id] ?? 0.0;
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: LifeTokens.bgInset,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(course.name,
                                style: LifeType.body(context).copyWith(
                                    fontWeight: FontWeight.w600),
                                overflow: TextOverflow.ellipsis),
                          ),
                          Text(
                              '${allocated.toStringAsFixed(1)} ${AppLocalizations.of(context)!.unitHourShort}',
                              style: LifeType.numInline(context)
                                  .copyWith(fontSize: 13)),
                        ],
                      ),
                      SliderTheme(
                        data: SliderTheme.of(context).copyWith(
                          activeTrackColor: LifeTokens.accent,
                          inactiveTrackColor: LifeTokens.line,
                          thumbColor: LifeTokens.accent,
                          overlayColor: LifeTokens.accent
                              .withValues(alpha: 0.12),
                          valueIndicatorColor: LifeTokens.inkPrimary,
                        ),
                        child: Slider(
                          value: allocated,
                          min: 0,
                          max: 20,
                          divisions: 40,
                          label: allocated.toString(),
                          onChanged: (val) {
                            setState(() {
                              _courseAllocations[course.id] = val;
                            });
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
            const SizedBox(height: 24),
            LifeButton.accent(
              label: AppLocalizations.of(context)!.educationWeeklyPlanSave,
              onPressed: () async {
                // v2 L-028b — eskiden yalnız bellek state'i güncelleniyor,
                // buna rağmen "Plan kaydedildi!" deniyordu. Artık gerçekten
                // yazılır ve başarı mesajı YAZIMDAN SONRA gösterilir.
                final messenger = ScaffoldMessenger.of(context);
                final navigator = Navigator.of(context);
                final l10n = AppLocalizations.of(context)!;
                await ref.read(studyPlanServiceProvider).saveWeeklyPlan({
                  for (final e in _courseAllocations.entries)
                    e.key: (e.value * 60).round(),
                });
                if (!context.mounted) return;
                ref.invalidate(weeklyStudyPlanProvider);
                messenger.showSnackBar(
                    SnackBar(content: Text(l10n.educationWeeklyPlanSaved)));
                navigator.pop();
              },
            ),
          ],
        ),
      ),
    );
  }
}
