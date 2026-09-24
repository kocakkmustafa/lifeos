import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/services/auth_service.dart';

void main() {
  const key = 'delete-attempt-123';
  const userId = 'current-user';

  test('accepts only a matching warning-free remote deletion receipt', () {
    expect(
      () => requireConfirmedAccountDeletionResponse(
        {
          'success': true,
          'warnings': <String>[],
          'idempotencyKey': key,
          'userId': userId,
        },
        expectedUserId: userId,
        idempotencyKey: key,
      ),
      returnsNormally,
    );
  });

  test('rejects the legacy HTTP 200 success-with-warnings response', () {
    expect(
      () => requireConfirmedAccountDeletionResponse(
        {
          'success': true,
          'warnings': ['trackers: cleanup failed'],
          'idempotencyKey': key,
          'userId': userId,
        },
        expectedUserId: userId,
        idempotencyKey: key,
      ),
      throwsStateError,
    );
  });

  test('rejects incomplete, malformed, and wrong-attempt responses', () {
    final responses = <Object?>[
      null,
      {
        'success': false,
        'warnings': <String>[],
        'idempotencyKey': key,
        'userId': userId,
      },
      {'success': true, 'idempotencyKey': key, 'userId': userId},
      {
        'success': true,
        'warnings': <String>[],
        'idempotencyKey': 'other',
        'userId': userId,
      },
      {
        'success': true,
        'warnings': <String>[],
        'idempotencyKey': key,
        'userId': 'other-user',
      },
    ];
    for (final response in responses) {
      expect(
        () => requireConfirmedAccountDeletionResponse(
          response,
          expectedUserId: userId,
          idempotencyKey: key,
        ),
        throwsStateError,
      );
    }
  });
}
