import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import 'package:lifeos/features/health/data/models/health_timeseries_models.dart';
import 'package:lifeos/features/health/providers/health_detail_providers.dart';
import 'package:lifeos/features/health/providers/health_management_providers.dart';
import 'package:lifeos/features/health/providers/health_providers_v2.dart';
import 'package:lifeos/features/health/screens/bloodwork/bloodwork_catalog.dart';
import 'package:lifeos/features/health/screens/bloodwork/bloodwork_screen.dart';
import 'package:lifeos/features/health/widgets/health_log_sheets.dart';
import 'package:lifeos/features/health/widgets/health_connect_card.dart';
import 'package:lifeos/features/health/widgets/health_hero.dart';
import 'package:lifeos/features/today/widgets/life_main_tabs.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/hub_sheet.dart';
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

/// `healthPillMacros` parameters are generated in placeholder-name order:
/// carbs, fat, protein. Keep the repository fields tied to those names.
String healthPillMacroDetail(AppLocalizations l10n, NutritionRecord record) =>
    l10n.healthPillMacros(
      record.carbsG.round(),
      record.fatG.round(),
      record.proteinG.round(),
    );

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
          const HealthHero(),
          const SizedBox(height: LifeTokens.space5),
          // Apple Health / Health Connect — primary feature yüzeyi (2.5.1).
          // Panonun en üstünde, herkesin (ve reviewer'ın) ilk gördüğü yer.
          const HealthConnectCard(),
          const SizedBox(height: 6),
          // 7.4 "telefonun yeter" anlatısı — HealthConnectCard'ın hemen
          // altında kısa dürüst varyant (uzun anlatı onboarding'de).
          Text(
            AppLocalizations.of(context)!.healthPhoneEnough,
            style: LifeType.caption(context).copyWith(
              fontSize: 11.5,
              color: LifePalette.of(context).inkTertiary,
            ),
          ),
          const SizedBox(height: 4),
          // 10.3 gizlilik cümle #2 — hassas sağlık izni öncesi güvence;
          // healthPhoneEnough ("cihazın yeter") ile ÇAKIŞMAZ, veri-nerede-
          // yaşar sorusunu ayrıca yanıtlar; yan yana anlamlı durur.
          Text(
            AppLocalizations.of(context)!.privacyHook2,
            style: LifeType.caption(context).copyWith(
              fontSize: 11.5,
              color: LifePalette.of(context).inkTertiary,
            ),
          ),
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

  /// 0 — Bugün: today's real meal records must not disappear behind an
  /// unconditional empty state while the Nutrition pill shows them.
  List<Widget> _todayTimeline() {
    final l10n = AppLocalizations.of(context)!;
    final async = ref.watch(nutritionRecordsProvider);
    return async.when(
      loading: () => const [LinearProgressIndicator(minHeight: 2)],
      error: (_, _) => _emptyPill(l10n.healthEmptyToday, Icons.today_outlined),
      data: (records) => records.isEmpty
          ? _emptyPill(l10n.healthEmptyToday, Icons.today_outlined)
          : _nutritionRows(records, l10n),
    );
  }

  /// Pill satırlarında yerel-duyarlı kısa tarih (dil sızıntısı yok).
  String _pillDate(DateTime d) =>
      DateFormat.Md(Localizations.localeOf(context).toString()).format(d);

  // v2 B1 (denetim 2026-07-29): bu pill fonksiyonları KOŞULSUZ boş-durum
  // döndürüyordu — kullanıcı kayıt girmiş olsa bile hub hep boş görünüyordu;
  // gerçek veri yalnız şablon akışından ulaşılan detay ekranlarındaydı.
  // Artık kanonik provider'lar okunur; boş durum yalnız GERÇEKTEN veri
  // yokken çizilir.

  /// 1 — Antrenman: gerçek antrenman + kardiyo kayıtları (L-051 yazarları).
  List<Widget> _workoutList() {
    final l10n = AppLocalizations.of(context)!;
    final async = ref.watch(trainingEntriesProvider);
    return async.when(
      loading: () => const [LinearProgressIndicator(minHeight: 2)],
      error: (_, e) =>
          _emptyPill(l10n.healthEmptyWorkout, Icons.fitness_center),
      data: (entries) {
        if (entries.isEmpty) {
          return _emptyPill(l10n.healthEmptyWorkout, Icons.fitness_center);
        }
        final shown = entries.take(14).toList();
        return [
          for (var i = 0; i < shown.length; i++)
            TimelineRow(
              time: _pillDate(shown[i].date),
              title: shown[i].title.isEmpty
                  ? (shown[i].isCardio
                        ? l10n.healthTrainingTypeCardio
                        : l10n.healthTrainingTypeStrength)
                  : shown[i].title,
              trailing: l10n.healthPillMinutesKcal(
                shown[i].durationMinutes,
                shown[i].caloriesBurned,
              ),
              showBottomBorder: i == shown.length - 1,
            ),
        ];
      },
    );
  }

  /// 2 — Beslenme: gerçek öğün kayıtları + makrolar (L-051 yazarı).
  List<Widget> _nutritionList() {
    final l10n = AppLocalizations.of(context)!;
    final async = ref.watch(nutritionRecordsProvider);
    return async.when(
      loading: () => const [LinearProgressIndicator(minHeight: 2)],
      error: (_, e) =>
          _emptyPill(l10n.healthEmptyNutrition, Icons.restaurant_menu),
      data: (records) => records.isEmpty
          ? _emptyPill(l10n.healthEmptyNutrition, Icons.restaurant_menu)
          : _nutritionRows(records, l10n),
    );
  }

  List<Widget> _nutritionRows(
    List<NutritionRecord> records,
    AppLocalizations l10n,
  ) {
    final shown = [...records]..sort((a, b) => b.date.compareTo(a.date));
    final visible = shown.take(14).toList();
    return [
      for (var i = 0; i < visible.length; i++)
        TimelineRow(
          time: _pillDate(visible[i].date),
          title: (visible[i].mealName?.isNotEmpty ?? false)
              ? visible[i].mealName!
              : mealTypeLabel(l10n, visible[i].mealType),
          detail: healthPillMacroDetail(l10n, visible[i]),
          trailing: '${visible[i].calories} kcal',
          showBottomBorder: i == visible.length - 1,
        ),
    ];
  }

  /// 3 — Uyku: GERÇEK uyku kayıtları (son 14 gün).
  ///
  /// ⚠️ Bu pill 2026-07-29 turunda önce "yazarı yok" diye işaretlenmişti;
  /// adversarial denetim iddiayı ÇÜRÜTTÜ — üç canlı yazar var ve veri Home
  /// ekranında zaten görünüyordu (bkz. `sleepEntriesProvider` notu).
  List<Widget> _sleepList() {
    final l10n = AppLocalizations.of(context)!;
    final entries = ref.watch(sleepEntriesProvider);
    if (entries.isEmpty) {
      return _emptyPill(l10n.healthEmptySleep, Icons.bedtime_outlined);
    }
    return [
      for (var i = 0; i < entries.length; i++)
        TimelineRow(
          time: _pillDate(entries[i].date),
          title: l10n.healthPillSleepDuration(
            (entries[i].value / 60).floor(),
            (entries[i].value % 60).round(),
          ),
          showBottomBorder: i == entries.length - 1,
        ),
    ];
  }

  /// 4 — Stres: hızlı stres skoru girişi + son kayıtlar.
  List<Widget> _stressInput(BuildContext context) {
    return [
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: LifePalette.of(context).bgInset,
          borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
          border: Border.all(color: LifePalette.of(context).line),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppLocalizations.of(context)!.healthStressNowLevel,
              style: LifeType.sectionLabel(context),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Text(
                  _stressLevel.toStringAsFixed(0),
                  style: LifeType.numLarge(context).copyWith(fontSize: 36),
                ),
                const SizedBox(width: 8),
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Text(
                    '/ 10',
                    style: LifeType.caption(
                      context,
                    ).copyWith(color: LifePalette.of(context).inkTertiary),
                  ),
                ),
              ],
            ),
            Slider(
              value: _stressLevel,
              min: 0,
              max: 10,
              divisions: 10,
              activeColor: LifePalette.of(context).accent,
              inactiveColor: LifePalette.of(context).line,
              onChanged: (v) => setState(() => _stressLevel = v),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  AppLocalizations.of(context)!.healthStressCalm,
                  style: LifeType.caption(context),
                ),
                Text(
                  AppLocalizations.of(context)!.healthStressVeryHigh,
                  style: LifeType.caption(context),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: LifeButton.accent(
                label: AppLocalizations.of(context)!.healthStressSaveNow,
                onPressed: () => _saveStress(context),
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: LifeTokens.space4),
      Text(
        AppLocalizations.of(context)!.healthLast24Hours,
        style: LifeType.sectionLabel(context),
      ),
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
    await ref
        .read(healthRepoV2Provider)
        .saveBiometric(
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

  /// 5 — İlaç & supplement: kullanıcının tanımladığı AKTİF ilaç/takviyeler
  /// (yazar: /health/meds/manage — MedsManagementNotifier).
  List<Widget> _medicationList() {
    final l10n = AppLocalizations.of(context)!;
    final meds = ref.watch(medsManagementProvider);
    if (meds.isLoading) {
      return const [LinearProgressIndicator(minHeight: 2)];
    }
    final active = meds.items.where((m) => m.isActive).toList();
    if (active.isEmpty) {
      return _emptyPill(l10n.healthEmptyMedication, Icons.medication_outlined);
    }
    return [
      for (var i = 0; i < active.length; i++)
        TimelineRow(
          time: '${i + 1}',
          title: active[i].name,
          detail: active[i].dose.isEmpty ? null : active[i].dose,
          showBottomBorder: i == active.length - 1,
        ),
    ];
  }

  /// 6 — Ölçüm: kilo/yağ/bel ölçüm girişi + geçmiş.
  List<Widget> _measurementInput(BuildContext context) {
    return [
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: LifePalette.of(context).bgInset,
          borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
          border: Border.all(color: LifePalette.of(context).line),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppLocalizations.of(context)!.healthNewMeasurement,
              style: LifeType.sectionLabel(context),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _measurementType,
              decoration: InputDecoration(
                labelText: AppLocalizations.of(context)!.healthMeasurementType,
                labelStyle: LifeType.caption(context),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              items: [
                DropdownMenuItem(
                  value: _mtWeight,
                  child: Text(
                    AppLocalizations.of(context)!.healthMeasureWeight,
                  ),
                ),
                DropdownMenuItem(
                  value: _mtBodyFat,
                  child: Text(
                    AppLocalizations.of(context)!.healthMeasureBodyFat,
                  ),
                ),
                DropdownMenuItem(
                  value: _mtWaist,
                  child: Text(AppLocalizations.of(context)!.healthMeasureWaist),
                ),
                DropdownMenuItem(
                  value: _mtHips,
                  child: Text(AppLocalizations.of(context)!.healthMeasureHip),
                ),
                DropdownMenuItem(
                  value: _mtChest,
                  child: Text(AppLocalizations.of(context)!.healthMeasureChest),
                ),
                DropdownMenuItem(
                  value: _mtArm,
                  child: Text(AppLocalizations.of(context)!.healthMeasureArm),
                ),
              ],
              onChanged: (v) {
                if (v != null) setState(() => _measurementType = v);
              },
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _measurementController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                labelText: AppLocalizations.of(context)!.healthValueLabel,
                hintText: AppLocalizations.of(context)!.healthValueHintExample,
                labelStyle: LifeType.caption(context),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: LifeButton.accent(
                label: AppLocalizations.of(context)!.healthSaveButton,
                onPressed: () => _saveMeasurement(context),
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: LifeTokens.space4),
      Text(
        AppLocalizations.of(context)!.healthRecentMeasurements,
        style: LifeType.sectionLabel(context),
      ),
      const SizedBox(height: 8),
      // v2 L-043: burası KOŞULSUZ `EmptyState` idi. Hemen üstündeki form
      // ölçümü GERÇEKTEN kaydediyor ("kaydedildi" snackbar'ı da doğruydu) ama
      // "Son ölçümler" bölümü hiçbir zaman dolmuyordu → kullanıcı kaydının
      // gittiğini sanıyordu. Aynı sınıf: veri yazılıyor, yüzey göstermiyor.
      _recentMeasurements(context),
    ];
  }

  /// Kullanıcının gerçekten kaydettiği son ölçümler (kilo / yağ oranı +
  /// çevre ölçümü). Boşsa dürüst boş durum.
  Widget _recentMeasurements(BuildContext context) {
    final snapshotAsync = ref.watch(bodyCompositionSnapshotProvider);
    final locale = Localizations.localeOf(context).toString();
    final decimal = NumberFormat.decimalPattern(locale)
      ..maximumFractionDigits = 1;

    return snapshotAsync.when(
      loading: () => LinearProgressIndicator(
        color: LifePalette.of(context).accent,
        minHeight: 2,
      ),
      error: (e, _) => EmptyState(
        message: AppLocalizations.of(context)!.healthEmptyMeasurementHistory,
        icon: Icons.straighten_outlined,
      ),
      data: (snapshot) {
        if (!snapshot.hasData) {
          return EmptyState(
            message: AppLocalizations.of(
              context,
            )!.healthEmptyMeasurementHistory,
            icon: Icons.straighten_outlined,
          );
        }
        final l10n = AppLocalizations.of(context)!;
        final m = snapshot.measurement;
        // Kaydedilebilen ALTI türün altısı da gösterilir. Önceki sürüm
        // yalnız kilo/yağ/bel çiziyordu: yalnız göğüs ölçüsü giren kullanıcı
        // "veri var" durumundaydı ama tek bir satır bile göremiyordu.
        final rows = <(String, String)>[
          if (snapshot.weightKg != null)
            (l10n.healthStatWeight, '${decimal.format(snapshot.weightKg)} kg'),
          if (snapshot.bodyFatPct != null)
            (l10n.healthStatFat, '${decimal.format(snapshot.bodyFatPct)}%'),
          if (m?.waistCm != null)
            (l10n.healthMeasureWaist, '${decimal.format(m!.waistCm)} cm'),
          if (m?.hipsCm != null)
            (l10n.healthMeasureHip, '${decimal.format(m!.hipsCm)} cm'),
          if (m?.chestCm != null)
            (l10n.healthMeasureChest, '${decimal.format(m!.chestCm)} cm'),
          if (m?.leftArmCm != null)
            (l10n.healthMeasureArm, '${decimal.format(m!.leftArmCm)} cm'),
        ];
        // Ölçüm TARİHİ zorunlu: bu bölüm "en son" kaydı gösteriyor ve
        // pencere 2020'ye kadar açık. Tarihsiz gösterilen aylar öncesi bir
        // kilo/bel değeri GÜNCEL sanılır.
        final latestDate = snapshot.measurement?.date;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (int i = 0; i < rows.length; i++)
              MetricRow(
                label: rows[i].$1,
                value: rows[i].$2,
                showTopBorder: i == 0,
              ),
            if (latestDate != null) ...[
              const SizedBox(height: 6),
              Text(
                l10n.healthBodyCompLatest(
                  DateFormat.yMMMd(locale).format(latestDate),
                ),
                style: LifeType.caption(
                  context,
                ).copyWith(color: LifePalette.of(context).inkTertiary),
              ),
            ],
          ],
        );
      },
    );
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
        await repo.saveBiometric(
          BiometricReading(
            timestamp: now,
            metricKey: 'weight',
            value: value,
            unit: 'kg',
          ),
        );
      case _mtBodyFat:
        await repo.saveBiometric(
          BiometricReading(
            timestamp: now,
            metricKey: 'body_fat',
            value: value,
            unit: '%',
          ),
        );
      case _mtWaist:
        await repo.saveBodyMeasurement(
          BodyMeasurementRecord(date: now, waistCm: value),
        );
      case _mtHips:
        await repo.saveBodyMeasurement(
          BodyMeasurementRecord(date: now, hipsCm: value),
        );
      case _mtChest:
        await repo.saveBodyMeasurement(
          BodyMeasurementRecord(date: now, chestCm: value),
        );
      case _mtArm:
        await repo.saveBodyMeasurement(
          BodyMeasurementRecord(date: now, leftArmCm: value),
        );
    }

    ref.invalidate(bodyMeasurementsProvider);
    if (!mounted) return;
    _measurementController.clear();
    messenger.showSnackBar(
      SnackBar(content: Text(l10n.healthMeasurementSavedSnack(typeLabel, raw))),
    );
  }

  /// 7 — Kan tahlili: kullanıcının GERÇEKTEN girdiği belirteç kayıtları
  /// (yazar: /health/bloodwork/entry → `bloodwork_entries`). Bilinmeyen
  /// belirteç/bozuk kayıt atlanır — uydurulmaz.
  List<Widget> _bloodworkList() {
    final l10n = AppLocalizations.of(context)!;
    final async = ref.watch(bloodworkEntriesProvider);
    return async.when(
      loading: () => const [LinearProgressIndicator(minHeight: 2)],
      error: (_, e) =>
          _emptyPill(l10n.healthEmptyBloodwork, Icons.science_outlined),
      data: (entries) {
        final parsed = <({DateTime date, String title, String trailing})>[];
        for (final e in entries) {
          final markerId = e['markerId']?.toString();
          final date = DateTime.tryParse(e['date']?.toString() ?? '');
          final value = e['value'];
          if (markerId == null || date == null || value == null) continue;
          final marker = findMarker(markerId);
          parsed.add((
            date: date,
            title: marker?.name ?? markerId,
            trailing: '$value ${marker?.unit ?? ''}'.trim(),
          ));
        }
        if (parsed.isEmpty) {
          return _emptyPill(l10n.healthEmptyBloodwork, Icons.science_outlined);
        }
        parsed.sort((a, b) => b.date.compareTo(a.date));
        final visible = parsed.take(14).toList();
        return [
          for (var i = 0; i < visible.length; i++)
            TimelineRow(
              time: _pillDate(visible[i].date),
              title: visible[i].title,
              trailing: visible[i].trailing,
              showBottomBorder: i == visible.length - 1,
            ),
        ];
      },
    );
  }

  // ════════════════════════════════════════════════════════════════════
  // "Rutin / log ekle" tek buton bottom sheet — tüm hub'lar burada.
  // ════════════════════════════════════════════════════════════════════

  void _openHubSheet(BuildContext context) {
    showHubSheet(
      context,
      title: AppLocalizations.of(context)!.healthHubSheetTitle,
      subtitle: AppLocalizations.of(context)!.healthHubSheetSubtitle,
      children: [
        // 1. HIZLI LOG
        Text(
          AppLocalizations.of(context)!.healthQuickLog,
          style: LifeType.sectionLabel(context),
        ),
        const SizedBox(height: 8),
        HubSheetRow(
          icon: Icons.add_chart_outlined,
          title: AppLocalizations.of(context)!.healthAddActivity,
          subtitle: AppLocalizations.of(context)!.healthAddActivitySub,
          route: '/quick-add',
        ),
        // v2 B1 (denetim 2026-07-29): LOG ekranlarına doğrudan giriş —
        // eskiden tek ulaşım yolu şablon-uygulama otomatik yönlendirmesiydi;
        // şablon kullanmayan kullanıcı bu ekranları hiç göremiyordu.
        HubSheetRow(
          icon: Icons.fitness_center,
          title: AppLocalizations.of(context)!.healthHubWorkoutLogTitle,
          subtitle: AppLocalizations.of(context)!.healthHubWorkoutLogSub,
          route: '/health/workout',
        ),
        HubSheetRow(
          icon: Icons.restaurant_menu,
          title: AppLocalizations.of(context)!.healthHubNutritionLogTitle,
          subtitle: AppLocalizations.of(context)!.healthHubNutritionLogSub,
          route: '/health/nutrition',
        ),

        const SizedBox(height: LifeTokens.space5),

        // 2. HAZIR ŞABLONLAR
        Text(
          AppLocalizations.of(context)!.healthReadyTemplates,
          style: LifeType.sectionLabel(context),
        ),
        const SizedBox(height: 8),
        HubSheetRow(
          icon: Icons.fitness_center,
          title: AppLocalizations.of(context)!.healthWorkoutPrograms,
          subtitle: AppLocalizations.of(context)!.healthWorkoutProgramsSub,
          route: '/templates/library/workout',
        ),
        HubSheetRow(
          icon: Icons.restaurant_menu,
          title: AppLocalizations.of(context)!.healthNutritionPlans,
          subtitle: AppLocalizations.of(context)!.healthNutritionPlansSub,
          route: '/templates/library/nutrition',
        ),
        // v2 L-021 triyajı (kurucu onayı) — BAĞLANDI. İki ekran yazılmıştı ama
        // hiçbir UI kaynağı yoktu: `/today/health/meds` (ilaç takibi) ve
        // `/today/health/program/stretch` (esneme programı).
        HubSheetRow(
          icon: Icons.medical_services_outlined,
          title: AppLocalizations.of(context)!.healthHubMedsTitle,
          subtitle: AppLocalizations.of(context)!.healthHubMedsSub,
          route: '/today/health/meds',
        ),
        HubSheetRow(
          icon: Icons.self_improvement,
          title: AppLocalizations.of(context)!.healthHubStretchTitle,
          subtitle: AppLocalizations.of(context)!.healthHubStretchSub,
          route: '/today/health/program/stretch',
        ),
        HubSheetRow(
          icon: Icons.medication,
          title: AppLocalizations.of(context)!.healthSupplementStacks,
          subtitle: AppLocalizations.of(context)!.healthSupplementStacksSub,
          route: '/templates/library/supplement',
        ),

        const SizedBox(height: LifeTokens.space5),

        // 3. YÖNETİM
        Text(
          AppLocalizations.of(context)!.healthManagement,
          style: LifeType.sectionLabel(context),
        ),
        const SizedBox(height: 8),
        HubSheetRow(
          icon: Icons.directions_run,
          title: AppLocalizations.of(context)!.healthTrainingManagementMenu,
          subtitle: AppLocalizations.of(
            context,
          )!.healthTrainingManagementMenuSub,
          route: '/health/training/manage',
        ),
        HubSheetRow(
          icon: Icons.local_dining,
          title: AppLocalizations.of(context)!.healthNutritionManagementMenu,
          subtitle: AppLocalizations.of(
            context,
          )!.healthNutritionManagementMenuSub,
          route: '/health/nutrition/manage',
        ),
        HubSheetRow(
          icon: Icons.healing,
          title: AppLocalizations.of(context)!.healthMedsSupplementMenu,
          subtitle: AppLocalizations.of(context)!.healthMedsSupplementMenuSub,
          route: '/health/meds/manage',
        ),
        HubSheetRow(
          icon: Icons.repeat,
          title: AppLocalizations.of(context)!.healthRoutinesMenu,
          subtitle: AppLocalizations.of(context)!.healthRoutinesMenuSub,
          route: '/health/routines/manage',
        ),
        HubSheetRow(
          icon: Icons.timeline_outlined,
          title: AppLocalizations.of(context)!.healthTimelineMenu,
          subtitle: AppLocalizations.of(context)!.healthTimelineMenuSub,
          route: '/health/timeline',
        ),
        HubSheetRow(
          icon: Icons.biotech_outlined,
          title: AppLocalizations.of(context)!.healthBiologyMenu,
          subtitle: AppLocalizations.of(context)!.healthBiologyMenuSub,
          route: '/health/biology',
        ),
        HubSheetRow(
          icon: Icons.straighten,
          title: AppLocalizations.of(context)!.healthBodyMenu,
          subtitle: AppLocalizations.of(context)!.healthBodyMenuSub,
          route: '/health/body-measurements',
        ),
        HubSheetRow(
          icon: Icons.health_and_safety_outlined,
          title: AppLocalizations.of(context)!.healthChronicRowTitle,
          subtitle: AppLocalizations.of(context)!.healthChronicRowSub,
          route: '/health/chronic',
        ),
        HubSheetRow(
          icon: Icons.science_outlined,
          title: AppLocalizations.of(context)!.healthBloodworkMenu,
          subtitle: AppLocalizations.of(context)!.healthBloodworkMenuSub,
          route: '/health/bloodwork',
        ),
        HubSheetRow(
          icon: Icons.monitor_heart_outlined,
          title: AppLocalizations.of(context)!.healthWellnessScoreMenu,
          subtitle: AppLocalizations.of(context)!.healthWellnessScoreMenuSub,
          route: '/health/score-detail',
        ),
        HubSheetRow(
          icon: Icons.spa_outlined,
          title: AppLocalizations.of(context)!.healthRecoveryMenu,
          subtitle: AppLocalizations.of(context)!.healthRecoveryMenuSub,
          route: '/health/recovery',
        ),
        HubSheetRow(
          icon: Icons.psychology,
          title: AppLocalizations.of(context)!.healthStressAnalyticsMenu,
          subtitle: AppLocalizations.of(context)!.healthStressAnalyticsMenuSub,
          route: '/health/stress-analytics',
        ),
        HubSheetRow(
          icon: Icons.quiz_outlined,
          title: AppLocalizations.of(context)!.healthPss10Menu,
          subtitle: AppLocalizations.of(context)!.healthPss10MenuSub,
          route: '/health/pss10',
        ),
        HubSheetRow(
          icon: Icons.insights_outlined,
          title: AppLocalizations.of(context)!.healthAnalyticsScreenTitle,
          subtitle: AppLocalizations.of(context)!.healthAnalyticsMenuSub,
          route: '/health/analytics',
          isLast: true,
        ),
      ],
    );
  }
}
