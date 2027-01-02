// L2-067 — a cost told of a thing stands in the Records list of that thing,
// through the real start of the write gate: for a guest and for an account,
// gone after undo, never at another thing or for another owner. Invented
// values only.
import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/application/story/kinds/asset_kind.dart';
import 'package:lifeos/application/story/kinds/expense_kind.dart';
import 'package:lifeos/application/story/story_commit.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/write/finance_write_repository_impl.dart';
import 'package:lifeos/data/sources/thing_costs_source.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';
import 'package:lifeos/features/assets/providers/assets_providers.dart';
import 'package:lifeos/features/assets/screens/asset_detail_screen.dart';
import 'package:lifeos/features/finance/data/repositories/finance_repository.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/widgets/story_origin_line.dart';

import '../../support/money_entries_handover.dart';
import 'story_binding_harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final h = StoryBindingHarness();
  late StoryKinds kinds;
  late ThingCostsSource costs;

  setUp(() async {
    await h.setUp();
    kinds = StoryKinds.forTest([ExpenseKind(), AssetKind()]);
    costs = ThingCostsSource(h.db, () => StoryHistoryIndexes.current);
  });
  tearDown(h.tearDown);

  Future<(StoryCommit, StripItem)> tell(
    String text,
    String owner,
    String id,
  ) async {
    final c = h.commit(kinds);
    final item = await c.prepare(
      h
          .items(kinds, text, id: id, profileCurrency: 'USD', ownerRef: owner)
          .first,
      h.now,
    );
    final saved = await c.choose(item, ownerRefNow: owner, now: h.now);
    expect(saved.state, StripItemState.saved, reason: '$text: ${saved.note}');
    return (c, saved);
  }

  Future<String> thing(String name) async =>
      (await h.db.select(h.db.physicalAssets).get())
          .singleWhere((t) => t.name.toLowerCase().contains(name))
          .id;

  for (final (who, user, owner, records) in [
    ('a guest', null, 'guest', false),
    ('an account', 'user-a', storyBindingOwnerA, false),
    // The same demands once the money entries are records (L2-229).
    ('a guest, records', null, 'guest', true),
    ('an account, records', 'user-a', storyBindingOwnerA, true),
  ]) {
    test('$who: the cost is at its thing only, undo takes it away', () async {
      if (records) {
        await FinanceRepository().ensureBoxOpen();
        await moneyEntriesMoved(h.db, [owner]);
      }
      ScopeService.setCurrentUserId(user);
      await tell('I bought a fridge', owner, 'in-1');
      await tell('I bought a washing machine', owner, 'in-2');
      final fridge = await thing('fridge');
      final washer = await thing('washing');
      expect(await costs.of(fridge), isEmpty);

      final (c, saved) = await tell(
        'I paid 40 USD to service the fridge',
        owner,
        'in-3',
      );
      await tell('I paid 7 USD for lunch', owner, 'in-4');
      final at = await costs.of(fridge);
      expect(at.map((e) => (e.amount, e.date)), [(40.0, '2026-12-24')]);
      expect(at.single.note, contains('service the fridge'));
      expect(await costs.of(washer), isEmpty);

      // Another owner asks for the same thing.
      ScopeService.setCurrentUserId('user-b');
      expect(await costs.of(fridge), isEmpty);
      ScopeService.setCurrentUserId(user);

      // The detail as the screen reads it, with the real source.
      final box = ProviderContainer(
        overrides: [appDatabaseProvider.overrideWithValue(h.db)],
      );
      addTearDown(box.dispose);
      final sub = box.listen(assetDetailProvider(fridge).future, (_, _) {});
      expect((await sub.read())!.costs.map((e) => e.amount), [40.0]);

      await c.undo(saved, ownerRefNow: owner);
      expect(await costs.of(fridge), isEmpty);

      // One that was deleted stays kept as a marked row, and is not listed.
      await tell('I paid 12 USD to service the fridge', owner, 'in-5');
      final id = (await costs.of(fridge)).single.id;
      await FinanceWriteRepositoryImpl(h.db).softDeleteTransaction(id);
      expect(await costs.of(fridge), isEmpty);
      if (records) await oldMoneyStoresEmpty(h.db);
    });
  }

  test('the currency is the one the store of this owner keeps', () async {
    ScopeService.setCurrentUserId(null);
    expect(await costs.currency(), isNull);
    // The row of the user profile does not matter here.
    await h.db.customStatement('PRAGMA foreign_keys = OFF');
    await h.db
        .into(h.db.financeProfiles)
        .insert(
          FinanceProfilesCompanion.insert(
            userId: 'guest',
            monthlyIncome: 0,
            monthlyFixedExpense: 0,
            riskProfile: 'medium',
            ownerRef: const Value('guest'),
            currency: const Value('EUR'),
            createdAt: h.now,
            updatedAt: h.now,
          ),
        );
    expect(await costs.currency(), 'EUR');
    ScopeService.setCurrentUserId('user-a');
    expect(await costs.currency(), isNull);
  });

  AssetDetailView viewOf(PhysicalAssetData asset, List<ThingCost> costs) =>
      AssetDetailView(
        asset: asset,
        records: [
          if (costs.isNotEmpty)
            AssetMaintenanceRecordData(
              id: 'r',
              assetId: asset.id,
              type: 'service',
              date: '2024-01-05',
              amount: 7,
              note: '',
              createdAt: h.now,
              updatedAt: h.now,
            ),
        ],
        reminders: const [],
        costs: costs,
        currency: 'EUR',
      );

  testWidgets('the Records list shows the cost instead of "none"', (t) async {
    final asset = PhysicalAssetData(
      id: 'fridge',
      ownerRef: 'guest',
      name: 'fridge',
      kind: 'home',
      currency: 'USD',
      createdAt: h.now,
      updatedAt: h.now,
    );
    t.view.physicalSize = const Size(1170, 3200);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    Future<void> show(List<ThingCost> told) async {
      await t.pumpWidget(
        ProviderScope(
          key: ValueKey(told.length),
          overrides: [
            assetDetailProvider.overrideWith(
              (ref, id) async => viewOf(asset, told),
            ),
          ],
          child: const MaterialApp(
            locale: Locale('en'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: AssetDetailScreen(id: 'fridge'),
          ),
        ),
      );
      await t.pumpAndSettle();
    }

    await show(const []);
    expect(find.text('No records yet.'), findsOneWidget);
    await show(const [
      ThingCost(
        id: 'stx-2026-12-24:k',
        date: '2026-12-24',
        amount: 40.5,
        note: 'I paid 40 USD to service the fridge',
      ),
    ]);
    expect(find.text('No records yet.'), findsNothing);
    expect(find.text('I paid 40 USD to service the fridge'), findsOneWidget);
    // Beside a maintenance record: the same currency, newest first.
    expect(find.textContaining('€'), findsNWidgets(2));
    expect(find.textContaining('₺'), findsNothing);
    expect(
      t.getTopLeft(find.text('I paid 40 USD to service the fridge')).dy,
      lessThan(t.getTopLeft(find.textContaining('7').last).dy),
    );
    expect(find.textContaining(RegExp('40[.,]50')), findsOneWidget);
  });

  test('a maintenance record that carries its movement is listed once; '
      'costs that cannot be read leave the thing readable', () async {
    final repo = AssetsRepository(h.db);
    final id = await repo.upsertAsset(name: 'fridge', kind: 'appliance');
    await repo.insertRecord(
      assetId: id,
      type: 'service',
      date: DateTime(2026, 12, 24),
      amount: 40,
      financeTxId: 'tx-a',
    );
    Future<AssetDetailView?> read(_Told told) async {
      final c = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(h.db),
          thingCostsProvider.overrideWithValue(told),
        ],
      );
      addTearDown(c.dispose);
      final sub = c.listen(assetDetailProvider(id).future, (_, _) {});
      return sub.read();
    }

    ThingCost cost(String id) =>
        ThingCost(id: id, date: '2026-12-24', amount: 40, note: id);
    final view = await read(_Told(h.db, [cost('tx-a'), cost('tx-b')]));
    expect(view!.records, hasLength(1));
    expect(view.costs.map((c) => c.id), ['tx-b']);
    expect(view.currency, 'GBP');
    final broken = await read(_Told(h.db, null));
    expect(broken!.records, hasLength(1));
    expect(broken.costs, isEmpty);
  });
}

class _Told extends ThingCostsSource {
  _Told(AppDatabase db, this.told) : super(db, () => null);
  final List<ThingCost>? told;

  @override
  Future<String?> currency() async => 'GBP';

  @override
  Future<List<ThingCost>> of(String thingId) async =>
      told ?? (throw StateError('unreadable'));
}
