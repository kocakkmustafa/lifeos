// v2 LOOP7 WP3 (7.2) — Kronik takip odak ekranı render sözleşmesi: boş
// durumda dürüst boş metinler + 4 kart başlığı, gerçek veri varken gerçek
// sayı/tarih (uydurma metrik yok). Fake/override provider deseni
// test/features/health/health_honesty_test.dart'taki
// `_FakeHealthRepositoryV2` desenini izler.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';

import 'package:lifeos/features/health/data/models/health_timeseries_models.dart';
import 'package:lifeos/features/health/data/models/med_management_model.dart';
import 'package:lifeos/features/health/data/repositories/health_repository_v2.dart';
import 'package:lifeos/features/health/data/repositories/meds_management_repository.dart';
import 'package:lifeos/features/health/providers/health_management_providers.dart';
import 'package:lifeos/features/health/providers/health_providers_v2.dart';
import 'package:lifeos/features/health/screens/bloodwork/bloodwork_screen.dart'
    show bloodworkEntriesProvider;
import 'package:lifeos/features/health/screens/chronic_care_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';

/// Minimal in-memory [HealthRepositoryV2] fake scoped to this file (mirrors
/// the fake in health_honesty_test.dart). Every read defaults to
/// empty/null; [bodyMeasurements]/[bloodTests] can be seeded per test.
class _FakeHealthRepositoryV2 implements HealthRepositoryV2 {
  _FakeHealthRepositoryV2({this.bodyMeasurements = const []});

  final List<BodyMeasurementRecord> bodyMeasurements;

  @override
  Future<List<BodyMeasurementRecord>> getBodyMeasurements(
    DateTime from,
    DateTime to,
  ) async => bodyMeasurements;
  @override
  Future<void> saveBodyMeasurement(BodyMeasurementRecord record) async {}

  @override
  Future<List<BloodTestRecord>> getBloodTests() async => const [];
  @override
  Future<void> saveBloodTest(BloodTestRecord record) async {}
  @override
  Future<void> deleteBloodTest(String id) async {}

  @override
  Future<List<WorkoutRecord>> getWorkouts(DateTime from, DateTime to) async =>
      const [];
  @override
  Future<void> saveWorkout(WorkoutRecord record) async {}
  @override
  Future<void> deleteWorkout(String id) async {}

  @override
  Future<List<CardioRecord>> getCardioSessions(
    DateTime from,
    DateTime to,
  ) async => const [];
  @override
  Future<void> saveCardioSession(CardioRecord record) async {}

  @override
  Future<List<NutritionRecord>> getNutritionRecords(DateTime date) async =>
      const [];
  @override
  Future<List<NutritionRecord>> getNutritionRange(
    DateTime from,
    DateTime to,
  ) async => const [];
  @override
  Future<void> saveNutritionRecord(NutritionRecord record) async {}
  @override
  Future<void> deleteNutritionRecord(String id) async {}

  @override
  Future<List<MedicalDocument>> getMedicalDocuments() async => const [];
  @override
  Future<void> saveMedicalDocument(MedicalDocument doc) async {}
  @override
  Future<void> deleteMedicalDocument(String id) async {}

  @override
  Future<List<MedicationRecord>> getMedications() async => const [];
  @override
  Future<void> saveMedication(MedicationRecord record) async {}
  @override
  Future<void> deleteMedication(String id) async {}

  @override
  Future<RoutineCompletionRecord?> getRoutineCompletion(DateTime date) async =>
      null;
  @override
  Future<List<RoutineCompletionRecord>> getRoutineRange(
    DateTime from,
    DateTime to,
  ) async => const [];
  @override
  Future<void> saveRoutineCompletion(RoutineCompletionRecord record) async {}

  @override
  Future<List<MoodRecord>> getMoodRecords(DateTime from, DateTime to) async =>
      const [];
  @override
  Future<void> saveMoodRecord(MoodRecord record) async {}

  @override
  Future<List<BiometricReading>> getBiometrics(
    String metricKey,
    DateTime from,
    DateTime to,
  ) async => const [];
  @override
  Future<void> saveBiometric(BiometricReading reading) async {}

  @override
  Future<List<DailyHealthSnapshot>> getHealthSnapshots(
    DateTime from,
    DateTime to,
  ) async => const [];
  @override
  Future<void> saveHealthSnapshot(DailyHealthSnapshot snapshot) async {}
}

/// Fake [MedsManagementRepository] — subclasses the concrete repo (its
/// methods aren't abstract) so `medsManagementProvider`'s notifier loads a
/// fixed in-memory list instead of touching Hive.
class _FakeMedsManagementRepository extends MedsManagementRepository {
  _FakeMedsManagementRepository(this._items);
  final List<MedManagementModel> _items;

  @override
  List<MedManagementModel> load() => _items;

  @override
  Future<void> saveAll(List<MedManagementModel> items) async {}
}

MedManagementModel _med(String id, {required bool isActive}) {
  final now = DateTime.now();
  return MedManagementModel(
    id: id,
    name: 'Med $id',
    type: 'med',
    dose: '10mg',
    isActive: isActive,
    createdAt: now,
    updatedAt: now,
  );
}

void main() {
  Future<void> pumpScreen(
    WidgetTester tester, {
    required List<MedManagementModel> meds,
    List<BodyMeasurementRecord> bodyMeasurements = const [],
    // Tahlil kartının GERÇEK kaynağı bloodworkEntriesProvider'dır (ham
    // {markerId, value, date} map'leri) — bloodTests/getBloodTests değil
    // (o depo hiç yazılmıyor; mühür-öncesi düzeltme).
    List<Map<String, dynamic>> bloodworkEntries = const [],
  }) async {
    tester.view.physicalSize = const Size(1170, 3200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          medsManagementRepoProvider.overrideWithValue(
            _FakeMedsManagementRepository(meds),
          ),
          healthRepoV2Provider.overrideWithValue(
            _FakeHealthRepositoryV2(bodyMeasurements: bodyMeasurements),
          ),
          bloodworkEntriesProvider.overrideWith(
            (ref) async => bloodworkEntries,
          ),
        ],
        child: const MaterialApp(
          locale: Locale('tr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: ChronicCareScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets(
    'boş veride 4 kart başlığı + dürüst boş metinler görünür (uydurma sayı yok)',
    (tester) async {
      await pumpScreen(tester, meds: const []);
      final l10n = await AppLocalizations.delegate.load(const Locale('tr'));

      // 4 gerçek-veri kartının başlığı.
      expect(find.text(l10n.healthMedsSupplementMenu), findsOneWidget);
      expect(find.text(l10n.healthBodyMenu), findsOneWidget);
      expect(find.text(l10n.healthBloodworkMenu), findsOneWidget);
      expect(find.text(l10n.healthTimelineMenu), findsOneWidget);

      // Dürüst boş-durum metinleri — uydurma "0 ilaç" gibi sayı yok.
      expect(find.text(l10n.chronicEmptyMeds), findsOneWidget);
      expect(find.text(l10n.chronicEmptyMeasurements), findsOneWidget);
      expect(find.text(l10n.chronicEmptyBloodwork), findsOneWidget);
    },
  );

  testWidgets('gerçek veri varken gerçek aktif ilaç sayısı görünür', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      meds: [
        _med('m1', isActive: true),
        _med('m2', isActive: true),
        _med('m3', isActive: false), // pasif — sayıma girmemeli
      ],
    );
    final l10n = await AppLocalizations.delegate.load(const Locale('tr'));

    expect(find.text(l10n.chronicMedsCount('2')), findsOneWidget);
    expect(find.text(l10n.chronicEmptyMeds), findsNothing);
  });

  testWidgets('gerçek veri varken son ölçüm tarihi görünür', (tester) async {
    final older = DateTime(2026, 1, 5);
    final newer = DateTime(2026, 3, 20);
    await pumpScreen(
      tester,
      meds: const [],
      bodyMeasurements: [
        BodyMeasurementRecord(id: 'b1', date: older, waistCm: 80),
        BodyMeasurementRecord(id: 'b2', date: newer, waistCm: 78),
      ],
    );
    final l10n = await AppLocalizations.delegate.load(const Locale('tr'));

    expect(
      find.text(l10n.chronicMeasurementsLast(DateFormat.yMMMd().format(newer))),
      findsOneWidget,
    );
    expect(find.text(l10n.chronicEmptyMeasurements), findsNothing);
  });

  testWidgets('gerçek veri varken tahlil sayısı + son tarih görünür', (
    tester,
  ) async {
    final older = DateTime(2025, 11, 1);
    final newer = DateTime(2026, 2, 14);
    await pumpScreen(
      tester,
      meds: const [],
      bloodworkEntries: [
        {'markerId': 'glucose', 'value': 92.0, 'date': older.toIso8601String()},
        {'markerId': 'ldl', 'value': 110.0, 'date': newer.toIso8601String()},
      ],
    );
    final l10n = await AppLocalizations.delegate.load(const Locale('tr'));

    expect(
      find.text(
        l10n.chronicBloodworkSummary('2', DateFormat.yMMMd().format(newer)),
      ),
      findsOneWidget,
    );
    expect(find.text(l10n.chronicEmptyBloodwork), findsNothing);
  });
}
