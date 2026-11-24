// Kota hata sözleşmesi (docs/CLOUD_SYNC_QUOTA_POLICY.md §2): yalnız sunucunun
// "bulut alanı doldu" reddi kota sayılır; geçici hatalar yeniden denenir.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/sync/sync_quota.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  test('contract message is quota, with or without SQLSTATE', () {
    expect(
      isSyncQuotaExceeded(
        const PostgrestException(
          message: 'sync_quota_exceeded',
          code: '53400',
          details: 'records=5/4 bytes=250/1000',
        ),
      ),
      isTrue,
    );
    expect(
      isSyncQuotaExceeded(
        const PostgrestException(message: 'sync_quota_exceeded'),
      ),
      isTrue,
    );
  });

  test('53400 with record_bytes detail is quota even if message differs', () {
    expect(
      isSyncQuotaExceeded(
        const PostgrestException(
          message: 'configuration limit exceeded',
          code: '53400',
          details: 'record_bytes=300000 limit=262144',
        ),
      ),
      isTrue,
    );
  });

  test('other limits and transient errors are not quota', () {
    expect(
      isSyncQuotaExceeded(
        const PostgrestException(
          message: 'too many connections',
          code: '53400',
        ),
      ),
      isFalse,
    );
    expect(
      isSyncQuotaExceeded(
        const PostgrestException(message: 'upstream error', code: '500'),
      ),
      isFalse,
    );
    expect(isSyncQuotaExceeded(StateError('sync_quota_exceeded')), isFalse);
  });
}
