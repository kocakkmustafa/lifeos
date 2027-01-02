// L2-230: every screen that shows a record with an open choice has its strip
// and says under its totals what they are made of: in Turkish, English and
// Arabic, with large text, with and without a common value, with two and five
// values. Invented data.
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/di/repository_providers.dart';
import 'package:lifeos/data/repositories/record_choice_service.dart';
import 'package:lifeos/core/sync/record_sync_switch.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/database/owned_rows.dart';
import 'package:lifeos/domain/models/life/goal_progress.dart';
import 'package:lifeos/domain/models/life/long_term_goal.dart';
import 'package:lifeos/domain/repositories/read/life_read_repository.dart';
import 'package:lifeos/domain/write_gate/record_choices.dart';
import 'package:lifeos/domain/write_gate/record_version.dart';
import 'package:lifeos/features/assets/providers/assets_providers.dart';
import 'package:lifeos/features/assets/screens/asset_detail_screen.dart';
import 'package:lifeos/features/assets/screens/assets_list_screen.dart';
import 'package:lifeos/features/finance/finance_screen.dart';
import 'package:lifeos/features/finance/providers/finance_planning_providers.dart';
import 'package:lifeos/features/finance/screens/budget_screen.dart';
import 'package:lifeos/features/finance/screens/goals_screen.dart';
import 'package:lifeos/features/finance/screens/portfolio_screen.dart';
import 'package:lifeos/features/finance/screens/subscriptions_screen.dart';
import 'package:lifeos/features/life/screens/goal_plan_screen.dart';
import 'package:lifeos/features/life/screens/goal_setting_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/widgets/open_choice_strip.dart';

import '../domain/write_gate/record_phones.dart';
import 'ui05/finans_a_harness.dart';

Map<String, Object?> _side(
  RecordVersion v,
  Map<String, Object?> payload,
  int i,
) => {
  'kindVersion': v.kindVersion,
  'occurredAt': v.occurredAt,
  'localDay': v.localDay,
  'utcOffsetMinutes': 180,
  'source': 'userStated',
  'updatedAt': i,
  'deviceId': 'd$i',
  'payload': payload,
};

/// A record of [form] with [n] values of [field] that wait.
RecordVersion _waiting(
  String form,
  Map<String, Object?> payload,
  String field, {
  required int n,
  required bool common,
}) {
  final v = version(form, payload);
  return version(
    form,
    payload,
    open: {
      kWholeRecord: OpenChoice(
        base: common ? payload : null,
        sides: [
          for (var i = 1; i <= n; i++)
            _side(v, {...payload, field: 40.0 + i}, i),
        ],
      ),
    },
  );
}

class _Choices implements RecordChoiceService {
  final picked = <(String, int)>[];
  bool fails = false;
  @override
  Future<bool> pick(RecordChoice shown, int index) async {
    if (fails) throw StateError('no write');
    picked.add((shown.recordId, index));
    return true;
  }

  @override
  Future<OpenChoices> of(String owner) async => OpenChoices.none;
}

class _Life implements LifeReadRepository {
  final goal = LongTermGoal(
    id: 'g1',
    horizon: '1Y',
    title: 'kitchen',
    description: '',
    targetDate: '',
    createdAt: DateTime(2026),
    updatedAt: DateTime(2026),
  );
  @override
  Future<List<LongTermGoal>> getLongTermGoals() async => [goal];
  @override
  Future<List<GoalProgress>> getGoalProgress() async => [
    GoalProgress(
      id: 'x',
      goalId: 'g1',
      day: DateTime(2026, 12, 9),
      percent: 77,
    ),
    GoalProgress(
      id: 'y',
      goalId: 'g1',
      day: DateTime(2026, 12, 2),
      percent: 33,
    ),
  ];
  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw StateError('Unexpected call: ${invocation.memberName}');
}

class _Case {
  const _Case(
    this.form,
    this.payload,
    this.field,
    this.screen, {
    this.total = true,
    this.strip = true,
    this.hidden = const [],
  });
  final String form;
  final Map<String, Object?> payload;
  final String field;
  final Widget Function() screen;

  /// A total on the screen is made of these records.
  final bool total;
  final bool strip;

  /// What stands there only while the record has a common value, in Turkish.
  final List<String> hidden;
}

const _budget = {
  'category': 'Market',
  'monthlyLimit': 5000.0,
  'currency': 'TRY',
};
const _goal = {
  'name': 'Fon',
  'targetAmount': 60000.0,
  'currentAmount': 42000.0,
  'currency': 'TRY',
};
const _payment = {
  'title': 'Net',
  'amount': 349.0,
  'period': 'monthly',
  'currency': 'TRY',
};
const _thing = {'name': 'Araba', 'kind': 'vehicle', 'mileageKm': 68800.0};

final _cases = <String, _Case>{
  'budgets': _Case(
    'finance_budget',
    _budget,
    'monthlyLimit',
    () => const BudgetScreen(),
    hidden: ['3.120 ₺ / 5.000 ₺'],
  ),
  'goals': _Case(
    'finance_goal',
    _goal,
    'currentAmount',
    () => const GoalsScreen(),
    hidden: ['42.000 ₺ / 60.000 ₺'],
  ),
  'payments': _Case(
    'recurring_payment',
    _payment,
    'amount',
    () => const SubscriptionsScreen(),
  ),
  'next payments': _Case(
    'recurring_payment',
    _payment,
    'amount',
    () => const UpcomingPaymentsScreen(),
  ),
  'holdings': _Case(
    'finance_holding',
    {'assetName': 'Altın', 'assetType': 'Emtia', 'quantity': 2.0},
    'quantity',
    () => const PortfolioScreen(),
    hidden: ['46.400 ₺'],
  ),
  'finance, goals': _Case(
    'finance_goal',
    _goal,
    'currentAmount',
    () => const FinanceScreen(),
    total: false,
    hidden: ['42.000 ₺ / 60.000 ₺'],
  ),
  'finance, payments': _Case(
    'recurring_payment',
    _payment,
    'amount',
    () => const FinanceScreen(),
    strip: false,
  ),
  'things': _Case(
    'thing',
    _thing,
    'mileageKm',
    () => const AssetsListScreen(),
    total: false,
  ),
  'a thing': _Case(
    'thing',
    _thing,
    'mileageKm',
    () => const AssetDetailScreen(id: 'x'),
    total: false,
    hidden: ['68.800 km'],
  ),
  'a service': _Case(
    'thing_service',
    {'assetId': 'x', 'amount': 2400.0},
    'amount',
    () => const AssetDetailScreen(id: 'x'),
    total: false,
    hidden: ['−2.400 ₺'],
  ),
  'plan steps': _Case(
    'goal_progress',
    {'goalId': 'g1', 'progressPercent': 77.0},
    'progressPercent',
    () => GoalPlanScreen(goal: _Life().goal),
    total: false,
    hidden: ['%77'],
  ),
};

void main() {
  late AppDatabase db;
  late _Choices choices;
  setUp(() async {
    RecordSyncSwitch.debugOverride = true;
    choices = _Choices();
    db = AppDatabase.forTesting(NativeDatabase.memory());
    await db.customStatement(
      'INSERT INTO physical_assets (id, owner_ref, name, kind, currency, '
      "mileage_km, created_at, updated_at) VALUES ('x', ?, 'Araba', "
      "'vehicle', 'TRY', 68800, 1700000000, 1700000000)",
      [OwnedRows.forWrite()],
    );
    await db.customStatement(
      'INSERT INTO asset_maintenance_records (id, asset_id, type, amount, '
      "date, note, created_at, updated_at) VALUES ('x', 'x', 'service', 2400, "
      "'2026-10-14', '', 1700000000, 1700000000)",
    );
  });
  tearDown(() async {
    RecordSyncSwitch.debugOverride = null;
    await db.close();
  });

  List<Override> overrides(_Case c, {required int n, required bool common}) {
    final open = OpenChoices({
      if (n > 0)
        (c.form, 'x'): _waiting(
          c.form,
          c.payload,
          c.field,
          n: n,
          common: common,
        ),
    });
    final counted = n == 0 || common;
    final now = DateTime.now();
    final later =
        '${now.year}-${'${now.month}'.padLeft(2, '0')}-'
        '${'${DateTime(now.year, now.month + 1, 0).day}'.padLeft(2, '0')}';
    return [
      ...finansAOverrides(
        budgets: [
          BudgetRow(
            id: 'x',
            category: 'Market',
            limit: 5000,
            actual: 3120,
            currency: 'TRY',
            counted: counted,
          ),
          sampleBudgets.last,
        ],
        goals: [
          GoalView(
            id: 'x',
            name: 'Fon',
            targetAmount: 60000,
            currentAmount: 42000,
            monthlyContribution: 4000,
            currency: 'TRY',
            counted: counted,
          ),
        ],
        subs: [
          SubscriptionView(
            id: 'x',
            title: 'Net',
            amount: 349,
            period: 'monthly',
            category: 'fatura',
            currency: 'TRY',
            nextChargeDate: later,
            counted: counted,
          ),
        ],
        assets: [
          AssetView(
            id: 'x',
            assetName: 'Altın',
            assetType: 'Emtia',
            value: 46400,
            counted: counted,
          ),
          sampleAssets.last,
        ],
      ),
      openChoicesProvider.overrideWith((_) => Stream.value(open)),
      recordChoiceServiceProvider.overrideWithValue(choices),
      assetsRepositoryProvider.overrideWithValue(AssetsRepository(db)),
      lifeReadRepositoryProvider.overrideWithValue(_Life()),
    ];
  }

  for (final MapEntry(key: name, value: c) in _cases.entries) {
    group(name, () {
      for (final (n, common) in [(2, true), (5, false)]) {
        for (final code in ['tr', 'en', 'ar']) {
          testWidgets('$code, $n values, large text', (t) async {
            final reader = t.ensureSemantics();
            await pumpFinansA(
              t,
              c.screen(),
              overrides: overrides(c, n: n, common: common),
              language: code,
              scale: 2.5,
            );
            expect(t.takeException(), isNull);
            final l = lookupAppLocalizations(Locale(code));
            final strip = find.byType(OpenChoiceStrip, skipOffstage: false);
            expect(strip, c.strip ? findsOneWidget : findsNothing);
            if (c.strip) {
              await t.ensureVisible(strip);
              await t.pumpAndSettle();
              final buttons = find.descendant(
                of: strip,
                matching: find.byType(OutlinedButton),
              );
              expect(buttons, findsNWidgets(n));
              expect(find.text(l.openChoiceTitle), findsOneWidget);
              expect(
                find.text(l.openChoiceNoCommon),
                common ? findsNothing : findsOneWidget,
              );
              expect(
                Directionality.of(t.element(strip)),
                code == 'ar' ? TextDirection.rtl : TextDirection.ltr,
              );
              // Each value has its own name for a screen reader.
              final said = {
                for (var i = 0; i < n; i++) t.getSemantics(buttons.at(i)).label,
              };
              expect(said, hasLength(n));
              expect(said.any((s) => s.trim().isEmpty), isFalse);
              await t.ensureVisible(buttons.at(1));
              await t.pumpAndSettle();
              await t.tap(buttons.at(1));
              await t.pumpAndSettle();
              expect(choices.picked, [('r-1', 1)]);
            }
            expect(
              find.text(
                common ? l.openChoiceTotalUses(1) : l.openChoiceTotalWithout(1),
                skipOffstage: false,
              ),
              c.total ? findsOneWidget : findsNothing,
            );
            if (code == 'tr') {
              for (final text in c.hidden) {
                expect(
                  find.text(text, skipOffstage: false),
                  common ? findsWidgets : findsNothing,
                  reason: text,
                );
              }
            }
            reader.dispose();
          });
        }
      }

      testWidgets('nothing waits: nothing of it is there', (t) async {
        await pumpFinansA(
          t,
          c.screen(),
          overrides: overrides(c, n: 0, common: true),
        );
        expect(find.byType(OpenChoiceStrip, skipOffstage: false), findsNothing);
        for (final text in c.hidden) {
          expect(find.text(text, skipOffstage: false), findsWidgets);
        }
      });
    });
  }

  testWidgets('a total holds the counted rows alone', (t) async {
    final c = _cases['holdings']!;
    await pumpFinansA(
      t,
      c.screen(),
      overrides: overrides(c, n: 2, common: false),
    );
    expect(find.text('114.400 ₺'), findsNothing);
    expect(find.text('68.000 ₺'), findsWidgets);
  });

  testWidgets('a step without a common value is not the newest state', (
    t,
  ) async {
    final c = _cases['plan steps']!;
    for (final common in [true, false]) {
      await t.pumpWidget(const SizedBox());
      await pumpFinansA(
        t,
        const GoalSettingScreen(),
        overrides: overrides(c, n: 2, common: common),
      );
      expect(find.text('%77'), common ? findsOneWidget : findsNothing);
      expect(find.text('%33'), common ? findsNothing : findsOneWidget);
    }
  });

  testWidgets('a write that fails says so and leaves the strip', (t) async {
    choices.fails = true;
    final c = _cases['goals']!;
    await pumpFinansA(
      t,
      c.screen(),
      overrides: overrides(c, n: 2, common: true),
    );
    final button = find.byType(OutlinedButton).first;
    await t.ensureVisible(button);
    await t.tap(button);
    await t.pump();
    await t.pump(const Duration(milliseconds: 300));
    final l = lookupAppLocalizations(const Locale('tr'));
    expect(find.text(l.commonNotSavedSnack), findsOneWidget);
    expect(find.byType(OpenChoiceStrip), findsOneWidget);
  });

  testWidgets('switched off nothing is shown or asked', (t) async {
    RecordSyncSwitch.debugOverride = null;
    final c = _cases['goals']!;
    await pumpFinansA(
      t,
      c.screen(),
      overrides: overrides(c, n: 2, common: true),
    );
    expect(t.takeException(), isNull);
    expect(find.byType(OpenChoiceStrip), findsNothing);
  });
}
