// L2-214 — the sheet of an opened entry shows its sentence although no list
// on the page reads the sentences: the real provider, over a store that needs
// a moment to answer, as the database does.
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/di/day_entry_words.dart';
import 'package:lifeos/app/di/repository_providers.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/domain/capture/capture_candidate.dart';
import 'package:lifeos/features/finance/domain/finance_owner_scope.dart';
import 'package:lifeos/features/today/data/models/daily_entry.dart';
import 'package:lifeos/features/today/domain/capture_commit_service.dart';
import 'package:lifeos/features/today/presentation/widgets/day_entry_open.dart';
import 'package:lifeos/l10n/app_localizations.dart';

import '../../support/in_memory_capture_candidate_store.dart';

class _SlowStore extends InMemoryCaptureCandidateStore {
  @override
  Future<List<CaptureCandidate>> confirmedFor(String ownerRef) async {
    await Future<void>.delayed(const Duration(seconds: 2));
    return super.confirmedFor(ownerRef);
  }
}

void main() {
  const said = 'I slept 7 hours';
  final at = DateTime(2026, 11, 18, 9, 30);
  late AppDatabase db;
  late _SlowStore store;
  late DailyEntry night;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    store = _SlowStore();
    final told = withCaptureKey(
      CaptureCandidate(
        kind: CandidateKind.sleep,
        raw: said,
        amount: 7,
        date: DateTime(2026, 11, 18),
        status: CandidateStatus.confirmed,
        provenance: SourceProvenance(
          source: CaptureSource.userManual,
          createdAt: at,
          confidence: 1,
          userConfirmed: true,
          confirmedAt: at,
        ),
      ),
      ownerRef: 'guest',
    );
    expect((await store.write(told, ownerRef: 'guest')).id, isNotNull);
    // The id the writer gives the entry (day_entry_words_test).
    night = DailyEntry(
      id:
          '${surfaceKey('guest', told.provenance.effectiveRef!)}'
          '-${TrackerTypes.sleepTstMin}',
      date: DateTime(2026, 11, 18),
      trackerType: TrackerTypes.sleepTstMin,
      value: 420,
      unit: 'min',
      createdAt: at,
    );
  });

  tearDown(() async {
    ScopeService.setCurrentUserId(null);
    await db.close();
  });

  Future<ProviderContainer> open(WidgetTester t) async {
    final box = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        captureCandidateStoreProvider.overrideWithValue(store),
      ],
    );
    await t.pumpWidget(
      UncontrolledProviderScope(
        container: box,
        child: MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Consumer(
              builder: (context, ref, _) => TextButton(
                onPressed: () => openDayEntry(
                  context,
                  ref,
                  night,
                  title: '7 h',
                  unit: 'h',
                  perUnit: 60,
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await t.tap(find.text('open'));
    await t.pumpAndSettle();
    expect(find.text('7 h'), findsOneWidget);
    expect(find.text(said), findsNothing);
    // Two reads, one after the other, and a frame between them.
    for (var i = 0; i < 5; i++) {
      await t.pump(const Duration(seconds: 1));
    }
    await t.pumpAndSettle();
    return box;
  }

  Future<void> close(WidgetTester t, ProviderContainer box) async {
    await t.pumpWidget(const SizedBox());
    box.dispose();
    await t.pumpAndSettle(const Duration(seconds: 1));
  }

  testWidgets('the sentence appears, and nothing is kept alive after the '
      'sheet', (t) async {
    final box = await open(t);
    expect(find.text('7 h'), findsOneWidget);
    expect(find.text(said), findsOneWidget);
    Navigator.of(t.element(find.text(said))).pop();
    await t.pumpAndSettle();
    // ignore: deprecated_member_use, its successor is not in this version
    expect(box.exists(dayEntryWordsProvider), isFalse);
    await close(t, box);
  });

  testWidgets('an entry told as a guest and moved into the account shows its '
      'sentence there', (t) async {
    ScopeService.setCurrentUserId('account-one');
    expect(FinanceOwnerRefs.forScope('account-one'), isNot('guest'));
    final box = await open(t);
    expect(find.text(said), findsOneWidget);
    await close(t, box);
  });

  test('an account finds its own sentences and those of moved entries; the '
      'guest finds none of an account', () async {
    final own = withCaptureKey(
      CaptureCandidate(
        kind: CandidateKind.water,
        raw: 'I drank 300 ml',
        amount: 300,
        unit: 'ml',
        status: CandidateStatus.confirmed,
        provenance: SourceProvenance(
          source: CaptureSource.userManual,
          createdAt: at,
          confidence: 1,
          userConfirmed: true,
          confirmedAt: at,
        ),
      ),
      ownerRef: FinanceOwnerRefs.forScope('account-one'),
    );
    final one = FinanceOwnerRefs.forScope('account-one');
    await store.write(own, ownerRef: one);
    final water =
        '${surfaceKey(one, own.provenance.effectiveRef!)}'
        '-${TrackerTypes.hydrationMl}';

    Future<Map<String, String>> of(String? user) async {
      ScopeService.setCurrentUserId(user);
      final box = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          captureCandidateStoreProvider.overrideWithValue(store),
        ],
      );
      addTearDown(box.dispose);
      final keep = box.listen(dayEntryWordsProvider, (_, _) {});
      addTearDown(keep.close);
      return box.read(dayEntryWordsProvider.future);
    }

    expect(await of('account-one'), {night.id: said, water: 'I drank 300 ml'});
    expect(await of(null), {night.id: said});
    expect((await of('account-two')).keys, isNot(contains(water)));
  });
}
