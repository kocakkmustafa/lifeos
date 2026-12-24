import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:lifeos/core/integrity/failure_journal.dart';
import 'package:lifeos/core/integrity/recovery_orchestrator.dart';

void main() {
  group('Product Integrity Smoke Tests', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('RecoveryOrchestrator maps failure types correctly', () {
      expect(
        RecoveryOrchestrator.getRecommendedOption('Cipher Mismatch'),
        RecoveryOption.wipe,
      );
      expect(
        RecoveryOrchestrator.getRecommendedOption('Corruption'),
        RecoveryOption.diagnostics,
      );
      expect(
        RecoveryOrchestrator.getRecommendedOption('Random Error'),
        RecoveryOption.retry,
      );
    });

    test('FailureJournal tracks retries correctly', () async {
      await FailureJournal.recordFailure('test_error');
      expect(await FailureJournal.getRetryCount(), 1);
      expect(await FailureJournal.getLastFailureType(), 'test_error');

      await FailureJournal.recordFailure('another_error');
      expect(await FailureJournal.getRetryCount(), 2);

      await FailureJournal.reset();
      expect(await FailureJournal.getRetryCount(), 0);
    });

    test('Wipe journaling logic', () async {
      await FailureJournal.setWipeState('started');
      expect(await FailureJournal.getWipeState(), 'started');

      await FailureJournal.setWipeState('completed');
      expect(await FailureJournal.getWipeState(), 'completed');
    });
  });
}
