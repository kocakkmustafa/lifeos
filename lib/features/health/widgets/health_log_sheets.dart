import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/features/health/data/models/health_timeseries_models.dart';
import 'package:lifeos/features/health/providers/health_detail_providers.dart';
import 'package:lifeos/features/health/providers/health_providers_v2.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// v2 L-051 — sağlık KAYIT akışları.
///
/// Bu dosyaya kadar `HealthRepositoryV2.saveWorkout` / `saveCardioSession` /
/// `saveNutritionRecord`'ın lib içinde **0 çağıranı** vardı: üç ekran da
/// okuyordu, hiçbiri yazamıyordu. Ekranlar "ekleyince burada görünecek"
/// diyordu ama ekleme yolu yoktu.
///
/// Tasarım kuralları:
///  • **Hiçbir değer TAHMİN EDİLMEZ.** Kalori/makro boş bırakılırsa 0 yazılır,
///    uydurma bir tahmin üretilmez (`caloriesBurned` için "süreye göre hesap"
///    yapmak cazip ama o uydurma veridir).
///  • **Yazma başarısızsa başarı MESAJI YOK** ve alanlar TEMİZLENMEZ —
///    kullanıcının girdisi tek nüshadır (L-046 dersi).
///  • Depoya enum/kanonik anahtar yazılır, etiket UI'da çözülür (L-031).

// ─────────────────────────────────────────────────────────────────────────────
// Ortak iskelet
// ─────────────────────────────────────────────────────────────────────────────

Future<void> _showLogSheet({
  required BuildContext context,
  required String title,
  required List<Widget> Function(BuildContext, void Function(void Function()))
  fields,
  required Future<void> Function() onSave,
  required bool Function() validate,
  // Ownership transfers to the sheet body. The modal result completes at
  // pop, before closing widgets/keyboard animations stop using controllers.
  List<TextEditingController> controllers = const [],
}) async {
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: LifePalette.of(context).bgPrimary,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (sheetCtx) {
      return _LogSheetBody(
        title: title,
        fields: fields,
        onSave: onSave,
        validate: validate,
        controllers: controllers,
      );
    },
  );
}

class _LogSheetBody extends StatefulWidget {
  const _LogSheetBody({
    required this.title,
    required this.fields,
    required this.onSave,
    required this.validate,
    required this.controllers,
  });

  final String title;
  final List<Widget> Function(BuildContext, void Function(void Function()))
  fields;
  final Future<void> Function() onSave;
  final bool Function() validate;
  final List<TextEditingController> controllers;

  @override
  State<_LogSheetBody> createState() => _LogSheetBodyState();
}

class _LogSheetBodyState extends State<_LogSheetBody> {
  bool _saving = false;
  bool _showValidation = false;

  @override
  void dispose() {
    for (final controller in widget.controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: LifePalette.of(context).line,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                widget.title,
                style: LifeType.h2(context).copyWith(fontSize: 18),
              ),
              const SizedBox(height: 4),
              Text(
                l10n.healthLogSheetSubtitle,
                style: LifeType.caption(context),
              ),
              const SizedBox(height: LifeTokens.space4),
              ...widget.fields(context, setState),
              if (_showValidation && !widget.validate()) ...[
                const SizedBox(height: 8),
                Text(
                  l10n.healthLogPositiveNumber,
                  style: LifeType.caption(
                    context,
                  ).copyWith(color: LifePalette.of(context).danger),
                ),
              ],
              const SizedBox(height: LifeTokens.space5),
              LifeButton.accent(
                label: l10n.healthLogSave,
                onPressed: _saving ? null : () => _handleSave(context, l10n),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _handleSave(BuildContext context, AppLocalizations l10n) async {
    if (!widget.validate()) {
      setState(() => _showValidation = true);
      return;
    }
    setState(() => _saving = true);

    // Async boşluktan ÖNCE context'e bağlı her şeyi çöz.
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final savedText = l10n.healthLogSavedSnack;
    final failedText = l10n.healthLogFailedSnack;
    final failureColor = LifePalette.of(context).danger;

    try {
      await widget.onSave();
    } catch (_) {
      // L-046 dersi: yazma başarısızsa BAŞARI MESAJI YOK ve sheet
      // KAPANMAZ — kullanıcının girdisi tek nüshadır.
      if (!mounted) return;
      setState(() => _saving = false);
      messenger.showSnackBar(
        SnackBar(content: Text(failedText), backgroundColor: failureColor),
      );
      return;
    }

    if (!mounted) return;
    navigator.pop();
    messenger.showSnackBar(SnackBar(content: Text(savedText)));
  }
}

/// Sayısal alan — sadece rakam ve tek ondalık ayırıcı kabul eder.
Widget _numField(
  TextEditingController controller,
  String label, {
  bool decimal = false,
}) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: TextField(
      controller: controller,
      keyboardType: TextInputType.numberWithOptions(
        decimal: decimal,
        signed: false,
      ),
      inputFormatters: [
        FilteringTextInputFormatter.allow(
          decimal ? RegExp(r'[0-9.,]') : RegExp(r'[0-9]'),
        ),
      ],
      decoration: InputDecoration(labelText: label),
    ),
  );
}

Widget _textField(TextEditingController controller, String label) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: TextField(
      controller: controller,
      decoration: InputDecoration(labelText: label),
    ),
  );
}

/// BOŞ alan → `null` (kullanıcı girmedi) · AYRIŞTIRILAMAYAN → `null`
/// (kullanıcı bir şey yazdı ama sayı değil).
///
/// v2 (adversarial tur, 2026-07-28): eski `_double` her iki durumda da **0**
/// dönüyordu. Formatter birden çok ayırıcıya izin verdiği için `1,5,` ya da
/// `12.5.5` gibi girdiler ayrıştırılamıyor ve makro **0 g** olarak diske
/// yazılıp kullanıcıya "Kaydedildi" deniyordu. "Hiçbir değer TAHMİN EDİLMEZ"
/// iddiasının deliği tam buradaydı: girilen değer yerine 0 yazmak da bir
/// uydurmadır. Artık ayrıştırılamayan girdi kaydı ENGELLER.
double? _parse(TextEditingController c) {
  final t = c.text.trim();
  if (t.isEmpty) return null;
  return double.tryParse(t.replaceAll(',', '.'));
}

/// Test görünürlüğü — `_isUnparseable` özel; sözleşmesi testle sabitlensin.
@visibleForTesting
bool isUnparseableForTest(TextEditingController c) => _isUnparseable(c);

/// Kullanıcı bir şey YAZDI ama sayıya çevrilemiyor mu?
bool _isUnparseable(TextEditingController c) =>
    c.text.trim().isNotEmpty && _parse(c) == null;

/// Boş alan 0 sayılır (kullanıcı girmedi = katkı yok). Ayrıştırılamayan
/// girdi buraya HİÇ ULAŞMAZ — `validate` önce reddeder.
int _int(TextEditingController c) => (_parse(c) ?? 0).round();

double _double(TextEditingController c) => _parse(c) ?? 0;

double? _doubleOrNull(TextEditingController c) => _parse(c);

// ─────────────────────────────────────────────────────────────────────────────
// 1) Antrenman
// ─────────────────────────────────────────────────────────────────────────────

const _workoutTypes = <WorkoutType>[
  WorkoutType.strength,
  WorkoutType.cardio,
  WorkoutType.hiit,
  WorkoutType.flexibility,
  WorkoutType.mobility,
  WorkoutType.sport,
  WorkoutType.other,
];

String workoutTypeLabel(AppLocalizations l10n, WorkoutType type) =>
    switch (type) {
      WorkoutType.strength => l10n.healthTrainingTypeStrength,
      WorkoutType.cardio => l10n.healthTrainingTypeCardio,
      WorkoutType.hiit => l10n.healthTrainingTypeHiit,
      WorkoutType.flexibility => l10n.healthTrainingTypeStretch,
      WorkoutType.mobility => l10n.healthTrainingTypeMobility,
      WorkoutType.sport => l10n.healthTrainingTypeSport,
      WorkoutType.other => l10n.healthTrainingTypeOther,
    };

Future<void> showWorkoutLogSheet(BuildContext context, WidgetRef ref) {
  final nameCtrl = TextEditingController();
  final durationCtrl = TextEditingController();
  final caloriesCtrl = TextEditingController();
  var type = WorkoutType.strength;

  return _showLogSheet(
    context: context,
    title: AppLocalizations.of(context)!.healthLogWorkoutTitle,
    controllers: [nameCtrl, durationCtrl, caloriesCtrl],
    validate: () => _int(durationCtrl) > 0 && !_isUnparseable(caloriesCtrl),
    fields: (ctx, setSheetState) {
      final l10n = AppLocalizations.of(ctx)!;
      return [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final t in _workoutTypes)
              ChoiceChip(
                label: Text(workoutTypeLabel(l10n, t)),
                selected: type == t,
                onSelected: (_) => setSheetState(() => type = t),
              ),
          ],
        ),
        const SizedBox(height: 12),
        _textField(nameCtrl, l10n.healthFieldName),
        _numField(durationCtrl, l10n.healthFieldDurationMin),
        _numField(caloriesCtrl, l10n.healthFieldCaloriesKcal),
      ];
    },
    onSave: () async {
      final name = nameCtrl.text.trim();
      await ref
          .read(healthRepoV2Provider)
          .saveWorkout(
            WorkoutRecord(
              date: DateTime.now(),
              type: type,
              sessionName: name.isEmpty ? null : name,
              durationMinutes: _int(durationCtrl),
              // Boş bırakıldıysa 0 — süreden kalori TAHMİN EDİLMEZ.
              caloriesBurned: _int(caloriesCtrl),
            ),
          );
      ref.invalidate(workoutsProvider);
      ref.invalidate(trainingEntriesProvider);
    },
  );
}

// ─────────────────────────────────────────────────────────────────────────────
// 2) Kardiyo
// ─────────────────────────────────────────────────────────────────────────────

Future<void> showCardioLogSheet(BuildContext context, WidgetRef ref) {
  final activityCtrl = TextEditingController();
  final durationCtrl = TextEditingController();
  final distanceCtrl = TextEditingController();
  final caloriesCtrl = TextEditingController();

  return _showLogSheet(
    context: context,
    title: AppLocalizations.of(context)!.healthLogCardioTitle,
    controllers: [activityCtrl, durationCtrl, distanceCtrl, caloriesCtrl],
    validate: () =>
        activityCtrl.text.trim().isNotEmpty &&
        _int(durationCtrl) > 0 &&
        !_isUnparseable(distanceCtrl) &&
        !_isUnparseable(caloriesCtrl),
    fields: (ctx, _) {
      final l10n = AppLocalizations.of(ctx)!;
      return [
        _textField(activityCtrl, l10n.healthFieldActivityName),
        _numField(durationCtrl, l10n.healthFieldDurationMin),
        _numField(distanceCtrl, l10n.healthFieldDistanceKm, decimal: true),
        _numField(caloriesCtrl, l10n.healthFieldCaloriesKcal),
      ];
    },
    onSave: () async {
      await ref
          .read(healthRepoV2Provider)
          .saveCardioSession(
            CardioRecord(
              date: DateTime.now(),
              activityName: activityCtrl.text.trim(),
              durationMinutes: _int(durationCtrl),
              distanceKm: _doubleOrNull(distanceCtrl),
              caloriesBurned: _int(caloriesCtrl),
            ),
          );
      ref.invalidate(cardioSessionsProvider);
      ref.invalidate(trainingEntriesProvider);
    },
  );
}

// ─────────────────────────────────────────────────────────────────────────────
// 3) Öğün
// ─────────────────────────────────────────────────────────────────────────────

const _mealTypes = <MealType>[
  MealType.breakfast,
  MealType.lunch,
  MealType.dinner,
  MealType.snack,
];

String mealTypeLabel(AppLocalizations l10n, MealType type) => switch (type) {
  MealType.breakfast => l10n.mealBreakfast,
  MealType.lunch => l10n.mealLunch,
  MealType.dinner => l10n.mealDinner,
  MealType.snack => l10n.mealSnack,
  MealType.preworkout => l10n.mealPreWorkout,
  MealType.postworkout => l10n.mealPostWorkout,
};

Future<void> showMealLogSheet(BuildContext context, WidgetRef ref) {
  final nameCtrl = TextEditingController();
  final caloriesCtrl = TextEditingController();
  final proteinCtrl = TextEditingController();
  final carbsCtrl = TextEditingController();
  final fatCtrl = TextEditingController();
  var type = MealType.breakfast;

  return _showLogSheet(
    context: context,
    title: AppLocalizations.of(context)!.healthLogMealTitle,
    controllers: [nameCtrl, caloriesCtrl, proteinCtrl, carbsCtrl, fatCtrl],
    validate: () =>
        _int(caloriesCtrl) > 0 &&
        !_isUnparseable(proteinCtrl) &&
        !_isUnparseable(carbsCtrl) &&
        !_isUnparseable(fatCtrl),
    fields: (ctx, setSheetState) {
      final l10n = AppLocalizations.of(ctx)!;
      return [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final t in _mealTypes)
              ChoiceChip(
                label: Text(mealTypeLabel(l10n, t)),
                selected: type == t,
                onSelected: (_) => setSheetState(() => type = t),
              ),
          ],
        ),
        const SizedBox(height: 12),
        _textField(nameCtrl, l10n.healthFieldName),
        _numField(caloriesCtrl, l10n.healthFieldCaloriesKcal),
        _numField(proteinCtrl, l10n.healthFieldProteinG, decimal: true),
        _numField(carbsCtrl, l10n.healthFieldCarbsG, decimal: true),
        _numField(fatCtrl, l10n.healthFieldFatG, decimal: true),
      ];
    },
    onSave: () async {
      final now = DateTime.now();
      final name = nameCtrl.text.trim();
      // Yalnız ÖĞÜN kaydı yazılır. `HealthDailyLogs` gün toplamı AI
      // günlüğünün yazdığı AYRI bir yüzey; buradan ezmek, kullanıcının AI
      // ile girdiği günlük toplamı yok ederdi (farklı granülerlik).
      await ref
          .read(healthRepoV2Provider)
          .saveNutritionRecord(
            NutritionRecord(
              date: now,
              mealTime: now,
              mealType: type,
              mealName: name.isEmpty ? null : name,
              calories: _int(caloriesCtrl),
              proteinG: _double(proteinCtrl),
              carbsG: _double(carbsCtrl),
              fatG: _double(fatCtrl),
            ),
          );
      ref.invalidate(nutritionRecordsForDateProvider);
      ref.invalidate(nutritionRecordsProvider);
    },
  );
}

// ─────────────────────────────────────────────────────────────────────────────
// 4) Yaşamsal ölçüm
// ─────────────────────────────────────────────────────────────────────────────

/// Kanonik metrik anahtarı → birim. Anahtarlar `kVitalMetricKeys` ile
/// BİREBİR aynı olmalı; aksi hâlde yazılan ölçüm okuyucuya görünmez
/// (L-058'in kök nedeni tam olarak buydu).
const vitalUnits = <String, String>{
  'resting_hr': 'bpm',
  'hrv_rmssd': 'ms',
  'systolic_bp': 'mmHg',
  'diastolic_bp': 'mmHg',
  'spo2': '%',
  'body_temp': '°C',
  'blood_glucose': 'mg/dL',
};

String vitalLabel(AppLocalizations l10n, String metricKey) =>
    switch (metricKey) {
      'resting_hr' => l10n.healthVitalRestingHr,
      'hrv_rmssd' => l10n.healthConnectMetricHrv,
      'systolic_bp' => l10n.healthVitalSystolic,
      'diastolic_bp' => l10n.healthVitalDiastolic,
      'spo2' => l10n.healthVitalBloodOxygen,
      'body_temp' => l10n.healthVitalBodyTemp,
      'blood_glucose' => l10n.healthVitalBloodGlucose,
      _ => metricKey,
    };

Future<void> showVitalLogSheet(BuildContext context, WidgetRef ref) {
  final valueCtrl = TextEditingController();
  var metricKey = kVitalMetricKeys.first;

  return _showLogSheet(
    context: context,
    title: AppLocalizations.of(context)!.healthLogVitalTitle,
    controllers: [valueCtrl],
    validate: () => _double(valueCtrl) > 0,
    fields: (ctx, setSheetState) {
      final l10n = AppLocalizations.of(ctx)!;
      return [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final key in kVitalMetricKeys)
              ChoiceChip(
                label: Text(vitalLabel(l10n, key)),
                selected: metricKey == key,
                onSelected: (_) => setSheetState(() => metricKey = key),
              ),
          ],
        ),
        const SizedBox(height: 12),
        _numField(
          valueCtrl,
          '${l10n.healthFieldValue} (${vitalUnits[metricKey] ?? ''})',
          decimal: true,
        ),
      ];
    },
    onSave: () async {
      await ref
          .read(healthRepoV2Provider)
          .saveBiometric(
            BiometricReading(
              timestamp: DateTime.now(),
              metricKey: metricKey,
              value: _double(valueCtrl),
              unit: vitalUnits[metricKey] ?? '',
            ),
          );
      ref.invalidate(latestVitalsProvider);
    },
  );
}
