import 'dart:io';

import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/application/services/onboarding_service.dart';
import 'package:lifeos/core/error/app_failure.dart';
import 'package:lifeos/core/error/app_failure_message.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/services/category_providers.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/data/repositories/onboarding_repository.dart';
import 'package:lifeos/domain/compute/health/health_compute_service.dart';
import 'package:lifeos/features/backup_restore/presentation/backup_restore_provider.dart';
import 'package:lifeos/features/export/presentation/export_providers.dart';
import 'package:lifeos/features/health/data/models/med_management_model.dart';
import 'package:lifeos/features/health/data/models/nutrition_plan_model.dart';
import 'package:lifeos/features/health/data/models/training_program_model.dart';
import 'package:lifeos/features/health/data/repositories/meds_management_repository.dart';
import 'package:lifeos/features/health/data/repositories/nutrition_management_repository.dart';
import 'package:lifeos/features/health/data/repositories/training_management_repository.dart';
import 'package:lifeos/features/health/integrations/health_platform_service.dart';
import 'package:lifeos/features/health/integrations/health_sync_provider.dart';
import 'package:lifeos/features/health/providers/health_management_providers.dart';
import 'package:lifeos/features/journal/domain/models/journal_entry.dart';
import 'package:lifeos/features/journal/domain/providers/journal_provider.dart';
import 'package:lifeos/features/life/data/repositories/quarterly_plan_repository.dart';
import 'package:lifeos/features/life/providers/quarterly_plan_provider.dart';
import 'package:lifeos/features/onboarding/onboarding_providers.dart';
import 'package:lifeos/features/onboarding/presentation/providers/health_onboarding_provider.dart';
import 'package:lifeos/l10n/app_localizations.dart';

// LIFE-177e: state-level "no raw string" tests for every provider that moved
// to AppFailure. Each one throws a fake exception whose text must not appear in
// the state's own text or the mapper message, and must stay in `cause`.
const _raw = 'RAW_BOOM_9921_internal_path';

AppLocalizations get _en => lookupAppLocalizations(const Locale('en'));

/// The failure never carries the raw text in its own string or in the mapper
/// message; only [AppFailure.detail] ("Details" field) keeps it.
void _expectMappedOnly(AppFailure? failure) {
  expect(failure, isNotNull);
  expect(failure.toString(), isNot(contains(_raw)));
  expect(appFailureMessage(_en, failure!).toString(), isNot(contains(_raw)));
  expect(appFailureMessage(_en, failure).what, isNotEmpty);
  expect(failure.detail, contains(_raw));
}

class _ThrowingMeds extends MedsManagementRepository {
  @override
  List<MedManagementModel> load() => throw StateError(_raw);
}

class _ThrowingNutrition extends NutritionManagementRepository {
  @override
  List<NutritionPlanModel> load() => throw StateError(_raw);
}

class _ThrowingTraining extends TrainingManagementRepository {
  @override
  List<TrainingProgramModel> load() => throw StateError(_raw);
}

class _ThrowingPlanRepo extends QuarterlyPlanRepository {
  @override
  Future<void> ensureBoxOpen() async => throw StateError(_raw);
}

class _ThrowingOnboardingRepo extends Fake implements OnboardingRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw StateError(_raw);
}

class _ThrowingOnboardingService extends Fake implements OnboardingService {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw StateError(_raw);
}

class _ThrowingHealth extends HealthPlatformServiceStub {
  @override
  Future<bool> isAvailable() async => false;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('plain notifiers', () {
    test('medications: load failure -> failure, raw only in cause', () {
      final n = MedsManagementNotifier(_ThrowingMeds());
      expect(n.state.error, isA<AppFailure>());
      _expectMappedOnly(n.state.error);
    });

    test('nutrition: load failure -> failure, raw only in cause', () {
      final n = NutritionManagementNotifier(_ThrowingNutrition());
      _expectMappedOnly(n.state.error);
    });

    test('training: load failure -> failure, raw only in cause', () {
      final n = TrainingManagementNotifier(_ThrowingTraining());
      _expectMappedOnly(n.state.error);
    });

    test(
      'health onboarding: submit failure -> failure, raw only in cause',
      () async {
        final n = HealthOnboardingNotifier(
          HealthComputeService(),
          _ThrowingOnboardingService(),
        );
        await n.submit();
        expect(n.state.isSubmitting, isFalse);
        _expectMappedOnly(n.state.error);
      },
    );

    test('health sync: fixed codes, no English sentences', () async {
      final n = HealthSyncNotifier(
        _ThrowingHealth(),
        healthConsented: () => true,
      );
      expect(await n.connect(), isFalse);
      expect(n.state.error, HealthSyncNotifier.platformUnavailableError);
      expect(n.state.error, isNot(contains(' ')));
      await n.syncNow();
      expect(n.state.error, HealthSyncNotifier.notConnectedError);
      expect(n.state.error, isNot(contains(' ')));
    });
  });

  group('riverpod containers', () {
    ProviderContainer make({List<Override> overrides = const []}) {
      final c = ProviderContainer(overrides: overrides);
      addTearDown(c.dispose);
      return c;
    }

    test(
      'quarterly plan: load failure -> failure, raw only in cause',
      () async {
        final c = make(
          overrides: [
            quarterlyPlanRepositoryProvider.overrideWithValue(
              _ThrowingPlanRepo(),
            ),
          ],
        );
        c.listen(quarterlyPlanProvider, (_, _) {});
        await Future<void>.delayed(const Duration(milliseconds: 50));
        _expectMappedOnly(c.read(quarterlyPlanProvider).error);
      },
    );

    test('onboarding controller: initialize failure -> failure', () async {
      final provider =
          StateNotifierProvider<
            OnboardingController,
            OnboardingControllerState
          >((ref) => OnboardingController(_ThrowingOnboardingRepo(), ref));
      final c = make();
      await c.read(provider.notifier).initialize();
      _expectMappedOnly(c.read(provider).error);
    });

    test('export: failure -> failure, raw only in cause', () async {
      final dir = await Directory.systemTemp.createTemp('lifeos_177e_exp_');
      addTearDown(() => dir.delete(recursive: true));
      final cipher = HiveAesCipher(List<int>.generate(32, (i) => i + 1));
      EncryptedBoxOpener.debugCipherProvider = () async => cipher;
      await HiveService.initForTesting('${dir.path}/hive', cipher: cipher);
      ScopeService.setCurrentUserId('177e-export');
      addTearDown(() async {
        ScopeService.setCurrentUserId(null);
        EncryptedBoxOpener.debugCipherProvider = null;
        await Hive.close();
      });
      final c = make(
        overrides: [
          allTrackersProvider.overrideWith((ref) => throw StateError(_raw)),
        ],
      );
      expect(
        await c.read(exportControllerProvider.notifier).exportToFile(),
        isFalse,
      );
      _expectMappedOnly(c.read(exportControllerProvider).error);
    });

    test(
      'backup restore: failed preview -> failure, raw only in cause',
      () async {
        final dir = await Directory.systemTemp.createTemp('lifeos_177e_bak_');
        addTearDown(() => dir.delete(recursive: true));
        final cipher = HiveAesCipher(List<int>.generate(32, (i) => i + 1));
        EncryptedBoxOpener.debugCipherProvider = () async => cipher;
        await HiveService.initForTesting('${dir.path}/hive', cipher: cipher);
        ScopeService.setCurrentUserId('177e-backup');
        addTearDown(() async {
          ScopeService.setCurrentUserId(null);
          EncryptedBoxOpener.debugCipherProvider = null;
          await Hive.close();
        });
        final c = make();
        await c.read(backupRestoreControllerProvider.future);
        final n = c.read(backupRestoreControllerProvider.notifier);
        await n.loadPreviewFromPath('${dir.path}/$_raw/missing.json');
        _expectMappedOnly(c.read(backupRestoreControllerProvider).value!.error);
        // restore without a loaded backup: validation failure, mapped text.
        await n.restore();
        final v = c.read(backupRestoreControllerProvider).value!.error;
        expect(v, isA<ValidationFailure>());
        expect(v.toString(), isNot(contains('No backup loaded')));
      },
    );
  });

  group('journal', () {
    test('write failure -> failure, raw only in cause', () async {
      // Hive is not initialised here, so the write throws a HiveError.
      final n = JournalProvider();
      final ok = await n.addEntry(
        JournalEntry.create(
          date: DateTime(2026, 1, 1),
          title: 't',
          content: 'c',
        ),
      );
      expect(ok, isFalse);
      final failure = n.state.error;
      expect(failure, isA<AppFailure>());
      expect(failure.toString(), isNot(contains('Box')));
      expect(
        appFailureMessage(_en, failure!).toString(),
        isNot(contains('Box')),
      );
      expect(failure.detail, isNotEmpty);
    });
  });
}
