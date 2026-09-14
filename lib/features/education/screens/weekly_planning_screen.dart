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
  // Map courseId -> hours
  final Map<String, double> _courseAllocations = {};

  /// Kayıtlı plan bir kez yüklendi mi (kullanıcının o anki düzenlemesini
  /// her rebuild'de ezmemek için).
  bool _hydrated = false;
  bool _saving = false;

  Future<void> _savePlan() async {
    if (_saving) return;
    setState(() => _saving = true);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final l10n = AppLocalizations.of(context)!;
    final container = ProviderScope.containerOf(context, listen: false);
    final minutes = {
      for (final entry in _courseAllocations.entries)
        entry.key: (entry.value * 60).round(),
    };
    try {
      await ref.read(studyPlanServiceProvider).saveWeeklyPlan(minutes);
      container.invalidate(weeklyStudyPlanProvider);
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.educationWeeklyPlanSaved)),
      );
      navigator.pop();
    } catch (_) {
      if (!mounted) return;
      messenger.showSnackBar(SnackBar(content: Text(l10n.genericError)));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    // v2 L-028b — eski kaynak `educationProvider` kursları HER ZAMAN boş
    // döndürüyordu; gerçek kurs listesi Drift'tedir.
    final coursesState = ref.watch(coursesListProvider);
    final planState = ref.watch(weeklyStudyPlanProvider);
    final ready =
        !coursesState.isLoading &&
        !coursesState.hasError &&
        coursesState.hasValue &&
        !planState.isLoading &&
        !planState.hasError &&
        planState.hasValue;
    final courses = ready ? coursesState.requireValue : const <CourseData>[];

    // Denetim bulgusu: eskiden yalnız `savedPlan != null` bakılıyordu; plan
    // future'ı kurs future'ından önce çözülürse (Drift'te sıradan) döngü boş
    // listede dönüyor, `_hydrated` kalıcı true oluyor ve kayıtlı plan BİR
    // DAHA okunmuyordu → kullanıcı "planım kayboldu" görüyordu.
    if (!_hydrated && ready && courses.isNotEmpty) {
      _hydrated = true;
      final savedPlan = planState.requireValue;
      for (final course in courses) {
        final mins = savedPlan[course.id];
        if (mins != null && mins > 0) {
          _courseAllocations[course.id] = mins / 60.0;
        }
      }
    }

    return LifePageScaffold(
      topBar: LifeTopBar(
        leftLabel: AppLocalizations.of(context)!.educationWeeklyPlanAppBar,
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              AppLocalizations.of(context)!.educationWeeklyPlanGoalLabel,
              style: LifeType.sectionLabel(context),
            ),
            const SizedBox(height: 6),
            Text(
              AppLocalizations.of(context)!.educationWeeklyPlanSetGoal,
              style: LifeType.h1(context).copyWith(fontSize: 24),
            ),
            const SizedBox(height: 16),
            if (!ready) ...[
              if (coursesState.hasError || planState.hasError) ...[
                Text(
                  AppLocalizations.of(context)!.genericError,
                  style: LifeType.body(context),
                ),
                const SizedBox(height: 8),
                LifeButton.ghost(
                  label: AppLocalizations.of(context)!.retry,
                  onPressed: () {
                    if (ref.read(coursesListProvider).hasError) {
                      ref.invalidate(coursesListProvider);
                    }
                    if (ref.read(weeklyStudyPlanProvider).hasError) {
                      ref.invalidate(weeklyStudyPlanProvider);
                    }
                  },
                ),
              ] else
                const Center(child: CircularProgressIndicator()),
            ] else ...[
              // Denetim bulgusu: buradaki serbest "haftalık toplam hedef" alanı
              // HİÇBİR yere yazılmıyordu (varsayılan '15' ile açılıp kaydedildi
              // sanılıyordu) — kapatmaya çalıştığımız sahte-kaydetme deseninin
              // ekranda kalan artığıydı. Toplam artık konu dağılımından
              // HESAPLANIR: tek doğruluk kaynağı kullanıcının kendi dağılımı.
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: LifePalette.of(context).bgInset,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    Text(
                      AppLocalizations.of(
                        context,
                      )!.educationWeeklyPlanTotalHours,
                      style: LifeType.body(context),
                    ),
                    Text(
                      '${_courseAllocations.values.fold<double>(0, (a, b) => a + b).toStringAsFixed(1)} ${AppLocalizations.of(context)!.unitHourShort}',
                      style: LifeType.numInline(context),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: LifeTokens.space5),
              Text(
                AppLocalizations.of(context)!.educationWeeklyPlanAllocate,
                style: LifeType.sectionLabel(context),
              ),
              const SizedBox(height: 6),
              Text(
                AppLocalizations.of(context)!.educationWeeklyPlanDistribute,
                style: LifeType.caption(context),
              ),
              const SizedBox(height: 12),
              if (courses.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Center(
                    child: Text(
                      AppLocalizations.of(
                        context,
                      )!.educationWeeklyPlanNoCourses,
                      style: LifeType.body(
                        context,
                      ).copyWith(color: LifePalette.of(context).inkTertiary),
                    ),
                  ),
                ),
              ...courses.map((course) {
                final allocated = _courseAllocations[course.id] ?? 0.0;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: LifePalette.of(context).bgInset,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                course.name,
                                style: LifeType.body(
                                  context,
                                ).copyWith(fontWeight: FontWeight.w600),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            Text(
                              '${allocated.toStringAsFixed(1)} ${AppLocalizations.of(context)!.unitHourShort}',
                              style: LifeType.numInline(
                                context,
                              ).copyWith(fontSize: 13),
                            ),
                          ],
                        ),
                        SliderTheme(
                          data: SliderTheme.of(context).copyWith(
                            activeTrackColor: LifePalette.of(context).accent,
                            inactiveTrackColor: LifePalette.of(context).line,
                            thumbColor: LifePalette.of(context).accent,
                            overlayColor: LifePalette.of(
                              context,
                            ).accent.withValues(alpha: 0.12),
                            valueIndicatorColor: LifePalette.of(
                              context,
                            ).inkPrimary,
                          ),
                          child: Slider(
                            value: allocated,
                            min: 0,
                            max: 20,
                            divisions: 40,
                            label: allocated.toString(),
                            onChanged: _saving
                                ? null
                                : (val) {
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
            ],
            const SizedBox(height: 24),
            LifeButton.accent(
              label: AppLocalizations.of(context)!.educationWeeklyPlanSave,
              onPressed: ready && courses.isNotEmpty && !_saving
                  ? _savePlan
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
