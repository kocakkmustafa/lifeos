import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/privacy/consent_providers.dart';
import 'package:lifeos/core/privacy/start_network_gate.dart';
import 'package:lifeos/core/privacy/supabase_usage_marks.dart';
import 'package:lifeos/core/privacy/usage_counting.dart';
import 'package:lifeos/core/privacy/usage_counting_switch.dart';
import 'package:lifeos/core/services/supabase_service.dart';
import 'package:lifeos/data/repositories/first_entry_reader.dart';
import 'package:lifeos/domain/write_gate/confirmed_entry_hook.dart';

/// L2-220a — binds the counting of the first month while [kUsageCounting]
/// is on: a confirmed new record, the app coming to the front, and every
/// change of consent or account. Off: nothing is bound, read or written.
/// Watched once by the app root.
final usageCountingProvider = Provider<UsageCountingRunner?>((ref) {
  if (!kUsageCounting) return null;
  final runner = UsageCountingRunner(
    port: SupabaseUsageMarks(() => SupabaseService.clientOrNull),
    consent: () => ref.read(consentSnapshotProvider),
    account: () => ref.read(consentAccountIdProvider),
    firstEntry: () => DriftFirstEntryReader(ref.read(appDatabaseProvider))(),
    recorded: () => ref.read(consentServiceProvider).sendDecisions(),
    ready: () => StartNetworkGate.isOpen,
  );
  return bindUsageCounting(ref, runner);
});

/// The wiring of [usageCountingProvider], apart so that a test can bind a
/// runner of its own.
UsageCountingRunner bindUsageCounting(Ref ref, UsageCountingRunner runner) {
  void onEntry() => unawaited(runner.confirmedEntry());
  ConfirmedEntryHook.onCreated = onEntry;
  final life = AppLifecycleListener(onResume: () => unawaited(runner.opened()));
  ref.listen(consentSnapshotProvider, (_, _) {
    unawaited(runner.consentChanged());
  });
  // The session can be read after the first opening: the app is open with this
  // account from here on.
  ref.listen(consentAccountIdProvider, (_, _) {
    unawaited(runner.opened());
  });
  ref.onDispose(() {
    life.dispose();
    if (identical(ConfirmedEntryHook.onCreated, onEntry)) {
      ConfirmedEntryHook.onCreated = null;
    }
  });
  // The app root is built before the stores open: whether the phone was in use
  // is asked only when they were read.
  unawaited(StartNetworkGate.opened.then((_) => runner.opened()));
  return runner;
}
