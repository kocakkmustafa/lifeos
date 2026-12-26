/// L2-102 — the state of the morning and evening ritual for the app: the
/// switch, the clock, the ledger, the areas in use, the health permission
/// and the slot due now. Nothing here writes a record.
library;

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/core/privacy/consent_providers.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/data/ritual/ritual_ledger_store.dart';
import 'package:lifeos/domain/consent/consent.dart';
import 'package:lifeos/domain/ritual/ritual_plan.dart';
import 'package:lifeos/domain/story/story_switch.dart';
import 'package:lifeos/features/ritual/ritual_areas.dart';
import 'package:lifeos/features/today/domain/quick_capture_providers.dart'
    show currentCaptureOwnerRef;

export 'package:lifeos/data/ritual/ritual_ledger_store.dart';
export 'package:lifeos/domain/ritual/ritual_plan.dart';

/// L2-102 — the ritual. Off until it is proved on a device. Its answers go
/// through the confirm strip, which has no kinds while the story slice is
/// off, so it is on only with both.
const bool kRitual = false;

/// Tests turn the ritual on without changing the switch.
@visibleForTesting
bool debugRitualOn = false;

bool get ritualOn => (kRitual && kStorySlice) || debugRitualOn;

/// The local clock of the ritual; tests pass their own.
final ritualClockProvider = Provider<DateTime Function()>((_) => DateTime.now);

/// The signed-in owner ('guest' or 'acct:<id>'), read at each call.
final ritualOwnerProvider = Provider<String Function()>(
  (_) => currentCaptureOwnerRef,
);

final ritualLedgerProvider = Provider<RitualLedger>(
  (_) => const PersonalMetaRitualLedger(),
);

/// The areas the owner uses now (a record in 30 days or something set up).
final ritualAreasProvider = FutureProvider.autoDispose<Set<RitualArea>>(
  (ref) => ritualAreasInUse(ref, ref.read(ritualClockProvider)()),
);

/// Whether the health question may be asked of [owner]: only the account's
/// health consent answered yes; a guest and an unanswered consent = no.
final ritualHealthAllowedProvider = Provider<bool Function(String owner)>((
  ref,
) {
  final consents = ref.watch(consentSnapshotProvider);
  return (owner) {
    if (!owner.startsWith('acct:') || owner.length <= 5) return false;
    return consents.isGranted(
      ConsentPurpose.health,
      accountId: owner.substring(5),
    );
  };
});

/// The questions of [slot] for [owner] on the local date of [now].
Future<List<RitualQuestion>> ritualQuestionsFor(
  RitualLedger ledger, {
  required String owner,
  required RitualSlot slot,
  required DateTime now,
  required Set<RitualArea> inUse,
  required bool healthAllowed,
}) async => ritualPlan(
  slot,
  inUse: inUse,
  healthAllowed: healthAllowed,
  answeredToday: await ledger.answered(owner, ritualDay(now)),
);

/// The slot due now for the signed-in owner, or null: outside the windows,
/// finished, skipped, nothing left to ask, switched off by the owner, the
/// switch off, or a ledger that cannot be read (asking nothing is safer than
/// asking twice). Read again on an owner change, an erase, at every window
/// edge and midnight, and when the app comes back.
class RitualDueNotifier extends AsyncNotifier<RitualSlot?> {
  /// The due slot was started earlier on this date (the card says
  /// "continue").
  bool get resumed => _resumed;
  bool _resumed = false;

  @override
  Future<RitualSlot?> build() async {
    _resumed = false;
    if (!ritualOn) return null;
    void again() => ref.invalidateSelf();
    void erased() {
      PersonalMetaRitualLedger.forgetUnsaved();
      again();
    }

    BackupLifecycle.changes.addListener(again);
    BackupLifecycle.erasureChanges.addListener(erased);
    final life = AppLifecycleListener(onResume: again);
    final clock = ref.watch(ritualClockProvider);
    final now = clock();
    final timer = Timer(
      nextRitualBoundary(now).difference(now) + const Duration(seconds: 1),
      again,
    );
    ref.onDispose(() {
      BackupLifecycle.changes.removeListener(again);
      BackupLifecycle.erasureChanges.removeListener(erased);
      life.dispose();
      timer.cancel();
    });
    final slot = ritualSlotAt(now);
    if (slot == null) return null;
    final ledger = ref.watch(ritualLedgerProvider);
    final owner = ref.watch(ritualOwnerProvider)();
    final healthAllowed = ref.watch(ritualHealthAllowedProvider)(owner);
    final areas = ref.watch(ritualAreasProvider.future);
    try {
      if (await ledger.isOff(owner)) return null;
      final status = await ledger.status(owner, ritualDay(now), slot);
      if (status == RitualDayStatus.finished ||
          status == RitualDayStatus.skipped) {
        return null;
      }
      final questions = await ritualQuestionsFor(
        ledger,
        owner: owner,
        slot: slot,
        now: now,
        inUse: await areas,
        healthAllowed: healthAllowed,
      );
      if (questions.isEmpty) return null;
      _resumed = status == RitualDayStatus.started;
      return slot;
    } on Object {
      return null;
    }
  }

  /// Reads again (after the ritual screen closes or the owner's choice).
  void refresh() => ref.invalidateSelf();
}

final ritualDueProvider = AsyncNotifierProvider<RitualDueNotifier, RitualSlot?>(
  RitualDueNotifier.new,
);

/// The owner's own choice: the ritual switched off. Unreadable = an error,
/// which the Settings row says; [ritualDueProvider] asks nothing then.
final ritualOffProvider = FutureProvider.autoDispose<bool>((ref) async {
  ref.watch(ritualDueProvider);
  final owner = ref.watch(ritualOwnerProvider)();
  return ref.watch(ritualLedgerProvider).isOff(owner);
}, retry: (_, _) => null);

/// Switches the ritual off or on for the signed-in owner and reads the due
/// slot again, also when the page was left meanwhile. Throws when the choice
/// could not be stored (it still holds until the app is closed).
Future<void> setRitualOff(WidgetRef ref, bool off) async {
  final owner = ref.read(ritualOwnerProvider)();
  final ledger = ref.read(ritualLedgerProvider);
  final due = ref.read(ritualDueProvider.notifier);
  try {
    await ledger.setOff(owner, off);
  } finally {
    due.refresh();
  }
}
