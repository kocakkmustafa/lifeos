import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/sync/encrypted_sync_backfill.dart';

// The I/O orchestration in SyncBackfillService (Supabase reads/writes) is
// deliberately not unit-tested here, matching this codebase's established
// pattern for sync code (see encrypted_sync_repository_test.dart's doc
// comment) — it's exercised by integration_test/cross_domain_test.dart.
// BackfillReport's own pass/fail logic is pure and IS worth testing
// directly: it's what a caller actually branches on to decide "did the
// backfill really succeed, or do I need to retry/alert."
void main() {
  BackfillReport report({
    int plaintextCount = 3,
    int encryptedCount = 3,
    int sampleVerifiedCount = 3,
    int sampleAttemptedCount = 3,
    List<String> failedIds = const [],
  }) {
    return BackfillReport(
      recordType: 'tracker',
      plaintextCount: plaintextCount,
      encryptedCount: encryptedCount,
      sampleVerifiedCount: sampleVerifiedCount,
      sampleAttemptedCount: sampleAttemptedCount,
      failedIds: failedIds,
    );
  }

  group('BackfillReport.succeeded', () {
    test('true when counts match, no failures, and every sample verified', () {
      expect(report().succeeded, isTrue);
    });

    test('false if any row failed to write, even with matching counts', () {
      // Matching counts + a failure is a contradiction a caller should
      // still treat as failure, not quietly trust the count check alone.
      expect(report(failedIds: ['tracker-1']).succeeded, isFalse);
    });

    test('false when plaintext and encrypted counts differ', () {
      expect(report(plaintextCount: 5, encryptedCount: 3).succeeded, isFalse);
      expect(report(plaintextCount: 3, encryptedCount: 5).succeeded, isFalse);
    });

    test('false when a sampled row failed to decrypt/verify', () {
      expect(
        report(sampleVerifiedCount: 2, sampleAttemptedCount: 3).succeeded,
        isFalse,
      );
    });

    test('true when there is nothing to backfill at all (0/0)', () {
      expect(
        report(
          plaintextCount: 0,
          encryptedCount: 0,
          sampleVerifiedCount: 0,
          sampleAttemptedCount: 0,
        ).succeeded,
        isTrue,
      );
    });

    test('does not require a sample to have been attempted to succeed', () {
      // e.g. sampleVerifyCount could be configured to 0 by a caller.
      expect(
        report(sampleVerifiedCount: 0, sampleAttemptedCount: 0).succeeded,
        isTrue,
      );
    });
  });

  group('BackfillReport.countsMatch / sampleFullyVerified', () {
    test('countsMatch is independent of sample/failure state', () {
      expect(report(plaintextCount: 4, encryptedCount: 4).countsMatch, isTrue);
      expect(report(plaintextCount: 4, encryptedCount: 3).countsMatch, isFalse);
    });

    test('sampleFullyVerified is false for a zero-attempt sample', () {
      expect(
        report(
          sampleVerifiedCount: 0,
          sampleAttemptedCount: 0,
        ).sampleFullyVerified,
        isFalse,
      );
    });

    test('sampleFullyVerified requires exact equality, not >=', () {
      expect(
        report(
          sampleVerifiedCount: 3,
          sampleAttemptedCount: 2,
        ).sampleFullyVerified,
        isFalse,
        reason:
            'more verified than attempted should never happen — treat as a bug, not a pass',
      );
    });
  });

  test('toString includes every counter for quick log/debug reading', () {
    final r = report(failedIds: ['x']);
    expect(r.toString(), contains('plaintext=3'));
    expect(r.toString(), contains('encrypted=3'));
    expect(r.toString(), contains('sample=3/3'));
    expect(r.toString(), contains('failed=1'));
  });
}
