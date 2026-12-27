// L2-220a: the counting of the first month is bound only while its switch is
// on; bound, it hears a confirmed new record and every change of consent, and
// lets go of the gate when it ends.
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show SupabaseClient;

import 'package:lifeos/app/di/usage_counting_binding.dart';
import 'package:lifeos/core/privacy/consent_providers.dart';
import 'package:lifeos/core/privacy/consent_store.dart';
import 'package:lifeos/core/privacy/supabase_usage_marks.dart';
import 'package:lifeos/core/privacy/usage_counting.dart';
import 'package:lifeos/domain/consent/consent.dart';
import 'package:lifeos/domain/write_gate/confirmed_entry_hook.dart';

import '../../helpers/consent_fixtures.dart';

class _Port implements UsageMarkPort {
  final sent = <String>[];
  @override
  Future<UsageAnswer> send(String account, UsageMark mark, DateTime w) async {
    sent.add(mark.wire);
    return UsageAnswer.counted;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));
  tearDown(() => ConfirmedEntryHook.onCreated = null);

  test('switched off (the default build): nothing is bound', () {
    final c = ProviderContainer();
    addTearDown(c.dispose);
    expect(c.read(usageCountingProvider), isNull);
    expect(ConfirmedEntryHook.onCreated, isNull);
  });

  test('bound: an entry and a consent reach the server once, and the '
      'gate is let go at the end', () async {
    final port = _Port();
    final store = InMemoryConsentStore();
    final bound = Provider<UsageCountingRunner>(
      (ref) => bindUsageCounting(
        ref,
        UsageCountingRunner(
          port: port,
          consent: () => ref.read(consentSnapshotProvider),
          account: () => 'acct-a',
          firstEntry: () async =>
              FirstEntry(at: DateTime.now(), account: 'acct-a'),
          recorded: () => ref.read(consentServiceProvider).sendDecisions(),
          ready: () => true,
        ),
      ),
    );
    final c = ProviderContainer(
      overrides: consentOverrides(accountId: 'acct-a', store: store),
    );
    final runner = c.read(bound);
    expect(ConfirmedEntryHook.onCreated, isNotNull);
    ConfirmedEntryHook.onCreated!();
    await runner.opened();
    expect(port.sent, isEmpty);
    await c
        .read(consentServiceProvider)
        .grant(ConsentPurpose.usageCount, source: 'test');
    await runner.opened();
    expect(port.sent, ['first_entry']);
    c.dispose();
    expect(ConfirmedEntryHook.onCreated, isNull);
  });

  test('the session read after the start: the app is open with that '
      'account', () async {
    final port = _Port();
    var now = DateTime(2027, 1, 13);
    String? session = 'acct-a';
    final bound = Provider<UsageCountingRunner>(
      (ref) => bindUsageCounting(
        ref,
        UsageCountingRunner(
          port: port,
          consent: () => ref.read(consentSnapshotProvider),
          account: () => ref.read(consentAccountIdProvider),
          firstEntry: () async =>
              FirstEntry(at: DateTime(2027, 1, 13), account: 'acct-a'),
          recorded: () async => true,
          ready: () => true,
          clock: () => now,
        ),
      ),
    );
    final c = ProviderContainer(
      overrides: [
        consentStoreProvider.overrideWithValue(
          InMemoryConsentStore(
            initial: consentFixture(
              granted: {ConsentPurpose.usageCount},
              accountId: 'acct-a',
            ),
          ),
        ),
        consentAccountIdProvider.overrideWith((ref) => session),
      ],
    );
    addTearDown(c.dispose);
    final runner = c.read(bound);
    await runner.confirmedEntry();
    expect(port.sent, ['first_entry']);
    now = DateTime(2027, 1, 14);
    session = null;
    c.invalidate(consentAccountIdProvider);
    await c.pump();
    await runner.opened();
    expect(port.sent, ['first_entry']);
    session = 'acct-a';
    c.invalidate(consentAccountIdProvider);
    await c.pump();
    await runner.consentChanged();
    expect(port.sent, ['first_entry', 'day_1']);
  });

  test('the server port refuses without an own signed-in session', () async {
    final client = SupabaseClient(
      'https://project.example',
      'anon-key-for-tests',
      httpClient: MockClient((_) async => http.Response('"counted"', 200)),
    );
    addTearDown(client.dispose);
    for (final c in [client, null]) {
      await expectLater(
        SupabaseUsageMarks(
          () => c,
        ).send('acct-a', UsageMark.firstEntry, DateTime.utc(2027, 1, 11)),
        throwsA(isA<StateError>()),
      );
    }
  });

  test('the runner never throws into its caller', () async {
    final r = UsageCountingRunner(
      port: _Port(),
      consent: () => throw StateError('broken'),
      account: () => 'acct-a',
      firstEntry: () async => null,
      recorded: () async => true,
      ready: () => true,
    );
    await expectLater(r.consentChanged(), completes);
    await expectLater(Future.wait([r.opened(), r.confirmedEntry()]), completes);
    unawaited(r.opened());
  });
}
