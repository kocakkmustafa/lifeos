import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/di/ai_gateway_providers.dart';
import 'package:lifeos/app/di/guest_memory_move.dart';
import 'package:lifeos/core/services/memory_category_preferences.dart';
import 'package:lifeos/core/services/memory_facts_service.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/domain/ai/memory_fact.dart';
import 'package:lifeos/features/settings/memory_facts_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

MemoryFact _fact(String content, {String? id}) => MemoryFact(
  id: id ?? content,
  content: content,
  addedAt: '2026-09-01T00:00:00Z',
);

class _Service extends MemoryFactsService {
  final facts = <MemoryFact>[_fact('First fact'), _fact('Second fact')];
  bool available = true;
  int addCalls = 0;
  int deleteCalls = 0;
  String? lastContent;
  String? lastCategory;
  double? lastConfidence;
  Future<MemoryFact> Function(String)? onAdd;
  Future<bool> Function(String)? onDelete;

  @override
  List<MemoryFact> all() => available ? List.of(facts) : [];

  @override
  List<MemoryFact>? snapshotIfAvailable() => available ? List.of(facts) : null;

  @override
  Future<MemoryFact> add({
    required String content,
    String? category,
    double confidence = 1,
    String? onlyScope,
  }) async {
    addCalls++;
    lastContent = content;
    lastCategory = category;
    lastConfidence = confidence;
    final fact = await (onAdd?.call(content) ?? Future.value(_fact(content)));
    facts.add(fact);
    return fact;
  }

  @override
  Future<bool> delete(String id, {String? onlyScope}) async {
    deleteCalls++;
    return await onDelete?.call(id) ?? false;
  }

  final approved = <String>[];

  @override
  Future<bool> approveDerived(String id) async {
    approved.add(id);
    final i = facts.indexWhere((f) => f.id == id && f.pending);
    if (i < 0) return false;
    facts[i] = facts[i].copyWith(pending: false);
    return true;
  }
}

MemoryFact _derived(
  String key, {
  bool pending = false,
  bool unsupported = false,
}) => MemoryFact(
  id: 'derived:$key',
  content: key,
  addedAt: '2026-09-01T00:00:00Z',
  derivedKey: key,
  pending: pending,
  unsupported: unsupported,
);

Future<void> _pump(
  WidgetTester tester,
  _Service service, {
  String locale = 'en',
  bool aiAvailable = false,
  GuestMemoryOffer? offer,
}) async {
  tester.view.physicalSize = const Size(800, 1400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        memoryFactsServiceProvider.overrideWithValue(service),
        aiAvailableProvider.overrideWith((_) async => aiAvailable),
        if (offer != null)
          guestMemoryOfferProvider.overrideWith((_) async => offer),
      ],
      child: MaterialApp(
        locale: Locale(locale),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const MemoryFactsScreen(),
      ),
    ),
  );
  await tester.pump();
}

String _draft(WidgetTester tester) =>
    tester.widget<TextField>(find.byType(TextField)).controller!.text;

Future<void> _submit(WidgetTester tester, String text) async {
  await tester.enterText(find.byType(TextField), text);
  await tester.tap(find.text('+'));
  await tester.pump();
}

void main() {
  testWidgets('L2-099: an offer, a kept and an unsupported relation are all '
      'shown, each with its mark; only the offer can be kept', (tester) async {
    final service = _Service()
      ..facts.addAll([
        _derived('offered', pending: true),
        _derived('kept'),
        _derived('dropped', unsupported: true),
      ]);
    await _pump(tester, service);
    final l10n = await AppLocalizations.delegate.load(const Locale('en'));
    String meta(String key) => tester
        .widget<Text>(find.byKey(ValueKey('memory-fact-meta-derived:$key')))
        .data!;
    // The offer is not saved yet: 2 own facts and 2 kept relations.
    expect(find.text(l10n.settingsMemoryFactsCount(4)), findsOneWidget);
    expect(meta('offered'), l10n.memoryFactPending);
    expect(meta('kept'), l10n.memoryFactKept);
    expect(meta('dropped'), l10n.memoryFactUnsupported);
    expect(
      find.byKey(const ValueKey('memory-fact-keep-derived:kept')),
      findsNothing,
    );
    expect(
      find.byKey(const ValueKey('memory-fact-keep-derived:dropped')),
      findsNothing,
    );

    await tester.tap(
      find.byKey(const ValueKey('memory-fact-keep-derived:offered')),
    );
    await tester.pumpAndSettle();
    expect(service.approved, ['derived:offered']);
    expect(find.text(l10n.settingsMemoryFactsCount(5)), findsOneWidget);
    expect(meta('offered'), l10n.memoryFactKept);
    expect(
      find.byKey(const ValueKey('memory-fact-keep-derived:offered')),
      findsNothing,
    );
  });

  for (final locale in ['en', 'tr']) {
    testWidgets('$locale guest memory that can still move has its card', (
      tester,
    ) async {
      ScopeService.setCurrentUserId('a');
      addTearDown(() => ScopeService.setCurrentUserId(null));
      await _pump(
        tester,
        _Service(),
        locale: locale,
        offer: const GuestMemoryOffer(
          scope: 'a',
          cells: 1,
          facts: 0,
          answered: true,
        ),
      );
      await tester.pump();
      expect(find.byKey(const Key('guestMemoryCardMove')), findsOneWidget);
    });

    testWidgets('$locale memory empty copy is localized and promises only saved notes', (
      tester,
    ) async {
      final service = _Service()..facts.clear();
      await _pump(tester, service, locale: locale);
      expect(
        find.text(
          locale == 'en'
              ? 'No saved notes yet. Add a note above to remember a preference or detail.'
              : 'Henüz kayıtlı not yok. Bir tercihi veya ayrıntıyı hatırlamak için yukarıdan not ekle.',
        ),
        findsOneWidget,
      );
      expect(
        find.text(
          locale == 'en'
              ? 'Example: “I prefer morning workouts” or “I study best in a quiet room”.'
              : 'Örnek: “Sabah egzersizini tercih ederim” veya “En iyi sessiz bir odada çalışırım”.',
        ),
        findsOneWidget,
      );
      expect(
        find.text(
          locale == 'en'
              ? 'These are your saved notes. You can add or remove them here.'
              : 'Bunlar kayıtlı notların. Buradan not ekleyebilir veya silebilirsin.',
        ),
        findsOneWidget,
      );
    });

    testWidgets(
      '$locale memory added date and filtered empty state preserve user content',
      (tester) async {
        final service = _Service()..facts.add(_fact('User content — iş'));
        await _pump(tester, service, locale: locale);
        expect(find.text('"User content — iş"'), findsOneWidget);
        expect(
          find.text(
            locale == 'en' ? 'Added 2026-09-01' : 'Eklenme: 2026-09-01',
          ),
          findsNWidgets(3),
        );
        final l10n = lookupAppLocalizations(Locale(locale));
        await tester.tap(find.text(l10n.settingsMemoryFilterHealth(0)));
        await tester.pump();
        expect(
          find.text(
            locale == 'en'
                ? 'No notes saved in this category yet.'
                : 'Bu kategoride henüz kayıtlı not yok.',
          ),
          findsOneWidget,
        );
        expect(service.facts, hasLength(3));
      },
    );

    for (final aiAvailable in [false, true]) {
      testWidgets(
        '$locale add preview always says the note is saved without a category; '
        'aiAvailable=$aiAvailable',
        (tester) async {
          final l10n = lookupAppLocalizations(Locale(locale));
          await _pump(
            tester,
            _Service(),
            locale: locale,
            aiAvailable: aiAvailable,
          );
          // Guard the premise: the override really flips the screen's AI mode.
          expect(
            find.text(
              aiAvailable
                  ? l10n.settingsMemoryHero
                  : l10n.settingsMemoryHeroNoAi,
            ),
            findsOneWidget,
          );
          // Nothing typed yet: no preview bubble.
          expect(find.text(l10n.settingsMemoryAddPreviewNoAi), findsNothing);
          await tester.enterText(find.byType(TextField), 'A');
          await tester.pump();
          // The phone runs no model (LIFE-093): the bubble never promises
          // on-device categorising, even when the online gateway is available.
          expect(find.text(l10n.settingsMemoryAddPreviewNoAi), findsOneWidget);
          expect(
            l10n.settingsMemoryAddPreviewNoAi,
            isNot(matches(RegExp('device|cihaz|AI', caseSensitive: false))),
          );
          // Whitespace-only draft shows no bubble.
          await tester.enterText(find.byType(TextField), '   ');
          await tester.pump();
          expect(find.text(l10n.settingsMemoryAddPreviewNoAi), findsNothing);
        },
      );
    }

    final saveError = locale == 'tr'
        ? 'Kaydı doğrulayamadık. Yazdıklarını silmedik.'
        : 'We couldn’t confirm the save. We haven’t cleared your input.';
    final deleteError = locale == 'tr'
        ? 'Silme işlemini doğrulayamadık.'
        : 'We couldn’t confirm the deletion.';

    testWidgets(
      '$locale failed add keeps draft and releases the submit guard',
      (tester) async {
        final service = _Service()
          ..onAdd = (_) async => throw StateError('write failed');
        await _pump(tester, service, locale: locale);
        await _submit(tester, 'A');
        await tester.pump(const Duration(milliseconds: 300));
        expect(_draft(tester), 'A');
        expect(find.text(saveError), findsOneWidget);
        expect(find.text('"First fact"'), findsOneWidget);
        expect(find.text('"A"'), findsNothing);
        expect(find.text('+'), findsOneWidget);
        await tester.tap(find.text('+'));
        await tester.pump();
        expect(service.addCalls, 2);
        expect(tester.takeException(), isNull);
      },
    );

    for (final throws in [false, true]) {
      testWidgets('$locale unconfirmed delete preserves rows; throws=$throws', (
        tester,
      ) async {
        final service = _Service();
        service.onDelete = (_) async {
          service.available = false;
          if (throws) throw StateError('delete failed');
          return false;
        };
        await _pump(tester, service, locale: locale);
        await tester.tap(find.text('×').first);
        await tester.pump(const Duration(milliseconds: 300));
        expect(find.text('"First fact"'), findsOneWidget);
        expect(find.text('"Second fact"'), findsOneWidget);
        expect(find.text(deleteError), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  }

  for (final edits in [
    <String>['B'],
    <String>['B', 'A'],
  ]) {
    testWidgets(
      'pending save preserves edited draft A → ${edits.join(' → ')}',
      (tester) async {
        final pending = Completer<MemoryFact>();
        final service = _Service()..onAdd = (_) => pending.future;
        await _pump(tester, service);
        await _submit(tester, 'A');
        for (final edit in edits) {
          await tester.enterText(find.byType(TextField), edit);
        }
        pending.complete(_fact('A'));
        await tester.pump();
        expect(_draft(tester), edits.last);
        expect(find.text('"A"'), findsOneWidget);
        expect(service.addCalls, 1);
      },
    );
  }

  testWidgets(
    'unchanged successful draft clears; selection-only change is not an edit',
    (tester) async {
      final pending = Completer<MemoryFact>();
      final service = _Service()..onAdd = (_) => pending.future;
      await _pump(tester, service);
      await _submit(tester, 'A');
      tester.widget<TextField>(find.byType(TextField)).controller!.selection =
          const TextSelection.collapsed(offset: 0);
      pending.complete(_fact('A'));
      await tester.pump();
      expect(_draft(tester), isEmpty);
      expect(find.text('"A"'), findsOneWidget);
    },
  );

  testWidgets('the write holds one duplicate-submit guard while saving', (
    tester,
  ) async {
    final written = Completer<MemoryFact>();
    final service = _Service()..onAdd = (_) => written.future;
    await _pump(tester, service);
    await _submit(tester, 'A');
    // While the write is pending the + button shows progress and is disabled.
    expect(find.text('+'), findsNothing);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    // A second submit (keyboard "done") must not start a second write.
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();
    expect(service.addCalls, 1);
    written.complete(_fact('A'));
    await tester.pump();
    expect(find.text('+'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(service.addCalls, 1);
  });

  testWidgets(
    'add always writes the user statement uncategorized at full confidence',
    (tester) async {
      final service = _Service();
      await _pump(tester, service);
      await _submit(tester, 'A');
      await tester.pump();
      expect(service.addCalls, 1);
      expect(service.lastContent, 'A');
      expect(service.lastCategory, isNull);
      expect(service.lastConfidence, 1.0);
      expect(_draft(tester), isEmpty);
      expect(find.text('"A"'), findsOneWidget);
    },
  );

  testWidgets(
    'add stays uncategorized at full confidence when AI is available',
    (tester) async {
      final service = _Service();
      await _pump(tester, service, aiAvailable: true);
      await _submit(tester, 'B');
      await tester.pump();
      expect(service.addCalls, 1);
      expect(service.lastContent, 'B');
      expect(service.lastCategory, isNull);
      expect(service.lastConfidence, 1.0);
      expect(_draft(tester), isEmpty);
    },
  );

  testWidgets(
    'pending duplicate deletion is single-flight and removes only confirmed ID',
    (tester) async {
      final pending = Completer<bool>();
      final service = _Service()..onDelete = (_) => pending.future;
      await _pump(tester, service);
      await tester.tap(find.text('×').first);
      await tester.pump();
      await tester.tap(find.text('×').first);
      await tester.pump();
      expect(service.deleteCalls, 1);
      expect(find.text('"First fact"'), findsOneWidget);
      service.available = false;
      pending.complete(true);
      await tester.pumpAndSettle();
      expect(find.text('"First fact"'), findsNothing);
      expect(find.text('"Second fact"'), findsOneWidget);
    },
  );

  testWidgets(
    'pending write completes safely after screen and scope disposal',
    (tester) async {
      final pending = Completer<MemoryFact>();
      final service = _Service()..onAdd = (_) => pending.future;
      await _pump(tester, service);
      await _submit(tester, 'A');
      await tester.pumpWidget(const SizedBox.shrink());
      pending.complete(_fact('A'));
      await tester.pump();
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'pending failed deletion is safe after screen and scope disposal',
    (tester) async {
      final pending = Completer<bool>();
      final service = _Service()..onDelete = (_) => pending.future;
      await _pump(tester, service);
      await tester.tap(find.text('×').first);
      await tester.pumpWidget(const SizedBox.shrink());
      pending.completeError(StateError('late failure'));
      await tester.pump();
      expect(tester.takeException(), isNull);
    },
  );

  // L2-180: the daily AI limit is one quiet line, only while AI is on.
  testWidgets('the daily AI limit is one quiet line when AI is on', (
    tester,
  ) async {
    await _pump(tester, _Service(), aiAvailable: true);
    await tester.pump();
    expect(find.byKey(const ValueKey('ai-daily-limit-note')), findsOneWidget);
    expect(find.text('Up to 20 AI requests a day.'), findsOneWidget);
  });

  testWidgets('no daily AI limit line when AI is off', (tester) async {
    await _pump(tester, _Service(), aiAvailable: false);
    await tester.pump();
    expect(find.byKey(const ValueKey('ai-daily-limit-note')), findsNothing);
  });

  // L2-096: memory asks first and has one switch for all learning.
  group('asks first', () {
    bool switchOn(WidgetTester t, String key) =>
        t.widget<SwitchListTile>(find.byKey(ValueKey(key))).value;

    testWidgets('an unanswered category is off and says it waits', (t) async {
      SharedPreferences.setMockInitialValues({
        MemoryCategoryPreferences.key('finance'): true,
      });
      await _pump(t, _Service());
      await t.pumpAndSettle();
      const note =
          'Not answered yet: nothing is learned from it until you turn it on.';
      final health = find.byKey(const ValueKey('memory-category-health'));
      final finance = find.byKey(const ValueKey('memory-category-finance'));
      await t.scrollUntilVisible(
        health,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(switchOn(t, 'memory-category-health'), isFalse);
      expect(switchOn(t, 'memory-category-finance'), isTrue);
      expect(
        find.descendant(of: health, matching: find.text(note)),
        findsOneWidget,
      );
      expect(
        find.descendant(of: finance, matching: find.text(note)),
        findsNothing,
      );
      expect(find.text(note), findsNWidgets(2));

      await t.tap(health);
      await t.pumpAndSettle();
      expect(switchOn(t, 'memory-category-health'), isTrue);
      expect(find.text(note), findsOneWidget);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool(MemoryCategoryPreferences.key('health')), isTrue);
    });

    testWidgets('all learning can be switched off and stays off', (t) async {
      SharedPreferences.setMockInitialValues({});
      final service = _Service();
      await _pump(t, service);
      await t.pumpAndSettle();
      final learning = find.byKey(const ValueKey('memory-learning-switch'));
      await t.scrollUntilVisible(
        learning,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Learn from my records'), findsOneWidget);
      expect(switchOn(t, 'memory-learning-switch'), isTrue);
      await t.tap(learning);
      await t.pumpAndSettle();
      expect(switchOn(t, 'memory-learning-switch'), isFalse);
      final prefs = await SharedPreferences.getInstance();
      expect(MemoryLearningPreference.isOn(prefs), isFalse);
      expect(service.deleteCalls, 0, reason: 'stored facts stay');
      expect(
        find.textContaining('First fact', skipOffstage: false),
        findsWidgets,
      );
    });
  });
}
