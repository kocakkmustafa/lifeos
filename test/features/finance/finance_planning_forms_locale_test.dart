import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lifeos/core/localization/app_locale.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/features/finance/data/finance_prefs_store.dart';
import 'package:lifeos/features/finance/providers/finance_planning_providers.dart';
import 'package:lifeos/features/finance/screens/budget_screen.dart';
import 'package:lifeos/features/finance/screens/goals_screen.dart';
import 'package:lifeos/features/finance/screens/portfolio_screen.dart';
import 'package:lifeos/features/finance/screens/subscriptions_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';

import 'support/finance_locale_fixtures.dart';

enum _Kind { budget, goal, asset, subscription }

/// Records the real form callbacks at their repository boundary. No DB, account,
/// native service, money movement or store operation is initialized here.
class _RecordingRepository implements FinancePlanningRepository {
  final writes = <Map<String, Object?>>[];

  String _recorded(Map<String, Object?> write) {
    writes.add(write);
    return (write['id'] as String?) ?? 'recorded-new';
  }

  @override
  Future<String> upsertBudget({
    String? id,
    required String category,
    required double monthlyLimit,
    String currency = 'USD',
  }) async =>
      _recorded({'id': id, 'amount': monthlyLimit, 'currency': currency});

  @override
  Future<String> upsertGoal({
    String? id,
    required String name,
    required double targetAmount,
    double currentAmount = 0,
    double monthlyContribution = 0,
    String? targetDate,
    String currency = 'USD',
  }) async => _recorded({
    'id': id,
    'amount': targetAmount,
    'current': currentAmount,
    'monthly': monthlyContribution,
    'currency': currency,
  });

  @override
  Future<String> upsertAsset({
    String? id,
    required String assetName,
    required String assetType,
    double quantity = 0,
    double avgPrice = 0,
    double? currentValueOverride,
  }) async => _recorded({'id': id, 'amount': currentValueOverride});

  @override
  Future<String> upsertSubscription({
    String? id,
    required String title,
    required double amount,
    String period = 'monthly',
    String category = 'diğer',
    String? nextChargeDate,
    String currency = 'USD',
    String kind = 'subscription',
    String txType = 'expense',
  }) async => _recorded({
    'id': id,
    'amount': amount,
    'currency': currency,
    'period': period,
    'kind': kind,
  });

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnsupportedError(
    'Unexpected repository call: ${invocation.memberName}',
  );
}

String _path(_Kind kind) => switch (kind) {
  _Kind.budget => '/finance/budget',
  _Kind.goal => '/finance/goals',
  _Kind.asset => '/finance/portfolio',
  _Kind.subscription => '/finance/subscriptions',
};

Widget _screen(_Kind kind) => switch (kind) {
  _Kind.budget => const BudgetScreen(),
  _Kind.goal => const GoalsScreen(),
  _Kind.asset => const PortfolioScreen(),
  _Kind.subscription => const SubscriptionsScreen(),
};

String _addLabel(_Kind kind, AppLocalizations l10n) => switch (kind) {
  _Kind.budget => l10n.financeBudgetAddButton,
  _Kind.goal => l10n.financeGoalsAddButton,
  _Kind.asset => l10n.financePortfolioAddAssetButton,
  _Kind.subscription => l10n.financeSubsAddSubscriptionButton,
};

String _nameLabel(_Kind kind, AppLocalizations l10n) => switch (kind) {
  _Kind.budget => l10n.financeBudgetFieldCategory,
  _Kind.goal => l10n.financeGoalsFieldName,
  _Kind.asset => l10n.financePortfolioFieldName,
  _Kind.subscription => l10n.financeSubsFieldName,
};

String _amountLabel(_Kind kind, AppLocalizations l10n) => switch (kind) {
  _Kind.budget => l10n.financeBudgetFieldLimit,
  _Kind.goal => l10n.financeGoalsFieldTarget,
  _Kind.asset => l10n.financePortfolioFieldValue,
  _Kind.subscription => l10n.financeSubsFieldAmount,
};

Finder _field(String label) => find.byWidgetPredicate(
  (widget) => widget is TextField && widget.decoration?.labelText == label,
);

Future<void> _flush(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 80));
  }
}

Future<AppLocalizations> _mount(
  WidgetTester tester,
  _Kind kind,
  String locale,
  FinancePlanningRepository repo, {
  bool editing = false,
}) async {
  final localeFixture = financeLocaleFixture(locale);
  final requestedLocale = localeFixture.requireShippedLocale();
  tester.view.physicalSize = const Size(1000, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final router = GoRouter(
    initialLocation: _path(kind),
    routes: [
      GoRoute(path: '/finance', builder: (_, _) => const Text('Finance hub')),
      GoRoute(path: _path(kind), builder: (_, _) => _screen(kind)),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        financePlanningRepoProvider.overrideWithValue(repo),
        currencySymbolProvider.overrideWith((_) async => r'$'),
        budgetMethodologyProvider.overrideWith((_) async => budgetMethodFlat),
        monthlyIncomeProvider.overrideWith((_) async => 0),
        netWorthProvider.overrideWith((_) async => 1500.5),
        budgetsProvider.overrideWith(
          (_) async => editing
              ? [
                  const BudgetRow(
                    id: 'saved',
                    category: 'Saved record',
                    limit: 1500.5,
                    actual: 0,
                    currency: 'EUR',
                  ),
                ]
              : [],
        ),
        goalsProvider.overrideWith(
          (_) async => editing
              ? [
                  const GoalView(
                    id: 'saved',
                    name: 'Saved record',
                    targetAmount: 1500.5,
                    currentAmount: 1.5,
                    monthlyContribution: 10.25,
                    currency: 'EUR',
                  ),
                ]
              : [],
        ),
        assetsProvider.overrideWith(
          (_) async => editing
              ? [
                  const AssetView(
                    id: 'saved',
                    assetName: 'Saved record',
                    assetType: 'Other',
                    value: 1500.5,
                  ),
                ]
              : [],
        ),
        subscriptionsProvider.overrideWith(
          (_) async => editing
              ? [
                  const SubscriptionView(
                    id: 'saved',
                    title: 'Saved record',
                    amount: 1500.5,
                    period: 'monthly',
                    category: 'Other',
                    currency: 'EUR',
                    kind: 'rent',
                  ),
                ]
              : [],
        ),
      ],
      child: MaterialApp.router(
        locale: requestedLocale,
        localeListResolutionCallback: AppLocale.resolve,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
      ),
    ),
  );
  await _flush(tester);
  final context = tester.element(find.byType(_screen(kind).runtimeType));
  final l10n = AppLocalizations.of(context)!;
  localeFixture.expectActive(context, l10n);
  return l10n;
}

Future<void> _open(
  WidgetTester tester,
  _Kind kind,
  AppLocalizations l10n, {
  bool editing = false,
}) async {
  final trigger = find.text(editing ? 'Saved record' : _addLabel(kind, l10n));
  await tester.ensureVisible(trigger);
  await tester.tap(trigger);
  await _flush(tester);
}

Future<void> _save(WidgetTester tester, AppLocalizations l10n) async {
  final button = find.text(l10n.financeFormSaveButton);
  await tester.ensureVisible(button);
  await tester.tap(button);
  await _flush(tester);
}

Future<({String id, double amount})> _storedRecord(
  FinancePlanningRepository repo,
  _Kind kind,
) async {
  switch (kind) {
    case _Kind.budget:
      final row = (await repo.getBudgets()).single;
      expect(row.currency, 'USD');
      return (id: row.id, amount: row.monthlyLimit);
    case _Kind.goal:
      final row = (await repo.getGoals()).single;
      expect(row.currency, 'USD');
      expect(row.currentAmount, 0);
      expect(row.monthlyContribution, 0);
      return (id: row.id, amount: row.targetAmount);
    case _Kind.asset:
      final row = (await repo.getAssets()).single;
      return (id: row.id, amount: row.currentValueOverride!);
    case _Kind.subscription:
      final row = (await repo.getSubscriptions()).single;
      expect(row.currency, 'USD');
      return (id: row.id, amount: row.amount);
  }
}

const _ownedReportRoot =
    '/Users/mustafakaankocak/Developer/YULAlab-AI/ventures/lifeos/workspace/'
    'implementation-02-2026-10-19/prepared/finance-forms-locales';
const _fileSqliteEnabled = bool.fromEnvironment('LIFEOS_FINANCE_FILE_SQLITE');

void main() {
  for (final localeFixture in financeLocaleFixtures) {
    final locale = localeFixture.tag;
    final decimal = localeFixture.decimal;
    final group = localeFixture.group;
    for (final kind in _Kind.values) {
      testWidgets('$kind $locale real form survives file SQLite close/reopen', (
        tester,
      ) async {
        // Prepared UNRUN: root owns the runtime lease and report-owned TMPDIR.
        // This is unencrypted synthetic SQLite, not the production SQLCipher DB.
        final tempPath = Platform.environment['TMPDIR'];
        expect(
          tempPath,
          isNotNull,
          reason: 'Root must set report-owned TMPDIR',
        );
        final reportRoot = Directory(
          _ownedReportRoot,
        ).resolveSymbolicLinksSync();
        final tempRoot = Directory(tempPath!).resolveSymbolicLinksSync();
        expect(tempRoot, startsWith('$reportRoot/'));
        final owned = Directory(tempRoot).createTempSync('finance-form-');
        final file = File('${owned.path}/synthetic-finance.sqlite');
        AppDatabase? connection;
        try {
          connection = AppDatabase.forTesting(NativeDatabase(file));
          final repo = FinancePlanningRepository(connection);
          final l10n = await _mount(tester, kind, locale, repo);
          await _open(tester, kind, l10n);
          await tester.enterText(
            _field(_nameLabel(kind, l10n)),
            'Synthetic record',
          );
          await tester.enterText(
            _field(_amountLabel(kind, l10n)),
            localeFixture.sqliteAmountText,
          );
          await _save(tester, l10n);
          final before = (await tester.runAsync(
            () => _storedRecord(repo, kind),
          ))!;
          expect(before.amount, 1500.5);
          expect(file.existsSync(), isTrue);
          await tester.pumpWidget(const SizedBox.shrink());
          await _flush(tester);
          await tester.runAsync(connection.close);
          connection = null;

          connection = AppDatabase.forTesting(NativeDatabase(file));
          final reopenRepo = FinancePlanningRepository(connection);
          final reopened = (await tester.runAsync(
            () => _storedRecord(reopenRepo, kind),
          ))!;
          expect(reopened, before);
          expect(tester.takeException(), isNull);
          // Product export is deliberately not substituted by row.toJson here:
          // the current export controller exports category entries, not these
          // four planning tables. Finance product-export acceptance stays UNRUN.
        } finally {
          await tester.pumpWidget(const SizedBox.shrink());
          if (connection != null) await tester.runAsync(connection.close);
          if (owned.existsSync()) owned.deleteSync(recursive: true);
        }
        // LIFE-QA-04: skip gerekçesi (kalıcı, sınıf A): bu test makineye bağlı
        // `_ownedReportRoot` mutlak yolu altında rapor-sahipli TMPDIR ister ve
        // diske gerçek (şifresiz) SQLite dosyası yazar; CI/başka makinede
        // çalışamaz. Opt-in: TMPDIR=<_ownedReportRoot>/<alt-dizin> ile
        // `--dart-define=LIFEOS_FINANCE_FILE_SQLITE=true`. 2026-11-14'te bu
        // şekilde 56/56 geçti (2 ardışık koşu).
      }, skip: !_fileSqliteEnabled);

      for (final fixture in localeFixture.acceptedAmounts) {
        testWidgets(
          '$kind $locale real form submits ${fixture.text} unchanged',
          (tester) async {
            final repo = _RecordingRepository();
            final l10n = await _mount(tester, kind, locale, repo);
            await _open(tester, kind, l10n);
            await tester.enterText(
              _field(_nameLabel(kind, l10n)),
              'User record',
            );
            await tester.enterText(
              _field(_amountLabel(kind, l10n)),
              fixture.text,
            );
            if (kind == _Kind.goal) {
              await tester.enterText(
                _field(l10n.financeGoalsFieldCurrent),
                fixture.current,
              );
              await tester.enterText(
                _field(l10n.financeGoalsFieldMonthly),
                fixture.monthly,
              );
            }
            await _save(tester, l10n);
            expect(repo.writes, hasLength(1));
            expect(repo.writes.single['amount'], fixture.amount);
            if (kind == _Kind.goal) {
              expect(repo.writes.single['current'], 1.5);
              expect(repo.writes.single['monthly'], 10.25);
            }
            expect(tester.takeException(), isNull);
          },
        );
      }

      testWidgets(
        '$kind $locale invalid values stay in their field and never write',
        (tester) async {
          final repo = _RecordingRepository();
          final l10n = await _mount(tester, kind, locale, repo);
          await _open(tester, kind, l10n);
          await tester.enterText(
            _field(_amountLabel(kind, l10n)),
            '1${decimal}50',
          );
          await _save(tester, l10n);
          expect(find.text(l10n.categoriesNameRequired), findsOneWidget);
          expect(repo.writes, isEmpty);
          await tester.enterText(_field(_nameLabel(kind, l10n)), 'User record');
          for (final input in [
            '',
            '1${group}50',
            '1${decimal}500${group}50',
            ...localeFixture.rejectedLocaleAmounts,
            'NaN',
            'Infinity',
            '-1',
            '0',
            '1e3',
          ]) {
            final field = _field(_amountLabel(kind, l10n));
            await tester.enterText(field, input);
            await _save(tester, l10n);
            expect(repo.writes, isEmpty, reason: input);
            expect(
              find.text(l10n.financeEntryInvalidAmountSnack),
              findsOneWidget,
            );
            expect(tester.widget<TextField>(field).controller!.text, input);
          }
          await tester.enterText(
            _field(_amountLabel(kind, l10n)),
            '1${decimal}50',
          );
          await _save(tester, l10n);
          expect(repo.writes.single['amount'], 1.5);
          expect(tester.takeException(), isNull);
        },
      );

      testWidgets('$kind $locale edit prefill does not round stored cents', (
        tester,
      ) async {
        final repo = _RecordingRepository();
        final l10n = await _mount(tester, kind, locale, repo, editing: true);
        await _open(tester, kind, l10n, editing: true);
        expect(
          tester
              .widget<TextField>(_field(_amountLabel(kind, l10n)))
              .controller!
              .text,
          '1500${decimal}5',
        );
        await _save(tester, l10n);
        expect(repo.writes.single['amount'], 1500.5);
        expect(repo.writes.single['id'], 'saved');
        if (kind != _Kind.asset) expect(repo.writes.single['currency'], 'EUR');
        if (kind == _Kind.goal) {
          expect(repo.writes.single['current'], 1.5);
          expect(repo.writes.single['monthly'], 10.25);
        }
        if (kind == _Kind.subscription) {
          expect(repo.writes.single['kind'], 'rent');
        }
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('goal $locale blank current/monthly is not silently zero', (
      tester,
    ) async {
      final repo = _RecordingRepository();
      final l10n = await _mount(tester, _Kind.goal, locale, repo);
      await _open(tester, _Kind.goal, l10n);
      await tester.enterText(_field(l10n.financeGoalsFieldName), 'User goal');
      await tester.enterText(_field(l10n.financeGoalsFieldTarget), '100');
      await tester.enterText(_field(l10n.financeGoalsFieldCurrent), '');
      await tester.enterText(_field(l10n.financeGoalsFieldMonthly), 'bad');
      await _save(tester, l10n);
      expect(repo.writes, isEmpty);
      expect(find.text(l10n.financeEntryInvalidAmountSnack), findsNWidgets(2));
      await tester.enterText(_field(l10n.financeGoalsFieldCurrent), '0');
      await tester.enterText(_field(l10n.financeGoalsFieldMonthly), '0');
      await _save(tester, l10n);
      expect(repo.writes.single['current'], 0);
      expect(repo.writes.single['monthly'], 0);
      expect(tester.takeException(), isNull);
    });
  }
}
