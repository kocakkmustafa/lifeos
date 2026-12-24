import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/sync/service_pause.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// L2-223: only the server's stop answer pauses sync; every other error keeps
// its old path (retry once, then a plain error).
void main() {
  test('the stop answer of the policy sync_stop is recognised', () {
    expect(
      isServicePausedError(
        const PostgrestException(
          message: 'service_paused',
          code: 'PT423',
          hint: 'sync',
        ),
      ),
      isTrue,
    );
  });

  test('another 423 or 503, another code or another error is not a pause', () {
    for (final e in <Object>[
      const PostgrestException(message: 'service_paused', code: '423'),
      const PostgrestException(message: 'service_paused', code: 'PT503'),
      const PostgrestException(message: 'locked', code: 'PT423'),
      const PostgrestException(message: 'sync_quota_exceeded', code: '53400'),
      const PostgrestException(message: 'service_paused'),
      StateError('service_paused'),
      Exception('PT423 service_paused'),
    ]) {
      expect(isServicePausedError(e), isFalse, reason: '$e');
    }
  });
}
