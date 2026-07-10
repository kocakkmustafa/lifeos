import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/features/health/data/models/health_timeseries_models.dart';
import 'package:lifeos/features/health/providers/health_providers_v2.dart';
import 'package:lifeos/features/health/widgets/health_connect_card.dart';
import 'package:lifeos/features/today/widgets/life_main_tabs.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// `/health` — Claude Design V2 (REFACTORED).
///
/// Pill nav artık sayfa değiştirmiyor — sadece alttaki LİSTE içeriği değişir.
/// Stres/Ölçüm pill'lerinde girdi formu gösterilir, diğerleri salt-okunur
/// timeline. Tüm hub'lar (Şablon Kütüphanesi + Yönetim Merkezi) tek bir
/// "Rutin Ekle / Düzenle" bottom sheet'in arkasına gizlendi.
class HealthScreen extends ConsumerStatefulWidget {
  const HealthScreen({super.key});

  @override
  ConsumerState<HealthScreen> createState() => _HealthScreenState();
}

class _HealthScreenState extends ConsumerState<HealthScreen> {
  int _pill = 0;
  List<String> _pills(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return [
      l10n.healthPillToday,
      l10n.healthPillTraining,
      l10n.healthPillNutrition,
      l10n.healthPillSleep,
      l10n.healthPillStress,
      l10n.healthPillMedication,
      l10n.healthPillMeasurement,
      l10n.healthPillBloodwork,
    ];
  }

  // Stres + Ölçüm pill'lerinde basit girdi state'i.
  double _stressLevel = 4.0;
  final _measurementController = TextEditingController();

  // Ölçüm tipleri — DEĞİŞMEYEN dahili anahtarlar (switch/case + state için).
  // Kullanıcıya gösterilen etiket l10n'dan gelir (_measurementLabel).
  static const String _mtWeight = 'weight';
  static const String _mtBodyFat = 'body_fat';
  static const String _mtWaist = 'waist';
  static const String _mtHips = 'hips';
  static const String _mtChest = 'chest';
  static const String _mtArm = 'arm';
  String _measurementType = _mtWeight;

  /// Dahili ölçüm anahtarını kullanıcıya gösterilen yerelleştirilmiş etikete
  /// çevirir (switch mantığını bozmadan).
  String _measurementLabel(BuildContext context, String key) {
    final l10n = AppLocalizations.of(context)!;
    switch (key) {
      case _mtBodyFat:
        return l10n.healthMeasureBodyFat;
      case _mtWaist:
        return l10n.healthMeasureWaist;
      case _mtHips:
        return l10n.healthMeasureHip;
      case _mtChest:
        return l10n.healthMeasureChest;
      case _mtArm:
        return l10n.healthMeasureArm;
      case _mtWeight:
      default:
        return l10n.healthMeasureWeight;
    }
  }

  @override
  void dispose() {
    _measurementController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LifePageScaffold(
      topBar: LifeTopBar(
        leftLabel: AppLocalizations.of(context)!.healthTopBarLabel,
        sync: SyncStatus.synced,
      ),
      bottomBar: const LifeMainTabs(activeId: 'home'),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: [
          _hero(context),
          const SizedBox(height: LifeTokens.space5),
          // Apple Health / Health Connect — primary feature yüzeyi (2.5.1).
          // Panonun en üstünde, herkesin (ve reviewer'ın) ilk gördüğü yer.
          const HealthConnectCard(),
          const SizedBox(height: LifeTokens.space5),
          AiCard(
            roleTag: AppLocalizations.of(context)!.healthRoleCoach,
            body: AppLocalizations.of(context)!.healthCoachEmpty,
          ),
          const SizedBox(height: LifeTokens.space4),
          PillNav(
            items: _pills(context),
            selectedIndex: _pill,
            onChanged: (i) {
              // Pill nav sadece alt listeyi değiştirir — sayfa değişmez.
              setState(() => _pill = i);
            },
          ),
          const SizedBox(height: LifeTokens.space4),
          ..._pillContent(context),
          const SizedBox(height: LifeTokens.space4),
          // Ana CTA — tek buton tüm şablon/yönetim/log akışlarına erişim sağlar.
          Align(
            alignment: Alignment.centerLeft,
            child: ChipAtom(
              label: AppLocalizations.of(context)!.healthAddRoutineLog,
              accent: true,
              leading: Icons.add,
              onTap: () => _openHubSheet(context),
            ),
          ),
        ],
      ),
    );
  }

  // ════════════════════════════════════════════════════════════════════
  // Pill-driven content — sayfa değişmeden alt timeline değişir.
  // ════════════════════════════════════════════════════════════════════

  List<Widget> _pillContent(BuildContext context) {
    switch (_pill) {
      case 1:
        return _workoutList();
      case 2:
        return _nutritionList();
      case 3:
        return _sleepList();
      case 4:
        return _stressInput(context);
      case 5:
        return _medicationList();
      case 6:
        return _measurementInput(context);
      case 7:
        return _bloodworkList();
      case 0:
      default:
        return _todayTimeline();
    }
  }

  /// Boş-durum yardımcısı — pill timeline'ları gerçek veri gelene kadar
  /// dürüst boş gösterir (uydurma veri yok).
  List<Widget> _emptyPill(String message, IconData icon) {
    return [
      EmptyState(
        message: message,
        icon: icon,
        cta: AppLocalizations.of(context)!.healthEmptyLogCta,
        onCta: () => _openHubSheet(context),
      ),
    ];
  }

  /// 0 — Bugün: tüm domain'lerin günlük özeti.
  List<Widget> _todayTimeline() => _emptyPill(
        AppLocalizations.of(context)!.healthEmptyToday,
        Icons.today_outlined,
      );

  /// 1 — Antrenman: bugünkü antrenman detayı + tamamlananlar.
  List<Widget> _workoutList() => _emptyPill(
        AppLocalizations.of(context)!.healthEmptyWorkout,
        Icons.fitness_center,
      );

  /// 2 — Beslenme: bugünkü öğünler ve makrolar.
  List<Widget> _nutritionList() => _emptyPill(
        AppLocalizations.of(context)!.healthEmptyNutrition,
        Icons.restaurant_menu,
      );

  /// 3 — Uyku: dünkü uyku detayı + uyku borcu.
  List<Widget> _sleepList() => _emptyPill(
        AppLocalizations.of(context)!.healthEmptySleep,
        Icons.bedtime_outlined,
      );

  /// 4 — Stres: hızlı stres skoru girişi + son kayıtlar.
  List<Widget> _stressInput(BuildContext context) {
    return [
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: LifeTokens.bgInset,
          borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
          border: Border.all(color: LifeTokens.line),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(AppLocalizations.of(context)!.healthStressNowLevel,
                style: LifeType.sectionLabel(context)),
            const SizedBox(height: 10),
            Row(
              children: [
                Text(_stressLevel.toStringAsFixed(0),
                    style:
                        LifeType.numLarge(context).copyWith(fontSize: 36)),
                const SizedBox(width: 8),
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Text('/ 10',
                      style: LifeType.caption(context)
                          .copyWith(color: LifeTokens.inkTertiary)),
                ),
              ],
            ),
            Slider(
              value: _stressLevel,
              min: 0,
              max: 10,
              divisions: 10,
              activeColor: LifeTokens.accent,
              inactiveColor: LifeTokens.line,
              onChanged: (v) => setState(() => _stressLevel = v),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(AppLocalizations.of(context)!.healthStressCalm,
                    style: LifeType.caption(context)),
                Text(AppLocalizations.of(context)!.healthStressVeryHigh,
                    style: LifeType.caption(context)),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => _saveStress(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: LifeTokens.accent,
                  foregroundColor: LifeTokens.bgPrimary,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
                child:
                    Text(AppLocalizations.of(context)!.healthStressSaveNow),
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: LifeTokens.space4),
      Text(AppLocalizations.of(context)!.healthLast24Hours,
          style: LifeType.sectionLabel(context)),
      const SizedBox(height: 8),
      ..._stressHistory(context),
    ];
  }

  /// Persists the quick stress score: a durable BiometricReading in Hive
  /// (survives restarts) plus an in-memory push into the daily-stress
  /// provider so the stress score engine updates immediately. No fake
  /// "saved" snackbar without backing.
  Future<void> _saveStress(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context)!;
    final value = _stressLevel;
    await ref.read(healthRepoV2Provider).saveBiometric(
          BiometricReading(
            timestamp: DateTime.now(),
            metricKey: 'stress_level',
            value: value,
            unit: '/10',
          ),
        );
    ref.read(dailyStressValuesProvider.notifier).state = [
      ...ref.read(dailyStressValuesProvider),
      value,
    ];
    if (!mounted) return;
    messenger.showSnackBar(
      SnackBar(
        content: Text(l10n.healthStressSavedSnack(value.toStringAsFixed(0))),
      ),
    );
  }

  /// Today's logged stress readings — honest empty state until the user
  /// records one (no fabricated 09:15 / 13:30 / 18:00 rows).
  List<Widget> _stressHistory(BuildContext context) {
    final values = ref.watch(dailyStressValuesProvider);
    if (values.isEmpty) {
      return [
        EmptyState(
          message: AppLocalizations.of(context)!.healthStressHistoryEmpty,
          icon: Icons.show_chart,
        ),
      ];
    }
    return [
      for (var i = 0; i < values.length; i++)
        TimelineRow(
          time: '${i + 1}',
          title: AppLocalizations.of(context)!.healthStressLevelLabel,
          trailing: '${values[i].toStringAsFixed(0)}/10',
          showBottomBorder: i == values.length - 1,
        ),
    ];
  }

  /// 5 — İlaç & supplement: bugünkü alımlar.
  List<Widget> _medicationList() => _emptyPill(
        AppLocalizations.of(context)!.healthEmptyMedication,
        Icons.medication_outlined,
      );

  /// 6 — Ölçüm: kilo/yağ/bel ölçüm girişi + geçmiş.
  List<Widget> _measurementInput(BuildContext context) {
    return [
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: LifeTokens.bgInset,
          borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
          border: Border.all(color: LifeTokens.line),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(AppLocalizations.of(context)!.healthNewMeasurement,
                style: LifeType.sectionLabel(context)),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _measurementType,
              decoration: InputDecoration(
                labelText: AppLocalizations.of(context)!.healthMeasurementType,
                labelStyle: LifeType.caption(context),
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8)),
              ),
              items: [
                DropdownMenuItem(
                    value: _mtWeight,
                    child: Text(
                        AppLocalizations.of(context)!.healthMeasureWeight)),
                DropdownMenuItem(
                    value: _mtBodyFat,
                    child: Text(
                        AppLocalizations.of(context)!.healthMeasureBodyFat)),
                DropdownMenuItem(
                    value: _mtWaist,
                    child: Text(
                        AppLocalizations.of(context)!.healthMeasureWaist)),
                DropdownMenuItem(
                    value: _mtHips,
                    child:
                        Text(AppLocalizations.of(context)!.healthMeasureHip)),
                DropdownMenuItem(
                    value: _mtChest,
                    child: Text(
                        AppLocalizations.of(context)!.healthMeasureChest)),
                DropdownMenuItem(
                    value: _mtArm,
                    child:
                        Text(AppLocalizations.of(context)!.healthMeasureArm)),
              ],
              onChanged: (v) {
                if (v != null) setState(() => _measurementType = v);
              },
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _measurementController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: AppLocalizations.of(context)!.healthValueLabel,
                hintText: AppLocalizations.of(context)!.healthValueHintExample,
                labelStyle: LifeType.caption(context),
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8)),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => _saveMeasurement(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: LifeTokens.accent,
                  foregroundColor: LifeTokens.bgPrimary,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
                child: Text(AppLocalizations.of(context)!.healthSaveButton),
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: LifeTokens.space4),
      Text(AppLocalizations.of(context)!.healthRecentMeasurements,
          style: LifeType.sectionLabel(context)),
      const SizedBox(height: 8),
      EmptyState(
        message: AppLocalizations.of(context)!.healthEmptyMeasurementHistory,
        icon: Icons.straighten_outlined,
      ),
    ];
  }

  /// Persists the entered measurement to the real (Hive-backed) repository.
  /// Weight and body-fat go in as durable biometric readings; circumference
  /// measurements (waist / hips / chest / arm) become a BodyMeasurementRecord.
  Future<void> _saveMeasurement(BuildContext context) async {
    final raw = _measurementController.text.trim().replaceAll(',', '.');
    final value = double.tryParse(raw);
    if (value == null) return;

    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context)!;
    // Yerelleştirilmiş etiketi async boşluktan ÖNCE çöz (context'i await
    // sonrasında kullanma).
    final typeLabel = _measurementLabel(context, _measurementType);
    final repo = ref.read(healthRepoV2Provider);
    final now = DateTime.now();

    switch (_measurementType) {
      case _mtWeight:
        await repo.saveBiometric(BiometricReading(
            timestamp: now, metricKey: 'weight', value: value, unit: 'kg'));
      case _mtBodyFat:
        await repo.saveBiometric(BiometricReading(
            timestamp: now, metricKey: 'body_fat', value: value, unit: '%'));
      case _mtWaist:
        await repo.saveBodyMeasurement(
            BodyMeasurementRecord(date: now, waistCm: value));
      case _mtHips:
        await repo.saveBodyMeasurement(
            BodyMeasurementRecord(date: now, hipsCm: value));
      case _mtChest:
        await repo.saveBodyMeasurement(
            BodyMeasurementRecord(date: now, chestCm: value));
      case _mtArm:
        await repo.saveBodyMeasurement(
            BodyMeasurementRecord(date: now, leftArmCm: value));
    }

    ref.invalidate(bodyMeasurementsProvider);
    if (!mounted) return;
    _measurementController.clear();
    messenger.showSnackBar(
      SnackBar(
        content: Text(l10n.healthMeasurementSavedSnack(typeLabel, raw)),
      ),
    );
  }

  /// 7 — Kan tahlili: son panel sonuçları.
  List<Widget> _bloodworkList() => _emptyPill(
        AppLocalizations.of(context)!.healthEmptyBloodwork,
        Icons.science_outlined,
      );

  // ════════════════════════════════════════════════════════════════════
  // "Rutin / log ekle" tek buton bottom sheet — tüm hub'lar burada.
  // ════════════════════════════════════════════════════════════════════

  void _openHubSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: LifeTokens.bgPrimary,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Center(
                  child: Container(
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                      color: LifeTokens.line,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(AppLocalizations.of(context)!.healthHubSheetTitle,
                    style: LifeType.h2(context).copyWith(fontSize: 18)),
                const SizedBox(height: 4),
                Text(
                    AppLocalizations.of(context)!.healthHubSheetSubtitle,
                    style: LifeType.caption(context)),
                const SizedBox(height: LifeTokens.space4),

                // 1. HIZLI LOG
                Text(AppLocalizations.of(context)!.healthQuickLog,
                    style: LifeType.sectionLabel(context)),
                const SizedBox(height: 8),
                _sheetRow(
                    ctx,
                    Icons.add_chart_outlined,
                    AppLocalizations.of(context)!.healthAddActivity,
                    AppLocalizations.of(context)!.healthAddActivitySub,
                    '/quick-add'),

                const SizedBox(height: LifeTokens.space5),

                // 2. HAZIR ŞABLONLAR
                Text(AppLocalizations.of(context)!.healthReadyTemplates,
                    style: LifeType.sectionLabel(context)),
                const SizedBox(height: 8),
                _sheetRow(
                    ctx,
                    Icons.fitness_center,
                    AppLocalizations.of(context)!.healthWorkoutPrograms,
                    AppLocalizations.of(context)!.healthWorkoutProgramsSub,
                    '/templates/library/workout'),
                _sheetRow(
                    ctx,
                    Icons.restaurant_menu,
                    AppLocalizations.of(context)!.healthNutritionPlans,
                    AppLocalizations.of(context)!.healthNutritionPlansSub,
                    '/templates/library/nutrition'),
                _sheetRow(
                    ctx,
                    Icons.medication,
                    AppLocalizations.of(context)!.healthSupplementStacks,
                    AppLocalizations.of(context)!.healthSupplementStacksSub,
                    '/templates/library/supplement'),

                const SizedBox(height: LifeTokens.space5),

                // 3. YÖNETİM
                Text(AppLocalizations.of(context)!.healthManagement,
                    style: LifeType.sectionLabel(context)),
                const SizedBox(height: 8),
                _sheetRow(
                    ctx,
                    Icons.directions_run,
                    AppLocalizations.of(context)!.healthTrainingManagementMenu,
                    AppLocalizations.of(context)!
                        .healthTrainingManagementMenuSub,
                    '/health/training/manage'),
                _sheetRow(
                    ctx,
                    Icons.local_dining,
                    AppLocalizations.of(context)!.healthNutritionManagementMenu,
                    AppLocalizations.of(context)!
                        .healthNutritionManagementMenuSub,
                    '/health/nutrition/manage'),
                _sheetRow(
                    ctx,
                    Icons.healing,
                    AppLocalizations.of(context)!.healthMedsSupplementMenu,
                    AppLocalizations.of(context)!.healthMedsSupplementMenuSub,
                    '/health/meds/manage'),
                _sheetRow(
                    ctx,
                    Icons.repeat,
                    AppLocalizations.of(context)!.healthRoutinesMenu,
                    AppLocalizations.of(context)!.healthRoutinesMenuSub,
                    '/health/routines/manage'),
                _sheetRow(
                    ctx,
                    Icons.timeline_outlined,
                    AppLocalizations.of(context)!.healthTimelineMenu,
                    AppLocalizations.of(context)!.healthTimelineMenuSub,
                    '/health/timeline'),
                _sheetRow(
                    ctx,
                    Icons.spa_outlined,
                    AppLocalizations.of(context)!.healthRecoveryMenu,
                    AppLocalizations.of(context)!.healthRecoveryMenuSub,
                    '/health/recovery'),
                _sheetRow(
                    ctx,
                    Icons.psychology,
                    AppLocalizations.of(context)!.healthStressAnalyticsMenu,
                    AppLocalizations.of(context)!.healthStressAnalyticsMenuSub,
                    '/health/stress-analytics'),
                _sheetRow(
                    ctx,
                    Icons.quiz_outlined,
                    AppLocalizations.of(context)!.healthPss10Menu,
                    AppLocalizations.of(context)!.healthPss10MenuSub,
                    '/health/pss10'),
                _sheetRow(
                    ctx,
                    Icons.insights_outlined,
                    AppLocalizations.of(context)!.healthAnalyticsScreenTitle,
                    AppLocalizations.of(context)!.healthAnalyticsMenuSub,
                    '/health/analytics',
                    isLast: true),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _sheetRow(BuildContext context, IconData icon, String title,
      String sub, String route,
      {bool isLast = false}) {
    return InkWell(
      onTap: () {
        Navigator.of(context).pop();
        context.push(route);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: isLast ? Colors.transparent : LifeTokens.line,
            ),
          ),
        ),
        child: Row(
          children: [
            Icon(icon, size: 18, color: LifeTokens.accent),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: LifeType.body(context)
                          .copyWith(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 2),
                  Text(sub, style: LifeType.caption(context)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right,
                color: LifeTokens.inkTertiary, size: 18),
          ],
        ),
      ),
    );
  }

  Widget _hero(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(
          width: 124,
          height: 124,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CustomPaint(
                size: const Size(124, 124),
                painter: _RingPainter(
                  progress: 0.0,
                  trackColor: LifeTokens.bgInset,
                  fillColor: LifeTokens.accent,
                  strokeWidth: 6,
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('—',
                      style: LifeType.numLarge(context)
                          .copyWith(fontSize: 32)),
                  const SizedBox(height: 4),
                  Text(AppLocalizations.of(context)!.healthReadinessLabel,
                      style: LifeType.sectionLabel(context)),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(width: 24),
        Expanded(
          child: Column(
            children: [
              MetricRow(
                label: AppLocalizations.of(context)!.healthPillSleep,
                value: '—',
                showTopBorder: false,
              ),
              MetricRow(
                label: AppLocalizations.of(context)!.healthMetricMovement,
                value: '0',
                sub: '/ 10.000',
              ),
              MetricRow(
                label: AppLocalizations.of(context)!.healthPillNutrition,
                value: '0',
                sub: '/ 2.100 kcal',
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _RingPainter extends CustomPainter {
  final double progress;
  final Color trackColor;
  final Color fillColor;
  final double strokeWidth;

  _RingPainter({
    required this.progress,
    required this.trackColor,
    required this.fillColor,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.shortestSide - strokeWidth) / 2;
    final trackPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..color = trackColor;
    canvas.drawCircle(center, radius, trackPaint);

    final fillPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..color = fillColor;
    const startAngle = -1.5707963267948966; // -π/2
    final sweep = 6.283185307179586 * progress.clamp(0.0, 1.0);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweep.toDouble(),
      false,
      fillPaint,
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.progress != progress ||
      old.trackColor != trackColor ||
      old.fillColor != fillColor ||
      old.strokeWidth != strokeWidth;
}
